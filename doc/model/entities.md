# Предметная модель: сущности, идентичность и владельцы

Статус: согласовано проектом (`v1` по [4 пачкам RFC](../proposals/signoff-packs.md), [TypeSpec `v0.3`](../integrations/platforms/schemas/README.md); позиции остальных операторов — `pending`).\
Основания: [ADR-006](../adr/ADR-006-https-webhooks.md)–[ADR-009](../adr/ADR-009-money-envelopes-and-actors.md), [Q-006](../questions/Q-006-admission-owner.md) (`agreed`), [RFC-004](../proposals/RFC-004-auction-master.md)–[RFC-010](../proposals/RFC-010-money-envelopes-and-actors.md). Историческая отправная точка первой итерации — [ADR-001](../adr/ADR-001-central-portal.md).

В распределённой модели **нет одного центрального владельца всех данных**: у каждой внешней сущности ровно один узел-писатель (**single writer**), который изменяет её состояние, увеличивает монотонный `state_version` и рассылает подписанные вебхук-события остальным узлам. Наличие локальной проекции у других операторов даёт быстрое чтение и проверки, но не даёт права изменять чужой оригинал.

---

## 1. Общие примитивы и сетевые узлы ([RFC-010](../proposals/RFC-010-money-envelopes-and-actors.md), [common.tsp](../integrations/platforms/schemas/common.tsp))

| Объект модели | TypeSpec-модель | Идентичность / ключ | Владелец оригинала | Назначение и открытые границы |
|---|---|---|---|---|
| Узел сетевого обмена | `OperatorCode`, `ExchangeActorCode` | Навигационный код: `uzex`, `ebirja`, `hayotbirja`, `cooperation` + `special_portal` | Конфигурация сети ([participants.md](../participants.md)) | Четыре оператора равноправны; `special_portal` ведёт оригинал Short list, кабинет комиссии и сверку рейтинга ([Q-006](../questions/Q-006-admission-owner.md)) |
| Организация / филиал | `OrganizationRef` | `inn` (9 цифр) + `source_operator` + `source_company_id` + карта `branches` | Общая сущность; срез подписывает оператор-источник | Организация не принадлежит одной площадке ([ADR-001](../adr/ADR-001-central-portal.md)). Одного ИНН недостаточно при филиалах; правило склейки — [Q-010](../questions/Q-010-company-matching.md). Срез Hayotbirja — [organizations.md](../integrations/platforms/hayotbirja/formats/organizations.md) |
| Код классификатора | `KtruCode` | Строковый код позиции ЕНКТ / КТРУ | Внешний государственный классификатор ([classifier](../integrations/classifier/README.md)) | Связывает квалификацию Long list, допуск Short list, позиции аукциона, договоры и рейтинг. Соответствие 83 видам работ/услуг — [Q-008](../questions/Q-008-allowed-ktru-codes.md) |
| Денежные суммы | `Money`, `PriceMoney` (`Tiyin`) | Целые тийины (`int64 >= 0`, `1 UZS = 100 тийинов`) | Встроены в команды, события и снимки | `Money` — суммы без налога (задатки, сборы, пороги, шаг); `PriceMoney` — цены, ставки и суммы договоров с НДС ([ADR-009](../adr/ADR-009-money-envelopes-and-actors.md)) |
| Документ с контрольной суммой | `DocumentRef` | `document_id` + `sha256` (hex) + `download_url?` | Узел, опубликовавший документ | Неизменяемость вложений ТЗ, проекта договора, актов, справок и обоснований расторжения |
| Идемпотентная операция | `OperationRecord` | `idempotency_key: IdempotencyKey` | Каждый узел-обработчик ведёт свой журнал приёмки | Защита от дублей команд и вебхуков ([ADR-008](../adr/ADR-008-command-event-read.md)); параметры TTL и ретраев — [Q-012](../questions/Q-012-operation-delivery.md) |

---

## 2. Контур предотбора: Long list, комиссия и Short list ([RFC-008](../proposals/RFC-008-prequalification-long-short-list.md), [prequalification.tsp](../integrations/platforms/schemas/prequalification.tsp))

