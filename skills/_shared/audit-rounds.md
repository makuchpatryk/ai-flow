# Audit rounds

Shared rules of the audit skills. `<ID>` is the skill's finding prefix.

| Skill | Report | `<ID>` | Verify a ticked item by | Fix list options | Unsure options |
| --- | --- | --- | --- | --- | --- |
| `review` | `review/review.md` | `R` | reading the code it points to | **Important + minor (Recommended)** / **Important only** / **All** | `It is a bug` / `Intended` |
| `test` | `tests/tests.md` | `TST` | reading the test that was written: `verified` = the test exists, follows the contract, and passes when tests were chosen to run | **High + Medium (Recommended)** / **High only** / **All** | `It is a gap` / `Intended` |
| `security` | `security/security.md` | `SEC` | reading the code it points to | **High + Medium (Recommended)** / **High only** / **All** | `It is a risk` / `Accepted` |

## Existing report

If the report exists, ask one control question (not numbered; it is part of the start group): **New round (Recommended)** / **Stop**.

A new round is appended to the end of the same file as `## Round <n>`. Earlier rounds are never edited. `<ID><n>` numbering continues across rounds.

## Verifying earlier rounds

Before new findings, verify the items that `planning` ticked in earlier rounds (`[x]` with ` -> <fix file>` appended to the first line), but only when every step of that fix file that cites the item is ticked: verify it as the table says and decide `verified` or `not fixed`. Log each as `verified <ID><n>` or `not fixed <ID><n>`.

- A `not fixed` item comes back as a new finding with a new number, citing the old one in `Source`.
- An item whose fix steps are not all ticked is `pending`: log `pending <ID><n>` and list it in the `Verified:` line, nothing else.
- An item marked ` -> rejected in <fix file>` is not verified.
- Items still `[ ]` are open and stay as they are.

## Fix list

After all findings are known, ask one control question (not numbered) which go to the fix list: the options from the table, and "Other" (own list, e.g. `<ID>1 <ID>4`). Selected findings get `[ ]`. The others are written without a box and end with `(not selected)`, so `planning` skips them. Log `Decision: fix list: <answer>`.

The verdict is `approved` when there are no findings or none selected, otherwise `changes requested (<n> items)`, `n` = selected findings.

## When unsure

If the skill cannot tell whether something is a finding (the intent is unclear, a rule is ambiguous, or a doubt the skill names), ask one `AskUserQuestion` per doubt, with concrete options (the unsure options from the table, and "Other"). Never guess. Log the plain row `clarified: <doubt>: <answer>`.

What the user calls intended or accepted is logged as `deviation: <rule> - <reason>` and is not a finding; the skill says where in the report it goes, if anywhere.

## Reports of other skills

The only edit of a report by another skill is `planning` ticking a finding and appending its pointer.
