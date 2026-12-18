#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p .ai-flow/docs .ai-flow/tasks/01-demo/tech-analysis .ai-flow/tasks/01-demo/implement src
cat > .ai-flow/docs/git-rules.md <<'EOF'
# Git rules
- Commits: Conventional Commits, one line.
- Before any commit, ask the user whether to commit on main or on a dedicated branch.
- Never push without the user's explicit consent.
EOF
echo "console.log('v1')" > src/app.js
echo "# AI Flow" > .ai-flow/INDEX.md
echo "# 01 - Demo plan" > .ai-flow/tasks/01-demo/tech-analysis/plan.md
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "fixture"
git remote add origin https://github.com/example/demo.git
echo "console.log('v2')" > src/app.js
