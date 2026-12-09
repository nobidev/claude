# Maintaining this rulebook

- This repository is the rulebook for all NobiDev Claude sessions.
  - Every change counts as major (R-REVIEW-1): it gets an independent review before the commit approval request.
  - Every commit and push needs the user's explicit approval (R-PERM-3).
- Every change to `rules/`, `system-prompt.md`, `scripts/`, `runbooks/`, `knowledge/` or `skills/`:
  1. Bump `VERSION` (`YYYY.MM.DD.N`; N restarts at 1 each day).
  2. Add a `CHANGELOG.md` entry: version, date, the files and rule IDs added/changed/removed, and the reason.
  3. Update the rule index in `README.md` if files or ID prefixes change.
  4. If `system-prompt.md` changed, tell the user to re-paste it (see `runbooks/rollout.md`), once, in the message that reports the push. Do not repeat the reminder unless the user asks or a check under R-RULES-4 ("Re-paste requests") shows that the installed copy differs.
  5. If `skills/nobidev-rules/SKILL.md` changed, tell the user to re-upload it (see `runbooks/rollout.md`), once, in the message that reports the push. The skill only points to rule IDs: when rule IDs or files change, check that its table still names the right ones.
- Rule IDs are stable. Never renumber or reuse an ID. Mark removed rules as `Removed in <version>`.
- A rule change must never remove an approval requirement listed in `system-prompt.md` (R-RULES-9).
- Knowledge entries state the date, a `[Verified]`/`[Inferred]` tag and the source.
- English only. Commits follow R-GIT. Run `scripts/check-ai-attribution.sh` before every push.
- GitHub branch protection and rulesets are not available for this private repository on the current plan (`[Verified]` 2026-12-02, API 403 "Upgrade to GitHub Pro"). So only the user's review and R-RULES-9 guard `main`.
