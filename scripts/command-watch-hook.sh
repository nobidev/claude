#!/usr/bin/env bash
# command-watch-hook.sh: show Claude Code's shell commands, their output and
# their result in a terminal window that the user watches.
#
# Installed as a Claude Code hook for the Bash tool on the user's Mac
# (runbooks/command-watch.md). Claude Code passes the hook input as JSON on
# standard input. The script:
#   - appends one entry per event to ~/.claude/command-watch/commands.log
#     (directory mode 700, file mode 600; at 5 MB the log moves to
#     commands.log.1, replacing the older copy); control characters other
#     than tab and newline are removed, so that output cannot rewrite the
#     window;
#   - PreToolUse: the time, session, agent, working directory and command;
#   - PostToolUse: stdout and stderr of a command that succeeded, or a note
#     that it was interrupted or started in the background;
#   - PostToolUseFailure: the error text, which starts with "Exit code N";
#   - keeps a tmux session "claude-watch" on its own socket,
#     ~/.claude/command-watch/tmux.sock, started with a clean environment,
#     that follows the log, and opens an iTerm2 window attached to it when no
#     client is attached, unless the file ~/.claude/command-watch/no-window
#     exists (logging continues). If the window does not attach, it tries
#     again at most every 3 minutes.
#
# Its standard input holds command output, which can contain secrets; the log
# keeps it on this computer with mode 600. It writes only under
# ~/.claude/command-watch, starts tmux and iTerm2 (osascript) and uses no
# network.
# It uses "set -u" without "set -e" or "pipefail" on purpose: it always exits
# 0, so that a problem here never blocks Claude Code.
# Requirements: bash 3.2 or later, jq, tmux, iTerm2 (macOS).

set -u
umask 077

[ -n "${HOME:-}" ] || exit 0
[ "${CLAUDE_CODE_REMOTE:-}" = true ] && exit 0

dir="$HOME/.claude/command-watch"
log="$dir/commands.log"
sock="$dir/tmux.sock"
max_bytes=5242880
max_lines=200
max_chars=20000
session=claude-watch

mkdir -p -- "$dir" 2>/dev/null || exit 0
chmod 700 "$dir" 2>/dev/null

