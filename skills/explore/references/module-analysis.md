# Module analysis

Load when the user asks about a specific module, package, folder or area.

## Per module, produce

- **Responsibility**: one or two sentences, from code and cited.
- **Public interface**: exported functions, classes, routes, events or commands other modules use, with `path:line`.
- **Main classes and functions**: the few that carry the behavior, each with a one-line role.
- **Internal dependencies**: other modules of this repo it imports or calls.
- **External dependencies**: third-party packages and external services it uses.
- **Related tests**: test files that target it (found, not run), and what they seem to cover (`inference` unless the test names or assertions show it).
- **Relevant configuration**: env names (never values), feature flags, config keys it reads.
- **Unknowns**: what could not be established.

## How

1. Resolve the module to real paths (the user's name may be a nickname); several matches: one `AskUserQuestion` to pick.
2. Read the entry/index file and the public surface first, then the files the entry points to.
3. Grep for importers to find who uses it.
4. Several modules asked at once: one read-only `Explore` subagent per module; merge in the main thread and verify paths and symbols.

## Output and persist

Shape: [module map](../templates/module-map.md). Save to `.ai-flow/explore/architecture/modules.md` (one section per module, with source, symbol, status and commit). A learning stage on a module goes to `progress.yaml`.
