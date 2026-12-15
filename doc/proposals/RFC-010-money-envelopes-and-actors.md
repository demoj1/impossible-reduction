# RFC-010: Базовый провод обмена — деньги в тийинах (`Money`, `PriceMoney`), конверты сообщений и акторы сети

Статус: agreed\
Версия: v1\
Дата: 2026-12-14\
Пачка на подпись: [Пачка 2 — Базовый провод обмена](signoff-packs.md#пачка-2-базовый-провод-деньги-в-тийинах-конверты-подписи-и-акторы-сети)\
Решение проекта: принято — Дмитрий Дубина, 2026-12-14 ([SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md), [SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md), [SRC-020](../../incoming/session/2026-12-14-rfc-signoff-packs-and-audit.md))\
Связанный ADR: [ADR-009](../adr/ADR-009-money-envelopes-and-actors.md), accepted\
Опирается на: [RFC-005](RFC-005-command-event-read.md) ([ADR-008](../adr/ADR-008-command-event-read.md)), [RFC-006](RFC-006-https-webhooks.md) ([ADR-006](../adr/ADR-006-https-webhooks.md)), [Q-006](../questions/Q-006-admission-owner.md) (`agreed`)\
Формальная схема: [common.tsp](../integrations/platforms/schemas/common.tsp)

## Основания

- [SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md) — прямое решение проекта передавать все денежные суммы строго в целых **тийинах** (`Tiyin`, `int64 >= 0`) и разделить их на две структуры без дублирующего поля `amount` в ценах: `Money` (суммы без налога) и `PriceMoney` (цены и ставки с НДС) · прямо.
- [SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md) и [Q-006](../questions/Q-006-admission-owner.md) (`agreed`) — выделение специального информационного портала (`special_portal`) как пятого участника сетевого обмена наряду с четырьмя операторами · по решению проекта.
- [SRC-020](../../incoming/session/2026-12-14-rfc-signoff-packs-and-audit.md) — поручение оформить все закреплённые проектом базовые правила в самостоятельные RFC внутри пачек на подпись операторам · прямо.
- Пункты разбора и ППТ: [NC-003#N4](../../concepts/nc-003-data-exchange-portal.md#N4)–[NC-003#N6](../../concepts/nc-003-data-exchange-portal.md#N6), [PPT-exchange-creator-signature](../requirements/preproject/PPT-exchange-creator-signature.md) (подпись создателя записи), [PPT-exchange-correction-link](../requirements/preproject/PPT-exchange-correction-link.md) (исправление только новой записью со ссылкой на прежнюю).

## Проблема и альтернативы

Во всех трёх предметных контурах ([RFC-007](RFC-007-special-auction-state-commands-events.md), [RFC-008](RFC-008-prequalification-long-short-list.md), [RFC-009](RFC-009-contract-execution-and-nightly-rating.md)) используются одни и те же примитивы: деньги, подписи, ссылки на организации и документы, конверты команд/событий и квитанции приёмки вебхуков.

1. **Деньги в сумах с плавающей точкой (`float`) или единая 5-польная структура `{ amount, currency, with_nds, without_nds, nds }`:** отклонены. Дробные сумы дают ошибки округления между языками, а одновременное присутствие `amount` рядом с `with_nds`/`without_nds` и нетипизированного `nds` (ставка или сумма?) создаёт рассинхрон и двусмысленность.
2. **Единый плоский список отправителей только из 4 операторов:** не покрывает исходящие вебхуки и подписи специального портала по комиссии, Short list и сверке рейтинга ([Q-006](../questions/Q-006-admission-owner.md)).
3. **Два строгих целочисленных денежных типа в тийинах (`Money` и `PriceMoney`), явные коды 5 сетевых узлов и единые параметризованные конверты ([common.tsp](../integrations/platforms/schemas/common.tsp)):** выбранное решение проекта.

## Текст предложения v1 (принято проектом)

1. **Целочисленные тийины (`Tiyin`).** Все денежные величины во всех сообщениях и ответах API передаются строго целым числом тийинов (`int64 >= 0`, `1 UZS = 100 тийинов`). Передача сумм в сумах с плавающей точкой не допускается.
2. **Два типа денежных значений:**
   - `Money { amount: Tiyin, currency: "UZS" }` — используется для сумм без налоговой разбивки: блокировки задатка 3 %, дополнительного задатка, комиссионного сбора 0,5 %, порога покрытия ставки и минимального шага;
   - `PriceMoney { currency: "UZS", without_nds: Tiyin, with_nds: Tiyin, nds_amount: Tiyin | null, nds_rate: decimal | null }` — используется для всех цен позиций, стартовой/текущей/итоговой цены аукциона, ставок участников и сумм договоров/этапов. При отсутствии НДС `nds_amount` и `nds_rate` равны `null`, а `with_nds == without_nds`; при наличии НДС выполняется инвариант `with_nds == without_nds + nds_amount`.
3. **Участники сетевого обмена (`OperatorCode` и `ExchangeActorCode`).** Четыре оператора площадок обозначаются навигационными кодами `uzex | ebirja | hayotbirja | cooperation` (`OperatorCode`), а расширенный перечень сетевых узлов `ExchangeActorCode` добавляет `special_portal` (специальный информационный портал).
4. **Четыре вида подписей ЭЦП (`pkcs7_b64` + `signed_at`):**
   - `OperatorSignature` — подпись оператора, создавшего команду или событие ([PPT-exchange-creator-signature](../requirements/preproject/PPT-exchange-creator-signature.md));
   - `PortalSignature` — подпись `special_portal` на исходящих событиях комиссии, Short list и сверки рейтинга;
   - `OfficialSignature` — подпись должностного лица на публикуемом акте (например председателя комиссии по [NC-007#N29](../../concepts/nc-007-short-list-commission.md#N29));
   - `ParticipantSignature` — подпись уполномоченного лица участника или заказчика (ставка, смена ведущего оператора, возражение, пояснение по расторжению).
5. **Единые конверты сообщений и ответов ([RFC-011](RFC-011-idempotency-header-and-state-version.md)):**
   - `CommandEnvelope` (`kind: "command"`, `type`, `schema_version: "1.0"`, `sender: OperatorCode`, `entity_type`, `entity_id`, `created_at`, `causation_id?`, `operator_signature`, `payload`; синхронный `POST` с ключом идемпотентности только в HTTP-заголовке `Idempotency-Key`);
   - `EventEnvelope` и `PortalEventEnvelope` (`kind: "event"`, монотонный `state_version >= 1` как единственный ключ дедупликации и порядка вебхуков без `Idempotency-Key`, опциональный `replaces_operation_id` по [PPT-exchange-correction-link](../requirements/preproject/PPT-exchange-correction-link.md));
   - `CommandResponse<TResult>` для синхронного ответа команд (`200 OK`, сохраняется в `command_results` на 30 дней);
   - `WebhookAck` (`applied | stale_ignored | resync_triggered`) для синхронного `200 OK` подтверждения вебхуков.
6. **Ссылки на организации и файлы:** организации всегда передаются структурой `OrganizationRef` (`inn`, `source_operator`, `source_company_id`, `branches`, `title`, `is_resident?` — не сводя компанию к одному ИНН до решения [Q-010](../questions/Q-010-company-matching.md)), а файлы — структурой `DocumentRef` с обязательным `sha256` и опциональным `download_url`.

## Открытые параметры (не блокируют подписание принципа)

- [Q-010](../questions/Q-010-company-matching.md) (`open`) — правило сопоставления филиальных кодов `branches` между площадками.
- [Q-012](../questions/Q-012-operation-delivery.md) (`open`) — формат `Idempotency-Key`, аутентификация канала (mTLS/токены), таймауты, расписание ретраев и TTL дедупликации.
- [Q-007](../questions/Q-007-auction-id.md) (`open`) — финальный шаблон композитных идентификаторов сущностей (`<owner>:<local_id>`).

## Позиции операторов по v1

| Оператор | Представитель | Позиция | Версия | Дата | Основание / замечание |
|---|---|---|---|---|---|
| UZEX | Не назначен | pending | — | — | Вынесено на подпись в Пачке 2 |
| EBIRJA | Не назначен | pending | — | — | Вынесено на подпись в Пачке 2 |
| Hayotbirja | Не назначен | pending | — | — | Вынесено на подпись в Пачке 2 |
| Cooperation | Не назначен | pending | — | — | Вынесено на подпись в Пачке 2 |

## История версий

- 2026-12-14: v1 оформлена и принята решением проекта (`agreed`, автор решения — Дмитрий Дубина, [SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md), [SRC-020](../../incoming/session/2026-12-14-rfc-signoff-packs-and-audit.md)), зафиксирована в [ADR-009](../adr/ADR-009-money-envelopes-and-actors.md) и включена в [Пачку 2 на подпись операторам](signoff-packs.md).
