# Workflow: cykl pracy nad jedną rzeczą

Źródło: [IDEA.md](IDEA.md). Nazwy skilli i etapów są robocze, część skilli jeszcze nie istnieje. Diagramy w mermaid (GitHub renderuje je sam).

Każda nowa rzecz zaczyna się od analizy biznesowej. Mocki i test są opcjonalne. Review może cofnąć do implementacji.

```mermaid
flowchart TD
    A["1. Analiza biznesowa<br/>skill: biz-analysis"] -->|spec biz| B{"Potrzebne mocki?"}
    B -->|tak| C["2. Design / mocki<br/>np. Claude Design"]
    B -->|nie| D
    C -->|"mocki w tasks/NN/design/"| D["3. Analiza techniczna<br/>skill: planning"]
    D -->|spec tech| E["4. Implementacja<br/>skill: implementation"]
    E -->|kod + log w specu| F["5. Review<br/>skill: review"]
    F -->|uwagi| E
    F -->|akceptacja| G{"Potrzebny test adv?"}
    G -->|tak| H["6. Test adv<br/>skill: test"]
    G -->|nie| I
    H -->|błędy| E
    H -->|ok| I["Commity i PR<br/>wg git-rules.md"]

    classDef optional stroke-dasharray: 5 5
    class C,H optional
```

Legenda: linia przerywana = etap opcjonalny. Istnieją na razie tylko skille `init`, `docs`, `planning` i `implementation`.

## Zasada pytań

Na każdym etapie Claude pyta narzędziem `AskUserQuestion`, po jednym pytaniu na wywołanie, aż nic nie jest niejasne.

Zobacz też: [przygotowanie projektu](SETUP.md), [gdzie co ląduje](ARTIFACTS.md).
