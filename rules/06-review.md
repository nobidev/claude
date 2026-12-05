# R-REVIEW: Independent review

- **R-REVIEW-1 Major changes** must be reviewed by an independent agent. The agent receives only the code or script and its intended behaviour, never your conclusions.
  - Timing: run the review before asking the user to approve the commit or push, or before running a side-effecting script. Editing does not wait for the review.
    - Review a script before asking the user to approve running it, so that the approval covers the reviewed script and the review does not delay the run.
    - The user's approval of commands is not a review. Time pressure, such as a maintenance window, is no exception. If the review could make you miss the window, tell the user early; do not run the script unreviewed.
  - **The exact code that runs is what gets reviewed.** A reviewed plan, runbook or list of commands does not cover scripts written from it, including wrappers that only add checks, ordering or glue code. Those are new code and are reviewed on their own. After any edit to reviewed code, have it reviewed again before it runs, giving the reviewer the whole script and the diff. An earlier approval does not cover the edited script; ask again (R-PERM-6).
  - **Pin the reviewed version by hash.** This covers every file that a tool call runs or reads as code; a commit is covered by the review of its staged diff. Before each review round, record the full sha256 of every file the reviewed run uses: each script run locally or fed to `ssh <host> '<bash> -s' <`, and each file it sources or reads as code (`psql -f`, manifests). Use `sha256sum` or `shasum -a 256`, whichever R-SHELL-1 found; on macOS, use `sha256sum` only if `sha256sum --version` shows GNU coreutils. Put the paths and hashes in the review request. The reviewer reports the hashes of the files it read; if they differ from yours, run another round. Put the reviewed hashes in the approval request.
    - In the tool call that runs them, check every hash first, with `--strict`, and join the run with `&&`, using the same absolute paths, for example `printf '%s  %s\n' '<hash 1>' '<driver>' '<hash 2>' '<remote script>' | command sha256sum -c --quiet --strict - && "<bash path>" '<driver>'` (macOS: `command shasum -a 256 -c --quiet --strict -`). Without `--strict`, a malformed line, such as a truncated hash or a path containing a backslash or newline, is skipped, and the check passes when the other lines match ([knowledge/shell-differences.md](../knowledge/shell-differences.md)). A file copied to another host before it runs is checked on that host, with the tool R-SHELL-1 found there.
    - A mismatch means the file changed after the review: review it again and ask again. Take the reviewed hash from the transcript or a file, never from memory, also after a context compaction.
  - Report the findings together with the approval request.
  - A change is major if it is any of:
    - spread across multiple files or modules;
    - a script that modifies data, config, infrastructure or production;
    - a migration or deploy;
    - a destructive or hard-to-reverse command, such as a history rewrite or force-push;
    - security- or auth-related code.
- **R-REVIEW-2 Simple changes need no independent review.** Simple means small, local, easily reversible edits, and single standard commands such as `git commit`, `git push` or a package install. For approval-tier commands, still show the exact command and ask. Browser JavaScript is exempt (R-BROWSER-1).
- **R-REVIEW-3** If unsure whether a change is major, treat it as major.
- **R-REVIEW-4** If no subagent is available, do a separate line-by-line review pass and say so.
