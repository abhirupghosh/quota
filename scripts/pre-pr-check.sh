#!/usr/bin/env bash
# Advisory pre-PR checks for abhirupghosh/quota (migrated from retired GitHub Actions CI).
# Usage: ./scripts/pre-pr-check.sh [--advisory]
set -uo pipefail

ADVISORY=0
if [[ "${1:-}" == "--advisory" ]]; then ADVISORY=1; fi

ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$ROOT"

PASS=0
FAIL=0
RESULTS=()

run_check() {
  local name="$1"
  local cmd="$2"
  echo "=== [pre-pr] $name ==="
  if bash -eo pipefail -c "$cmd"; then
    PASS=$((PASS + 1))
    RESULTS+=("PASS: $name")
  else
    FAIL=$((FAIL + 1))
    RESULTS+=("FAIL: $name")
  fi
}

run_check "gofmt check" 'out="$(gofmt -l .)"; if [ -n "$out" ]; then echo "Unformatted:"; echo "$out"; exit 1; fi'
run_check "go vet" 'go vet ./...'
run_check "go test" 'go test ./...'
run_check "go build" 'go build ./cmd/quota'
run_check "Shell syntax" 'bash -n install.sh uninstall.sh && sh -n plugin/quota.180s.sh'

echo ""
echo "=== Pre-PR Advisory Summary ($PASS passed, $FAIL failed) ==="
for r in "${RESULTS[@]}"; do echo "  $r"; done
if [[ "$FAIL" -gt 0 && "$ADVISORY" -eq 0 ]]; then exit 1; fi
exit 0
