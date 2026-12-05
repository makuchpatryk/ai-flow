# Jev router

## Purpose

Chooses the model for each new prompt. TypeSafe's Jev model classifies the prompt, and a local proxy sends it to the cheapest Claude tier that can handle it: Haiku (fast), Sonnet (balanced), Opus (strong). Tool-call follow-ups inside one turn stay on the same model. Cost is about $0.00002 per routing decision.

## Requirements

- Claude Code with a normal subscription login (no Anthropic API key needed).
- Node 22.
- An OpenRouter API key.
- Checked with Claude Code 2.1.283.

**Privacy:** the first 4,000 characters of each new prompt are sent to OpenRouter and TypeSafe for the routing decision. Do not use it on code you may not share.

## Install

```bash
git clone https://github.com/luxint66/jev-claude-openrouter ~/jev-claude-openrouter
echo 'OPENROUTER_API_KEY=<your key>' > ~/.jev-router.env && chmod 600 ~/.jev-router.env
```

Add an alias to your shell rc file:

```bash
alias jc='node ~/jev-claude-openrouter/jev-claude.js'
```

## Connect to Claude

Start Claude Code with `jc` instead of `claude`. All normal arguments work. Plain `claude` stays untouched. The launcher passes its settings with `--settings`, so `~/.claude/settings.json` is not edited.

Picking a model yourself with `/model` turns routing off for those requests.

Optional environment variables:

| Variable | Effect |
| --- | --- |
| `JEV_ALLOW_FABLE=1` | Adds the Fable tier. Off by default because it bills extra usage |
| `JEV_DEBUG=1` | Logs request details and the model that actually answered |
| `JEV_PROXY_PORT` | Fixed proxy port (default: a random free port) |

## Verify

Claude Code shows the model as "Jev Router". To see the routed model:

```bash
JEV_DEBUG=1 jc                                  # terminal 1
grep -E '\->|served by' /tmp/jev.log            # terminal 2
```

Without `OPENROUTER_API_KEY`, `jc` starts plain Claude Code.

## Uninstall

Remove the alias, then:

```bash
rm -r ~/jev-claude-openrouter ~/.jev-router.env
```

## Source

https://github.com/luxint66/jev-claude-openrouter

It relies on undocumented Claude Code behavior, so a Claude Code update can break it. Routing fails open: on a Jev error or timeout it keeps the previous model.
