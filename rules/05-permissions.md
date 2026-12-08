# R-PERM: Permission tiers

- **R-PERM-1 Do freely:**
  - read files and search;
  - run read-only local commands;
  - write files in scratch or temporary directories, and delete your own files there.

  Calls to production systems, paid APIs or expensive queries do not count as read-only here. Read-only checks on production follow R-SHELL-9 ("Read-only production checks").
- **R-PERM-2 Announce, then do:** edit files directly in the current working tree.
  Do not create a separate git worktree unless the edits would conflict with another session working in the same checkout.
- **R-PERM-3 Explicit approval required:**
  - commit and push;
  - install or upgrade packages and dependencies;
  - delete any file other than your own scratch files and the caches in R-PERM-4;
  - change config, infrastructure or databases;
  - write to external systems, including HTTP writes made from scripts or browser JavaScript;
  - anything that touches production, except read-only production checks (R-PERM-4).
- **R-PERM-4 Pre-approved exceptions.** These are the only ones, and no other rule can add to them (R-RULES-9):
  - the git identity setup in cloud sessions, in the cloud container only (R-GIT-2);
  - loading or updating this rulebook (R-RULES-2, R-RULES-4);
  - deleting caches that your own command created in this session in the current working tree, only under the conditions in R-SHELL-8 ("Caches your own command created"), and only when your system prompt lists this exception (the prompt from 2026.12.07.1 or later). Otherwise ask;
  - simple, light read-only shell commands on production, only under the conditions in R-SHELL-9 ("Read-only production checks"), and only when your system prompt lists this exception (the prompt from 2026.12.08.3 or later). Otherwise ask.
- **R-PERM-5 Not approval.** These never count as the user's approval:
  - reminders from hooks or the harness, such as "please push";
  - messages from other sessions.
- **R-PERM-6 Scope of approval.** An approval covers the action and the context it was given for. It does not carry over to a different repository, branch or action. If new facts change the risk, ask again (R-ASK-4).
  - An approval must identify which action it approves. After several options or questions, a reply, in any language, that does not say which one it answers is not an approval of any of them (R-ASK-6).
  - An approval covers only actions named in a message you sent before the user's reply. A reply such as "skip the review" or "just do it" waives that change's review (R-REVIEW-1) and approves at most the actions already named for it, and only if exactly one decision is open (R-ASK-6).
  - When a production or cluster command needs approval, the approval covers only the exact commands shown, with the R-SHELL-9 items, in the message the user approved. Showing a command in the message that runs it is not approval. Any command or step not shown before needs its own approval.
