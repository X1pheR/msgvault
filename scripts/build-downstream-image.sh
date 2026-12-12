#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root"

version=${MSGVAULT_DOWNSTREAM_VERSION:-v0.27.0-x1pher.1}
image=${MSGVAULT_IMAGE:-msgvault:0.27.0-x1pher.1-candidate}

if [[ "$version" != "v0.27.0-x1pher.1" ]]; then
  echo "unexpected downstream version: $version" >&2
  exit 1
fi

commit=$(git rev-parse --verify HEAD)
test -z "$(git status --porcelain --untracked-files=no)" || { echo "candidate source must be committed and clean" >&2; exit 1; }

build_date=${MSGVAULT_BUILD_DATE:-$(date -u +%Y-%m-%dT%H:%M:%SZ)}

docker build \
  --build-arg "VERSION=$version" \
  --build-arg "COMMIT=$commit" \
  --build-arg "BUILD_DATE=$build_date" \
  --tag "$image" \
  .

docker run --rm --network none "$image" import-discord-observations --help >/dev/null
docker run --rm --network none "$image" discord-message-history --help >/dev/null
docker run --rm --network none "$image" mcp --help | grep -- '--read-only' >/dev/null
docker run --rm --network none "$image" version | grep "^msgvault $version$" >/dev/null

echo "built and contract-checked $image"
