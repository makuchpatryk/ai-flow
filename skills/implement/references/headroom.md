# Headroom baseline and report

Read only when the tool `mcp__headroom__headroom_stats` is on the list of tools you have, loaded or deferred. It is not on the list: do nothing about Headroom in this run. No `ToolSearch`, no `headroom: unavailable` note, no question at the end, no `Decision: headroom` row and no Headroom line in the summary. The baseline is taken after the start questions, the report at "Finish" in [SKILL.md](../SKILL.md).

## Headroom baseline

Right after the start questions, before the first edit:

1. Load the tool with `ToolSearch`, query `select:mcp__headroom__headroom_stats`, and call `mcp__headroom__headroom_stats`.
2. Keep every number the tool prints in your notes: API requests, compressed and uncompressed requests, tokens removed, average compression, cost without Headroom, cost with Headroom, compression savings, cache savings and cache-read tokens. A field the tool does not print is `n/a`.
3. If the call errors, note `headroom: unavailable (<reason>)` and go on. Never block the work on it.

A fresh baseline is taken on every run, resume included: the report covers this run only.

Then write the lock file (see "Checks are blocked until implement is done") and start the step loop.

## Report (Finish, step 3)

Only when the baseline was taken; if the baseline failed print `Headroom: unavailable (<reason>)` and ask nothing. Otherwise ask one `AskUserQuestion`: **Show Headroom savings (Recommended)** / **Skip**, and log the plain row `Decision: headroom: <answer>`. On **Skip** call nothing and print no report. On **Show** call `mcp__headroom__headroom_stats` again and print the difference to the baseline, this run only, in this layout:

   ```text
   Headroom (this run)
                          Without Headroom   With Headroom   Saved
     Tokens (estimated)   ~<n>               ~<n>            ~<n>
     Cost (estimated)     $<n>               $<n>            $<n>

     Saved in total: ~<n> tokens, $<n>
       compression  <n> tokens removed (avg <p>%), $<c>
       cache        <n> cache-read tokens, $<k>
     Requests: <n> (<n> compressed, <n> not compressed)
   ```

   Every number is the difference between the end call and the baseline: this run only.

   - **Tokens (estimated).** `Without` = `removed / (avg / 100)`, the tokens that would have been sent; `Saved` = tokens removed by compression + cache-read tokens; `With` = `Without − Saved`. Rounded, with the formula named in one line under the block. When `Tokens removed`, `Avg compression` or the cache-read tokens are missing, the whole `Tokens` row is `n/a`.
   - **Cost (estimated).** `With` = the tool's `With Headroom`; `Saved` = compression savings + cache savings; `Without` = `With + Saved`. Do not print the tool's own `Without Headroom`: it leaves the cache effect out, so it is not what the run would have cost. A missing field makes the whole `Cost` row `n/a`.
   - **Saved in total** is one line with both kinds of saving together, in tokens and in dollars (`n/a` where the row is `n/a`). The two lines under it split it into compression and cache.
   - A field that is `n/a` in the baseline or in the end call is printed as `n/a`. A negative difference is printed as it is. These sums and the token formula are the only numbers the skill derives.
   - If the second call fails: `Headroom: unavailable (<reason>)`. This is a report only: never call `headroom_compress` or `headroom_retrieve` for it. Add the plain row `headroom` to the log with the same numbers on one line.
