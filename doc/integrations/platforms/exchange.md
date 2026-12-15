# Команды, события и чтение между площадками

Статус: проектный базовый контракт (`v0.6`, позиции остальных участников — `pending`, вынесен в [4 пачки RFC на подпись](../../proposals/signoff-packs.md)).\
Основания: [RFC-004](../../proposals/RFC-004-auction-master.md) ([ADR-007](../../adr/ADR-007-auction-master.md)), [RFC-005 v2](../../proposals/RFC-005-command-event-read.md) ([ADR-008](../../adr/ADR-008-command-event-read.md)), [RFC-006 v2](../../proposals/RFC-006-https-webhooks.md) ([ADR-006](../../adr/ADR-006-https-webhooks.md)), [RFC-010](../../proposals/RFC-010-money-envelopes-and-actors.md) ([ADR-009](../../adr/ADR-009-money-envelopes-and-actors.md)), [RFC-011](../../proposals/RFC-011-idempotency-header-and-state-version.md). Формальные схемы всех `41` маршрута и `214` моделей скомпилированы на TypeSpec в [schemas/README.md](schemas/README.md).

## Три способа взаимодействия

| Взаимодействие | Транспорт (ADR-006, RFC-011) | Защита от дублей и порядка | Пример |
|---|---|---|---|
| Команда | Синхронный `HTTPS POST` владельцу + заголовок `Idempotency-Key` | Таблица `command_results` (30 дней) + `body_sha256` в одной транзакции | Подать ставку мастеру (`200 OK` с `CommandResponse`) |
| Событие (вебхук) | `HTTPS POST` получателю **без `Idempotency-Key`** | `event_id` + единый ключ потока `(entity_type, entity_id)` и `state_version` (`<= local` → `stale_ignored`, `> local + 1` → дозапрос `since_version`); у пакета рейтинга `entity_id = <YYYY-MM-DD>:<operator>` | Ставка принята, аукцион завершён (`200 OK` с `WebhookAck`) |
| Обычный запрос чтения | `HTTPS GET` | Идемпотентен по природе HTTP | Дозапросить пропущенные записи (`since_version`) или получить подписанный снимок |

Никаких асинхронных `202 Accepted`, статусов `accepted/processing` и отдельного чтения статуса операции по ключу нет: при непонятном исходе (таймаут, обрыв, `5xx`) отправитель просто повторяет тот же `POST` с тем же `Idempotency-Key` ([RFC-011](../../proposals/RFC-011-idempotency-header-and-state-version.md)).

## Конверт команды и события ([common.tsp](schemas/common.tsp))

| Поле | Где передаётся | Смысл |
|---|---|---|
| `Idempotency-Key` | **Только HTTP-заголовок команд** | Постоянный глобально уникальный ключ команды; в JSON-теле не дублируется, на вебхуках не передаётся |
| `event_id` | JSON-тело **событий** | Глобально уникальный идентификатор подписанной записи события для ссылок (`replaces_operation_id` и др.) и 5-летнего аудита ([Q-020](../../questions/Q-020-event-record-recovery.md)) |
| `kind` | JSON-тело | `"command"` или `"event"` |
| `type` | JSON-тело | Имя конкретного действия или события |
| `schema_version` | JSON-тело | Версия формата (`"1.0"`) |
| `sender` | JSON-тело | Код отправителя (`OperatorCode` или `special_portal`) |
| `entity_type` / `entity_id` | JSON-тело | Сущность и её глобальный идентификатор |
| `state_version` | JSON-тело **событий** и `GET`-снимков | Монотонный счётчик (`1, 2, 3...`) у владельца — единственный ключ дедупликации, порядка и обнаружения дырок вебхуков |
| `created_at` | JSON-тело | Время создания сообщения; при повторах не меняется |
| `causation_id` | JSON-тело (опционально) | Ссылка на породившую команду/событие |
| `replaces_operation_id` | JSON-тело событий (опционально) | Ссылка на исправляемую запись ([PPT-exchange-correction-link](../../requirements/preproject/PPT-exchange-correction-link.md)) |
| `operator_signature` / `portal_signature` | JSON-тело | Обязательная ЭЦП создателя (`pkcs7_b64`) |
| `payload` | JSON-тело | Предметные данные конкретного сообщения |

