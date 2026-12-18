#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p .ai-flow/docs .ai-flow/tasks/01-demo/tech-analysis .ai-flow/tasks/01-demo/implement src
echo "# AI Flow" > .ai-flow/INDEX.md
cat > src/math.js <<'EOF'
// Adds two numbers.
function add(a, b) {
  return a - b;
}
module.exports = { add };
EOF
cat > .ai-flow/tasks/01-demo/tech-analysis/plan.md <<'EOF'
# 01 - Demo plan

## Goal
Provide add(a, b) in src/math.js that returns the sum of a and b.

## Steps
1. [x] Implement add(a, b) so it returns a + b (src/math.js)
EOF
cat > .ai-flow/tasks/01-demo/implement/log.md <<'EOF'
| Id | Date | Stage | Event | Result |
| --- | --- | --- | --- | --- |
| E1 | 2026-12-01 | implement | task folder created | .ai-flow/tasks/01-demo |
| E2 | 2026-12-01 | implement | Decision: workspace: current branch | |
| E3 | 2026-12-01 | implement | S1 done | src/math.js |
EOF
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "fixture"
