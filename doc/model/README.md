# Предметная модель системы

Статус: согласовано проектом (`v1` по [4 пачкам RFC](../proposals/signoff-packs.md), [TypeSpec `v0.4`](../integrations/platforms/schemas/README.md); позиции остальных операторов — `pending`).\
Основания: [ADR-006](../adr/ADR-006-https-webhooks.md)–[ADR-009](../adr/ADR-009-money-envelopes-and-actors.md), [Q-006](../questions/Q-006-admission-owner.md) (`agreed`), [RFC-004](../proposals/RFC-004-auction-master.md)–[RFC-010](../proposals/RFC-010-money-envelopes-and-actors.md). Историческая отправная точка первой итерации — [ADR-001](../adr/ADR-001-central-portal.md).

В распределённой модели **нет одного центрального владельца всех данных**: у каждой внешней сущности ровно один узел-писатель (**single writer**), который изменяет её состояние, увеличивает монотонный `state_version` и рассылает подписанные вебхук-события остальным узлам. Локальная проекция у других операторов даёт быстрое чтение и проверки, но не даёт права менять чужой оригинал.

---

## 1. Контуры модели (сущности + статусы + схемы рядом)

| Контур | Документ модели (сущности и переходы) | Формальные схемы (TypeSpec) | Сквозной сценарий | Базовый RFC |
|---|---|---|---|---|
| **Предотбор** (Long list, комиссия, Short list) | [prequalification.md](prequalification.md) | [prequalification.tsp](../integrations/platforms/schemas/prequalification.tsp), [prequalification-statuses.tsp](../integrations/platforms/schemas/prequalification-statuses.tsp) | [prequalification-lifecycle.md](../integrations/platforms/prequalification-lifecycle.md) | [RFC-008](../proposals/RFC-008-prequalification-long-short-list.md) |
| **Специальный аукцион и задатки** | [auction.md](auction.md) | [auction.tsp](../integrations/platforms/schemas/auction.tsp), [statuses.tsp](../integrations/platforms/schemas/statuses.tsp) | [auction-lifecycle.md](../integrations/platforms/auction-lifecycle.md) | [RFC-007](../proposals/RFC-007-special-auction-state-commands-events.md) |
| **Договоры, исполнение и ночной рейтинг** | [contracts-and-rating.md](contracts-and-rating.md) | [execution-and-rating.tsp](../integrations/platforms/schemas/execution-and-rating.tsp), [execution-and-rating-statuses.tsp](../integrations/platforms/schemas/execution-and-rating-statuses.tsp) | [rating-and-execution-lifecycle.md](../integrations/platforms/rating-and-execution-lifecycle.md) | [RFC-009](../proposals/RFC-009-contract-execution-and-nightly-rating.md) |

Проверка крайних случаев и коллизий модели — в [сценариях](../scenarios/README.md).

---

## 2. Общие примитивы и сетевые узлы ([RFC-010](../proposals/RFC-010-money-envelopes-and-actors.md), [common.tsp](../integrations/platforms/schemas/common.tsp))

