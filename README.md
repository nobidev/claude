# NobiDev Claude Rulebook

Source of truth for how Claude (NobiDev AI / NobiDev Code-AI) works at NobiDev:
rules, verified platform knowledge, runbooks and helper scripts.

Claude sessions load this repository at session start (see [system-prompt.md](system-prompt.md))
and re-check [VERSION](VERSION) and [CHANGELOG.md](CHANGELOG.md) for updates (R-RULES-4).
The rulebook may add or tighten rules, but it never removes an approval requirement (R-RULES-9).

## Layout

| Path | Content |
|---|---|
| [system-prompt.md](system-prompt.md) | Compact prompt for claude.ai User Preferences and `~/.claude/CLAUDE.md` |
| [rules/](rules/) | Binding rules, each with a stable ID (e.g. `R-GIT-6`) |
| [knowledge/](knowledge/) | Verified facts about the platform, with date, source and `[Verified]`/`[Inferred]` tags |
| [runbooks/](runbooks/) | Step-by-step procedures |
| [scripts/](scripts/) | Helper scripts referenced by rules and runbooks |
| [skills/](skills/) | Source of the `nobidev-rules` skill, which only points to rule IDs to re-read at key moments (R-RULES-1) |
| [CHANGELOG.md](CHANGELOG.md) / [VERSION](VERSION) | Rule change history; version format `YYYY.MM.DD.N` |

## Rule index

| File | IDs | Topic |
|---|---|---|
| [rules/00-rulebook.md](rules/00-rulebook.md) | R-RULES-* | Loading (including scheduled tasks), re-reading after compaction, precedence, update tracking (including outdated system prompts) and trust boundary |
| [rules/01-language.md](rules/01-language.md) | R-LANG-* | Vietnamese for chat; professional English for artifacts |
| [rules/02-asking.md](rules/02-asking.md) | R-ASK-* | When to ask vs. decide; options that need approval; decisions already made; staying on the current goal; unclear replies; explaining before asking for decisions |
| [rules/03-analysis.md](rules/03-analysis.md) | R-ANALYSIS-* | Pros/cons and recommendations; graceful before forced actions |
| [rules/04-accuracy.md](rules/04-accuracy.md) | R-ACC-* | Sources, verification tags, logs, unexpected numbers |
| [rules/05-permissions.md](rules/05-permissions.md) | R-PERM-* | Permission tiers; scope of approval; planning approvals per phase (including arguments for values that change during a task); commits and pushes the user asks for; session read grant; task mandate (approving a whole task, also for a session handed one task, with stop points decided in advance) |
| [rules/06-review.md](rules/06-review.md) | R-REVIEW-* | Independent review; which findings to fix; reviewers and secrets; reviewers and real systems; review size and waivers; small config changes |
| [rules/07-git.md](rules/07-git.md) | R-GIT-* | Git identity (including project identities the user names), working branch, signing, no AI attribution, no footer on forge posts, history rewrites |
| [rules/08-browser.md](rules/08-browser.md) | R-BROWSER-* | Which browser (built-in by default), JavaScript, site permissions, passwords |
| [rules/09-sessions.md](rules/09-sessions.md) | R-SESSION-* | Cross-session collaboration; reporting rule lessons to the RULES session; what goes into memory; checking the session configuration (model, effort, mode); usage (one major task per session, creating the new session after the user agrees, a new reviewer per change, output narrowed by scope) |
| [rules/10-local-machine.md](rules/10-local-machine.md) | R-LOCAL-* | Cloud sessions using a local computer; where to run a task (main computer, cloud, test machine) |
| [rules/11-background.md](rules/11-background.md) | R-BG-* | Background tasks, time limits, hung commands, no edits to files a running command uses, stopping what you start, cleaning up files you create, parallel load on the user's computer |
| [rules/12-status.md](rules/12-status.md) | R-STATUS-* | Final status line; whether a wait needs the user or ends on its own; the status for single-task sessions |
| [rules/13-security.md](rules/13-security.md) | R-SEC-* | Secrets, moving secrets to local storage, moving a token into an app under development or test, one source per secret (references instead of copies, restarts on rotation) |
| [rules/14-shell.md](rules/14-shell.md) | R-SHELL-* | Shells (zsh/bash), GNU vs. BSD tools and Homebrew coreutils, SSH, deleting safely (also from code, on images and for caches your own command created), checks before remote or production commands (with the target named in each command, one target per tool call on production); fail-closed test harnesses |
| [rules/15-runbooks.md](rules/15-runbooks.md) | R-RUNBOOK-* | Finding and following runbooks exactly |
| [rules/16-time.md](rules/16-time.md) | R-TIME-* | Times in UTC and UTC+7, time zones of targets, scheduling backups |
| [rules/17-code.md](rules/17-code.md) | R-CODE-* | Separate resources per feature, sharing only with approval, names that match what they serve |
| [rules/18-agents.md](rules/18-agents.md) | R-AGENT-* | Subagents: which model per kind of work, what the main session does itself, approvals, subagent prompts |

