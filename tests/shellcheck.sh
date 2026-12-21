#!/usr/bin/env bash
# Check 4: shellcheck over hooks/*.sh, tests/*.sh and evals/*/fixture.sh.
# No shellcheck in PATH: prints SKIP and passes, unless AI_FLOW_REQUIRE_SHELLCHECK=1 (CI), then fails.
set -uo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

if ! command -v shellcheck >/dev/null 2>&1; then
  if [ "${AI_FLOW_REQUIRE_SHELLCHECK:-}" = "1" ]; then
    echo "shellcheck: not found in PATH, but AI_FLOW_REQUIRE_SHELLCHECK=1" >&2
    exit 1
  fi
  echo "SKIP shellcheck: not found in PATH (set AI_FLOW_REQUIRE_SHELLCHECK=1 to require it)"
  exit 0
fi

cd "$root" || exit 1
files=()
for f in hooks/*.sh tests/*.sh evals/*/fixture.sh; do
  [ -f "$f" ] && files+=("$f")
done

if [ "${#files[@]}" -eq 0 ]; then
  echo "shellcheck: no scripts found" >&2
  exit 1
fi

if shellcheck "${files[@]}"; then
  echo "shellcheck: ${#files[@]} scripts ok"
  exit 0
fi
echo "shellcheck: findings above" >&2
exit 1
