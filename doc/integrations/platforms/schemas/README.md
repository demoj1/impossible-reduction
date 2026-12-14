# TypeSpec-схемы межоператорского «специального аукциона»

Статус: draft (проектный черновик схем `v0.1` по [RFC-007](../../../proposals/RFC-007-special-auction-state-commands-events.md) и [SRC-017](../../../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md)).

Пакет формализует на TypeSpec сущность специального аукциона, его статусную модель, все команды и все вебхук-события поверх принятых проектом решений:
- [ADR-006](../../../adr/ADR-006-https-webhooks.md) (`RFC-006`) — прямой HTTPS (`POST` для команд и вебхуков с `Idempotency-Key`, `GET` для чтения);
- [ADR-007](../../../adr/ADR-007-auction-master.md) (`RFC-004`) — площадка создания как единственный мастер конкретного аукциона;
- [ADR-008](../../../adr/ADR-008-command-event-read.md) (`RFC-005`) — повторы отправителем, дедупликация получателем, запрос операции по ключу и обычное чтение.

## Состав файлов

| Файл | Назначение |
|---|---|
| [common.tsp](common.tsp) | Базовые скаляры (`AuctionId`, `IdempotencyKey`, `Tiyin` — целые тийины `int64`, `KtruCode`), две денежные модели — `Money` (суммы без налога: задатки, сборы, пороги) и `PriceMoney` (цены и ставки с `without_nds`, `with_nds`, `nds_amount`, `nds_rate`), `OperatorCode`, `OrganizationRef` ([Q-010](../../../questions/Q-010-company-matching.md)), подписи ЭЦП, конверты `CommandEnvelope` / `EventEnvelope`, `OperationRecord` и `WebhookAck` |
| [statuses.tsp](statuses.tsp) | Внутренние предпубликационные статусы мастера (`MasterInternalAuctionStatus`), межоператорские статусы аукциона (`AuctionStatus`: `announced`, `bidding`, `paused`, `closing`, `completed`, `failed`, `cancelled`), статусы задатка (`CollateralStatus`), коды отказов по ставке (`BidRejectionCode`) и дескриптор правил статуса `AuctionStatusDescriptor` |
| [auction.tsp](auction.tsp) | Полная схема сущности `SpecialAuction`, предпубликационный черновик на мастере `MasterAuctionDraft` (`CreateAuctionItemInput`, `ModerationRejectionReason`), позиции работ/услуг `AuctionItem`, финансовые условия `AuctionFinancialTerms`, расписание `AuctionSchedule`, обезличенная/раскрываемая ставка `PublicBidEntry` и итог торгов `AuctionResult` (`ParticipantOutcome`) |
| [commands.tsp](commands.tsp) | Схемы всех межоператорских команд к мастеру (`ReportCollateralStatusCommand`, `SubmitBidCommand`, `ReleaseCollateralLockCommand` и их ответы), а также всех 12 локальных команд жизненного цикла мастера — от создания черновика, комплаенса и модерации до публикации, паузы и закрытия (`AnyMasterLifecycleCommand`) |
| [events.tsp](events.tsp) | Схемы всех 12 межоператорских событий (`AuctionAnnouncedEvent`, `AuctionAnnouncementUpdatedEvent`, `AuctionCollateralStatusReportedEvent`, `AuctionBiddingStartedEvent`, `AuctionBidAcceptedEvent`, `AuctionBiddingExtendedEvent`, `AuctionPausedEvent`, `AuctionResumedEvent`, `AuctionClosingStartedEvent`, `AuctionCompletedEvent`, `AuctionFailedEvent`, `AuctionCancelledEvent`) и объединение `AnyAuctionEvent` |
| [main.tsp](main.tsp) | HTTP-интерфейсы чтения (`GET /v1/auctions...`, `GET /v1/operations/{idempotencyKey}`), команд мастера (`POST /v1/auctions/{auctionId}/commands/...`) и приёма вебхуков (`POST /v1/webhooks/auction-events`) |
| [package.json](package.json), [tspconfig.yaml](tspconfig.yaml) | Конфигурация компиляции TypeSpec в OpenAPI 3.0 |

## Проверка компиляции

```bash
npm install
npx tsp compile main.tsp
```

Успешная компиляция генерирует OpenAPI 3.0 спецификацию (`tsp-output/@typespec/openapi3/openapi.yaml`); `node_modules/` и `tsp-output/` в git не коммитятся.

Сквозное описание полного жизненного цикла с последовательностью вызовов и JSON-примерами под эти схемы — в [полном пути аукциона](../auction-lifecycle.md).
