#!/usr/bin/env bash
# Install or update the NobiDev system prompt in ~/.claude/CLAUDE.md (rules R-RULES-4, R-PERM-4).
# Usage: install-system-prompt.sh --check | --apply <commit> <file-sum>
#   --check           read only: report whether ~/.claude/CLAUDE.md holds the current
#                     prompt, print the diff between the installed prompt and the current
#                     one, and print the mirror commit to pass to --apply.
#   --apply <commit> <file-sum>
#                     if it does not, write the prompt there, after a backup. <commit> and
#                     <file-sum> are the values that --check printed: the full mirror commit
#                     and the cksum of ~/.claude/CLAUDE.md ("none" if it was missing). If the
#                     mirror's HEAD or the file is no longer the same, nothing changes
#                     (exit 5), so that only the change whose diff was read is made.
# Source: the code block in system-prompt.md at HEAD of the local rulebook mirror
#   ~/.claude/nobidev-claude. The mirror is only read. Its HEAD must equal its
#   refs/remotes/origin/main and its working tree must be clean, so that only pushed
#   rulebook text is installed. There is no override for the mirror path.
# Text that follows the prompt in ~/.claude/CLAUDE.md (the user's own instructions) is
#   kept. It is found by matching the start of the file against the current prompt and
#   every earlier version in the mirror's git history; the longest match wins.
# Writes only: ~/.claude/CLAUDE.md (by an atomic rename), its backup
#   ~/.claude/CLAUDE.md.bak.<UTC time>.<pid>, a temporary file and a lock directory in
#   ~/.claude, and ~/.claude itself if it is missing. Temporary work files go to a mktemp
#   directory, removed on exit. No network access. Reads no secrets.
# Exit status:
#   0  up to date, or updated (--apply)
#   1  --check only: an update is needed and possible with --apply
#   2  usage, environment or mirror error (nothing changed)
#   3  the file does not start with any known version of the prompt (nothing changed);
#      this includes an empty file, CRLF line endings, and a prompt without its final newline
#   4  a step after the backup failed; restore with the command it prints
#   5  another run holds the lock, or the mirror or the file changed since --check
#      (nothing changed); run --check again
set -Eeuo pipefail
export LC_ALL=C

phase=pre
on_err() {
  code=$?
  if [ "$phase" = post ]; then
    if cmp -s -- "$backup" "$target" 2>/dev/null; then
      printf '%s\n' "failed after the backup (exit $code); $target is unchanged; the backup $(printf '%q' "$backup") can be removed" >&2
    else
      printf '%s\n' "failed after the backup (exit $code); $target may have changed; restore with: cp -p -- $(printf '%q' "$backup") $(printf '%q' "$target")" >&2
    fi
    exit 4
  fi
  printf '%s\n' "unexpected error (exit $code); nothing changed" >&2
  exit 2
}
trap on_err ERR

usage() { printf '%s\n' 'usage: install-system-prompt.sh --check | --apply <commit> <file-sum>' >&2; exit 2; }
[ "$#" -ge 1 ] || usage
mode="$1"
want=""
want_sum=""
case "$mode" in
  --check) [ "$#" -eq 1 ] || usage ;;
  --apply)
    [ "$#" -eq 3 ] || usage
    want="$2"
    want_sum="$3"
    case "$want" in *[!0-9a-f]*|'') usage ;; esac
    [ "${#want}" -eq 40 ] || [ "${#want}" -eq 64 ] || usage
    case "$want_sum" in none) ;; *-*-*|-*|*-) usage ;; *[!0-9-]*|'') usage ;; *-*) ;; *) usage ;; esac
    ;;
  *) usage ;;
esac

