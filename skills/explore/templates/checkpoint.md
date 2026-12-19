# Checkpoint (template)

Optional structure, not a rigid format. The Session State of one conversation, saved at the end of each stage as `.ai-flow/internal-state/explore/session-checkpoint.yaml` (personal, git-ignored). It holds navigation and the active quiz or test, never Repository Knowledge and never learning progress.

```yaml
id: cp-007
saved_at: 2026-12-19T14:05:00
language: pl                  # working language; the user's, changed on request
repo:
  branch: main
  commit: <short hash>
current:
  topic: billing-flow
  stage: explain
  mode: trace-flow            # guided-learning | trace-flow | deep-dive | change-impact | debugging
  depth: detailed             # overview | detailed | deep
  related: src/billing/invoice.ts#createInvoice
stack:                        # navigation stack, oldest first
  - stage: explain
    topic: architecture
    mode: guided-learning
    depth: overview
    related: ""
    previous_checkpoint: cp-004
quiz: null                    # active quiz: { topic, question_no, score }, separate from the stack
open_test: null               # active open test: { topic, task_type, waiting_for_answer }
last_checkpoint: cp-006
```

Navigation entry fields: `stage`, `topic`, `mode`, `depth`, `related` (module or function), `previous_checkpoint`.

Learning Progress lives in `progress.yaml` next to it, for example:

```yaml
topics:
  architecture: { status: done, depth: detailed }
  billing-flow: { status: current, depth: detailed }
quiz_scores:
  architecture: { asked: 4, correct: 3 }
weak_areas: [error-handling]
checkpoints: [cp-004, cp-006]
```
