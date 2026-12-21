---
max_turns: 60
timeout_seconds: 900
allowed_tools: [Skill, Read, Glob, Grep, Write, Agent]
---

Run /ai-flow:biz-analysis with this description: "Staff want to see only unpaid orders on the orders screen."

Answers to the questions, so you do not need to ask them: depth Light; new task folder `.ai-flow/tasks/01-unpaid-filter/` (the recommended name); the app scan summary is confirmed. Problem: staff scroll through all orders to find the unpaid ones before calling customers; today there is no filter. Scope: a filter on the orders screen that shows only unpaid orders, off by default; out of scope: filtering by date, customer or amount. Edge case: no unpaid orders shows an empty list with a short message. Trade-off: a simple on/off filter over a full search, because staff only need unpaid orders. Risk and assumption: none beyond that the orders list stays small. No second model (skip it); write the analysis now.

Write only the task folder files (`biz-analysis/analysis.md` and `biz-analysis/log.md`). Do not change any code, do not commit and do not push. Do not start planning.
