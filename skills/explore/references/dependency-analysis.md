# Dependency analysis

Load for questions about what depends on what, cycles, coupling or architecture violations.

## What to produce

- **Dependencies** between modules, classes and packages, taken from real imports, requires, DI registrations and calls.
- **Direction**: which way dependencies point, and whether it matches the layering the code or the docs claim.
- **Cycles**: cycles between modules or packages, each with the chain of files (`a.ts:3 -> b.ts:9 -> a.ts:5`).
- **Coupling**: modules with many incoming or outgoing dependencies, shared mutable state, reach into another module's internals.
- **Potential architecture violations**: kept in two lists. **Confirmed problems**: a cited import or call that breaks a boundary the repo itself states (docs, lint rule, folder rule). **Design concerns**: patterns that may hurt but where no stated rule is broken; label them `inference`.

## How

1. Build the module list from the Repository Map.
2. Per module, list its imports (grep import/require/use lines, read manifests for packages). Do not run package-manager or build commands.
3. Aggregate to a module-level edge list; look for cycles and for edges against the expected direction.
4. Large repo: one read-only `Explore` subagent per module group, each returning edges with `path:line`; merge in the main thread and re-check every cited edge.
5. Dynamic imports, reflection, DI containers and generated code hide edges: list them as `unknown`, never as absent.

## Diagram

A Mermaid `flowchart` of module edges. Solid arrow = confirmed import; dashed = inferred; mark a cycle in a note. Build only from real edges.

## Persist

`.ai-flow/explore/architecture/dependencies.md` with the edge list, cycles and both problem lists, each with source, status and commit.
