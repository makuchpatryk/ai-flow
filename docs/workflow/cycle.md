# Work cycle

Every new item starts with business analysis. Mocks, the adv test and security are optional. Review, tests and security can send work back to implementation.

```mermaid
flowchart TD
    A["1. Business analysis<br/>skill: biz-analysis"] -->|biz spec| B{"Mocks needed?"}
    B -->|yes| C["2. Design / mocks<br/>e.g. Claude Design"]
    B -->|no| D
    C -->|"mocks in tasks/NN/design/"| D["3. Technical analysis<br/>skill: planning"]
    D -->|tech spec| E["4. Implementation<br/>skill: implementation"]
    E -->|code + implementation/log.md| F["5. Review<br/>skill: review"]
    F -->|comments| E
    F -->|accepted| G{"Adv test needed?"}
    G -->|yes| H["6. Adv test<br/>skill: test"]
    G -->|no| S{"Security needed?"}
    H -->|failures| E
    H -->|ok| S
    S -->|yes| SE["7. Security<br/>skill: security"]
    S -->|no| I
    SE -->|findings| E
    SE -->|ok| I["8. Commits and PR<br/>skill: commit-pr"]

    classDef optional stroke-dasharray: 5 5
    class C,H,SE optional
```

Legend: dashed border = optional stage. Plugin skills that exist for now: `init`, `docs`, `biz-analysis`, `planning`, `implementation`, `review`, `security`, `commit-pr`.

## Question rule

At every stage Claude asks with `AskUserQuestion`, one question per call, until nothing is unclear.

See also: [setup](setup.md), [files](files.md), [skills](skills.md).
