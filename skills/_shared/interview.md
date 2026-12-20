# Interview

Shared question rules of the interviewing skills (`biz-analysis`, `planning`, `commit-pr`). The skill names its sources, its language source and the questions of its start group.

## Questions

- Ask only with `AskUserQuestion`, **one question per call**, never bundled. The one exception is the start group (see "Start group").
- 2-4 concrete options per question. The recommended option goes first and its label ends with `(Recommended)`.
- Never guess. If an answer is missing or vague, ask a follow-up.
- Never ask what the skill's sources (the skill names them) or the user's earlier answers already settle.

## Language

The language of the skill's source (the skill names it) is the language of every question, of `log.md` and of the file the skill writes. Do not ask which language to use. Section headings, file names and ids (`Q<n>`) stay in English.

## Start group

- The control questions that are not about the task come first, together in **one `AskUserQuestion` call** with up to 4 questions, before the point the skill names. More than 4 go into the next such call. This is the only place where the skill bundles questions.
- The group holds only the questions that apply, in the skill's order. A question that picks the task comes before the group; a question that needs an answer from the group is asked right after it.
- Each question keeps its own options and its recommended-first rule. If only one question applies, the call has one question.
- The answers are written as plain rows right after the group is answered, in the same order, once the log exists. Abort in the group: write nothing and stop.