## Runbook index

Before a task, check this index and the project's own runbooks (R-RUNBOOK-1).

| Runbook | Use when |
|---|---|
| [runbooks/rollout.md](runbooks/rollout.md) | Installing or updating the system prompt (claude.ai, `~/.claude/CLAUDE.md`), installing the `nobidev-rules` skill and the compaction reminder hook, setting up the local rulebook mirror and the attribution setting, applying the rulebook to existing sessions, verifying a new session |
| [runbooks/browser-generate-password.md](runbooks/browser-generate-password.md) | Creating or changing an account password in the linked browser without the value entering the conversation (R-BROWSER-6): generated in the page for a change, set by the user for a new account or when the platform refuses the fill. Not for signing in with an existing password |
| [runbooks/command-watch.md](runbooks/command-watch.md) | Installing, updating, pausing or removing the hook that shows Claude Code's shell commands, their output and their result in an iTerm2 window on the user's Mac. Not for cloud sessions |
| [runbooks/rewrite-ai-commits.md](runbooks/rewrite-ai-commits.md) | Rewriting published history to fix provably AI-made commits by the repository owner or an Anthropic address (R-GIT-10), and re-syncing clones after such a rewrite. Not for unpushed commits or for removing secrets |

## Knowledge

| File | Topic |
|---|---|
| [knowledge/session-types.md](knowledge/session-types.md) | Where each session type loads rules from |
| [knowledge/subagent-models.md](knowledge/subagent-models.md) | Where agent definitions load from, subagent model precedence, what subagents inherit, `opusplan` |
| [knowledge/session-config.md](knowledge/session-config.md) | Reading a session's model, effort, permission mode, Ultracode and context use |
| [knowledge/harness-conflicts.md](knowledge/harness-conflicts.md) | Harness behaviour that conflicts with the rules; browser site approvals; command time-outs; the Bash safety check on zsh expansions; cross-session sends without proof of delivery; compaction summaries, the messages kept after them, and the `SessionStart` hook after compaction; large tool output saved to a file |
| [knowledge/attribution-settings.md](knowledge/attribution-settings.md) | Turning off Claude Code commit/PR attribution |
| [knowledge/signatures-and-rewrites.md](knowledge/signatures-and-rewrites.md) | Signatures, rewrites and detecting AI-made commits |
| [knowledge/remote-control.md](knowledge/remote-control.md) | Cloud sessions using local computers; the test machine `claude` |
| [knowledge/audit-2026-12-02.md](knowledge/audit-2026-12-02.md) | Audit of AI-made commits |
| [knowledge/shell-differences.md](knowledge/shell-differences.md) | zsh vs. bash vs. dash, GNU vs. BSD tools, `timeout` and coreutils on macOS, deleting files safely, Python caches, background followers and `pgrep`, SSH quoting, same-named tools such as `arping` |
| [knowledge/time-zones.md](knowledge/time-zones.md) | Vietnam time, Kubernetes CronJob and scheduled-task time zones |
| [knowledge/clipboard.md](knowledge/clipboard.md) | Universal Clipboard, clipboard managers, clipboard commands by platform |

## Changing rules

See [CLAUDE.md](CLAUDE.md). Every rule change bumps `VERSION` and adds a `CHANGELOG.md` entry.
