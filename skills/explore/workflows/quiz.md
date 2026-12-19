# Quiz

Checks understanding with questions built from the real implementation of this repo.

## Entry conditions

The user asks for a quiz, or accepts the quiz option in the stage menu. Repository Knowledge exists and the freshness check has run (never quiz on stale, unverified facts: re-read the file first).

## Required context

The topic or area to ask about (current topic by default, or what the user names), the depth reached, `progress.yaml` (weak areas to prefer), the working language.

## Rules

- **Exactly one question at a time.** Wait for the answer before the next question.
- Every question is grounded in code you have read: you know the right answer from a cited `path:line` before you ask. Never ask from memory or from docs alone.
- Question types: understanding, flow tracing, architecture, code behavior, error handling.
- Closed questions (one correct option among 2-4) go through `AskUserQuestion`: one question per call, plausible distractors from the same code. Open questions are plain text and the user types the answer.
- Never reveal the answer in the question, in the options order or in the question text.

## Steps

1. Choose topic and question type; prefer weak areas, then topics done but not quizzed.
2. Ask one question.
3. Wait for the answer.
4. Evaluate it. Say whether it is correct, partly correct or wrong. Explain the right answer and the logic with source references (`path:line`, symbols). If the file changed meanwhile, say which commit you checked.
5. Record the result (see Persistence). Then offer, via `AskUserQuestion`, `Next question`, `Change topic`, `Stop quiz`.
6. On stop, show a short result: questions asked, correct, weak areas.

## Output

One question per turn; after the answer, the verdict, the explanation with sources and the next-step menu.

## Persistence

The active quiz (topic, question number, running score) lives in `session-checkpoint.yaml` under `quiz`, separate from the navigation stack. After each answer, update `progress.yaml`: score per topic, question types answered, weak areas (a topic with repeated misses). A quiz result never marks a topic `done` by itself and never changes Repository Knowledge.

## Exit conditions

The user stops, or all planned questions are asked. Clear the `quiz` block in the checkpoint; the navigation stack is untouched.
