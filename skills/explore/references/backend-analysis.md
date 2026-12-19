# Backend analysis

Load for questions about the server side: services, business logic, jobs, integrations, configuration, logging, error handling.

## What to read and produce

- **Bootstrap**: how the app starts, what it wires (DI, config loading, middleware), `path:line`.
- **Service and domain logic**: where the business rules live and how they are organized.
- **Request handling**: middleware chain, controllers or handlers, how they delegate.
- **Asynchronous work**: queues, schedulers, workers, event handlers; how they are triggered and retried.
- **Integrations**: external services and how they are called (client modules, timeouts, retries).
- **Cross-cutting**: authentication and authorization mechanics, error handling, logging, configuration and deployment settings (env names only, never values).
- **Persistence access**: link to [database-analysis](database-analysis.md) for the data side.

## How

1. Start from the bootstrap file and the route or job registry.
2. Follow one representative request and one background job with [flow-tracing](flow-tracing.md).
3. Several services in a monorepo: one read-only `Explore` subagent per service; merge and verify in the main thread.
4. Behavior set by runtime configuration or by infrastructure outside the repo is `unknown`; say which config would decide it.

## Persist

Module notes in `.ai-flow/explore/architecture/modules.md`, flows in `flows/`, with source, symbol, status and commit. Secrets are masked and never saved.
