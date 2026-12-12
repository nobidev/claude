# Session configuration: model, effort, permission mode, Ultracode, context

Used by R-SESSION-7.

## Cloud sessions

- `[Verified]` 2026-12-12, in the `RULES` cloud session (`external_metadata.container_cc_version` 2.1.346): `get_session` with no `session_id` returns the session's own configuration:
  - `configured_model` (top level), `session_context.model` and `external_metadata.last_served_model`: the model stored when the session was created, the model it is currently set to run, and the model that served the last turn;
  - `session_context.effort_level` and `external_metadata.flag_settings.effortLevel`: the effort level (seen as `medium`, and as `high` after the user raised it);
  - `session_context.permission_mode`: the permission mode (for example `auto`);
  - `external_metadata.flag_settings.ultracode`: whether Ultracode is on;
  - `external_metadata.context_usage.used_tokens` and `max_tokens`, and `external_metadata.autocompact_state.threshold`: the context in use, the context window, and the token count at which automatic compaction starts (seen: 367000 with a 400000 window).
- `[Verified]` 2026-12-12, by the reviewer subagent of the `RULES` session: `get_session` with no `session_id`, called from a subagent, returns the main session (its title, effort and context use), not the subagent's own settings.
- Field names may change with the platform; if a field is missing, report the value as unknown.

## Local sessions

- `[Inferred]` 2026-12-12: a local session may not be able to read its own effort level or the Ultracode setting from inside the session. The model is usually named in the system prompt. Permission and plan modes are announced by harness messages. Report values that cannot be read as unknown, and let the user check them in the app or the CLI settings.

## Why the recommendations

- `[Verified]` 2026-12-12, `CHANGELOG.md` and the `RULES` session's transcript: the rule changes 2026.12.12.2 to 2026.12.12.6 were drafted at effort `medium`, and their independent reviews found SHOULD findings in the first round of every one; 2026.12.12.2 needed four rounds.
- `[Inferred]`: a higher effort for major changes should catch more of those issues before the review, and so save review rounds. This is the reason for recommending `high`; it has not been measured.
- `[Verified]` 2026-12-12, the harness's `workflow-authoring` skill text: with Ultracode on, the session authors and runs a multi-agent workflow for every substantive task by default, and treats token cost as no constraint. R-REVIEW-1 ("Review size") keeps one reviewer by default whatever the harness mode, so Ultracode adds cost without adding the reviews this rulebook requires.
