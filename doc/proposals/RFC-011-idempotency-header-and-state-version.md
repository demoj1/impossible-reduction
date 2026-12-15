# RFC-011: Простой и надёжный HTTPS-обмен — синхронные команды с `Idempotency-Key` и вебхуки по `state_version`

Статус: agreed (принято решением проекта 2026-12-14 · по [SRC-021](../../incoming/session/2026-12-14-idempotency-header-and-state-version.md); позиции остальных операторов — `pending`, вынесено на подпись в [Пачке 2](signoff-packs.md))\
Версия: v1\
Связанные документы: [RFC-005](RFC-005-command-event-read.md) ([ADR-008](../adr/ADR-008-command-event-read.md)), [RFC-006](RFC-006-https-webhooks.md) ([ADR-006](../adr/ADR-006-https-webhooks.md)), [RFC-010](RFC-010-money-envelopes-and-actors.md) ([ADR-009](../adr/ADR-009-money-envelopes-and-actors.md)), [справочник обработки ошибок](../integrations/platforms/error-handling.md), [common.tsp](../integrations/platforms/schemas/common.tsp), [main.tsp](../integrations/platforms/schemas/main.tsp), [Q-012](../questions/Q-012-operation-delivery.md).

## Зачем этот RFC

В прямом HTTPS-обмене между 4 площадками и `special_portal` есть две крайности, обе вредные:
1. **Слишком наивно («давайте без ключей и версий»)** — тогда при первом же обрыве сети или ретрае случаются двойные ставки, откаты цены аукциона назад и «воскрешение» закрытых торгов.
2. **Слишком сложно («давайте асинхронный 202, машину статусов `accepted/processing/succeeded/rejected`, отдельный поллинг статуса операции по ключу и таблицы дедупликации на каждом вебхуке»)** — получается тяжёлый комбайн, который долго писать и легко сломать на гонках.

Этот RFC фиксирует **минимально достаточную, простую в реализации схему**, которая даёт 100 % нужных гарантий без лишних сущностей.

---

## Суть решения (v1): два простых правила

### Правило 1. Команды (`*CommandApi` в [main.tsp](../integrations/platforms/schemas/main.tsp)) — синхронно + HTTP-заголовок `Idempotency-Key`

- Все межоператорские команды (`submitBid`, `reportCollateralStatus`, `reportLongListIssue`, `submitRatingChecksum` и др. в [main.tsp](../integrations/platforms/schemas/main.tsp)) — это короткие транзакции в БД (~50 мс). Поэтому **никаких `202 Accepted`, никаких статусов `accepted/processing` и никакого отдельного эндпоинта поллинга операций**.
- Ключ идемпотентности передаётся **только в HTTP-заголовке `Idempotency-Key`** (в JSON-теле не дублируется — один источник истины).
- Обработчик держит одну таблицу `command_results(idempotency_key PK, body_sha256, status_code, response_json, created_at)` и в **одной БД-транзакции** выполняет команду и сохраняет её ответ (`200 OK` с `CommandResponse<TResult>` — включая структурированные доменные исходы вроде `accepted: false`, `released: false`, `received_before_deadline: false` — либо `422 Unprocessable Entity` с `CommandError` при нарушении предусловия/срока). Ошибки `400 / 401 / 403 / 404 / 409 / 429 / 5xx` в `command_results` не пишутся ([справочник обработки ошибок](../integrations/platforms/error-handling.md)).
- При повторе `POST` с тем же `Idempotency-Key`:
  - `body_sha256` совпал → возвращаем сохранённый `status_code` и `response_json` (`200` или `422`), повторного эффекта нет;
  - `body_sha256` отличается → возвращаем `409 Conflict` (баг отправителя).
- **Сроки с запасом без сложной математики:** отправитель ретраит максимум **24 часа** (для ставок — пока идут торги), получатель хранит `command_results` **30 дней**. Пересечение TTL и окна ретраев исключено.

### Правило 2. Вебхуки (`OperatorEventWebhookApi` в [main.tsp](../integrations/platforms/schemas/main.tsp)) — `event_id` + `(entity_type, entity_id, state_version)`, без `Idempotency-Key`

