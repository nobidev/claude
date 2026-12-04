# Session types and where rules load from

Checked 2026-12-02.

| Session type | Reads claude.ai User Preferences | Reads `~/.claude/CLAUDE.md` | Reads project `CLAUDE.md` |
|---|---|---|---|
| claude.ai Chat | Yes | No | No |
| Claude Code cloud (claude.ai/code, desktop "cloud") | Yes `[Verified]` | No `[Verified]` | Yes `[Verified]` |
| Claude Code local CLI / Remote Control ("bridge") | No `[Inferred]` (not documented) | Yes `[Verified]` | Yes `[Verified]` |

## Cloud sessions
- `[Verified]` A cloud session's context contains the User Preferences text. Observed in a cloud session on 2026-12-02.
- `[Verified]` Preferences load when the session starts. A running session keeps the old text after Preferences are edited.
- `[Inferred]` After a container restart, a session may load the new Preferences, but this is not documented.
- `[Verified]` The user-level `~/.claude/CLAUDE.md` and `~/.claude/settings.json` are not used in cloud sessions. Source: https://code.claude.com/docs/en/cloud-environments and https://code.claude.com/docs/en/settings
- `[Verified]` The container is ephemeral: anything written under `~` is lost.
- `[Verified]` A container's default git config:
  - `user.name=Claude`, `user.email=noreply@anthropic.com`;
  - an SSH signing key at `/home/claude/.ssh/commit_signing_key.pub`, with `gpg.format=ssh`;
  - `commit.gpgsign=false`.
- `[Verified]` The variable `CLAUDE_CODE_REMOTE=true` identifies a cloud session.

## Local sessions
- `[Verified]` `CLAUDE.md` and `~/.claude/CLAUDE.md` load at launch. Source: https://code.claude.com/docs/en/memory
- `[Verified]` `/compact` re-reads the project-root `CLAUDE.md`. Source: same page.
- Not documented: whether `--resume` re-reads `CLAUDE.md`. Run `/context` to see which memory files loaded.

## Consequences
- Keep [system-prompt.md](../system-prompt.md) in two places: User Preferences (Chat and cloud sessions) and `~/.claude/CLAUDE.md` on every computer (local sessions).
- Existing sessions do not reload rules on their own. See [runbooks/rollout.md](../runbooks/rollout.md).