| Объект модели | TypeSpec-модель | Идентичность / ключ | Владелец оригинала | Назначение и открытые границы |
|---|---|---|---|---|
| Узел сетевого обмена | `OperatorCode`, `ExchangeActorCode` | Навигационный код: `uzex`, `ebirja`, `hayotbirja`, `cooperation` + `special_portal` | Конфигурация сети ([participants.md](../participants.md)) | Четыре оператора равноправны; `special_portal` ведёт оригинал Short list, кабинет комиссии и сверку рейтинга ([Q-006](../questions/Q-006-admission-owner.md)) |
| Организация / филиал | `OrganizationRef` | `inn` (9 цифр) + `source_operator` + `source_company_id` + карта `branches` | Общая сущность; срез подписывает оператор-источник | Организация не принадлежит одной площадке ([ADR-001](../adr/ADR-001-central-portal.md)). Одного ИНН недостаточно при филиалах; правило склейки — [Q-010](../questions/Q-010-company-matching.md). Срез Hayotbirja — [organizations.md](../integrations/platforms/hayotbirja/formats/organizations.md) |
| Код классификатора | `KtruCode` | Строковый код позиции ЕНКТ / КТРУ | Внешний государственный классификатор ([classifier](../integrations/classifier/README.md)) | Связывает квалификацию Long list, допуск Short list, позиции аукциона, договоры и рейтинг. Соответствие 83 видам работ/услуг — [Q-008](../questions/Q-008-allowed-ktru-codes.md) |
| Денежные суммы | `Money`, `PriceMoney` (`Tiyin`) | Целые тийины (`int64 >= 0`, `1 UZS = 100 тийинов`) | Встроены в команды, события и снимки | `Money` — суммы без налога (задатки, сборы, пороги, шаг); `PriceMoney` — цены, ставки и суммы договоров с НДС ([ADR-009](../adr/ADR-009-money-envelopes-and-actors.md)) |
| Документ с контрольной суммой | `DocumentRef` | `document_id` + `sha256` (hex) + `download_url?` | Узел, опубликовавший документ | Неизменяемость вложений ТЗ, проекта договора, актов, справок и обоснований расторжения |
| Идемпотентный ответ команды | `CommandResponse` | HTTP-заголовок `Idempotency-Key` | Каждый узел-обработчик хранит `command_results` 30 дней | Защита от дублей синхронных команд ([ADR-008](../adr/ADR-008-command-event-read.md), [RFC-011](../proposals/RFC-011-idempotency-header-and-state-version.md)); вебхуки дедуплицируются по `(entity_id, state_version)` без таблицы ключей |

---

## 3. Что намеренно оставлено внутри систем владельцев (вне общего провода)

Чтобы не связывать 4 площадки внутренними деталями реализации друг друга ([SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md), [SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md)):
- **Черновик объявления, предварительный комплаенс заказчика и модерация за 1 р.д.** живут внутри `master_operator` до события `auction.announced` (если иное не выберут в [Q-014](../questions/Q-014-announcement-states.md)).
- **Заявка поставщика в Long list и её 5-дневная проверка по гос. ИС** живут внутри `leading_operator` до события `long_list.record_published` (обмен первичными отказами — [Q-018](../questions/Q-018-long-list-record-exchange.md)).
- **Личная идентификация 26 голосующих членов комиссии, заявления о конфликте интересов и персональные голоса** живут внутри кабинета комиссии на `special_portal` ([NC-007#N13](../../concepts/nc-007-short-list-commission.md#N13), [NC-007#N31](../../concepts/nc-007-short-list-commission.md#N31)).

---

## 4. Сквозной граф связей модели

```mermaid
flowchart LR
  ORG["OrganizationRef (участник / заказчик)"] --> LL["LongListRecord (владелец: leading_operator)"]
  KTRU["KtruCode (позиция ЕНКТ / КТРУ)"] --> LL
  LL --> RATE["RatingResultTable (02:00 -> 04:00 -> 06:00)"]
  RATE --> COMM["CommissionSession & Decision (special_portal)"]
  LL --> COMM
  COMM --> SL["ShortListAdmission (участник x ktru_code)"]
  SL -- "shortlist_admission_ref" --> BID["SubmitBidCommand -> PublicBidEntry"]
  AUC["SpecialAuction (владелец: master_operator)"] --> BID
  COL["CollateralLock (РКП оператора участника)"] -- "collateral_lock_ref" --> BID
  BID --> RES["AuctionResult (completed / failed)"]
  RES --> CNT["ContractRecord / WinnerContractRefusalRecord"]
  CNT -- "contract.completed / terminated" --> COL
  CNT -- "is_disputed == false -> счётчики 24 мес." --> RATE
```
