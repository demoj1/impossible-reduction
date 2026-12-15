# ADR-006: Прямой HTTPS-обмен (команды, вебхуки событий и чтение) между операторами

Статус: accepted\
Дата: 2026-12-15 (обновлено под v2)\
Решение: пользователь (Дмитрий Дубина), 2026-12-14 ([SRC-016](../../incoming/session/2026-12-14-https-webhooks-transport.md)) и 2026-12-15 ([SRC-024](../../incoming/session/2026-12-15-q020-q028-decisions.md), [Q-020](../questions/Q-020-event-record-recovery.md), [Q-021](../questions/Q-021-delivery-guarantees-edition.md))\
Лист решения: [RFC-006](../proposals/RFC-006-https-webhooks.md) (v2, agreed; заменяет [RFC-002](../proposals/RFC-002-websocket.md))

## Контекст

- Четыре оператора ([участники](../participants.md)) обмениваются командами к владельцу объекта, уведомлениями о свершившихся событиях и запросами чтения напрямую · по [NC-003#N1](../../concepts/nc-003-data-exchange-portal.md#N1), [NC-008#N7](../../concepts/nc-008-announcement.md#N7), [NC-009#N6](../../concepts/nc-009-bidding.md#N6), [NC-009#N10](../../concepts/nc-009-bidding.md#N10).
- Ранее в [RFC-002](../proposals/RFC-002-websocket.md) рассматривалась сетка постоянных двусторонних соединений WebSocket без центрального брокера · по [SRC-008](../../incoming/session/2026-12-10-api-websocket-rfc.md).
- Постоянные сокеты между независимыми площадками создают эксплуатационные риски на межсетевых экранах и балансировщиках с несколькими репликами сервисов, не избавляя от реализации прикладного сохранения, подтверждений, повторов и дедупликации. В беседе 2026-12-14 пользователь принял решение перейти на HTTPS и вебхуки, убрав остальные варианты транспорта · прямо, [SRC-016](../../incoming/session/2026-12-14-https-webhooks-transport.md).

## Варианты

| Вариант | Суть | Оценка |
|---|---|---|
| HTTPS REST + Webhooks | Команды и события — прямые `HTTPS POST` с `Idempotency-Key`; чтение — `HTTPS GET` | Простой stateless-транспорт, стандартная балансировка, межсетевые экраны и отладка. Выбран проектом |
| Прямой WebSocket ([RFC-002](../proposals/RFC-002-websocket.md)) | Постоянные двусторонние соединения `wss` между каждой парой операторов | Сложность удержания сокетов между репликами, прокси и сетями при необходимости тех же прикладных очередей и подтверждений. Отклонён (`superseded`) |
| Центральная брокерная шина | Общий брокер сообщений между всеми площадками | Дополнительная общая инфраструктура и единая точка отказа. Отклонён |

## Решение

Принят вариант **прямого HTTPS-обмена и вебхуков** по тексту [RFC-006 v2](../proposals/RFC-006-https-webhooks.md) и [RFC-011](../proposals/RFC-011-idempotency-header-and-state-version.md):

1. Межоператорский обмен выполняется напрямую по **HTTPS** без WebSocket и без центрального брокера.
2. **Команды** отправляются синхронным `HTTPS POST` владельцу объекта с HTTP-заголовком `Idempotency-Key` (хранение ответа в `command_results` 30 дней, без `202` и без поллинга операций); при сетевом сбое, таймауте, `429` или `5xx` отправитель повторяет тот же `POST` с тем же `Idempotency-Key`.
3. **События** рассылаются `HTTPS POST` (вебхуками) без `Idempotency-Key`: каждое событие несёт уникальный `event_id` и монотонный `state_version` внутри потока `(entity_type, entity_id)` (у суточных пакетов рейтинга код оператора входит в `entity_id` как `<YYYY-MM-DD>:<operator>`, [Q-020](../questions/Q-020-event-record-recovery.md), [SRC-025](../../incoming/session/2026-12-15-http-errors-branches-bidding-hash.md)).
4. **Чтение и восстановление** выполняются `HTTPS GET` без `Idempotency-Key`: дозапрос пропущенных подписанных записей по `since_version` и чтение подписанных снимков для быстрого старта.

Это решение проекта по [порядку принятия решений](../participants.md), а не согласованная всеми операторами позиция; лист позиций участников ведётся только в [RFC-006](../proposals/RFC-006-https-webhooks.md).

## Последствия

- Каждый оператор обеспечивает входящий HTTPS-эндпоинт для вебхуков и исходящую очередь доставки (outbox) с независимым учётом подтверждений каждого адресата, а также хранение `Idempotency-Key` на окно дедупликации.
- Обязательства по подписи создателя сведений ([PPT-exchange-creator-signature](../requirements/preproject/PPT-exchange-creator-signature.md)), ссылкам исправлений ([PPT-exchange-correction-link](../requirements/preproject/PPT-exchange-correction-link.md)), передаче записей на специальный портал ([NC-003#N2](../../concepts/nc-003-data-exchange-portal.md#N2)) и аудиту ([NC-003#N16](../../concepts/nc-003-data-exchange-portal.md#N16)) реализуются на прикладном уровне поверх HTTPS.
- Конкретные URL, аутентификация (mTLS/подписи), коды ответов, таймауты, расписание повторов и сроки хранения ключей определяются в [контракте обмена](../integrations/platforms/exchange.md) и [Q-012](../questions/Q-012-operation-delivery.md).

## Связи

- Лист решения: [RFC-006](../proposals/RFC-006-https-webhooks.md); заменённое предложение: [RFC-002](../proposals/RFC-002-websocket.md) (`superseded`).
- Связанные базовые предложения и вопросы: [RFC-004](../proposals/RFC-004-auction-master.md), [RFC-005](../proposals/RFC-005-command-event-read.md), [RFC-001](../proposals/RFC-001-auction-state.md), [RFC-003](../proposals/RFC-003-external-api-by-state.md), [Q-012](../questions/Q-012-operation-delivery.md).
- Контракт обмена: [doc/integrations/platforms/exchange.md](../integrations/platforms/exchange.md).
