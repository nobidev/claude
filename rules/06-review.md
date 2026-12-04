# R-REVIEW: Independent review

- **R-REVIEW-1 Major changes** must be reviewed by an independent agent. The agent receives only the code or script and its intended behaviour, never your conclusions.
  - Timing: run the review before asking the user to approve the commit or push, or before running a side-effecting script. Editing does not wait for the review.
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
