# Headroom

## Purpose

Compresses tool outputs, logs, JSON and chat history before each model call, so the same answers cost fewer input tokens. Runs as a local proxy and as an MCP server. The `implement` skill reads its stats to print a report at the end of a run: requests, tokens sent (estimated), tokens saved by compression and from cache, cost with and without Headroom, and the savings by kind (compression, cache), for that run only. When the tool is not connected, `implement` skips Headroom without a call, a question or a log row.

## Requirements

- Python 3.10 or newer (checked with 3.12).
- Claude Code.
- Checked with `headroom-ai` 0.45.0.

## Install

Use a separate virtual environment:

```bash
python3 -m venv ~/.venvs/headroom
~/.venvs/headroom/bin/pip install headroom-ai
```

## Connect to Claude

Register the MCP server in Claude Code:

```bash
~/.venvs/headroom/bin/headroom mcp install --agent claude
```

This adds a `headroom` server that runs `headroom mcp serve`. It gives Claude the tools `headroom_compress`, `headroom_retrieve` and `headroom_stats` (shown as `mcp__headroom__...`).

For automatic compression of all traffic, also start the proxy and point Claude Code at it:

```bash
~/.venvs/headroom/bin/headroom proxy                      # terminal 1
ANTHROPIC_BASE_URL=http://127.0.0.1:8787 claude           # terminal 2
```

The MCP server alone compresses only on demand. The proxy is optional.

## Verify

```bash
~/.venvs/headroom/bin/headroom mcp status
```

`Claude Code: Configured` means the registration worked. In Claude Code, `/mcp` lists `headroom` as connected.

## Uninstall

```bash
~/.venvs/headroom/bin/headroom mcp uninstall --agent claude
rm -r ~/.venvs/headroom
```

## Source

- Docs: https://docs.headroomlabs.ai/docs
- Repository: https://github.com/headroomlabs-ai/headroom
