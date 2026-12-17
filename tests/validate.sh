#!/usr/bin/env bash
# Check 1: `claude plugin validate .` (no login, no API key, no model call).
# Warnings are printed and do not fail. Non-zero exit of validate fails.
# No `claude` in PATH: skip and pass, unless AI_FLOW_REQUIRE_CLAUDE=1 (CI).
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

if ! command -v claude >/dev/null 2>&1; then
  if [ "${AI_FLOW_REQUIRE_CLAUDE:-}" = "1" ]; then
    echo "validate: claude not in PATH and AI_FLOW_REQUIRE_CLAUDE=1" >&2
    exit 1
  fi
  echo "skipped: claude not in PATH"
  exit 0
fi

cd "$root"
claude plugin validate .
