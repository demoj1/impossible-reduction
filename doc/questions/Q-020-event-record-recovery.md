# Q-020: Обозначение записи события и восстановление пропущенных записей

Статус: closed\
Создан: 2026-12-15\
Кому адресован: проект (архитектурное решение — Дмитрий Дубина, [SRC-012](../../incoming/session/2026-12-10-normative-base-scope.md)); операторы — по мере подключения

## Вопрос

Чем в обмене обозначается отдельная запись события и как получатель получает записи, которые он пропустил: достаточно ли одного счётчика `state_version` и чтения снимка у владельца?

## Основание и влияние

Вопрос открыт по [проверке модели v1](../research/exchange-model-v1-review.md) ([SRC-022](../../incoming/session/2026-12-15-model-review.md)); формулировка — предложение агента.

- [RFC-011](../proposals/RFC-011-idempotency-header-and-state-version.md), правило 2 — у вебхука нет ключа; дубли, порядок и пропуски определяются по `state_version`; при пропуске получатель читает снимок · прямо.
- [F1](../research/exchange-model-v1-review.md#F1) — у события не осталось собственного обозначения, а полтора десятка полей схем ссылаются на запись через `*_operation_id` · по исследованию.
- [F2](../research/exchange-model-v1-review.md#F2) — после чтения снимка получатель знает состояние, но не имеет пропущенных подписанных записей · по исследованию.
- [F3](../research/exchange-model-v1-review.md#F3) — перестановка вебхуков при независимых `POST` — обычный случай, каждый раз вызывает чтение снимка у владельца · выведено из модели.
- [F4](../research/exchange-model-v1-review.md#F4) — равная версия считается дублем без сравнения содержимого: откат владельца из копии и два писателя при смене ведущего оператора остаются незамеченными · выведено из модели.
- Требования, которые затронуты: [PPT-exchange-correction-link](../requirements/preproject/PPT-exchange-correction-link.md) (у записи есть обозначение; получатель хранит и прежнюю запись, и исправление), [PPT-exchange-creator-signature](../requirements/preproject/PPT-exchange-creator-signature.md), [PPT-long-list-record-history](../requirements/preproject/PPT-long-list-record-history.md); нормы — [NC-003#N5](../../concepts/nc-003-data-exchange-portal.md#N5), [NC-003#N6](../../concepts/nc-003-data-exchange-portal.md#N6), [NC-003#N16](../../concepts/nc-003-data-exchange-portal.md#N16) · по указанным пунктам и ППТ.
- Смежные: [Q-012](Q-012-operation-delivery.md) — параметры доставки; [Q-011](Q-011-hashing.md) — цепочка событий и хеш.

Влияние: от ответа зависят конверт события, все поля-ссылки на записи, состав операций чтения и то, что оператор кладёт в журнал аудита.

## Варианты

Предложения агента, не решение.

1. Оставить как есть: один `state_version`, при пропуске — снимок. Просто; записи приложения 5 у получателя неполны, ссылки `*_operation_id` некуда направить.
2. Добавить событию обозначение и чтение записей по диапазону версий (`от версии N`): получатель добирает сами записи, снимок остаётся для быстрого старта.
3. Вариант 2 и сцепление записей: каждая несёт хеш предыдущей. Получатель замечает подмену, откат и второго писателя.
4. Разделить потоки: для аукциона — состояние и снимок; для Long list, договоров и рейтинга — журнал записей.

## Предлагаемое решение

Версия v1 (вариант 2): в `EventEnvelope` и `PortalEventEnvelope` добавляется глобально уникальный идентификатор события `event_id` (`EventId`), ключ дедупликации и упорядочивания вебхуков — единый `(entity_type, entity_id)` + `state_version` (у суточного пакета рейтинга `rating_daily_metrics` код оператора входит в `entity_id` как `<YYYY-MM-DD>:<operator>`, `RatingDailyMetricsId`, поэтому `sender` в ключе не нужен и смена ведущего оператора Long list не вызывает лишний resync · уточнение [SRC-025](../../incoming/session/2026-12-15-http-errors-branches-bidding-hash.md)), добавляются `HTTPS GET`-методы дозапроса пропущенных подписанных записей `?since_version=N` (`listAuctionEvents`, `listLongListEvents`, `listContractEvents`, `listRatingEvents`) и `getWinnerContractRefusal`, а `GET`-снимки сущностей несут подпись владельца. Хеш-цепочка (`prev_hash`) не вводится.

## Решение проекта

Принято проектом — Дмитрий Дубина, 2026-12-15 ([SRC-024](../../incoming/session/2026-12-15-q020-q028-decisions.md)): вариант 2.

## Позиции операторов

Версия решения: v1.
[Участники](../participants.md) подключаются по мере работы; строка pending решению не мешает.

| Оператор | Представитель | Позиция | Версия | Дата | Основание / замечание |
|---|---|---|---|---|---|
| UZEX | Не назначен | pending | — | — | Нет подтверждения |
| EBIRJA | Не назначен | pending | — | — | Нет подтверждения |
| Hayotbirja | Не назначен | pending | — | — | Нет подтверждения |
| Cooperation | Не назначен | pending | — | — | Нет подтверждения |

## Применение решения

Выполнено 2026-12-15:
- TypeSpec-схемы `v0.5`: [common.tsp](../integrations/platforms/schemas/common.tsp), [events.tsp](../integrations/platforms/schemas/events.tsp), [prequalification.tsp](../integrations/platforms/schemas/prequalification.tsp), [execution-and-rating.tsp](../integrations/platforms/schemas/execution-and-rating.tsp), [main.tsp](../integrations/platforms/schemas/main.tsp) и пересобранный `generated/`.
- Обновлены [RFC-005 v2](../proposals/RFC-005-command-event-read.md), [RFC-006 v2](../proposals/RFC-006-https-webhooks.md), [RFC-011](../proposals/RFC-011-idempotency-header-and-state-version.md), [exchange.md](../integrations/platforms/exchange.md) и все три сквозных гайда с JSON-примерами.

## История версий и позиций

- 2026-12-15: вопрос открыт по проверке модели v1 ([SRC-022](../../incoming/session/2026-12-15-model-review.md)).
- 2026-12-15: принято решение проекта (v1, вариант 2) и применено в схемах, RFC и гайдах — статус `closed` ([SRC-024](../../incoming/session/2026-12-15-q020-q028-decisions.md)).
