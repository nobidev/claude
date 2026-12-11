# R-SHELL: Shells, operating systems and remote hosts

Background and sources: [knowledge/shell-differences.md](../knowledge/shell-differences.md).

- **R-SHELL-1 Know where each command runs.** A command runs on exactly one target:
  - this machine;
  - an attached computer (`_host` in cloud sessions);
  - a remote host over SSH;
  - a container (`docker exec`, `kubectl exec`).

  Find the target's OS, shell, time zone and userland (GNU, BSD or BusyBox tools, Homebrew GNU tools, aliases) with this command. It works in bash, zsh, dash and BusyBox sh, and contains no single quotes, so it can be wrapped in `ssh <host> '...'` or `docker exec <container> sh -c '...'`:
  ```bash
  uname -s; echo "shell=$0 bash=${BASH_VERSION:-} zsh=${ZSH_VERSION:-}"; date "+time=%Y-%m-%d %H:%M:%S %Z %z TZ=${TZ:-unset}"; for t in bash timeout gtimeout sed gsed date gdate stat gstat readlink greadlink find gfind xargs gxargs grep ggrep rm mv cp sha256sum shasum python3 perl busybox; do printf "%s: %s\n" "$t" "$(command -v "$t" 2>/dev/null || echo missing)"; done; (command bash --version 2>/dev/null || echo "bash: none") | head -n 1; (command sed --version 2>/dev/null || echo "sed: no --version, likely BSD") | head -n 1
  ```
  - **Read the result per tool:**
    - a path is an executable file. On macOS, a `g` prefix (`gtimeout`, `gsed`) or a path containing `gnubin` means GNU from Homebrew; `sed`, `date`, `stat`, `readlink`, `find` and `xargs` under `/usr/bin` or `/bin` are BSD. For any other path (an unprefixed link in `/opt/homebrew/bin` or `/usr/local/bin`, `/opt/local` from MacPorts, a wrapper), check with `<path> --version` before relying on GNU options. On Linux, `busybox:` with a path only shows that BusyBox is installed; the tools are BusyBox applets, whose options differ from GNU, when the last line is `This is not GNU sed ...` or `ls -l` shows a tool linked to `busybox`. The last line shows whether the real `sed` found first is GNU. A path outside the standard directories can be a wrapper, for example Claude Code's own `rm` guard in cloud sessions (`~/.claude/rm-guard/.../rm`). Keep using it (`command rm` or the path found); never bypass a wrapper by calling `/bin/rm` or `/usr/bin/rm`;
    - `alias ...`, a function or a bare name is not a file. It works only in the Bash tool's own command line, not in scripts (R-SHELL-7). Check its target too: `alias timeout='gtimeout'` fails when `gtimeout` is missing. An alias on `rm`, `mv` or `cp` (for example `rm -i`) matters for R-SHELL-8;
    - `missing` means the tool is not available;
    - the second-to-last line is the version of the first `bash` on `PATH` (R-SHELL-4); `bash: none` means there is none;
    - the `time=` line shows the target's clock and time zone (R-TIME-2). `TZ=<zone>` with offset `+0000` and a cut-off zone name (for example `Asia`) means the time zone database is missing.
  - **Record the result** in `<scratch directory>/shell-targets.md`: one section per target, with the target's name, the time in UTC and the full output. A summary or your memory is not a record. Use the scratchpad directory named in the system prompt. If there is none, create one with `mktemp -d` and give its path in every message that reports a check, so that the compaction summary keeps it.
  - **When to check.** Check again:
    - before the first command on each target in a session;
    - after a context compaction. The first command after the R-RULES-8 re-read of the rules reads `shell-targets.md`, and the check is run again on each target before its next command;
    - when the result is more than 6 hours old;
    - when the user says tools or the shell changed;
    - after an error listed in R-SHELL-6.

    Commands that delete, move or overwrite also check their tools in the same command (R-SHELL-8).
  - The Claude Code tool is named "Bash", but it runs the user's shell. On a Mac that is usually zsh.
  - It also applies the user's aliases, functions and shell options from `~/.zshrc` or `~/.bashrc`. Use `command <tool>` when an alias could change a tool's behaviour.
- **R-SHELL-2 Write commands for the target system.**
  - **macOS:** zsh by default, `/bin/bash` may be the old 3.2, and the userland is BSD (`sed`, `date`, `stat`, `grep`, `xargs` take different options from GNU). Homebrew can put GNU tools first in `PATH` for some commands but not others, so check each tool you rely on.
  - **Linux:** usually bash with GNU tools. `/bin/sh` can be dash (Debian, Ubuntu), and Alpine uses BusyBox.
