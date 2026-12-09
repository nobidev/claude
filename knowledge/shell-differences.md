# Shell and userland differences (macOS zsh vs. Linux bash)

Checked 2026-12-03. Updated 2026-12-09. Supports [rules/14-shell.md](../rules/14-shell.md) and [rules/11-background.md](../rules/11-background.md).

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
- `[Verified]` 2026-12-05, GNU coreutils 9.4 `sha256sum` and Perl `shasum` 6.04 on Linux (tested in a cloud session): without `--strict`, `-c` skips a malformed line (a truncated hash, or a path containing a backslash or newline), prints `WARNING: 1 line is improperly formatted` and exits 0 when the other lines match. With `--strict` both exit 1. `shasum -c` picks the algorithm from the hash length and ignores `-a 256`, so a 40-character value is checked as SHA-1. `[Inferred]` macOS ships the same Perl `shasum`; not tested on a Mac.

## `timeout` and GNU coreutils on macOS
- `[Verified]` 2026-12-05, Homebrew formula source (https://raw.githubusercontent.com/Homebrew/homebrew-core/HEAD/Formula/c/coreutils.rb, coreutils 9.12), read by this session and by the independent review, which also listed the macOS 26 arm64 bottle's files:
  - on macOS every command is installed as `g<name>`;
  - an unprefixed link in `$HOMEBREW_PREFIX/bin` is added only for commands that `/usr/bin`, `/bin`, `/usr/sbin` and `/sbin` did not provide on the build machine (not for `dir`, `dircolors`, `vdir`). The bottle has `bin/timeout -> gtimeout`, but no unprefixed `date` or `stat` (only `gdate` and `gstat`);
  - all unprefixed names are in `$HOMEBREW_PREFIX/opt/coreutils/libexec/gnubin`. Caveat text: https://formulae.brew.sh/api/formula/coreutils.json.
- `[Inferred]` 2026-12-05, from the formula source above: a Mac with `gtimeout` but no `timeout` has an older or differently installed coreutils. So check the tools; do not reason from the formula. To check: `brew list --versions coreutils; ls -l "$(brew --prefix)/bin/timeout" "$(brew --prefix)/bin/gtimeout"`.
- `[Inferred]` macOS itself does not ship `timeout`. Sources: secondary reports read 2026-12-05 (https://dev.to/maple/bringing-timeout-to-macos-without-installing-all-of-gnu-coreutils-22lj, https://claudeissues.com/issue/79056-bug-claude-still-wraps-commands-in-unavailable-timeout-gtimeout-on-macos-instead); no Apple source was found. Supporting evidence: the formula links `timeout` unprefixed only when macOS lacks it, and the macOS 26 bottle has that link.
- `[Inferred]` The Homebrew prefix differs by machine (`/opt/homebrew` on Apple silicon, `/usr/local` on Intel), so detect tools with `command -v`, never by a fixed path.
- `[Verified]` 2026-12-05 in this container: `command -v` prints a path for an executable file and the alias text for an alias (`alias timeout='gtimeout'` in dash). bash's `command -v` reports an alias only when `expand_aliases` is on, which is off by default in a non-interactive `bash -c`. `command -v` also succeeds for an alias or function, so a guard must check for a path (R-SHELL-7).
- `[Verified]` 2026-12-05 from the zsh source (Src/builtin.c `bin_whence`, PRINT_LIST; read by the independent review, not run): zsh's `command -v` prints `alias name=value` for an alias and nothing, with status 1, for a missing name.
- `[Verified]` Claude Code applies aliases and functions captured from `~/.zshrc` or `~/.bashrc` to the Bash tool's commands (see "Claude Code's shell" above). `[Inferred]` They normally do not reach scripts, `bash -c`, `sudo`, `env`, `xargs`, `find -exec` or SSH, because those start new processes. Exceptions: `zsh -c` reads `~/.zshenv`, bash started by sshd reads `~/.bashrc`, and `alias sudo='sudo '` expands the next word's alias.

## Deleting files safely
Tested 2026-12-05 by the independent reviews in this container (GNU coreutils 9.4, GNU findutils 4.9, bash 5.2, dash):
- `[Verified]` With bash `nullglob`, `find *.tmp -print` became `find -print` and listed everything under the working directory; with `-delete`, GNU find would delete it all.
- `[Verified]` GNU find 4.9 refuses to combine `-prune` with `-delete`. `[Inferred]` FreeBSD's man page says `-prune` "has no effect if the -d option was specified", so macOS find likely deletes inside the "pruned" directory without warning.
- `[Verified]` `rm -r link/` deleted the contents of the directory the symbolic link points to, then failed on the link itself.
- `[Verified]` `exit` inside `( )`, a pipeline or `$( )` ends only that subshell, so the rest of the command still runs. `false` in a `case` branch only sets the exit status: steps joined with `;` after `esac` still run.
- `[Verified]` `command` is a shell builtin with no `/usr/bin/command` on Debian or Ubuntu, so `xargs -0 command rm --` and `find ... -exec command rm -- {} +` fail with `xargs: command: No such file or directory` (exit 127).
- `[Verified]` In the cloud session container, `command -v rm` resolves to Claude Code's own wrapper (`/root/.claude/rm-guard/<id>/refuse/rm`, a `#!/bin/sh` script first on `PATH`), not to `/usr/bin/rm`. R-SHELL-1 forbids bypassing it.

## Python caches in the working tree
Tested 2026-12-07 in the cloud session container (Python 3.13.18, pytest 9.1.1, mypy 2.3.1, ruff 0.16.9):
- `[Verified]` `python3 -m py_compile <file>` wrote `__pycache__` next to the file even with `PYTHONDONTWRITEBYTECODE=1` or `-B`. With `PYTHONPYCACHEPREFIX=<dir>` it wrote the bytecode under `<dir>` instead.
- `[Verified]` `pytest -p no:cacheprovider` alone still wrote `__pycache__` (assertion rewriting). With `PYTHONDONTWRITEBYTECODE=1` added, or with `PYTHONPYCACHEPREFIX=<dir>`, the test directory stayed clean.
- `[Verified]` `python3 -B -c 'import sys; compile(open(f, "rb").read(), f, "exec")'` gave the same results as `py_compile` (a PEP 263 coding line, `return` outside a function) without writing bytecode. `ast.parse` on text ignored the coding line, depended on the locale encoding and missed compile-stage errors such as `return` or `break` in the wrong place.
- `[Verified]` `.pytest_cache`, `.mypy_cache` and `.ruff_cache` each hold a `CACHEDIR.TAG` file. `mypy --help` lists `--cache-dir DIR`; `ruff check --help` lists `-n, --no-cache`, and `ruff format` without it also writes `.ruff_cache`.
- `[Verified]` `git -C <dir> ls-files -- <path>` prints nothing and exits 128 outside a repository; from the parent repository it prints nothing for files tracked by a nested repository. `git -C <path> ls-files -- .` lists them.

## Background processes and followers
Tested 2026-12-07 in the cloud session container (GNU coreutils 9.4, procps-ng 4.0.4); BSD and macOS from the FreeBSD 15.1 man pages (man.freebsd.org) and ss64.com's macOS pages, read 2026-12-07:
- `[Verified]` `sh -c "tail -n +1 -f <log> &"` returned at once, and the `tail` kept running with parent PID 1. A follower started with `&` inside a command outlives the command and never ends by itself.
- `[Inferred]` Session report from vexere-c2 (2026-12-07): nine `tail -n +1 -f` processes from an earlier session ran about 1.7 days on the user's Mac with PPID 1 (launchd). How they were detached (`&`, or a harness or Monitor task outliving its session) was not established.
- `[Verified]` GNU `tail --pid=<pid> -f <log>` ended (exit 0) as soon as process `<pid>` ended.
- `[Verified]` FreeBSD `tail` has only `-f` and `-F` for following, and no option tied to a process. `[Inferred]` macOS `tail` is the same (ss64 lists no `--pid`).
- `[Verified]` procps `pgrep -af <pattern>` prints the PID and full command line but does not leave out its parent shell: `bash -c "pgrep -af -- X"` lists that shell. `pgrep -A` (`--ignore-ancestors`) leaves it out (procps-ng 4.0.4). The pattern is an extended regular expression, so `.` in a path matches any character.
- `[Verified]` FreeBSD `pgrep -lf` prints the PID and full command line, and leaves out itself and all its ancestors; there `-a` means include ancestors, unlike procps `-a`. `[Inferred]` macOS `pgrep` behaves the same (ss64).
- `[Inferred]` macOS has `sysctl -n hw.logicalcpu` and `sysctl vm.swapusage` (both listed by ss64). macOS grows swap on demand, so used/total there is a weak signal.

## Commands in variables, pipeline status and `ssh` standard input
Tested 2026-12-05 by the independent review in this container (bash 5.2, dash, curl 8.5), and checked against the zsh manual source (options.yo, params.yo, grammar.yo):
- `[Verified]` A redirection is applied even when the command is not found: `"ssh -o X host" cat > f` leaves an empty `f`. `[Inferred]` zsh does the same, and with `SH_WORD_SPLIT` off, `$S` is one word, so `S="ssh ..."; $S ...` fails with `command not found`.
- `[Verified]` zsh's pipeline status array is `pipestatus` (lowercase); bash has `PIPESTATUS`; dash has neither.
- `[Verified]` zsh refuses `name() { ... }` when `name` is an alias, unless `ALIAS_FUNC_DEF` is set.
- `[Verified]` With a stand-in `ssh`, `ssh` without `-n` in a `while read` loop consumed the remaining input, so the loop stopped after the first host; with `-n`, every host ran. `bash -s </dev/null` exits 0 without running anything.
- `[Verified]` curl 8.5 `--help all`: `--json` and `--data*` send POST, `-T` uploads (PUT over HTTP), and `-G` sends `-d` data as a GET query.

## SSH
- `[Verified]` Arguments are expanded by the local shell before ssh sends them. In a test with a stand-in `ssh` function, `"echo $HOME"` arrived expanded and `'echo $HOME'` arrived literally. `printf %q` quoted `a b;rm x` as `a\ b\;rm\ x`.
- `[Verified]` 2026-12-03, with a stand-in `ssh`: ssh joins its arguments with spaces, so `bash -lc 'cd /usr && pwd'` passed as separate arguments runs `bash -lc cd /usr && pwd` remotely (with dash standing in for the remote shell, it printed `/tmp`, not `/usr`). Found by the independent review and re-run on 2026-12-03 to confirm.
- `[Verified]` 2026-12-03: `bash -l -s` with a quoted heredoc runs the script in a login shell (`shopt login_shell` is on).
- `[Verified]` 2026-12-03 in dash: bash's `printf %q` output for a value with a newline (`$'a\nb'`) is read by dash as the literal text `$a\nb`, without an error. Found by the independent review and re-run on 2026-12-03 to confirm.
- `[Inferred]` No source: a non-interactive SSH command may not load the same startup files as an interactive login, so `PATH` and aliases can differ. Check with `ssh -n <host> 'echo "$PATH"'`.

## Same-named tools with different implementations
- `[Verified]` 2026-12-09, source: iputils `arping.c`, tag 20250605 (https://github.com/iputils/iputils/blob/20250605/arping.c), function `finish()`, and the iputils man page (https://man7.org/linux/man-pages/man8/arping.8.html): `-D` is duplicate address detection. In that mode, no reply gives exit status 0 (the address is free) and any reply gives 1 (`if (ctl->dad) return !!ctl->received;`), the reverse of the normal mode. `-V` prints the version and exits 0.
- `[Verified]` 2026-12-09, source: Thomas Habets `src/arping.c`, tag arping-2.25 (https://github.com/ThomasHabets/arping/blob/arping-2.25/src/arping.c), and `doc/arping.yodl` at the same tag: `-D` only changes the display ("Display answers as exclamation points and missing packets as dots"). Without `-d`, the exit status is 0 when any reply arrives, and 1 when none arrives or on an error, such as a send failure or a bad option. So the status alone cannot tell "address free" from "failed". `-d` is a different option: it returns 1 when answers come from two different MAC addresses, and 0 when there are no replies at all. `-V <tag>` sets an 802.1Q VLAN tag; it is not a version option. `--help` prints the usage, starting with "ARPing <version>, by Thomas Habets", and exits 0.
- So an iputils guard such as `arping -D ... || fail` is reversed on Habets:
  - `[Verified]` 2026-12-09, from an R-SESSION-4 report from a local session, observed on a production Proxmox VE host with Habets `arping` 2.25: a free address (no reply) gave exit status 1, so the guard stopped.
  - `[Inferred]` from the Habets source above: an address already in use gives exit status 0, and the guard lets the script go on to assign a duplicate address.
  - Negating the guard (`! arping ...`) is no fix: errors would then count as "address free".
- `[Verified]` 2026-12-09, source: packages.debian.org file lists for trixie amd64 (https://packages.debian.org/trixie/amd64/arping/filelist, https://packages.debian.org/trixie/amd64/iputils-arping/filelist) and the Debian control files (https://sources.debian.org/data/main/a/arping/2.25-1/debian/control, https://sources.debian.org/data/main/i/iputils/3:20240905-3/debian/control): the `arping` package (Habets, 2.25-1) installs `/usr/sbin/arping`, and `iputils-arping` (3:20240905-3) installs `/usr/bin/arping`. The two packages conflict with each other (`Conflicts: iputils-arping` and `Conflicts: arping`), so a Debian host has at most one of them, but hosts in one cluster can differ, and a package can be swapped later. The package pages on packages.debian.org do not show Conflicts fields, so their absence there proves nothing.
- `[Inferred]` No source: a hand-built copy (for example in `/usr/local/sbin`) or another distribution can still put two implementations on one host, where `PATH` picks one. Identify the tool with the same user and `PATH` as the script, and call it by its absolute path (R-SHELL-7).
