# Интеграции системы

Статус: актуализировано под распределённую архитектуру проекта (`v1`, [4 пачки RFC на подпись](../proposals/signoff-packs.md)).\
Обозначения данных: `known` — понятны предметный состав и место в модели обмена; `unknown` — внешний государственный источник или точный состав его ответа ещё не определены нормативкой и не подтверждены.

В текущей архитектуре интеграции делятся на **два чётких слоя**:
1. **Межсистемный контур обмена (`4 оператора ↔ special_portal`)** — наш главный предмет проектирования, формализованный на TypeSpec (`v0.4`, `35` HTTPS-маршрутов, `211` схем).
2. **Государственные ИС, справочники и расчётный контур на стороне каждого оператора** — внешние проверки и локальные подсистемы, результаты которых ведущий/основной оператор упаковывает в модели общего обмена (`LongListRecord`, `SpecialAuction`, `ContractRecord`). Внутреннее состояние интеграций конкретных площадок здесь не ведётся ([AGENTS.md](../../AGENTS.md)).

---

## 1. Межоператорский контур и специальный информационный портал

| Контур | Роли узлов | Транспорт и схемы | Статус |
|---|---|---|---|
| [Закупочные платформы и спецпортал](platforms/README.md) (`UZEX`, `EBIRJA`, `Hayotbirja`, `Cooperation`, `special_portal`) | Мастер аукциона на площадке создания ([ADR-007](../adr/ADR-007-auction-master.md)); ведущий оператор в Long list ([RFC-008](../proposals/RFC-008-prequalification-long-short-list.md)); кабинет комиссии, Short list и сверка рейтинга на `special_portal` ([Q-006](../questions/Q-006-admission-owner.md)) | Прямой HTTPS (синхронные `POST`-команды с `Idempotency-Key`, вебхуки по `state_version`, `GET` чтение; [ADR-006](../adr/ADR-006-https-webhooks.md), [ADR-008](../adr/ADR-008-command-event-read.md), [RFC-011](../proposals/RFC-011-idempotency-header-and-state-version.md)), деньги в тийинах ([ADR-009](../adr/ADR-009-money-envelopes-and-actors.md)), [TypeSpec `v0.4`](platforms/schemas/README.md) | Закреплено проектом (`agreed`, `v1`), вынесено в [4 пачки RFC на подпись](../proposals/signoff-packs.md); позиции остальных операторов — `pending` |

---

## 2. Внешние государственные источники и инфраструктурные контуры операторов

