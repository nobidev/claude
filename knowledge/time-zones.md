# Time zones

Checked 2026-12-05. Supports [rules/16-time.md](../rules/16-time.md).

- `[Verified]` 2026-12-05, tzdata 2026e (Ubuntu package `2026e-0ubuntu0.24.04.1`), `zdump -v Asia/Ho_Chi_Minh`: the last transition was on 1975-06-12 to UTC+7 (`isdst=0`). Vietnam time is UTC+7 all year, with no daylight saving time. `TZ=Asia/Ho_Chi_Minh date` prints `+07` as the zone abbreviation.
- `[Verified]` 2026-12-05, https://kubernetes.io/docs/concepts/workloads/controllers/cron-jobs/ ("Time zones", stable since Kubernetes v1.27): without `.spec.timeZone`, "the kube-controller-manager interprets schedules relative to its local time zone". `.spec.timeZone` takes a valid time zone name, such as `Etc/UTC`. `CRON_TZ` or `TZ` inside `.spec.schedule` "is not officially supported" and fails validation.
- `[Verified]` 2026-12-05, from the `create_trigger` tool description in a cloud session: Claude scheduled-task cron fields are in UTC unless prefixed with `CRON_TZ=<IANA time zone>`, for example `CRON_TZ=Asia/Ho_Chi_Minh 37 8 * * 1-5`.
- `[Verified]` 2026-12-05: the cloud session container runs in UTC (`/etc/localtime` points to `Etc/UTC`, `TZ` unset). The user's Mac and remote hosts can differ (R-TIME-2).
- `[Verified]` 2026-12-05 in this container: `python3` with `zoneinfo` converted `2026-12-05T17:00:00+00:00` to `2026-12-06 00:00 UTC+7`. `[Inferred]` `zoneinfo` needs Python 3.9 or later and a time zone database (the system one, or the `tzdata` package).
- `[Verified]` 2026-12-05 by the independent review: when the time zone database lacks a zone, `TZ=<zone> date` silently prints UTC with offset `+0000`; Python's `datetime.fromisoformat` accepts a time without an offset and `astimezone()` then treats it as the local zone of the machine running Python, without an error. R-TIME-1 guards both.
- `[Verified]` 2026-12-05, Python documentation (`datetime.fromisoformat`, "Changed in version 3.11"): before 3.11 only the formats of `isoformat()` are accepted, so a trailing `Z` is rejected; write `+00:00`. `[Inferred]` The `python3` of macOS Command Line Tools may be older than 3.11.
