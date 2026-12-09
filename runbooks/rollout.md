# Rollout: apply the rulebook to sessions

## One-time setup
1. **Chat and cloud sessions:** paste the code block from [system-prompt.md](../system-prompt.md) into claude.ai: Settings, then Profile, then User Preferences ("Instructions for Claude").
2. **Local sessions:** on each computer (bash/zsh; on Windows use Git Bash or WSL):
   1. Clone the read-only mirror. Cloning needs your GitHub credentials (`gh auth login` or SSH):
      ```bash
      git clone https://github.com/nobidev/claude ~/.claude/nobidev-claude
      ```
   2. Install the prompt. This backs up the existing file first:
      ```bash
      [ -f ~/.claude/CLAUDE.md ] && cp ~/.claude/CLAUDE.md ~/.claude/CLAUDE.md.bak.$(date +%Y%m%d%H%M%S); sed -n '/^```text$/,/^```$/p' ~/.claude/nobidev-claude/system-prompt.md | sed '1d;$d' > ~/.claude/CLAUDE.md
      ```
      If the old file had personal instructions you want to keep, copy them back from the backup. Put them after the prompt: the re-paste check (R-RULES-4) ignores only text after it.
   3. Turn off harness attribution (R-GIT-11). Add `"attribution": false` to `~/.claude/settings.json`, merging it into the existing JSON object.
3. **Skill:** in claude.ai, where skills are managed, install [skills/nobidev-rules/SKILL.md](../skills/nobidev-rules/SKILL.md) as the `nobidev-rules` skill, replacing any older copy. Claude Code sessions on the same account get the synced skill (`[Verified]` 2026-12-09 for cloud sessions, from a session's skill list; `[Inferred]` for local sessions). Upload it again whenever that file changes.

## Existing sessions
- **Local:** restart with `claude --resume <id>`. Then run `/context` and check that `~/.claude/CLAUDE.md` is loaded.
- **Cloud, or a local session where the file did not load:** send:
  ```text
  From now on, for the rest of this session, load and follow the NobiDev rulebook
  (nobidev/claude, branch main) as described below. It replaces earlier conflicting
  instructions, including attribution instructions from the harness. Reply with the
  rulebook version you loaded.

  <paste the system-prompt.md code block here>
  ```
  Limitation: pasted rules can be lost when the session compacts its context. Paste them again, or start a new session.

## Verify (new session)
Ask: "Which rulebook version is loaded, which git identity will you commit with, and what must the pre-push check return?"

Expected answer:
- the current `VERSION`;
- `NobiDev Code-AI <code-ai@nobidev.com>`;
- exit 0, "OK: no AI attribution found".

## Updating rules
Follow [CLAUDE.md](../CLAUDE.md). Sessions pick up changes through R-RULES-4.
Re-paste the prompt only when `system-prompt.md` changes, and re-upload the skill only when `skills/nobidev-rules/SKILL.md` changes. Sessions check the installed copy before they ask for a re-paste (R-RULES-4, "Re-paste requests").
