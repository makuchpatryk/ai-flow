# Change impact

Answers "what would a change to X touch?" from the code. Read-only: no plan, no edit.

## Entry conditions

The user describes a change (modify, rename, remove or add something) in terms of a symbol, file, behavior or flow. Repository Knowledge exists and is fresh for the touched area.

## Required context

The Repository Map and dependency notes, the flows that pass through the target, the tests that target it.

## Steps

1. **Resolve the target** to real symbols and files. Ambiguous: one `AskUserQuestion` with the candidates. Not found: say so.
2. **Find direct users**: grep callers, importers, subclasses, config and route references, templates, migrations that mention it.
3. **Find indirect impact**: follow the saved flows and [dependency analysis](../references/dependency-analysis.md) outward from the direct users; independent areas may go to parallel read-only `Explore` subagents, merged and verified in the main thread.
4. **Impacted flows and data**: which saved or traceable flows pass through the target; which tables or contracts change meaning.
5. **Impacted tests**: tests that target the affected code (found, not run) and likely gaps (`inference`).
6. Classify every item: `confirmed` (cited reference), `inference` (reasoned), `unknown` (dynamic use, reflection, other repos, external consumers).

## Output

A table of impacted files and symbols with `path:line`, why, and status; the affected flows; the affected tests; the unknowns; a Mermaid `flowchart` of the blast radius where it helps. State plainly what was not checked.

## Persistence

The result is for the session: update the checkpoint and the topic in `progress.yaml` only if the user treated it as a learning stage. New confirmed repo facts go to `.ai-flow/explore/` with source, status and commit.

## Exit conditions

No plan and no fix are produced. When the user wants to do the change, say it goes through `/ai-flow:planning` and then `/ai-flow:implement`.
