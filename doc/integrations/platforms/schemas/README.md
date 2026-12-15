# TypeSpec-схемы межоператорского обмена: «специальный аукцион», предотбор, договоры и ночной рейтинг

Статус: базовый проектный пакет схем `v0.6` (`agreed` проектом, вынесен на подпись участникам в [4 пачках RFC](../../../proposals/signoff-packs.md): [RFC-010](../../../proposals/RFC-010-money-envelopes-and-actors.md), [RFC-011](../../../proposals/RFC-011-idempotency-header-and-state-version.md), [RFC-007](../../../proposals/RFC-007-special-auction-state-commands-events.md), [RFC-008](../../../proposals/RFC-008-prequalification-long-short-list.md), [RFC-009](../../../proposals/RFC-009-contract-execution-and-nightly-rating.md) · по [SRC-017](../../../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md)–[SRC-025](../../../../incoming/session/2026-12-15-http-errors-branches-bidding-hash.md)).

Пакет формализует на TypeSpec весь сквозной межоператорский обмен — **специальный аукцион**, **предварительный отбор поставщиков (Long list, комиссия, Short list)**, **исполнение договоров** и **ежесуточный расчёт/хеш-сверку рейтинга (`02:00 / 04:00 / 06:00`)** — поверх принятых проектом решений:
- [ADR-006](../../../adr/ADR-006-https-webhooks.md) (`RFC-006`) — прямой HTTPS (синхронные `POST`-команды с заголовком `Idempotency-Key`, `POST`-вебхуки событий по `state_version`, `GET` для чтения);
- [ADR-007](../../../adr/ADR-007-auction-master.md) (`RFC-004`) — площадка создания как единственный мастер конкретного аукциона;
- [ADR-008](../../../adr/ADR-008-command-event-read.md) (`RFC-005`) и [RFC-011](../../../proposals/RFC-011-idempotency-header-and-state-version.md) — повторы отправителем, дедупликация команд по `Idempotency-Key` (30 дней) и вебхуков по `state_version`, без `202` и `GET /operations`;
- [Q-006](../../../questions/Q-006-admission-owner.md) (`agreed`) — специальный информационный портал (`special_portal`) как владелец оригинала Short list, кабинета комиссии и арбитр сверки рейтинга.

## Состав файлов

