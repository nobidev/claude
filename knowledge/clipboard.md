# Clipboard

Checked 2026-12-05. Supports R-SEC-7 in [rules/13-security.md](../rules/13-security.md).

- `[Verified]` 2026-12-05, Apple Support, "Use Universal Clipboard to copy and paste between your Apple devices", https://support.apple.com/en-us/102430 (published 2026-02-18): Universal Clipboard works when the devices are near each other, signed in with the same Apple Account, and have Bluetooth, Wi-Fi and Handoff turned on ("it's turned on by default"). Copied content "is automatically added to the clipboard of your other nearby device. It remains there briefly, or until you replace it by copying something else on either device."
- `[Inferred]` 2026-12-05, general knowledge, not tested: third-party clipboard managers can keep a history of copied values until it is cleared; clearing the system clipboard does not remove their copy. Windows clipboard history (Win+V) and its "Sync across your devices" option behave the same way.
- `[Inferred]` 2026-12-05, general knowledge, not tested (no macOS, Linux desktop or Windows machine was available): clipboard commands by platform. Check each one on the target before relying on it, and confirm clearing by checking that the length is 0.

  | Platform | Length check | Clear |
  |---|---|---|
  | macOS | `pbpaste \| wc -c` | `printf '' \| pbcopy` |
  | Linux, Wayland | `wl-paste -n \| wc -c` | `wl-copy --clear` |
  | Linux, X11 | `xclip -selection clipboard -o \| wc -c` | `xclip -selection clipboard < /dev/null` |
  | Windows PowerShell | `(Get-Clipboard -Raw).Length` | `Set-Clipboard -Value $null` |

- `[Inferred]` 2026-12-05, a report from a local session, not checked independently: the session first asked the user to paste a test connection string; after the user's correction, it moved a test connection string from a browser page into a local Electron dev build through the clipboard, without the value entering the conversation, and the user confirmed that sessions should do this themselves instead of asking the user to paste.
