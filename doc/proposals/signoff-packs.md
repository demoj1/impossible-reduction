# Пачки RFC на подпись операторам (дорожная карта согласования)

Дата формирования: 2026-12-14 · по решению проекта [SRC-020](../../incoming/session/2026-12-14-rfc-signoff-packs-and-audit.md).\
Порядок согласования: [участники и принятие решений](../participants.md).

Мы движемся вперёд без простоя: все перечисленные ниже решения закреплены проектом (`agreed`, `v1`) и скомпилированы в единый пакет [TypeSpec / OpenAPI 3.0 схем](../integrations/platforms/schemas/README.md) (`35` HTTP-маршрутов, `211` схем). Чтобы остальным операторам (**UZEX**, **EBIRJA**, **Hayotbirja**, **Cooperation**) не приходилось согласовывать весь протокол одним монолитом, всё закреплённое разбито на **4 последовательные пачки на подпись**.

Нерешённые узкие вопросы `Q-*` явно вынесены за скобки каждой пачки со статусом `open`: они не блокируют подписание архитектурного и схемного каркаса.

---

## Сводная матрица подписей по пачкам

| Пачка | Документ (лист подписи) | Версия | Статус проекта | UZEX | EBIRJA | Hayotbirja | Cooperation |
|---|---|---|---|---|---|---|---|
| **Пачка 1** | [RFC-004 — Мастер конкретного аукциона](RFC-004-auction-master.md) ([ADR-007](../adr/ADR-007-auction-master.md)) | v1 | **agreed** | pending | pending | pending | pending |
| **Пачка 1** | [RFC-005 — Идемпотентные команды/события и чтение](RFC-005-command-event-read.md) ([ADR-008](../adr/ADR-008-command-event-read.md)) | v1 | **agreed** | pending | pending | pending | pending |
| **Пачка 1** | [RFC-006 — Прямой HTTPS и вебхуки](RFC-006-https-webhooks.md) ([ADR-006](../adr/ADR-006-https-webhooks.md)) | v1 | **agreed** | pending | pending | pending | pending |
| **Пачка 2** | [RFC-010 — Деньги в тийинах, конверты и акторы сети](RFC-010-money-envelopes-and-actors.md) ([ADR-009](../adr/ADR-009-money-envelopes-and-actors.md)) | v1 | **agreed** | pending | pending | pending | pending |
| **Пачка 2** | [RFC-011 — Синхронные команды с `Idempotency-Key` и вебхуки по `state_version`](RFC-011-idempotency-header-and-state-version.md) | v1 | **agreed** | pending | pending | pending | pending |
| **Пачка 2** | [Q-006 — Оригинал Short list и комиссия на спецпортале](../questions/Q-006-admission-owner.md) | v1 | **agreed** | pending | pending | pending | pending |
| **Пачка 3** | [RFC-008 — Предотбор: Long list, комиссия и Short list](RFC-008-prequalification-long-short-list.md) | v1 | **agreed** | pending | pending | pending | pending |
| **Пачка 3** | [RFC-007 — Спецаукцион: статусы, команды и события](RFC-007-special-auction-state-commands-events.md) | v1 | **agreed** | pending | pending | pending | pending |
| **Пачка 4** | [RFC-009 — Исполнение договоров и ночной рейтинг `02/04/06`](RFC-009-contract-execution-and-nightly-rating.md) | v1 | **agreed** | pending | pending | pending | pending |

*Отдельно на рассмотрении (`review`, вне закреплённого каркаса):* [RFC-001 — Чтение через API мастера по умолчанию](RFC-001-auction-state.md) ([ADR-004](../adr/ADR-004-auction-state-api.md)).

---

## Пачка 1. Архитектурный каркас и транспорт

**Что входит:**
- [RFC-004: Площадка создания — мастер конкретного аукциона](RFC-004-auction-master.md) ([ADR-007](../adr/ADR-007-auction-master.md));
- [RFC-005: Надёжная доставка команд и событий, обычное чтение](RFC-005-command-event-read.md) ([ADR-008](../adr/ADR-008-command-event-read.md));
- [RFC-006: Прямой HTTPS-обмен и вебхуки между операторами](RFC-006-https-webhooks.md) ([ADR-006](../adr/ADR-006-https-webhooks.md); прежний [RFC-002 о WebSocket](RFC-002-websocket.md) — `superseded`).

