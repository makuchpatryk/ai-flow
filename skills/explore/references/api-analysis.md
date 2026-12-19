# API analysis

Load for questions about the API contract: endpoints, request and response shapes, auth, errors, versioning. Also covers RPC, GraphQL, CLI commands and events as interfaces when they are the project's public surface.

## What to read and produce

- **Surface**: routes or operations, method, path, handler `path:line` and symbol.
- **Contract**: request parameters and body, response shape, status or error codes, taken from handlers, validators and types, not only from docs.
- **Auth and authorization** per endpoint: middleware or guard applied, roles or scopes required.
- **Validation and errors**: where input is validated, how errors are mapped to responses.
- **Versioning and compatibility**: version prefixes, deprecated routes.
- **Spec versus code**: compare OpenAPI, GraphQL schema or API docs with the handlers; list every mismatch with both locations. An endpoint present only in the spec or only in the code is reported, not merged.

## How

1. Find the route registry or schema from the Repository Map.
2. Read the registry, then each handler for the endpoints in question. Dynamically registered routes that cannot be seen are `unknown`.
3. Many endpoints: split by resource into read-only `Explore` subagents; merge and verify paths in the main thread.
4. Trace one request end to end with [flow-tracing](flow-tracing.md) when the user needs the whole path.

## Persist

Endpoint tables go to a flow or module note in `.ai-flow/explore/` (`flows/api-<area>.md`), with source, status and commit. Never save tokens, keys or example secrets.
