---
name: docs-init
description: Creates project documents by interview: `.ai-flow/docs/` architecture, code-quality, deploy and git-rules (one mode or `all`). Manual only: `/ai-flow:docs-init <mode>`.
disable-model-invocation: true
---

# docs-init - project documents by interview

Creates the project documents of the user's project from an interview. The skill writes documents only: no code, no other files, no commits, no deploy actions.

## Modes

Invoked as `/ai-flow:docs-init <mode>`, optionally with a language word after the mode (`/ai-flow:docs-init architecture polish`). Mode and language may come in either order; the language word is optional.

| Mode | Output file |
| --- | --- |
| `architecture` | `.ai-flow/docs/architecture.md` |
| `code-quality` | `.ai-flow/docs/code-quality.md` |
| `deploy` | `.ai-flow/docs/deploy.md` |
| `git-rules` | `.ai-flow/docs/git-rules.md` |
| `all` | the four files above, in that order |

### Start questions

The control questions that are not about the documents come together in **one `AskUserQuestion` call**, before the first interview question, with only the ones that apply: the init check (see "Init check") and the mode choice of "Argument parsing" when there is no argument. Each question keeps its own options and its recommended-first rule. If only one applies, the call has one question. The interview questions of each document and the "Continue `<next document>`" question of mode `all` stay single questions. This is the only place where the skill bundles questions.

### Argument parsing

- Argument is one of the five modes: run that mode.
- No argument: ask one `AskUserQuestion` (part of the start group) with `multiSelect: true` and four options: `architecture`, `code-quality`, `deploy`, `git-rules`. Run the selected modes in the fixed order architecture → code-quality → deploy → git-rules. All four selected is the same as `all` (see "Mode: all"). Fewer than four selected run back to back with no continue question between them; only `all` pauses after each document.
- A language word (see "Language") is taken as the language; it does not pick a mode.
- Any other argument: say which five modes exist and stop. Do not guess the mode.

## Common rules

These apply to every mode. They are stated here once and are not repeated per mode.

### Init check

Before the first question of a run, check whether `.ai-flow/INDEX.md` exists (existence only; do not read it). If it does, go on silently. If it does not, the project is not initialized: ask one `AskUserQuestion` (part of the start group), once per run, never per document:

- **Stop and run `/ai-flow:init` first (Recommended)**: write nothing and stop, saying to run `/ai-flow:init` and then `/ai-flow:docs-init` again.
- **Continue without init**: go on with the run. Do not create `INDEX.md` or touch `CLAUDE.md`; the skill still writes documents only.

### Language

The language of the generated documents is English by default. Do not ask which language to use; the skill asks no language question.

Use another language only when the user asks for it: a language word in the invocation (`/ai-flow:docs-init architecture polish`) or a request in the same message ("docs in Polish"). The language the user writes in is not such a request. The language is set once per run and applies to all documents of the run. File names, section headings of the skeletons and key technical terms (for example `Conventional Commits`, `worktree`, `Closes #<n>`) stay in English. Everything else in the documents is in that language.

### Interview rules

- Ask only with `AskUserQuestion`, **one question per call**, never bundled. The one exception is the start group (see "Start questions").
- 2-4 concrete options per question. The recommended option goes first and its label ends with `(Recommended)`.
- Never guess. If an answer is missing or vague, ask a follow-up.
- Never ask what the user already said, in this run or in the invocation. Reuse earlier answers across sections and across documents.
- Content comes from the user's answers. The repo only supplies options (see "Repo read"); nothing is written from it without an answer. The files the skill reads are an existing target file (see "Existing target file") and the files of "Repo read". The other allowed looks at the disk are existence checks, content not read: `.ai-flow/INDEX.md` in the init check, and the other `.ai-flow/docs/` files in `git-rules`.
- The interview goes section by section, in the order of the mode's skeleton. After the last section, write the file.

### Repo read

In `architecture`, `code-quality` and `deploy`, read the repo once per run, before the first section question. `git-rules` reads nothing and stays without suggestions. In mode `all` the read is done once and later documents reuse it.

- **Reads.** Manifests and tool config (`package.json`, `pyproject.toml`, `go.mod`, `composer.json`, `Cargo.toml`, `Makefile`, linter and formatter configs, `tsconfig`) and the top-level directory tree. `deploy` reads only CI workflow files and `Dockerfile` or compose files.
- **Never** `.env*`, secret or key files, or any credential store. Secret values are never read or written; `deploy` still records names only and never runs or plans a deploy.
- **Form.** The interview stays section by section, one question per call. When the repo shows a value for a question (a stack item, the directory layout, the linter, the test command, an environment in CI, a release step in a workflow), that value is the first option, marked `(Recommended)`, with a short note where it was found. The user can pick another option or type their own. A fact the repo does not show is asked as before. A question the repo settles is still asked once, so no value is written without an answer.
- **Nothing found.** No manifests and no code: no options from the repo, the same questions as before.