- Каждый вебхук приносит подписанную запись события с глобально уникальным **`event_id`** (для ссылок `replaces_operation_id` / `target_operation_id` / `metrics_operation_id` и 5-летнего аудита, [Q-020](../questions/Q-020-event-record-recovery.md)) и монотонным счётчиком **`state_version`** (`1, 2, 3, ...`) внутри единого ключа потока **`(entity_type, entity_id)`**. Для суточных пакетов рейтинга 4 операторов код оператора входит прямо в `entity_id` (`RatingDailyMetricsId = <YYYY-MM-DD>:<operator>`, например `2027-02-09:hayotbirja`), поэтому `sender` в ключе потока не нужен — а при смене ведущего оператора в Long list счётчик `state_version` продолжается без сброса и без лишнего resync ([SRC-025](../../incoming/session/2026-12-15-http-errors-branches-bidding-hash.md)).
- **`Idempotency-Key` на вебхуках не передаётся**, отдельная таблица ключей и TTL получателю вебхука **не нужны**.
- Вся логика получателя вебхука — три ветки по `state_version` внутри потока `(entity_type, entity_id)` (ответ всегда синхронный `200 OK` с `WebhookAck`):
  1. `event.state_version <= local.state_version` → **игнорируем** (дубль `==` или запоздавший ретрай `<`), возвращаем `200 OK` (`stale_ignored`), чтобы отправитель снял задачу с ретраев.
  2. `event.state_version == local.state_version + 1` → применяем событие, сохраняем подписанную запись по `event_id`, обновляем `local.state_version`, возвращаем `200 OK` (`applied`).
  3. `event.state_version > local.state_version + 1` → обнаружен пропуск промежуточных записей → запускаем **дозапрос пропущенных подписанных записей** через `HTTPS GET ...?since_version=<local.state_version>` (`listAuctionEvents`, `listLongListEvents`, `listContractEvents`, `listRatingEvents`), чтобы не терять подписанные записи и ссылки исправлений, и возвращаем `200 OK` (`resync_triggered`). `GET`-снимки сущностей (с подписью владельца) используются для первичного старта и быстрой сверки.

---

## Что конкретно сломается в проде, если этого не сделать

### Поломка 1 (нет `Idempotency-Key` на командах): двойная ставка или ложный отказ при обрыве ответа

1. `ebirja` отправляет ставку `98 млн` мастеру `uzex`. `uzex` принял и сохранил ставку, но TCP-соединение оборвалось до получения `200 OK`.
2. `ebirja` повторяет `POST`.
3. **Без `Idempotency-Key`:** `uzex` видит второй запрос как новую ставку — либо отклоняет её («цена не ниже текущей»), и `ebirja` показывает участнику «ставка не прошла», хотя он уже лидер, либо в другой команде применяет эффект дважды.
4. **С `Idempotency-Key` + `command_results`:** `ebirja` повторяет тот же `POST` с тем же заголовком и получает ровно тот же `200 OK` `CommandResponse<SubmitBidResult>`.

### Поломка 2 (`Idempotency-Key` и в заголовке, и в теле): война двух источников истины

Если ключ дублировать и в заголовке `Idempotency-Key`, и в JSON-поле `idempotency_key`, часть площадок проверяет заголовок (middleware на API-шлюзе), часть — тело, а при любом расхождении прокси/клиента возникают споры и лишние падения. Единственный источник истины на запросе — HTTP-заголовок `Idempotency-Key`.

### Поломка 3 (нет `state_version` на ставках): цена аукциона откатывается назад

1. На мастере `uzex` с разницей в секунду прошли две ставки: `v10` (`98 млн`, вебхук на `hayotbirja` словил таймаут и ушёл на ретрай через 5 сек) и `v11` (`96 млн`, долетел мгновенно).
2. Через 5 секунд прилетает ретрай `v10` (`98 млн`).
3. **Без `state_version`:** `hayotbirja` перезаписывает свой кэш, и цена на экране у участников **откатывается назад с `96` на `98 млн`**.
4. **С `state_version`:** `10 <= 11` → `stale_ignored` + `200 OK`, цена на экране не прыгает.

### Поломка 4 (нет `state_version` на статусах): «воскрешение» закрытого аукциона или заблокированного участника

- Аукцион уже перешёл в `completed` (`v15`) и задатки проигравших разблокированы — а следом доехал запоздавший ретрай `v14` (`bidding`). Без `state_version` витрина снова откроет торги.
- Участника приостановили в Long list (`v4`, `suspended` за долг), а ретрай `v3` (`active`) без `state_version` снова сделает его активным у соседа.
- Площадка сама сходила в `GET` и получила `v15`, а через секунду пришёл старый вебхук `v14` — `state_version` защищает от отката.

### Поломка 5 (нет `state_version` при потере вебхука): тихое расхождение базы

Если вебхук `v11` (переторжка `+10 минут`) пропал, а пришёл `v12`, без `state_version` получатель даже не узнает о дырке. Со `state_version` условие `12 > 10 + 1` автоматически запускает `GET` полного снимка у владельца.

### Почему нельзя заменить `state_version` на `created_at`