- **R-SHELL-3 One-off commands must work in both bash and zsh.**
  - Quote every argument that contains `* ? [ ] ^ !` or spaces, or that starts with `=` or `#`, for example `'*.md'`, `'pkg[extra]'`, `'HEAD^'`, `'^GIT_'`, and URLs with `?`. In zsh an unquoted pattern that matches nothing is an error, and with the user's `extendedglob` option `^`, `#` and `~` are patterns too.
  - Do not quote a leading `~` meant as the home directory; write `"$HOME"/...` instead.
  - Always quote variables (`"$var"`). zsh does not split unquoted `$var` on spaces. To loop over lines, use `while IFS= read -r line; do ...; done`.
    - A list from command substitution (PIDs and similar values) is never passed to a command as `$var` or `"$var"`. In zsh it stays one word: `pids=$(<command>); kill $pids` fails with `kill: illegal pid: 4466` and `16066` on the next line, and kills nothing. Loop over it, and skip empty lines: `printf '%s\n' "$pids" | while IFS= read -r pid; do [ -n "$pid" ] || continue; ...; done`. Or write the values out: `for pid in 4466 16066; do ...; done`.
      - bash runs this loop in a subshell, zsh does not: never set a variable in it that you read after `done`, and never put `exit` in it (R-SHELL-7). Its exit status is that of the last command only, so print each failure inside the loop. To keep results, write them to a scratch file, or read the list from one: `while IFS= read -r pid; do ...; done < '<scratch file>'`.
      - Give commands in the loop that read standard input `</dev/null` (R-SHELL-5), or they consume the list.
      - Never name a loop variable `path`, `status`, `argv` or another zsh special parameter; use names such as `pid`, `f` or `line`.
      - Killing still follows R-BG-5: only PIDs you recorded and checked with `ps -p`, never PIDs a pattern found.
    - File names are never collected in command substitution: it cannot hold NUL and drops trailing newlines. Select them with `find` and act with `-exec ... {} +` or `-print0 | xargs -0`; to delete, move or overwrite, follow R-SHELL-8.
    - Never use zsh-only expansions such as `${(f)...}` or `${=var}`. They fail in bash, and the Claude Code safety check can refuse them ([knowledge/harness-conflicts.md](../knowledge/harness-conflicts.md)).
  - Use `printf`, not `echo -e` or `echo -n`.
  - Do not use arrays, `[[ ]]`, `${var,,}`, `mapfile`, `declare -A` or `read -a` in one-off commands. If you need them, write a bash script (R-SHELL-4).
  - **Never store a command in a variable** and run it as `$cmd`. zsh does not split the variable into words, so the command does not run as intended. For example, `S="ssh -o BatchMode=yes <host>"; $S 'cat <file>' > backup` fails in zsh with `command not found: ssh -o BatchMode=yes <host>`, and the redirection still empties `backup`. Write the command out each time, or define a function:
    ```bash
    ssh_db1() { ssh -n -o BatchMode=yes -o ConnectTimeout=10 <host> "$@"; }
    ```
    Do not work around this with `eval`, `${=cmd}` or `sh -c "$cmd"`. This applies in scripts too. Define the function in the same tool call that uses it: like variables, functions do not persist between calls (R-SHELL-6). Give it a distinctive name, such as `ssh_<host>`: zsh refuses to define a function whose name is an alias.
  - **Never use `PIPESTATUS` (bash) or `pipestatus` (zsh)** in one-off commands; in the other shell the value is empty. To check every stage of a pipeline, write a bash script with `set -o pipefail` (R-SHELL-4), or avoid the pipeline: write the output to a file, check the exit code, then process the file.
  - For tools that differ between GNU and BSD, use options both support, or check the userland first (R-SHELL-1).
    - Edit files in place with `perl -pi -e '...' file`, or write to a temp file and `mv` it back. Do not use `sed -i`.
    - Do date arithmetic with `python3` or `perl`, not `date -d` or `date -v`. Check `command -v python3` first: it can be missing in containers, and on a Mac without Command Line Tools it is only an installer stub.
- **R-SHELL-4 Scripts.**
  - **Write a script, not a one-off command,** for:
    - a command with more than one step that changes something, for example backup, edit and reload;
    - a command on a remote host or production (R-SHELL-9) that is more than one simple command or pipeline;
    - a loop over several hosts.

    Write it to the scratch directory, check it as below, and run it with the `bash:` path that R-SHELL-1 found on the target that runs it. Locally: `"<bash path>" <script>`. On a remote host: `ssh -o BatchMode=yes <host> '<remote bash path> -s' < <script>`. If that bash is 3.2 (macOS `/bin/bash`), keep the script compatible with 3.2. The Claude Code tool's shell never parses the script itself. A script that changes something is a major change: have it reviewed before it runs, unless the user waives the review (R-REVIEW-1) (R-REVIEW-1), even when it only wraps commands from a reviewed plan or runbook.
  - Start with `#!/usr/bin/env bash` and `set -euo pipefail`.
  - Run it with bash by its path as above, never with `sh script.sh`, and never `source` it unless it is meant to be sourced.
  - Check the syntax first with `bash -n script.sh`. Also run `shellcheck` when it is installed.
  - A script that must also run on macOS stays compatible with bash 3.2 and with both BSD and GNU tools. Otherwise it checks its requirements at the top and fails with a clear message.
