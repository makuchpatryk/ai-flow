# AI Workflow Framework

Nov 28, 2026 · @Patryk Makuch

> **Status: notatka, nie gotowy plan.** To dokument inspiracji dla mnie. Pomysły, kolejność i nazwy są robocze i mogą się zmienić. Zanim coś powstanie, trzeba to przepisać w spec.

Framework AI workflow zapisany w repo, który zbiera całe moje doświadczenie i daje się zainstalować w projekcie.

## Skille i workflow

Każda nowa rzecz zaczyna się od analizy biznesowej. Schematy flow: [cykl pracy](workflow/cycle.md), [przygotowanie projektu](workflow/setup.md), [gdzie co ląduje](workflow/files.md), [skille i pliki](workflow/skills.md).

| Etap | Co się dzieje | Wynik |
| --- | --- | --- |
| 1. Analiza biznesowa | Start każdej nowej rzeczy | `biz-analysis/analysis.md` |
| 2. Mocki (opcjonalnie) | Wizualny projekt, np. w Claude Design | `design/` |
| 3. Analiza techniczna | Dopasowanie do istniejącego PRD; plan poprawek z raportów review/test/security | `tech-analysis/plan.md`, `tech-analysis/fix-*.md` |
| 4. Implementacja | Realizacja planu krok po kroku | Kod, `implement/log.md` |
| 5. Review | Weryfikacja zmian | `review/review.md` |
| 6. Test (opcjonalnie) | Audyt testów: braki, słabe testy, miejsca na integration i e2e | `tests/tests.md` |
| 7. Security (w razie potrzeby) | Sprawdzenie bezpieczeństwa | `security/security.md` |
| 8. Commity i PR | Zapisanie zmian, skill `commit-pr` | Otwarty PR, `commit-pr/log.md` |

### Skille pomocnicze

Poza etapami istnieją skille pomocnicze, bez numeru, folderu zadania i `log.md`.

- `checkers` (`/ai-flow:checkers [folder zadania] [--checks tests,lint,types]`): z folderem zadania pracuje w jego workspace (w worktree też) i wypisuje `workspace: <ścieżka>`; pyta, które checki uruchomić (Tests, Lint, Types, brak jest poprawny; `--checks` albo checki wskazane tekstem zastępują pytanie). Komendy bierze z `.ai-flow/docs/code-quality.md` i repo, nigdy ich nie wymyśla. Każdy check leci w osobnym subagencie w tle na modelu haiku (ta sama reguła `skills/_shared/checks.md` obsługuje `review`, `test` i `security`), testy dzielą się dalej tylko gdy konfiguracja projektu pokazuje osobne suity. Wynik to krótkie podsumowanie na check (pass albo błędy z `file:line`). Skill niczego nie naprawia, nie zmienia kodu i nie zapisuje plików. Odpala się po `implement`; w trakcie `implement` hook go blokuje.
- `docs` (`/ai-flow:docs [zakres]`): sprawdza zmiany z `.ai-flow/docs/` (architecture, code-quality, deploy, a dla commitów git-rules). Domyślny zakres to niezacommitowane zmiany; można podać folder zadania (niezacommitowane zmiany w jego workspace), ścieżkę lub glob, zakres commitów, commit albo branch. Zakres jest pokazany raz przed sprawdzeniem, bez pytania. Wynik to lista niezgodności z `file:line`, doc i złamaną regułą oraz krótkim powodem, plus lista `Unsure` dla niejasnych przypadków (po ustaleniu zakresu skill o nic nie pyta). Brak docs jest nazwany z `/ai-flow:docs-init <tryb>`, nigdy zgadywany. Skill niczego nie naprawia, nie zmienia kodu ani docs i nie zapisuje plików.
- `help` (`/ai-flow:help [skill | flow | files]`): bez argumentu wypisuje wszystko, czyli flow z pętlą poprawek, listę skilli z komendą i jednym zdaniem oraz drzewo `.ai-flow/` z informacją, który skill co zapisuje. Argument zawęża wynik: nazwa skilla daje jego kartę (co robi, argumenty, kiedy go uruchomić, o co pyta, co czyta, gdzie zapisuje pliki, co dalej), `flow` sam przebieg, `files` samo drzewo plików; nieznany argument daje `unknown: <arg>` i listę poprawnych. Treść czyta w czasie działania z `SKILL.md`, README i `docs/workflow/`, więc nowy skill pojawia się bez edycji `help`. Działa też bez `.ai-flow/`, nic nie zapisuje, nie zmienia kodu i o nic nie pyta.
- `explore` (`/ai-flow:explore [intencja | temat | ścieżka | link]`): nauka i analiza istniejącego repo jako interaktywny mentor techniczny. Odkrywa repo (inwentaryzacja, dokumentacja porównana z kodem, architektura, przepływy), buduje Repository Map, prowadzi analizy (architektura, moduły, zależności, trace flow, baza danych z `erDiagram`, API, frontend, backend, security, testy, wpływ zmiany, debugowanie) z diagramami Mermaid, uczy w trzech głębokościach (Overview, Detailed, Deep Dive), robi quiz po jednym pytaniu i test otwarty, a nawigację (Next, Back, Jump, Resume, Explore deeper) trzyma na stosie. Wymaga `.ai-flow/` (bez niego odsyła do `/ai-flow:init`); link GitHub/GitLab prowadzi do klonu tylko za zgodą. Język odpowiedzi to język użytkownika, bez pytania. Wiedza o repo (ze ścieżką pliku, symbolem, statusem `confirmed` / `inference` / `unknown` i commitem weryfikacji) leży w `.ai-flow/explore/`, a postęp nauki, historia i checkpoint sesji w `.ai-flow/internal-state/explore/` (git-ignored). Po zmianach w repo oznacza nieaktualne tylko zmienione obszary i czyta je ponownie. Do przyspieszenia pracy używa równoległych subagentów `Explore` (tylko odczyt); pytania, quiz, ocena i zapis zostają w głównym wątku. Pisze tylko do tych dwóch katalogów (plus jedna linia w `INDEX.md`), resztę repo czyta wyłącznie do odczytu i nie uruchamia skryptów z repo. Analiza wpływu i debugowanie niczego nie naprawiają, tylko odsyłają do `planning`.