**Под чем подписываются операторы:**
1. У каждого аукциона ровно один мастер — оператор площадки, на которой заказчик создал закупку.
2. Никаких постоянных WebSocket-сеток `4 × 4` и никакого центрального RabbitMQ/Kafka между площадками: команды и вебхуки событий ходят прямым `HTTPS POST` с обязательным `Idempotency-Key`, чтение снимков — обычным `HTTPS GET`.
3. За ретраи до получения `2xx` отвечает отправитель (outbox), за дедупликацию по `Idempotency-Key` — получатель.

**Открытые параметры (не блокируют подпись Пачки 1):** [Q-012](../questions/Q-012-operation-delivery.md) (mTLS/токены, таймауты, расписание ретраев и TTL хранения ключей), [Q-007](../questions/Q-007-auction-id.md) (шаблон глобального ID).

---

## Пачка 2. Базовый провод: деньги в тийинах, конверты, подписи и акторы сети

**Что входит:**
- [RFC-010: Базовый провод обмена — деньги в тийинах (`Money`, `PriceMoney`), конверты сообщений и акторы сети](RFC-010-money-envelopes-and-actors.md) ([ADR-009](../adr/ADR-009-money-envelopes-and-actors.md));
- [RFC-011: Простой и надёжный HTTPS-обмен — синхронные команды с `Idempotency-Key` и вебхуки по `state_version`](RFC-011-idempotency-header-and-state-version.md);
- [Q-006: Владение допуском при нескольких мини-ЦП](../questions/Q-006-admission-owner.md) (`agreed`);
- TypeSpec-модуль: [common.tsp](../integrations/platforms/schemas/common.tsp).

**Под чем подписываются операторы:**
1. Все суммы на проводе — строго целые **тийины** (`int64 >= 0`, `1 UZS = 100 тийинов`): `Money { amount, currency }` для задатков/сборов/порогов и `PriceMoney { currency, without_nds, with_nds, nds_amount, nds_rate }` для цен, ставок и договоров.
2. В сети 5 типизированных участников (`uzex`, `ebirja`, `hayotbirja`, `cooperation`, `special_portal`), где `special_portal` ведёт оригинал Short list, кабинет комиссии и сверку рейтинга.
3. Упрощённый и надёжный провод: синхронные `POST`-команды (`CommandEnvelope` → `200 OK CommandResponse`, `Idempotency-Key` только в HTTP-заголовке, таблица `command_results` на 30 дней при ретраях до 24 ч, без `202` и `GET /operations`) и вебхуки событий (`EventEnvelope` / `PortalEventEnvelope` → `200 OK WebhookAck`, дедупликация, порядок и обнаружение пропусков по `state_version` без `Idempotency-Key`).

**Открытые параметры (не блокируют подпись Пачки 2):** [Q-010](../questions/Q-010-company-matching.md) (правила склейки филиальных кодов `branches`).

---

## Пачка 3. Предотбор (Long/Short list, комиссия) и торги «специального аукциона»

**Что входит:**
- [RFC-008: Контур предварительного отбора — Long list, комиссия и Short list](RFC-008-prequalification-long-short-list.md) + сквозной гайд [prequalification-lifecycle.md](../integrations/platforms/prequalification-lifecycle.md);
- [RFC-007: Статусная модель, команды и события «специального аукциона»](RFC-007-special-auction-state-commands-events.md) + сквозной гайд [auction-lifecycle.md](../integrations/platforms/auction-lifecycle.md);
- TypeSpec-схемы: [prequalification-statuses.tsp](../integrations/platforms/schemas/prequalification-statuses.tsp), [prequalification.tsp](../integrations/platforms/schemas/prequalification.tsp), [prequalification-commands.tsp](../integrations/platforms/schemas/prequalification-commands.tsp), [prequalification-events.tsp](../integrations/platforms/schemas/prequalification-events.tsp), [statuses.tsp](../integrations/platforms/schemas/statuses.tsp), [auction.tsp](../integrations/platforms/schemas/auction.tsp), [commands.tsp](../integrations/platforms/schemas/commands.tsp), [events.tsp](../integrations/platforms/schemas/events.tsp).