find_tool() {
  # Print the first executable among: the name on PATH, then the given paths.
  local name="$1" p
  shift
  p=$(command -v "$name" 2>/dev/null)
  case $p in /*) [ -x "$p" ] && { printf '%s\n' "$p"; return 0; } ;; esac
  for p in "$@"; do
    [ -x "$p" ] && { printf '%s\n' "$p"; return 0; }
  done
  return 1
}

note() {
  printf '%s  command-watch: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')" "$1" >> "$log" 2>/dev/null
}

jq_bin=$(find_tool jq /usr/bin/jq /opt/homebrew/bin/jq /usr/local/bin/jq) || { note 'jq not found; nothing logged'; exit 0; }

input=$(cat)
field() {
  # Print one field of the hook input as raw text; empty if missing.
  printf '%s' "$input" | "$jq_bin" -r "$1 // empty | if type == \"string\" then . else tojson end" 2>/dev/null
}
clip() {
  # Keep at most max_lines lines and max_chars bytes.
  head -n "$max_lines" | head -c "$max_chars"
}

event=$(field '.hook_event_name')
tool=$(field '.tool_name')
[ "$tool" = Bash ] || exit 0

# Rotate before writing.
if [ -f "$log" ]; then
  size=$(wc -c < "$log" 2>/dev/null | tr -d ' ')
  if [ -n "$size" ] && [ "$size" -gt "$max_bytes" ]; then
    command mv -f -- "$log" "$log.1" 2>/dev/null
  fi
fi

now=$(date '+%Y-%m-%d %H:%M:%S %z')
sid=$(field '.session_id' | cut -c1-8)
agent=$(field '.agent_type')
[ -n "$agent" ] || agent=main
# The last 8 characters of the call ID tell calls apart.
id=$(field '.tool_use_id | .[-8:]')
bg=$(field '.tool_input.run_in_background')

case $event in
  PreToolUse)
    entry=$({
      printf '\n==== %s  START  session %s  agent %s  call %s\n' "$now" "$sid" "$agent" "$id"
      printf 'cwd: %s\n' "$(field '.cwd')"
      desc=$(field '.tool_input.description')
      [ -n "$desc" ] && printf '# %s\n' "$desc"
      [ "$bg" = true ] && printf '# (runs in the background)\n'
      printf '$ '
      field '.tool_input.command' | clip
    })
    ;;
  PostToolUse)
    entry=$({
      if [ "$(field '.tool_response.interrupted')" = true ]; then
        printf -- '---- %s  DONE  call %s  (interrupted)\n' "$now" "$id"
      elif [ "$bg" = true ]; then
        printf -- '---- %s  DONE  call %s  (started in the background; its output is not shown here)\n' "$now" "$id"
      else
        printf -- '---- %s  DONE  call %s  (succeeded)\n' "$now" "$id"
      fi
      out=$(field '.tool_response.stdout')
      err=$(field '.tool_response.stderr')
      [ -n "$out" ] && printf '%s\n' "$out" | clip
      [ -n "$err" ] && { printf -- '-- stderr --\n'; printf '%s\n' "$err" | clip; }
      [ -z "$out" ] && [ -z "$err" ] && printf '(no output)\n'
    })
    ;;
  PostToolUseFailure)
    entry=$({
      printf -- '---- %s  FAILED  call %s\n' "$now" "$id"
      [ "$(field '.is_interrupt')" = true ] && printf '# interrupted\n'
      field '.error' | clip
    })
    ;;
  *)
    exit 0
    ;;
esac

# Remove control characters except tab and newline, then append once per
# event, so that entries from parallel calls rarely mix.
entry=$(printf '%s' "$entry" | LC_ALL=C tr -d '\000-\010\013-\037\177')
printf '%s\n' "$entry" >> "$log" 2>/dev/null
chmod 600 "$log" 2>/dev/null

# Keep the watch window open.
[ -e "$dir/no-window" ] && exit 0
tmux_bin=$(find_tool tmux /opt/homebrew/bin/tmux /usr/local/bin/tmux) || { note 'tmux not found; no window opened'; exit 0; }
[ -d /Applications/iTerm.app ] || { note 'iTerm2 not found in /Applications; no window opened'; exit 0; }
# The paths go unquoted into tmux and iTerm2 commands.
case "$tmux_bin$dir" in
  *[!A-Za-z0-9/._-]*) note 'the tmux path or home directory has unusual characters; no window opened'; exit 0 ;;
esac

if ! "$tmux_bin" -S "$sock" has-session -t "=$session" 2>/dev/null; then
  env -i HOME="$HOME" PATH=/usr/bin:/bin:/usr/sbin:/sbin LANG="${LANG:-en_US.UTF-8}" TERM=xterm-256color SHELL=/bin/sh \
    "$tmux_bin" -S "$sock" new-session -d -s "$session" "tail -n 100 -F $log" 2>/dev/null ||
    "$tmux_bin" -S "$sock" has-session -t "=$session" 2>/dev/null ||
    { note 'tmux new-session failed'; exit 0; }
fi

clients=$("$tmux_bin" -S "$sock" list-clients -t "=$session" 2>/dev/null)
[ -z "$clients" ] || exit 0

# One opener at a time. The lock stays when no window attached, so a failing
# window is retried at most every 3 minutes.
lock="$dir/open.lock"
if [ -d "$lock" ] && [ -n "$(find "$lock" -maxdepth 0 -mmin +3 2>/dev/null)" ]; then
  rmdir -- "$lock" 2>/dev/null
fi
mkdir -- "$lock" 2>/dev/null || exit 0
/usr/bin/osascript -e "tell application \"iTerm2\" to create window with default profile command \"$tmux_bin -S $sock attach -t =$session\"" >/dev/null 2>&1 || note 'opening iTerm2 failed'
i=0
while [ "$i" -lt 10 ]; do
  if [ -n "$("$tmux_bin" -S "$sock" list-clients -t "=$session" 2>/dev/null)" ]; then
    rmdir -- "$lock" 2>/dev/null
    exit 0
  fi
  sleep 1
  i=$((i + 1))
done
note 'the iTerm2 window did not attach within 10 seconds; next try in 3 minutes'
exit 0
