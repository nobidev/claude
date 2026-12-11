# Commit signatures and history rewrites

Checked 2026-12-02 by testing in scratch repositories and on bare clones of nobidev/ix and nobidev/setup-okd.

- `[Verified]` Changing any commit changes the hash of that commit and of every descendant.
- `[Verified]` `git filter-branch` drops `gpgsig` (signatures), `encoding` and `mergetag` from every commit it rewrites.
- `[Verified]` If the root commit is AI-made, a rewrite re-hashes the whole history. Every signature is lost, including the user's own.
- `[Verified]` A plain `git fetch origin` in a `git clone --bare` repository does not update `refs/heads/*`. Refresh with `git fetch origin '+refs/heads/*:refs/heads/*'`, or check `git ls-remote origin`.
- `[Inferred]` Re-signing is only possible where the signing key lives, usually the user's computer.
- `[Verified]` 2026-12-05, docs.github.com "Associating an email with your GPG key": "Your GPG key must be associated with a verified email that matches your committer identity." So a commit whose committer is `code-ai@nobidev.com`, signed with the user's key, shows as "Verified" only if the key carries that email and the email is verified on the user's GitHub account. Per "About commit signature verification", a signed commit that cannot be verified shows "Unverified", while an unsigned commit shows no status unless vigilant mode is enabled.
- `[Inferred]` SSH keys carry no email; GitHub matches the committer email against the verified emails of the account that holds the key. An email can be verified on only one GitHub account.
- `[Verified]` 2026-12-05 by the independent review, in scratch repositories with git 2.43: with `commit.gpgsign=true`, `commit`, `--amend`, `merge --no-ff`, `revert`, `cherry-pick`, `rebase` and `am` all signed; `git stash` commits and `git tag -a` (without `tag.gpgsign`) were not signed. A signing test in a fresh `mktemp -d` repository ignores the target repository's own and `includeIf` config and used a different key; running `commit-tree -S` with `git -C <repo>` and `GIT_OBJECT_DIRECTORY` pointing to scratch used the repository's key and wrote nothing into its `.git`. `commit.gpgsign = yes` is true but is printed as `yes` unless `--type=bool` is used. A `git rev-list` failure inside a pipeline left the pipeline's exit code at 0.
- `[Inferred]` Not tested: a gpg-agent passphrase cache can expire, and a pinentry, 1Password or security-key dialog on macOS can block a commit until its time limit.
- `[Verified]` 2026-12-05, git-scm.com docs for `git-config`, `git-rebase`, `git-cherry-pick`, `git-revert` and `git-merge`: `commit.gpgSign` makes all commits signed, including those created by rebase; each of these commands takes `-S`/`--gpg-sign`.
- `[Verified]` 2026-12-05 in scratch repositories: a commit signed with an SSH key has a `gpgsig` header (`git cat-file commit <sha> | grep -c '^gpgsig'` prints `1`), and an unsigned one has none. In the cloud container, `git commit -S` succeeds silently with the harness's signing key, which is why cloud sessions never sign (R-GIT-7).
- `[Verified]` Detectability of AI-made commits:
  - Cloud and Remote Control sessions add a `Claude-Session` trailer by default.
  - Local sessions add `Co-Authored-By: <model> <noreply@anthropic.com>` by default.
  - If attribution was disabled while the user's identity was used, AI-made commits cannot be distinguished from the user's own commits. This is why R-GIT-1 uses a dedicated identity.
  - `[Inferred]` 2026-12-11, from R-GIT-1 and R-GIT-6: commits under a project identity that the user names (R-GIT-1, from 2026.12.11.1) carry no AI marker either, so they cannot be told apart from the user's own commits; the user is told so when the choice is made.