**Под чем подписываются операторы:**
1. В общий контракт вынесен **только внешний провод** без внутренней модерации черновиков у мастера и без внутренней 5-дневной проверки анкеты у ведущего оператора.
2. Запись `LongListRecord` ведёт выбранный поставщиком `leading_operator` с двухуровневым статусом `active | suspended | excluded` (по организации и по каждому коду КТРУ), спорами по ошибкам (`<= 3` р.д.) и передачей записи с полной историей.
3. Сессии комиссии (`3` р.д. на справки операторов, `5` р.д. на голосование, автоисходы `60+` и `40–59`) и записи допуска `ShortListAdmission` (`участник × ktru_code`) приходят вебхуками со `special_portal`; `admission_id` проверяется при подаче ставки `SubmitBidCommand`.
4. Спецаукцион живёт по статусной модели `announced → bidding ↔ paused → closing → completed / failed` (+ `cancelled`), участники обезличены до `completed`, порог состоявшихся торгов — `>= 2` уникальных участников со ставками, задаток проигравшим освобождается после закрытия, а победителю удерживается до конца договора.

**Открытые параметры (не блокируют подпись Пачки 3):** [Q-001](../questions/Q-001-bid-authority.md) (шаг, равные цены, таймер переторжки), [Q-002](../questions/Q-002-collateral.md) (детали доп. задатка), [Q-005](../questions/Q-005-sources.md) (отсутствующее приложение 7), [Q-008](../questions/Q-008-allowed-ktru-codes.md), [Q-009](../questions/Q-009-leading-operator.md), [Q-013](../questions/Q-013-shortlist-code-participation.md), [Q-014](../questions/Q-014-announcement-states.md), [Q-018](../questions/Q-018-long-list-record-exchange.md).

---

## Пачка 4. Исполнение договоров, ночной рейтинг (`02:00 / 04:00 / 06:00`) и общие замечания регулятору

**Что входит:**
- [RFC-009: События исполнения договоров и ежесуточный обмен/сверка рейтинга](RFC-009-contract-execution-and-nightly-rating.md) + сквозной гайд [rating-and-execution-lifecycle.md](../integrations/platforms/rating-and-execution-lifecycle.md);
- Приложение для совместного запроса 4 операторов к регулятору (Агентству): [Инженерный и математический разбор 7 дефектов ночной хеш-сверки и методики `K1–K4`](../research/rating-reconciliation-critique.md);
- TypeSpec-схемы: [execution-and-rating-statuses.tsp](../integrations/platforms/schemas/execution-and-rating-statuses.tsp), [execution-and-rating.tsp](../integrations/platforms/schemas/execution-and-rating.tsp), [execution-and-rating-commands.tsp](../integrations/platforms/schemas/execution-and-rating-commands.tsp), [execution-and-rating-events.tsp](../integrations/platforms/schemas/execution-and-rating-events.tsp).

**Под чем подписываются операторы:**
1. Оператор договора транслирует 6 видов сведений исполнения в день события (`contract.concluded`, `winner_refused`, `stage_completed`, `term_extended`, `completed`, `terminated`), давая площадке победителя триггер разблокировки задатка и поддерживая флаг спорного расторжения `is_disputed = true` (исключение из `K3` до решения суда/Агентства).
2. В ночном пакете `02:00` вместо двусмысленных `JSH/BSH` передаются явные раздельные счётчики `overall_counters` и `code_counters`; сразу после `02:00` `special_portal` фиксирует единый манифест 4 входных пакетов дня (защита от сетевой гонки часов); до `04:00` операторы сдают `table_sha256` вместе с `result_table_url` по строкам `(participant, ktru_code)`, а к `06:00` получают `rating.reconciliation_completed`.
3. Все четыре оператора совместно выносят регулятору 7 доказанных арифметических и сетевых дефектов проекта ПКМ (дыра `69,9 … 70,0`, деление `0 / 0` в `K3`, тупик новичка `<= 25 < 40`, холодный старт Дня 1).

**Открытые параметры (не блокируют подпись Пачки 4):** [Q-003](../questions/Q-003-data-scope.md), [Q-004](../questions/Q-004-rating.md), [Q-011](../questions/Q-011-hashing.md), [Q-016](../questions/Q-016-contract-across-operators.md), [Q-017](../questions/Q-017-interoperator-settlements.md), [Q-019](../questions/Q-019-time-and-deadlines.md).
