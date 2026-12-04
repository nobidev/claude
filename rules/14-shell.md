# R-SHELL: Shells, operating systems and remote hosts

Background and sources: [knowledge/shell-differences.md](../knowledge/shell-differences.md).

- **R-SHELL-1 Know where each command runs.** A command runs on exactly one target:
  - this machine;
  - an attached computer (`_host` in cloud sessions);
  - a remote host over SSH;
  - a container (`docker exec`, `kubectl exec`).

  Before the first command on a target in a session, find its OS, shell and userland (GNU or BSD tools) once, and reuse the result:
  ```bash
  uname -s; echo "shell=$0 bash=${BASH_VERSION:-} zsh=${ZSH_VERSION:-}"; (sed --version 2>/dev/null || echo 'sed: no --version, likely BSD') | head -1
  ```
  - The Claude Code tool is named "Bash", but it runs the user's shell. On a Mac that is usually zsh.
  - It also applies the user's aliases, functions and shell options from `~/.zshrc` or `~/.bashrc`. Use `command <tool>` when an alias could change a tool's behaviour.
- **R-SHELL-2 Write commands for the target system.**
  - **macOS:** zsh by default, `/bin/bash` may be the old 3.2, and the userland is BSD (`sed`, `date`, `stat`, `grep`, `xargs` take different options from GNU). Homebrew can put GNU tools first in `PATH` for some commands but not others, so check each tool you rely on.
  - **Linux:** usually bash with GNU tools. `/bin/sh` can be dash (Debian, Ubuntu), and Alpine uses BusyBox.
- **R-SHELL-3 One-off commands must work in both bash and zsh.**
  - Quote every argument that contains `* ? [ ] ^ !` or spaces, or that starts with `=` or `#`, for example `'*.md'`, `'pkg[extra]'`, `'HEAD^'`, `'^GIT_'`, and URLs with `?`. In zsh an unquoted pattern that matches nothing is an error, and with the user's `extendedglob` option `^`, `#` and `~` are patterns too.
  - Do not quote a leading `~` meant as the home directory; write `"$HOME"/...` instead.
  - Always quote variables (`"$var"`). zsh does not split unquoted `$var` on spaces. To loop over lines, use `while IFS= read -r line; do ...; done`.
  - Use `printf`, not `echo -e` or `echo -n`.
  - Do not use arrays, `[[ ]]`, `${var,,}`, `mapfile`, `declare -A` or `read -a` in one-off commands. If you need them, write a bash script (R-SHELL-4).
  - For tools that differ between GNU and BSD, use options both support, or check the userland first (R-SHELL-1).
    - Edit files in place with `perl -pi -e '...' file`, or write to a temp file and `mv` it back. Do not use `sed -i`.
    - Do date arithmetic with `python3` or `perl`, not `date -d` or `date -v`. Check `command -v python3` first: it can be missing in containers, and on a Mac without Command Line Tools it is only an installer stub.
- **R-SHELL-4 Scripts.**
  - Start with `#!/usr/bin/env bash` and `set -euo pipefail`.
  - Run with `bash script.sh`, not `sh script.sh`, and never `source` it unless it is meant to be sourced.
  - Check the syntax first with `bash -n script.sh`. Also run `shellcheck` when it is installed.
  - A script that must also run on macOS stays compatible with bash 3.2 and with both BSD and GNU tools. Otherwise it checks its requirements at the top and fails with a clear message.
- **R-SHELL-5 SSH.**
  - Check the host first without hanging:
    ```bash
    ssh -o BatchMode=yes -o ConnectTimeout=10 <host> 'uname -a; echo "$SHELL"; id -un; (sed --version 2>/dev/null || echo "sed: no --version, likely BSD") | head -1'
    ```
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
  - The remote login shell can be bash, zsh, sh or something else. A non-interactive SSH command may get a different `PATH` from an interactive login.
    - Run `bash -s` explicitly; use `bash -l -s` when you need the login environment.
    - Use absolute paths for tools outside the standard directories.
    - ssh joins its arguments with spaces, so `ssh host bash -lc 'cd /x && pwd'` does not run the command it appears to run. Keep the whole remote command in one single-quoted string, or use the heredoc.
  - Never let a command wait for input. Use `-o BatchMode=yes` and `sudo -n`, and do not use `ssh -t` unless a TTY is required.
  - Name the host in every message that reports a remote command.
  - Commands that change state on a remote host need approval (R-PERM-3). Production hosts count as production.
- **R-SHELL-6 On a shell error, find the cause before retrying.**
  - These errors usually mean the wrong shell, the wrong userland or the wrong host: `no matches found`, `bad substitution`, `Syntax error: "(" unexpected`, `[[: not found`, `illegal option`, `invalid option`, `command not found`, `sed: can't read : No such file or directory`.
  - Re-check R-SHELL-1 and fix the cause. Do not cycle through variants of the command.
  - Environment variables do not persist between Claude Code tool calls. Set them in the same command that uses them.
