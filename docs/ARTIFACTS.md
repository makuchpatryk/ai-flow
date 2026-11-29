# Workflow: gdzie co ląduje

Źródło: [IDEA.md](IDEA.md). Nazwy skilli i etapów są robocze, część skilli jeszcze nie istnieje. Diagramy w mermaid (GitHub renderuje je sam).

Wszystko z pracy nad zadaniem trafia do `.ai-flow/tasks/`. Każde zadanie ma własny, ponumerowany folder. W nim każdy etap ma swój folder z plikiem głównym i `log.md`, gdzie trzymane są logi tego etapu.

## Struktura

```text
.ai-flow/
├── INDEX.md                 # spis wszystkiego pod .ai-flow/
├── docs/                    # dokumenty projektu: architecture, code-quality, deploy, git-rules
└── tasks/
    ├── 01-<nazwa-zadania>/
    │   ├── biz-analysis/
    │   │   ├── analysis.md  # analiza biznesowa
    │   │   └── log.md
    │   ├── design/          # opcjonalny
    │   │   ├── ...          # mocki, np. z Claude Design
    │   │   └── log.md
    │   ├── tech-analysis/
    │   │   ├── plan.md      # analiza techniczna i kroki
    │   │   └── log.md
    │   ├── implementation/
    │   │   └── log.md       # postęp i zdarzenia; ptaszki kroków w tech-analysis/plan.md
    │   ├── review/
    │   │   ├── review.md    # uwagi lub akceptacja
    │   │   └── log.md
    │   └── tests/           # opcjonalny
    │       ├── tests.md     # wyniki testów i lintu
    │       └── log.md
    ├── 02-<nazwa-zadania>/
    │   └── ...              # ta sama struktura
    └── 03-<nazwa-zadania>/
        └── ...
```

Folder etapu powstaje, gdy etap się zaczyna. Pominięty etap opcjonalny nie zostawia folderu.

## Etap, folder i pliki

```mermaid
flowchart TB
    ROOT[".ai-flow/"] --> IDX["INDEX.md<br/>linkuje do wszystkiego pod .ai-flow/"]
    ROOT --> DOCS["docs/<br/>code-quality.md, architecture.md,<br/>deploy.md, git-rules.md"]
    ROOT --> TASKS["tasks/<br/>jeden folder na zadanie"]

    TASKS --> T1
    TASKS --> T2["02-nazwa-zadania/<br/>ta sama struktura co 01"]
    TASKS --> T3["03-nazwa-zadania/<br/>...i kolejne"]

    subgraph T1["01-nazwa-zadania/"]
        A["biz-analysis/<br/>analysis.md, log.md"]
        C["design/<br/>mocki, log.md"]
        D["tech-analysis/<br/>plan.md, log.md"]
        E["implementation/<br/>log.md"]
        F["review/<br/>review.md, log.md"]
        G["tests/<br/>tests.md, log.md"]
        A --> C --> D --> E --> F --> G
    end

    classDef optional stroke-dasharray: 5 5
    class C,G optional
```

Linia przerywana w węźle = etap opcjonalny. `INDEX.md` to spis całego `.ai-flow/`, w tym wszystkich zadań. Nowe zadanie dostaje kolejny numer i tę samą strukturę.

## Log

Każdy `log.md` ma ten sam układ tabeli:

| Data i godzina | Etap | Zdarzenie lub decyzja | Wynik |
| --- | --- | --- | --- |
|  |  |  |  |

Zobacz też: [cykl pracy](FLOW_CYCLE.md), [przygotowanie projektu](SETUP.md).