**Формат денежных сумм ([ADR-009](../../adr/ADR-009-money-envelopes-and-actors.md)):** строго целые **тийины** (`Tiyin`, `int64 >= 0`, `1 UZS = 100 тийинов`):
- `Money { amount, currency }` — задатки, доп. задатки, комиссионные сборы, пороги и шаг;
- `PriceMoney { currency, without_nds, with_nds, nds_amount, nds_rate }` — цены позиций, ставки и суммы договоров (`with_nds == without_nds + (nds_amount ?? 0)`).

## Доставка, ретраи и восстановление ([RFC-011](../../proposals/RFC-011-idempotency-header-and-state-version.md))

1. **Команды (`*CommandApi` в [main.tsp](schemas/main.tsp)):**
   - Отправитель сохраняет команду со стабильным `Idempotency-Key` в `outbox` и делает синхронный `HTTPS POST`.
   - Получатель в одной БД-транзакции проверяет `command_results(idempotency_key PK, body_sha256, status_code, response_json, created_at)`:
     - ключ уже был с тем же `body_sha256` → возвращает прежний `status_code` и `response_json` (`200` или `422`);
     - ключ уже был с другим `body_sha256` → возвращает `409 Conflict`;
     - новый ключ → выполняет команду, сохраняет ответ в `command_results` (срок хранения — **30 дней**) и отдаёт его синхронно.
   - На таймаут / разрыв сети / `429` / `5xx` отправитель повторяет **тот же `POST` с тем же `Idempotency-Key`** (до **24 часов**; для ставок — пока торги идут). На `400`, `401`, `403`, `409`, `422` ретраев нет.
2. **Вебхуки событий (`OperatorEventWebhookApi` в [main.tsp](schemas/main.tsp)):**
   - Отправитель сохраняет событие в `outbox` и доставляет его каждому получателю независимо до получения `200 OK` (`WebhookAck`).
   - Получатель сверяет `event.state_version` со своей локальной `local_version` по единому ключу потока `(entity_type, entity_id)` (у суточных пакетов рейтинга код оператора входит в `entity_id` как `<YYYY-MM-DD>:<operator>`, поэтому `sender` в ключе не нужен и переезд записи Long list к новому ведущему оператору проходит без сброса счётчика):
     - `<= local_version` → игнорирует (`stale_ignored`, `200 OK`);
     - `== local_version + 1` → применяет и сохраняет подписанную запись по `event_id` (`applied`, `200 OK`);
     - `> local_version + 1` → дозапрашивает пропущенные подписанные записи через `?since_version=<local_version>` (`resync_triggered`, `200 OK`, [Q-020](../../questions/Q-020-event-record-recovery.md)).
3. **Обычное чтение (`HTTPS GET`):** не требует `Idempotency-Key` и не создаёт записей в `command_results`. Полный перечень `41` маршрута — в [schemas/main.tsp](schemas/main.tsp) и автогенерируемом [api-reference.md](schemas/generated/api-reference.md).

## Сценарий потери ответа на ставку

`ebirja` отправляет ставку операцией `submitBid` ([main.tsp](schemas/main.tsp)) с заголовком `Idempotency-Key: cmd-eb-77`. Мастер `uzex` применяет ставку и в той же транзакции сохраняет ответ в `command_results`, но TCP-соединение рвётся. `ebirja` повторяет **тот же `POST` с тем же `Idempotency-Key: cmd-eb-77`** — `uzex` возвращает сохранённый `200 OK` `CommandResponse<SubmitBidResult>`, второй ставки не возникает.

Событие `auction.bid_accepted` (`state_version = 11`) мастер рассылает всем операторам вебхуком без `Idempotency-Key`; каждый получатель применяет его ровно один раз по `state_version`.

Прикладные параметры канала (mTLS/токены, расписание backoff, канонизация подписываемых байтов ЭЦП) открыты в [Q-012](../../questions/Q-012-operation-delivery.md). Подробная таблица действий при технических и бизнесовых ошибках по каждой из 10 команд — в [справочнике обработки ошибок](error-handling.md).
