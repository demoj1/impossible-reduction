# ADR-009: Денежные суммы в тийинах (`Money`, `PriceMoney`), единые конверты и акторы обмена

Статус: accepted\
Дата: 2026-12-14\
Решение: пользователь (Дмитрий Дубина), 2026-12-14 — [SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md), [SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md), [SRC-020](../../incoming/session/2026-12-14-rfc-signoff-packs-and-audit.md)\
Лист решения: [RFC-010](../proposals/RFC-010-money-envelopes-and-actors.md) (v1, agreed)

## Контекст

- Межоператорский обмен поверх прямого HTTPS ([ADR-006](ADR-006-https-webhooks.md)) и идемпотентных команд/событий ([ADR-008](ADR-008-command-event-read.md)) охватывает торги, задатки и сборы, предотбор, договоры и рейтинг.
- В существующих сервисах площадок денежные суммы исторически хранятся по-разному (в том числе в сумах `float` с раздельными полями НДС), что при межсистемном обмене ведёт к ошибкам округления и неоднозначности базы НДС.
- Помимо четырёх операторов площадок, в обмене участвует внешний специальный информационный портал ([Q-006](../questions/Q-006-admission-owner.md), `agreed`), рассылающий собственные подписанные события.

## Варианты

- **Суммы в сумах (`float`/`decimal`) или единая структура с дублирующим полем `amount` и нетипизированным `nds`:** риск ошибок округления и расхождения `amount` с `with_nds`/`without_nds`. Отклонено ([SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md)).
- **Целые тийины (`int64 >= 0`) в двух специализированных структурах `Money` и `PriceMoney` + единые конверты `CommandEnvelope` / `EventEnvelope` / `PortalEventEnvelope`:** выбранное решение проекта.

## Решение

Принято предложение [RFC-010 v1](../proposals/RFC-010-money-envelopes-and-actors.md) (формализовано в [common.tsp](../integrations/platforms/schemas/common.tsp)):

1. Все денежные суммы в обмене передаются строго в целых **тийинах** (`Tiyin`, `int64 >= 0`, `1 UZS = 100 тийинов`):
   - `Money { amount, currency }` — для сумм без налоговой разбивки (задатки, доп. задатки, сборы РКП, пороги покрытия и шаг);
   - `PriceMoney { currency, without_nds, with_nds, nds_amount, nds_rate }` — для цен, ставок и сумм договоров/этапов (`with_nds == without_nds + (nds_amount ?? 0)`).
2. Сетевые участники типизированы перечислениями `OperatorCode` (4 оператора) и `ExchangeActorCode` (4 оператора + `special_portal`) с раздельными моделями ЭЦП (`OperatorSignature`, `PortalSignature`, `OfficialSignature`, `ParticipantSignature`).
3. Все команды используют `CommandEnvelope` с синхронным `POST` и HTTP-заголовком `Idempotency-Key` (ответ `CommandResponse`, хранение 30 дней), а события — `EventEnvelope` / `PortalEventEnvelope` с монотонным `state_version` без `Idempotency-Key` (подробности и сценарии — [RFC-011](../proposals/RFC-011-idempotency-header-and-state-version.md)) и ссылкой `replaces_operation_id` при исправлении записи новой записью.

Лист позиций операторов ведётся только в [RFC-010](../proposals/RFC-010-money-envelopes-and-actors.md).

## Последствия

- Исключены ошибки плавающей точки при расчёте задатков 3 %, сборов 0,5 %, порога антидемпинга 20 % и сумм договоров между разными языками программирования площадок.
- Все предметные контуры ([RFC-007](../proposals/RFC-007-special-auction-state-commands-events.md), [RFC-008](../proposals/RFC-008-prequalification-long-short-list.md), [RFC-009](../proposals/RFC-009-contract-execution-and-nightly-rating.md)) переиспользуют один и тот же базовый модуль `common.tsp`, синхронный `CommandResponse` и единый формат `WebhookAck` (`applied | stale_ignored | resync_triggered`).
- Прикладные параметры доставки и канонизации остаются в [Q-007](../questions/Q-007-auction-id.md), [Q-010](../questions/Q-010-company-matching.md), [Q-011](../questions/Q-011-hashing.md) и [Q-012](../questions/Q-012-operation-delivery.md).

## Связи

- Лист решения: [RFC-010](../proposals/RFC-010-money-envelopes-and-actors.md).
- Выполняет: [PPT-exchange-creator-signature](../requirements/preproject/PPT-exchange-creator-signature.md), [PPT-exchange-correction-link](../requirements/preproject/PPT-exchange-correction-link.md).
- Связанные решения: [ADR-006](ADR-006-https-webhooks.md), [ADR-007](ADR-007-auction-master.md), [ADR-008](ADR-008-command-event-read.md), [Q-006](../questions/Q-006-admission-owner.md).
