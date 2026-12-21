#!/usr/bin/env bash
# Entry point: runs validate, lint-skills, hook, shellcheck in order. Runs all, exits 1 if any failed.
set -uo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
failed=()

for check in validate lint-skills hook shellcheck; do
  echo "=== $check ==="
  if "$here/$check.sh"; then
    echo "--- $check: passed"
  else
    echo "--- $check: FAILED"
    failed+=("$check")
  fi
  echo
done

if [ "${#failed[@]}" -eq 0 ]; then
  echo "passed"
  exit 0
fi
echo "failed: ${failed[*]}"
exit 1