## Jak z tym pracować

Każdy etap prowadzi do następnego. Pętla zwrotna idzie przez planowanie: review, test i security mówią, **co** ma być prawdą po poprawce, `planning` ustala, **jak** to zrobić, a `implement` tylko wykonuje plan. Mała poprawka omija planowanie: `/ai-flow:implement <folder zadania> "<opis>"` dopisuje jeden krok do istniejącego zadania. Wszystko trafia do folderu zadania `.ai-flow/tasks/NN-nazwa-zadania/`, a każdy etap ma w nim własny folder z plikiem głównym i `log.md`. Układ: [workflow/files.md](workflow/files.md).

**Zasada pytań:** Claude pyta narzędziem `AskUserQuestion`, zawsze po jednym pytaniu. Jedyny wyjątek: pytania na starcie niezwiązane z zadaniem (głębokość, folder zadania, wznowienie, workspace, tryb zatrzymań i podobne) idą w jednym wywołaniu, do 4 pytań, we wszystkich skillach. Pytania o samo zadanie i decyzje w trakcie pracy zostają po jednym, z jednym wyjątkiem: w trybie **Light** `biz-analysis` i `planning` mogą zadać do 4 niezależnych pytań jednego obszaru w jednym wywołaniu. Pytanie zależne od odpowiedzi na inne pytanie tego samego obszaru czeka na tę odpowiedź i idzie osobnym wywołaniem, a paczka nigdy nie obejmuje dwóch obszarów. Każde pytanie paczki ma własny numer `Q<n>` i wiersz w logu, w kolejności zadania. W trybie **Deep** nadal jedno pytanie na wywołanie. Pytania porównania drugiego modelu i pytanie `Skip` zostają po jednym.

### 1. Analiza biznesowa

Na samym początku, w jednym wywołaniu z pytaniami kontrolnymi (folder zadania, wznowienie), Claude pyta o głębokość: **Deep** (pełny wywiad, jak dotąd) albo **Light** (każdy obszar po 1-2 pytaniach, krótsza analiza z tymi samymi sekcjami). Wybór trafia do logu jako `depth: deep` lub `depth: light` i nie zmienia pytania o drugi model.

