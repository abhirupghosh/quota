#!/usr/bin/env bash
# Advisory PreToolUse hook for Claude Code: runs ./scripts/pre-pr-check.sh once per HEAD SHA
# before `gh pr create` and attaches the pass/fail summary as advisory context.
set -uo pipefail

INPUT="$(cat 2>/dev/null || true)"
CMD="$(python3 -c '
import json, sys
try:
    d = json.loads(sys.stdin.read() or "{}")
    print((d.get("tool_input") or {}).get("command", ""))
except Exception:
    print("")
' <<< "$INPUT")"

# Fast-path exit for every non-PR Bash call
case "$CMD" in
  *"gh pr create"*) ;;
  *) exit 0 ;;
esac

ROOT="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
SCRIPT="$ROOT/scripts/pre-pr-check.sh"
[ -x "$SCRIPT" ] || exit 0

SHA="$(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null || echo nosha)"
REPO_KEY="$(basename "$ROOT" | tr -cd '[:alnum:]._-')"
CACHE="/tmp/pre-pr-check-${REPO_KEY}-${SHA}.log"

if [ ! -f "$CACHE" ]; then
  (cd "$ROOT" && "$SCRIPT" --advisory) > "$CACHE" 2>&1 || true
fi

SUMMARY="$(tail -n 40 "$CACHE" 2>/dev/null || true)"
python3 -c '
import json, sys
summary = sys.stdin.read().strip()
msg = (
    "Advisory pre-PR check output (CI checks were retired on this repo; "
    "note any failures in the PR description):\n\n" + summary
)
print(json.dumps({
    "hookSpecificOutput": {
        "hookEventName": "PreToolUse",
        "additionalContext": msg,
    }
}))
' <<< "$SUMMARY"
exit 0