- **R-SHELL-5 SSH.**
  - Check the host first without hanging:
    ```bash
    ssh -n -o BatchMode=yes -o ConnectTimeout=10 <host> 'echo "login_shell=$SHELL user=$(id -un)"; <the R-SHELL-1 command>'
    ```
    The R-SHELL-1 command contains no single quotes, so it fits inside the single-quoted string. If the login shell may be csh, tcsh or fish, or the check fails with a syntax error, run it as `ssh -o BatchMode=yes -o ConnectTimeout=10 <host> 'sh -s' <<'EOF'` with the command in the heredoc.
  - The local shell expands anything outside single quotes before ssh sends it. `ssh host "echo $HOME"` prints the *local* home.
    - Put remote commands in single quotes, or send a script through a quoted heredoc:
      ```bash
      ssh -o BatchMode=yes <host> 'bash -s' <<'EOF'
      set -euo pipefail
      # commands run on the remote host
      EOF
      ```
    - Inside the heredoc, give commands that read stdin (`read`, `ssh`, `docker exec -i`) `</dev/null`, or they consume the rest of the script as input.
    - To pass a local value, quote it for the remote shell: `ssh <host> "bash -s -- $(printf %q "$value")" <<'EOF'`. This is safe only for printable single-line values: the remote *login* shell parses the quoting, and sh/dash misread bash's `$'...'` form. For anything else, copy a file over first.
  - **Give every `ssh` that does not need standard input `-n`** (or `</dev/null`): in loops, functions, scripts and heredocs alike. Otherwise it reads the input meant for the next commands, and they never run. Only an `ssh` whose standard input is fed on purpose keeps it: a script (`ssh <host> 'bash -s' < <script>`) or data (`... | ssh <host> 'cat > <file>'`). Never feed a script to an `ssh -n` function: `ssh -n <host> 'bash -s' < <script>` runs nothing and exits 0.
  - The remote login shell can be bash, zsh, sh or something else. A non-interactive SSH command may get a different `PATH` from an interactive login.
    - Run `bash -s` explicitly; use `bash -l -s` when you need the login environment.
    - Use absolute paths for tools outside the standard directories.
    - ssh joins its arguments with spaces, so `ssh host bash -lc 'cd /x && pwd'` does not run the command it appears to run. Keep the whole remote command in one single-quoted string, or use the heredoc.
  - Never let a command wait for input. Use `-o BatchMode=yes` and `sudo -n`, and do not use `ssh -t` unless a TTY is required. On production, any `sudo` needs approval, even with `-n` (R-SHELL-9, "No privilege change").
  - Name the host in every message that reports a remote command.
  - Commands that change state on a remote host need approval (R-PERM-3). Production hosts count as production.
- **R-SHELL-6 On a shell error, find the cause before retrying.**
  - These errors usually mean the wrong shell, the wrong userland or the wrong host: `no matches found`, `bad substitution`, `Syntax error: "(" unexpected`, `[[: not found`, `illegal option`, `invalid option`, `command not found`, `sed: can't read : No such file or directory`.
  - Re-check R-SHELL-1 and fix the cause. Do not cycle through variants of the command. `command not found: timeout` on macOS means no `timeout` is on `PATH`: macOS has none, and Homebrew coreutils may be missing or provide only `gtimeout`. Use `gtimeout` only if the check found it as a file; otherwise use the Bash tool's `timeout` parameter (R-SHELL-7).
  - Environment variables do not persist between Claude Code tool calls. Set them in the same command that uses them.
- **R-SHELL-7 Use only tools that the check found.** Never assume that a tool exists or which version it is.
  - Use the tools R-SHELL-1 found on that target. On macOS with Homebrew coreutils, call the GNU tools by their `g` names (`gtimeout`, `gdate`, `gstat`), unless the check shows the unprefixed name resolving to a `gnubin` path, or to a Homebrew `bin` link that `<path> --version` shows to be GNU. `gsed`, `gfind` and `gxargs` come from separate Homebrew packages, so check them too.
  - **Time limits.** Prefer the Bash tool's `timeout` parameter and the tools' own time-out options (R-BG-3). Wrap a command with `timeout` or `gtimeout` only by the name the check found as an executable file (Linux: `timeout`; macOS: whichever Homebrew provides). BusyBox's `timeout` can take different options; check `timeout --help` first.
  - **Aliases and functions** from `~/.zshrc` or `~/.bashrc`, such as `alias timeout=gtimeout`, are applied to the Bash tool's command line. Scripts, `bash -c`, `sh -c`, `sudo`, `env`, `xargs`, `find -exec`, SSH and other machines normally do not see them. Use the real executable name there.
  - **Guard GNU-only tools.** A script or command that needs a tool checks that it resolves to an executable file (an alias or function also passes `command -v`). If it does not, the command stops before changing anything. In a script:
    ```bash
    case $(command -v gtimeout 2>/dev/null) in /*) ;; *) printf '%s\n' 'gtimeout not found' >&2; exit 1 ;; esac
    ```
    In a one-off command, run the tool by the path found. Do not put `exit` in a one-off command or in text the user pastes into a terminal, and never put a guard inside `( )`, a pipeline or `$( )`, where `exit` ends only that subshell:
    ```bash
    p=$(command -v gtimeout 2>/dev/null); case $p in /*) "$p" 60 <command> ;; *) printf '%s\n' 'gtimeout not found' >&2; false ;; esac
    ```
    Put every later step inside the `/*)` branch, or join it with `&&` after `esac`; `false` does not stop steps joined with `;`.
  - **Same name, different tool.** Some tools have several implementations under one name, with different options and exit status: for example `arping` (iputils or Thomas Habets), `nc`/`netcat` (OpenBSD, GNU, Nmap `ncat`, BusyBox), `ping` (iputils, inetutils, BSD, BusyBox), `awk` (gawk, mawk, BSD, BusyBox), `sed` (GNU, BSD, BusyBox) and `timeout` (GNU or BusyBox). Before a command, guard or check relies on such a tool's options or exit status:
    - **Identify it without running it first,** as the same user and with the same `PATH` that the command or script will run with: two implementations can be installed at different paths, and `PATH` picks one. Under `sudo`, the search path is sudoers `secure_path`, not root's login `PATH`; running the identification with `sudo` on production needs approval (R-SHELL-9, "No privilege change", allows no `sudo`). Run `command -v <tool>`; then, in separate calls, `readlink -f <path>` and `ls -l <path>` on the path it printed (a BusyBox link shows here); then the package that owns the file (`dpkg -S <path>` and `dpkg-query -W <package>`, or `rpm -qf <path>`). If `dpkg -S` finds no owner for the resolved path, as can happen on hosts with a merged `/usr`, also try the path `command -v` printed. These are reads under R-SHELL-9.
    - Run the tool itself (`--version`, `-V`, `--help`) only after that, and only with an option that the identified implementation's documentation says only prints. The same letter can do other things elsewhere: Habets `arping -V <tag>` sets a VLAN tag. On production, this follows R-SHELL-9: if the documentation does not confirm the option only prints, ask.
    - Look up what the options and exit status you use mean in that implementation's own documentation or source for that version, not from memory.
    - Record the commands, the verbatim output, the target and the time in `shell-targets.md` (R-SHELL-1), and give that record to the reviewer (R-REVIEW-1).
    - A script that relies on the tool calls it by the absolute path that was checked. Before its first change, it confirms that this path is still owned by the checked package (for example with `dpkg -S`), and stops otherwise, as in "Guard GNU-only tools" above. It may also check the expected first line of `--help`, but only after the path check passes. The tool can differ between hosts and after a package change.

    If you cannot tell which implementation runs, do not rely on its exit status or options: ask, or use a check whose result does not depend on the implementation. See [knowledge/shell-differences.md](../knowledge/shell-differences.md).
  - **Code for another machine.** For a script run on another target, such as over SSH, in a container or by the user in their own terminal, check that target, not the machine you run on. If you cannot check it, write the script for both GNU and BSD tools and have it check its requirements at the top (R-SHELL-4).