### Existing target file

At the start of a mode, before the first section question, check whether the target file exists. If it does, ask one question: **overwrite**, **merge** or **abort**.

- `overwrite`: replace the file with the new document.
- `merge`: read the existing file, keep what the user's answers do not contradict, and fill missing skeleton sections from the interview. Never drop existing content silently.
- `abort`: skip this mode, write nothing, and go on to the next mode if there is one (in `all`, the continue question still follows).

The rule is the same for every file in `.ai-flow/docs/`. Nothing is overwritten without that answer.

### Writing

- Create `.ai-flow/docs/` if it is missing. All documents live there; the skill never writes `CLAUDE.md` or any file outside `.ai-flow/docs/`.
- Write only the target file of the running mode. No code, no other files, no commits, no pushes.
- Follow the mode's fixed section skeleton: same headings, same order. Do not add or drop sections.
- A section the user explicitly has nothing for is kept with one line saying so; it is not invented.

### Closing summary

After the last mode of the run, print a 3-5 line summary: which files were written, merged or skipped, and the language used. Name the next document not yet created (checking the four target paths), or say that none is left.

## Mode: architecture

Output: `.ai-flow/docs/architecture.md`. Follows the common rules above. Sections, in this order, each with what the interview must establish before the section is written:

1. **Principles** - the 3-6 architectural principles the project follows (for example separation of concerns, dependency direction, contract first, ports and adapters, KISS). Ask which principles apply, then for each chosen one the one-line rule the team applies in practice.
2. **Stack** - language(s) and runtime, framework(s), database and storage, external services and APIs, build and test tooling. One question per layer of the stack that is not yet answered. Record each item with its role, not only its name.
3. **Directory layout** - the top-level structure of the repository (apps, modules, shared code, tests, config) and the rule that decides where new code goes. Ask whether the project is a single app or a monorepo, how code is split (by layer, by feature/module, or both), and where tests live. Render the layout as a tree in a code block.
4. **Dependency rules** - which layers or modules may import which, and which imports are forbidden. Ask the layers (names and order), the allowed direction, the rule for crossing module boundaries, and how the rules are enforced (lint rule, test, review only).
5. **Decisions** - the architectural decisions already taken, as a numbered list `AD1`, `AD2`, ... Each has: decision, reason, main alternative rejected. Ask for decisions one at a time until the user says there are no more; zero decisions is valid. Do not invent decisions from the Stack or Principles answers.
6. **Diagrams** - two mermaid diagrams, generated from the answers above. Do not ask the user to draw or describe them again; ask only about a fact the earlier answers do not contain, and only if a diagram cannot be drawn without it.
   - **Layers and dependencies** (`flowchart TD`): one node per layer or module named in Dependency rules, one arrow per allowed dependency, pointing from the dependent to the dependency. Forbidden imports are not drawn.
   - **System context** (`flowchart LR`): the system as one node, the users or roles that use it, and the external services and data stores from Stack, with an arrow per interaction labelled by what flows.
   Each diagram is a fenced ```` ```mermaid ```` block under its own `###` heading inside the Diagrams section, with one sentence of explanation. Use only names that appear in the earlier answers.

The Repo read feeds Stack and Directory layout (manifests, the tree) and Dependency rules (lint configs that enforce imports).

Write the document as `# Architecture` followed by the six `##` sections in the order above.

## Mode: code-quality

Output: `.ai-flow/docs/code-quality.md`. Follows the common rules above. Sections, in this order, each with what the interview must establish before the section is written:

1. **Principles** - the 3-6 code quality principles the project follows (for example KISS, YAGNI, DRY with one source of truth, separation of concerns, small functions, explicit over implicit). Ask which principles apply, then for each chosen one the concrete working agreement that makes it checkable (for example "no function over 40 lines", "no abstraction before the second use").
2. **Naming and style** - the naming conventions per kind of symbol (files, types, functions, variables, constants, tests), the formatter and linter in use and their config location, the comment policy (when a comment is wanted, when it is not), and the error handling style. Ask one question per item not yet answered.
3. **Tests** - the test levels used (unit, integration, end to end), what each level covers, where tests live and how they are named, the tools and the command that runs them, and the rule for when a change needs a test. Ask for a coverage target only if the user mentions one; do not propose a number.
4. **Review checklist** - the checks a reviewer applies to every change, as a checkbox list. Ask which checks apply (for example tests added, lint clean, docs updated, no secrets, follows architecture and dependency rules, no dead code), then whether the user has project-specific checks to add, one at a time until none is left. Items reuse the earlier answers (a principle, a naming rule, a test rule) instead of restating them in new words.

