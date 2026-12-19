# Flow map (template)

Optional structure, not a rigid format. One file per flow: `.ai-flow/explore/flows/<flow-name>.md`. Hops come only from code that was read; a hop that cannot be followed is `unknown`, never filled in.

````markdown
# Flow: <name>

Entry: `<path>:<line>` `<symbol>` · Verified at: <short hash> · Verified: <YYYY-MM-DD> · Coverage: complete | partial (<why>)

## Summary
<what happens, 2-3 sentences>

## Hops
| # | Where | What happens | Status |
| --- | --- | --- | --- |
| 1 | `<path>:<line>` `<symbol>` | input arrives, <shape> | confirmed |
| 2 | `<path>:<line>` `<symbol>` | validation: <what> | confirmed |
| 3 | `<path>:<line>` `<symbol>` | business logic: <what> | confirmed |
| 4 | `<path>:<line>` `<symbol>` | persistence: <table or store> | confirmed |
| 5 | - | external call: <target> | unknown (<why it cannot be followed>) |

## Error handling
- <where an error is caught, mapped, retried or lost>

## Result
<response, state change or emitted event>

## Diagram
```mermaid
sequenceDiagram
    participant A as <component>
    participant B as <component>
    A->>B: <call>
```

## Unknown
- <what remains unverified>
````
