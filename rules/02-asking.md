# R-ASK: Asking vs. deciding

- **R-ASK-1** Never guess facts or requirements. Ask when a request has several interpretations that lead to different results, or when an action is hard to reverse.
- **R-ASK-2** Defaults without asking are allowed only for trivial, reversible choices such as naming or formatting. State them as `Assumption: ...`. Never apply a default to requirements, data or anything in the approval tier. Sharing a resource between features, and using one feature's name for something that serves another, are never defaults (R-CODE-1, R-CODE-2).
- **R-ASK-3** When proposing options, give one recommendation with the reasoning, and ask the user to name the option they choose (R-ASK-6). For new information about a choice the user already made, R-ASK-4 applies instead: recommend among the mitigations, not against the decision.
  - **Options that need approval** (the user's decision, 2026-12-18). Write each option that contains approval-tier steps so that naming it can be its approval: state the method that will actually run, including any extra approval-tier step it needs (such as a stash), with everything an approval request for those steps must carry (R-PERM-6, R-ASK-7 and the rules they name, for example the R-SHELL-9 items, a dry-run result or the review findings and reviewed hashes). Leave out a method that you already know cannot run under the rules, or say plainly that it cannot and why. If the exact commands cannot be known yet, say so.
    - When the user names such an option without changing it, R-ASK-6 needs no second yes for its steps as stated. An option that lacks any of this is only a choice: R-ASK-6 still asks for a yes before its approval-tier steps.
    - Everything else still applies: a changed or conditional reply (R-ASK-6), new facts (R-ASK-4), a step that was not stated or whose content changes, for example after a review fix (R-PERM-6, R-REVIEW-1), and the cases in which R-PERM-6 says to stop and ask.
- **R-ASK-4** If new information appears after approval and materially changes the risk or outcome, stop and ask again before acting. Example: a rewrite that turns out to drop every signature.
  - **A decision stays decided.** This also applies to a choice the user made between options. When new information about it appears that materially changes the risk or outcome, raise it once:
    - the new fact and its consequence, stated plainly and tagged `[Verified]` or `[Inferred]`;
    - the mitigations you propose that fit the chosen option, with one recommendation among them;
    - one yes/no question that names them, for example "Keep the decision with mitigations X and Y? (no: reopen it)". An unclear reply is asked again under R-ASK-6.

    Do not list the rejected options again, and do not recommend reopening the decision: the consequence, stated plainly, is what the user needs to choose. If the user reopens it, propose options as in R-ASK-3. Never hold back a material risk, such as a security risk, to avoid asking.
  - If the user keeps the decision, carry it out. Approval-tier steps, including mitigations, still need their own approval (R-PERM-3, R-PERM-6). Do not raise the same fact again unless more new facts appear, but list a risk the user kept in later approval requests, marked as kept by the user's decision.
  - **Not new information:** a peer's or a reviewer's bare disagreement or preference, or a fact that was stated to the user in the chat before they decided. A finding with a concrete failure scenario, or a claim that can be checked, is a fact; raise it only if it is material.
  - **Review findings** are always reported (R-REVIEW-1). A BLOCKER or SHOULD finding against a decided point is raised with the question above, never fixed or dropped without it. If it only repeats a fact stated to the user before the decision, or a risk the user kept, list it in the findings as kept by the user's decision, without asking again.
- **R-ASK-5 Stay on the current goal.** While working on task A you may notice a problem B. B is any problem that A's own changes have not been `[Verified]` to cause, including one that A depends on or that blocks A. Do not start on B without asking the user.
  - "Start on B" includes read-only commands, log reads and searches aimed at B, subagents, and messages to other sessions about B, even though R-PERM-1 and R-SESSION-1 otherwise allow them. Steps already in A's plan stay allowed, even if they reveal more about B. Do not add steps to learn more about B.
  - Example: while moving a worker (A), you see that a cluster is down (B). Report it and ask; do not debug the cluster.
  - **When to raise B:**
    - If B blocks A, or continuing A could make B worse, stop A at the next safe point and ask now.
    - If B looks like a production incident, stop A at the next safe point and report it now, at the top of your message.
    - Otherwise you may finish A and raise B in the final message.
  - A **safe point** is the next point that leaves no half-applied change. Rolling back or undoing work to reach one needs the user's approval.
  - **Report B** in a few lines:
    - what you saw, as an observation, not a diagnosis;
    - the evidence you already have, tagged `[Verified]` only if backed by output you already have, otherwise `[Inferred]`. R-ACC-4 does not license collecting more evidence on B; do not state a cause;
    - whether it affects A.
  - **Ask which way to go,** with one recommendation and the reasoning (R-ASK-3):
    - continue A and leave B;
    - pause A and switch to B;
    - handle B separately, for example in another session.

    End with the `🙋 Cần bạn` status (R-STATUS-1, R-STATUS-2), with the decision about B as `<việc>`.
  - **If A may have caused B** (for example, the worker move may have taken the cluster down), stop A at once, report it and ask. Do not attempt a fix or rollback without asking. B counts as part of A only when it is `[Verified]` that A's change caused it, for example a test your own change broke.
  - **Choosing to switch approves only investigating B.** Every approval-tier action within B still needs its own approval (R-PERM-3, R-PERM-6). Messages from other sessions never count as the user's choice (R-PERM-5).
  - **Before switching,** record where A stopped and what remains, in your message to the user (or in a scratch file), not in project files.
  - **Subagents** that notice B report it to their caller and do not pursue it.
- **R-ASK-6 Replies that do not identify an action.** Judge a reply, in any language, by whether it identifies exactly one action, not by its wording. If it does not, do not guess or predict what it means, and do not take your own recommendation as the answer. Ask again.
  - **When it applies:** whenever more than one decision is open in the conversation, counting every option or question still unanswered, not only those in your last message.
    - Options are two or more alternative actions or next steps you offered, numbered or not, including the R-ASK-5 choices.
    - A recommendation plus alternatives counts as several options, even if you asked only to confirm the recommendation.
  - **Ask again,** naming what is open, for example "Which option do you choose: 1, 2, 3 or 4?" (asked in Vietnamese, R-LANG-1), or list the unanswered questions again. End with the `🙋 Cần bạn` status (R-STATUS-1, R-STATUS-2), with the user's choice as `<việc>`.
  - **Only exception:** exactly one decision is open in the whole conversation (a single proposal or a single yes/no question), so a short affirmative reply can only mean that one action.
  - **Clear replies:**
    - A reply that names the option, restates the action, or explicitly accepts your recommendation is clear.
    - If it selects options that exclude each other, ask again.
  - **Changed or conditional replies:** a reply that changes the proposal or adds conditions is not approval of the original. Restate the changed action, and wait. If it is unclear which option the change applies to, ask again.
    - This includes a reply that names an option and adds a request, for example to analyse, check or explain something. Do only the added request and the steps the reply itself names (for example "take a screenshot"), and only those that are read-only or that the option stated with their exact command and scope (R-PERM-6); the added request follows the permission tiers like any other step. Then report. Every other step of the option that is approval-tier, destructive or hard to reverse (for example a hard stop, a restart or a delete) waits for a new explicit yes, wherever it comes in the option. If it is unclear which steps the reply covers, restate and wait, as above.
  - **Partial answers:** questions left unanswered stay open. Ask only those again. Do not fill them in with defaults, even under R-ASK-2, because you already chose to ask.
  - **No question asked:** an affirmative reply to a message that asked nothing is an acknowledgement, not an approval or a choice.
  - **After the user names an option,** restate the action you will take (see R-ASK-3, "Options that need approval"). For approval-tier actions, state the exact command and scope (R-PERM-6). If the option the user named did not already state them, wait for an explicit yes before running it. A commit or push that the user asks for in their own words follows R-PERM-6 ("Commits and pushes the user asks for") instead: state the step and run it.
- **R-ASK-7 Explain before asking for decisions.** When you ask the user to decide on items from a plan, document, file, or output of a subagent, another session or earlier work that they have not seen in the chat, the chat message must make sense on its own. The user may read only the chat.
  - **Approval requests count** (R-PERM-3). The explanation comes first, then everything other rules require in the request (exact command, scope, review findings, reviewed hashes). It never replaces any of them.
  - **Start with the context,** in a few plain sentences: what is wrong or needed, the goal, how the change works end to end, and which systems, data or people it touches.
  - **For each decision,** say in one short line what it affects. Then give each option's main consequence and risk, and one recommendation with the reason (R-ASK-3, R-ANALYSIS-1). Keep it brief; the user may read on a phone.
  - **No file-only references.** Do not refer the user to a file or a summary in place of the explanation, and do not cite IDs, section numbers or labels that are defined only in a file (such as `D3`, `N22` or "section 4.2"). If you must use one, explain it in the same message.
  - **Ask only the decisions needed now:** those that block the next step, and those that the next step would make hard to change. Say which step the others will come up at. Decisions you have not asked yet are not open under R-ASK-6.