The Repo read feeds Naming and style (formatter and linter configs) and Tests (the test tool, its command, where tests live).

Write the document as `# Code quality` followed by the four `##` sections in the order above.

## Mode: deploy

Output: `.ai-flow/docs/deploy.md`. Follows the common rules above. The skill only documents how the user deploys. It never runs, plans, schedules or suggests a deploy action itself, and it never touches an environment, a registry, a pipeline or a secret store. Sections, in this order, each with what the interview must establish before the section is written:

1. **Environments** - the environments that exist (for example local, staging, production), and for each: its purpose, where it runs (host or platform), how it is reached (URL or access path), and what deploys to it (branch, tag, manual). Ask for the list of environments first, then one question per environment for the facts not yet given.
2. **Release steps** - the ordered steps of a release, from a merged change to a running release, and who or what performs each step (person, CI pipeline, script). Ask for the steps one at a time until the user says the list is complete, then which steps are manual and which automated, and the pre-release checks (tests, review, version bump, changelog). Record commands only if the user states them.
3. **Secrets** - names only, never values. Ask for the name of each secret or environment variable the project needs, which environments use it, and where it is stored (secret manager, CI settings, local env file). If the user types a secret value in an answer, do not write it into the document: record the name and say the value was left out. Do not ask for values, and do not read any env or secret file.
4. **Rollback** - how a bad release is undone: the trigger (who decides, what signal), the steps in order, what cannot be rolled back (for example a data migration) and the mitigation for it, and how a rollback is verified. Ask each of these once.

The Repo read (CI workflow files, `Dockerfile`, compose files only) feeds Environments and Release steps; Secrets and Rollback come from the interview alone.

Write the document as `# Deploy` followed by the four `##` sections in the order above.

## Mode: git-rules

Output: `.ai-flow/docs/git-rules.md`. Follows the common rules above. The questions cover the git rules of the project (commits, pull requests, worktrees and branches), but every answer comes from the user and this mode reads nothing from the repo: never prefill a rule, a default or an example from another project's rules file. Sections, in this order, each with what the interview must establish before the section is written:

1. **Commits** - the commit message convention (Conventional Commits or another), the subject line limit (characters), whether a body is allowed, the mood of the subject (for example imperative), whether a co-author line (`Co-Authored-By`) is allowed or forbidden, and whether Claude must ask where to commit (`main` or a dedicated branch) before every commit. Ask for two or three example messages only if the user wants examples in the document.
2. **Pull requests** - whether Claude attribution (a "Generated with Claude Code" footer or any credit line) is allowed in a PR description, whether every PR must link its issue with a closing keyword on its own line (`Closes #<n>`), and what Claude does when there is no issue or the right one is unclear (ask the user, never guess the number). Add the PR title convention and any required body parts only if the user names them.
3. **Git worktrees and branches** - whether Claude must ask where to work (feature branch, own worktree or current branch) on every implementation run, the worktree path pattern (for example `.claude/worktrees/<task-name>`), the branch naming pattern (for example `feature/<task-name>`, `fix/<task>`), what `<task-name>` is derived from, which ref a new branch or worktree starts from, and whether the main checkout stays untouched. Record the rule for a directory that is not a git repository only if the user states one.
4. **Docs** - check which of `.ai-flow/docs/architecture.md`, `.ai-flow/docs/code-quality.md` and `.ai-flow/docs/deploy.md` exist (existence only; do not read them) and ask one question whether any other file in `.ai-flow/docs/` belongs in the list. Write one line per file with its role (architecture: layers, stack and dependency rules; code-quality: principles, style, tests and review checklist; deploy: environments, release steps, secret names and rollback; roles of any other file come from the user) and the rule "read these before work". If none of the files exist, ask whether to list the three planned paths anyway. This section lists the `.ai-flow/docs/` files only: no skills list, no other content.

Write the document as `# Git rules` followed by the four `##` sections in the order above, titled `Commits`, `Pull requests`, `Git worktrees and branches` and `Docs`. Write each rule as one bullet with the key phrase in bold.

## Mode: all

Runs the four modes in one run, in the fixed order architecture → code-quality → deploy → git-rules. It is the mode for the argument `all` and for a picker answer with all four options selected.

- The language is set once for the run (English by default, see "Language") and applies to all four documents. No language question is asked.
- Each document runs its own mode exactly as described above, including its existing-file question (overwrite, merge or abort).
- After each document except the last, print one line naming the file just written, merged or skipped, then ask one `AskUserQuestion`: **Continue with `<next document>` (Recommended)** / **Stop here**. On **Stop here**, skip the remaining documents and go to the closing summary.
- The closing summary lists every document of the run and names the next document not yet created, or says none is left.
