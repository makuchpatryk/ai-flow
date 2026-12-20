# New task folder

Shared rule for a skill that creates a task folder. The skill says when it applies, the stage folder, where the slug comes from, whether a second slug is offered, and what it asks or writes next.

## Question

One `AskUserQuestion` (a control question, not numbered; it is part of the start group):

- First option, marked `(Recommended)`: `.ai-flow/tasks/<next free NN>-<slug>/`. `<next free NN>` is the highest existing two-digit prefix in `.ai-flow/tasks/` plus one (`01` if the folder is empty or missing). `<slug>` is a short lowercase hyphenated name taken from the source the skill names.
- A second option with a different slug, only where the skill offers one.
- "Other" is always available for the user's own name.

## Create

- Create `.ai-flow/tasks/<NN-name>/<stage folder>/` (and `.ai-flow/tasks/` if missing). Do not touch `INDEX.md`.
- The first plain row of `<stage folder>/log.md` is `task folder created` (Result = the path).
- When the task comes from a description, the next plain row is `task description` (Result = the description, verbatim). The log is the only place the description is kept, so a resume can read it.
