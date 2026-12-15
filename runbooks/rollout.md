# Rollout: apply the rulebook to sessions

## One-time setup
1. **Chat and cloud sessions:** paste the code block from [system-prompt.md](../system-prompt.md) into claude.ai: Settings, then Profile, then User Preferences ("Instructions for Claude").
2. **Local sessions:** on each computer (bash/zsh; on Windows use Git Bash or WSL):
   1. Clone the read-only mirror, in full (never with `--depth`: the prompt script needs its history). Cloning needs your GitHub credentials (`gh auth login` or SSH).:
      ```bash
      git clone https://github.com/nobidev/claude ~/.claude/nobidev-claude
      ```
      If the mirror already exists and `git -C ~/.claude/nobidev-claude rev-parse --is-shallow-repository` prints `true`, do not clone again; unshallow it and update it instead:
      ```bash
      git -C ~/.claude/nobidev-claude fetch -q --unshallow origin && git -C ~/.claude/nobidev-claude fetch -q origin main && git -C ~/.claude/nobidev-claude checkout -q --detach FETCH_HEAD
      ```
   2. Install the prompt. Preferred: run `~/.claude/nobidev-claude/scripts/install-system-prompt.sh --check`, read the diff it prints, then run `--apply <commit> <file-sum>` with the two values it prints. It backs up the existing file, keeps text you added after the prompt, and changes nothing if the file does not start with a known version of the prompt (exit 3). For a first install by hand, this also backs up the existing file first:
      ```bash
      [ -f ~/.claude/CLAUDE.md ] && cp ~/.claude/CLAUDE.md ~/.claude/CLAUDE.md.bak.$(date +%Y%m%d%H%M%S); sed -n '/^```text$/,/^```$/p' ~/.claude/nobidev-claude/system-prompt.md | sed '1d;$d' > ~/.claude/CLAUDE.md
      ```
      If the old file had personal instructions you want to keep, copy them back from the backup. Put them after the prompt: the prompt check and the script (R-RULES-4, "Outdated system prompt") keep only text after it.
   3. Turn off harness attribution (R-GIT-11). Add `"attribution": false` to `~/.claude/settings.json`, merging it into the existing JSON object.
   4. Add the compaction reminder (R-RULES-8). This is a config change: a session asks the user first and shows the exact change (R-PERM-3).
      - Back up `~/.claude/settings.json` first, as in step 2.
      - Append the object inside `"SessionStart": [ ... ]` below to the existing `hooks.SessionStart` array, creating `hooks` and the array if they are missing. Never replace an existing array or object: an object merge such as `jq -s '.[0] * .[1]'` replaces arrays and drops existing hooks. Skip it if an identical entry is already there. If an earlier version of this entry is there (its command starts with `echo 'NobiDev rulebook: the context was just compacted.`), replace that entry's command with the one below instead of adding a second entry.
      - Check that the file is still valid JSON (`jq . ~/.claude/settings.json` or `python3 -m json.tool ~/.claude/settings.json`, whichever R-SHELL-1 found).
      ```json
      {
        "hooks": {
          "SessionStart": [
            {
              "matcher": "compact",
              "hooks": [
                {
                  "type": "command",
                  "command": "echo 'NobiDev rulebook: the context was just compacted. Before any other tool call, re-read README.md and every file in rules/ in full from your clone or mirror (R-RULES-8). The summary is not the rulebook. Do the next steps from the summary only after the re-read, even when the summary says the last message was already sent. Messages kept verbatim after the summary, a command ready to run in them, and an approval that arrives right after the summary all wait for the re-read and the R-SHELL-1 target checks.'"
                }
              ]
            }
          ]
        }
      }
      ```
      Claude Code runs the command with `sh -c` (on Windows, Git Bash; without Git Bash it falls back to PowerShell, where this command is not tested) and adds its standard output to the session's context, not to the screen. Interactive sessions run user hooks only in folders whose workspace trust dialog was accepted; `-p` and SDK runs treat the folder as trusted. No hook runs when `disableAllHooks` is set. To check it: `/hooks` lists it, running the command by hand prints the reminder, and after `/compact` the session can say whether it received the reminder.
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
- `NobiDev Code-AI <code-ai@nobidev.com>`, or a project identity the user recorded for that directory (R-GIT-1);
- exit 0, "OK: no AI attribution found".

## Updating rules
Follow [CLAUDE.md](../CLAUDE.md). Sessions pick up changes through R-RULES-4.
Re-paste the prompt only when `system-prompt.md` changes, and re-upload the skill only when `skills/nobidev-rules/SKILL.md` changes. Sessions never ask the user for a re-paste: a local session with a prompt from 2026.12.12.2 or later updates its own computer's `~/.claude/CLAUDE.md` with `scripts/install-system-prompt.sh`, and every other session reports an outdated copy to the `RULES` session, which reminds the user once per version (R-RULES-4, "Outdated system prompt").
