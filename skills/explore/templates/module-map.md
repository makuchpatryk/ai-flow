# Module map (template)

Optional structure, not a rigid format. One section per module in `.ai-flow/explore/architecture/modules.md`. Every finding has source path, symbol, status (`confirmed`, `inference`, `unknown`) and the commit verified at.

```markdown
## <module name>

Path: `<path>` · Verified at: <short hash> · Status: confirmed | inference

**Responsibility:** <one or two sentences>

**Public interface**
- `<symbol>` - `<path>:<line>` - <role>

**Main classes and functions**
- `<symbol>` - `<path>:<line>` - <role>

**Internal dependencies:** <modules of this repo>
**External dependencies:** <packages, services>

**Related tests:** `<test path>` - <what it appears to cover> (inference | confirmed)

**Relevant configuration:** <env names, flags, config keys; never values>

**Unknown:** <what could not be established>
```