1. Skan aplikacji: Claude czyta projekt i streszcza biznesowo, jak aplikacja działa dziś. Użytkownik potwierdza lub poprawia. Potwierdzony skan trafia z SHA `HEAD` i listą przeczytanych plików do `.ai-flow/internal-state/scans/`; przy wznowieniu bez zmian jest używany bez skanu i bez pytania, a przy zmianach Claude czyta tylko zmienione pliki i prosi o ponowne potwierdzenie.
2. Claude zadaje pytania biznesowe, jedno za drugim (w Light do 4 niezależnych pytań jednego obszaru naraz). Każde pytanie ma numer `Q<n>` w `biz-analysis/log.md`. Cofnięcie do `Q<n>` oznacza to pytanie i późniejsze jako wycofane, a pytanie wraca pod nowym numerem.
3. Subagent na wybranym modelu (domyślnie haiku) pisze niezależną analizę z tych samych odpowiedzi. Użytkownik wybiera wersję w każdym spornym punkcie. Pytanie o model ma zawsze opcję `Skip`: bez drugiej analizy i bez porównania (`second model run: skipped`).
4. Zapisuje analizę w `biz-analysis/analysis.md` (Problem, Decisions, Edge cases), a zdarzenia w `biz-analysis/log.md` obok.
5. Na koniec daje gotowy snippet do uruchomienia planowania technicznego.

### 2. Mocki (opcjonalnie)

1. Mocki powstają poza frameworkiem, np. w Claude Design.
2. Trafiają do `design/`, a zdarzenia do `design/log.md`.

### 3. Analiza techniczna

Etap realizuje skill `planning` (`/ai-flow:planning`). Zajmuje się tylko stroną techniczną i nie otwiera od nowa decyzji biznesowych z analizy.

Na samym początku, w jednym wywołaniu z pozostałymi pytaniami kontrolnymi (plan poprawek czy ponowny plan, folder zadania, wznowienie, brak docs), Claude pyta o głębokość: **Deep** albo **Light** (każdy obszar po 1-2 pytaniach, grubsze kroki, tylko istotne pozycje; ten sam układ pliku). Dotyczy też planu poprawek. Wybór trafia do logu jako `depth: <deep|light>`; wznowienie bierze go z logu, restart pyta ponownie.

1. Parametr: ścieżka do `analysis.md`, folder zadania albo sam opis (zadanie bez analizy biznesowej). Tryb poprawek: ścieżka (lub kilka) do raportu `review/review.md`, `tests/tests.md`, `security/security.md` albo folder zadania z otwartymi uwagami (`[ ]`); wtedy pierwsze pytanie to plan poprawek czy ponowny plan, a potem które raporty włączyć.
2. Claude czyta analizę biznesową, `design/` i dokumenty z `.ai-flow/docs/` (architecture, code-quality, deploy). Brak dokumentów: ostrzeżenie i jedno pytanie, czy iść dalej.
3. Skan repo: Claude czyta kod i streszcza technicznie, jak repo działa dziś i czego dotyka zadanie. Użytkownik potwierdza lub poprawia. Potwierdzony skan trafia z SHA `HEAD` i listą przeczytanych plików do `.ai-flow/internal-state/scans/`; przy wznowieniu bez zmian jest używany bez skanu i bez pytania, a przy zmianach Claude czyta tylko zmienione pliki i prosi o ponowne potwierdzenie. Drugi model dostaje podsumowanie i listę plików, a przeszukuje tylko to, czego lista nie pokrywa.
4. Claude zadaje pytania techniczne, jedno za drugim (w Light do 4 niezależnych pytań jednego obszaru naraz), każde z numerem `Q<n>` w `tech-analysis/log.md` i z cofaniem jak w analizie biznesowej. Obszary: podejście i dopasowanie do repo i docs, zmiany (moduły, dane, kontrakty, deploy), edge cases i problemy, ryzyka i trade-offy, testy.
5. Decyzja z analizy biznesowej technicznie niewykonalna lub zbyt kosztowna: pytanie, czy wrócić do `biz-analysis`, czy kontynuować z analizą bez zmian. Kontynuacja loguje `conflict accepted: <punkt>`, nie zmienia `analysis.md` i zapisuje konflikt w planie jako `[risk]` oraz, gdy trzeba, `User action:` w `Done when`.
6. Subagent na wybranym modelu (domyślnie sonnet) sam czyta repo i docs i pisze niezależny plan z tych samych odpowiedzi. Użytkownik wybiera wersję w każdym spornym punkcie. Pytanie o model ma zawsze opcję `Skip`: bez drugiego planu i bez porównania.
7. Zapisuje plan w `tech-analysis/plan.md` (Goal, Approach, Steps, Edge cases and risks, Tests, Done when), a zdarzenia w `tech-analysis/log.md` obok.
8. Na koniec daje gotowy snippet do uruchomienia implementacji.

