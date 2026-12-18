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

## Pass rule

Each case scores the fraction of its graders that pass, averaged over 3 runs. A case passes at 0.8 or more; any case below makes the command exit 1. The wrapper also caps the run at `--max-cost-usd 10` (list-price estimate, not plan usage); a breach exits 2 and keeps partial results.

## Cost

One full run (5 cases, 3 runs each, with and without the plugin) cost about $2.8 at list price, measured on two runs ($2.78 and $2.77). That is a list-price estimate, not plan usage. Plan usage depends on your subscription. Each case runs 3 times with the plugin and 3 times without it (the baseline), plus a few judge calls for `llm` graders.

## Results

Written to `evals/results/<timestamp>/` (git-ignored): `aggregate-result.json` and `report.html`. The report is not published to claude.ai (`--no-publish`).
