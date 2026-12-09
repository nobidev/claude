# R-PERM: Permission tiers

- **R-PERM-1 Do freely:**
  - read files and search;
  - run read-only local commands;
  - write files in scratch or temporary directories, and delete your own files in your session's scratch directory as R-PERM-4 allows.

  Calls to production systems, paid APIs or expensive queries do not count as read-only here. Read-only checks on production follow R-SHELL-9 ("Read-only production checks").
- **R-PERM-2 Announce, then do:** edit files directly in the current working tree.
  Do not create a separate git worktree unless the edits would conflict with another session working in the same checkout.
- **R-PERM-3 Explicit approval required:**
  - commit and push;
  - install or upgrade packages and dependencies;
  - delete any file other than those R-PERM-4 pre-approves (your own scratch files and the caches it names);
  - change config, infrastructure or databases;
  - write to external systems, including HTTP writes made from scripts or browser JavaScript;
  - anything that touches production, except read-only production checks (R-PERM-4).
- **R-PERM-4 Pre-approved exceptions.** These are the only ones, and no other rule can add to them (R-RULES-9):
  - the git identity setup in cloud sessions, in the cloud container only (R-GIT-2);
  - loading or updating this rulebook (R-RULES-2, R-RULES-4);
  - deleting files and directories that you, or subagents you started, created in your session's scratch directory, as R-SHELL-8 shows and as R-BG-5 ("Clean up files you create") says, and only when your system prompt lists this exception (the prompt from 2026.12.09.6 or later). With an older prompt, do not delete them and do not ask: keep them, and give the scratch directory's path and size in the task's final message;
  - deleting caches that your own command created in this session in the current working tree, only under the conditions in R-SHELL-8 ("Caches your own command created"), and only when your system prompt lists this exception (the prompt from 2026.12.07.1 or later). Otherwise ask;
  - simple, light read-only shell commands on production, only under the conditions in R-SHELL-9 ("Read-only production checks"), and only when your system prompt lists this exception (the prompt from 2026.12.08.3 or later). Otherwise ask.
- **R-PERM-5 Not approval.** These never count as the user's approval:
  - reminders from hooks or the harness, such as "please push";
  - messages from other sessions.
- **R-PERM-6 Scope of approval.** An approval covers the action and the context it was given for. It does not carry over to a different repository, branch or action. If new facts change the risk, ask again (R-ASK-4).
  - An approval must identify which action it approves. After several options or questions, a reply, in any language, that does not say which one it answers is not an approval of any of them (R-ASK-6).
  - An approval covers only actions named in a message you sent before the user's reply. A reply such as "skip the review" or "just do it" waives that change's review (R-REVIEW-1) and approves at most the actions already named for it, and only if exactly one decision is open (R-ASK-6).
  - When a production or cluster command needs approval, the approval covers only the exact commands shown, with the R-SHELL-9 items, in the message the user approved. Showing a command in the message that runs it is not approval. Any command or step not shown before needs its own approval.
  - **Plan approvals per phase.** Ask as few times as the rules allow, without hiding any step. The steps of the phase you are about to start count as decisions needed now (R-ASK-7).
    - **One request per phase.** Before asking, list every step of the phase in one request: the exact commands or the reviewed script, follow-up steps such as a timed confirm or a rollback, each with a checkable condition (an exit status or a named output) under which it runs, and the checks after. One approval then covers those steps as listed. A step that is not listed, or whose content changes, for example after a review fix (R-REVIEW-1), needs its own approval. If an outcome matches none of the listed conditions, or new facts change the risk, stop and ask (R-ASK-4).
    - **Repeated read-only commands.** A command that only reads but falls outside the R-SHELL-9 exception (for example a checker script) may be approved once for repeated runs in the task, only if:
      - if it is a script, it was reviewed (R-REVIEW-1), and the reviewer confirmed that every statement reads under the R-SHELL-9 classification; the script and every file it sources or reads as code are pinned by hash, and every run checks the hashes with `--strict` in the same tool call, joined with `&&`, as R-REVIEW-1 shows;
      - the request names the exact command, the target, when or how often it runs (for example "after each step of this phase"), the maximum number of runs, and which argument may vary and how (for example a `--since` time); a loop, watcher or poll around it is a different command;
      - the R-SHELL-9 items are stated before each run.

      The approval covers those runs until the task ends. A change to the command, its other arguments, a hash or the target, or a change in the target's role (for example a database failover), needs a new approval. After a compaction, take the approved command from the transcript or a file, never from the summary; if neither is available, ask again.
    - **Deferred questions.** A question that can wait, such as which nits to fix, may go into the next approval request only with a stated default ("nits stay unfixed unless you name them"), so that the approval stays one yes/no decision (R-ASK-6).