| Интеграция | Кто обращается к источнику | Как результат отражается в общем обмене ([TypeSpec](platforms/schemas/README.md)) | Данные в модели | Что остаётся открытым |
|---|---|---|---|---|
| [ЭЦП](signature/README.md) | Каждый оператор и `special_portal` | `OperatorSignature`, `PortalSignature`, `OfficialSignature`, `ParticipantSignature` (`pkcs7_b64`, [common.tsp](platforms/schemas/common.tsp)) | `known` | Единый межплощадочный профиль проверки PKCS#7 и канонизации — [Q-012](../questions/Q-012-operation-delivery.md) |
| [КТРУ / ЕНКТ](classifier/README.md) | Каждый оператор и `special_portal` | `KtruCode` во всех контурах (`LongListCodeQualification`, `ShortListAdmission`, `AuctionItem`, `ContractRecord`) | `known` | Перечень 83 видов работ/услуг и формат кода — [Q-008](../questions/Q-008-allowed-ktru-codes.md), [Q-013](../questions/Q-013-shortlist-code-participation.md) |
| [Реестр организаций](organizations/README.md) | Каждый оператор | `OrganizationRef` (`inn`, `source_operator`, `source_company_id`, `branches`, `title`, `is_resident`) | `known` | Межплощадочная склейка филиалов — [Q-010](../questions/Q-010-company-matching.md); 21 заказчик и резидентство — [Q-015](../questions/Q-015-participation-checks.md) |
| [Налоговые сведения](tax/README.md) | **Ведущий оператор** (ежедневно по своим записям Long list, [NC-004#N5](../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../concepts/nc-004-long-list.md#N12)) | `LongListRecord.article36_check` (`Article36Ground.tax_debt`) → влияет на `participant_status` | `unknown` | Конкретный государственный источник и формат ответа не названы нормой — пробел 4 [NC-004](../../concepts/nc-004-long-list.md), [Q-018](../questions/Q-018-long-list-record-exchange.md), [Q-030](../questions/Q-030-article-36-grounds.md) |
| [Банкротство](bankruptcy/README.md) | **Ведущий оператор** (ежедневно, ст. 36 ЗРУ-684) | `LongListRecord.article36_check` (`Article36Ground.bankruptcy`) → `participant_status` | `unknown` | Государственный реестр банкротства и критерии для ЮЛ/ИП не названы нормой — пробел 4 [NC-004](../../concepts/nc-004-long-list.md) |
| [Недобросовестные исполнители](dishonest-suppliers/README.md) | **Ведущий оператор** (ежедневно, Единый реестр по ст. 36) | `LongListRecord.article36_check` (`Article36Ground.dishonest_executor_registry`) → `participant_status` | `unknown` | Единый источник и порядок исключения из Short list — [Q-005](../questions/Q-005-sources.md), [Q-018](../questions/Q-018-long-list-record-exchange.md) |
| [Неисполненные судебные решения](court-enforcement/README.md) | **Ведущий оператор** (ежедневно, ст. 36 ЗРУ-684) | `LongListRecord.article36_check` (`Article36Ground.unfulfilled_court_decisions`) → `participant_status` | `unknown` | Источник БПИ и разделение с налоговой задолженностью — пробел 4 [NC-004](../../concepts/nc-004-long-list.md), [Q-030](../questions/Q-030-article-36-grounds.md) |
| [Лицензии и разрешения](licenses/README.md) | **Ведущий оператор** (ежедневно по кодам, где требуется; [NC-004#N6](../../concepts/nc-004-long-list.md#N6), [NC-004#N12](../../concepts/nc-004-long-list.md#N12)) | `LongListCodeQualification.licenses` (`ConfirmedLicenseSummary[]`) → `code_status` конкретного кода КТРУ | `unknown` | Государственный источник лицензий и перечень лицензируемых кодов из 83 видов — пробел 4 [NC-004](../../concepts/nc-004-long-list.md), [Q-008](../questions/Q-008-allowed-ktru-codes.md) |
| Работники и техника (кадры / МТБ) | **Ведущий оператор** (раз в полугодие по кодам, где требуется; [NC-004#N6](../../concepts/nc-004-long-list.md#N6), [NC-004#N12](../../concepts/nc-004-long-list.md#N12)) | `LongListCodeQualification.specialists` и `equipment` (`ConfirmedResourceSummary`) → `code_status` | `unknown` | Внешние государственные источники для автоматической сверки кадров и МТБ нормой не названы |
| [История договоров и исполнения](contract-history/README.md) | **Каждый оператор** по договорам своей системы за последние 24 мес. ([NC-011#N15](../../concepts/nc-011-contract-execution.md#N15)) | Дневные события `ContractRecord` (`is_historical_24m`) + ночной пакет `DailyOperatorMetricsPackage` до `02:00` ([RFC-009](../proposals/RFC-009-contract-execution-and-nightly-rating.md)) | `known` (схема обмена) | Охват прошлых не-спецаукционных договоров — [Q-004](../questions/Q-004-rating.md) |
| [Расчётный контур / РКП](settlements/README.md) | **Оператор заказчика** и **оператор участника** каждый в своём локальном РКП | Суммы в тийинах (`Money`): `ReportCollateralStatusCommand`, `AuctionCompletedEvent`, `ContractCompletedEvent` | `known` | Межоператорские расчёты и 10 % сбор Агентству — [Q-002](../questions/Q-002-collateral.md), [Q-017](../questions/Q-017-interoperator-settlements.md) |

## 3. Открытые пробелы внешних источников данных

Для реализации автоматических проверок, предусмотренных проектом ПКМ, всем операторам требуется согласовать с регулятором внешние источники по следующим направлениям:
- **Лицензии и разрешения на 83 вида работ и услуг** и перечень лицензируемых кодов КТРУ ([licenses/](licenses/README.md), [Q-008](../questions/Q-008-allowed-ktru-codes.md));
- **Сведения о работниках (кадрах) и технике/оборудовании** для полугодового подтверждения `LongListCodeQualification.specialists` / `equipment`;
- **Единые государственные источники по четырём основаниям ст. 36 ЗРУ-684** — налоговая задолженность, банкротство, ЕРНИ и неисполненные судебные решения ([tax/](tax/README.md), [bankruptcy/](bankruptcy/README.md), [dishonest-suppliers/](dishonest-suppliers/README.md), [court-enforcement/](court-enforcement/README.md), [Q-030](../questions/Q-030-article-36-grounds.md));
- **Машиночитаемый перечень 21 предприятия-заказчика, единый ключ сопоставления филиалов и проверка резидентства** ([organizations/](organizations/README.md), [Q-010](../questions/Q-010-company-matching.md), [Q-015](../questions/Q-015-participation-checks.md));
- **Регламент перечисления 10 % комиссионного сбора Агентству и межоператорских расчётов по задаткам** ([settlements/](settlements/README.md), [Q-017](../questions/Q-017-interoperator-settlements.md)).

Шаблон описания нового источника — [integration.md](../templates/integration.md).
