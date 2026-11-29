# Workflow: przygotowanie projektu

Źródło: [IDEA.md](IDEA.md). Nazwy skilli i etapów są robocze, część skilli jeszcze nie istnieje. Diagramy w mermaid (GitHub renderuje je sam).

Jednorazowo na starcie: `init` tworzy szkielet. Dokumenty tworzy skill `docs` przez wywiad, w dwóch turach: zasady pracy przed MVP, decyzje o kształcie systemu po MVP.

```mermaid
flowchart LR
    I["/ai-workflow:init<br/>szkielet .ai-flow/"] --> P

    subgraph P["Przed MVP"]
        direction TB
        P1["/ai-workflow:docs code-quality"]
        P2["/ai-workflow:docs git-rules"]
    end

    P --> M(["MVP<br/>cykl pracy z FLOW_CYCLE.md"])
    M --> S

    subgraph S["Po MVP"]
        direction TB
        S1["/ai-workflow:docs architecture"]
        S2["/ai-workflow:docs deploy"]
    end
```

Dlaczego tak: code-quality i git-rules kierują każdym krokiem od pierwszego commita. Architektura i deploy mają sens dopiero, gdy jest co opisać.

Zobacz też: [cykl pracy](FLOW_CYCLE.md), [gdzie co ląduje](ARTIFACTS.md).
