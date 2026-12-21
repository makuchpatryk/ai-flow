#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p .ai-flow/docs .ai-flow/tasks/01-demo/tech-analysis .ai-flow/tasks/01-demo/implement src
echo "# AI Flow" > .ai-flow/INDEX.md
cat > src/math.js <<'EOT'
function add(a, b) {
  return a + b;
}
module.exports = { add };
EOT
cat > .ai-flow/tasks/01-demo/tech-analysis/plan.md <<'EOT'
# 01 - Demo plan

Source: none (fixture)

## Goal
Provide add(a, b) in src/math.js that returns the sum of a and b.

## Steps
1. [x] Implement add(a, b) so it returns a + b (src/math.js)

## Done when
- add(2, 3) returns 5
EOT
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "fixture: implement add"
base=$(git rev-parse HEAD)
cat > .ai-flow/tasks/01-demo/implement/log.md <<EOT
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-01 10:00 | implement | Decision: workspace: current branch | main |
| 2026-12-01 10:00 | implement | base: $base | |
| 2026-12-01 10:05 | implement | S1 done: Implement add | files: src/math.js |
EOT
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "chore: task log"
# Committed after implement: invisible to an uncommitted-only scope.
cat > src/math.js <<'EOT'
function add(a, b) {
  return a - b;
}
module.exports = { add };
EOT
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "refactor: tidy math"
