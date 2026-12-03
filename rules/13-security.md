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
