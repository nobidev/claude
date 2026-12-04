# Shell and userland differences (macOS zsh vs. Linux bash)

Checked 2026-12-03. Supports [rules/14-shell.md](../rules/14-shell.md).

## Claude Code's shell
Sources: https://code.claude.com/docs/en/tools-reference and https://code.claude.com/docs/en/env-vars, read 2026-12-03.
- `[Verified]` For its Bash tool, "Claude Code starts a non-interactive shell, sources `~/.zshrc` for Zsh or `~/.bashrc` for Bash, and applies the aliases, functions, and shell options it captures to Bash commands." The tool name does not mean the shell is bash, and the user's options (such as zsh `extendedglob`) apply.
- `[Verified]` "Environment variables don't persist. An `export` in one command won't be available in the next."
- `[Verified]` In the main session, a `cd` carries over to later commands only from a foreground command that exits 0 and ends inside the project. Otherwise the cwd is reset. Subagents never keep a `cd`.
- `[Inferred]` From a summary of the env-vars page, not verbatim: auto-detection uses `$SHELL` when it is bash or zsh. `CLAUDE_CODE_SHELL` can point to a bash or zsh binary instead. fish is not supported.

## zsh (default on macOS)
Source: zsh manual source, https://raw.githubusercontent.com/zsh-users/zsh/master/Doc/Zsh/options.yo and builtins.yo, read 2026-12-03.
- `[Verified]` Apple: "Starting with macOS 10.15, your Mac uses zsh as the default login shell and interactive shell." Source: https://support.apple.com/en-us/102360
- `[Verified]` `NOMATCH` is on in zsh: "If a pattern for filename generation has no matches, print an error". So unquoted `*.md`, `pkg[extra]` or `url?x=1` fail with `no matches found` when nothing matches.
- `[Inferred]` With the `extendedglob` option, which a user's `~/.zshrc` may set, `^`, `#` and `~` are also pattern characters, so unquoted `HEAD^` or `^GIT_` can fail the same way. Not tested in zsh.
- `[Verified]` `SH_WORD_SPLIT` is off in zsh (on only in ksh/sh emulation). Unquoted `$var` is not split on spaces.
- `[Verified]` `KSH_ARRAYS` is off in zsh. With it set, "array elements are numbered from zero", so by default zsh arrays start at 1, unlike bash.
- `[Verified]` `BSD_ECHO` is off in zsh, so zsh's `echo` interprets backslash escapes without `-e`. bash's does not.
- `[Verified]` `EQUALS` is on in zsh: a word starting with `=` undergoes filename expansion (`=cmd` becomes the path of `cmd`).
- `[Verified]` zsh's `read` takes `-A` for arrays. It has no `-a` option (bash uses `-a`).
- `[Inferred]` macOS ships `/bin/bash` 3.2, which lacks `mapfile`, `declare -A` and `${var,,}`. The Apple page does not state the version. Check with `bash --version`.

## dash (`/bin/sh` on Debian/Ubuntu)
- `[Verified]` On Ubuntu 24.04, `/bin/sh` links to dash. Tested 2026-12-03, results with `sh -c`:
  - arrays give `Syntax error: "(" unexpected`;
  - `[[` gives `[[: not found`;
  - `${x,,}` gives `Bad substitution`;
  - `source` gives `source: not found`;
  - `echo -e "a\tb"` prints `-e` literally.

## GNU vs. BSD userland
BSD sources: FreeBSD 15.1 man pages (https://man.freebsd.org/cgi/man.cgi?query=sed, `date`, `stat`, `grep`, `xargs`), read 2026-12-03. macOS's tools derive from FreeBSD's but are not identical, so for macOS these are `[Inferred]`.

| Task | GNU (Linux) `[Verified]` 2026-12-03, GNU sed 4.9 / coreutils 9.4 | BSD (FreeBSD `[Verified]`, macOS `[Inferred]`) |
|---|---|---|
| In-place edit, no backup | `sed -i 's/a/b/' f` | `sed -i '' 's/a/b/' f` |
| Date arithmetic | `date -d '2026-12-03 +1 day'` | `date -v+1d`; parse with `date -j -f <fmt> <date>`; no `-d` for parsing |
| File size | `stat -c %s f` | `stat -f %z f` |
| Perl regex | `grep -P` works | `grep -P` not in the FreeBSD synopsis; not confirmed for macOS |
| Skip empty input | `xargs -r` | FreeBSD never runs on empty input; `-r` is accepted as a no-op |

- `[Verified]` GNU `sed -i '' -e 's/a/b/' f` treats `''` as a file name. It prints `sed: can't read : No such file or directory` and exits 2, after editing `f`.

## SSH
- `[Verified]` Arguments are expanded by the local shell before ssh sends them. In a test with a stand-in `ssh` function, `"echo $HOME"` arrived expanded and `'echo $HOME'` arrived literally. `printf %q` quoted `a b;rm x` as `a\ b\;rm\ x`.
- `[Verified]` 2026-12-03, with a stand-in `ssh`: ssh joins its arguments with spaces, so `bash -lc 'cd /usr && pwd'` passed as separate arguments runs `bash -lc cd /usr && pwd` remotely (with dash standing in for the remote shell, it printed `/tmp`, not `/usr`). Found by the independent review and re-run on 2026-12-03 to confirm.
- `[Verified]` 2026-12-03: `bash -l -s` with a quoted heredoc runs the script in a login shell (`shopt login_shell` is on).
- `[Verified]` 2026-12-03 in dash: bash's `printf %q` output for a value with a newline (`$'a\nb'`) is read by dash as the literal text `$a\nb`, without an error. Found by the independent review and re-run on 2026-12-03 to confirm.
- `[Inferred]` No source: a non-interactive SSH command may not load the same startup files as an interactive login, so `PATH` and aliases can differ. Check with `ssh <host> 'echo "$PATH"'`.