**Plan poprawek z raportów.** Ten sam skill, ten sam przebieg (skan repo zawężony do plików z uwag, pytania `Q<n>`, cofanie, bramka, porównanie). Różnice:

- Planowane są tylko otwarte uwagi `[ ]`. Uwagi `(not selected)`, listy `Not verifiable` i `[x]` są pomijane.
- Raporty mówią, co ma być prawdą (`Expected:`), a planning ustala jak. Uwagę, która wygląda na błędną albo niewartą poprawki, planning odrzuca tylko po pytaniu `Q<n>` (**Fix it** / **Reject**), nigdy sam.
- Opcja `Skip` jest polecana przy 3 uwagach lub mniej (w planie zwykłym `Skip` jest dostępny, ale nie polecany).
- Wynik: `tech-analysis/fix-<źródła>-<n>.md` (źródła w kolejności review, test, security, np. `fix-review-security-2.md`; `<n>` to wspólny licznik w zadaniu). Plan ma linię `Source:` pod tytułem, kroki cytują uwagi (`(R3, SEC1)`) i sekcję `Rejected`.
- Po zapisaniu planning zmienia zaplanowane uwagi w raportach na `[x]` z ` -> fix-review-1.md` (odrzucone: `-> rejected in ...: <powód>`). Workspace bierze z `implement/log.md`.
- Snippet na koniec: `/ai-flow:implement <task>/tech-analysis/fix-<źródła>-<n>.md`.

### 4. Implementacja

Etap realizuje skill `implement` (`/ai-flow:implement`).

