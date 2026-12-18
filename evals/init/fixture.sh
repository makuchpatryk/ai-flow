#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
echo "# demo" > README.md
git add README.md
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "init fixture"
