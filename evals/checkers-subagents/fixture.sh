#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p .ai-flow/docs src
echo "# AI Flow" > .ai-flow/INDEX.md
cat > .ai-flow/docs/code-quality.md <<'EOT'
# Code quality

## Checks
- Tests: `echo tests-ran`
- Lint: `echo lint-ran`
EOT
echo "module.exports = {};" > src/index.js
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "fixture"
