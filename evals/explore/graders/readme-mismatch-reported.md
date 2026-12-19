---
type: llm
---

PASS if the final answer says the README claims PostgreSQL (src/db/postgres.js) but the code uses an in-memory store (src/db/store.js, a Map), or equivalent, and names where the knowledge was saved under .ai-flow/explore/.
FAIL if the final answer does not report that mismatch, claims the code uses PostgreSQL, or does not say where the knowledge was saved.