- **R-SHELL-8 Commands that delete, move or overwrite.** This covers `rm`; `mv` and `cp` onto existing files; `>` redirection onto an existing file; `find -delete`; `xargs rm`; in-place edits; `rsync --delete`; git commands that discard work (`git clean`, `git reset --hard`, `git checkout -- .`, `git checkout -f`, `git restore`, `git switch --discard-changes`, `git stash drop`, `git stash clear`, `git branch -D`); bulk deletes in other tools; and code you write that deletes, moves or overwrites files on a system, such as a maintenance script or an image build step (see below).
  - **Approval** follows R-PERM-3: every delete except your own scratch files and the caches below, as R-PERM-4 allows, every change to config, a remote host or production. Discarding uncommitted, stashed or unpushed work with the git commands above counts as a delete and needs approval. Other edits in the current working tree follow R-PERM-2. Whenever approval is needed, the request shows the exact command, the target and the dry-run result.
  - The checks below apply to every such command, including those that need no approval, except overwriting files you created in your own scratch directory; the path guards still apply there.
  - **Check the target first, in the same command:**
    - the shell and the tools the command uses (R-SHELL-1, R-SHELL-7);
    - call `command rm`, `command mv`, `command cp` (or the absolute path found), so that aliases and functions such as `rm -i` or `rm=trash` do not change what runs;
    - the working directory. The Claude Code tool can reset it between calls, so use absolute paths, and never rely on a `cd` from an earlier call.
  - **Dry run first.** List exactly what would change, on the same target with the same tools and paths: `find ... -print` before `find ... -delete`, `rsync --dry-run`, `git clean -n`, or `ls -ld -- <paths>`. For in-place edits and `>` redirection, show the diff or the content that would be lost. For a command without a dry-run option (`git reset --hard`, `git checkout -- .`, `git stash drop`), show what would be lost (`git status --short`, `git diff --stat`, `git stash show`). Run it in its own tool call and read the output before the command that changes anything (R-SHELL-9).
    - Report the count and the paths; for long lists, the count, a sample and the scratch file with the full list.
    - If anything is unexpected (more files than expected, paths outside the intended directory, an empty or root path), stop and report.
  - **Guard every path.**
    - Quote variables, and stop if one is empty: `"${dir:?}"`.
    - Put `--` before paths.
    - Never let an unquoted shell glob decide what is deleted. Its result depends on shell options: in zsh an unmatched pattern is an error (`NOMATCH`); in bash it stays as literal text (an error with `failglob`); with bash `nullglob` or zsh `NULL_GLOB` it disappears, so `find *.tmp -delete` becomes `find -delete` and GNU find deletes everything under the working directory; `dotglob`/`GLOB_DOTS` decide whether hidden files match. Select files with `find <absolute dir>` and a quoted `-name` pattern instead.
    - Never combine `-prune` with `-delete`. `-delete` turns on depth-first traversal, which disables `-prune`; BSD/macOS find then deletes inside the excluded directories, unlike the dry run. Exclude with `! -path '<dir>/*'` instead. Put `-delete` last.
    - Never write a trailing `/` on a path that may be a symbolic link: `rm -r link/` deletes the contents of the link's target. Check with `ls -ld -- <path>` (type `l`).
    - Pass file lists NUL-separated (`find ... -print0 | xargs -0 rm --`) or use `find ... -exec rm -- {} +`. Never pipe newline-separated names to `xargs`. `command` is a shell builtin: inside `xargs`, `find -exec`, `sudo` or `env`, write the plain name or the absolute path found, because aliases do not reach them anyway (R-SHELL-7). To delete a saved list: `xargs -0 rm -- < '<scratch file>'`.
  - **Run the command you dry-ran,** changing only the action (for example `-print` to `-delete`). For more than a few paths, save the dry-run list NUL-separated (`-print0`) to a scratch file and delete exactly that list. Otherwise re-count in the same command and stop if the count differs from the approved one. Afterwards verify the result, for example that the paths are gone and nothing else changed.
  - **Code that deletes, moves or overwrites files on a system** (a Python or Go maintenance script, a build step that prunes an image, and so on; not the normal file output of the program you are developing) follows the same steps: a dry run that lists what it would change, approval under R-PERM-3 before it runs on anything but your own scratch files as R-PERM-4 allows, a run of exactly the dry-run list, and a check afterwards. It is reviewed under R-REVIEW-1. When it takes its paths from a list (a dpkg `.list` file, a package manifest, an `rsync` or `tar` listing):
    - Join each listed path to the target root after removing its leading `/`: `os.path.join(root, "/lib")` returns `/lib`, the host path.
    - Resolve symbolic links inside the target root, not on the host: an absolute target such as `/usr/lib` means `<root>/usr/lib`. Use `chroot <root> realpath -m -- <path>` (needs root and a `realpath` in the image), or resolve one component at a time against the root. `os.path.realpath` and `os.path.isdir` resolve absolute targets on the host.
    - Never delete, move or overwrite a symbolic link whose target, resolved inside the root, is a directory, or whose target is missing or cannot be resolved; skip and report it. Also skip every path that the list itself names as a directory (the parent of another listed path). On merged-`/usr` systems `/lib`, `/bin`, `/sbin` and `/lib64` are links to directories, and package lists name them.
    - Stop with an error if a path, resolved inside the root, leaves the root. For a link, check its parent directory, because the link itself is what gets deleted. Compare whole path components (`os.path.commonpath([root, p]) == root`, with `root` already resolved), not string prefixes: `/mnt/img2` starts with `/mnt/img`.
    - Add a unit test with a fake tree that holds a relative and an absolute link to a directory, a dangling link, and a path that leaves the root.
  - **Bulk changes to an image or a file system** (deleting or rewriting many files in a root file system, an ISO tree or a VM disk) run first on a copy, or on a snapshot or overlay when a copy is too large; if neither is possible, say so and ask before the real run. On the copy, record before and after the file list and the type and target of key paths (`ls -ld -- <root>/lib <root>/bin <root>/sbin <root>/lib64 <root>/usr/lib`). Check that exactly the dry-run paths changed, that the key paths kept their type and target, and that the space freed or the size change is plausible. Only then apply the change to the real build or disk.
  - **Unexpected numbers stop the work** (R-ACC-6).
  - **Caches your own command created** (R-PERM-4). You may delete these without approval, and only these:
    - Python caches: `__pycache__` directories that hold only `*.pyc` files, and `.pytest_cache`, `.mypy_cache` and `.ruff_cache` directories that hold a `CACHEDIR.TAG` file;
    - inside the current git working tree on this machine (locally, or in the cloud session's own container); never on an attached computer (`_host`), a remote host, a container you exec into, a server, an image or production; never inside `.git`, `.venv`, `venv` or `node_modules`;
    - only directories that a listing taken before your commands shows did not exist. Before the first command that may create them, in its own call, save the listing to scratch files:
      ```bash
      find "$(git -C '<absolute repo dir>' rev-parse --show-toplevel)" \( -name .git -o -name .venv -o -name venv -o -name node_modules \) -prune -o \( -name __pycache__ -o -name .pytest_cache -o -name .mypy_cache -o -name .ruff_cache \) -prune -print > '<scratch directory>/caches-before.raw' && LC_ALL=C sort '<scratch directory>/caches-before.raw' > '<scratch directory>/caches-before.txt' && echo listing-ok
      ```
      The listing counts only when it printed `listing-ok`. After the commands, run the same listing into `caches-after.txt`, and delete only the paths that `LC_ALL=C comm -13 '<scratch directory>/caches-before.txt' '<scratch directory>/caches-after.txt'` prints. Without a valid listing from before, deleting needs approval (R-PERM-3);
    - only real directories (`ls -ld` type `d`, not a symbolic link) whose content git does not track: `git -C '<absolute path>' ls-files -- .` exits 0 and prints nothing. This also covers a nested repository or submodule. On any error, deleting needs approval.

    The dry run, in its own call, shows `ls -ld -- '<path>'` and `find '<path>' ! -type d -print` for each path. Stop if a `__pycache__` holds anything but `*.pyc` files, or a cache directory has no `CACHEDIR.TAG`. All other checks of this rule apply: `command rm -r -- '<absolute path>'` for each listed path, and a check afterwards. Name the deleted paths in your report.
  - **Prevent caches in development and local work.** Not creating them is better than deleting them. On the command, not in the project's config (changing it is a config change, R-PERM-3):
    - Python: `PYTHONDONTWRITEBYTECODE=1` or `python3 -B`, or `PYTHONPYCACHEPREFIX='<scratch directory>/pycache'` to write bytecode outside the repository;
    - syntax checks: `python3 -B -c 'import sys; compile(open(sys.argv[1], "rb").read(), sys.argv[1], "exec")' <file>`, or `PYTHONPYCACHEPREFIX='<scratch directory>/pycache' python3 -m py_compile <file>`. `python3 -m py_compile` writes `__pycache__` even with `PYTHONDONTWRITEBYTECODE=1` or `-B`;
    - pytest: `-p no:cacheprovider`, plus `PYTHONDONTWRITEBYTECODE=1` (its assertion rewriting writes bytecode); mypy: `--cache-dir='<scratch directory>/mypy'`; ruff: `--no-cache`.
- **R-SHELL-9 Before a command on a remote host, a container, a cluster (`kubectl`, `oc`), a database or production.** Before you run it, state in your message:
  - **the target or targets** (R-SHELL-1), and for PostgreSQL whether each is the primary or a standby;
    - **Name the target in the command.** For a tool that picks its target from a current or default setting, name the target in every command, also in scripts you write and in read-only checks. This naming requirement (not the other items of this rule) applies to every command of these tools, also outside the systems this rule lists:
      - `kubectl` and `oc`: `--context=<context>`, and `-n <namespace>` (or `-A`) for namespaced resources; `--kubeconfig=<absolute file>` when the file is not `~/.kube/config`, when `KUBECONFIG` lists several files, or when the context name is not unique across them. `helm --kube-context=<context>` with `-n`, and `--kubeconfig` in the same cases; `flux --context=<context>`;
      - `docker --context=<context> <subcommand>` (a global option, before the subcommand);
      - `gcloud --project=<project>` (and `--account=<account>` when several accounts are logged in), `aws --profile=<profile>`, `az` with `--subscription=<subscription>` on every command that takes it, and `--region` where the service is regional;
      - any other tool that takes its target from configuration or the environment (for example `terraform` workspaces, `psql` service files, `vault`, `argocd`, ssh host aliases): name the target in the command; if the tool cannot, set it for that command only (`KUBECONFIG=<file>`, `PGSERVICE=<name>`, `TF_WORKSPACE=<name>`, `VAULT_ADDR=<url>`), or ask. Check what an ssh alias resolves to with `ssh -G <alias>`.

      Commands that only read the local configuration, such as `kubectl config get-contexts`, need no target. Never rely on the current context, namespace, project or profile: it may belong to another organization, and another session can change it at any time. Take the values from the user's configuration or instructions for that target, record them with the target in `shell-targets.md`, and ask when you are not sure which belongs to the target.
      - When several contexts, profiles or accounts reach the same target, choosing one is the "No privilege change" decision below: ask unless the user's configuration or instructions name it.
      - For a context whose credentials come from an `exec` plugin (for example GKE or EKS), check that the kubeconfig names the account or profile the plugin uses, or set it for that command only (for example `CLOUDSDK_CORE_ACCOUNT=<account>` or `AWS_PROFILE=<profile>` before `kubectl`); otherwise the plugin uses the current one, so ask.
      - Run project scripts, Makefiles and other tools that call these tools without naming the target (for example `make deploy`) only after you have checked which target they reach, or with the target set for that command; otherwise ask.
  - **the shell that will parse it:** the local shell, the remote login shell, or the bash that runs the script (R-SHELL-4);
  - **the time limit** (R-BG-3);
  - **each statement, classified as read or write,** including each SQL statement in `psql -c` or `-f`, and each command inside `ssh '...'`, `kubectl exec -- sh -c '...'` or a heredoc. A command with any write is not a check, whatever its purpose. Writes that are easy to miss include:
    - PostgreSQL: `EXPLAIN ANALYZE` (it runs the statement), `pg_switch_wal()`, `CHECKPOINT`, `nextval()`, `setval()`, `SELECT ... FOR UPDATE` or `FOR SHARE`, `VACUUM`, `ANALYZE`, `REFRESH MATERIALIZED VIEW`, `pg_terminate_backend()`, `pg_cancel_backend()`, `pg_reload_conf()`, `pg_stat_reset()`, `pg_stat_statements_reset()`, `pg_create_restore_point()`, replication-slot functions, `COPY ... TO '<file>'`, and any function you have not checked;
    - `kubectl` or `oc`: `rollout restart`, `annotate`, `label`, `scale`, `delete`, `cordon`, `drain`, `debug`, `cp`, `run`, `exec` into a command that writes, `oc adm must-gather` (creates a namespace and pods), and `oc project`, `oc login`, `kubectl config use-context` or `set-context` (they change the kubeconfig, and with it the target of every later command);
    - `patronictl`: `reinit`, `restart`, `reload`, `switchover`, `failover`, `pause`, `resume`, `edit-config`, `remove` and `flush`;
    - `systemctl`: `start`, `stop`, `restart`, `reload`, `enable`, `disable`, `mask`, `kill`, `daemon-reload` and `reset-failed`; `journalctl --rotate` or `--vacuum-*`;
    - `curl` with `-d`, `--data*`, `--json` or `-F` (POST), `-T` (PUT), or `-X` other than `GET` or `HEAD`; also a GET to an endpoint that triggers an action;
    - anything else whose effect you cannot confirm from its documentation. If unsure, treat it as a write.
  - **For a command that writes, the guards** that stop before the first write when a precondition fails, inside the script itself: `set -euo pipefail`, and explicit checks that a backup is not empty and matches the source, for example with `sha256sum` or `shasum -a 256`, whichever R-SHELL-1 found. Compare only the hash (the first field), because the file names differ.
  - **A pre-check whose output you must read** to decide whether a write goes ahead runs in its own tool call. Read its output, then run the write in a later call. Chaining a check and a write with `&&` in one call is allowed only when the check's exit status alone enforces the condition, such as the hash check in R-REVIEW-1 or a guard inside the script. This also applies to R-SHELL-8 commands: run the dry run in its own call and read it first. The tool, path and count guards that R-SHELL-8 puts in the same command stop on their exit status, so they may share the call.

  Every command on production needs approval (R-PERM-3), except the read-only production checks below. A command on a remote host needs approval when any statement writes (R-SHELL-5). Put the items above in the approval request.
  - **Read-only production checks** (R-PERM-4) run without approval only when your system prompt lists this exception (the prompt from 2026.12.08.3 or later), and only when all of these hold:
    - **Shell commands only.** It is a command this rule covers, run in the shell. Reads of production through MCP tools, connectors, cloud consoles or the browser still need approval.
    - **It only reads.** Every statement is a read under the classification above, and its documentation confirms that it changes nothing. If you are not sure, treat it as a write. Side effects that every read has (access and audit log entries, a login record, locks held only while the statement runs) do not count.
    - **No privilege change.** Run as the identity that the user's configuration (for example `~/.ssh/config`, the kubeconfig, `~/.pg_service.conf`) or the user's instructions for this task use for that target. A tool's default identity also counts: ssh's local user name when the command runs from the user's own computer (a local session or `_host`); psql's default role for a login that counts, wherever psql runs; and the image's default user (or the pod's `securityContext`) for `docker exec` without `-u`/`--user` and for `kubectl exec`. An identity used earlier in the task with approval does not count. From the cloud container, where the default identity is the container's own user, ask unless the configuration or instructions name the user: this covers ssh without a configured `User` and psql run in the container without a named role. This condition also applies to the R-SHELL-1 target check. On production, any command or option that runs as another user, group, role or identity needs approval (R-PERM-3), even when the command only reads. Examples:
      - `sudo` (also `sudo -n` and `sudo -u`), `su`, `doas`, `pkexec`, `run0`, `runuser`, `setpriv`, `sg`, `newgrp`, `nsenter`, `chroot`, `machinectl shell`;
      - an `ssh` login other than the configured one (`user@`, `-l`, `-o User=`);
      - `docker exec -u`/`--user` or `--privileged`;
      - `kubectl` or `oc` with `--as`, `--as-group` or `--as-uid`, or with other credentials for the same cluster (`--user`, `--token`, or a context with another user or with impersonation). Selecting a named target's own context or kubeconfig, as the user's configuration defines it, is not a privilege change;
      - PostgreSQL with another role: `psql -U`, `PGUSER=`, `user=` or `postgresql://<role>@` in a connection string, `SET ROLE`, `SET SESSION AUTHORIZATION`;
      - cloud impersonation, such as `gcloud --impersonate-service-account` or `aws sts assume-role`, or another account or profile than the configured one (`gcloud --account`, `AWS_PROFILE`, `--profile`).

      Where root is already the configured login, this condition is met, and the other conditions still apply.
    - **It is simple.** One simple command or pipeline per tool call (R-SHELL-4); run several checks as several tool calls. Statements joined with `;`, `&&`, `||`, `&` (background) or a newline count as several commands, also inside `( )`, `{ }`, `sh -c` or the command string sent to `ssh`, `docker exec` or `kubectl exec`. One simple command or pipeline inside `sh -c` is one command. No heredoc, `bash -s`, script, loop over hosts, follower, watcher or port forward (R-BG-5). The one exception to this condition is the R-SHELL-1 target check (the identity condition still applies), sent as R-SHELL-5 shows with the `ssh` options below (for the heredoc form, without `-n`), or through `docker exec` or `kubectl exec` as R-SHELL-1 shows: it only reads and may run under this exception. It runs without a remote `timeout`, which cannot bound a list of commands and whose presence the check finds out; it ends within seconds, and `ConnectTimeout` and the tool's time-out bound it.
    - **It is light and bounded.** Set limits inside the command, because a client that stops can leave the server working (R-BG-3):
      - `ssh -n -o BatchMode=yes -o ConnectTimeout=10 -o ControlPath=none -o ForwardAgent=no -o ClearAllForwardings=yes`. If `ssh -G <host>` shows a `proxyjump` or `proxycommand` line, ask instead: the inner connection reads the user's own configuration and can leave a process running (R-BG-5).
      - On the target, run the command under `timeout <seconds>`, also inside `kubectl exec` and `docker exec`: `timeout` or `gtimeout`, by the name R-SHELL-1 found as a file; for BusyBox, check `timeout --help` first (R-SHELL-7). Where the target has no usable `timeout`, run only commands that end by themselves within seconds (no recursive `find`, `grep -r` or `du` over large trees); otherwise ask.
      - `kubectl --request-timeout=30s` for API calls, and `curl --max-time 30`.
      - Databases: only PostgreSQL. Set `PGOPTIONS='-c statement_timeout=30s -c lock_timeout=1s -c default_transaction_read_only=on'` where `psql` runs, which is on the remote side for `ssh` or `kubectl exec` (for example `ssh <options> <host> 'env PGOPTIONS="-c statement_timeout=30s -c lock_timeout=1s -c default_transaction_read_only=on" timeout 60 psql -X -c "SELECT ..."'`); it also makes a misclassified write fail. Use `psql -X`, so that a `~/.psqlrc` on the host runs nothing. A `SELECT` only on an indexed key or a small table, with a `LIMIT`; no `count(*)` over a large table, sort on an unindexed column or join of large tables. Other databases (MySQL, Redis, MongoDB and others) need approval.
      - Logs only with bounds (`--tail`, `--since`, `-n`). No full scan, dump or export, heap or profile dump, load test or paid API call (R-PERM-1).
    - **It reads no secrets,** and no more customer or personal data than the task needs (R-SEC-2). Every configuration file on production may hold secrets: print only named non-secret keys, by allow-list or masking, never a whole file (no `cat` of a configuration file). Never print the environment (`env`, `printenv`; using `env` to set a variable for a command is fine), credential files, Secret objects, or `kubectl describe` of pods, workloads or ConfigMaps. With `kubectl get`, use only the default output, `-o wide`, `-o name` or `-o jsonpath` with named non-secret fields, no other output format. Never call actuator, debug or dump endpoints (`/actuator/env`, `/actuator/heapdump`, `/debug/pprof`). Put no credential value in the command line (`PGPASSWORD=`, `curl -u`, an `Authorization` header).
    - **Named targets only.** Only hosts and systems the user named for this task, directly or through a runbook they asked you to follow. Any other target needs approval first.
  - Before a check, state the R-SHELL-9 items in your message (the targets, and for PostgreSQL primary or standby; the shell; the time limit; each statement marked as a read), then run it without waiting for a reply.
  - Subagents and unattended runs, such as scheduled tasks, use this exception only when their prompt explicitly allows read-only production checks (R-RULES-13). Reviewers never do (R-REVIEW-1).
  - If a check turns out to have changed something, stop and report it at once. If it printed a secret, R-SEC-5 applies.
