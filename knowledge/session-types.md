# Session types and where rules load from

Checked 2026-12-02.

| Session type | Reads claude.ai User Preferences | Reads `~/.claude/CLAUDE.md` | Reads project `CLAUDE.md` |
|---|---|---|---|
| claude.ai Chat | Yes | No | No |
| Claude Code cloud (claude.ai/code, desktop "cloud") | Yes `[Verified]` | No `[Verified]` | Yes `[Verified]` |
| Scheduled task run (cloud, fresh session) | No for one run `[Verified]` 2026-12-05; some runs may `[Inferred]` (see Scheduled tasks) | No `[Inferred]` | Yes `[Inferred]` |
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

## Scheduled tasks
- `[Verified]` 2026-12-05, one-shot diagnostic scheduled task `trig_01L3PQPCNyEiR7SY64jB2ZDE` (run session `cse_01SgRXCb6DYvEaU4uWXFZzu5`; deleted afterwards) created with `create_trigger` from a cloud session (Default environment, no connectors, fresh session per run): the run's own report (model output, the only available evidence) said that its instructions did not include the User Preferences ("# NobiDev AI"). It took no startup steps, loaded no rulebook and showed no warning. `CLAUDE_CODE_REMOTE=true`, working directory `/home/user` (empty), global `user.email=noreply@anthropic.com`.
- `[Verified]` 2026-12-05, log of a run of the scheduled task "Gmail → Sổ Sách" (02:22 UTC): working directory `/home/claude`, permission mode `auto`, tools included `Bash`, `Read` and `mcp__claude-code-remote__add_repo`; it did not try to load the rulebook.
- `[Inferred]` 2026-12-05, from the user's report that hourly scheduled runs keep warning that the rulebook or a runbook is not loaded: some scheduled runs do receive the User Preferences. Which runs receive them, and why, is not documented.
- `[Verified]` 2026-12-05, the user's push notification from the 10:23 UTC run of "Gmail queue processor" (its prompt then started with the R-RULES-13 load line). The run's report (model output) said that it could not load the rulebook because the scheduled task had no GitHub access to `nobidev/claude`, and that the clone returned HTTP 403. The run suggested recreating the task from a chat with the repository attached; `[Inferred]` this may not help: the 09:53 UTC diagnostic task, created from a session with `nobidev/claude` attached, ran with the repository not checked out; whether it could clone was not tested.
- Consequence: R-RULES-13 exempts scheduled tasks that use only connectors and the linked browser and have self-contained prompts from loading the rulebook, and puts a load instruction in other scheduled task prompts.

## Local sessions
- `[Verified]` `CLAUDE.md` and `~/.claude/CLAUDE.md` load at launch. Source: https://code.claude.com/docs/en/memory
- `[Verified]` `/compact` re-reads the project-root `CLAUDE.md`. Source: same page.
- Not documented: whether `--resume` re-reads `CLAUDE.md`. Run `/context` to see which memory files loaded.

## Consequences
- Keep [system-prompt.md](../system-prompt.md) in two places: User Preferences (Chat and cloud sessions) and `~/.claude/CLAUDE.md` on every computer (local sessions).
- Existing sessions do not reload rules on their own. See [runbooks/rollout.md](../runbooks/rollout.md).