| Сущность | TypeSpec-модель | Идентичность / ключ | Владелец оригинала (single writer) | Где хранится проекция / кто читает | Основание и открытые вопросы |
|---|---|---|---|---|---|
| Запись предварительного списка (Long list) | `LongListRecord` (внутри — `Article36CheckSummary` с `Article36Ground` и `summary_message?`, `LongListCodeQualification[]`, `LeadingOperatorHistoryEntry[]`) | `long_list_id: LongListId` (участник с массивом кодов КТРУ) | **Ведущий оператор** (`leading_operator`), выбранный участником; право записи переходит при смене оператора | Реплицируется всем 4 операторам и на `special_portal` ([PPT-long-list-record-distribution](../requirements/preproject/PPT-long-list-record-distribution.md)); `Article36Ground` покрывает сводный шлюз АГЗ «ГНК + БПИ» (`tax_or_court_debt`), статус банкротства ГНК ([банкротство](../integrations/bankruptcy/README.md)) и ЕРНИ АГЗ ([ЕРНИ](../integrations/dishonest-suppliers/README.md)); **живых внешних источников по лицензиям (`licenses`), работникам (`specialists`) и технике (`equipment`) сейчас нет** ([реестр интеграций](../integrations/README.md#3-чего-сейчас-нет-среди-внешних-интеграций-явные-пробелы)) | [NC-004#N8](../../concepts/nc-004-long-list.md#N8)–[NC-004#N15](../../concepts/nc-004-long-list.md#N15), [PPT-long-list-single-writer](../requirements/preproject/PPT-long-list-single-writer.md), [PPT-long-list-record-history](../requirements/preproject/PPT-long-list-record-history.md); детали — [Q-009](../questions/Q-009-leading-operator.md), [Q-018](../questions/Q-018-long-list-record-exchange.md) |
| Сообщение об ошибке в записи Long list | `LongListIssueRecord` | `issue_id` + ссылка `target_operation_id` на оспариваемую запись | **Ведущий оператор** записи (инициирует другой оператор командой) | Ведущий оператор, оператор-заявитель и `special_portal` | Срок ответа/исправления — 3 р.д. ([NC-004#N13](../../concepts/nc-004-long-list.md#N13), [NC-004#N14](../../concepts/nc-004-long-list.md#N14), [PPT-long-list-error-report](../requirements/preproject/PPT-long-list-error-report.md)) |
| Сессия голосования комиссии | `CommissionSessionSummary`, `CommissionAgendaItem` | `session_id: CommissionSessionId`; пункт повестки — `участник × ktru_code` | **Специальный портал** (`special_portal`) | Рассылается всем 4 операторам (3 р.д. на подачу справок, 5 р.д. на голосование) | [NC-007#N16](../../concepts/nc-007-short-list-commission.md#N16)–[NC-007#N20](../../concepts/nc-007-short-list-commission.md#N20), [Q-006](../questions/Q-006-admission-owner.md) (`agreed`) |
| Решение комиссии | `CommissionDecisionRecord` | `decision_id` (по `session_id` и `участник × ktru_code`) | **Специальный портал** (с ЭЦП председателя `OfficialSignature`) | Автоматически передаётся и публикуется у всех 4 операторов без персональных голосов | [NC-007#N15](../../concepts/nc-007-short-list-commission.md#N15), [NC-007#N28](../../concepts/nc-007-short-list-commission.md#N28)–[NC-007#N31](../../concepts/nc-007-short-list-commission.md#N31), [PPT-short-list-decision-intake](../requirements/preproject/PPT-short-list-decision-intake.md) |
| Запись допуска (Short list) | `ShortListAdmission` | `admission_id: ShortListAdmissionId` (разрез `участник × ktru_code`) | **Специальный портал** (`special_portal`) | Локальная проекция у всех 4 операторов для быстрой проверки права подачи ставки | [NC-007#N1](../../concepts/nc-007-short-list-commission.md#N1), [NC-007#N4](../../concepts/nc-007-short-list-commission.md#N4), [PPT-short-list-admission-check](../requirements/preproject/PPT-short-list-admission-check.md); прил. 7 — [Q-005](../questions/Q-005-sources.md), привязка кода к лоту — [Q-013](../questions/Q-013-shortlist-code-participation.md) |

---

## 3. Контур «специального аукциона» ([RFC-007](../proposals/RFC-007-special-auction-state-commands-events.md), [auction.tsp](../integrations/platforms/schemas/auction.tsp))

| Сущность | TypeSpec-модель | Идентичность / ключ | Владелец оригинала (single writer) | Где хранится проекция / кто читает | Основание и открытые вопросы |
|---|---|---|---|---|---|
| Специальный аукцион (объявление, позиции, расписание) | `SpecialAuction`, `AuctionItem`, `AuctionFinancialTerms`, `AuctionSchedule` | `auction_id: AuctionId` (предварительно `<master>:<local_id>`, [Q-007](../questions/Q-007-auction-id.md)) | **Мастер-оператор** (`master_operator`) площадки создания ([ADR-007](../adr/ADR-007-auction-master.md)) | Полное объявление размещается у всех 4 операторов; записи обмена уходят на `special_portal` ([PPT-announcement-full-content](../requirements/preproject/PPT-announcement-full-content.md)) | [NC-008#N5](../../concepts/nc-008-announcement.md#N5)–[NC-008#N9](../../concepts/nc-008-announcement.md#N9); стратегия кеш vs API чтения — [RFC-001](../proposals/RFC-001-auction-state.md), ранние статусы — [Q-014](../questions/Q-014-announcement-states.md) |
| Обеспечение участия (задаток 3 %, сбор 0,5 %, доп. задаток) | Поля `ReportCollateralStatusPayload`, `CollateralStatus` | `collateral_lock_ref` в РКП оператора стороны | **Оператор соответствующей стороны** ведёт деньги в своём РКП; **мастер** учитывает подтверждённый порог `covered_min_bid_price` | Оператор участника ↔ мастер аукциона (`special_portal` получает копии событий) | [NC-010#N1](../../concepts/nc-010-fees-collateral.md#N1)–[NC-010#N12](../../concepts/nc-010-fees-collateral.md#N12); момент доп. задатка и досрочная разблокировка — [Q-002](../questions/Q-002-collateral.md) |
| Ценовое предложение (ставка) | `PublicBidEntry` (команда `SubmitBidCommand`) | `bid_id` + единый порядковый `sequence_no` внутри аукциона | **Мастер-оператор** сериализует очередь и присваивает `sequence_no` | Все операторы получают новую цену и обезличенный `participation_token`; имена раскрываются только в `completed` | [NC-009#N4](../../concepts/nc-009-bidding.md#N4)–[NC-009#N14](../../concepts/nc-009-bidding.md#N14), [PPT-bidding-single-order](../requirements/preproject/PPT-bidding-single-order.md), [PPT-bidding-participant-identity](../requirements/preproject/PPT-bidding-participant-identity.md); шаг и равные цены — [Q-001](../questions/Q-001-bid-authority.md) |
| Итог аукциона | `AuctionResult`, `ParticipantOutcome` | Вложен в терминальный снимок `SpecialAuction` (`completed` / `failed`) | **Мастер-оператор** | Рассылается всем операторам и на `special_portal`; диктует `release` или `hold_until_contract_end` по задаткам | [NC-009#N2](../../concepts/nc-009-bidding.md#N2), [NC-009#N8](../../concepts/nc-009-bidding.md#N8)–[NC-009#N10](../../concepts/nc-009-bidding.md#N10), [PPT-bidding-result-per-participant](../requirements/preproject/PPT-bidding-result-per-participant.md) |

---

## 4. Контур договоров, исполнения и ночного рейтинга ([RFC-009](../proposals/RFC-009-contract-execution-and-nightly-rating.md), [execution-and-rating.tsp](../integrations/platforms/schemas/execution-and-rating.tsp))

| Сущность | TypeSpec-модель | Идентичность / ключ | Владелец оригинала (single writer) | Где хранится проекция / кто читает | Основание и открытые вопросы |
|---|---|---|---|---|---|
| Договор и факты его исполнения | `ContractRecord`, `ContractStageRecord`, `ContractExtensionRecord` | `contract_id: ContractId` (глобально уникален между площадками) | **Оператор договора** (`recording_operator`), в системе которого заключён договор ([NC-011#N3](../../concepts/nc-011-contract-execution.md#N3)) | Все 4 оператора и `special_portal` (для ЛК участника, расчёта `K1–K3` и разблокировки задатка победителя) | [NC-011#N3](../../concepts/nc-011-contract-execution.md#N3)–[NC-011#N15](../../concepts/nc-011-contract-execution.md#N15), [PPT-execution-contract-id-unique](../requirements/preproject/PPT-execution-contract-id-unique.md), [PPT-execution-dispute-flag](../requirements/preproject/PPT-execution-dispute-flag.md), [PPT-collateral-release-trigger](../requirements/preproject/PPT-collateral-release-trigger.md); подписание между площадками — [Q-016](../questions/Q-016-contract-across-operators.md) |
| Отказ победителя от заключения договора | `WinnerContractRefusalRecord` | `refusal_id` + `auction_id` (`lot_id?`) | **Оператор договора / мастер аукциона** (`recording_operator`) | Все 4 оператора и `special_portal` (вход для показателя `K4`) | [NC-011#N6](../../concepts/nc-011-contract-execution.md#N6), [NC-005#N12](../../concepts/nc-005-rating.md#N12); связь с лотом и сроком подписания — [Q-007](../questions/Q-007-auction-id.md), [Q-016](../questions/Q-016-contract-across-operators.md) |
| Суточный пакет сводных счётчиков (`02:00`) | `DailyOperatorMetricsPackage`, `ParticipantOperatorMetrics` | `(rating_day: RatingDayId, source_operator: OperatorCode)` | **Каждый из 4 операторов** по данным своей системы за 24 мес. | Все операторы и `special_portal`; хранится минимум вместе со вчерашним срезом ([PPT-reconciliation-previous-day-kept](../requirements/preproject/PPT-reconciliation-previous-day-kept.md)) | [NC-006#N2](../../concepts/nc-006-rating-reconciliation.md#N2), раздельные `overall_counters` и `code_counters` без коллизии `JSH/BSH` ([разбор дефектов](../research/rating-reconciliation-critique.md)) |
| Манифест входного среза дня (`~02:00`) | `DailyRatingInputManifest`, `OperatorInputSelection` | `rating_day: RatingDayId` | **Специальный портал** (`special_portal`) | Все 4 оператора обязаны считать суточный рейтинг строго от 4 пакетов этого манифеста | [NC-006#N10](../../concepts/nc-006-rating-reconciliation.md#N10), [NC-006#N11](../../concepts/nc-006-rating-reconciliation.md#N11), [PPT-reconciliation-common-input](../requirements/preproject/PPT-reconciliation-common-input.md); часовой пояс — [Q-019](../questions/Q-019-time-and-deadlines.md) |
| Каноническая таблица рейтинга и протокол сверки (`04:00–06:00`) | `RatingResultTable`, `ParticipantCodeRatingRow`, `RatingReconciliationReport` | Таблица за `RatingDayId`; строка — `(participant.inn, ktru_code)` | Расчёт таблицы — **независимо все 4 оператора**; протокол сверки и действующая ссылка к `06:00` — **`special_portal`** | Публикуется с `06:00` у всех операторов и на портале; подаёт `total_score` в сессии комиссии Short list | [NC-005#N6](../../concepts/nc-005-rating.md#N6)–[NC-005#N15](../../concepts/nc-005-rating.md#N15), [NC-006#N3](../../concepts/nc-006-rating-reconciliation.md#N3)–[NC-006#N9](../../concepts/nc-006-rating-reconciliation.md#N9), [PPT-rating-empty-base-distinct](../requirements/preproject/PPT-rating-empty-base-distinct.md); формульные пробелы и канонизация хеша — [Q-004](../questions/Q-004-rating.md), [Q-011](../questions/Q-011-hashing.md) |

---

## 5. Что намеренно оставлено внутри систем владельцев (вне общего провода)

Чтобы не связывать 4 площадки внутренними деталями реализации друг друга ([SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md), [SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md)):
- **Черновик объявления, предварительный комплаенс заказчика и модерация за 1 р.д.** живут внутри `master_operator` до события `auction.announced` (если иное не выберут в [Q-014](../questions/Q-014-announcement-states.md)).
- **Заявка поставщика в Long list и её 5-дневная проверка по гос. ИС** живут внутри `leading_operator` до события `long_list.record_published` (вопрос об обмене первичными отказами — [Q-018](../questions/Q-018-long-list-record-exchange.md)).
- **Личная идентификация 26 голосующих членов комиссии, заявления о конфликте интересов и персональные голоса** живут внутри кабинета комиссии на `special_portal` ([NC-007#N13](../../concepts/nc-007-short-list-commission.md#N13), [NC-007#N31](../../concepts/nc-007-short-list-commission.md#N31)).

---

## 6. Сквозной граф связей модели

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
