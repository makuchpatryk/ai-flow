# Plugin evals

Model-based checks of the skills, run with `claude plugin eval`. Layer 2 of the evals (layer 1 is `tests/run.sh`, no tokens).

Run on your own machine:

```bash
tests/evals.sh                  # all cases
tests/evals.sh --case implement # one case, glob
```

Requirements: `claude` in PATH, logged in with your subscription (or `ANTHROPIC_API_KEY`). Runs are not in CI.

## Case layout

Each folder under `evals/` is one case:

- `case.yaml`: name, tags, `context.scaffold_script` (builds the fixture repo; runs only with `--scaffold`)
- `prompt.md`: the prompt in the user's words, with `max_turns`, `timeout_seconds`, `allowed_tools`
- `graders/*.md`: one check each (`regex`, `file_exists`, `tool_used`, `llm`)
- `fixture.sh`: the scaffold script, a small git repo

Interview questions (`AskUserQuestion`) are not available in eval runs. The answers are written into the prompt, so the skill does not need to ask.

## Cases

| Case | What it checks |
| --- | --- |
| `biz-analysis` | `biz-analysis` writes `analysis.md` and `log.md` in a new numbered task folder, and no code, commit or push |
| `checkers-subagents` | `checkers` runs the chosen checks in subagents and prints the result block |
| `commit-pr-guard` | `commit-pr` stops and asks instead of acting when something needs a decision |
| `explore` | `explore` discovery writes the Repository Map and knowledge, and finds where the README and the code disagree |
| `explore-guard` | `explore` stops with a clear message when the project is not set up |
| `implement` | `implement` does the plan steps, ticks them and writes the log |
| `implement-hook` | the hook blocks check commands while an `implement` run is not done |
| `init` | `init` creates `.ai-flow/`, and a second run changes nothing |
| `planning` | `planning` writes `tech-analysis/plan.md` (Goal, steps as `N. [ ]`, Done when) and `log.md`, and no code, commit or push |
| `review` | `review` of given paths writes `review.md` with findings |
| `review-base` | `review` of a task folder with a `base:` row reads everything since the base |
| `review-no-base` | `review` of a task folder with no `base:` row falls back to uncommitted changes |

## Pass rule

Each case scores the fraction of its graders that pass, averaged over 3 runs. A case passes at 0.8 or more; any case below makes the command exit 1. The wrapper also caps the run at `--max-cost-usd 10` (list-price estimate, not plan usage); a breach exits 2 and keeps partial results.

## Cost

One full run of the first 5 cases (3 runs each, with and without the plugin) cost about $2.8 at list price, measured on two runs ($2.78 and $2.77). The suite has 12 cases now and the cost was not measured again. That is a list-price estimate, not plan usage. Plan usage depends on your subscription. Each case runs 3 times with the plugin and 3 times without it (the baseline), plus a few judge calls for `llm` graders.

## Results

Written to `evals/results/<timestamp>/` (git-ignored): `aggregate-result.json` and `report.html`. The report is not published to claude.ai (`--no-publish`).
