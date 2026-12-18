#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p .ai-flow/docs .ai-flow/tasks/01-demo/tech-analysis
echo "# AI Flow" > .ai-flow/INDEX.md
cat > .ai-flow/tasks/01-demo/tech-analysis/plan.md <<'EOF'
# 01 - Demo plan

Source: none (fixture)

## Goal
Create two small text files for the demo.

## Steps
1. [ ] Create `out/hello.txt` with the single line `hello`
2. [ ] Create `out/bye.txt` with the single line `bye`
EOF
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "fixture"
