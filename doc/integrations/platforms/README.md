# Закупочные платформы

Участники: [UZEX](uzex/README.md), [EBIRJA](ebirja/README.md), [Hayotbirja](hayotbirja/README.md), [Cooperation](cooperation/README.md).

## Исходная архитектура

По беседе 2026-12-10 и решению проекта 2026-12-14 ([SRC-017](../../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md)) у каждой площадки свой мини-ЦП; создатель аукциона становится его единственным мастером. Общего подтверждения операторов пока нет.

Правило принято проектом в [RFC-004 — Площадка создания как мастер конкретного аукциона](../../proposals/RFC-004-auction-master.md) (`agreed`, [ADR-007](../../adr/ADR-007-auction-master.md)).

Обмен: принятый проектом [RFC-005](../../proposals/RFC-005-command-event-read.md) (`agreed`, [ADR-008](../../adr/ADR-008-command-event-read.md)), [RFC-011](../../proposals/RFC-011-idempotency-header-and-state-version.md), [контракт команд, событий и чтения](exchange.md) и [справочник обработки ошибок по каждой команде](error-handling.md). Отправитель отвечает за повторы, получатель — за дедупликацию (команды по `Idempotency-Key`, вебхуки по `state_version`); чтение не регистрируется как операция.

Целевая статусная модель специального аукциона, его команды и события описаны в [RFC-007](../../proposals/RFC-007-special-auction-state-commands-events.md), сквозной пошаговый сценарий торгов с JSON-примерами — в [полном пути аукциона](auction-lifecycle.md). Контур предварительного отбора (Long list у ведущего оператора, комиссия и Short list на специальном портале) описан в [RFC-008](../../proposals/RFC-008-prequalification-long-short-list.md) и [полном пути предотбора](prequalification-lifecycle.md). Обмен событиями исполнения договоров и ежесуточная сверка рейтинга (`02:00 / 04:00 / 06:00`) описаны в [RFC-009](../../proposals/RFC-009-contract-execution-and-nightly-rating.md), [полном пути договоров и рейтинга](rating-and-execution-lifecycle.md) и [разборе дефектов хеш-сверки](../../research/rating-reconciliation-critique.md). Все три контура формализованы в [общих TypeSpec-схемах](schemas/README.md). Действующий аукцион Hayotbirja описан в [формате `reduction`](hayotbirja/formats/auction.md), сравнение — в [исследовании](../../research/hayotbirja-vs-special-auction.md).

Приём ставок — [Q-001](../../questions/Q-001-bid-authority.md).
Владение допуском — [Q-006](../../questions/Q-006-admission-owner.md) (`agreed`: специальный информационный портал).
Композитный ID — [Q-007](../../questions/Q-007-auction-id.md).

## Транспорт и предложения по состоянию

- [RFC-006](../../proposals/RFC-006-https-webhooks.md) (`agreed`), [ADR-006](../../adr/ADR-006-https-webhooks.md) (`accepted`) — принятый проектом транспорт: прямой HTTPS (`POST` для команд и вебхуков событий с обязательным `Idempotency-Key`, `GET` для чтения) без общего брокера и без WebSocket · по [SRC-016](../../../incoming/session/2026-12-14-https-webhooks-transport.md). Прежний [RFC-002](../../proposals/RFC-002-websocket.md) — `superseded`.
- [RFC-001](../../proposals/RFC-001-auction-state.md) (`review`) — место чтения/хранения состояния; [сравнение вариантов](../../research/auction-state-placement.md) · см. сравнение.

RFC-001 остаётся в review; позиции операторов по RFC-006 пока `pending`. Детали HTTP-контракта и повторов остаются отдельным предметом [Q-012](../../questions/Q-012-operation-delivery.md); листы голосования RFC не дублируем здесь.

## Сбор форматов

У каждого оператора одинаковая структура: formats/, schemas/, examples/, mapping.md, transport.md.
Оригиналы поступают в incoming/platforms/<оператор>/; описания и сопоставления — сюда.
Существующий формат описываем как факт, общий — как предложение до согласования всеми.

Начинаем с организаций, идентификаторов операторов и КТРУ; затем допуск, закупка, мастерство, участие, ставки, результат, договор и исполнение.

Общие вопросы — только в [doc/questions](../../questions/README.md). Представители — в [реестре участников](../../participants.md).

## Получен первоисточник

[Сверка проекта ПКМ](../../research/pkm-2026-11-10.md) подтверждает основного оператора аукциона и прямой межоператорский обмен, но сохраняет отдельный специальный портал для Short list, комиссии и сверки рейтингов. Не смешивать его с локальным мини-ЦП площадки.
