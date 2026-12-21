#!/usr/bin/env bash
# Check 2: skill lint. Output: file:line: message. Exit 1 on any failure.
#  1. skills/<name>/SKILL.md has frontmatter with name == folder and a description.
#  2. <name> is listed in the README skills table and in docs/workflow/skills.md.
#  3. Relative markdown links in README, docs, skills and libs point to existing files.
#  4. The six stages with a next-stage snippet advise /clear before it.
#  5. checkers and commit-pr resolve the workspace from `Decision: workspace`.
#  6. No `E<n>` row counter and no `| Id |` log header in skills/ and docs/workflow/.
#  7. Every skills/_shared/*.md is linked from at least one SKILL.md.
#  8. No SKILL.md over 22000 bytes.
#  9. checkers, review, test and security link _shared/checks.md; the audits run no check in the foreground.
# 10. planning and biz-analysis link _shared/scan-cache.md; implement/SKILL.md holds no Headroom call or layout.
# 11. review and the shared audit rounds use High / Medium / Nice to have, not Important / Minor / Cosmetic.
# 12. commit-pr mentions --no-pr.
# 13. .gitignore tracks .claude/skills/ (no .claude/ line that hides it).
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root"

fail=0
err() {
  echo "$1:$2: $3"
  fail=1
}

