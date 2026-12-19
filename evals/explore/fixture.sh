#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p .ai-flow/docs .ai-flow/tasks .ai-flow/internal-state src/billing src/users src/db
echo "# AI Flow" > .ai-flow/INDEX.md
touch .ai-flow/docs/.gitkeep .ai-flow/tasks/.gitkeep
printf '*\n!.gitignore\n' > .ai-flow/internal-state/.gitignore
cat > README.md <<'EOT'
# Billing demo

Small billing service. Invoices are stored in PostgreSQL (see `src/db/postgres.js`).

Entry point: `src/index.js`.
EOT
cat > src/index.js <<'EOT'
const { createInvoice } = require('./billing/invoice');
const { getUser } = require('./users/user');

function main() {
  const user = getUser(1);
  return createInvoice(user.id, 100);
}

module.exports = { main };
EOT
cat > src/billing/invoice.js <<'EOT'
const store = require('../db/store');

function createInvoice(userId, amount) {
  if (amount <= 0) {
    throw new Error('amount must be positive');
  }
  const invoice = { userId, amount };
  store.save('invoice', invoice);
  return invoice;
}

module.exports = { createInvoice };
EOT
cat > src/users/user.js <<'EOT'
const store = require('../db/store');

function getUser(id) {
  return store.get('user', id) || { id, name: 'demo' };
}

module.exports = { getUser };
EOT
cat > src/db/store.js <<'EOT'
// In-memory store. Rows live in a Map and are lost on exit.
const rows = new Map();

function save(kind, row) {
  rows.set(kind + ':' + rows.size, row);
}

function get(kind, id) {
  return rows.get(kind + ':' + id);
}

module.exports = { save, get };
EOT
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "fixture"
