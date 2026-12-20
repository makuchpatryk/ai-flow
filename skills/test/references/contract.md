# The `Test:` contract

Read when the first finding gets its `Test:` field; not read in a round without findings.

The contract is what `planning` plans the test from. It says what must be proven, not how the test is built. Fields, as indented lines under `Test:`:

- `File:` the target path and test name, in the repo's existing style.
- `Setup:` fixtures, fakes, state.
- `Steps:` the calls or the user actions.
- `Expected:` exact values. A value the code decides (a label, status code, number, message) is quoted with `file:line`.
- For `Kind: weak`, `Change:` replaces `Steps` and `Expected`: what to change in the existing test.
- For `Type: e2e`, `Actor:` and `Start state:` come first, and every label and text is taken from the source.

Examples (placeholder values only):

````markdown
- [ ] TST1 Order total ignores the discount cap — src/orders/total.py:42
  - Area: 1 Business logic
  - Kind: missing
  - Type: unit
  - Source: changed code
  - Gap: the 50% discount cap has no test
  - Evidence: `total = max(subtotal * (1 - rate), subtotal * 0.5)` (total.py:42)
  - Test:
    - File: tests/orders/test_total.py::test_discount_is_capped
    - Setup: subtotal 100, rate 0.8
    - Steps: call `order_total(subtotal, rate)`
    - Expected: 50 (cap at total.py:42)
  - Risk: a wrong cap changes every invoice and nobody notices
````

````markdown
- [ ] TST2 Handler and database are never tested together — src/api/orders.py:18
  - Area: 4 Data and persistence
  - Kind: missing
  - Type: integration (the handler's SQL is the risk; a unit test with a mock would not fail for it)
  - Source: changed code
  - Gap: `create_order` writes two tables in one transaction; no test shows a rollback
  - Evidence: `with db.transaction(): insert_order(...); insert_items(...)` (orders.py:18)
  - Test:
    - File: tests/api/test_orders_db.py::test_create_order_rolls_back
    - Setup: the existing test database fixture `db` (tests/conftest.py:9); `insert_items` made to raise
    - Steps: POST `/orders` with one item
    - Expected: status 500 (orders.py:31); the `orders` table has 0 rows
  - Risk: a half-written order after a failure
````

````markdown
- [ ] TST3 Checkout flow has no end-to-end test — app/checkout
  - Area: 6 User flows
  - Kind: missing
  - Type: e2e
  - Source: plan step 3
  - Gap: nothing proves cart, address and payment work together
  - Evidence: `CheckoutScreen` (app/checkout/screen.dart:12)
  - Test:
    - File: integration_test/checkout_test.dart
    - Actor: a signed-in customer
    - Start state: cart with one item, payment API faked
    - Steps: tap "Checkout" (screen.dart:40), fill the address, tap "Pay"
    - Expected: text "Order placed" (screen.dart:88)
  - Risk: the main revenue path breaks unnoticed
````