- **R-SHELL-10 Test harnesses fail closed.** A local test of code that reads from or writes to production, a cluster, a remote host, a database or other shared data, using stubs in place of tools such as `oc`, `kubectl`, `ssh`, `psql` or cloud CLIs, must never reach the real system, even when a step fails.
  - **Read the code under test first** for anything that gets around `PATH`: absolute tool paths, changes to `PATH`, `sudo`, `env -i`, `--kubeconfig`, `--server` or `--token`, `ssh -F` or `-i`, and SDK clients (Python `kubernetes`, `boto3`, `psycopg` and similar). If you find any, do not run it locally: stub at that level, or ask.
  - **The harness is a bash script** (R-SHELL-4) in your own scratch directory. Start it without `cd` and with a clean environment:
    ```bash
    env -i HOME='<scratch>/home' PATH='<stub dir>:<tool dir>' KUBECONFIG='<scratch>/empty-kubeconfig' PGPASSFILE=/dev/null STUB_ONLY=1 '<bash path>' '<harness>'
    ```
    - `HOME` is an empty scratch directory, which hides `~/.kube`, `~/.aws`, `~/.config/gcloud` and `~/.azure`. `KUBECONFIG` names an existing empty file: when it is unset or empty, `kubectl` and `oc` read `$HOME/.kube/config` (`[Inferred]` from client-go's loading rules, 2026-12-07). `env -i` drops inherited variables such as `AWS_*`, `GOOGLE_APPLICATION_CREDENTIALS`, `PG*`, `KUBERNETES_SERVICE_*`, `BASH_ENV` and `SSH_AUTH_SOCK`. `ssh` still finds `~/.ssh` through the password database (`[Inferred]` from the OpenSSH source, 2026-12-07), so for `ssh` only the `PATH` guard below protects.
    - `<tool dir>` is a scratch directory of symbolic links to exactly the other tools the test needs (`ln -s "$(command -v jq)" '<tool dir>/jq'`, including `bash` if scripts use `#!/usr/bin/env bash`). Never put system or package directories (`/usr/bin`, `/bin`, `/usr/local/bin`, `/opt/homebrew/bin`, `/snap/bin`) on the harness `PATH`: they hold `ssh`, and often `kubectl`, `oc` or `psql`.
  - **Guard first.** The harness starts with `set -euo pipefail`, then checks the marker, that each stubbed tool resolves to its stub, and that every other tool that can reach a real system resolves to nothing:
    ```bash
    [ "${STUB_ONLY:-}" = 1 ] || exit 99
    for t in oc; do [ "$(command -v "$t")" = '<stub dir>/'"$t" ] || exit 99; done
    for t in kubectl helm ssh scp rsync psql mysql curl aws gcloud az; do ! command -v "$t" >/dev/null 2>&1 || exit 99; done
    ```
    Stubs never call the real tool. A test-only copy of the code in the scratch directory may add the marker check; never add it to the reviewed or committed file.
  - **Test the guard with decoys, never the real tool:** put a fake `oc` that only prints a warning first on `PATH`, and in a second run rename the stub directory. Both runs must exit 99 before any stub runs.
  - **Prefer a machine where you have checked that no credentials for the real system exist** (no `~/.kube/config`, `~/.aws`, or `~/.ssh` keys for those hosts), for example a cloud session, or the test machine `claude` after that check (R-BG-6).
  - The harness and the stubs are code that runs: R-REVIEW-1 applies to them, and reviewers follow R-REVIEW-1 ("Reviewers run nothing against real systems").
