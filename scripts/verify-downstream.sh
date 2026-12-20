#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
toolchain="golang:1.27.5-bookworm@sha256:d545147393d9f53226bb60624f0f53a6173493c9d3eb456ec800e15b9152036e"

mod_cache="msgvault-v027-downstream-go-mod-cache"
build_cache="msgvault-v027-downstream-go-build-cache"
available_kib=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
if [[ ${available_kib:-0} -lt 10485760 ]]; then
  echo "Use a validation host with at least 10 GiB available memory (not Home)." >&2; exit 1
fi

phase=${MSGVAULT_VERIFY_PHASE:-all}
case "$phase" in all|format|vet|tests|tests-core|tests-adapters|tests-cli|build) ;; *) echo "unknown verification phase: $phase" >&2; exit 1 ;; esac

# A validation host may reuse its existing task-owned Go cache rather than
# duplicate large module/build trees. The default remains named volumes.
if [[ -n ${MSGVAULT_VALIDATION_CACHE_DIR:-} ]]; then
  cache_dir=$(realpath "$MSGVAULT_VALIDATION_CACHE_DIR")
  test -d "$cache_dir/mod" && test -d "$cache_dir/build"
  cache_args=(
    --mount "type=bind,src=$cache_dir/mod,dst=$cache_dir/mod"
    --mount "type=bind,src=$cache_dir/build,dst=$cache_dir/build"
    --env "GOMODCACHE=$cache_dir/mod" --env "GOCACHE=$cache_dir/build"
  )
else
  docker volume create "$mod_cache" >/dev/null
  docker volume create "$build_cache" >/dev/null
  cache_args=(
    --mount "type=volume,src=$mod_cache,dst=/go/pkg/mod"
    --mount "type=volume,src=$build_cache,dst=/root/.cache/go-build"
  )
fi

