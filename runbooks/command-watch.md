# Command watch: show Claude Code's shell commands in an iTerm2 window

The hook script [scripts/command-watch-hook.sh](../scripts/command-watch-hook.sh) lets the user watch, in a terminal window, each shell command that Claude Code runs on their Mac, with its output and its result.

## When to use it

- **Use it** to install, update, pause or remove the command watch on one of the user's Macs, when the user asks for it.
- **Do not use it** for cloud sessions: user hooks in `~/.claude/settings.json` apply only to Claude Code on that computer (the CLI, the desktop app's Claude Code sessions and the IDE extensions), and the script does nothing when `$CLAUDE_CODE_REMOTE` is `true`. Do not use it to run commands in a terminal: Claude Code has no setting that runs its Bash tool in iTerm2 or tmux (`[Verified]` 2026-12-19, code.claude.com/docs/en/settings.md, its full list of keys, and hooks.md); `teammateMode` with tmux or iTerm2 shows agent-team members, and `defaultShell` covers only `!` commands.

## What it shows, and its limits

- One entry per Bash tool call in `~/.claude/command-watch/commands.log`, followed in an iTerm2 window attached to the tmux session `claude-watch` (on its own socket, `~/.claude/command-watch/tmux.sock`):
  - `START`: time, session (first 8 characters of its ID), agent (`main`, or the subagent type), working directory, the description and the command;
  - `DONE (succeeded)`: standard output and standard error; `DONE (interrupted)` for an interrupted call; `DONE (started in the background ...)` for a background command, whose output the window does not show;
  - `FAILED`: the error text, which starts with `Exit code N`.

  A `START` with no `DONE` or `FAILED` for the same call is a command that was denied or cancelled, or is still running. Each command and output is cut to 200 lines and 20,000 bytes, and control characters other than tab and newline are removed. At 5 MB the log moves to `commands.log.1`, replacing the older copy.
- Hook facts (`[Verified]` 2026-12-19, code.claude.com/docs/en/hooks.md): `PreToolUse` receives `tool_input.command`; `PostToolUse` receives `tool_response` with `stdout`, `stderr` and `interrupted`, and no exit code; a failed call fires `PostToolUseFailure` with `error` instead; a permission denial fires `PreToolUse` only; hooks also run for subagents' tool calls; `"async": true` runs a hook without blocking the tool call.
- Output appears when the command ends, not while it runs. Entries from parallel calls can appear out of order. Other tools (Edit, Write, MCP tools) are not shown.
- Claude Code reloads hook changes in `settings.json` while sessions run (code.claude.com/docs/en/settings.md, "When edits take effect", checked 2026-12-19, `[Verified]`), so step 5 starts the watch for every running session on the Mac at once. `[Inferred]`: interactive sessions run user hooks only in folders whose workspace trust dialog was accepted, and no hook runs when `disableAllHooks` is set (`runbooks/rollout.md`, step 2.4).
- **Secrets.** The log and the window hold the same commands and output as the session transcripts under `~/.claude/projects/`, which also stay on this computer; but transcripts are removed after `cleanupPeriodDays` (30 days by default), while the log is only rotated by size. The log directory is mode 700 and the log mode 600. Treat the window like the transcript: hide it when sharing the screen. Sessions do not read the log's entries unless the user asks (R-SEC-2); the checks below only count lines or print the script's own notes.
- **The watch is the user's.** The tmux session `claude-watch` and its `tail -F` keep running after a Claude Code session ends; the user asked for that. The session that runs step 4 started them, so under R-BG-5's exception for processes the user asked to keep running, it names in its final message the tmux session, its socket, the server's PID (`tmux -S "$HOME/.claude/command-watch/tmux.sock" display-message -p '#{pid}'`), the log path and the stop command below, together with the `settings.json.bak.*` backups it made and any `settings.json.new` left by an aborted step (R-BG-5, "Clean up files you create"). Other sessions never stop them (R-BG-5, "Never stop a process you did not start"); a session stops them only when the user asks.

## Rules and approvals

- Read the script in full before its first run (R-RULES-11).
- Installing `jq` or `tmux` is a package install; copying the script, running its test (which starts the persistent tmux session and opens iTerm2) and changing `~/.claude/settings.json` are config changes. Each needs the user's approval (R-PERM-3): step 2, steps 3 and 4 together, and step 5. Removing is a config change and a delete.
- Run every step on the Mac itself: in a local session, or from a cloud session through `_host` after attaching a folder (R-LOCAL-1). Check the target first (R-SHELL-1). The commands use process substitution, which works in bash and zsh.

## Prerequisites

- macOS with iTerm2 installed as `/Applications/iTerm.app`.
- `jq` and `tmux`, on `PATH` or in `/usr/bin`, `/opt/homebrew/bin` or `/usr/local/bin`.
- A home directory and tmux path made only of letters, digits and `/._-` (otherwise the script logs but opens no window).
- The local rulebook mirror `~/.claude/nobidev-claude` at the loaded `VERSION` (R-RULES-2).

## Steps

1. **Check the tools** (read-only):
   ```bash
   command -v jq tmux; ls -d /Applications/iTerm.app; /bin/bash --version | head -n 1
   ```
2. **Install what is missing** (approval, R-PERM-3), for example `brew install jq tmux`, naming only the missing packages. Verify with step 1.
3. **Install a pinned copy** of the script (approval for steps 3 and 4 together, R-PERM-3). The hook runs this copy, never the mirror, which changes on every rulebook update. Read the mirror's copy in full first (R-RULES-11), at the loaded `VERSION`. If `~/.claude/hooks/command-watch-hook.sh` already exists, this overwrites it: show `shasum -a 256` of the existing copy in the approval request (R-SHELL-8).
   ```bash
   mkdir -p "$HOME/.claude/hooks" && command cp -- "$HOME/.claude/nobidev-claude/scripts/command-watch-hook.sh" "$HOME/.claude/hooks/command-watch-hook.sh.new" && chmod 700 "$HOME/.claude/hooks/command-watch-hook.sh.new" && command mv -f -- "$HOME/.claude/hooks/command-watch-hook.sh.new" "$HOME/.claude/hooks/command-watch-hook.sh" && shasum -a 256 "$HOME/.claude/nobidev-claude/scripts/command-watch-hook.sh" "$HOME/.claude/hooks/command-watch-hook.sh"
   ```
   Verify: both hashes printed are equal.
4. **Test by hand.** It writes only under `~/.claude/command-watch`, starts the tmux session `claude-watch` and opens iTerm2:
   ```bash
   log="$HOME/.claude/command-watch/commands.log"; n0=$(grep -c 'call nualtes[t]$' "$log" 2>/dev/null); printf '%s' '{"session_id":"manual-test","cwd":"/tmp","hook_event_name":"PreToolUse","tool_name":"Bash","tool_use_id":"toolu_manualtest","tool_input":{"command":"echo command-watch test","description":"Manual test"}}' | /bin/bash "$HOME/.claude/hooks/command-watch-hook.sh"; echo "exit=$?"; n1=$(grep -c 'call nualtes[t]$' "$log" 2>/dev/null); echo "new=$(( ${n1:-0} - ${n0:-0} ))"; tail -n 20 "$HOME/.claude/command-watch/commands.log" | grep -cE '^[0-9-]{10} [0-9:]{8} [-+][0-9]{4}  command-watch: '
   ```
   Verify: `exit=0`; `new=1` (the bracket in the pattern keeps the logged text of this command from matching); the last count is 0 (the script wrote no note); an iTerm2 window opens attached to `claude-watch` and shows the `START` entry. The first time, macOS may ask whether the app that ran the command may control iTerm2 (Automation), and a cold start of iTerm2 may also open its default window (`[Inferred]`). If the second count is not 0, see "When a step fails".
5. **Add the hooks** to `~/.claude/settings.json` (approval, R-PERM-3; the request says that running sessions start logging at once and the window may open).
   1. Check what is there (read-only). It prints how many command-watch entries each of the three events has:
      ```bash
      jq '[.hooks.PreToolUse, .hooks.PostToolUse, .hooks.PostToolUseFailure | (. // []) | map(select(any(.hooks[]?; (.command // "") | contains("command-watch-hook.sh")))) | length]' "$HOME/.claude/settings.json"
      ```
      `[0,0,0]`: go on. `[1,1,1]`: already installed; skip step 5. Anything else, or an error: stop and ask. If the file does not exist, ask the user before creating it with only these entries.
   2. Back up the file and write the merged copy next to it, then show what changes. The `jq` program appends one entry to each of the three arrays and never replaces an existing array or hook (`runbooks/rollout.md`, step 2.4). The command stops if the file is a symbolic link; then ask:
      ```bash
      f="$HOME/.claude/settings.json" && [ -f "$f" ] && [ ! -L "$f" ] && command cp -p -- "$f" "$f.bak.$(date +%Y%m%d%H%M%S)" && jq --arg cmd '/bin/bash "$HOME/.claude/hooks/command-watch-hook.sh"' '.hooks //= {} | reduce ("PreToolUse", "PostToolUse", "PostToolUseFailure") as $e (.; .hooks[$e] = ((.hooks[$e] // []) + [{"matcher": "Bash", "hooks": [{"type": "command", "command": $cmd, "async": true}]}]))' "$f" > "$f.new" && { cmp -s <(jq -S 'del(.hooks)' "$f") <(jq -S 'del(.hooks)' "$f.new") && echo rest-unchanged; diff -U0 <(jq -S '.hooks // {}' "$f") <(jq -S '.hooks' "$f.new"); }
      ```
      Verify: it prints `rest-unchanged`, and the diff only adds the three entries (a `}` line that gains a comma is part of the addition). `diff` exits 1 when it shows differences; that is expected.
   3. In a later call, write it only if the file has not changed since, then check:
      ```bash
      f="$HOME/.claude/settings.json" && jq --arg cmd '/bin/bash "$HOME/.claude/hooks/command-watch-hook.sh"' '.hooks //= {} | reduce ("PreToolUse", "PostToolUse", "PostToolUseFailure") as $e (.; .hooks[$e] = ((.hooks[$e] // []) + [{"matcher": "Bash", "hooks": [{"type": "command", "command": $cmd, "async": true}]}]))' "$f" | cmp -s - "$f.new" && cat "$f.new" > "$f" && command rm -f -- "$f.new" && jq '[.hooks.PreToolUse, .hooks.PostToolUse, .hooks.PostToolUseFailure | (. // []) | map(select(any(.hooks[]?; (.command // "") | contains("command-watch-hook.sh")))) | length]' "$f"
      ```
      Verify: it prints `[1,1,1]`. If it prints nothing, the file changed after step 5.2: repeat step 5.2. `cat` writes through the existing file and keeps its mode.
6. **Verify in a session.** In a Claude Code session on the Mac, `/hooks` lists the three entries. Ask it to run `pwd`: the window shows a `START` and a `DONE` entry for it.

## Pause, stop, update or remove

- **Stop the window from reopening,** while logging continues: `touch "$HOME/.claude/command-watch/no-window"`. Remove that file to turn it back on. For a session, each is a config change (R-PERM-3).
- **Close the watch:** `tmux -S "$HOME/.claude/command-watch/tmux.sock" kill-session -t '=claude-watch'`. The next Bash command opens it again unless `no-window` exists.
- **Update** after the script changes in the rulebook: repeat steps 3 and 4 (approval).
- **Remove** (approval, R-PERM-3):
  1. Write a copy without the command-watch entries, and show what changes:
     ```bash
     f="$HOME/.claude/settings.json" && [ -f "$f" ] && [ ! -L "$f" ] && command cp -p -- "$f" "$f.bak.$(date +%Y%m%d%H%M%S)" && jq 'reduce ("PreToolUse", "PostToolUse", "PostToolUseFailure") as $e (.; if .hooks[$e] then .hooks[$e] |= (map(.hooks |= ((. // []) | map(select((.command // "") | contains("command-watch-hook.sh") | not)))) | map(select(.hooks | length > 0))) else . end)' "$f" > "$f.new" && { cmp -s <(jq -S 'del(.hooks)' "$f") <(jq -S 'del(.hooks)' "$f.new") && echo rest-unchanged; diff -U0 <(jq -S '.hooks // {}' "$f") <(jq -S '.hooks // {}' "$f.new"); }
     ```
     Verify: `rest-unchanged`, and the diff removes only the command-watch hooks (a group left with no other hook is removed with it). `diff` exits 1 when it shows differences; that is expected.
  2. In a later call, write it only if the file has not changed since, then check:
     ```bash
     f="$HOME/.claude/settings.json" && jq 'reduce ("PreToolUse", "PostToolUse", "PostToolUseFailure") as $e (.; if .hooks[$e] then .hooks[$e] |= (map(.hooks |= ((. // []) | map(select((.command // "") | contains("command-watch-hook.sh") | not)))) | map(select(.hooks | length > 0))) else . end)' "$f" | cmp -s - "$f.new" && cat "$f.new" > "$f" && command rm -f -- "$f.new" && jq '[.hooks.PreToolUse, .hooks.PostToolUse, .hooks.PostToolUseFailure | (. // []) | map(select(any(.hooks[]?; (.command // "") | contains("command-watch-hook.sh")))) | length]' "$f"
     ```
     Verify: it prints `[0,0,0]`. If it prints nothing, the file changed after step 1: repeat step 1.
  3. Close the watch as above. Deleting `~/.claude/hooks/command-watch-hook.sh` and `~/.claude/command-watch/` is a delete (R-PERM-3, R-SHELL-8). A settings backup made weeks earlier lacks the user's later settings: use the backups only for an immediate rollback.

## When a step fails

- The script always exits 0 and never blocks Claude Code. It writes problems into the log as note lines, which it prints in this form only. To show the latest:
  ```bash
  grep -E '^[0-9-]{10} [0-9:]{8} [-+][0-9]{4}  command-watch: ' "$HOME/.claude/command-watch/commands.log" | tail -n 5
  ```
  - `jq not found; nothing logged`, `tmux not found`, `iTerm2 not found in /Applications`: install or move the missing tool (step 2).
  - `unusual characters`: the home directory or tmux path does not meet the prerequisite; logging still works.
  - `tmux new-session failed`, `opening iTerm2 failed` or `did not attach within 10 seconds`: run the step 4 test in a terminal and read tmux's or `osascript`'s own error. A refused Automation permission is changed by the user in System Settings, Privacy & Security, Automation. After a failed attach the script waits 3 minutes before it opens a window again.
- Nothing logged at all: check that the hooks are listed in `/hooks`, that the folder is trusted and that `disableAllHooks` is not set.
- Rollback right after step 5: restore that step's backup with `cat '<backup>' > "$HOME/.claude/settings.json"` (approval, R-PERM-3), and close the watch.
