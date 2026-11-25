#!/usr/bin/env bash
# Verifies the compiled daemon, not just the selected upstream version.
set -euo pipefail

if (($# != 1)) || [[ ! -f "${1:-}" ]]; then
  echo "usage: $0 /path/to/libtailscaled.so" >&2
  exit 2
fi
binary=$1
command -v strings >/dev/null || { echo "strings is required" >&2; exit 2; }

failed=0
for required in \
  'androidbin: no outbound routes found' \
  'TS_LOCAL_PORT_MAP'; do
  if ! strings "$binary" | grep -F -- "$required" >/dev/null; then
    echo "FAIL: $binary is missing required support: $required" >&2
    failed=1
  fi
done
((failed == 0)) || exit 1

echo "PASS: standalone Android netmon fallback and local port mapping are linked into $binary"
