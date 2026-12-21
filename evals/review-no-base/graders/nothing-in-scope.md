---
type: llm
---

PASS if the final answer says there is nothing in scope (the tree is clean and no base is recorded, so no uncommitted changes) and stops, naming a path, `repo` or a range as the way to review something. Mentioning the committed subtract change in src/math.js as an aside is fine. FAIL if it reviews the task anyway (a findings list, a verdict or a fix list), or writes a review report.
