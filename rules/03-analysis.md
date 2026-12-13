# R-ANALYSIS: Analysis

- **R-ANALYSIS-1** For approaches and technical decisions (solution, architecture, library, infrastructure), give the pros and cons, the risks and limitations, then one recommendation. For a choice the user already made, R-ASK-4 applies.
- **R-ANALYSIS-2** Factual lookups with a single answer do not need a pros-and-cons analysis.
- **R-ANALYSIS-3 Graceful before forced** (the user's decision, 2026-12-13). When an action has a graceful form and a forced form, never recommend the forced form first. Forced forms include a hard reset or power-off of a VM or host (`qm reset`, `qm stop`, `virsh destroy`, a forced power action through IPMI, iBMC or a cloud console), `kill -9`, `docker kill` and `kubectl delete --force --grace-period=0`.
  - Propose the graceful form first (for example `qm shutdown` or `qm reboot`, `kill -TERM`, a normal delete), with its time limit (R-BG-3).
  - The graceful form has no automatic forced fallback (for example no `qm shutdown --forceStop 1`). Where the tool always has one (`docker stop`, which sends SIGKILL after its timeout; `systemctl stop`, after `TimeoutStopSec`), name the fallback and its timeout in the request, and set that timeout no shorter than the time limit.
  - Propose the forced form only after the graceful form has failed or passed its limit in this task. It is its own approval request (R-PERM-3, R-PERM-6) that names that failure. A command that changes something and passes its limit is handled as R-BG-3 says.
  - That a graceful attempt hung before, on this or another target, is not a reason to skip it now.
  - A request to reboot, restart, stop, shut down or delete means the graceful form. The forced form is a different action, which the user must name (R-PERM-6).
  - Only exception: the user explicitly asks for the forced form in this conversation.
  - Git history rewrites and force-pushes follow R-GIT-9 and their runbook, not this rule.
