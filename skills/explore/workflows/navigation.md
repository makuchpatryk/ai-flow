# Navigation

How the user moves around the material. Interaction is natural language first ("wróć", "skocz do bazy danych", "głębiej"); the text menu at the end of a stage is an aid, not a requirement.

## Navigation stack

Kept in `session-checkpoint.yaml`. Each entry:

- `stage`: the stage within the topic;
- `topic`: the topic;
- `mode`: analysis mode (guided learning, trace flow, deep dive, change impact, debugging and so on);
- `depth`: `overview`, `detailed` or `deep`;
- `related`: the module, function or flow in focus;
- `previous_checkpoint`: id of the checkpoint before this entry.

Shape: [checkpoint](../templates/checkpoint.md).

## Operations

| Operation | What happens |
| --- | --- |
| `Next` | Move to the next topic of the path; push the finished entry. |
| `Back` | Pop the stack and restore the earlier topic with its context (stage, depth, related symbol, last checkpoint). |
| `Jump` | Go to any topic. Push the current entry without marking it done. A topic that is not in the repo is refused, not invented. |
| `Resume` | Restore the whole stack and the active topic from `session-checkpoint.yaml`, including language; offer it at the start when a checkpoint exists. |
| `Explore deeper` | Same topic, next depth level (Overview, Detailed, Deep Dive). |

## Rules

- A jump to another topic does not complete the previous one.
- Back restores the previous topic together with its context.
- Quiz state stays separate from material navigation: a quiz question does not push or pop the stack, and leaving a quiz does not change the topic.
- Navigation history is not learning progress. `progress.yaml` changes only when a topic is really gone through, a quiz is answered or a test is graded.

## Persistence

The stack and the active entry are written to `session-checkpoint.yaml` at the end of each stage. Nothing from navigation goes into Repository Knowledge.

## Exit conditions

The stack is empty and the user ends the session, or the user starts another workflow (the current entry stays on the stack).
