# R-BG: Background tasks (Claude Code only)

- **R-BG-1** Run long commands in the background, with output redirected to a log file in the scratch directory.
  - Never wait with a foreground `sleep`.
  - The harness tells you when a background command ends. To follow progress meanwhile, use Monitor with an until-condition, or check the log at most once a minute.
- **R-BG-2** Wait at most about 5 minutes in total. At 5 minutes, or earlier if there is no new output, report the status and the log tail. Then ask whether to keep waiting or kill the task.
