#!/usr/bin/env bash
# Fail if commits carry AI attribution or an AI identity (rule R-GIT-8).
# Usage: check-ai-attribution.sh [<git log revision args>...]
#   default: commits reachable from HEAD or a local branch that are not on any remote
#   (HEAD covers a detached HEAD). To check exactly what a push sends, pass a range,
#   e.g. origin/main..HEAD
# Flags only real attribution, not prose mentions:
#   - author/committer email @anthropic.com (or subdomain), or name exactly "Claude"
#   - message lines: "Co-Authored-By: ...claude|anthropic...", "Claude-Session:",
#     "Generated with/by [Claude Code]", "claude.ai/code/session_" links
# Exit 0 and print "OK" when clean; exit 1 and list findings otherwise.
set -euo pipefail
export LC_ALL=C

if [ "$#" -eq 0 ]; then
  if git rev-parse -q --verify HEAD >/dev/null; then
    set -- HEAD --branches --not --remotes --
  else
    set -- --branches --not --remotes --
  fi
fi

out="$(git log --format='%x1e%h%x1f%an%x1f%ae%x1f%cn%x1f%ce%x1f%B' "$@" | awk -v RS='\036' -F'\037' '
  NF >= 6 {
    h = $1; an = $2; ae = tolower($3); cn = $4; ce = tolower($5)
    if (ae ~ /@([a-z0-9-]+\.)*anthropic\.com$/ || ce ~ /@([a-z0-9-]+\.)*anthropic\.com$/ || an == "Claude" || cn == "Claude")
      print h ": identity " an " <" $3 "> | " cn " <" $5 ">"
    n = split($6, L, "\n")
    for (i = 1; i <= n; i++) {
      l = tolower(L[i])
      if (l ~ /^[ \t]*co-authored-by:.*(claude|anthropic)/ || l ~ /^[ \t]*claude-session:/ ||
          l ~ /generated (with|by) \[?claude code/ || l ~ /claude\.ai\/code\/session_/)
        print h ": " L[i]
    }
  }')"

if [ -n "$out" ]; then
  echo "AI attribution or identity found (stop and report):" >&2
  printf '%s\n' "$out" >&2
  exit 1
fi
echo "OK: no AI attribution found"