| Файл | Назначение |
|---|---|
| [common.tsp](common.tsp) | Базовые скаляры (`AuctionId`, `LongListId`, `CommissionSessionId`, `ShortListAdmissionId`, `ContractId`, `RatingDayId`, `IdempotencyKey`, `Tiyin` — целые тийины `int64`, `KtruCode`), денежные модели `Money` и `PriceMoney`, `OperatorCode` и `ExchangeActorCode` (включая `special_portal`), `OrganizationRef` ([Q-010](../../../questions/Q-010-company-matching.md)), подписи ЭЦП, конверты `CommandEnvelope` / `EventEnvelope` / `PortalEventEnvelope`, синхронный `CommandResponse` и `WebhookAck` |
| [statuses.tsp](statuses.tsp) | Статусы аукциона `AuctionStatus`, типы команд `AuctionCommandType`, статусы задатка `CollateralStatus`, коды отказов `BidRejectionCode` и дескриптор `AuctionStatusDescriptor` |
| [auction.tsp](auction.tsp) | Сущность `SpecialAuction`, позиции `AuctionItem`, финансовые условия `AuctionFinancialTerms`, расписание `AuctionSchedule`, ставка `PublicBidEntry` и итог торгов `AuctionResult` |
| [commands.tsp](commands.tsp) | Команды к мастеру аукциона (`ReportCollateralStatusCommand`, `SubmitBidCommand`, `ReleaseCollateralLockCommand`, `AnyAuctionCommand`) |
| [events.tsp](events.tsp) | 12 вебхук-событий аукциона (`AuctionAnnouncedEvent` .. `AuctionCancelledEvent`, `AnyAuctionEvent`) |
| [prequalification-statuses.tsp](prequalification-statuses.tsp) | Двухуровневый `LongListStatus`, основания ст. 36 `Article36Ground`, `LongListIssueStatus`, `CommissionSessionStatus`, `CommissionDecisionOutcome` (`60+` и `40–59`), `ShortListStatus` и дескрипторы |
| [prequalification.tsp](prequalification.tsp) | Сущности предотбора: `LongListRecord`, `LongListIssueRecord`, `LongListHistoryResponse`, `CommissionSessionSummary`, `CommissionDecisionRecord` и `ShortListAdmission` |
| [prequalification-commands.tsp](prequalification-commands.tsp) | Команды предотбора к ведущему оператору (`ReportLongListIssueCommand`, `RequestLeadingOperatorTransferCommand`) и к спецпорталу (`SubmitCommissionOperatorNoteCommand`, `SubmitShortListAppealCommand`) |
| [prequalification-events.tsp](prequalification-events.tsp) | 9 вебхук-событий предотбора (`AnyPrequalificationEvent`) |
| [execution-and-rating-statuses.tsp](execution-and-rating-statuses.tsp) | Статусы договора `ContractExecutionStatus` (`concluded`, `completed`, `terminated`), основания продления и стороны расторжения, статусы суточного цикла рейтинга и исходы сверки `RatingReconciliationOutcome` (`confirmed_unanimous`, `provisional_majority`, `fallback_previous_day`) |
| [execution-and-rating.tsp](execution-and-rating.tsp) | Карточка договора `ContractRecord` (с `is_disputed` для исключения из `K3`), этапы, продление, отказ победителя `WinnerContractRefusalRecord`, раздельные счётчики `DailyOperatorMetricsPackage` (`02:00`), манифест входов `DailyRatingInputManifest`, таблица рейтинга `RatingResultTable` (`participant × ktru_code`, `CriterionScoreDetail` с `has_empty_base`) и протокол сверки `RatingReconciliationReport` |
| [execution-and-rating-commands.tsp](execution-and-rating-commands.tsp) | Команды пояснения участника по расторжению (`SubmitTerminationExplanationCommand`, 5 р.д.), обращения об ошибке в записи исполнения (`ReportExecutionRecordErrorCommand`, 5 р.д.) и сдачи контрольной суммы рейтинга до `04:00` (`SubmitRatingChecksumCommand`) |
| [execution-and-rating-events.tsp](execution-and-rating-events.tsp) | 9 вебхук-событий исполнения договоров (`AnyContractExecutionEvent`) и 3 вебхук-события ночного цикла рейтинга (`DailyOperatorMetricsPublishedEvent`, `DailyRatingInputManifestLockedEvent`, `RatingReconciliationCompletedEvent`, `AnyRatingEvent`) |
| [main.tsp](main.tsp) | **Единственный источник истины всех HTTP-маршрутов** (`41` операция): интерфейсы чтения (`GET`), дозапрос пропущенных записей (`since_version`), синхронные команды (`POST`) и 4 вебхука событий (`OperatorEventWebhookApi`) |
| [package.json](package.json), [package-lock.json](package-lock.json), [tspconfig.yaml](tspconfig.yaml) | Зафиксированные зависимости и конфигурация компиляции TypeSpec в OpenAPI 3.0 |

## Автогенерируемые артефакты (`make generate`)

Из TypeSpec-исходников одной командой `make generate` собирается папка `generated/` (редактировать её вручную запрещено — свежесть байт-в-байт и соответствие JSON-примеров проверяются в `make check-generated` и CI):

| Артефакт | Назначение |
|---|---|
| [generated/api-reference.md](generated/api-reference.md) | Полный человекочитаемый справочник всех `41` HTTP-операций, вебхук-событий, `38` перечислений и `214` моделей с кликабельными якорями |
| [generated/openapi.yaml](generated/openapi.yaml) | Готовая спецификация OpenAPI 3.0 (`v0.6.0`) — сразу для Swagger UI, Postman и генераторов клиентов/серверов (`openapi-generator`, `oapi-codegen`, `orval` и др.) |
| [generated/schemas.json](generated/schemas.json) | Единый JSON Schema Draft-07 бандл всех `214` моделей для рантайм-валидации и автопроверки всех ```` ```json ```` примеров в `doc/` |
| [generated/types.ts](generated/types.ts) | Строгие TypeScript-интерфейсы, union-типы с JSDoc из `@doc` и типизированный каталог маршрутов `API_OPERATIONS` |

## Проверка компиляции, автогенерации и ссылок

Из корня репозитория (единый гейт проекта и CI [.github/workflows/check.yml](../../../../.github/workflows/check.yml)):

```bash
make check
```

После любой правки `*.tsp` обнови форматирование и сгенерированные файлы:

```bash
make fmt && make generate
```

Промежуточные артефакты `node_modules/` и `tsp-output/` в git не коммитятся, а финальные производные артефакты живут в `generated/` и сверяются в CI (`make check-generated`).

Сквозные сценарии с последовательностью вызовов и JSON-примерами под эти схемы:
- [Полный путь «специального аукциона»: от создания до закрытия](../auction-lifecycle.md)
- [Полный путь предотбора: Long list, комиссия и Short list](../prequalification-lifecycle.md)
- [Полный путь сведений об исполнении договоров и ночной сверки рейтинга](../rating-and-execution-lifecycle.md)
