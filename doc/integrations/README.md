# Интеграции системы

Статус: актуализировано под распределённую архитектуру проекта (`v1`, [4 пачки RFC на подпись](../proposals/signoff-packs.md)).\
Обозначения данных: `known` — понятны предметный состав и место в модели (само по себе не означает запущенный внешний прод-API); `unknown` — внешний государственный провайдер или точный состав его ответа ещё не подтверждены нормативкой.

В текущей архитектуре интеграции делятся на **два чётких слоя**:
1. **Межсистемный контур обмена (`4 оператора ↔ special_portal`)** — наш главный предмет проектирования, формализованный на TypeSpec (`v0.4`, `35` HTTPS-маршрутов, `211` схем).
2. **Государственные ИС, справочники и финансовый контур на стороне каждого оператора** — внешние проверки и локальные подсистемы, результаты которых ведущий/основной оператор упаковывает в модели общего обмена (`LongListRecord`, `SpecialAuction`, `ContractRecord`).

---

## 1. Межоператорский контур и специальный информационный портал

| Контур | Роли узлов | Транспорт и схемы | Статус |
|---|---|---|---|
| [Закупочные платформы и спецпортал](platforms/README.md) (`UZEX`, `EBIRJA`, `Hayotbirja`, `Cooperation`, `special_portal`) | Мастер аукциона на площадке создания ([ADR-007](../adr/ADR-007-auction-master.md)); ведущий оператор в Long list ([RFC-008](../proposals/RFC-008-prequalification-long-short-list.md)); кабинет комиссии, Short list и сверка рейтинга на `special_portal` ([Q-006](../questions/Q-006-admission-owner.md)) | Прямой HTTPS (синхронные `POST`-команды с `Idempotency-Key`, вебхуки по `state_version`, `GET` чтение; [ADR-006](../adr/ADR-006-https-webhooks.md), [ADR-008](../adr/ADR-008-command-event-read.md), [RFC-011](../proposals/RFC-011-idempotency-header-and-state-version.md)), деньги в тийинах ([ADR-009](../adr/ADR-009-money-envelopes-and-actors.md)), [TypeSpec `v0.4`](platforms/schemas/README.md) | Закреплено проектом (`agreed`, `v1`), вынесено в [4 пачки RFC на подпись](../proposals/signoff-packs.md); позиции остальных операторов — `pending` |

---

## 2. Внешние государственные источники и инфраструктурные контуры операторов