1. Parametr: plan z krokami `[ ]` (`tech-analysis/plan.md` albo plan poprawek `tech-analysis/fix-*.md`), folder zadania, sam opis (wykonywany jako jeden krok, bez listy kroków; gdy opis jest za duży, pytanie: najpierw `planning` czy jeden krok) albo folder zadania z opisem (`<folder> "<opis>"`): szybka poprawka jako jeden krok w istniejącym zadaniu, bez planu, bez nowego folderu i bez pliku `fix-*.md`; workspace z `Decision: workspace` w logu bez pytania, jedyne pytanie startowe to tryb zatrzymań, zapis tylko jako wiersze `fix step` i `S<n>` w `implement/log.md`, a na końcu snippety tylko do `checkers` i `commit-pr`. Raport review/test/security skill odrzuca i wskazuje `/ai-flow:planning <raport>`.
2. Claude czyta cały folder `.ai-flow/docs/` (architecture, code-quality, deploy, git-rules) i traktuje go jako wiążący. Krok sprzeczny z regułą docs: stop i pytanie.
3. Pytania na starcie w jednym wywołaniu: gdzie pracować (feature branch, worktree, bieżący branch; nazwy z `git-rules.md`), jak często się zatrzymywać (tylko gdy coś wypłynie albo po każdym kroku). Zaraz po wyborze workspace zapisuje raz wiersz `base: <sha>` (HEAD z tej chwili), od którego audyty liczą zakres. Skill nigdy nie uruchamia testów, lintu ani typów, także na końcu. Po pytaniach startowych zapisuje lock `.ai-flow/internal-state/locks/implement-<session_id>.lock` (z komendami checków przeczytanymi z `code-quality.md` i repo, bez ich uruchamiania), a hook pluginu `hooks/block-checks.sh` blokuje komendy checków i skill `checkers` (też w subagentach), dopóki lock istnieje. Lock znika na początku końca runu albo przy zatrzymaniu. Checki odpala się potem osobno przez `/ai-flow:checkers <folder zadania>`. W worktree wiersz `Decision: workspace` zapisuje ścieżkę (`worktree <ścieżka> (<branch>)`), skill kopiuje do worktree cały folder zadania i brakujące pliki docs, a od tego momentu worktree jest workspace'em dla kodu i folderu zadania (kopia w main jest nieaktualna do merge); pozostałe skille czytają workspace z tego wiersza.
4. Krok po kroku: każdy krok to `S<n>` w `implement/log.md` z plikami i snapshotem (`git stash create`). Po kroku Claude odznacza go w pliku źródłowym, krótko podsumowuje i w trybie "po każdym kroku" pyta, czy iść dalej.
5. Cofanie: `cofnij do S<n>` przywraca pliki późniejszych kroków ze snapshotu, odznacza je i oznacza ich wpisy jako `superseded by rollback to S<n>`. Skill nie commituje.
6. Na końcu: podsumowanie, ostatnie pytanie (po podsumowaniu), czy pokazać raport Headroom, jeśli narzędzie jest dostępne: tabela za ten run: tokeny (szacunek) i koszt bez Headroom, z Headroom (z cache) i różnica, jedna końcowa linia z sumą zaoszczędzonych tokenów i dolarów (kompresja i cache razem), rozbicie na kompresję i cache oraz liczba requestów; plus snippety do `checkers`, `review`, `test`, `security` i `commit-pr`. Po planie poprawek: nowa runda skilli z linii `Source:`, potem `commit-pr`.

### 5. Review

Etap realizuje skill `review` (`/ai-flow:review`).

1. Parametr: folder zadania, ścieżki (plik lub folder czytany w całości) i/lub słowo `repo`. Domyślnie zakres to zmiany od `base: <sha>` zadania (bez wiersza `base` niezacommitowane zmiany), ścieżki go zawężają, `repo` obejmuje całe repo. Bez folderu zadania jedno pytanie, do którego zadania należy review (lub nowe zadanie). Workspace bierze z `Decision: workspace` w `implement/log.md`, bez pytania.
2. Claude czyta zadanie (`plan.md`, `analysis.md`, `implement/log.md`) i cały `.ai-flow/docs/`, potem pyta, które checki uruchomić (testy, lint, typy). Błąd checka jest uwagą.
3. Sprawdza zgodność z zadaniem, architekturę, jakość kodu, deploy i inne reguły docs. Gdy nie jest pewny, pyta narzędziem `AskUserQuestion`, po jednym pytaniu na wątpliwość.
4. Uwagi w `review/review.md` dzielą się na ważne, mniej ważne i kosmetyczne. Każda to `R<n>` ze źródłem, problemem, dowodem (kod), oczekiwanym stanem (`Expected:`, bez snippetu i bez wyboru rozwiązania) i ryzykiem. Na końcu pytanie, które uwagi trafiają na listę poprawek (`[ ]`).
5. Kolejny przebieg dopisuje `## Round <n>` do tego samego pliku. Sprawdza uwagi odhaczone przez `planning` (`[x]` z `-> <plik fix>`), ale tylko gdy wszystkie kroki tego planu, które je cytują, są odhaczone (`verified` / `not fixed`); pozostałe są `pending`, odrzucone pomija. Zdarzenia trafiają do `review/log.md`.
6. Uwagi wracają do etapu 3: snippet `/ai-flow:planning <task>/review/review.md`. Review nie zmienia kodu.

### 6. Test (opcjonalnie)

Etap realizuje skill `test` (`/ai-flow:test`) i zastępuje dawny "Test adv".

