#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p src
echo "# Demo" > README.md
echo "module.exports = {};" > src/index.js
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "fixture"
