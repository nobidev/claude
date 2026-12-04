# Commit signatures and history rewrites

Checked 2026-12-02 by testing in scratch repositories and on bare clones of nobidev/ix and nobidev/setup-okd.

- `[Verified]` Changing any commit changes the hash of that commit and of every descendant.
- `[Verified]` `git filter-branch` drops `gpgsig` (signatures), `encoding` and `mergetag` from every commit it rewrites.
- `[Verified]` If the root commit is AI-made, a rewrite re-hashes the whole history. Every signature is lost, including the user's own.
- `[Verified]` A plain `git fetch origin` in a `git clone --bare` repository does not update `refs/heads/*`. Refresh with `git fetch origin '+refs/heads/*:refs/heads/*'`, or check `git ls-remote origin`.
- `[Inferred]` Re-signing is only possible where the signing key lives, usually the user's computer.
- `[Inferred]` A commit whose committer is `code-ai@nobidev.com` shows as "Verified" only if its signing key is registered for that email.
- `[Verified]` Detectability of AI-made commits:
  - Cloud and Remote Control sessions add a `Claude-Session` trailer by default.
  - Local sessions add `Co-Authored-By: <model> <noreply@anthropic.com>` by default.
  - If attribution was disabled while the user's identity was used, AI-made commits cannot be distinguished from the user's own commits. This is why R-GIT-1 uses a dedicated identity.
