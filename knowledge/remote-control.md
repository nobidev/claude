# Remote Control: cloud sessions using a local computer

Checked 2026-12-02 with the `list_computer_folders` tool in a cloud session.

- `[Verified]` These folders are on the Remote Control list, but cloud sessions cannot use them (`not_available`):
  - computer `claude`: `ndix`, `company-contracts`, `ndts`
  - computer `NobiPC`: `okd`, `vexere`, `osnc`
- `[Inferred]` Usual causes, as given by the tool and not certain:
  - the Claude app on that computer is outdated;
  - the folder sits inside a hidden directory directly under home, or inside `~/Library`;
  - the folder is the home directory itself.
- To fix this, use the Claude desktop app: Settings, then Claude Code, then Remote Control.
- `[Verified]` Checked again 2026-12-07 with `list_computer_folders`: computer `claude` now also lists `okd` (with `ndix`, `company-contracts`, `ndts`); `NobiPC` lists `okd`, `vexere`, `osnc`. All still `not_available` to cloud sessions.
- `[Verified]` 2026-12-07, source: the user in the RULES session. The dedicated Linux test machine for heavy work (R-BG-6) is "máy có host là Claude", and the user confirmed it is the Remote Control computer `claude`, not a Claude Code cloud session.
- `[Inferred]` Cloud sessions cannot use its folders (above), so work moves there as a session on that computer, which the user starts.
- `[Verified]` Source: tool descriptions.
  - The user approves every attach request on the device.
  - A session attaches one folder at a time.
  - A session stays tied to the first computer it attaches to.
