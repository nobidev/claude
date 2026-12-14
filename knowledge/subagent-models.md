# Subagent models

Used by R-AGENT-1 and R-SESSION-7.

Sources: Claude Code documentation, https://code.claude.com/docs/en/sub-agents and https://code.claude.com/docs/en/model-config, read 2026-12-14 by a documentation subagent of the `RULES` session and checked against the pages by an independent reviewer (about the first 100k characters of each page). Each fact below is `[Verified]` from those pages unless tagged otherwise.

## Where agent definitions load from

- In priority order: managed settings, the `--agents` command-line flag, `.claude/agents/` of the current project (every `.claude/agents/` from the working directory up to the repository root), `~/.claude/agents/`, and a plugin's `agents/` directory. A directory added with `--add-dir` or `/add-dir` also contributes its `.claude/agents/`.
- `[Inferred]`: an `agents/` directory in this rulebook's clone (in the scratchpad, or `~/.claude/nobidev-claude`) is in none of these places, so its files are not loaded. Using such files would need them copied into `~/.claude/agents/` on each computer, and cloud containers do not keep that directory.

## Which model a subagent runs on

The first that applies, in this order:

1. the per-call `model` parameter that Claude passes on the Agent tool call (an alias, not a full model ID or `inherit`);
2. the `model` field in the agent definition (`sonnet`, `opus`, `haiku`, `fable`, a full model ID, or `inherit`);
3. the `CLAUDE_CODE_SUBAGENT_MODEL` environment variable;
4. the main conversation's model (for a nested subagent, the model of the subagent that started it).

- With `CLAUDE_CODE_SUBAGENT_MODEL_FORCE` on, Claude Code ignores the `model` field in agent definitions, and Claude cannot pass a model when it starts a subagent.
- The built-in `Explore` agent runs on the parent conversation's model (when the parent runs Fable, the page describes exceptions); setting `CLAUDE_CODE_SUBAGENT_MODEL` alone does not change it. A user or project agent named `Explore` replaces the built-in one and keeps its own `model`. `Explore` and `Plan` start without the `CLAUDE.md` files.
- `[Verified]` 2026-12-14, the Agent tool's description in a cloud session: a forked subagent always runs on the main session's model, and a `model` override is ignored for it.

## What a subagent inherits

- The main conversation's permission mode (unless its definition sets `permissionMode`) and permission rules.
- The `CLAUDE.md` files the main conversation loads (except `Explore` and `Plan`, and custom agents with `omitClaudeMd`).
- `[Verified]` 2026-12-14, observed by a general-purpose subagent of the cloud `RULES` session: its context held the project `CLAUDE.md` but not the user's preferences (the system prompt that claude.ai sessions receive). `[Inferred]`: in a local session, a subagent receives `~/.claude/CLAUDE.md` with the other `CLAUDE.md` files, except `Explore`, `Plan` and agents with `omitClaudeMd`.
- The built-in and MCP tools, narrowed by the agent's tool settings. `AskUserQuestion` is removed from every subagent. Permission prompts from a subagent are passed through to the user in the main session.

## The `opusplan` model setting

- In plan mode it uses `opus`; outside plan mode it switches to `sonnet`.
- It is set with `/model opusplan`, `claude --model opusplan`, `ANTHROPIC_MODEL=opusplan` or `"model": "opusplan"` in the settings. `/model` saves the choice as the default for new sessions in the user settings; `--model` and `ANTHROPIC_MODEL` apply only to the session they start. `opusplan[1m]` selects the 1M context window.
- Claude Code ignores `ANTHROPIC_DEFAULT_MODEL` when it is set to `opusplan`. Setting `opusplan[1m]` with `/model` needs Claude Code 2.1.265 or later.
- `[Inferred]`: steps run outside plan mode, including approved production steps, run on `sonnet`.
- `[Inferred]` 2026-12-14, not observed: in a cloud session, `get_session` may show the resolved model (an Opus or Sonnet model ID) rather than `opusplan`, and a local session's system prompt names the model it runs on. A Sonnet model outside plan mode is therefore consistent with `opusplan`; report the alias as unknown unless the user confirms it.
