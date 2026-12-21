#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p .ai-flow/docs .ai-flow/tasks .ai-flow/internal-state src test
echo "# AI Flow" > .ai-flow/INDEX.md
touch .ai-flow/tasks/.gitkeep
printf '*\n!.gitignore\n' > .ai-flow/internal-state/.gitignore
cat > .ai-flow/docs/architecture.md <<'EOT'
# Architecture

Single small Node.js module in `src/`, one file per feature. Tests live in `test/` and use `node --test`. No dependencies.
EOT
cat > .ai-flow/docs/code-quality.md <<'EOT'
# Code quality

Plain CommonJS, one exported function per concern, no comments for obvious code. Every function has a test in `test/`.
EOT
cat > .ai-flow/docs/deploy.md <<'EOT'
# Deploy

None: the module is a library used by copy. No release steps.
EOT
cat > README.md <<'EOT'
# Greeter

Tiny library with one function, `greet(name)`, in `src/greet.js`.
EOT
cat > src/greet.js <<'EOT'
function greet(name) {
  return `Hello, ${name || 'stranger'}!`;
}

module.exports = { greet };
EOT
cat > test/greet.test.js <<'EOT'
const test = require('node:test');
const assert = require('node:assert');
const { greet } = require('../src/greet');

test('greet uses the name', () => {
  assert.strictEqual(greet('Ann'), 'Hello, Ann!');
});

test('greet falls back to stranger', () => {
  assert.strictEqual(greet(''), 'Hello, stranger!');
});
EOT
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "fixture"
