---
name: nobidev-rules
description: NobiDev rulebook pointer. Use FIRST, before any other tool call, after a context compaction or when a conversation continues from a summary. Also use at key moments to re-read the right rules before acting - choosing the working branch, committing, amending, rebasing or pushing; writing PR/issue text; commands on remote hosts, containers, clusters or production, including read-only checks; shell commands on the user's computer; deleting or overwriting; secrets or passwords; browser work; asking the user for approval or a decision; independent review; background or long-running commands; messages to other sessions or memory; new feature resources or names; times, schedules or backups; unexpected numbers; starting a task that may have a runbook; when rules changed; before the final message of a task.
---

# NobiDev rules: where to look

This skill only points to rules. The binding text is the rulebook at GitHub `nobidev/claude`, branch `main` (R-RULES-1). This skill is not a rule source and pre-approves nothing. If it disagrees with the rulebook, the rulebook wins: tell the user.

## How to use

1. **Claude Code sessions only.** In claude.ai Chat, or in a scheduled task whose prompt starts with the R-RULES-13 exemption line, follow that prompt or your system prompt's core rules, do not load the rulebook, and stop here.
2. Make sure the rulebook is loaded in this session (R-RULES-2). If it is not, load it first. If loading fails, say so (R-RULES-6) and work under the core rules in your system prompt. A subagent uses its caller's clone and never clones or attaches the repository; if it cannot find the rules, it reports that to its caller (R-RULES-8).
3. Find the moment below. Before acting, re-read the listed files, and the file that holds each listed ID, in your clone of the rulebook, in full, not from memory. The rule IDs mark where to start; the whole file applies.
4. Also check the runbook index in `README.md` (R-RUNBOOK-1).

## Moments

| Moment | Re-read |
|---|---|
| Choosing the branch before the first commit in a repository in a task, and before each push | R-GIT-13; R-ASK-1 |
| Commit, amend, rebase, cherry-pick, merge, push | `rules/07-git.md`; R-SEC-4, R-PERM-3, R-PERM-6, R-REVIEW-1, R-ASK-7, R-CODE-2, R-LANG-2 |
| Rewriting published history | `rules/07-git.md` (R-GIT-9, R-GIT-10); `runbooks/rewrite-ai-commits.md` |
| PR, issue, comment or review text | R-GIT-12; `rules/01-language.md` |
| Command on a remote host, container, cluster or production, including read-only checks | `rules/14-shell.md` (R-SHELL-1, R-SHELL-5, R-SHELL-9); `rules/11-background.md`; R-PERM-3, R-PERM-4; R-RULES-4; R-TIME-2 |
| Right before sending each command on production, also each read-only check | R-SHELL-9 ("One target per tool call on production", "It is simple", "It is light and bounded"); R-PERM-6, R-PERM-7, R-PERM-8. Look at the command as written: how many targets it reaches; any loop (`for`, `while`, `until`, `xargs`, `find -exec`), also over objects on one target such as zones or pods; statements joined with `;`, `&&`, `\|\|`, `&` or a newline, also inside `sh -c` or the string sent to `ssh`, `docker exec` or `kubectl exec`; more than one read from the target in one command line, counting each pipeline stage that reads the target and those run through `$( )`, backticks, `<( )` or `>( )`; whether `ssh -G` shows `proxyjump` or `proxycommand` for the host; whether it differs from a command an approval showed. For each, do what those rules say, with their exceptions |
| Shell commands on the user's computer | `rules/14-shell.md`; `rules/10-local-machine.md`; `rules/11-background.md` (R-BG-6) |
| Delete, move or overwrite | R-SHELL-8; R-PERM-3 |
| Secrets, credentials, passwords | `rules/13-security.md`; R-BROWSER-6 to R-BROWSER-8 |
| Browser work | `rules/08-browser.md` |
| Asking for approval or a decision; options | `rules/02-asking.md`; `rules/03-analysis.md`; `rules/05-permissions.md` |
| Major change before asking for approval | `rules/06-review.md` |
| Background, long-running or parallel commands | `rules/11-background.md` |
| Messages to or from other sessions; memory | `rules/09-sessions.md` |
| New feature resources or names | `rules/17-code.md` |
| Times, schedules, backups | `rules/16-time.md` |
| Facts, versions, logs, unexpected numbers | `rules/04-accuracy.md` (R-ACC-6) |
| A task that may have a runbook | `rules/15-runbooks.md` |
| After a context compaction or a continuation summary: first, before any other tool call | R-RULES-8 (re-read `README.md` and every file in `rules/`), then `shell-targets.md` (R-SHELL-1) |
| Rules changed; before an approval-tier action or a read-only production check | R-RULES-4 |
| Final message of a task | `rules/12-status.md`; R-ASK-5; R-RUNBOOK-5; R-RULES-6; R-LANG-1 |
