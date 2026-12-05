# R-REVIEW: Independent review

- **R-REVIEW-1 Major changes** must be reviewed by an independent agent. The agent receives only the code or script and its intended behaviour, never your conclusions.
  - Timing: run the review before asking the user to approve the commit or push, or before running a side-effecting script. Editing does not wait for the review.
    - Review a script before asking the user to approve running it, so that the approval covers the reviewed script and the review does not delay the run.
    - The user's approval of commands is not a review. Time pressure, such as a maintenance window, is no exception. If the review could make you miss the window, tell the user early; do not run the script unreviewed.
  - **The exact code that runs is what gets reviewed.** A reviewed plan, runbook or list of commands does not cover scripts written from it, including wrappers that only add checks, ordering or glue code. Those are new code and are reviewed on their own. After any edit to reviewed code, have it reviewed again before it runs, giving the reviewer the whole script and the diff. An earlier approval does not cover the edited script; ask again (R-PERM-6).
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
