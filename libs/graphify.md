# Graphify

## Purpose

Turns a folder of code, docs, papers or images into a knowledge graph with communities, central nodes, an interactive HTML view, a JSON graph and a plain-language `GRAPH_REPORT.md`. Claude can then answer questions about the project from the graph (`/graphify query "<question>"`) instead of reading every file.

## Requirements

- Python 3.10 or newer.
- `uv` (or `pip`).
- Claude Code.
- Checked with `graphifyy` 0.9.100. The package name has two `y`.

## Install

```bash
uv tool install graphifyy
```

With pip: `pip install graphifyy`.

## Connect to Claude

Copy the skill into Claude Code's config:

```bash
graphify install --platform claude
```

This gives you the `/graphify` command. To let agents query the graph through MCP, run `/graphify <path> --mcp` (the package also ships `graphify-mcp`).

Build a graph of the current project from Claude Code:

```text
/graphify
```

Output goes to `graphify-out/` in the project. Add it to `.gitignore` if you do not want to commit it.

## Verify

```bash
graphify --help
```

In Claude Code, `/graphify` should appear in the skill list. After a run, `graphify-out/GRAPH_REPORT.md` exists.

## Uninstall

```bash
graphify uninstall            # add --purge to also delete graphify-out/
uv tool uninstall graphifyy
```

## Source

- Homepage: https://graphify.com
- Docs: https://docs.graphify.com
- Repository: https://github.com/Graphify-Labs/graphify