Часы разных серверов и реплик расходятся (NTP-дрейф), две операции за секунду могут иметь одинаковый или перевёрнутый `created_at`, а главное — по времени невозможно определить, было ли пропущено событие между `10:05:01` и `10:05:12`. Целое `state_version + 1` в БД владельца решает всё детерминированно.

---

## Матрица ретраев отправителя

| Исход `HTTPS POST` | Что делает отправитель |
|---|---|
| `200 OK` | Доставлено / исполнено (в том числе структурированный доменный отказ `accepted: false` / `released: false`); снимаем задачу из `outbox` |
| Таймаут, обрыв сети, `429` (учесть `Retry-After`), `5xx` | **Ретраим** с экспоненциальным backoff (до 24 ч; для ставок — пока торги открыты), **тем же телом и тем же `Idempotency-Key`** (для команд). Никогда не генерируем новый ключ без проверки состояния через `GET` |
| `400`, `401`, `403`, `404`, `422` | **Не ретраим** — окончательный отказ (ошибка схемы, подписи оператора, прав доступа, отсутствующей сущности или предусловия состояния) |
| `409 Conflict` | **Не ретраим** — баг отправителя (повторный `Idempotency-Key` с другим телом) |

---

## Что убрано из прежней схемы (упрощение)

- Удалены `OperationStatus` (`accepted | processing | succeeded | rejected`), `OperationRecord` и коды `202 Accepted` — все команды и вебхуки отвечают синхронно `200 OK` (или ошибкой `4xx`).
- Удалён отдельный эндпоинт чтения статуса операции по ключу (`OperationStatusReadApi`) — при непонятном исходе достаточно повторить исходный `POST` с тем же `Idempotency-Key`.
- Удалён `Idempotency-Key` с входящих вебхуков — для дедупликации и порядка вебхуков используется единый ключ потока `(entity_type, entity_id)` + `state_version` (для суточных пакетов рейтинга оператор входит в `entity_id` как `<YYYY-MM-DD>:<operator>`), а для ссылок на конкретную запись и аудита — `event_id` ([Q-020](../questions/Q-020-event-record-recovery.md), [SRC-025](../../incoming/session/2026-12-15-http-errors-branches-bidding-hash.md)).

---

## Открытые параметры (не блокируют подписание принципа)

- Формат строки `Idempotency-Key`, аутентификация канала (mTLS/токены), расписание backoff и включение заголовка в подписываемые байты ЭЦП — [Q-012](../questions/Q-012-operation-delivery.md).

---

## Позиции операторов по v1

| Оператор | Представитель | Позиция | Версия | Дата | Основание / замечание |
|---|---|---|---|---|---|
| UZEX | Не назначен | pending | — | — | Вынесено на подпись в Пачке 2 |
| EBIRJA | Не назначен | pending | — | — | Вынесено на подпись в Пачке 2 |
| Hayotbirja | Не назначен | pending | — | — | Вынесено на подпись в Пачке 2 |
| Cooperation | Не назначен | pending | — | — | Вынесено на подпись в Пачке 2 |
| Special Portal | Не назначен | pending | — | — | Добавлен по Q-022 |

## История версий

- `v1` (2026-12-14): принято решением проекта ([SRC-021](../../incoming/session/2026-12-14-idempotency-header-and-state-version.md)), отражено в [common.tsp](../integrations/platforms/schemas/common.tsp), [main.tsp](../integrations/platforms/schemas/main.tsp) и всех сквозных гайдах.
- Дополнение 2026-12-15 ([SRC-024](../../incoming/session/2026-12-15-q020-q028-decisions.md), [Q-020](../questions/Q-020-event-record-recovery.md), [Q-021](../questions/Q-021-delivery-guarantees-edition.md)): уточнено наличие `event_id` на событиях, составной ключ потока `(entity_type, entity_id, sender)` и дозапрос пропущенных записей `since_version`; [RFC-005](RFC-005-command-event-read.md) и [RFC-006](RFC-006-https-webhooks.md) обновлены до `v2`.
- Дополнение 2026-12-15 ([SRC-025](../../incoming/session/2026-12-15-http-errors-branches-bidding-hash.md)): жёстко разведены `200 OK` (`CommandResponse` со структурированным исходом `accepted: false` / `released: false` / `received_before_deadline: false`) и `422 Unprocessable Entity` (`CommandError` при нарушении предусловия/срока); во все 41 операции [main.tsp](../integrations/platforms/schemas/main.tsp) добавлены явные ответы `400`, `401`, `403`, `429` (закрытие [F43](../research/exchange-model-v1-review.md#F43)); ключ потока вебхуков упрощён до `(entity_type, entity_id)` без `sender` за счёт `RatingDailyMetricsId = <YYYY-MM-DD>:<operator>` (смена ведущего оператора Long list больше не вызывает лишний resync).