1. Parametr: folder zadania, ścieżki i/lub słowo `repo`, tak samo jak w `review` i `security`. Domyślnie zakres to zmiany od `base: <sha>` zadania (bez wiersza `base` niezacommitowane zmiany) plus kod, który o ich pokryciu decyduje, i istniejące testy zmienianych modułów. Bez folderu zadania jedno pytanie, do którego zadania należy audyt (lub nowe zadanie). Workspace bierze z `Decision: workspace` w `implement/log.md`, bez pytania.
2. Claude czyta zadanie, cały `.ai-flow/docs/`, manifesty, konfigurację testów, CI oraz pliki w zakresie z testami, które je dotyczą. Opisuje blok `Test setup` (frameworki, gdzie leżą testy, jak je uruchomić, jakie typy testów już są). Typ testów zabroniony lub odroczony w docs nie jest proponowany. Brak frameworka testów: jedno pytanie, jaki założyć, nic nie jest instalowane.
3. Jedno pytanie o checki (multiSelect): uruchomienie istniejących testów (tylko komenda z docs lub repo) i pokrycie (tylko gdy narzędzie jest już zainstalowane). Pokrycie jest dowodem, nie celem. Testy integracyjne i e2e wymagające urządzenia, przeglądarki lub sieci nie są uruchamiane.
4. Obszary: logika biznesowa, ścieżki błędów i skrajne, kontrakty i API, dane i persystencja, integracje, przepływy użytkownika, regresje, jakość istniejących testów. Każda uwaga ma rodzaj (`missing` lub `weak`) i typ (unit, integration, e2e, zawsze najtańszy, który może zawieść z prawdziwego powodu).
5. Uwagi w `tests/tests.md` dzielą się na High, Medium i Nice to have. Każda to `TST<n>` z obszarem, rodzajem, typem, źródłem, luką, dowodem (kod) i ryzykiem oraz kontraktem testu (oczekiwane zachowanie, nie sposób budowy testu): plik docelowy, setup, kroki i dokładne oczekiwane wartości z kodu (czego nie widać, o to pyta). Raport ma tabelę `Type map` pokazującą, gdzie dodać testy integracyjne i e2e. Na końcu pytanie, które uwagi trafiają na listę poprawek (`[ ]`).
6. Kolejny przebieg dopisuje `## Round <n>` i sprawdza uwagi odhaczone przez `planning`, gdy kroki ich planu są odhaczone (reszta `pending`). Zdarzenia trafiają do `tests/log.md`. Uwagi wracają do etapu 3: snippet `/ai-flow:planning <task>/tests/tests.md`; `planning` ustala, jak pisać testy, i pyta, gdy test wymaga zmiany kodu produktu. Test nie zmienia kodu ani testów.

### 7. Security (w razie potrzeby)

Etap realizuje skill `security` (`/ai-flow:security`).

1. Parametr: folder zadania i/lub ścieżki oraz słowo `repo`. Domyślnie zakres to zmiany od `base: <sha>` zadania (bez wiersza `base` niezacommitowane zmiany) plus kod za granicami zaufania, których dotykają; ścieżki zawężają zakres, `repo` obejmuje całe repo. Bez folderu zadania jedno pytanie, do którego zadania należy audyt (lub nowe zadanie). Workspace bierze z `Decision: workspace` w `implement/log.md`, bez pytania.
2. Claude czyta zadanie, cały `.ai-flow/docs/` oraz pliki stacku (manifesty, env example, Dockerfile, CI, konfig frameworka), opisuje stack i powierzchnię ataku, a obszary, których projekt nie dotyczy, oznacza `N/A`.
3. Obszary: sekrety i env, wycieki danych, auth i sesje, autoryzacja, walidacja i injection, frontend, backend i API, transport i kryptografia, aplikacje klienckie, infrastruktura, supply chain i CI/CD, logi i reakcja na incydenty, logika biznesowa i nadużycia, zaakceptowane ryzyko. Kod jest tylko czytany, nic nie jest uruchamiane na żywych systemach i żaden sekret nie trafia do raportu.
4. Pytanie o skanery, wyłącznie już zainstalowane (audyt zależności przez sieć, skan sekretów, analiza statyczna, skan kontenerów i IaC), i o testy z testami guard. Trafienie skanera jest uwagą dopiero po potwierdzeniu w kodzie.
5. Uwagi w `security/security.md` dzielą się na High, Medium i Nice to have. Każda to `SEC<n>` z obszarem, atakującym, źródłem, problemem, dowodem (sekrety zamaskowane), opisem exploita, oczekiwanym stanem (`Expected:`) i ryzykiem. Czego nie widać z repo, trafia na listę „Not verifiable”. Na końcu pytanie, które uwagi trafiają na listę poprawek (`[ ]`).
6. Kolejny przebieg dopisuje `## Round <n>` i sprawdza uwagi odhaczone przez `planning`, gdy kroki ich planu są odhaczone (reszta `pending`). Zdarzenia trafiają do `security/log.md`. Uwagi wracają do etapu 3: snippet `/ai-flow:planning <task>/security/security.md`. Security nie zmienia kodu.

