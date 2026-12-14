# TypeSpec-схемы межоператорского обмена: «специальный аукцион» и контур предотбора

Статус: draft (проектный черновик схем `v0.2` по [RFC-007](../../../proposals/RFC-007-special-auction-state-commands-events.md), [RFC-008](../../../proposals/RFC-008-prequalification-long-short-list.md), [SRC-017](../../../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md) и [SRC-018](../../../../incoming/session/2026-12-14-prequalification-lists-design.md)).

Пакет формализует на TypeSpec два связанных контура общего обмена — **специальный аукцион** и **предварительный отбор поставщиков (Long list, кабинет комиссии и Short list)** — поверх принятых проектом решений:
- [ADR-006](../../../adr/ADR-006-https-webhooks.md) (`RFC-006`) — прямой HTTPS (`POST` для команд и вебхуков с `Idempotency-Key`, `GET` для чтения);
- [ADR-007](../../../adr/ADR-007-auction-master.md) (`RFC-004`) — площадка создания как единственный мастер конкретного аукциона;
- [ADR-008](../../../adr/ADR-008-command-event-read.md) (`RFC-005`) — повторы отправителем, дедупликация получателем, запрос операции по ключу и обычное чтение;
- [Q-006](../../../questions/Q-006-admission-owner.md) (`agreed`) — специальный информационный портал (`special_portal`) как владелец оригинала Short list и кабинета комиссии.

## Состав файлов

| Файл | Назначение |
|---|---|
| [common.tsp](common.tsp) | Базовые скаляры (`AuctionId`, `LongListId`, `CommissionSessionId`, `ShortListAdmissionId`, `IdempotencyKey`, `Tiyin` — целые тийины `int64`, `KtruCode`), денежные модели `Money` и `PriceMoney`, `OperatorCode` и `ExchangeActorCode` (включая `special_portal`), `OrganizationRef` ([Q-010](../../../questions/Q-010-company-matching.md)), подписи ЭЦП (`OperatorSignature`, `PortalSignature`, `OfficialSignature`, `ParticipantSignature`), конверты `CommandEnvelope` / `EventEnvelope` / `PortalEventEnvelope`, `OperationRecord` и `WebhookAck` |
| [statuses.tsp](statuses.tsp) | Межоператорские статусы аукциона (`AuctionStatus`: `announced`, `bidding`, `paused`, `closing`, `completed`, `failed`, `cancelled`), типы внешних команд `AuctionCommandType`, статусы задатка `CollateralStatus`, коды отказов по ставке `BidRejectionCode` и дескриптор `AuctionStatusDescriptor` |
| [auction.tsp](auction.tsp) | Полная схема сущности `SpecialAuction`, позиции работ/услуг `AuctionItem`, финансовые условия `AuctionFinancialTerms`, расписание `AuctionSchedule`, обезличенная/раскрываемая ставка `PublicBidEntry` и итог торгов `AuctionResult` (`ParticipantOutcome`) |
| [commands.tsp](commands.tsp) | Схемы межоператорских команд оператора участника к мастеру аукциона (`ReportCollateralStatusCommand`, `SubmitBidCommand`, `ReleaseCollateralLockCommand`, их ответы и объединение `AnyAuctionCommand`) с типизированной ссылкой `shortlist_admission_ref: ShortListAdmissionId` |
| [events.tsp](events.tsp) | Схемы всех 12 межоператорских событий аукциона (`AuctionAnnouncedEvent` .. `AuctionCancelledEvent`) и объединение `AnyAuctionEvent` |
| [prequalification-statuses.tsp](prequalification-statuses.tsp) | Двухуровневый статус `LongListStatus` (`active`, `suspended`, `excluded` для участника и каждого кода КТРУ), основания ст. 36 `Article36Ground`, статусы замечаний `LongListIssueStatus`, статусы сессии комиссии `CommissionSessionStatus` (`open_for_notes`, `voting`, `finalized`), исходы голосования и автоисходов `CommissionDecisionOutcome` (`60+` и `40–59`), статусы допуска `ShortListStatus` и дескрипторы |
| [prequalification.tsp](prequalification.tsp) | Схемы сущностей предотбора: `LongListRecord` (с `code_qualifications` и `leading_operator_history`), `LongListIssueRecord`, `LongListHistoryResponse`, `CommissionSessionSummary` (`CommissionAgendaItem` с входным `rating_score`), `CommissionDecisionRecord` и `ShortListAdmission` |
| [prequalification-commands.tsp](prequalification-commands.tsp) | Схемы команд контура предотбора: к ведущему оператору (`ReportLongListIssueCommand`, `RequestLeadingOperatorTransferCommand`, `AnyLongListCommand`) и к специальному порталу (`SubmitCommissionOperatorNoteCommand`, кандидат `SubmitShortListAppealCommand`, `AnyPortalPrequalificationCommand`) |
| [prequalification-events.tsp](prequalification-events.tsp) | Схемы всех 9 вебхук-событий предотбора: 6 событий ведущего оператора по Long list и 3 события спецпортала по комиссии и Short list (`AnyPrequalificationEvent`) |
| [main.tsp](main.tsp) | Все HTTP-интерфейсы чтения (`GET /v1/auctions...`, `GET /v1/long-list...`, `GET /v1/commission/sessions...`, `GET /v1/short-list...`, `GET /v1/operations/{idempotencyKey}`), команд (`POST .../commands/...`) и приёма вебхуков (`POST /v1/webhooks/auction-events`, `POST /v1/webhooks/prequalification-events`) |
| [package.json](package.json), [tspconfig.yaml](tspconfig.yaml) | Конфигурация компиляции TypeSpec в OpenAPI 3.0 |

## Проверка компиляции

```bash
npm install
npx tsp compile main.tsp --warn-as-error
```

Успешная компиляция генерирует OpenAPI 3.0 спецификацию (`tsp-output/@typespec/openapi3/openapi.yaml`); `node_modules/` и `tsp-output/` в git не коммитятся.

Сквозные сценарии с последовательностью вызовов и JSON-примерами под эти схемы:
- [Полный путь «специального аукциона»: от создания до закрытия](../auction-lifecycle.md)
- [Полный путь предотбора: Long list, комиссия и Short list](../prequalification-lifecycle.md)
