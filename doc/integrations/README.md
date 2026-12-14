# Интеграции системы

Статус: актуализировано под распределённую архитектуру проекта (`v1`, [4 пачки RFC на подпись](../proposals/signoff-packs.md)).\
Обозначения данных: `known` — понятны предметный состав и место в модели (само по себе не означает запущенный внешний прод-API); `unknown` — внешний государственный провайдер или точный состав его ответа ещё не подтверждены нормативкой.

В текущей архитектуре интеграции делятся на **два чётких слоя**:
1. **Межсистемный контур обмена (`4 оператора ↔ special_portal`)** — наш главный предмет проектирования, формализованный на TypeSpec (`v0.3`, `36` HTTPS-маршрутов, `212` схем).
2. **Государственные ИС, справочники и финансовый контур на стороне каждого оператора** — внешние проверки и локальные подсистемы, результаты которых ведущий/основной оператор упаковывает в модели общего обмена (`LongListRecord`, `SpecialAuction`, `ContractRecord`).

---

## 1. Межоператорский контур и специальный информационный портал

| Контур | Роли узлов | Транспорт и схемы | Статус |
|---|---|---|---|
| [Закупочные платформы и спецпортал](platforms/README.md) (`UZEX`, `EBIRJA`, `Hayotbirja`, `Cooperation`, `special_portal`) | Мастер аукциона на площадке создания ([ADR-007](../adr/ADR-007-auction-master.md)); ведущий оператор в Long list ([RFC-008](../proposals/RFC-008-prequalification-long-short-list.md)); кабинет комиссии, Short list и сверка рейтинга на `special_portal` ([Q-006](../questions/Q-006-admission-owner.md)) | Прямой HTTPS (`POST` команды/вебхуки с `Idempotency-Key`, `GET` чтение; [ADR-006](../adr/ADR-006-https-webhooks.md), [ADR-008](../adr/ADR-008-command-event-read.md)), деньги в тийинах ([ADR-009](../adr/ADR-009-money-envelopes-and-actors.md)), [TypeSpec `v0.3`](platforms/schemas/README.md) | Закреплено проектом (`agreed`, `v1`), вынесено в [4 пачки RFC на подпись](../proposals/signoff-packs.md); позиции остальных операторов — `pending` |

---

## 2. Внешние государственные источники и инфраструктурные контуры операторов

| Интеграция | Кто обращается к источнику | Как результат отражается в общем обмене ([TypeSpec](platforms/schemas/README.md)) | Данные | Статус внешнего API |
|---|---|---|---|---|
| [ЭЦП](signature/README.md) | Каждый оператор и `special_portal` | `OperatorSignature`, `PortalSignature`, `OfficialSignature`, `ParticipantSignature` (`pkcs7_b64`, [common.tsp](platforms/schemas/common.tsp)) | `known` | У каждой площадки свой контур проверки PKCS#7; единый профиль проверки — [Q-012](../questions/Q-012-operation-delivery.md) |
| [КТРУ / ЕНКТ](classifier/README.md) | Каждый оператор и `special_portal` | `KtruCode` во всех контурах (`LongListCodeQualification`, `ShortListAdmission`, `AuctionItem`, `ContractRecord`) | `known` | В Hayotbirja работает AMQP-импорт `xt_digest`; фильтрация 83 видов работ/услуг — [Q-008](../questions/Q-008-allowed-ktru-codes.md) |
| [Реестр организаций](organizations/README.md) | Каждый оператор при регистрации / обновлении из ГНК | `OrganizationRef` (`inn`, `source_operator`, `source_company_id`, `branches`, `title`, `is_resident`) | `known` (срез Hayotbirja) | Локальный реестр `ms_company` у Hayotbirja описан; межплощадочная склейка филиалов — [Q-010](../questions/Q-010-company-matching.md) |
| [Налоговые сведения](tax/README.md) | **Ведущий оператор** (ежедневно по своим записям Long list, [NC-004#N5](../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../concepts/nc-004-long-list.md#N12)) | `LongListRecord.article36_check` (`Article36Ground.tax_debt`) → влияет на `participant_status` | `unknown` | Конкретная гос. ИС в проекте ПКМ не названа ([вопросы автору нормы](../../concepts/README.md#вопросы-автору-нормы)) |
| [Банкротство](bankruptcy/README.md) | **Ведущий оператор** (ежедневно, ст. 36 ЗРУ-684) | `LongListRecord.article36_check` (`Article36Ground.bankruptcy`) → `participant_status` | `unknown` | Конкретная гос. ИС и коды статусов в проекте ПКМ не названы |
| [Недобросовестные исполнители](dishonest-suppliers/README.md) | **Ведущий оператор** (ежедневно, Единый реестр по ст. 36) | `LongListRecord.article36_check` (`Article36Ground.dishonest_executor_registry`) → `participant_status` | `unknown` | Источник ЕРНИ известен предметно, единый API проверки для Long list не регламентирован |
| [Неисполненные судебные решения](court-enforcement/README.md) | **Ведущий оператор** (ежедневно, ст. 36 ЗРУ-684) | `LongListRecord.article36_check` (`Article36Ground.unfulfilled_court_decisions`) → `participant_status` | `unknown` | В проекте ПКМ конкретная ИС (МИБ и др.) и пороги не названы |
| [Лицензии и разрешения](licenses/README.md) | **Ведущий оператор** (ежедневно по кодам, где требуется; [NC-004#N6](../../concepts/nc-004-long-list.md#N6), [NC-004#N12](../../concepts/nc-004-long-list.md#N12)) | `LongListCodeQualification.licenses` (`ConfirmedLicenseSummary[]`) → влияет на `code_status` конкретного кода КТРУ | `unknown` | Перечень лицензируемых кодов и гос. реестры в проекте ПКМ не названы |
| [История договоров и исполнения](contract-history/README.md) | **Каждый оператор** по договорам своей системы за последние 24 мес. ([NC-011#N15](../../concepts/nc-011-contract-execution.md#N15)) | Дневные события `ContractRecord` (`is_historical_24m`) + ночной пакет `DailyOperatorMetricsPackage` до `02:00` ([RFC-009](../proposals/RFC-009-contract-execution-and-nightly-rating.md)) | `known` (схема обмена) | Охват прошлых не-спецаукционных договоров открыт в [Q-004](../questions/Q-004-rating.md) |
| [Расчётный контур / РКП (HKKP)](settlements/README.md) | **Оператор заказчика** и **оператор участника** каждый в своём локальном РКП | Суммы в тийинах (`Money`): `ReportCollateralStatusCommand`, `AuctionCompletedEvent` (`release` / `hold_until_contract_end`), `ContractCompletedEvent` (`collateral_release_eligible`) | `known` (модель обмена) | Внутренний РКП есть у каждого оператора; межоператорские расчёты и отчисление 10 % сбора Агентству — [Q-002](../questions/Q-002-collateral.md), [Q-017](../questions/Q-017-interoperator-settlements.md) |

Сведения о работниках и технике по коду КТРУ подтверждаются ведущим оператором не реже раза в полугодие ([NC-004#N6](../../concepts/nc-004-long-list.md#N6), [NC-004#N12](../../concepts/nc-004-long-list.md#N12)) и передаются в `LongListCodeQualification.specialists` / `equipment`. Шаблон описания нового источника — [integration.md](../templates/integration.md).