# --- 1 + 2: per skill ---
for skill_file in skills/*/SKILL.md; do
  [ -e "$skill_file" ] || continue
  name=$(basename "$(dirname "$skill_file")")

  if [ "$(sed -n '1p' "$skill_file")" != "---" ]; then
    err "$skill_file" 1 "missing YAML frontmatter (first line must be ---)"
  else
    close=$(awk 'NR > 1 && /^---[[:space:]]*$/ { print NR; exit }' "$skill_file")
    if [ -z "$close" ]; then
      err "$skill_file" 1 "frontmatter is not closed with ---"
    else
      fm_name_line=$(awk -v end="$close" 'NR > 1 && NR < end && /^name:/ { print NR; exit }' "$skill_file")
      if [ -z "$fm_name_line" ]; then
        err "$skill_file" 1 "frontmatter has no name"
      else
        fm_name=$(sed -n "${fm_name_line}p" "$skill_file" | sed -e 's/^name:[[:space:]]*//' -e 's/[[:space:]]*$//' -e 's/^"\(.*\)"$/\1/' -e "s/^'\(.*\)'\$/\1/")
        if [ "$fm_name" != "$name" ]; then
          err "$skill_file" "$fm_name_line" "name '$fm_name' does not match folder '$name'"
        fi
      fi

      fm_desc_line=$(awk -v end="$close" 'NR > 1 && NR < end && /^description:/ { print NR; exit }' "$skill_file")
      if [ -z "$fm_desc_line" ]; then
        err "$skill_file" 1 "frontmatter has no description"
      else
        # Text after "description:" on the same line, or the next non-empty line (folded block).
        desc=$(awk -v start="$fm_desc_line" -v end="$close" '
          NR == start { sub(/^description:[[:space:]]*/, ""); sub(/^[>|][-+]?[[:space:]]*/, ""); first = $0 }
          NR > start && NR < end && rest == "" && $0 !~ /^[[:space:]]*$/ { rest = $0 }
          END { print (first != "" ? first : rest) }' "$skill_file")
        if [ -z "${desc//[[:space:]]/}" ]; then
          err "$skill_file" "$fm_desc_line" "description is empty"
        elif [ "${#desc}" -gt 300 ]; then
          err "$skill_file" "$fm_desc_line" "description is ${#desc} chars (max 300)"
        fi
      fi
    fi
  fi

  if ! grep -qF "| \`$name\` |" README.md; then
    err README.md 1 "skill '$name' is not in the skills table"
  fi
  if ! grep -qF "| \`$name\` |" docs/workflow/skills.md; then
    err docs/workflow/skills.md 1 "skill '$name' is not in the skills table"
  fi
done

# --- 3: relative links ---
files=$(
  {
    echo README.md
    find docs skills -type f -name '*.md'
    find libs -maxdepth 1 -type f -name '*.md'
  } | sort -u
)

while IFS= read -r file; do
  [ -f "$file" ] || continue
  dir=$(dirname "$file")
  # one "line:](target)" per link
  while IFS= read -r hit; do
    [ -n "$hit" ] || continue
    line=${hit%%:*}
    target=${hit#*:](}
    target=${target%)}
    target=${target#<}
    target=${target%%>*}
    target=${target%% *}
    case "$target" in
      http://* | https://* | mailto:* | "" | \#*) continue ;;
    esac
    path=${target%%#*}
    [ -n "$path" ] || continue
    if [[ "$path" == /* ]]; then
      full="$root$path"
    else
      full="$dir/$path"
    fi
    if [ ! -e "$full" ]; then
      err "$file" "$line" "dead link: $target"
    fi
  done < <(
    # Links inside fenced code blocks are examples (templates), not links: skip them.
    awk '
      {
        if (match($0, /^[[:space:]]*(```+|~~~+)/)) {
          f = substr($0, RSTART, RLENGTH); gsub(/[[:space:]]/, "", f)
          if (!infence) { infence = 1; ch = substr(f, 1, 1); len = length(f); next }
          if (substr(f, 1, 1) == ch && length(f) >= len && $0 ~ /^[[:space:]]*[`~]+[[:space:]]*$/) { infence = 0; next }
        }
        if (infence) next
        s = $0; off = 0
        while (match(s, /\]\([^)]*\)/)) {
          print NR ":" substr(s, RSTART, RLENGTH)
          s = substr(s, RSTART + RLENGTH)
        }
      }' "$file"
  )
done <<<"$files"

# --- 4: /clear advice before the next-stage snippet ---
for name in biz-analysis planning implement review test security; do
  if ! grep -qF '/clear' "skills/$name/SKILL.md"; then
    err "skills/$name/SKILL.md" 1 "no /clear advice before the next-stage snippet"
  fi
done

# --- 5: workspace resolution in checkers and commit-pr ---
for name in checkers commit-pr; do
  if ! grep -qF 'Decision: workspace' "skills/$name/SKILL.md"; then
    err "skills/$name/SKILL.md" 1 "no workspace resolution (Decision: workspace)"
  fi
done

# --- 6: no E<n> row counter and no Id log column (history in specs/ is excluded) ---
while IFS= read -r hit; do
  [ -n "$hit" ] || continue
  file=${hit%%:*}
  rest=${hit#*:}
  err "$file" "${rest%%:*}" "E<n> counter or | Id | log header (logs have 4 columns)"
done < <(grep -rnF -e 'E<n>' -e '| Id |' skills docs/workflow || true)

# --- 7: every skills/_shared/*.md is linked from at least one SKILL.md ---
for shared in skills/_shared/*.md; do
  [ -e "$shared" ] || continue
  base=$(basename "$shared")
  if ! grep -qF "_shared/$base" skills/*/SKILL.md; then
    err "$shared" 1 "not linked from any SKILL.md"
  fi
done

# --- 8: SKILL.md size limit ---
for skill_file in skills/*/SKILL.md; do
  size=$(wc -c <"$skill_file")
  if [ "$size" -gt 22000 ]; then
    err "$skill_file" 1 "SKILL.md is $size bytes (max 22000)"
  fi
done

# --- 9: checks run in subagents through the shared rule ---
for name in checkers review test security; do
  if ! grep -qF '_shared/checks.md' "skills/$name/SKILL.md"; then
    err "skills/$name/SKILL.md" 1 "does not link _shared/checks.md"
  fi
done
for name in review test security; do
  while IFS= read -r hit; do
    [ -n "$hit" ] || continue
    err "skills/$name/SKILL.md" "${hit%%:*}" "check run in the foreground (use _shared/checks.md)"
  done < <(grep -nF 'in the foreground' "skills/$name/SKILL.md" || true)
done

# --- 10: scan cache and Headroom out of the implement core ---
for name in planning biz-analysis; do
  if ! grep -qF '_shared/scan-cache.md' "skills/$name/SKILL.md"; then
    err "skills/$name/SKILL.md" 1 "does not link _shared/scan-cache.md"
  fi
done
while IFS= read -r hit; do
  [ -n "$hit" ] || continue
  err "skills/implement/SKILL.md" "${hit%%:*}" "Headroom call or layout belongs in references/headroom.md"
done < <(grep -nE 'ToolSearch|headroom_compress|headroom_retrieve|Without Headroom|select:mcp__headroom' skills/implement/SKILL.md || true)

# --- 11: one severity scale (High / Medium / Nice to have) in the audits ---
for file in skills/review/SKILL.md skills/_shared/audit-rounds.md; do
  while IFS= read -r hit; do
    [ -n "$hit" ] || continue
    err "$file" "${hit%%:*}" "old severity label (use High / Medium / Nice to have)"
  done < <(grep -nE '^### (Important|Minor|Cosmetic)|\*\*(Important|Minor|Cosmetic)' "$file" || true)
done

# --- 12: commit-pr works without a PR ---
if ! grep -qF -e '--no-pr' skills/commit-pr/SKILL.md; then
  err "skills/commit-pr/SKILL.md" 1 "does not mention --no-pr"
fi

# --- 13: the meta skills in .claude/skills/ stay trackable ---
while IFS= read -r hit; do
  [ -n "$hit" ] || continue
  err ".gitignore" "${hit%%:*}" ".claude/ line hides .claude/skills/ (use .claude/* plus !.claude/skills/)"
done < <(grep -nE '^/?\.claude/?[[:space:]]*$' .gitignore || true)
if ! grep -qxF '!.claude/skills/' .gitignore; then
  err ".gitignore" 1 "does not un-ignore .claude/skills/ (add !.claude/skills/)"
fi

if [ "$fail" -eq 0 ]; then
  echo "lint-skills: ok"
fi
exit "$fail"
