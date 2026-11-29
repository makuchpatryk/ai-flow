# Workflow: one task cycle

Source: [IDEA.md](IDEA.md) (Polish notes). Skill and stage names are provisional; some skills do not exist yet. Diagrams use mermaid (GitHub renders them).

Every new item starts with business analysis. Mocks and the adv test are optional. Review can send work back to implementation.

```mermaid
flowchart TD
    A["1. Business analysis<br/>skill: biz-analysis"] -->|biz spec| B{"Mocks needed?"}
    B -->|yes| C["2. Design / mocks<br/>e.g. Claude Design"]
    B -->|no| D
    C -->|"mocks in tasks/NN/design/"| D["3. Technical analysis<br/>skill: planning"]
    D -->|tech spec| E["4. Implementation<br/>skill: implementation"]
    E -->|code + log in spec| F["5. Review<br/>skill: review"]
    F -->|comments| E
    F -->|accepted| G{"Adv test needed?"}
    G -->|yes| H["6. Adv test<br/>skill: test"]
    G -->|no| I
    H -->|failures| E
    H -->|ok| I["Commits and PR<br/>per git-rules.md"]

    classDef optional stroke-dasharray: 5 5
    class C,H optional
```

Legend: dashed line = optional stage. Only the plugin skills `init` and `docs` exist for now.

## Question rule

At every stage Claude asks with `AskUserQuestion`, one question per call, until nothing is unclear.

See also: [setup](SETUP.md), [artifacts](ARTIFACTS.md).
