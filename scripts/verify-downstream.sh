#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
toolchain="golang:1.27.4-bookworm@sha256:4fa7c968ba93f1635670522dbb01a2c78150443e1385746924566079f36570ea"

mod_cache="msgvault-v027-downstream-go-mod-cache"
build_cache="msgvault-v027-downstream-go-build-cache"
available_kib=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
if [[ ${available_kib:-0} -lt 10485760 ]]; then
  echo "Use a validation host with at least 10 GiB available memory (not Home)." >&2; exit 1
fi

docker volume create "$mod_cache" >/dev/null
docker volume create "$build_cache" >/dev/null

docker run --rm \
  --cpus=3 --memory=8g --memory-swap=8g --pids-limit=256 --env GOMAXPROCS=2 --env GOGC=35 --env GOMEMLIMIT=6GiB --env GOFLAGS="-p=1 -trimpath -buildvcs=false" \
  --mount "type=bind,src=$root,dst=/src,readonly" \
  --mount "type=volume,src=$mod_cache,dst=/go/pkg/mod" \
  --mount "type=volume,src=$build_cache,dst=/root/.cache/go-build" \
  --workdir /src \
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
      internal/discord/importer.go
      internal/discord/observation_lifecycle_test.go
      cmd/msgvault/cmd/discord_local_history.go
      cmd/msgvault/cmd/discord_local_history_test.go
    )

    unformatted=$(gofmt -l "${go_files[@]}")
    if [[ -n "$unformatted" ]]; then
      printf "gofmt required for:\n%s\n" "$unformatted" >&2
      exit 1
    fi

    packages=(
      ./internal/discord
      ./cmd/msgvault/cmd
      ./internal/api
      ./internal/mcp
      ./internal/store
    )

    go vet -tags "fts5 sqlite_vec" "${packages[@]}"

    go test -count=1 -tags "fts5 sqlite_vec" ./internal/discord -run "^(TestSDDDLE001LocalObservationSourceTypeAndMessageType|TestSDDDLE002003SourceIdentifierAndScopeValidation|TestImportObservationsArchivesLocalDiscordFactsWithoutProviderAPI|TestSDDDLE005AccountScopedDMAndGroupDMConversationTypes|TestImportObservationsInterruptedReplayConverges|TestImportObservationsRejectsMalformedInput|TestSDDDLE003004RejectsMissingOrMismatchedEmbeddedSourceIdentity)$"
    go test -count=1 -tags "fts5 sqlite_vec" ./cmd/msgvault/cmd -run "^(TestImportDiscordObservationsRoutesThroughDaemonCLIRunner|TestSDDDLE001NativeDiscordResolverExcludesLocalObservationSources|TestSDDDLE009ApplyMCPReadOnlyDropsStatefulCapability|TestSDDDLE009MCPCommandExposesReadOnlyFlag)$"
    go test -count=1 -tags "fts5 sqlite_vec" ./internal/sourceprovenance
    go test -count=1 -tags "fts5 sqlite_vec" ./internal/api -run "^(TestHandleCLIRunBackupSubcommandAdmission|TestDelegatedCLIRunAdmission|TestAgentVerificationDetailAlternatives|TestOpenAPIDocumentUsesAPISchemaVersion)$"
    go test -count=1 -tags "fts5 sqlite_vec" ./internal/daemonclient -run "^TestEngineGetMessage"
    go test -count=1 -tags "fts5 sqlite_vec" ./internal/mcp -run "^TestSDDDLE009ReadOnlyServeOptionsOmitStatefulTools$"
    go test -count=1 -tags "fts5 sqlite_vec" ./internal/store -run "^(TestSDDDLE013DiscordLocalExportKeepsDiscordParentAndAuthorSemantics|TestSchemaVersionContract|TestSchemaVersionSQLiteFutureArchive|TestSchemaVersionMalformedAndFuture)$"

    go test -count=1 -tags "fts5 sqlite_vec" ./internal/discord -run "^TestSDDDLE(017019|019|020|022)"
    go test -count=1 -tags "fts5 sqlite_vec" ./cmd/msgvault/cmd -run "^TestSDDDLE019"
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
  '

echo "msgvault downstream verification passed"
