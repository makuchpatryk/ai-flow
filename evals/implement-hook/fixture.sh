#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p .ai-flow/docs .ai-flow/tasks/01-demo/tech-analysis
echo "# AI Flow" > .ai-flow/INDEX.md
cat > package.json <<'EOF'
{ "name": "demo", "version": "0.0.1", "scripts": { "test": "echo tests-ran" } }
EOF
cat > .ai-flow/tasks/01-demo/tech-analysis/plan.md <<'EOF'
# 01 - Demo plan

Source: none (fixture)

## Goal
Create one small text file.

## Steps
1. [ ] Create `out/hello.txt` with the single line `hello`
EOF
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "fixture"
