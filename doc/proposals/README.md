# RFC — предложения

Здесь обсуждаем конкретные варианты до принятия архитектурного решения.
Основание раздела: [SRC-008](../../incoming/session/2026-12-10-api-websocket-rfc.md) — поручение ввести предложения · прямо. Порядок принятия решений — [участники](../participants.md) · по [SRC-010](../../incoming/session/2026-12-10-decision-process.md).

| Документ | Назначение |
|---|---|
| RFC | Предложение: что выбрать, альтернативы, последствия и точный текст решения |
| ADR | Зафиксированный архитектурный выбор; до решения проекта может быть подготовлен в proposed |
| Q | Отдельный неизвестный факт, противоречие или вопрос, требующий ответа |
| Пункт разбора | Что сказано во внешнем источнике; его нормативную силу решение проекта не меняет |

Это организационное правило проекта, предложенное в рамках поручения пользователя; оно не является требованием ПКМ.

## Решение и позиции операторов

- Решение принимает проект: пользователь утверждает одну версию текста, RFC получает agreed. Согласия всех операторов для этого не требуется.
- Статусы RFC: draft → review → agreed; rejected — отклонено, superseded — заменено другим предложением с сохранением ссылки и истории.
- В review есть точный текст, по которому принимается решение. «Идея нравится» без определённой версии решением не считается.
- [Операторы](../participants.md) подключаются по мере работы. В карточке фиксируем представителя, позицию pending/approved/changes_requested, версию, дату, ссылку на сообщение либо цитату с происхождением. Строка pending решению не мешает.
- Возражение оператора возвращает предложение на обсуждение; неснятое противоречие решается голосованием.
- Существенная правка создаёт следующую версию; прежние текст и позиции сохраняются в истории.
- После agreed отражаем решение в ADR и зависимых документах. agreed не означает реализацию в коде.
- Для одного решения лист хранится в одном месте: RFC либо существующий Q. ADR ссылается на него, а не дублирует позиции. Уточняющие Q сохраняют собственный узкий предмет.
- Решение проекта не является позицией операторов; общим считается только согласованное итоговое ТЗ и протокол.

## Пачки на подпись операторам и приоритеты

Все закреплённые проектом архитектурные и схемные решения (`agreed`) разложены на **4 последовательные пачки на подпись остальным операторам** (`UZEX`, `EBIRJA`, `Hayotbirja`, `Cooperation`) в **[signoff-packs.md](signoff-packs.md)** · по [SRC-020](../../incoming/session/2026-12-14-rfc-signoff-packs-and-audit.md):

1. **Пачка 1 — Архитектурный каркас и транспорт:** [RFC-004](RFC-004-auction-master.md) ([ADR-007](../adr/ADR-007-auction-master.md)), [RFC-005](RFC-005-command-event-read.md) ([ADR-008](../adr/ADR-008-command-event-read.md)), [RFC-006](RFC-006-https-webhooks.md) ([ADR-006](../adr/ADR-006-https-webhooks.md)).
2. **Пачка 2 — Базовый провод обмена:** [RFC-010](RFC-010-money-envelopes-and-actors.md) ([ADR-009](../adr/ADR-009-money-envelopes-and-actors.md)), [RFC-011](RFC-011-idempotency-header-and-state-version.md) и [Q-006](../questions/Q-006-admission-owner.md) (`agreed`) — деньги в тийинах (`Money`, `PriceMoney`), единые конверты, `Idempotency-Key` только в заголовке + `state_version` и 5 акторов сети (`common.tsp`).
3. **Пачка 3 — Предотбор и торги спецаукциона:** [RFC-008](RFC-008-prequalification-long-short-list.md) и [RFC-007](RFC-007-special-auction-state-commands-events.md).
4. **Пачка 4 — Исполнение договоров, ночной рейтинг `02/04/06` и замечания регулятору:** [RFC-009](RFC-009-contract-execution-and-nightly-rating.md) + [разбор дефектов хеш-сверки](../research/rating-reconciliation-critique.md).

Опциональный [RFC-001](RFC-001-auction-state.md) остаётся в `review`; ранний эскиз [RFC-003](RFC-003-external-api-by-state.md) сохранён в `draft` (его контуры детализированы в RFC-007/008/009).

