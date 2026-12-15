# Distribution Trade System

Здесь проектируется общий межоператорский протокол для **«специальных аукционов»** (83 вида работ и услуг для 21 крупного заказчика) между четырьмя равноправными площадками (**UZEX**, **EBIRJA**, **Hayotbirja**, **Cooperation**) и специальным информационным порталом (**`special_portal`**).

Коротко о том, как это устроено в базовой версии (`v1`):
- **Мастер аукциона** — та площадка, где заказчик создал закупку ([ADR-007](doc/adr/ADR-007-auction-master.md));
- **Ведущий оператор Long list** — площадка, которую выбрал поставщик ([RFC-008](doc/proposals/RFC-008-prequalification-long-short-list.md));
- **Комиссия, Short list и сверка рейтинга** — на `special_portal` ([Q-006](doc/questions/Q-006-admission-owner.md));
- **Транспорт и данные** — прямой `HTTPS POST` (синхронные команды с заголовком `Idempotency-Key`, вебхуки событий по `state_version`) + `HTTPS GET` для чтения, все суммы строго в целых **тийинах** ([ADR-006](doc/adr/ADR-006-https-webhooks.md), [ADR-008](doc/adr/ADR-008-command-event-read.md), [ADR-009](doc/adr/ADR-009-money-envelopes-and-actors.md), [RFC-011](doc/proposals/RFC-011-idempotency-header-and-state-version.md)).

> **Статус:** базовый каркас (`v1`) закреплён проектом и скомпилирован в TypeSpec/OpenAPI; позиции остальных операторов — `pending`, а проект постановления Кабмина ещё не утверждён.

---

## Где сейчас нужна ваша реакция

Если ты представляешь площадку (`UZEX`, `EBIRJA`, `Hayotbirja`, `Cooperation`) или подключился к работе — вот 4 конкретных места, где ждут подписи, данных или ответов:

