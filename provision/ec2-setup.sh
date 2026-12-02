#!/usr/bin/env bash
# Deprecated name — tools are installed by the platform root setup.sh.
# Kept so old doc links do not break.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
if [[ -x "${ROOT}/setup.sh" ]]; then
  exec bash "${ROOT}/setup.sh"
fi
echo "Run the project root setup.sh instead (installs go, git, gh, jq)." >&2
exit 1
