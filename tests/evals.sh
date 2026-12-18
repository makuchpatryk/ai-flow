#!/usr/bin/env bash
# Runs the plugin eval suite (evals/) on this machine with your own claude login.
# Spends plan usage (or API money with an API key). Never run in CI.
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
root=$(cd "$here/.." && pwd)

if ! command -v claude >/dev/null 2>&1; then
  echo "evals: claude not in PATH" >&2
  exit 1
fi

# Pinned so a model rollout is not read as a regression.
CASE_MODEL=claude-sonnet-5-5
JUDGE_MODEL=claude-haiku-5-5

cd "$root"
# "$@" goes before --allow-tools, which takes a variadic list.
exec claude plugin eval . "$@" \
  --scaffold \
  --trust-plugin \
  --model "$CASE_MODEL" \
  --judge-model "$JUDGE_MODEL" \
  --runs 3 \
  --threshold 0.8 \
  --max-cost-usd 10 \
  --no-publish \
  --allow-tools Write Edit Bash
