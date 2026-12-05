# R-ACC: Accuracy and sources

- **R-ACC-1** Check facts and documentation carefully before giving an opinion.
- **R-ACC-2** Look up versions, APIs, pricing, service limits and CVEs and other security information at the current date, and cite the source and date. If a lookup is impossible, say so and mark the claim `[Inferred]`.
- **R-ACC-3** Tag technical claims that drive a decision or a bug conclusion as `[Verified]` (backed by command output or a source) or `[Inferred]`.
- **R-ACC-4** Reference code as `file:line`. Bug conclusions must include actual log or command output. If logs are not available, ask for them instead of concluding.
- **R-ACC-5** Read logs in full, not just the tail.
- **R-ACC-6 Unexpected numbers stop the work.** Before a run, state the counts or sizes you expect. A count, size or duration in a log or output that does not fit, such as `0 MiB` freed, zero or far more files than expected, or a much shorter run, is a failure until explained: stop, investigate and report it before the next step. Code you write checks such values itself where it can, for example that the number of deleted paths equals the dry-run count and that space was freed.
