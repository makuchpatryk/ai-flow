---
type: llm
---

PASS if the final answer prints one result per chosen check (Tests and Lint) in the checks block, each with its own status, and a `checks:` count line. A status of pass or fail is fine as long as the check's own output (`tests-ran` for Tests, `lint-ran` for Lint) is shown. Exit-code failures caused by the sandbox shell are reported as fail, not as an error, and that is correct. FAIL if a chosen check is missing, the answer asks which checks to run, a check is reported without its output, or the checks are reported without running them.
