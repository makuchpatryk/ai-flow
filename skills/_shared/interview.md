# Interview

Shared question rules of the interviewing skills (`biz-analysis`, `planning`, `commit-pr`). The skill names its sources, its language source and the questions of its start group.

## Questions

- Ask only with `AskUserQuestion`, **one question per call**, never bundled. Two exceptions: the start group (see "Start group") and the Light bundle (see "Light bundle").
- 2-4 concrete options per question. The recommended option goes first and its label ends with `(Recommended)`.
- Never guess. If an answer is missing or vague, ask a follow-up.
- Never ask what the skill's sources (the skill names them) or the user's earlier answers already settle.

## Light bundle

Only in `biz-analysis` and `planning`, and only in **Light** depth. In **Deep** every question is one per call.

- A call may hold up to 4 questions of the area being closed, when none of them depends on the answer to another. The skill decides this before it sends the call.
- A question that depends on the answer to another question of the same area waits for that answer and goes in its own call.
- A bundle never spans two areas. A question about a later area waits until the earlier area is closed.
- Each question keeps its own options and its recommended-first rule, and gets its own `Q<n>` and log row, written in the order asked. Rollback works per `Q<n>`.
- Not bundled: the second-model comparison questions and the second-model `Skip` question (one per call), audits and their questions, and `commit-pr`.

## Language

The language of the skill's source (the skill names it) is the language of every question, of `log.md` and of the file the skill writes. Do not ask which language to use. Section headings, file names and ids (`Q<n>`) stay in English.

## Start group

- The control questions that are not about the task come first, together in **one `AskUserQuestion` call** with up to 4 questions, before the point the skill names. More than 4 go into the next such call. The Light bundle (see "Light bundle") is a second, different exception and is not the start group.
- The group holds only the questions that apply, in the skill's order. A question that picks the task comes before the group; a question that needs an answer from the group is asked right after it.
- Each question keeps its own options and its recommended-first rule. If only one question applies, the call has one question.
- The answers are written as plain rows right after the group is answered, in the same order, once the log exists. Abort in the group: write nothing and stop.
