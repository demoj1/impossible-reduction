# RFC-006: Прямой HTTPS-обмен и вебхуки между операторами

Статус: agreed\
Версия: v2\
Дата: 2026-12-15\
Решение проекта: v2 принята — Дмитрий Дубина, 2026-12-15 ([SRC-024](../../incoming/session/2026-12-15-q020-q028-decisions.md), [Q-020](../questions/Q-020-event-record-recovery.md), [Q-021](../questions/Q-021-delivery-guarantees-edition.md)); v1 — 2026-12-14 ([SRC-016](../../incoming/session/2026-12-14-https-webhooks-transport.md))\
Связанный ADR: [ADR-006](../adr/ADR-006-https-webhooks.md), accepted\
Заменяет: [RFC-002](RFC-002-websocket.md), superseded\
Связанные документы: [RFC-004](RFC-004-auction-master.md), [RFC-005](RFC-005-command-event-read.md) (v2), [RFC-011](RFC-011-idempotency-header-and-state-version.md), [Q-012](../questions/Q-012-operation-delivery.md)

## Основания

- [SRC-016](../../incoming/session/2026-12-14-https-webhooks-transport.md) — решение проекта принять прямой HTTPS POST для команд и вебхуков событий с `Idempotency-Key`, убрать WebSocket и прочие варианты межоператорского транспорта · прямо.
- [NC-003#N1](../../concepts/nc-003-data-exchange-portal.md#N1), [NC-003#N2](../../concepts/nc-003-data-exchange-portal.md#N2), [NC-008#N7](../../concepts/nc-008-announcement.md#N7), [NC-009#N6](../../concepts/nc-009-bidding.md#N6), [NC-009#N10](../../concepts/nc-009-bidding.md#N10) — прямой обмен между операторами и передача записей об обмене на специальный портал · по указанным пунктам разбора.
- [NC-003#N4](../../concepts/nc-003-data-exchange-portal.md#N4), [NC-003#N15](../../concepts/nc-003-data-exchange-portal.md#N15), [PPT-exchange-creator-signature](../requirements/preproject/PPT-exchange-creator-signature.md) — подпись создавшего оператора, её проверка получателем и защита канала · по указанным пунктам и ППТ.
- [RFC-004](RFC-004-auction-master.md), [RFC-005](RFC-005-command-event-read.md), [Q-012](../questions/Q-012-operation-delivery.md) — адресация мастеру объекта, идемпотентные команды/события, обычное чтение и уточняемые параметры доставки · см. документы.

## Проблема и альтернативы

Операторам UZEX, EBIRJA, Hayotbirja и Cooperation нужен единый транспорт для команд владельцу объекта, рассылки событий об изменениях и обычных запросов чтения.

- **Постоянная сетка двусторонних соединений WebSocket ([RFC-002](RFC-002-websocket.md)):** отклонена проектом ([SRC-016](../../incoming/session/2026-12-14-https-webhooks-transport.md)). Постоянные сокеты между независимыми площадками осложняют прохождение межсетевых экранов, балансировку нагрузки между несколькими репликами бэкенда и диагностику, при этом всё равно требуют прикладного журнала отправки, подтверждений, повторов и дедупликации.
- **Общая центральная брокерная шина:** отклонена проектом ([SRC-008](../../incoming/session/2026-12-10-api-websocket-rfc.md), [SRC-016](../../incoming/session/2026-12-14-https-webhooks-transport.md)) как лишняя общая инфраструктурная зависимость и единая точка отказа для прямого обмена операторов.
- **Прямой HTTPS-обмен (`POST` для команд и вебхуков событий с `Idempotency-Key`, `GET` для чтения):** выбранное решение проекта. Стандартно проходит корпоративные прокси и балансировщики, не держит состояние соединения между репликами сервиса и проверяется обычными HTTP-инструментами.

## Текст предложения v2 (принято проектом)

1. Единственный межоператорский транспорт — прямые запросы **HTTPS (HTTP поверх TLS)** между площадками и `special_portal`, без постоянных соединений WebSocket и без центрального брокера-посредника.
2. **Команды** передаются синхронным запросом `HTTPS POST` напрямую владельцу целевого объекта (для аукциона — мастер-оператору по [RFC-004](RFC-004-auction-master.md) / [ADR-007](../adr/ADR-007-auction-master.md)) с обязательным HTTP-заголовком **`Idempotency-Key`** (без `202 Accepted` и без поллинга операций; [RFC-005 v2](RFC-005-command-event-read.md), [RFC-011](RFC-011-idempotency-header-and-state-version.md)). При сетевом сбое, таймауте, `429` или `5xx` отправитель повторяет тот же `POST` с тем же `Idempotency-Key`.
3. **События** доставляются отправителем через исходящие `HTTPS POST` (**вебхуки**) на входящие HTTPS-эндпоинты получателей **без заголовка `Idempotency-Key`**. Каждый вебхук несёт уникальный **`event_id`** и монотонный **`state_version`** в рамках единого ключа потока **`(entity_type, entity_id)`** (у суточных пакетов рейтинга код оператора входит в `entity_id` как `<YYYY-MM-DD>:<operator>`, [Q-020](../questions/Q-020-event-record-recovery.md), [RFC-011](RFC-011-idempotency-header-and-state-version.md), [SRC-025](../../incoming/session/2026-12-15-http-errors-branches-bidding-hash.md)). Для каждого получателя доставка, подтверждение (`200 OK WebhookAck`) и повторы учитываются независимо.
4. **Чтение и дозапрос пропущенных записей:** запросы `HTTPS GET` выполняются без `Idempotency-Key` и не создают долговечных операций. При пропуске версий (`state_version > local + 1`) получатель дозапрашивает пропущенные подписанные записи через `?since_version=N`, а `GET`-снимки (с подписью владельца) использует для быстрого первичного старта и сверки.

*(Предыдущая редакция `v1`, указывавшая `Idempotency-Key` на вебхуках и чтение статуса операции по ключу, заменена редакцией `v2` по [Q-021](../questions/Q-021-delivery-guarantees-edition.md) и [SRC-024](../../incoming/session/2026-12-15-q020-q028-decisions.md).)*

## Последствия и открытые детали

- Каждый оператор публикует и поддерживает входящий HTTPS-эндпоинт для приёма вебхуков и, выступая владельцем объекта, эндпоинты команд и чтения; масштабирование за обычным HTTP-балансировщиком не требует привязки сокетов к репликам.
- Отправителю вебхуков и команд нужен надёжный исходящий журнал (outbox) с повторами по каждому адресату; получателю — хранилище обработанных `Idempotency-Key` и результатов на согласованное окно дедупликации.
- Требования нормы о передаче записей обмена на специальный портал ([NC-003#N2](../../concepts/nc-003-data-exchange-portal.md#N2)), подписи оператора-источника ([PPT-exchange-creator-signature](../requirements/preproject/PPT-exchange-creator-signature.md)), исправлении новой записью ([PPT-exchange-correction-link](../requirements/preproject/PPT-exchange-correction-link.md)) и пятилетнем журнале аудита ([NC-003#N16](../../concepts/nc-003-data-exchange-portal.md#N16)) полностью сохраняются поверх HTTPS.
- Принятие транспорта не закрывает параметры прикладного протокола в [Q-012](../questions/Q-012-operation-delivery.md) и [контракте обмена](../integrations/platforms/exchange.md):
  - базовые URL операторов, маршруты эндпоинтов и версионирование;
  - взаимная аутентификация площадок (mTLS / токены) и формат передачи ЭЦП создателя записи;
  - разграничение синхронного ответа (`200 OK`) и асинхронной приёмки (`202 Accepted`), код конфликта содержимого при том же ключе (`409 Conflict`);
  - таймауты HTTP-запросов, расписание повторов с экспоненциальной задержкой и джиттером, предельный срок доставки и срок хранения `Idempotency-Key`;
  - защита от устаревших вебхуков относительно прочитанного по `GET` снимка (версия/порядковый номер состояния).

## Позиции участников по v2

Решение принято проектом по [порядку принятия решений](../participants.md) и действует для проектирования контракта. Официальные позиции участников фиксируются по мере их подключения; строки `pending` действию решения проекта не мешают.

| Участник | Представитель | Позиция | Версия | Дата | Основание / замечание |
|---|---|---|---|---|---|
| UZEX | Не назначен | pending | — | — | Нет подтверждения |
| EBIRJA | Не назначен | pending | — | — | Нет подтверждения |
| Hayotbirja | Не назначен | pending | — | — | Нет подтверждения |
| Cooperation | Не назначен | pending | — | — | Нет подтверждения |
| Special Portal | Не назначен | pending | — | — | Добавлен по Q-022 |

## Критерий завершения

Решение проекта по v1 принято и отражено в [ADR-006](../adr/ADR-006-https-webhooks.md) и черновом [контракте обмена](../integrations/platforms/exchange.md). Прикладные параметры HTTP-контракта дорабатываются в [Q-012](../questions/Q-012-operation-delivery.md); согласование итогового протокола всеми операторами выполняется по [порядку участников](../participants.md).

## История версий и позиций

- 2026-12-14: v1 создана и принята решением проекта (`agreed`, автор решения — Дмитрий Дубина, [SRC-016](../../incoming/session/2026-12-14-https-webhooks-transport.md)) взамен отклонённого предложения о WebSocket ([RFC-002](RFC-002-websocket.md), `superseded`). Позиции операторов — `pending`.
- 2026-12-15: v2 принята решением проекта (`agreed`, Дмитрий Дубина, [SRC-024](../../incoming/session/2026-12-15-q020-q028-decisions.md), [Q-020](../questions/Q-020-event-record-recovery.md), [Q-021](../questions/Q-021-delivery-guarantees-edition.md)): согласовано с [RFC-005 v2](RFC-005-command-event-read.md) и [RFC-011](RFC-011-idempotency-header-and-state-version.md) (`Idempotency-Key` только на синхронных командах; вебхуки с `event_id` и единым ключом `(entity_type, entity_id)` + `state_version` по [SRC-025](../../incoming/session/2026-12-15-http-errors-branches-bidding-hash.md), дозапрос записей `since_version`). Позиции участников — `pending`.