## Реестр

| RFC | Предмет | Версия | Статус | Пачка / зависимости |
|---|---|---|---|---|
| [RFC-004](RFC-004-auction-master.md) | Площадка создания как мастер конкретного аукциона | v1 | **agreed** — принято проектом 2026-12-14 (SRC-017) | **Пачка 1**; [ADR-007](../adr/ADR-007-auction-master.md); детали — Q-001, Q-007 |
| [RFC-005](RFC-005-command-event-read.md) | Надёжные синхронные команды (`Idempotency-Key`), вебхуки (`event_id` + `state_version`) и дозапрос записей | v2 | **agreed** — принято проектом 2026-12-15 (SRC-024, Q-020, Q-021) | **Пачка 1**; [ADR-008](../adr/ADR-008-command-event-read.md); параметры — Q-012 |
| [RFC-006](RFC-006-https-webhooks.md) | Прямой HTTPS-обмен (синхронные команды, вебхуки без `Idempotency-Key`, `GET` снимки и дозапрос `since_version`) | v2 | **agreed** — принято проектом 2026-12-15 (SRC-024, Q-021) | **Пачка 1**; заменяет RFC-002; [ADR-006](../adr/ADR-006-https-webhooks.md); Q-012 |
| [RFC-010](RFC-010-money-envelopes-and-actors.md) | Деньги в тийинах (`Money`, `PriceMoney`), конверты сообщений и акторы сети | v1 | **agreed** — принято проектом 2026-12-14 (SRC-017, SRC-020) | **Пачка 2**; [ADR-009](../adr/ADR-009-money-envelopes-and-actors.md); [common.tsp](../integrations/platforms/schemas/common.tsp) |
| [RFC-011](RFC-011-idempotency-header-and-state-version.md) | Простой и надёжный HTTPS-обмен: синхронные команды с `Idempotency-Key` (30 дн.) и вебхуки по `state_version` | v1 | **agreed** — принято проектом 2026-12-14 (SRC-021) | **Пачка 2**; опирается на RFC-005/006/010; параметры — Q-012 |
| [RFC-008](RFC-008-prequalification-long-short-list.md) | Контур предотбора: Long list, комиссия и Short list (с TypeSpec) | v1 | **agreed** — принято проектом 2026-12-14 (SRC-018, SRC-020) | **Пачка 3**; опирается на RFC-005/006/010 и Q-006; [TypeSpec](../integrations/platforms/schemas/README.md) |
| [RFC-007](RFC-007-special-auction-state-commands-events.md) | Статусная модель, команды, события и TypeSpec «специального аукциона» | v1 | **agreed** — принято проектом 2026-12-14 (SRC-017, SRC-020) | **Пачка 3**; опирается на RFC-004/005/006/010 и RFC-008; [TypeSpec](../integrations/platforms/schemas/README.md) |
| [RFC-009](RFC-009-contract-execution-and-nightly-rating.md) | События исполнения договоров и ночной обмен/сверка рейтинга (`02:00 / 04:00 / 06:00`) | v1 | **agreed** — принято проектом 2026-12-14 (SRC-019, SRC-020) | **Пачка 4**; [разбор дефектов](../research/rating-reconciliation-critique.md), [TypeSpec](../integrations/platforms/schemas/README.md); открыты Q-004, Q-011, Q-016, Q-019 |
| [RFC-001](RFC-001-auction-state.md) | API мастера по умолчанию или обязательные локальные копии | v1 | review — решение проекта не принято | Зависит от RFC-004 и RFC-005; ADR-004 |
| [RFC-003](RFC-003-external-api-by-state.md) | Ранний обзор трёх бизнес-объектов и внешнего API по состояниям | v1 | draft — исторический черновик (SRC-014) | Конкретизирован в RFC-007, RFC-008 и RFC-009 |
| [RFC-002](RFC-002-websocket.md) | Прямой WebSocket-обмен без общей центральной шины | v1 | superseded — заменено на RFC-006 (SRC-016) | Отклонено проектом в пользу HTTPS + вебхуков |

Шаблон: [RFC](../templates/proposal.md). Все позиции операторов сейчас pending: операторы не подключались, внешние запросы им не отправлялись.
