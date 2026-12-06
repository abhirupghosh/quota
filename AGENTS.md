# quota

See `CLAUDE.md` and `docs/projects/001-quota-handoff.md`.

Install: `./install.sh`. Hosts: `~/.config/quota/hosts.json`. Never commit tokens.

## Pre-PR Advisory Checks

GitHub Actions CI checks were intentionally removed on this repository to cut CI spend.
Before opening a pull request, agents **must** run:

```bash
./scripts/pre-pr-check.sh
```

These checks are **advisory**: fix obvious regressions before opening the PR, and report the summary (including any skipped or failing checks) in the PR body. A Claude Code `PreToolUse` hook in `.claude/settings.json` also runs this script automatically on `gh pr create`.
