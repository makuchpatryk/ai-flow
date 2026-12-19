# Database analysis

Load for questions about data: entities, tables, relations, migrations, queries, ownership, transactions. Only the repo is read: never connect to a database, never run a migration, never run a query.

## What to produce

- **Entities and models**: ORM models, structs, schema files, each with `path` and symbol.
- **Tables and relations**: from migrations or schema definitions; keys, foreign keys, cardinality.
- **Migrations**: order, what each changes, the current resulting shape; flag migrations that disagree with the models.
- **Repositories and queries**: where data is read and written, notable queries and who calls them.
- **Indexes and constraints**: unique, not-null, check, foreign-key constraints and indexes, with their definition site.
- **Data ownership**: which module owns which table or collection; cross-module access.
- **Transaction boundaries**: where transactions begin and end, and what runs inside.

## How

1. Find the persistence layer from the Repository Map (migrations folder, schema files, ORM config). No database at all: say so and stop.
2. The source of truth is the definitions in the repo: migrations plus models. When they disagree, report both with paths; the live database state is `unknown`.
3. Several independent stores or services: one read-only `Explore` subagent each; merge in the main thread and verify cited paths.
4. Raw SQL and dynamic query building are listed with their location; tables reached only dynamically are `unknown`.

## Diagram

Mermaid `erDiagram` for entities and relations, or `flowchart` for ownership and data movement. Built only from real definitions; a relation inferred from naming is labeled `inference` in a note.

```mermaid
erDiagram
    USER ||--o{ ORDER : places
    ORDER ||--|{ ORDER_ITEM : contains
```

The example shows the syntax only.

## Persist

`.ai-flow/explore/database/schema.md` with entities, relations, constraints, ownership and transaction boundaries, each with source, symbol, status and commit. Secrets in connection strings are never saved.