1. **Согласовать базовый протокол (4 пачки RFC на подпись)** — всё закреплённое разбито на 4 небольшие порции, чтобы не ревьюить монолит целиком: смотри матрицу статусов и ставь позицию в **[Пачках RFC на подпись](doc/proposals/signoff-packs.md)** (порядок — [participants.md](doc/participants.md)).
2. **Закрыть открытые развилки (`18` вопросов `Q-*`)** — не блокируют подписание базового каркаса, но нужны до финального ТЗ: шаг и равные ставки ([Q-001](doc/questions/Q-001-bid-authority.md)), доп. задаток ([Q-002](doc/questions/Q-002-collateral.md)), формула рейтинга ([Q-004](doc/questions/Q-004-rating.md)), склейка филиалов ([Q-010](doc/questions/Q-010-company-matching.md)), хеширование ([Q-011](doc/questions/Q-011-hashing.md)), mTLS/таймауты ([Q-012](doc/questions/Q-012-operation-delivery.md)), договор между площадками ([Q-016](doc/questions/Q-016-contract-across-operators.md)) и остальные → **[реестр вопросов](doc/questions/README.md)**.
3. **Добавить форматы своей площадки** — сейчас в репе есть срез Hayotbirja и разбор файлов EBIRJA; ждём форматы и маппинги от UZEX, EBIRJA и Cooperation → **[площадки](doc/integrations/platforms/README.md)**.
4. **Совместно вынести регулятору пробелы проекта ПКМ:**
   - [разбор 7 доказанных поломок ночной хеш-сверки и методики `K1–K4`](doc/research/rating-reconciliation-critique.md);
   - отсутствующее приложение 7 ([Q-005](doc/questions/Q-005-sources.md)) и перечень кодов КТРУ из 83 видов ([Q-008](doc/questions/Q-008-allowed-ktru-codes.md));
   - [гос. интеграции и пробелы источников](doc/integrations/README.md#3-открытые-пробелы-внешних-источников-данных) (лицензии на работы/услуги, кадры и техника, источники проверки ст. 36).

---

## Что уже готово и как это читать

Начни с **[текущего состояния](doc/overview.md)** и **[обзора предметной модели](doc/model/README.md)**, а дальше иди по нужному контуру — для каждого собраны рядом сущности, статусы, пошаговый разбор с примерами и формальные схемы:

| Контур | Модель (сущности + статусы) | Сквозной гайд (диаграммы + JSON) | Контракт (TypeSpec) | RFC |
|---|---|---|---|---|
| **1. Предотбор** (Long list, комиссия, Short list) | [prequalification.md](doc/model/prequalification.md) | [prequalification-lifecycle.md](doc/integrations/platforms/prequalification-lifecycle.md) | [schemas/README.md](doc/integrations/platforms/schemas/README.md) | [RFC-008](doc/proposals/RFC-008-prequalification-long-short-list.md) |
| **2. Специальный аукцион и задатки** | [auction.md](doc/model/auction.md) | [auction-lifecycle.md](doc/integrations/platforms/auction-lifecycle.md) | [schemas/README.md](doc/integrations/platforms/schemas/README.md) | [RFC-007](doc/proposals/RFC-007-special-auction-state-commands-events.md) |
| **3. Договоры и ночной рейтинг `02/04/06`** | [contracts-and-rating.md](doc/model/contracts-and-rating.md) | [rating-and-execution-lifecycle.md](doc/integrations/platforms/rating-and-execution-lifecycle.md) | [schemas/README.md](doc/integrations/platforms/schemas/README.md) | [RFC-009](doc/proposals/RFC-009-contract-execution-and-nightly-rating.md) |

Отдельно стоит посмотреть:
- **[TypeSpec-схемы и автогенерируемые артефакты](doc/integrations/platforms/schemas/README.md)** — `41` HTTP-маршрут и `213` схем (`v0.6.0`, базовый провод — [RFC-010](doc/proposals/RFC-010-money-envelopes-and-actors.md), [RFC-011](doc/proposals/RFC-011-idempotency-header-and-state-version.md)); сразу готовы из коробки: [справочник API](doc/integrations/platforms/schemas/generated/api-reference.md), [OpenAPI 3.0](doc/integrations/platforms/schemas/generated/openapi.yaml), [JSON Schema](doc/integrations/platforms/schemas/generated/schemas.json) и [TypeScript-типы](doc/integrations/platforms/schemas/generated/types.ts).
- **[Внешние интеграции и требования к источникам](doc/integrations/README.md)** — какие внешние гос. ИС и контуры нужны операторам в модели обмена и какие источники пока не определены нормой.
- **[Обработка ошибок и сбоев по каждой команде](doc/integrations/platforms/error-handling.md)** — единый контракт HTTP-кодов (`200 OK` vs `422` vs `400/401/403/404/409/429/5xx`): что ретраить, когда нельзя трогать задаток в РКП и как реагировать на каждый отказ.
- **[Правила торгов, обеспечения и времени](doc/integrations/platforms/bidding-and-collateral-rules.md)** — сводка по норме (`NC-008`–`NC-010`): филиалы как отдельные участники `(inn, branch_key)`, шаг и равные цены, предварительная блокировка доп. задатка при снижении `>= 20 %`, переторжка, часовой пояс и производственный календарь.
- **[Спецификация канонического `SHA-256` таблицы рейтинга](doc/integrations/platforms/rating-hash-spec.md)** — `canonical-rating-v1` (RFC 8785 / JCS, сортировка по `(inn, branch_key, ktru_code)`, `percentage_bp` без float, исключение локальных полей площадки и эталонный тестовый вектор).
- **[Сценарии проверки](doc/scenarios/README.md)** — разбор крайних случаев (исключение во время торгов, смена ведущего оператора, спорное расторжение, рассинхрон ночного рейтинга).

---

## Остальная база знаний

- **Решения и вопросы:** [реестр RFC](doc/proposals/README.md), [архитектурные решения ADR](doc/adr/README.md), [открытые вопросы Q](doc/questions/README.md), [участники](doc/participants.md).
- **Нормативка и требования:** [концепты нормы (`185` пунктов)](concepts/README.md), [предпроектные требования ППТ (`29`)](doc/requirements/preproject/README.md), [оригиналы и переводы](references/README.md), [входящие материалы](incoming/README.md), [покрытие ПКМ](doc/requirements/regulator/coverage.md), [архив ВТР](doc/requirements/regulator/README.md).
- **Исследования и справка:** [проверка модели обмена v1](doc/research/exchange-model-v1-review.md), [разбор документов EBIRJA](doc/research/ebirja.md), [словарь терминов](GLOSSARY.md), [диаграммы](doc/diagrams/README.md), [шаблоны](doc/templates/README.md).

---

## Как вносить правки и проверять репозиторий

Правила работы и дома знаний (`ADR-005`) описаны в [AGENTS.md](AGENTS.md). Перед коммитом обязательно прогони единый гейт (он же крутится в GitHub Actions [.github/workflows/check.yml](.github/workflows/check.yml)):

```bash
make check
```

Он проверяет все Markdown-ссылки и `#якоря` ([lychee.toml](lychee.toml)), форматирование и компиляцию TypeSpec (`tsp format --check`, `tsp compile --warn-as-error`), свежесть автогенерируемых файлов в `generated/` + строгую валидацию всех ```` ```json ```` примеров в `doc/` против TypeSpec-схем (`make check-generated`, обновление — `make generate`), валидность SVG, границы домов знаний, синхронность всех реестров ([Makefile](Makefile), [scripts/lint_repo.py](scripts/lint_repo.py)) и отсутствие секретов или утечек внутренностей площадок (`make check-security`, [.gitleaks.toml](.gitleaks.toml)).

### Установка окружения для `make check`

Нужны `make`, `python3`, `curl` и **Node.js `>= 22`** (`lychee` и npm-пакеты TypeSpec ставятся автоматически в локальные `.cache/` и `node_modules/` при первом запуске `make check`):

- **Ubuntu / Debian:**
  ```bash
  sudo apt update && sudo apt install -y make python3 curl
  curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
  sudo apt install -y nodejs
  ```
- **Arch Linux / Manjaro:**
  ```bash
  sudo pacman -S --needed base-devel python curl nodejs npm
  ```
- **Fedora / RHEL:**
  ```bash
  sudo dnf install -y make python3 curl nodejs npm
  ```
- **macOS (Homebrew):**
  ```bash
  brew install node python make lychee
  ```
- **Без прав `root` (любой Linux / macOS через `nvm`):**
  ```bash
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
  nvm install 22 && nvm use 22
  ```
