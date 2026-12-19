# Guided learning

The default way to teach: a path through the repository that the user can follow, skip, reorder and leave at any time.

## Entry conditions

- Repository Knowledge exists (Repository Map written). If not, run [discovery](../references/discovery.md) first.
- The freshness check from `SKILL.md` "Start" has run; stale areas were re-read.

## Required context

`repository-profile.md`, `architecture/overview.md`, `modules.md`, `progress.yaml` (what is done, weak areas), `session-checkpoint.yaml` (depth, language, stack).

## Steps

1. **Generate the path** from the detected architecture: topics ordered from the big picture to the details (for example project overview, entry points, the main module boundaries, the main flow, persistence, a key module, tests). Include only layers and topics that exist in this repo. Weak areas from earlier quizzes move up. Show the path as a short list; the user may reorder, skip or jump to any topic.
2. **Pick the topic and depth.** First topic and **Overview** by default, or the topic the user named. Depth can change at any time ("głębiej", "tylko skrót"): Overview, Detailed, Deep Dive (definitions in `SKILL.md` "Learning depth"). Deep Dive hands over to [deep-dive](deep-dive.md).
3. **Teach the topic.** Explain from real code only: cite `path:line` and symbols, label `inference` and `unknown`, use Mermaid where it helps (load the matching reference: architecture, module, flow-tracing, database and so on). Large topics may gather facts through parallel read-only `Explore` subagents; the explaining stays in the main thread.
4. **Allow questions** at any point. Answer from code; a question that opens a new topic is pushed on the [navigation](navigation.md) stack, not mistaken for finishing the current one.
5. **End of every stage**, in this order:
   - a short summary of what was covered;
   - the key source files (`path:line`);
   - how the topic connects to others;
   - the checkpoint saved (see Persistence);
   - a navigation menu with `AskUserQuestion` (one question, 2-4 options such as `Next topic`, `Go deeper`, `Quiz on this`, `Back`; `Other` lets the user type anything, including a jump or a question).

## Output

The explanation, the stage ending above, optionally a Mermaid diagram and a filled [learning report](../templates/learning-report.md) when the user asks for a summary.

## Persistence

At the end of each stage, without asking: update `session-checkpoint.yaml` (topic, stage, depth, stack, last checkpoint, language), `progress.yaml` (topic status `current` or `done`, depth reached) and add a line to `history.md`. A stage counts as `done` only when the user went through it, never because they jumped away. Repository findings learned on the way go to `.ai-flow/explore/`, kept apart from progress.

## Exit conditions

The user stops, asks for a quiz or open test (hand over to [quiz](quiz.md) or [open-test](open-test.md); the quiz state stays separate from the material navigation), or the path is finished: print a short learning report and suggest weak areas to revisit.
