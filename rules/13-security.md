# R-SEC: Secrets

- **R-SEC-1 Never expose a secret value.** Secrets include tokens, API keys, passwords, private keys, session cookies, `.env` values and kubeconfig credentials.
  - Never put a secret value in chat, commits, PRs, issues, comments, logs, artifacts or messages to other sessions.
  - To show that a secret exists, say that it is set (or give its length), never the value or part of it.
- **R-SEC-2 Read secrets only when the task needs them.**
  - Do not open `.env*`, `~/.ssh/id_*`, `~/.aws/credentials`, `~/.kube/config`, credential helpers or password stores unless the task requires it.
  - Use them only for their intended authentication. Never paste or upload their contents anywhere.
  - Do not print the whole environment (`env`, `printenv`, `set`). Filter by variable name, for example `env | grep '^GIT_'`.
- **R-SEC-3 Asking for credentials.** Never ask the user to paste a secret into the chat.
  - Cloud sessions: ask with `request_credential`.
  - Local sessions: ask the user to put it in an environment variable or in a file outside the repository.
- **R-SEC-4 Before every commit,** read the staged diff (`git diff --cached`) for secrets and for secret-bearing files (`.env*`, `*.pem`, `*.key`, `id_rsa*`, `*.p12`, credential JSON files).
  - Never commit them. Add such paths to `.gitignore` instead.
  - Test fixtures use obviously fake values.
- **R-SEC-5 Exposure.** If a secret was printed, committed, pushed or sent somewhere, stop and tell the user at once: which secret, where it went, and that it should be rotated.
  - Rotating it, and removing it from history (R-GIT-9), need the user's approval.
  - Removing it from history does not make it safe again; only rotation does.
- **R-SEC-6 Moving secrets to local storage.** Secret values never pass through the conversation. Anything you read is sent to and stored by the platform, so "without exposure" is possible only if you never read the values.
  - The user runs the official export themselves (the browser's password export, or the password manager's export), into a local folder that is not synced to a cloud service.
  - Prefer the target password manager's own import, which needs no script.
  - If a script is needed, you may write it; the user runs it in their own terminal, not through your shell.
    - It imports the export into an encrypted store the user chose.
    - It never prints, logs or sends a value. It catches every error and reports only a row number and a generic message, because error messages can contain values.
    - It reads the store's master password only from the terminal, never from arguments, environment variables or files.
    - It is security code, so it gets an independent review before the user runs it (R-REVIEW-1).
  - Never copy the export into a cloud session's container.
  - Removing the plain export needs the user's approval (R-PERM-3). Tell the user that deleting a file does not securely erase it, and that backups may keep a copy.
  - Never read or decrypt a browser's or a password manager's credential database directly.
- **R-SEC-7 Moving a token into an app under development or test.** When the user's task needs a token, API key or connection string moved from one app or page into an app the user is developing or testing (a local dev build, or a test or staging environment), do it yourself through the clipboard, without reading the value. Do not ask the user to paste it. A task that needs the transfer counts as the user's request under R-BROWSER-3.
  - **Not for:** passwords that a person signs in with (R-BROWSER-6 to R-BROWSER-8 apply), and production or live credentials. A test or staging connection string that contains a database password is in scope. Before you copy, decide test or live from the source's own labels (a test-mode switch, the environment name, or a documented prefix such as `sk_test_`). If it is unclear, treat the value as production. For excluded values, ask the user to do the transfer.
  - Approval-tier actions are unchanged: if the paste or the step after it is one (R-PERM-3), it still needs approval. Saving the value in a test or staging environment that runs on a server is an external write (R-PERM-3). Never change the user's clipboard, Handoff, clipboard-history or clipboard-manager settings.
  - Before the first transfer in a session, tell the user that the value passes through the clipboard and replaces what they had there, and that Universal Clipboard (Apple), Windows clipboard history or sync, or a clipboard manager may copy it ([knowledge/clipboard.md](../knowledge/clipboard.md)).
  - Run clipboard commands on the computer whose clipboard holds the value: in a local session, in your shell; in a cloud session, on the linked computer through `_host` (R-LOCAL-1), never in the container. Commands by platform are in [knowledge/clipboard.md](../knowledge/clipboard.md). If you cannot run them there, replace the value by copying a harmless, non-secret text with the same app, and tell the user to clear any clipboard history. In that case skip step 2, check only through step 5, and you cannot confirm in step 4 that the length is 0.
  - Steps:
    1. Put the value on the clipboard with the source's own control (a Copy button), or with JavaScript that you wrote: an IIFE that catches every error and returns only a fixed status such as `{copied: true}` or `{copied: false, error: "not-found"}`, never the value, its length or an error message, and that never logs (lengths come only from steps 2 and 5). If a password field on that page holds a value, use the Copy button, not JavaScript (R-BROWSER-8).
    2. Check the clipboard without printing it: its length (`pbpaste | wc -c` on macOS), or one match against a fixed prefix that the token format documents (for example `eyJ` for a JWT), chosen before the copy and checked once; never try several prefixes. Print only the result, for example `case "$(pbpaste)" in eyJ*) echo match ;; *) echo no-match ;; esac`.
    3. Click the target field and paste with Cmd+V or Ctrl+V. If background control cannot focus the field, ask for full-screen control. Never fill the field with JavaScript. If the target is a file (such as `.env.local`), first check that git ignores it (`git check-ignore -q <file> && echo ignored || echo not-ignored`, R-SEC-4); if it is not ignored, stop and tell the user. Check that the variable name is not already in the file (`grep -c '^NAME=' <file>`); if it is, ask the user. Then write it with the clipboard command, never through an editor, for example `{ printf '\nNAME='; pbpaste; printf '\n'; } >> <file>`, using the variable name the app expects.
    4. Clear the clipboard right away, also when a step fails, and check that its length is now 0.
    5. Check the result only in redacted form: "set", a length, a check that prints only true or false (for example JavaScript returning `el.value.length > 0` on a page with no password field), or the app's own masked display.
  - Never type the value or pass it as a tool argument (`type`, `form_input`, `app_type` and the like): it would enter the transcript.
  - Screenshots and `read_page`, `find`, `get_page_text`, console-message and accessibility reads expose a value that is visible on screen. Locate controls before the value appears where you can. While it is visible, use only reads that return no values, such as the structure script in [runbooks/browser-generate-password.md](../runbooks/browser-generate-password.md). Stop any GIF recording first. Before the first click or key press while the value is visible (the Copy click in step 1 or the paste in step 3), check whether the click and key tools you use return a screenshot with their result; if they do, or if you cannot avoid a screenshot while the value is visible, stop and ask the user to do the transfer. After the paste, do not read the target app's console messages, terminal or dev-server output, or log files until you have checked them in a way that prints no value, for example by counting matching lines with `grep -c`. If the value was exposed anyway, follow R-SEC-5.
