# Caveman

## Purpose

Makes Claude answer in a very short style: no filler, no pleasantries, technical content intact. The upstream project reports about 71% fewer output tokens. Code, commits and security warnings are written normally.

## Requirements

- Claude Code.

## Install

```bash
claude plugin marketplace add JuliusBrussee/caveman && claude plugin install caveman@caveman
```

## Connect to Claude

Nothing more to do. The plugin adds hooks that activate it at the start of every session. Switch the level with `/caveman lite`, `/caveman full` or `/caveman ultra`. Say "stop caveman" or "normal mode" to turn it off.

Other commands: `/caveman-commit`, `/caveman-review`, `/caveman-help`, `/caveman-stats`, `/caveman:compress <file>`.

Caveman answers are for chat only. The `ai-flow` skills write their files (`analysis.md`, `plan.md`, reports) in normal language.

## Verify

Start a new session and ask any question. The answer should come back as short fragments. `/caveman-help` prints the command card.

## Uninstall

```bash
claude plugin uninstall caveman@caveman
claude plugin marketplace remove caveman
```

## Source

https://github.com/JuliusBrussee/caveman
