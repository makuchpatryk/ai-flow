# AI Workflow Framework

Nov 28, 2026 · @Patryk Makuch

> **Status: notatka, nie gotowy plan.** To dokument inspiracji dla mnie. Pomysły, kolejność i nazwy są robocze i mogą się zmienić. Zanim coś powstanie, trzeba to przepisać w spec.

Framework AI workflow zapisany w repo, który zbiera całe moje doświadczenie i daje się zainstalować w projekcie.

## Skille i workflow

Każda nowa rzecz zaczyna się od analizy biznesowej. Framework ma pokazywać ten flow jako wykres.

| Skill / etap | Co się dzieje | Wynik |
| --- | --- | --- |
| 1. Analiza biznesowa | Start każdej nowej rzeczy | Spec biz |
| 2. Planning | Dopasowanie do istniejącego PRD | Spec tech |
| 3. Implementation | Realizacja speca krok po kroku | Kod |
| 4. Test i lint (po potwierdzeniu) | Sprawdzenie działania i jakości | Wyniki |
| 5. Review | Weryfikacja zmian | Uwagi lub akceptacja |
| 6. Security (w razie potrzeby) | Sprawdzenie bezpieczeństwa | Raport |
| 7. Commity i PR | Zapisanie zmian | Otwarty PR |

&#91;embedded content: flow pracy w frameworku\]

## Jak z tym pracować

Każdy etap prowadzi do następnego, a wszystko trafia do speca razem z logiem zdarzeń.

**Zasada pytań:** Claude pyta narzędziem `AskUserQuestion`, zawsze po jednym pytaniu. Nie łączy kilku pytań w jedno wywołanie.

### 1. Analiza biznesowa

1. Claude zadaje pytania biznesowe, jedno za drugim.
2. Zapisuje spec biz w `.ai-flow/docs/specs/biz/`.
3. Na koniec daje gotowy snippet do uruchomienia planowania technicznego.

### 2. Planowanie techniczne

1. Claude czyta spec biz i istniejące PRD.
2. Pyta o podejście techniczne, po jednym pytaniu, aż wszystko będzie jasne.
3. Subagent na innym modelu weryfikuje plan.
4. W razie potrzeby Claude zadaje dodatkowe pytania.
5. Zapisuje spec tech w `.ai-flow/docs/specs/tech/`.

### 3. Implementacja

1. Na starcie pytanie: worktree, dedykowany branch bez worktree czy bieżący branch?
2. Po każdym kroku Claude się zatrzymuje, krótko podsumowuje i pyta, czy iść dalej.
3. Postęp i zdarzenia zapisuje w specu.

### 4. Weryfikacja i PR

1. Pytanie, czy uruchomić testy, lint i inne sprawdzenia.
2. Review.
3. Security w razie potrzeby.
4. Commity i otwarcie PR zgodnie z `.ai-flow/docs/git-rules.md` projektu.

### Log zdarzeń w specu

| Data i godzina | Etap | Zdarzenie lub decyzja | Wynik |
| --- | --- | --- | --- |
|  |  |  |  |

## Dokumentacja projektu

Cała dokumentacja projektu leży w `.ai-flow/docs/`. Skill `docs` tworzy ją przez wywiad. Nazwy plików poniżej są propozycją.

```text
.ai-flow/
├── INDEX.md
├── features/
└── docs/
    ├── architecture.md
    ├── code-quality.md
    ├── deploy.md
    ├── git-rules.md
    ├── design/
    └── specs/
        ├── biz/
        └── tech/
```

`INDEX.md` linkuje do wszystkiego pod `.ai-flow/`, a `features/` trzyma wszystkie zadania projektu po kolei. Szkielet tworzy skill `init`.

`git-rules.md` zawiera zasady gita: commity, pull requesty, worktree i branche. Tryb `git-rules` skilla `docs` tworzy go z odpowiedzi użytkownika. `CLAUDE.md` projektu trzyma tylko odnośnik do `.ai-flow/INDEX.md`.

## Instalacja i komendy

Framework to paczka instalacyjna w formie pluginu do Claude Code. Zawiera też opis, jak przygotować projekt na podstawie repo.

```text
ai-workflow/
├── .claude-plugin/
│   ├── plugin.json
│   └── marketplace.json
├── skills/
│   ├── init/
│   ├── docs/
│   ├── biz-analysis/
│   ├── planning/
│   ├── implementation/
│   ├── review/
│   ├── test/
│   └── security/
└── libs/
```

1. Dodaj repo przez `/plugin marketplace add`.
2. Zainstaluj plugin przez `/plugin install`.
3. Uruchom `/ai-workflow:init`, który utworzy w projekcie szkielet `.ai-flow/` z `INDEX.md` i doda odnośnik w `CLAUDE.md`, a potem `/ai-workflow:docs`, który przez wywiad utworzy `.ai-flow/docs/`, w tym `git-rules.md`.

MCP nie jest potrzebne na start. Przyda się do łączenia z zewnętrznymi systemami, np. Jirą. Dokumentacja: [pluginy Claude Code](https://code.claude.com/docs/en/plugins/overview).

## Folder libs

`../libs` w root repo zawiera instrukcje, jak podłączyć przydatne narzędzia.

| Plik | Do czego służy narzędzie |
| --- | --- |
| `README.md` | Lista narzędzi |
| `headroom.md` | Kompresja kontekstu |
| `jev-router.md` | Kierowanie zadań do najtańszego wystarczającego modelu |
| `caveman.md` | Zwięzłe odpowiedzi, mniej tokenów |
| `graphify.md` | Mapowanie projektu jako graf wiedzy |

Każda instrukcja ma ten sam układ: przeznaczenie, wymagania, instalacja, podłączenie do Claude, weryfikacja, odinstalowanie i link do źródła.