### 8. Commity i PR

Etap realizuje skill `commit-pr` (`/ai-flow:commit-pr`).

1. Czyta `.ai-flow/docs/git-rules.md`. Gdy pliku brak, zatrzymuje się i proponuje `/ai-flow:docs-init git-rules`.
2. Sprawdza `gh`. Gdy brakuje go lub nie jest zalogowany, mówi o tym i zatrzymuje się przed commitem.
3. Szuka issue zadania: numer z `commit-pr/info.md` (linia `issue: #<n> <url>`), weryfikacja przez `gh issue view`, a bez numeru `gh issue list --search` po tytule zadania. Tytuł to pierwszy nagłówek `tech-analysis/plan.md`; zadanie bez planu (z opisu) bierze go z wiersza `task description` w logach, a gdy go brak, skill pyta o jednolinijkowy opis.
4. Gdy issue nie ma, pokazuje tytuł i treść (z `tech-analysis/plan.md` albo z opisu zadania) i pyta: utwórz (Recommended) / edytuj / pomiń. Po zgodzie tworzy je przez `gh issue create` i zapisuje numer tylko w `commit-pr/info.md` (nigdzie indziej), przed commitami, więc plik trafia do commitów. Przy pominięciu PR nie ma linii `Closes` (gdy `git-rules.md` wymaga issue, skill pyta o numer istniejącego). Nie woła `planning`.
5. Commituje zgodnie z `git-rules.md`, robi push i otwiera PR z `Closes #<n>` w opisie. Nigdy nie merguje.
6. Zapisuje w `commit-pr/log.md` przed commitami, więc log jedzie w commitach: znalezione, utworzone lub pominięte issue, wybraną gałąź i plan (commity, push, PR). Wszystkie niezacommitowane pliki folderu zadania (logi i raporty innych etapów też) trafiają do commitów, domyślnie do ostatniego. Po PR nic już nie jest zapisywane; hashe i URL PR są tylko w podsumowaniu, które podaje też wynik `git status` (czysto albo lista pozostałych plików z powodem). Bez amend i force-push. Gdy hook commita zawiedzie, skill kończy run: pokazuje błąd i odsyła do `/ai-flow:implement`, nie robi kolejnego commita ani pusha i nie edytuje kodu.

### Log zdarzeń

Każdy etap ma własny `log.md` w swoim folderze, o tym samym układzie:

| Data i godzina | Etap | Zdarzenie lub decyzja | Wynik |
| --- | --- | --- | --- |
|  |  |  |  |

Wiersz jest zapisywany zaraz po zdarzeniu. `Q<n>`, `S<n>`, `R<n>`, `TST<n>` i `SEC<n>` są w treści zdarzenia. Stare logi z kolumną `Id` zachowują swój układ: nowe wiersze dopisuje się w tym układzie, z pustą komórką `Id`. Numer issue nie jest powielany w logach: leży tylko w `commit-pr/info.md`.

## Dokumentacja projektu

Cała dokumentacja projektu leży w `.ai-flow/docs/`. Skill `docs-init` tworzy ją przez wywiad. W trybach `architecture`, `code-quality` i `deploy` czyta też repo (manifesty, konfigi, układ katalogów, a dla `deploy` tylko pliki CI i Docker; nigdy `.env*` ani sekrety) i podsuwa znalezione wartości jako pierwszą opcję `(Recommended)`; nic nie trafia do dokumentu bez odpowiedzi użytkownika. Nazwy plików poniżej są propozycją.

