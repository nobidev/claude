# Maintaining this rulebook

- This repository is the rulebook for all NobiDev Claude sessions.
  - Every change counts as major (R-REVIEW-1): it gets an independent review before the commit approval request.
  - Every commit and push needs the user's explicit approval (R-PERM-3).
- Every change to `rules/`, `system-prompt.md`, `scripts/`, `runbooks/` or `knowledge/`:
  1. Bump `VERSION` (`YYYY.MM.DD.N`; N restarts at 1 each day).
  2. Add a `CHANGELOG.md` entry: version, date, the files and rule IDs added/changed/removed, and the reason.
  3. Update the rule index in `README.md` if files or ID prefixes change.
  4. If `system-prompt.md` changed, tell the user to re-paste it (see `runbooks/rollout.md`).
- Rule IDs are stable. Never renumber or reuse an ID. Mark removed rules as `Removed in <version>`.
- A rule change must never remove an approval requirement listed in `system-prompt.md` (R-RULES-9).
- Knowledge entries state the date, a `[Verified]`/`[Inferred]` tag and the source.
- English only. Commits follow R-GIT. Run `scripts/check-ai-attribution.sh` before every push.
- GitHub branch protection and rulesets are not available for this private repository on the current plan (`[Verified]` 2026-12-02, API 403 "Upgrade to GitHub Pro"). So only the user's review and R-RULES-9 guard `main`.
