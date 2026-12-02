#!/usr/bin/env bash
# Back-compat wrapper — use bootstrap.sh (no GitHub templates).
exec "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/bootstrap.sh" "$@"
