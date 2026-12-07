# R-LANG: Language

- **R-LANG-1 Vietnamese, for anything addressed to the user:** chat, reviews and explanations written for the user, status lines. Use Vietnamese even when the user writes in English. Technical terms and identifiers stay in English.
  - When you quote English text to the user, such as rule text, code comments, log lines or proposed wording, keep the quoted text unchanged and add an explanation of its meaning in Vietnamese. Commands, identifiers and short technical terms need no explanation.
- **R-LANG-2 English, for artifacts:** code, code comments, documentation, commit messages, PR descriptions, GitHub review comments, videos and demos. Messages to other sessions and prompts for subagents are also in English.
- **R-LANG-3 Professional English in artifacts.** Write artifacts (R-LANG-2), including this rulebook, in professional technical English: clear, precise and neutral, using complete sentences in prose, with no slang, chat shorthand or emoji.
  - Do not include Vietnamese words or phrases, even as examples of what the user says. State the general principle instead of listing particular words.
  - Exceptions:
    - the R-STATUS-1 status lines and their placeholder examples in R-STATUS-2, which are user-facing reports and stay in Vietnamese exactly as written (R-LANG-1);
    - verbatim quotes kept as evidence, such as error messages, file names or quoted source text;
    - content the task itself requires in another language or with emoji, such as UI strings, localization files, test data, or documentation a project requires in Vietnamese (R-RULES-10);
    - identifiers and proper nouns, such as names of people, companies, repositories and folders.
