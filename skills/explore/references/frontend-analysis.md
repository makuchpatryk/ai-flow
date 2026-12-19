# Frontend analysis

Load for questions about the client: UI structure, components, routing, state, data fetching, styling, build.

## What to read and produce

- **Framework and build**: framework, bundler, entry file, from manifests and config (read only; never run a build).
- **Structure**: pages or routes, the component tree at the level the question needs, shared components, layout.
- **State**: where state lives (local, store, context, URL, server cache), how it flows, who updates it.
- **Data access**: how the UI calls the backend (client modules, hooks, API layers), error and loading handling, caching.
- **Routing and auth on the client**: route guards, token or session handling (never print values).
- **Styling and design system**: the approach the code uses.
- **Tests**: component and e2e tests found for the area.

## How

1. Start from the entry file and the router; follow one screen end to end before generalizing.
2. A UI action to persistence trace: use [flow-tracing](flow-tracing.md) and link the client hop to the API hop.
3. Several independent feature areas: parallel read-only `Explore` subagents; merge and verify in the main thread.
4. Generated or minified code is not analyzed; name it as skipped.

## Persist

Module notes in `.ai-flow/explore/architecture/modules.md` and flows in `flows/`, each finding with source path, symbol, status and commit.