| Интеграция | Кто обращается к источнику | Как результат отражается в общем обмене ([TypeSpec](platforms/schemas/README.md)) | Данные | Статус внешнего API |
|---|---|---|---|---|
| [ЭЦП](signature/README.md) | Каждый оператор и `special_portal` | `OperatorSignature`, `PortalSignature`, `OfficialSignature`, `ParticipantSignature` (`pkcs7_b64`, [common.tsp](platforms/schemas/common.tsp)) | `known` | Живая проверка PKCS#7 (E-IMZO) подтверждена на проде 2026-12-14; единый межплощадочный профиль проверки — [Q-012](../questions/Q-012-operation-delivery.md) |
| [КТРУ / ЕНКТ](classifier/README.md) | Каждый оператор и `special_portal` | `KtruCode` во всех контурах (`LongListCodeQualification`, `ShortListAdmission`, `AuctionItem`, `ContractRecord`) | `known` | Живой импорт ЕНКТ подтверждён на проде 2026-12-14; фильтрация 83 видов работ/услуг — [Q-008](../questions/Q-008-allowed-ktru-codes.md) |
| [Реестр организаций](organizations/README.md) | Каждый оператор при регистрации / обновлении | `OrganizationRef` (`inn`, `source_operator`, `source_company_id`, `branches`, `title`, `is_resident`) | `known` (срез Hayotbirja) | Живой канал ГНК по ЮЛ/ИП подтверждён на проде 2026-12-14; межплощадочная склейка филиалов — [Q-010](../questions/Q-010-company-matching.md) |
| [Налоговые сведения](tax/README.md) | **Ведущий оператор** (ежедневно по своим записям Long list, [NC-004#N5](../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../concepts/nc-004-long-list.md#N12)) | `LongListRecord.article36_check` (`tax_debt` или сводное `tax_or_court_debt`, `summary_message?`) → влияет на `participant_status` | `known` (сводный шлюз АГЗ) | Объединённый шлюз АГЗ «ГНК + БПИ» подтверждён на тесте 2026-12-14 (`allowedToParticipate`, `message` без суммы и разделения); на проде прежние раздельные каналы долгов не отвечают |
| [Банкротство](bankruptcy/README.md) | **Ведущий оператор** (ежедневно, ст. 36 ЗРУ-684) | `LongListRecord.article36_check` (`Article36Ground.bankruptcy`) → `participant_status` | `known` (статус ГНК) | Живой канал ГНК на проде 2026-12-14 отдаёт код статуса юрлица (`20` банкротство, `31` ликвидация по банкротству, `23`/`30–34` ликвидация); отдельный судебный реестр не подтверждён |
| [Недобросовестные исполнители](dishonest-suppliers/README.md) | **Ведущий оператор** (ежедневно, Единый реестр по ст. 36) | `LongListRecord.article36_check` (`Article36Ground.dishonest_executor_registry`) → `participant_status` | `known` (реестр АГЗ) | Новый ЕРНИ в АГЗ (DXMAP) подтверждён на тесте 2026-12-14 и замещает продовый реестр (`tin`, `state`, даты, приказ, причина); порядок исключения из Short list — [Q-005](../questions/Q-005-sources.md), [Q-018](../questions/Q-018-long-list-record-exchange.md) |
| [Неисполненные судебные решения](court-enforcement/README.md) | **Ведущий оператор** (ежедневно, ст. 36 ЗРУ-684) | `LongListRecord.article36_check` (`unfulfilled_court_decisions` или сводное `tax_or_court_debt`, `summary_message?`) → `participant_status` | `known` (сводный шлюз АГЗ) | Проверяется в том же объединённом шлюзе АГЗ «ГНК + БПИ» (подтверждён на тесте 2026-12-14) без разделения на БПИ и сумм; на проде прежний раздельный канал БПИ не отвечает |
| [Лицензии и разрешения](licenses/README.md) | **Ведущий оператор** (ежедневно по кодам, где требуется; [NC-004#N6](../../concepts/nc-004-long-list.md#N6), [NC-004#N12](../../concepts/nc-004-long-list.md#N12)) | `LongListCodeQualification.licenses` (`ConfirmedLicenseSummary[]`) → влияет на `code_status` конкретного кода КТРУ | `unknown` (**нет**) | **Живой интеграции нет** ни на тесте, ни на проде (нет ни справочника лицензируемых кодов из 83 видов, ни рабочего API лицензий); [Q-008](../questions/Q-008-allowed-ktru-codes.md) |
| Работники и техника (кадры / МТБ) | **Ведущий оператор** (раз в полугодие по кодам, где требуется; [NC-004#N6](../../concepts/nc-004-long-list.md#N6), [NC-004#N12](../../concepts/nc-004-long-list.md#N12)) | `LongListCodeQualification.specialists` и `equipment` (`ConfirmedResourceSummary`) → `code_status` | `unknown` (**нет**) | **Внешних гос. интеграций нет** (ни по численности/квалификации работников, ни по технике/оборудованию) |
| [История договоров и исполнения](contract-history/README.md) | **Каждый оператор** по договорам своей системы за последние 24 мес. ([NC-011#N15](../../concepts/nc-011-contract-execution.md#N15)) | Дневные события `ContractRecord` (`is_historical_24m`) + ночной пакет `DailyOperatorMetricsPackage` до `02:00` ([RFC-009](../proposals/RFC-009-contract-execution-and-nightly-rating.md)) | `known` (схема обмена) | Охват прошлых не-спецаукционных договоров открыт в [Q-004](../questions/Q-004-rating.md) |
| [Расчётный контур / РКП (HKKP)](settlements/README.md) | **Оператор заказчика** и **оператор участника** каждый в своём локальном РКП | Суммы в тийинах (`Money`): `ReportCollateralStatusCommand`, `AuctionCompletedEvent` (`release` / `hold_until_contract_end`), `ContractCompletedEvent` (`collateral_release_eligible`) | `known` | Живой локальный РКП (идемпотентные блок/разблок и баланс) подтверждён на проде 2026-12-14; межоператорские расчёты и 10 % сбор Агентству — [Q-002](../questions/Q-002-collateral.md), [Q-017](../questions/Q-017-interoperator-settlements.md) |

## 3. Чего сейчас нет среди внешних интеграций (явные пробелы)

По итогам проверки живых интеграций (2026-12-14) на стороне площадки **отсутствуют**:
- **Лицензии и разрешения на 83 вида работ и услуг** — нет ни актуального справочника лицензируемых кодов КТРУ, ни живого API лицензий организаций ([licenses/](licenses/README.md));
- **Сведения о работниках (кадрах) и технике/оборудовании** для полугодового подтверждения `LongListCodeQualification.specialists` / `equipment` — внешних гос. интеграций нет;
- **Раздельные живые каналы ГНК и БПИ с суммами долга** — работает только сводный булев вердикт АГЗ «ГНК + БПИ» на новом контуре ([tax/](tax/README.md), [court-enforcement/](court-enforcement/README.md));
- **Отдельный судебный реестр банкротств и судебных споров с заказчиком** — есть только общий статус юрлица в ГНК ([bankruptcy/](bankruptcy/README.md));
- **Машиночитаемый перечень 21 предприятия-заказчика, единый межплощадочный ключ филиалов и внешняя автопроверка резидентства** ([organizations/](organizations/README.md), [Q-010](../questions/Q-010-company-matching.md), [Q-015](../questions/Q-015-participation-checks.md));
- **Автоматизированный контур перечисления 10 % сбора Агентству и межоператорского клиринга удержанных задатков** ([settlements/](settlements/README.md), [Q-017](../questions/Q-017-interoperator-settlements.md)).

Шаблон описания нового источника — [integration.md](../templates/integration.md).
