#!/usr/bin/env bash
# Rewrite AI-made commits that belong to the repository owner (rules R-GIT-9, R-GIT-10).
# See runbooks/rewrite-ai-commits.md. Run on a bare clone; never on a working clone.
#
# Usage: OWNER_EMAILS="a@x b@y" rewrite-ai-commits.sh <bare-repo-dir> [<rev-list args>...]
#   default rev-list args: --branches --tags
#
# A commit is AI-made if its message has a "Claude-Session:" trailer, a "Co-Authored-By:"
# line naming Claude/Anthropic, or its author/committer email is @anthropic.com.
# An AI-made commit is rewritten only if its author email is in OWNER_EMAILS or is
# @anthropic.com; other AI-made commits (e.g. upstream commits in forks) are left untouched
# and listed on stderr. Rewritten commits get author and committer
# "NobiDev Code-AI <code-ai@nobidev.com>" (dates preserved) and lose the attribution lines.
# Messages of all other commits are not changed. Signatures (gpgsig) are dropped by git.
set -euo pipefail
export LC_ALL=C

repo="${1:?usage: OWNER_EMAILS=... $0 <bare-repo-dir> [<rev-list args>...]}"
shift
[ "$#" -eq 0 ] && set -- --branches --tags
: "${OWNER_EMAILS:?set OWNER_EMAILS to the owner email addresses (space-separated)}"
export OWNER_EMAILS

export FILTER_BRANCH_SQUELCH_WARNING=1
cd "$repo"
[ "$(git rev-parse --is-bare-repository)" = "true" ] || { echo "not a bare repository: $repo" >&2; exit 1; }
if [ -n "$(git for-each-ref refs/original)" ]; then
  echo "refs/original already exists; inspect and delete it before running again" >&2
  exit 1
fi

git filter-branch \
  --setup '
    ai_rewrite() {
      _msg="$(git cat-file commit "$GIT_COMMIT" | sed "1,/^\$/d")"
      _ai=no
      if printf "%s\n" "$_msg" | grep -aqiE "^[[:space:]]*(Claude-Session:|Co-Authored-By:.*(claude|anthropic))" \
         || printf "%s\n%s\n" "$GIT_AUTHOR_EMAIL" "$GIT_COMMITTER_EMAIL" | grep -aqiE "@([a-z0-9-]+\.)*anthropic\.com\$"; then
        _ai=yes
      fi
      [ "$_ai" = yes ] || return 1
      _ae="$(printf "%s" "$GIT_AUTHOR_EMAIL" | tr "[:upper:]" "[:lower:]")"
      if printf "%s" "$_ae" | grep -aqiE "@([a-z0-9-]+\.)*anthropic\.com\$"; then return 0; fi
      for _o in $OWNER_EMAILS; do
        [ "$_ae" = "$(printf "%s" "$_o" | tr "[:upper:]" "[:lower:]")" ] && return 0
      done
      echo "SKIP (AI-made, not owned): $GIT_COMMIT $GIT_AUTHOR_NAME <$GIT_AUTHOR_EMAIL>" >&2
      return 1
    }
  ' \
  --env-filter '
    NOBIDEV_REWRITE=no
    if ai_rewrite; then
      NOBIDEV_REWRITE=yes
      export GIT_AUTHOR_NAME="NobiDev Code-AI" GIT_AUTHOR_EMAIL="code-ai@nobidev.com"
      export GIT_COMMITTER_NAME="NobiDev Code-AI" GIT_COMMITTER_EMAIL="code-ai@nobidev.com"
    fi
    export NOBIDEV_REWRITE
  ' \
  --msg-filter '
    if [ "$NOBIDEV_REWRITE" = yes ]; then
      { grep -aviE "^[[:space:]]*(Claude-Session:|Co-Authored-By:.*(claude|anthropic))|Generated with \[?Claude Code|claude\.ai/code/session_" || true; } \
        | sed -e :a -e "/^[[:space:]]*\$/{\$d;N;ba" -e "}"
    else
      cat
    fi
  ' \
  --tag-name-filter cat \
  -- "$@"
