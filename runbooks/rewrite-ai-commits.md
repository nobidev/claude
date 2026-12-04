# Runbook: rewrite AI-made commits

Covers rules R-GIT-9, R-GIT-10 and R-REVIEW-1. Get explicit user approval for each repository.

## 1. Inventory (read-only)
1. Bare-clone the repository: `git clone --bare <url> repo.git`.
2. List refs and tags. Check open PRs and branch protection.
3. Find AI-made commits, using all markers:
   ```bash
   git -C repo.git log --branches --tags --format='%h %an <%ae> | %cn <%ce>%n%B' | grep -inE 'claude-session:|co-authored-by:.*(claude|anthropic)|anthropic\.com'
   ```
4. Measure the side effects:
   - how commits are signed: `git log --format=%G?`;
   - GitHub's verification status of recent commits;
   - the oldest AI-made commit. Every commit after it gets a new hash.
5. Find the sessions that use the repository. Use `list_sessions`, then `get_session` on each session to read its `worktree_state`: branch, dirty state, unpushed count.

## 2. Dry run
1. Run the rewrite on a copy:
   ```bash
   cp -a repo.git dry.git
   ```
   ```bash
   OWNER_EMAILS="<owner emails>" scripts/rewrite-ai-commits.sh dry.git
   ```
   The `SKIP` lines on stderr list AI-made commits by other authors. They are left untouched.
2. Verify:
   - same commit count;
   - identical trees, in order;
   - identical dates;
   - only AI-made commits by the owner or an Anthropic address changed identity;
   - non-AI messages byte-identical;
   - `scripts/check-ai-attribution.sh <branch>` exits 0.
3. Have an independent agent review the script and the dry-run result (R-REVIEW-1). Report the new heads, lost signatures and affected sessions, then get approval (R-ASK-4).

## 3. Execute
1. Message the affected sessions: "do not push to <repo> until notified" (R-SESSION-3).
2. Refresh the bare clone:
   ```bash
   git -C repo.git fetch origin '+refs/heads/*:refs/heads/*' '+refs/tags/*:refs/tags/*'
   ```
   Compare with `git ls-remote origin`. If anything moved, repeat the dry run.
3. Run the rewrite on `repo.git`. `refs/original/` keeps the old heads as a local backup.
4. Push each rewritten branch with a lease on its old head:
   ```bash
   git -C repo.git push --force-with-lease=main:$(git -C repo.git rev-parse refs/original/refs/heads/main) origin main
   ```
   Push rewritten tags explicitly with `--force`. Never use `--mirror` or `--all`.
5. Verify that `git ls-remote origin` shows the dry-run heads.

## 4. Re-sync clones (requires approval in each session)
Do this in each clone that has local work:
1. Note the old upstream head:
   ```bash
   OLD=$(git rev-parse origin/main)
   ```
2. Review unpushed work with `git log --oneline origin/main..` and `git status`.
3. Run `git stash push -u -m resync`, but only if `git status --porcelain` is not empty. Check `git stash list`.
4. Run `git fetch origin`.
5. Replay local commits onto the rewritten branch:
   ```bash
   git rebase --onto origin/main "$OLD" <branch>
   ```
   Do this for each local branch based on the old history.
6. If you stashed in step 3, restore that entry with `git stash pop stash@{N}`. Use the entry named `resync`, not the newest one.

Never push or merge the old history. Doing so brings the old commits back.
