# 15 — `implement`: Headroom report with tokens, cost and the kinds of savings

Source: skills/implement/SKILL.md (sections "Headroom baseline" and "Finish"), libs/headroom.md, docs/IDEA.md (stage "4. Implementacja"), docs/workflow/skills.md, README.md, specs/13 (history only, not edited; its `Checks` question at the end comes first)

## Goal
The Headroom report at the end of `implement` shows, for this run only, how many tokens were sent, what was paid and what was saved, in tokens and in dollars, split by kind of saving (compression and cache). Today it prints only requests, tokens saved and one estimated sum.

## Behavior
- **Order at the end.** Unchanged and confirmed: "Finish" asks which checks to run first (and runs them), then prints the summary, then asks the Headroom question (**Show Headroom savings (Recommended)** / **Skip**). The Headroom question is the last question of the run.
- **Baseline.** Taken as today before the first edit, now with every number the tool prints, not only four: API requests, compressed and uncompressed requests, tokens removed, average compression, cost without Headroom, cost with Headroom, compression savings, cache savings, cache-read tokens. Fields the tool does not print are `n/a`. The tool is `mcp__headroom__headroom_stats`; a missing tool or an error means `headroom: unavailable (<reason>)` and no report, as today.
- **Report (on Show).** The skill calls the tool again and prints the difference to the baseline (this run only), as numbers, in this layout:

  ```text
  Headroom (this run)
    Requests:            <n> (<n> compressed, <n> not compressed)
    Tokens sent:         ~<n> before, ~<n> after compression   (estimated)
    Tokens saved:        <n> by compression, <n> served from cache (cache-read)
    Paid:                $<with> with Headroom, $<without> without
    Saved:               $<total> = $<c> compression + $<k> cache
    Kinds of saving:
      compression  <n> tokens removed, avg <p>%, $<c>
      cache        <n> cache-read tokens, $<k>
  ```

  - **Tokens sent (estimated).** Only when the tool printed both `Tokens removed` and `Avg compression`: `before ≈ removed / (avg / 100)`, `after = before − removed`, both rounded and marked `(estimated)` with the formula named in one line under the block. Otherwise `n/a`. It is the only number the skill derives besides the dollar total.
  - **Dollar figures** are the tool's own (`Without`, `With`, compression savings, cache savings) as a difference to the baseline. The total saved = compression savings + cache savings (the one sum the skill computes). The label keeps the word `Estimated` where the number is the tool's estimate.
  - A field that is `n/a` in the baseline or in the end call is printed as `n/a`; a negative difference is printed as it is.
  - This is a report only: never call `headroom_compress` or `headroom_retrieve` for it.
- **Log.** The plain row `headroom` carries the same numbers on one line. `Decision: headroom: <answer>` as today.
- **Skip** prints nothing and calls nothing, as today.
- **Docs.** `docs/IDEA.md` (stage 4 point 6), `docs/workflow/skills.md` (`implement` paragraph) and `README.md` (the `implement` row) say that the report shows tokens sent, paid and saved, with the kinds of savings. `libs/headroom.md` says what the report shows.

## Steps
1. [x] `skills/implement/SKILL.md`, "Headroom baseline": keep every number the tool prints (list above) in the notes, `n/a` for missing fields; otherwise unchanged.
2. [x] `skills/implement/SKILL.md`, "Finish" step 3: replace the two-line report block with the layout above; add the rules for `Tokens sent (estimated)` (formula, `n/a` when a field is missing), the difference-to-baseline rule, the total saved sum and the `n/a` rule; keep Skip, the failure line and the "report only" rule; the `headroom` log row carries the same numbers.
3. [x] `skills/implement/SKILL.md`, intro and frontmatter description: the report is described as showing tokens, cost and kinds of savings.
4. [x] `docs/IDEA.md` (stage 4 point 6), `docs/workflow/skills.md`, `README.md`, `libs/headroom.md`: update the one sentence each about what the report shows.
5. [x] Check: `grep -n -i "headroom" skills/implement/SKILL.md docs README.md libs` shows the same field names in the skill and the docs; the question order in "Finish" is checks, summary, Headroom.

## Done when
- After a run with Headroom available and **Show**, the report prints requests, tokens sent (estimated, or `n/a`), tokens saved by compression and from cache, paid with and without Headroom, the total saved and both kinds of saving, all as the difference to the baseline taken at the start.
- The Headroom question is asked after the checks question and after the summary.
- With Headroom missing or erroring, nothing is asked and `Headroom: unavailable (<reason>)` is printed.
- **Skip** prints no report and calls no tool.
- The docs describe the same report.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-11 | spec | Decision: the Headroom question stays last, after the checks question and the summary | user: "oczywiście na koniec po pytaniu o testy"; matches spec 13 |
| 2026-12-11 | spec | Decision: the report shows tokens sent, paid and saved, in tokens and dollars, with the kinds of savings (compression, cache) | user: "ile wyszło tokenów, ile się zapłaciło i zaoszczędziło, w tokenach i liczbach, i rodzaje oszczędności" |
| 2026-12-11 | spec | Decision: total tokens sent is estimated from `Tokens removed` / `Avg compression`, marked estimated; `n/a` when a field is missing | user chose "Dodatkowo szacuj sumę wysłanych tokenów" (the tool prints no total of sent tokens) |
| 2026-12-11 | spec | Decision: the numbers are this run only (difference to the baseline); layout of the block chosen by planning | default chosen by planning; not asked |
| 2026-12-11 | spec | Issue: #38 https://github.com/makuchpatryk/ai-flow/issues/38 | PR closes it: `Closes #38` |
| 2026-12-11 | implementation | Decision: workspace: feature branch | same branch as specs 13 and 14: `feature/13-14-analysis-depth-and-commit-pr` |
| 2026-12-11 | implementation | Steps 1-5 done | skills/implement/SKILL.md, docs/IDEA.md, docs/workflow/skills.md, README.md, libs/headroom.md; "Finish" order checked: checks, summary, Headroom |