for t in git awk cmp cksum diff mktemp date cp mv cat rm mkdir rmdir tail head wc tr; do
  case $(command -v "$t" 2>/dev/null) in /*) ;; *) printf '%s\n' "required tool not found: $t" >&2; exit 2 ;; esac
done

dir="$HOME/.claude"
mirror="$dir/nobidev-claude"
target="$dir/CLAUDE.md"
backup=""

# --no-optional-locks: status does not refresh or lock the mirror's index.
g() { git --no-optional-locks -c core.pager=cat -C "$mirror" "$@"; }

g rev-parse --git-dir >/dev/null 2>&1 || { printf '%s\n' "not a git repository: $mirror" >&2; exit 2; }
shallow="$(g rev-parse --is-shallow-repository)"
case "$shallow" in
  false) ;;
  true) printf '%s\n' "the mirror is a shallow clone; its history is needed: $mirror" >&2; exit 2 ;;
  *) printf '%s\n' 'git 2.15 or later is needed' >&2; exit 2 ;;
esac
head_rev="$(g rev-parse HEAD)"
origin_rev="$(g rev-parse -q --verify refs/remotes/origin/main)" || { printf '%s\n' 'the mirror has no refs/remotes/origin/main' >&2; exit 2; }
if [ "$head_rev" != "$origin_rev" ]; then
  printf '%s\n' "the mirror's HEAD is not refs/remotes/origin/main; update it as R-RULES-2 says" >&2; exit 2
fi
st="$(g status --porcelain)"
if [ -n "$st" ]; then
  printf '%s\n' "the mirror's working tree has changes; it must be a clean, read-only copy: $mirror" >&2; exit 2
fi
version="$(g cat-file blob HEAD:VERSION)"
printf 'rulebook mirror: %s at %s (VERSION %s)\n' "$mirror" "$head_rev" "$version"
if [ "$mode" = --apply ] && [ "$want" != "$head_rev" ]; then
  printf '%s\n' "the mirror's HEAD is not $want, the commit given; it changed since --check. Nothing changed. Run --check again." >&2
  exit 5
fi

if [ -L "$target" ]; then
  printf '%s\n' "$target is a symbolic link; not changed. Update it by hand." >&2; exit 2
fi
if [ -e "$target" ] && [ ! -f "$target" ]; then
  printf '%s\n' "$target exists but is not a regular file; not changed." >&2; exit 2
fi

work="$(mktemp -d)"
lock="$dir/.install-system-prompt.lock"
have_lock=no
tmp=""
cleanup() {
  rm -rf -- "${work:?}"
  if [ -n "$tmp" ]; then rm -f -- "$tmp"; fi
  if [ "$have_lock" = yes ]; then rmdir -- "$lock" 2>/dev/null || true; fi
}
trap cleanup EXIT

# Print the lines of the first block that starts with a line that is exactly ```text and
# ends with a line that is exactly ```. Reads its whole input (no early exit).
extract() { awk 'done { next } /^```text$/ { f = 1; next } /^```$/ { if (f) { f = 0; done = 1 }; next } f'; }

g cat-file blob HEAD:system-prompt.md | extract > "$work/new"
new_lines=$(wc -l < "$work/new" | tr -d ' ')
[ "$new_lines" -gt 0 ] || { printf '%s\n' 'no prompt block found in system-prompt.md at HEAD' >&2; exit 2; }

# Print N if the target starts with exactly the N lines of file $1 (N > 0); else nothing.
match_len() {
  n=$(wc -l < "$1" | tr -d ' ')
  [ "$n" -gt 0 ] || return 0
  head -n "$n" "$target" > "$work/head"
  if cmp -s "$1" "$work/head"; then printf '%s\n' "$n"; fi
}

write_atomic() { # $1: content file. Write it to the target by rename, keeping the mode.
  tmp="$dir/.CLAUDE.md.new.$$"
  if [ -e "$target" ]; then cp -p -- "$target" "$tmp"; else : > "$tmp"; fi
  cat -- "$1" > "$tmp"
  cmp -s -- "$1" "$tmp"
  mv -f -- "$tmp" "$target"
  tmp=""
  cmp -s -- "$1" "$target"
}

take_lock() {
  mkdir -p -- "$dir"
  if mkdir -- "$lock" 2>/dev/null; then have_lock=yes; else
    printf '%s\n' "another run holds the lock $lock; nothing changed. If no run is active, remove that empty directory." >&2
    exit 5
  fi
}

# The file's identity: "<CRC>-<size>" from POSIX cksum, or "none" if it is missing.
file_sum() {
  if [ -e "$target" ]; then cksum < "$target" | awk '{ print $1 "-" $2 }'; else printf '%s\n' none; fi
}

# --apply holds the lock for the whole detection and write, so that two runs cannot
# both update the file.
if [ "$mode" = --apply ]; then
  take_lock
  cur_sum="$(file_sum)"
  if [ "$cur_sum" != "$want_sum" ]; then
    printf '%s\n' "$target changed since --check (file-sum $cur_sum, not $want_sum). Nothing changed. Run --check again." >&2
    exit 5
  fi
fi

if [ ! -e "$target" ]; then
  printf '%s\n' "$target does not exist; --apply would create it with the current prompt:"
  cat -- "$work/new"
  if [ "$mode" != --apply ]; then printf 'to apply: --apply %s %s\n' "$head_rev" "$(file_sum)"; exit 1; fi
  write_atomic "$work/new"
  printf '%s\n' "created $target with the prompt of VERSION $version. Restart running sessions to load it."
  exit 0
fi

# Find the longest known prompt version that the file starts with.
best=0; best_file=""; best_desc=""
n=$(match_len "$work/new")
if [ -n "$n" ]; then best=$n; best_file="$work/new"; best_desc="the current prompt"; fi
g rev-list HEAD -- system-prompt.md > "$work/commits"
i=0
while IFS= read -r c; do
  i=$((i + 1))
  g cat-file blob "$c:system-prompt.md" > "$work/raw.$i" 2>/dev/null || continue
  extract < "$work/raw.$i" > "$work/old.$i"
  n=$(match_len "$work/old.$i")
  if [ -n "$n" ] && [ "$n" -gt "$best" ]; then
    best=$n; best_file="$work/old.$i"; best_desc="the prompt from commit $(g rev-parse --short "$c")"
  fi
done < "$work/commits"

if [ "$best" -eq 0 ]; then
  printf '%s\n' "$target does not start with any known version of the prompt; not changed. Compare it by hand (runbooks/rollout.md)." >&2
  exit 3
fi
if cmp -s -- "$best_file" "$work/new"; then
  printf '%s\n' "up to date: $target starts with the prompt of VERSION $version."
  exit 0
fi

total=$(wc -l < "$target" | tr -d ' ')
kept=$((total - best))
printf '%s\n' "outdated: $target starts with $best_desc; $kept line(s) after it will be kept unchanged."
printf '%s\n' "diff between the installed prompt (<) and the current prompt (>):"
diff -- "$best_file" "$work/new" || true
if [ "$mode" != --apply ]; then printf 'to apply: --apply %s %s\n' "$head_rev" "$(file_sum)"; exit 1; fi

tail -n +"$((best + 1))" "$target" > "$work/rest"
cat -- "$work/new" "$work/rest" > "$work/result"
backup="$target.bak.$(date -u +%Y%m%dT%H%M%SZ).$$"
[ ! -e "$backup" ] || { printf '%s\n' "backup path already exists: $backup" >&2; exit 2; }
cp -p -- "$target" "$backup"
cmp -s -- "$target" "$backup" || { printf '%s\n' "backup verification failed: $backup" >&2; exit 2; }
printf '%s\n' "backup: $backup"
phase=post
write_atomic "$work/result"
phase=done
printf '%s\n' "updated $target to the prompt of VERSION $version; backup: $backup. Restart running sessions to load it."
