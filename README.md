# Distribution Trade System

Проектирование распределённых «специальных аукционов»: четыре равноправных оператора закупочных площадок (`UZEX`, `EBIRJA`, `Hayotbirja`, `Cooperation`), мастерство площадки создания на конкретном аукционе ([ADR-007](doc/adr/ADR-007-auction-master.md)) и внешний специальный информационный портал (`special_portal`) для кабинета комиссии, Short list и сверки рейтингов ([Q-006](doc/questions/Q-006-admission-owner.md)).

Начни с [текущего состояния](doc/overview.md) и **[4 пачек RFC на подпись операторам](doc/proposals/signoff-packs.md)**. Правила ведения проекта — [AGENTS.md](AGENTS.md).

## Главные артефакты протокола

- **[Пачки RFC на подпись операторам](doc/proposals/signoff-packs.md)** и [реестр всех RFC](doc/proposals/README.md) — всё закреплённое проектом (`agreed`, `v1`), разложенное на 4 порции для согласования площадками.
- **[Компилируемые TypeSpec / OpenAPI 3.0 схемы](doc/integrations/platforms/schemas/README.md)** (`36` HTTP-маршрутов, `212` схем) — формальный контракт обмена поверх HTTPS + вебхуков с `Idempotency-Key` и деньгами в тийинах.
- **Сквозные руководства с диаграммами и JSON-примерами:**
  - [Полный путь предотбора: Long list, комиссия и Short list](doc/integrations/platforms/prequalification-lifecycle.md) ([RFC-008](doc/proposals/RFC-008-prequalification-long-short-list.md));
  - [Полный путь «специального аукциона»: от создания до закрытия](doc/integrations/platforms/auction-lifecycle.md) ([RFC-007](doc/proposals/RFC-007-special-auction-state-commands-events.md));
  - [Полный путь исполнения договоров и ночной сверки рейтинга `02:00 / 04:00 / 06:00`](doc/integrations/platforms/rating-and-execution-lifecycle.md) ([RFC-009](doc/proposals/RFC-009-contract-execution-and-nightly-rating.md)).
- **[Разбор 7 дефектов ночной хеш-сверки и методики `K1–K4`](doc/research/rating-reconciliation-critique.md)** — доказательные замечания с числовыми примерами для регулятора.

## База знаний и разделы

- [Архитектурные решения ADR](doc/adr/README.md) и [открытые вопросы Q](doc/questions/README.md).
- [Участники и порядок принятия решений](doc/participants.md).
- [Входящие материалы](incoming/README.md) и [первичные источники с переводом](references/README.md).
- [Концепты нормативки](concepts/README.md) (`185` пунктов разбора) и [ППТ — предпроектные требования](doc/requirements/preproject/README.md) (`29` выводов); [ВТР](doc/requirements/regulator/README.md) (`deprecated`) и [покрытие ПКМ](doc/requirements/regulator/coverage.md).
- [Интеграции](doc/integrations/README.md), [форматы четырёх площадок](doc/integrations/platforms/README.md) и [сравнение действующего аукциона Hayotbirja со спецаукционом](doc/research/hayotbirja-vs-special-auction.md).
- [Словарь](GLOSSARY.md), [предметная модель](doc/model/README.md) ([предотбор](doc/model/prequalification.md), [аукцион](doc/model/auction.md), [договоры и рейтинг](doc/model/contracts-and-rating.md)), [сценарии проверки](doc/scenarios/README.md), [разбор документов EBIRJA](doc/research/ebirja.md), [схемы](doc/diagrams/README.md) и [шаблоны](doc/templates/README.md).
- Автопроверка всего репозитория (единый гейт перед коммитом и в GitHub Actions [.github/workflows/check.yml](.github/workflows/check.yml)): **`make check`** ([Makefile](Makefile)) — линтит все Markdown-ссылки и `#якоря` ([lychee.toml](lychee.toml)), форматирование и компиляцию TypeSpec (`tsp format --check` + `tsp compile --warn-as-error`), JSON-блоки, SVG, границы `ADR-005` и синхронность всех реестров ([scripts/lint_repo.py](scripts/lint_repo.py)).

Это проектная документация. Решения проекта зафиксированы (`agreed`/`accepted`), позиции других операторов находятся в статусе `pending` до подписания пачек RFC, а проект постановления Кабмина ещё не утверждён.
