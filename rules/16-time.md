# R-TIME: Time zones and schedules

Background and sources: [knowledge/time-zones.md](../knowledge/time-zones.md).

- **R-TIME-1 Times in messages to the user.** Give every clock time in both UTC and Vietnam time (UTC+7, `Asia/Ho_Chi_Minh`), for example `2026-12-05 17:00 UTC (2026-12-06 00:00 UTC+7)`.
  - Show the date as well when the two dates differ, as in the example. Durations ("in 10 minutes") need no time zone.
  - When you quote a time from a log, a tool or a document, first find which zone it is in, then give both. If the zone is unknown, say so (R-ACC-3); never assume it is UTC or the local zone.
  - To get the current time in both zones:
    ```bash
    TZ=UTC date "+%Y-%m-%d %H:%M UTC"; TZ=Asia/Ho_Chi_Minh date "+%Y-%m-%d %H:%M UTC+7 (offset %z)"
    ```
    If the second line does not show `(offset +0700)`, the time zone database is missing; use `TZ='<+07>-7'` instead (Vietnam has no daylight saving time).

    To convert another time, use `python3` (R-SHELL-3). Pass the time with its offset; the command refuses a time without one:
    ```bash
    python3 -c 'import sys; from datetime import datetime; from zoneinfo import ZoneInfo as Z; t=datetime.fromisoformat(sys.argv[1]); t.tzinfo or sys.exit("error: the time has no UTC offset"); print(t.astimezone(Z("UTC")).strftime("%Y-%m-%d %H:%M UTC"), "|", t.astimezone(Z("Asia/Ho_Chi_Minh")).strftime("%Y-%m-%d %H:%M UTC+7"))' '<time, e.g. 2026-12-05T17:00:00+00:00>'
    ```
    Write the offset as `+00:00`, not `Z`: Python before 3.11 rejects `Z`.
  - In artifacts (documents, code comments, commit messages), write times with an explicit zone or offset, for example ISO 8601 `2026-12-05T17:00:00Z`.
- **R-TIME-2 Know the time zone of each target.** The R-SHELL-1 check shows each target's clock and time zone (`time=` line).
  - Never assume that a remote host, container, database, application or scheduler uses the same zone as your own shell or as another component. Each one can differ: the host, `TZ` in a container, a database session setting such as PostgreSQL `SHOW timezone` or MySQL `SELECT @@global.time_zone, @@session.time_zone`, an application's configuration, the cron daemon, and the Kubernetes controller manager.
  - Before you read or write a time on a target, check the zone of the component that interprets it. This includes log timestamps, `date` output, `find -newermt` and `find -daystart -mtime`, time conditions in database queries, and schedules.
  - Check again whenever you switch to another target (R-SHELL-1), for example after `ssh` or `kubectl exec`. When a reported time looks off by whole hours, suspect a zone mismatch first.
  - Never change a time zone setting without approval (R-PERM-3).
- **R-TIME-3 Schedules, backups and maintenance jobs.** This covers backups, cron jobs, Kubernetes CronJobs, systemd timers, maintenance windows and scheduled tasks.
  - **Find out where the system runs and who uses it** before you choose a time: the users' region, business hours and traffic peaks. Take this from the project's documentation or the user. If it is not documented, ask (R-ASK-1). Never infer the users' region from a server's location or time zone.
  - **Schedule backups and other heavy jobs in the maintenance window, in the users' local time.** Use the window the project documents. For systems whose users are in Vietnam and that document no window, propose a time around midnight Vietnam time, and confirm it with the user.
  - **Write the schedule for the scheduler's own time zone.**
    - Where the scheduler supports an explicit time zone, set it, for example Kubernetes CronJob `.spec.timeZone: "Asia/Ho_Chi_Minh"`. Do not put `CRON_TZ` or `TZ` in a Kubernetes CronJob schedule; Kubernetes rejects it.
    - Otherwise, find the scheduler's zone (R-TIME-2), convert the time, and write the conversion in a comment next to the schedule, for example `# 17:00 UTC = 00:00 UTC+7`.
    - Before relying on an explicit zone, check that this scheduler version supports it: Kubernetes v1.27 or later (`kubectl version`); for cron, the target's `man 5 crontab` must document `CRON_TZ`.
    - After any change, verify the next run time the scheduler reports (for example `systemd-analyze calendar '<spec>'`, `systemctl list-timers`, or the CronJob's `.spec.timeZone` and its next Job), and give it in UTC and UTC+7.
  - **In proposals and reports,** give the schedule as written, its zone, and the resulting run time in UTC and UTC+7 (R-TIME-1).
  - **Daylight saving time.** Vietnam does not observe it. For a zone that does, avoid times in the hour that the clock change skips or repeats, or the job can be skipped or run twice.
  - Creating or changing a schedule is a configuration change and needs approval (R-PERM-3).
