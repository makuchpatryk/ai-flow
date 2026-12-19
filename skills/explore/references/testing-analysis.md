# Testing analysis (understanding, not an audit)

Load for questions about how the repo is tested: frameworks, layout, what is covered, how tests relate to modules. It explains. It is not the `/ai-flow:test` audit; for gaps and test contracts point to `/ai-flow:test`.

## Rules

- Read only. Do not run the tests or coverage tools (unknown commands from the repo are never run automatically). If the user wants a run, point to `/ai-flow:checkers`.

## What to read and produce

- **Frameworks and tooling**: test runner, assertion and mocking libraries, config files, CI test jobs (read, not run).
- **Layout and conventions**: where tests live, naming, fixtures, factories, helpers.
- **Types present**: unit, integration, e2e, contract; where each lives.
- **Per module or flow**: the tests that target it and what they appear to assert. State `inference` when only names were read and `confirmed` when assertions were read.
- **Conventions to follow**: how a new test in this repo should look, drawn from two or three real examples (cited), used also by [open test](../workflows/open-test.md) grading.
- **Unknown**: behavior with no visible test is "no test found by search", not "untested".

## How

1. Find configs and test folders from the Repository Map.
2. Read one or two representative tests per type before generalizing.
3. Many modules: parallel read-only `Explore` subagents; merge and verify in the main thread.

## Persist

Testing notes inside the module sections of `.ai-flow/explore/architecture/modules.md`, with source, status and commit.
