# R-BG: Background tasks (Claude Code only)

- **R-BG-1** Run long commands in the background, with output redirected to a log file in the scratch directory. Check the log every 60 seconds or more often, using a background check or Monitor, never a foreground sleep.
- **R-BG-2** Wait at most about 5 minutes in total. At 5 minutes, or earlier if there is no new output, report the status and the log tail. Then ask whether to keep waiting or kill the task.
