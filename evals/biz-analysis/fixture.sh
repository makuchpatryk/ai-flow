#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p .ai-flow/docs .ai-flow/tasks .ai-flow/internal-state src
echo "# AI Flow" > .ai-flow/INDEX.md
touch .ai-flow/docs/.gitkeep .ai-flow/tasks/.gitkeep
printf '*\n!.gitignore\n' > .ai-flow/internal-state/.gitignore
cat > README.md <<'EOT'
# Shop orders

Small back office for a flower shop. Staff create orders for customers, mark them as paid and print a delivery note for the courier. Orders are listed on one screen, newest first.
EOT
cat > src/orders.js <<'EOT'
const orders = [];

function createOrder(customer, items) {
  const order = { id: orders.length + 1, customer, items, paid: false };
  orders.push(order);
  return order;
}

function markPaid(id) {
  const order = orders.find((o) => o.id === id);
  if (!order) throw new Error('order not found');
  order.paid = true;
  return order;
}

function listOrders() {
  return [...orders].reverse();
}

module.exports = { createOrder, markPaid, listOrders };
EOT
cat > src/delivery-note.js <<'EOT'
function deliveryNote(order) {
  return `Order #${order.id} for ${order.customer}: ${order.items.join(', ')}`;
}

module.exports = { deliveryNote };
EOT
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "fixture"
