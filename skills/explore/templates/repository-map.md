# Repository Map (template)

Optional structure, not a rigid format: drop sections the project does not have, add what the repo needs. Saved as `.ai-flow/explore/repository-profile.md` (overview) plus `architecture/overview.md`, `modules.md`, `dependencies.md`. Every important finding carries source path, symbol, status and the commit it was verified at; whole source files are never copied in.

```markdown
# Repository Map: <repo name>

Branch: <branch> · Commit: <short hash> · Verified: <YYYY-MM-DD> · Coverage: <what was read, for example 12 of ~40 modules>

## Overview
<what the project is and does, 2-4 sentences>

## Technologies
- <language / framework / tool> - `<manifest or config path>` - confirmed

## Entry points
- <name> - `<path>:<line>` `<symbol>` - confirmed

## Modules
| Module | Responsibility | Path | Status |
| --- | --- | --- | --- |

## Architectural boundaries
- <boundary> - `<path>` - confirmed | inference

## Important dependencies
- <from> -> <to> - `<path>:<line>` - confirmed

## Persistence
- <store / tables> - `<path>` - confirmed

## External integrations
- <service> - `<path>:<line>` - confirmed

## Main flows
- <flow name> - see `flows/<flow-name>.md`

## Unknown and unverified
- <what could not be established, and why>

## Documentation vs code
- <doc claim> (`<doc path>`) vs <code reality> (`<path>:<line>`)
```

## metadata.json

Shape of `.ai-flow/explore/metadata.json`:

```json
{
  "branch": "main",
  "commit": "<full hash>",
  "verified_at": "2026-12-19",
  "findings": [
    {
      "id": "F1",
      "topic": "modules",
      "file": "src/billing/invoice.ts",
      "symbol": "createInvoice",
      "status": "confirmed",
      "verified_commit": "<full hash>",
      "file_hash": "<hash of the file content>",
      "stale": false,
      "needs_verification": false
    }
  ]
}
```

`status` is `confirmed`, `inference` or `unknown`. The freshness check sets `stale` for findings whose `file` changed since `verified_commit` (or whose `file_hash` differs) and clears it after a re-read. Never store source text, secrets or tokens.
