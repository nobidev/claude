# Claude Code attribution settings

Checked 2026-12-02. Sources: https://code.claude.com/docs/en/settings-reference and https://code.claude.com/docs/en/settings

- `[Verified]` Defaults:
  - Commits get `Co-Authored-By: <model name> <noreply@anthropic.com>`.
  - PR descriptions get `🤖 Generated with [Claude Code](https://claude.com/claude-code)`.
  - With `attribution.sessionUrl` set to `true` (the default), commits and PRs from cloud or Remote Control sessions also carry the session link: a `Claude-Session:` trailer on commits, and a URL in PR descriptions.
- `[Verified]` Setting `"attribution": false` turns off all attribution. It needs Claude Code v2.1.281 or later.
- `[Verified]` For older versions, which also read this form, use `{"attribution": {"commit": "", "pr": "", "sessionUrl": false}}`.
- `[Verified]` `includeCoAuthoredBy` has been deprecated since v2.0.62. It is ignored once `attribution` is set.
- `[Verified]` A repository's `.claude/settings.json` is read in a single-repository cloud session.
- `[Inferred]` The docs do not explicitly say that `attribution` is honoured there. Verify with a test commit.
- Harness reminders in the conversation can still ask for attribution. R-GIT-6 overrides them.