docker run --rm \
  --cpus=3 --memory=8g --memory-swap=8g --pids-limit=256 --env GOMAXPROCS=2 --env GOGC=35 --env GOMEMLIMIT=6GiB --env GOFLAGS="-p=1 -trimpath -buildvcs=false" \
  --env "VERIFY_PHASE=$phase" \
  --mount "type=bind,src=$root,dst=$root,readonly" \
  "${cache_args[@]}" \
  --workdir "$root" \
  "$toolchain" \
  bash -c '
    set -euo pipefail
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq
    apt-get install -y -qq --no-install-recommends gcc g++ make git libsqlite3-dev >/dev/null

    go_files=(
      cmd/msgvault/cmd/import_discord_observations.go
      cmd/msgvault/cmd/import_discord_observations_test.go
      cmd/msgvault/cmd/mcp.go
      cmd/msgvault/cmd/mcp_read_only_test.go
      internal/api/cli_handlers.go
      internal/api/handlers.go
      internal/api/handlers_test.go
      internal/api/openapi.go
      internal/api/openapi_test.go
      internal/api/source_provenance.go
      internal/daemonclient/engine_adapter.go
      internal/daemonclient/store_adapter.go
      internal/discord/mapping.go
      internal/discord/observation_recovery_test.go
      internal/discord/observation_import.go
      internal/discord/observation_import_test.go
      internal/mcp/discord_local_read_only_test.go
      internal/mcp/handlers.go
      internal/mcp/server.go
      internal/query/models.go
      internal/query/shared.go
      internal/sourceprovenance/source.go
      internal/sourceprovenance/source_test.go
      internal/store/api.go
      internal/store/discord_local_message_export_test.go
      internal/store/message_export.go
      internal/store/discord_local_lifecycle.go
      internal/store/messages.go
      internal/store/schema_version.go
      internal/store/schema_version_test.go
      internal/store/store.go
      internal/mcp/operations.go
      internal/mcp/tool_discovery.go
      internal/api/agent_verification.go
      internal/discord/types.go
      cmd/msgvault/cmd/cache_refresh_test.go
      internal/vector/embed/context_worker_test.go
      internal/discord/importer.go
      internal/discord/observation_lifecycle_test.go
      cmd/msgvault/cmd/discord_local_history.go
      cmd/msgvault/cmd/discord_local_history_test.go
    )

    if [[ "$VERIFY_PHASE" == all || "$VERIFY_PHASE" == format ]]; then
    unformatted=$(gofmt -l "${go_files[@]}")
    if [[ -n "$unformatted" ]]; then
      printf "gofmt required for:\n%s\n" "$unformatted" >&2
      exit 1
    fi
    fi

    packages=(
      ./internal/discord
      ./cmd/msgvault/cmd
      ./internal/api
      ./internal/mcp
      ./internal/store
    )

    if [[ "$VERIFY_PHASE" == all || "$VERIFY_PHASE" == vet ]]; then
      go vet -tags "fts5 sqlite_vec" "${packages[@]}"
    fi

    if [[ "$VERIFY_PHASE" == all || "$VERIFY_PHASE" == tests || "$VERIFY_PHASE" == tests-core ]]; then
      go test -count=1 -tags "fts5 sqlite_vec" ./internal/discord -run "^(TestImportObservations.*|TestSDDDLE(001|002003|003004|005|017019|019|020|022).*)$"
      go test -count=1 -tags "fts5 sqlite_vec" ./internal/sourceprovenance
      go test -count=1 -tags "fts5 sqlite_vec" ./internal/store -run "^(TestSDDDLE013DiscordLocalExportKeepsDiscordParentAndAuthorSemantics|TestSchemaVersionContract|TestSchemaVersionSQLiteFutureArchive|TestSchemaVersionMalformedAndFuture)$"
      go test -count=1 -tags "fts5 sqlite_vec" ./internal/vector/embed -run "^TestContextWorker_DiscordLocalTerminalDeleteRetiresVectors$"
    fi

    if [[ "$VERIFY_PHASE" == all || "$VERIFY_PHASE" == tests || "$VERIFY_PHASE" == tests-adapters ]]; then
      go test -count=1 -tags "fts5 sqlite_vec" ./internal/api -run "^(TestHandleCLIRunBackupSubcommandAdmission|TestDelegatedCLIRunAdmission|TestAgentVerificationDetailAlternatives|TestOpenAPIDocumentUsesAPISchemaVersion)$"
      go test -count=1 -tags "fts5 sqlite_vec" ./internal/daemonclient -run "^TestEngineGetMessage"
      go test -count=1 -tags "fts5 sqlite_vec" ./internal/mcp -run "^TestSDDDLE009ReadOnlyServeOptionsOmitStatefulTools$"
    fi

    if [[ "$VERIFY_PHASE" == all || "$VERIFY_PHASE" == tests || "$VERIFY_PHASE" == tests-cli ]]; then
      go test -count=1 -tags "fts5 sqlite_vec" ./cmd/msgvault/cmd -run "^(TestImportDiscordObservationsRoutesThroughDaemonCLIRunner|TestSDDDLE(001|009|019).*|TestRebuildCacheAfterDiscordLocalTerminalDelete)$"
    fi

    if [[ "$VERIFY_PHASE" == all || "$VERIFY_PHASE" == build ]]; then
    build_dir=$(mktemp -d /tmp/msgvault-downstream-build.XXXXXX)
    trap "rm -rf \"$build_dir\"" EXIT
    CGO_ENABLED=1 go build \
      -tags "fts5 sqlite_vec" \
      -trimpath \
      -buildvcs=false \
      -o "$build_dir/msgvault" \
      ./cmd/msgvault

    "$build_dir/msgvault" discord-message-history --help >/dev/null
    "$build_dir/msgvault" import-discord-observations --help >/dev/null
    "$build_dir/msgvault" mcp --help | grep -- "--read-only" >/dev/null
    "$build_dir/msgvault" schema-version | grep -Fx 1006301 >/dev/null
    fi
  '

echo "msgvault downstream verification phase $phase passed"