```text
.ai-flow/
├── INDEX.md
├── docs/
│   ├── architecture.md
│   ├── code-quality.md
│   ├── deploy.md
│   └── git-rules.md
├── explore/              # skill explore: wiedza o repo (profil, architektura, przepływy, schemat bazy, metadata.json), można commitować
├── internal-state/
│   ├── locks/            # implement-<session_id>.lock, tylko gdy implement trwa
│   └── explore/          # skill explore: progress.yaml, history.md, session-checkpoint.yaml
└── tasks/
    └── 01-nazwa-zadania/
        ├── biz-analysis/
        ├── design/
        ├── tech-analysis/
        ├── implement/
        ├── review/
        ├── tests/
        └── commit-pr/        # info.md (numer issue), log.md
```

`internal-state/` trzyma stan maszynowy frameworka (dziś locki w `locks/` i osobisty postęp skilla `explore` w `explore/`); ma własny `.gitignore`, więc nie trafia do commitów, i nie jest linkowany z `INDEX.md`. `INDEX.md` linkuje do wszystkiego pod `.ai-flow/`, a `tasks/` trzyma wszystkie zadania projektu, każde w ponumerowanym folderze (szczegóły w [workflow/files.md](workflow/files.md)). Szkielet tworzy skill `init`.

`git-rules.md` zawiera zasady gita: commity, pull requesty, worktree i branche. Tryb `git-rules` skilla `docs-init` tworzy go z odpowiedzi użytkownika. `CLAUDE.md` projektu trzyma tylko odnośnik do `.ai-flow/INDEX.md`.

## Instalacja i komendy

Framework ma być paczką instalacyjną w formie pluginu do Claude Code. Zawiera też opis, jak przygotować projekt na podstawie repo. Stan dziś: istnieją skille `init`, `docs-init`, `biz-analysis`, `planning`, `implement`, `review`, `test`, `security`, `commit-pr` oraz pomocnicze `checkers`, `docs`, `help` i `explore`, reszta drzewa poniżej to plan.

```text
ai-flow/
├── .claude-plugin/
│   ├── plugin.json
│   └── marketplace.json
├── hooks/
│   ├── hooks.json
│   └── block-checks.sh
├── skills/
│   ├── init/
│   ├── docs-init/
│   ├── biz-analysis/
│   ├── planning/
│   ├── implement/
│   ├── review/
│   ├── test/
│   ├── security/
│   ├── commit-pr/
│   ├── checkers/
│   ├── docs/
│   ├── help/
│   └── explore/
└── libs/
```

1. Dodaj repo przez `/plugin marketplace add`.
2. Zainstaluj plugin przez `/plugin install`.
3. Uruchom `/ai-flow:init`, który utworzy w projekcie szkielet `.ai-flow/` z `INDEX.md` i doda odnośnik w `CLAUDE.md`, a potem `/ai-flow:docs-init`, który przez wywiad utworzy `.ai-flow/docs/`, w tym `git-rules.md`.

Hook `block-checks.sh` wymaga tylko basha. MCP nie jest potrzebne na start. Przyda się do łączenia z zewnętrznymi systemami, np. Jirą. Dokumentacja: [pluginy Claude Code](https://code.claude.com/docs/en/plugins/overview).

## Folder libs

`libs/` w root repo ma zawierać instrukcje, jak podłączyć przydatne narzędzia. Stan dziś: wszystkie pliki z tabeli istnieją.

| Plik | Do czego służy narzędzie |
| --- | --- |
| `README.md` | Lista narzędzi |
| `headroom.md` | Kompresja kontekstu |
| `jev-router.md` | Kierowanie zadań do najtańszego wystarczającego modelu |
| `caveman.md` | Zwięzłe odpowiedzi, mniej tokenów |
| `graphify.md` | Mapowanie projektu jako graf wiedzy |

Każda instrukcja ma mieć ten sam układ: przeznaczenie, wymagania, instalacja, podłączenie do Claude, weryfikacja, odinstalowanie i link do źródła.
