<!-- AUTO-GENERATED FROM TypeSpec (doc/integrations/platforms/schemas/main.tsp). DO NOT EDIT BY HAND. Run: make generate -->

# Справочник API: Special Auction, Prequalification & Rating Inter-Operator Exchange API (Draft v0.6)

> **Автогенерируемый справочник** (версия `0.6.0`). Единственный источник истины — TypeSpec в [main.tsp](../main.tsp). Не редактируй вручную: правь `*.tsp` и запускай `make generate`.
>
> Готовые машинные артефакты рядом: [openapi.yaml](openapi.yaml) · [schemas.json](schemas.json) · [types.ts](types.ts) · [обзор пакета](../README.md).

Межоператорский HTTPS-контракт специального аукциона, контура предотбора (Long list, комиссия, Short list), исполнения договоров и ночной сверки рейтинга (ADR-006..ADR-009, RFC-004..RFC-011, Q-006, Q-010, Q-020..Q-030, SRC-025).

## Оглавление

- [1. Сводная таблица HTTP-операций (41)](#1-сводная-таблица-http-операций)
- [2. Подробное описание операций по контурам](#2-подробное-описание-операций-по-контурам)
- [3. Каталог вебхук-событий](#3-каталог-вебхук-событий)
- [4. Перечисления — статусы, коды отказов и роли (38)](#4-перечисления-статусы-коды-отказов-и-роли)
- [5. Все модели данных (214)](#5-все-модели-данных)

<a id="1-сводная-таблица-http-операций"></a>
## 1. Сводная таблица HTTP-операций

| Контур | Операция | Метод и путь | Заголовок | Тело запроса | Коды ответа |
|---|---|---|---|---|---|
| Auction Read | [`listAuctions`](#op-listauctions) | `GET /v1/auctions` | — | — | `200`, `400`, `401`, `403`, `429` |
| Auction Read | [`listAuctionStatuses`](#op-listauctionstatuses) | `GET /v1/auctions/statuses` | — | — | `200`, `400`, `401`, `403`, `429` |
| Auction Read | [`getAuction`](#op-getauction) | `GET /v1/auctions/{auctionId}` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Auction Read | [`listAuctionBids`](#op-listauctionbids) | `GET /v1/auctions/{auctionId}/bids` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Auction Commands | [`submitBid`](#op-submitbid) | `POST /v1/auctions/{auctionId}/commands/bids` | `Idempotency-Key` | [SubmitBidCommand](#model-submitbidcommand) | `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429` |
| Auction Commands | [`reportCollateralStatus`](#op-reportcollateralstatus) | `POST /v1/auctions/{auctionId}/commands/collateral` | `Idempotency-Key` | [ReportCollateralStatusCommand](#model-reportcollateralstatuscommand) | `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429` |
| Auction Commands | [`releaseCollateralLock`](#op-releasecollaterallock) | `POST /v1/auctions/{auctionId}/commands/collateral-release` | `Idempotency-Key` | [ReleaseCollateralLockCommand](#model-releasecollaterallockcommand) | `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429` |
| Auction Read | [`listAuctionEvents`](#op-listauctionevents) | `GET /v1/auctions/{auctionId}/events` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Commission Read | [`listCommissionSessions`](#op-listcommissionsessions) | `GET /v1/commission/sessions` | — | — | `200`, `400`, `401`, `403`, `429` |
| Commission Read | [`getCommissionSession`](#op-getcommissionsession) | `GET /v1/commission/sessions/{sessionId}` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Commission Commands | [`submitCommissionOperatorNote`](#op-submitcommissionoperatornote) | `POST /v1/commission/sessions/{sessionId}/commands/operator-notes` | `Idempotency-Key` | [SubmitCommissionOperatorNoteCommand](#model-submitcommissionoperatornotecommand) | `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429` |
| Contracts Read | [`listContracts`](#op-listcontracts) | `GET /v1/contracts` | — | — | `200`, `400`, `401`, `403`, `429` |
| Contracts Read | [`getWinnerContractRefusal`](#op-getwinnercontractrefusal) | `GET /v1/contracts/refusals/{refusalId}` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Contracts Read | [`listContractStatuses`](#op-listcontractstatuses) | `GET /v1/contracts/statuses` | — | — | `200`, `400`, `401`, `403`, `429` |
| Contracts Read | [`getContract`](#op-getcontract) | `GET /v1/contracts/{contractId}` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Contracts Commands | [`reportExecutionRecordError`](#op-reportexecutionrecorderror) | `POST /v1/contracts/{contractId}/commands/error-appeals` | `Idempotency-Key` | [ReportExecutionRecordErrorCommand](#model-reportexecutionrecorderrorcommand) | `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429` |
| Contracts Commands | [`submitTerminationExplanation`](#op-submitterminationexplanation) | `POST /v1/contracts/{contractId}/commands/termination-explanation` | `Idempotency-Key` | [SubmitTerminationExplanationCommand](#model-submitterminationexplanationcommand) | `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429` |
| Contracts Read | [`listContractEvents`](#op-listcontractevents) | `GET /v1/contracts/{contractId}/events` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Long List Read | [`listLongListRecords`](#op-listlonglistrecords) | `GET /v1/long-list` | — | — | `200`, `400`, `401`, `403`, `429` |
| Long List Read | [`listLongListStatuses`](#op-listlongliststatuses) | `GET /v1/long-list/statuses` | — | — | `200`, `400`, `401`, `403`, `429` |
| Long List Read | [`getLongListRecord`](#op-getlonglistrecord) | `GET /v1/long-list/{longListId}` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Long List Commands | [`reportLongListIssue`](#op-reportlonglistissue) | `POST /v1/long-list/{longListId}/commands/issues` | `Idempotency-Key` | [ReportLongListIssueCommand](#model-reportlonglistissuecommand) | `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429` |
| Long List Commands | [`requestLeadingOperatorTransfer`](#op-requestleadingoperatortransfer) | `POST /v1/long-list/{longListId}/commands/transfer` | `Idempotency-Key` | [RequestLeadingOperatorTransferCommand](#model-requestleadingoperatortransfercommand) | `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429` |
| Long List Read | [`listLongListEvents`](#op-listlonglistevents) | `GET /v1/long-list/{longListId}/events` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Long List Read | [`getLongListHistory`](#op-getlonglisthistory) | `GET /v1/long-list/{longListId}/history` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Rating Commands | [`submitRatingChecksum`](#op-submitratingchecksum) | `POST /v1/rating/days/{ratingDay}/commands/checksums` | `Idempotency-Key` | [SubmitRatingChecksumCommand](#model-submitratingchecksumcommand) | `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429` |
| Rating Read | [`listRatingEvents`](#op-listratingevents) | `GET /v1/rating/days/{ratingDay}/events` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Rating Read | [`getDailyRatingManifest`](#op-getdailyratingmanifest) | `GET /v1/rating/days/{ratingDay}/manifest` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Rating Read | [`getOperatorDailyMetrics`](#op-getoperatordailymetrics) | `GET /v1/rating/days/{ratingDay}/operator-metrics/{operatorCode}` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Rating Read | [`getDailyRatingReconciliation`](#op-getdailyratingreconciliation) | `GET /v1/rating/days/{ratingDay}/reconciliation` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Rating Read | [`getDailyRatingTable`](#op-getdailyratingtable) | `GET /v1/rating/days/{ratingDay}/table` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Rating Read | [`getParticipantActiveRatings`](#op-getparticipantactiveratings) | `GET /v1/rating/participants/{inn}` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Short List Read | [`listShortListAdmissions`](#op-listshortlistadmissions) | `GET /v1/short-list` | — | — | `200`, `400`, `401`, `403`, `429` |
| Short List Commands | [`submitShortListAppeal`](#op-submitshortlistappeal) | `POST /v1/short-list/commands/appeals` | `Idempotency-Key` | [SubmitShortListAppealCommand](#model-submitshortlistappealcommand) | `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429` |
| Short List Commands | [`registerLongListIssueAtPortal`](#op-registerlonglistissueatportal) | `POST /v1/short-list/commands/long-list/{longListId}/issues` | `Idempotency-Key` | [ReportLongListIssueCommand](#model-reportlonglistissuecommand) | `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429` |
| Short List Read | [`listShortListStatuses`](#op-listshortliststatuses) | `GET /v1/short-list/statuses` | — | — | `200`, `400`, `401`, `403`, `429` |
| Short List Read | [`getShortListAdmission`](#op-getshortlistadmission) | `GET /v1/short-list/{admissionId}` | — | — | `200`, `400`, `401`, `403`, `404`, `429` |
| Event Webhooks | [`receiveAuctionEvent`](#op-receiveauctionevent) | `POST /v1/webhooks/auction-events` | — | [AnyAuctionEvent](#model-anyauctionevent) | `200`, `400`, `401`, `403`, `429` |
| Event Webhooks | [`receiveExecutionEvent`](#op-receiveexecutionevent) | `POST /v1/webhooks/execution-events` | — | [AnyContractExecutionEvent](#model-anycontractexecutionevent) | `200`, `400`, `401`, `403`, `429` |
| Event Webhooks | [`receivePrequalificationEvent`](#op-receiveprequalificationevent) | `POST /v1/webhooks/prequalification-events` | — | [AnyPrequalificationEvent](#model-anyprequalificationevent) | `200`, `400`, `401`, `403`, `429` |
| Event Webhooks | [`receiveRatingEvent`](#op-receiveratingevent) | `POST /v1/webhooks/rating-events` | — | [AnyRatingEvent](#model-anyratingevent) | `200`, `400`, `401`, `403`, `429` |

<a id="2-подробное-описание-операций-по-контурам"></a>
## 2. Подробное описание операций по контурам

### Auction Read

<a id="op-listauctions"></a>
#### `listAuctions` — `GET /v1/auctions`

Каталог объявленных специальных аукционов мастера (обычное чтение HTTPS GET, ADR-008).

- **Интерфейс:** `MasterAuctionReadApi` (`operationId: MasterAuctionReadApi_listAuctions`)
- **Параметры:**
  - `status` (*query*, опциональный): [AuctionStatus](#model-auctionstatus)
  - `ktru_code` (*query*, опциональный): [KtruCode](#model-ktrucode)
  - `limit` (*query*, опциональный): `integer (int32)`
  - `offset` (*query*, опциональный): `integer (int32)`
- **Ответы:**
  - `200`: [SpecialAuctionListResponse](#model-specialauctionlistresponse)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-listauctionstatuses"></a>
#### `listAuctionStatuses` — `GET /v1/auctions/statuses`

Формальное описание статусной модели аукциона, допустимых команд и переходов.

- **Интерфейс:** `MasterAuctionReadApi` (`operationId: MasterAuctionReadApi_listAuctionStatuses`)
- **Ответы:**
  - `200`: Array\<[AuctionStatusDescriptor](#model-auctionstatusdescriptor)\>
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-getauction"></a>
#### `getAuction` — `GET /v1/auctions/{auctionId}`

Актуальный снимок специального аукциона у его мастера для чтения и восстановления после пропуска вебхуков (ADR-008, RFC-001, RFC-011).

- **Интерфейс:** `MasterAuctionReadApi` (`operationId: MasterAuctionReadApi_getAuction`)
- **Параметры:**
  - `auctionId` (*path*, обязательный): [AuctionId](#model-auctionid)
- **Ответы:**
  - `200`: [SpecialAuction](#model-specialauction)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-listauctionbids"></a>
#### `listAuctionBids` — `GET /v1/auctions/{auctionId}/bids`

Лента принятых ставок по аукциону (обезличена до статуса completed, раскрыта после completed; NC-009#N14).

- **Интерфейс:** `MasterAuctionReadApi` (`operationId: MasterAuctionReadApi_listAuctionBids`)
- **Параметры:**
  - `auctionId` (*path*, обязательный): [AuctionId](#model-auctionid)
- **Ответы:**
  - `200`: [AuctionBidListResponse](#model-auctionbidlistresponse)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-listauctionevents"></a>
#### `listAuctionEvents` — `GET /v1/auctions/{auctionId}/events`

Дозапрос пропущенных подписанных записей событий аукциона после указанной версии state_version (Q-020, RFC-011).

- **Интерфейс:** `MasterAuctionReadApi` (`operationId: MasterAuctionReadApi_listAuctionEvents`)
- **Параметры:**
  - `auctionId` (*path*, обязательный): [AuctionId](#model-auctionid)
  - `since_version` (*query*, опциональный): `integer (int64)`
  - `limit` (*query*, опциональный): `integer (int32)`
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

### Auction Commands

<a id="op-submitbid"></a>
#### `submitBid` — `POST /v1/auctions/{auctionId}/commands/bids`

Синхронно передать ценовое предложение участника мастеру аукциона (только в статусе bidding; доменные отказы торгов возвращаются с 200 OK в SubmitBidResult { accepted: false }; повтор POST с тем же Idempotency-Key возвращает сохранённый ответ).

- **Интерфейс:** `MasterAuctionCommandApi` (`operationId: MasterAuctionCommandApi_submitBid`)
- **Параметры:**
  - `auctionId` (*path*, обязательный): [AuctionId](#model-auctionid)
  - `Idempotency-Key` (*header*, обязательный): [IdempotencyKey](#model-idempotencykey)
- **Тело запроса (`application/json`):** [SubmitBidCommand](#model-submitbidcommand)
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `409`: [CommandError](#model-commanderror)
  - `422`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-reportcollateralstatus"></a>
#### `reportCollateralStatus` — `POST /v1/auctions/{auctionId}/commands/collateral`

Синхронно подтвердить мастеру блокировку задатка и сбора участника (статусы announced, bidding; повтор POST с тем же Idempotency-Key возвращает сохранённый ответ).

- **Интерфейс:** `MasterAuctionCommandApi` (`operationId: MasterAuctionCommandApi_reportCollateralStatus`)
- **Параметры:**
  - `auctionId` (*path*, обязательный): [AuctionId](#model-auctionid)
  - `Idempotency-Key` (*header*, обязательный): [IdempotencyKey](#model-idempotencykey)
- **Тело запроса (`application/json`):** [ReportCollateralStatusCommand](#model-reportcollateralstatuscommand)
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `409`: [CommandError](#model-commanderror)
  - `422`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-releasecollaterallock"></a>
#### `releaseCollateralLock` — `POST /v1/auctions/{auctionId}/commands/collateral-release`

[ЗАГОТОВКА до Q-002] Синхронно освободить предварительную блокировку задатка участника без лидерства (статусы announced, bidding; Q-002, Q-028).

- **Интерфейс:** `MasterAuctionCommandApi` (`operationId: MasterAuctionCommandApi_releaseCollateralLock`)
- **Параметры:**
  - `auctionId` (*path*, обязательный): [AuctionId](#model-auctionid)
  - `Idempotency-Key` (*header*, обязательный): [IdempotencyKey](#model-idempotencykey)
- **Тело запроса (`application/json`):** [ReleaseCollateralLockCommand](#model-releasecollaterallockcommand)
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `409`: [CommandError](#model-commanderror)
  - `422`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

### Long List Read

<a id="op-listlonglistrecords"></a>
#### `listLongListRecords` — `GET /v1/long-list`

Каталог записей Long list ведущего оператора (обычное чтение HTTPS GET, ADR-008, RFC-008, Q-010).

- **Интерфейс:** `LeadingOperatorLongListReadApi` (`operationId: LeadingOperatorLongListReadApi_listLongListRecords`)
- **Параметры:**
  - `participant_status` (*query*, опциональный): [LongListStatus](#model-longliststatus)
  - `ktru_code` (*query*, опциональный): [KtruCode](#model-ktrucode)
  - `inn` (*query*, опциональный): `string`
  - `branch_key` (*query*, опциональный): `string`
  - `limit` (*query*, опциональный): `integer (int32)`
  - `offset` (*query*, опциональный): `integer (int32)`
- **Ответы:**
  - `200`: [LongListListResponse](#model-longlistlistresponse)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-listlongliststatuses"></a>
#### `listLongListStatuses` — `GET /v1/long-list/statuses`

Формальное описание правил двухуровневого статуса LongListStatus.

- **Интерфейс:** `LeadingOperatorLongListReadApi` (`operationId: LeadingOperatorLongListReadApi_listLongListStatuses`)
- **Ответы:**
  - `200`: Array\<[LongListStatusDescriptor](#model-longliststatusdescriptor)\>
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-getlonglistrecord"></a>
#### `getLongListRecord` — `GET /v1/long-list/{longListId}`

Актуальный снимок записи Long list у её ведущего оператора (ADR-008, RFC-008).

- **Интерфейс:** `LeadingOperatorLongListReadApi` (`operationId: LeadingOperatorLongListReadApi_getLongListRecord`)
- **Параметры:**
  - `longListId` (*path*, обязательный): [LongListId](#model-longlistid)
- **Ответы:**
  - `200`: [LongListRecord](#model-longlistrecord)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-listlonglistevents"></a>
#### `listLongListEvents` — `GET /v1/long-list/{longListId}/events`

Дозапрос пропущенных подписанных записей событий Long list после указанной версии state_version (Q-020, RFC-011).

- **Интерфейс:** `LeadingOperatorLongListReadApi` (`operationId: LeadingOperatorLongListReadApi_listLongListEvents`)
- **Параметры:**
  - `longListId` (*path*, обязательный): [LongListId](#model-longlistid)
  - `since_version` (*query*, опциональный): `integer (int64)`
  - `limit` (*query*, опциональный): `integer (int32)`
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-getlonglisthistory"></a>
#### `getLongListHistory` — `GET /v1/long-list/{longListId}/history`

Полная неизменяемая история операций записи Long list для сверки и смены ведущего оператора (NC-004#N15, PPT-long-list-record-history).

- **Интерфейс:** `LeadingOperatorLongListReadApi` (`operationId: LeadingOperatorLongListReadApi_getLongListHistory`)
- **Параметры:**
  - `longListId` (*path*, обязательный): [LongListId](#model-longlistid)
- **Ответы:**
  - `200`: [LongListHistoryResponse](#model-longlisthistoryresponse)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

### Long List Commands

<a id="op-reportlonglistissue"></a>
#### `reportLongListIssue` — `POST /v1/long-list/{longListId}/commands/issues`

Направить ведущему оператору обоснованное сообщение о неверных сведениях в записи Long list (срок ответа — 3 р.д.; NC-004#N13, NC-004#N14).

- **Интерфейс:** `LeadingOperatorLongListCommandApi` (`operationId: LeadingOperatorLongListCommandApi_reportLongListIssue`)
- **Параметры:**
  - `longListId` (*path*, обязательный): [LongListId](#model-longlistid)
  - `Idempotency-Key` (*header*, обязательный): [IdempotencyKey](#model-idempotencykey)
- **Тело запроса (`application/json`):** [ReportLongListIssueCommand](#model-reportlonglistissuecommand)
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `409`: [CommandError](#model-commanderror)
  - `422`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-requestleadingoperatortransfer"></a>
#### `requestLeadingOperatorTransfer` — `POST /v1/long-list/{longListId}/commands/transfer`

Запросить у текущего ведущего оператора передачу записи Long list новому выбранному оператору с полной историей (NC-004#N15, Q-009).

- **Интерфейс:** `LeadingOperatorLongListCommandApi` (`operationId: LeadingOperatorLongListCommandApi_requestLeadingOperatorTransfer`)
- **Параметры:**
  - `longListId` (*path*, обязательный): [LongListId](#model-longlistid)
  - `Idempotency-Key` (*header*, обязательный): [IdempotencyKey](#model-idempotencykey)
- **Тело запроса (`application/json`):** [RequestLeadingOperatorTransferCommand](#model-requestleadingoperatortransfercommand)
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `409`: [CommandError](#model-commanderror)
  - `422`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

### Commission Read

<a id="op-listcommissionsessions"></a>
#### `listCommissionSessions` — `GET /v1/commission/sessions`

Список сессий голосования комиссии на специальном информационном портале (NC-007#N16, Q-006).

- **Интерфейс:** `SpecialPortalCommissionReadApi` (`operationId: SpecialPortalCommissionReadApi_listCommissionSessions`)
- **Параметры:**
  - `status` (*query*, опциональный): [CommissionSessionStatus](#model-commissionsessionstatus)
  - `session_kind` (*query*, опциональный): [CommissionSessionKind](#model-commissionsessionkind)
  - `limit` (*query*, опциональный): `integer (int32)`
  - `offset` (*query*, опциональный): `integer (int32)`
- **Ответы:**
  - `200`: [CommissionSessionListResponse](#model-commissionsessionlistresponse)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-getcommissionsession"></a>
#### `getCommissionSession` — `GET /v1/commission/sessions/{sessionId}`

Снимок сессии комиссии с повесткой и опубликованными решениями (NC-007#N18, NC-007#N29, NC-007#N30).

- **Интерфейс:** `SpecialPortalCommissionReadApi` (`operationId: SpecialPortalCommissionReadApi_getCommissionSession`)
- **Параметры:**
  - `sessionId` (*path*, обязательный): [CommissionSessionId](#model-commissionsessionid)
- **Ответы:**
  - `200`: [CommissionSessionDetail](#model-commissionsessiondetail)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

### Commission Commands

<a id="op-submitcommissionoperatornote"></a>
#### `submitCommissionOperatorNote` — `POST /v1/commission/sessions/{sessionId}/commands/operator-notes`

Внести от имени оператора дополнительную справку или заключение в кабинет комиссии в течение 3 р.д. после открытия сессии (NC-007#N19).

- **Интерфейс:** `SpecialPortalCommissionCommandApi` (`operationId: SpecialPortalCommissionCommandApi_submitCommissionOperatorNote`)
- **Параметры:**
  - `sessionId` (*path*, обязательный): [CommissionSessionId](#model-commissionsessionid)
  - `Idempotency-Key` (*header*, обязательный): [IdempotencyKey](#model-idempotencykey)
- **Тело запроса (`application/json`):** [SubmitCommissionOperatorNoteCommand](#model-submitcommissionoperatornotecommand)
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `409`: [CommandError](#model-commanderror)
  - `422`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

### Short List Read

<a id="op-listshortlistadmissions"></a>
#### `listShortListAdmissions` — `GET /v1/short-list`

Реестр записей допуска Short list на специальном информационном портале в разрезе (участник/филиал) × код КТРУ (NC-007#N4, Q-006, Q-010, Q-013).

- **Интерфейс:** `SpecialPortalShortListReadApi` (`operationId: SpecialPortalShortListReadApi_listShortListAdmissions`)
- **Параметры:**
  - `status` (*query*, опциональный): [ShortListStatus](#model-shortliststatus)
  - `ktru_code` (*query*, опциональный): [KtruCode](#model-ktrucode)
  - `inn` (*query*, опциональный): `string`
  - `branch_key` (*query*, опциональный): `string`
  - `leading_operator` (*query*, опциональный): [OperatorCode](#model-operatorcode)
  - `limit` (*query*, опциональный): `integer (int32)`
  - `offset` (*query*, опциональный): `integer (int32)`
- **Ответы:**
  - `200`: [ShortListAdmissionListResponse](#model-shortlistadmissionlistresponse)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-listshortliststatuses"></a>
#### `listShortListStatuses` — `GET /v1/short-list/statuses`

Формальное описание статусов допуска ShortListStatus.

- **Интерфейс:** `SpecialPortalShortListReadApi` (`operationId: SpecialPortalShortListReadApi_listShortListStatuses`)
- **Ответы:**
  - `200`: Array\<[ShortListStatusDescriptor](#model-shortliststatusdescriptor)\>
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-getshortlistadmission"></a>
#### `getShortListAdmission` — `GET /v1/short-list/{admissionId}`

Актуальный снимок записи допуска ShortListAdmission по её идентификатору (PPT-short-list-admission-check).

- **Интерфейс:** `SpecialPortalShortListReadApi` (`operationId: SpecialPortalShortListReadApi_getShortListAdmission`)
- **Параметры:**
  - `admissionId` (*path*, обязательный): [ShortListAdmissionId](#model-shortlistadmissionid)
- **Ответы:**
  - `200`: [ShortListAdmission](#model-shortlistadmission)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

### Short List Commands

<a id="op-submitshortlistappeal"></a>
#### `submitShortListAppeal` — `POST /v1/short-list/commands/appeals`

[ЗАГОТОВКА до Q-005] Подать через оператора подписанное участником возражение на решение комиссии — порядок прил. 7 отсутствует (NC-007#N33, Q-005, Q-028).

- **Интерфейс:** `SpecialPortalShortListCommandApi` (`operationId: SpecialPortalShortListCommandApi_submitShortListAppeal`)
- **Параметры:**
  - `Idempotency-Key` (*header*, обязательный): [IdempotencyKey](#model-idempotencykey)
- **Тело запроса (`application/json`):** [SubmitShortListAppealCommand](#model-submitshortlistappealcommand)
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `409`: [CommandError](#model-commanderror)
  - `422`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-registerlonglistissueatportal"></a>
#### `registerLongListIssueAtPortal` — `POST /v1/short-list/commands/long-list/{longListId}/issues`

Зарегистрировать на специальном портале сообщение другого оператора о неверных сведениях в записи Long list — направляется напрямую ведущему оператору и порталу, срок 3 р.д. отсчитывается от записи на портале (NC-004#N13, Q-025).

- **Интерфейс:** `SpecialPortalShortListCommandApi` (`operationId: SpecialPortalShortListCommandApi_registerLongListIssueAtPortal`)
- **Параметры:**
  - `longListId` (*path*, обязательный): [LongListId](#model-longlistid)
  - `Idempotency-Key` (*header*, обязательный): [IdempotencyKey](#model-idempotencykey)
- **Тело запроса (`application/json`):** [ReportLongListIssueCommand](#model-reportlonglistissuecommand)
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `409`: [CommandError](#model-commanderror)
  - `422`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

### Contracts Read

<a id="op-listcontracts"></a>
#### `listContracts` — `GET /v1/contracts`

Реестр договоров и сведений об их исполнении у оператора договора для отображения в ЛК любого оператора и трассировки рейтинга (NC-006#N12, NC-011#N3-N15, PPT-rating-fact-traceability, Q-010).

- **Интерфейс:** `OperatorContractExecutionReadApi` (`operationId: OperatorContractExecutionReadApi_listContracts`)
- **Параметры:**
  - `status` (*query*, опциональный): [ContractExecutionStatus](#model-contractexecutionstatus)
  - `participant_inn` (*query*, опциональный): `string`
  - `branch_key` (*query*, опциональный): `string`
  - `ktru_code` (*query*, опциональный): [KtruCode](#model-ktrucode)
  - `is_disputed` (*query*, опциональный): `boolean`
  - `limit` (*query*, опциональный): `integer (int32)`
  - `offset` (*query*, опциональный): `integer (int32)`
- **Ответы:**
  - `200`: [ContractListResponse](#model-contractlistresponse)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-getwinnercontractrefusal"></a>
#### `getWinnerContractRefusal` — `GET /v1/contracts/refusals/{refusalId}`

Снимок записи об отказе победителя от заключения договора (NC-011#N6, Q-020, Q-024).

- **Интерфейс:** `OperatorContractExecutionReadApi` (`operationId: OperatorContractExecutionReadApi_getWinnerContractRefusal`)
- **Параметры:**
  - `refusalId` (*path*, обязательный): `string`
- **Ответы:**
  - `200`: [WinnerContractRefusalRecord](#model-winnercontractrefusalrecord)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-listcontractstatuses"></a>
#### `listContractStatuses` — `GET /v1/contracts/statuses`

Формальное описание статусов договора ContractExecutionStatus.

- **Интерфейс:** `OperatorContractExecutionReadApi` (`operationId: OperatorContractExecutionReadApi_listContractStatuses`)
- **Ответы:**
  - `200`: Array\<[ContractStatusDescriptor](#model-contractstatusdescriptor)\>
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-getcontract"></a>
#### `getContract` — `GET /v1/contracts/{contractId}`

Актуальный снимок карточки договора и его исполнения по идентификатору с подписью владельца (PPT-execution-contract-id-unique, Q-020).

- **Интерфейс:** `OperatorContractExecutionReadApi` (`operationId: OperatorContractExecutionReadApi_getContract`)
- **Параметры:**
  - `contractId` (*path*, обязательный): [ContractId](#model-contractid)
- **Ответы:**
  - `200`: [ContractRecord](#model-contractrecord)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-listcontractevents"></a>
#### `listContractEvents` — `GET /v1/contracts/{contractId}/events`

Дозапрос пропущенных подписанных записей событий договора после указанной версии state_version (Q-020, RFC-011).

- **Интерфейс:** `OperatorContractExecutionReadApi` (`operationId: OperatorContractExecutionReadApi_listContractEvents`)
- **Параметры:**
  - `contractId` (*path*, обязательный): [ContractId](#model-contractid)
  - `since_version` (*query*, опциональный): `integer (int64)`
  - `limit` (*query*, опциональный): `integer (int32)`
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

### Contracts Commands

<a id="op-reportexecutionrecorderror"></a>
#### `reportExecutionRecordError` — `POST /v1/contracts/{contractId}/commands/error-appeals`

Направить оператору договора обращение участника об ошибке в зафиксированных сведениях исполнения (срок ответа — 5 р.д.; NC-006#N13, NC-006#N14).

- **Интерфейс:** `OperatorContractExecutionCommandApi` (`operationId: OperatorContractExecutionCommandApi_reportExecutionRecordError`)
- **Параметры:**
  - `contractId` (*path*, обязательный): [ContractId](#model-contractid)
  - `Idempotency-Key` (*header*, обязательный): [IdempotencyKey](#model-idempotencykey)
- **Тело запроса (`application/json`):** [ReportExecutionRecordErrorCommand](#model-reportexecutionrecorderrorcommand)
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `409`: [CommandError](#model-commanderror)
  - `422`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-submitterminationexplanation"></a>
#### `submitTerminationExplanation` — `POST /v1/contracts/{contractId}/commands/termination-explanation`

Передать оператору договора подписанное участником пояснение по расторжению в течение 5 р.д. (NC-011#N12, NC-011#N13, Q-016).

- **Интерфейс:** `OperatorContractExecutionCommandApi` (`operationId: OperatorContractExecutionCommandApi_submitTerminationExplanation`)
- **Параметры:**
  - `contractId` (*path*, обязательный): [ContractId](#model-contractid)
  - `Idempotency-Key` (*header*, обязательный): [IdempotencyKey](#model-idempotencykey)
- **Тело запроса (`application/json`):** [SubmitTerminationExplanationCommand](#model-submitterminationexplanationcommand)
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `409`: [CommandError](#model-commanderror)
  - `422`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

### Rating Read

<a id="op-listratingevents"></a>
#### `listRatingEvents` — `GET /v1/rating/days/{ratingDay}/events`

Дозапрос пропущенных подписанных записей событий суточного цикла рейтинга после указанной версии state_version (Q-020, RFC-011).

- **Интерфейс:** `NightlyRatingReadApi` (`operationId: NightlyRatingReadApi_listRatingEvents`)
- **Параметры:**
  - `ratingDay` (*path*, обязательный): [RatingDayId](#model-ratingdayid)
  - `since_version` (*query*, опциональный): `integer (int64)`
  - `limit` (*query*, опциональный): `integer (int32)`
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-getdailyratingmanifest"></a>
#### `getDailyRatingManifest` — `GET /v1/rating/days/{ratingDay}/manifest`

Единый манифест входных пакетов суточного расчёта после отсечки 02:00 (PPT-reconciliation-common-input).

- **Интерфейс:** `NightlyRatingReadApi` (`operationId: NightlyRatingReadApi_getDailyRatingManifest`)
- **Параметры:**
  - `ratingDay` (*path*, обязательный): [RatingDayId](#model-ratingdayid)
- **Ответы:**
  - `200`: [DailyRatingInputManifest](#model-dailyratinginputmanifest)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-getoperatordailymetrics"></a>
#### `getOperatorDailyMetrics` — `GET /v1/rating/days/{ratingDay}/operator-metrics/{operatorCode}`

Суточный пакет сводных показателей конкретного оператора за 24 месяца (NC-006#N2, PPT-reconciliation-previous-day-kept).

- **Интерфейс:** `NightlyRatingReadApi` (`operationId: NightlyRatingReadApi_getOperatorDailyMetrics`)
- **Параметры:**
  - `ratingDay` (*path*, обязательный): [RatingDayId](#model-ratingdayid)
  - `operatorCode` (*path*, обязательный): [OperatorCode](#model-operatorcode)
- **Ответы:**
  - `200`: [DailyOperatorMetricsPackage](#model-dailyoperatormetricspackage)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-getdailyratingreconciliation"></a>
#### `getDailyRatingReconciliation` — `GET /v1/rating/days/{ratingDay}/reconciliation`

Протокол сверки контрольных сумм рейтинга за сутки (NC-006#N5-N9, PPT-reconciliation-outcome-known).

- **Интерфейс:** `NightlyRatingReadApi` (`operationId: NightlyRatingReadApi_getDailyRatingReconciliation`)
- **Параметры:**
  - `ratingDay` (*path*, обязательный): [RatingDayId](#model-ratingdayid)
- **Ответы:**
  - `200`: [RatingReconciliationReport](#model-ratingreconciliationreport)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-getdailyratingtable"></a>
#### `getDailyRatingTable` — `GET /v1/rating/days/{ratingDay}/table`

Каноническая таблица результатов расчёта рейтинга за сутки (у оператора при сверке и на спецпортале для действующего итога; NC-006#N3-N7).

- **Интерфейс:** `NightlyRatingReadApi` (`operationId: NightlyRatingReadApi_getDailyRatingTable`)
- **Параметры:**
  - `ratingDay` (*path*, обязательный): [RatingDayId](#model-ratingdayid)
- **Ответы:**
  - `200`: [RatingResultTable](#model-ratingresulttable)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-getparticipantactiveratings"></a>
#### `getParticipantActiveRatings` — `GET /v1/rating/participants/{inn}`

Действующие рейтинговые показатели участника (или конкретного филиала по branch_key) по кодам КТРУ для отображения в ЛК любого оператора (NC-006#N12, Q-010).

- **Интерфейс:** `NightlyRatingReadApi` (`operationId: NightlyRatingReadApi_getParticipantActiveRatings`)
- **Параметры:**
  - `inn` (*path*, обязательный): `string`
  - `branch_key` (*query*, опциональный): `string`
- **Ответы:**
  - `200`: [ParticipantActiveRatingResponse](#model-participantactiveratingresponse)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

### Rating Commands

<a id="op-submitratingchecksum"></a>
#### `submitRatingChecksum` — `POST /v1/rating/days/{ratingDay}/commands/checksums`

Синхронно передать специальному порталу до 04:00 контрольную сумму SHA-256 и ссылку на рассчитанную таблицу рейтинга (NC-006#N4, Q-004, Q-011).

- **Интерфейс:** `SpecialPortalRatingCommandApi` (`operationId: SpecialPortalRatingCommandApi_submitRatingChecksum`)
- **Параметры:**
  - `ratingDay` (*path*, обязательный): [RatingDayId](#model-ratingdayid)
  - `Idempotency-Key` (*header*, обязательный): [IdempotencyKey](#model-idempotencykey)
- **Тело запроса (`application/json`):** [SubmitRatingChecksumCommand](#model-submitratingchecksumcommand)
- **Ответы:**
  - `200`: `object`
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `404`: [CommandError](#model-commanderror)
  - `409`: [CommandError](#model-commanderror)
  - `422`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

### Event Webhooks

<a id="op-receiveauctionevent"></a>
#### `receiveAuctionEvent` — `POST /v1/webhooks/auction-events`

Входящий HTTPS-вебхук событий аукциона; дедупликация, порядок и обнаружение пропусков выполняются по единому ключу потока (entity_type, entity_id) и state_version без Idempotency-Key (ADR-006, RFC-011, Q-020, SRC-025).

- **Интерфейс:** `OperatorEventWebhookApi` (`operationId: OperatorEventWebhookApi_receiveAuctionEvent`)
- **Тело запроса (`application/json`):** [AnyAuctionEvent](#model-anyauctionevent)
- **Ответы:**
  - `200`: [WebhookAck](#model-webhookack)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-receiveexecutionevent"></a>
#### `receiveExecutionEvent` — `POST /v1/webhooks/execution-events`

Входящий HTTPS-вебхук событий исполнения договоров; дедупликация и порядок — по единому ключу потока (entity_type, entity_id) и state_version без Idempotency-Key (ADR-006, RFC-009, RFC-011, Q-020, SRC-025).

- **Интерфейс:** `OperatorEventWebhookApi` (`operationId: OperatorEventWebhookApi_receiveExecutionEvent`)
- **Тело запроса (`application/json`):** [AnyContractExecutionEvent](#model-anycontractexecutionevent)
- **Ответы:**
  - `200`: [WebhookAck](#model-webhookack)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-receiveprequalificationevent"></a>
#### `receivePrequalificationEvent` — `POST /v1/webhooks/prequalification-events`

Входящий HTTPS-вебхук событий предотбора (Long list, комиссия, Short list); дедупликация и порядок — по единому ключу потока (entity_type, entity_id) и state_version без Idempotency-Key — не ломается при смене ведущего оператора Long list (ADR-006, RFC-008, RFC-011, Q-020, SRC-025).

- **Интерфейс:** `OperatorEventWebhookApi` (`operationId: OperatorEventWebhookApi_receivePrequalificationEvent`)
- **Тело запроса (`application/json`):** [AnyPrequalificationEvent](#model-anyprequalificationevent)
- **Ответы:**
  - `200`: [WebhookAck](#model-webhookack)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="op-receiveratingevent"></a>
#### `receiveRatingEvent` — `POST /v1/webhooks/rating-events`

Входящий HTTPS-вебхук ночного цикла рейтинга (02:00, манифест, сверка 06:00); дедупликация и порядок — по единому ключу потока (entity_type, entity_id) и state_version без Idempotency-Key, где пакеты 4 операторов имеют entity_id = <YYYY-MM-DD>:<operator> (ADR-006, RFC-009, RFC-011, Q-020, SRC-025).

- **Интерфейс:** `OperatorEventWebhookApi` (`operationId: OperatorEventWebhookApi_receiveRatingEvent`)
- **Тело запроса (`application/json`):** [AnyRatingEvent](#model-anyratingevent)
- **Ответы:**
  - `200`: [WebhookAck](#model-webhookack)
  - `400`: [CommandError](#model-commanderror)
  - `401`: [CommandError](#model-commanderror)
  - `403`: [CommandError](#model-commanderror)
  - `429`: [CommandError](#model-commanderror)

<a id="3-каталог-вебхук-событий"></a>
## 3. Каталог вебхук-событий

### [AnyAuctionEvent](#model-anyauctionevent)

Объединение всех межоператорских вебхук-событий специального аукциона.

| Модель | `type` | `entity_type` | `sender` | Описание |
|---|---|---|---|---|
| [AuctionAnnouncedEvent](#model-auctionannouncedevent) | `auction.announced` | `special_auction` | [OperatorCode](#model-operatorcode) | Событие: мастер опубликовал прошедшее модерацию объявление и разослал его всем операторам и на спецпортал. |
| [AuctionAnnouncementUpdatedEvent](#model-auctionannouncementupdatedevent) | `auction.announcement_updated` | `special_auction` | [OperatorCode](#model-operatorcode) | Событие: мастер внёс исправление в объявление новой подписанной записью со ссылкой replaces_operation_id. |
| [AuctionCollateralStatusReportedEvent](#model-auctioncollateralstatusreportedevent) | `auction.collateral_status_updated` | `special_auction` | [OperatorCode](#model-operatorcode) | Событие: зафиксировано изменение состояния задатка/доп. задатка без смены статуса аукциона. |
| [AuctionBiddingStartedEvent](#model-auctionbiddingstartedevent) | `auction.bidding_started` | `special_auction` | [OperatorCode](#model-operatorcode) | Событие: начался период торгов, открыт приём ставок SubmitBidCommand. |
| [AuctionBidAcceptedEvent](#model-auctionbidacceptedevent) | `auction.bid_accepted` | `special_auction` | [OperatorCode](#model-operatorcode) | Событие: мастер принял ценовое предложение и обновил текущую наименьшую цену аукциона. |
| [AuctionBiddingExtendedEvent](#model-auctionbiddingextendedevent) | `auction.bidding_extended` | `special_auction` | [OperatorCode](#model-operatorcode) | [ЗАГОТОВКА до Q-001/Q-019] Событие: мастер сдвинул effective_ends_at отдельным переходом (например при компенсации паузы) с собственным инкрементом state_version (Q-028). |
| [AuctionPausedEvent](#model-auctionpausedevent) | `auction.paused` | `special_auction` | [OperatorCode](#model-operatorcode) | Событие: торги временно приостановлены мастером с сохранением остатка таймера. |
| [AuctionResumedEvent](#model-auctionresumedevent) | `auction.resumed` | `special_auction` | [OperatorCode](#model-operatorcode) | Событие: торги возобновлены после паузы. |
| [AuctionClosingStartedEvent](#model-auctionclosingstartedevent) | `auction.closing_started` | `special_auction` | [OperatorCode](#model-operatorcode) | Событие: приём ставок завершён, мастер формирует итоговый результат. |
| [AuctionCompletedEvent](#model-auctioncompletedevent) | `auction.completed` | `special_auction` | [OperatorCode](#model-operatorcode) | Событие: аукцион состоялся (>= 2 участников), определён победитель, раскрыты участники и разослан итог всем операторам и на спецпортал. |
| [AuctionFailedEvent](#model-auctionfailedevent) | `auction.failed` | `special_auction` | [OperatorCode](#model-operatorcode) | Событие: аукцион признан несостоявшимся (< 2 участников подали ставки); задатки участников подлежат разблокировке. |
| [AuctionCancelledEvent](#model-auctioncancelledevent) | `auction.cancelled` | `special_auction` | [OperatorCode](#model-operatorcode) | Событие: аукцион отменён мастером, все заблокированные задатки подлежат разблокировке. |

### [AnyPrequalificationEvent](#model-anyprequalificationevent)

Объединение всех вебхук-событий контура предотбора (Long list, комиссия и Short list).

| Модель | `type` | `entity_type` | `sender` | Описание |
|---|---|---|---|---|
| [LongListRecordPublishedEvent](#model-longlistrecordpublishedevent) | `long_list.record_published` | `long_list_record` | [OperatorCode](#model-operatorcode) | Событие: ведущий оператор включил участника в Long list и разослал запись всем операторам и на спецпортал. |
| [LongListRecordUpdatedEvent](#model-longlistrecordupdatedevent) | `long_list.record_updated` | `long_list_record` | [OperatorCode](#model-operatorcode) | Событие: ведущий оператор обновил подтверждённые сведения, коды КТРУ или даты проверок записи Long list (при исправлении — со ссылкой replaces_operation_id). |
| [LongListStatusChangedEvent](#model-longliststatuschangedevent) | `long_list.status_changed` | `long_list_record` | [OperatorCode](#model-operatorcode) | Событие: ведущий оператор изменил статус участника или его квалификации по коду КТРУ (active / suspended / excluded). |
| [LongListIssueReportedEvent](#model-longlistissuereportedevent) | `long_list.issue_reported` | `long_list_record` | [OperatorCode](#model-operatorcode) | Событие: зафиксировано обоснованное сообщение другого оператора об ошибке в записи Long list (таймер ответа 3 р.д.). |
| [LongListIssueResolvedEvent](#model-longlistissueresolvedevent) | `long_list.issue_resolved` | `long_list_record` | [OperatorCode](#model-operatorcode) | Событие: ведущий оператор исправил запись Long list либо дал мотивированный ответ на сообщение об ошибке. |
| [LongListLeadingOperatorTransferredEvent](#model-longlistleadingoperatortransferredevent) | `long_list.leading_operator_transferred` | `long_list_record` | [OperatorCode](#model-operatorcode) | Событие: завершена смена ведущего оператора записи Long list с передачей полной истории операций. |
| [CommissionSessionOpenedEvent](#model-commissionsessionopenedevent) | `commission.session_opened` | `commission_session` | `"special_portal"` | Событие спецпортала: открыта сессия комиссии, запущены окна 3 р.д. для справок операторов и 5 р.д. для голосования. |
| [CommissionDecisionPublishedEvent](#model-commissiondecisionpublishedevent) | `commission.decision_published` | `commission_session` | `"special_portal"` | Событие спецпортала: решение комиссии подписано председателем и автоматически передано всем операторам для публикации. |
| [ShortListAdmissionUpdatedEvent](#model-shortlistadmissionupdatedevent) | `short_list.admission_updated` | `short_list_admission` | `"special_portal"` | Событие спецпортала: обновлён статус допуска участника в Short list (active / suspended / excluded) в разрезе участник × код КТРУ. |

### [AnyContractExecutionEvent](#model-anycontractexecutionevent)

Объединение всех вебхук-событий исполнения договоров.

| Модель | `type` | `entity_type` | `sender` | Описание |
|---|---|---|---|---|
| [ContractConcludedEvent](#model-contractconcludedevent) | `contract.concluded` | `contract_record` | [OperatorCode](#model-operatorcode) | Событие: зафиксирован заключённый договор с суммой в тийинах, кодом КТРУ и сроком исполнения. |
| [WinnerRefusedContractEvent](#model-winnerrefusedcontractevent) | `contract.winner_refused` | `contract_refusal` | [OperatorCode](#model-operatorcode) | Событие: победитель аукциона отказался от заключения договора. |
| [ContractStageCompletedEvent](#model-contractstagecompletedevent) | `contract.stage_completed` | `contract_record` | [OperatorCode](#model-operatorcode) | Событие: выполнен этап исполнения договора и подписан документ о приёмке. |
| [ContractTermExtendedEvent](#model-contracttermextendedevent) | `contract.term_extended` | `contract_record` | [OperatorCode](#model-operatorcode) | Событие: срок исполнения договора продлён по взаимному соглашению, вине заказчика или форс-мажору. |
| [ContractCompletedEvent](#model-contractcompletedevent) | `contract.completed` | `contract_record` | [OperatorCode](#model-operatorcode) | Событие: договор полностью исполнен; оператор победителя вправе разблокировать удерживаемый задаток. |
| [ContractTerminatedEvent](#model-contractterminatedevent) | `contract.terminated` | `contract_record` | [OperatorCode](#model-operatorcode) | Событие: договор расторгнут с фиксацией основания, стороны причины и подтверждающего документа. |
| [ContractDisputeMarkedEvent](#model-contractdisputemarkedevent) | `contract.dispute_marked` | `contract_record` | [OperatorCode](#model-operatorcode) | Событие: расторжение помечено новой записью (replaces_operation_id) как спорное и исключено из расчёта K3 до разрешения спора. |
| [ContractDisputeResolvedEvent](#model-contractdisputeresolvedevent) | `contract.dispute_resolved` | `contract_record` | [OperatorCode](#model-operatorcode) | Событие: спор по расторжению разрешён решением суда или Агентства новой подписанной записью (replaces_operation_id). |
| [ExecutionRecordErrorResolvedEvent](#model-executionrecorderrorresolvedevent) | `contract.execution_error_resolved` | `contract_record` | [OperatorCode](#model-operatorcode) | Событие: оператор договора ответил на обращение участника об ошибке либо внёс исправляющую запись. |

### [AnyRatingEvent](#model-anyratingevent)

Объединение всех вебхук-событий ночного расчёта и сверки рейтинга.

| Модель | `type` | `entity_type` | `sender` | Описание |
|---|---|---|---|---|
| [DailyOperatorMetricsPublishedEvent](#model-dailyoperatormetricspublishedevent) | `rating.daily_metrics_published` | `rating_daily_metrics` | [OperatorCode](#model-operatorcode) | Событие оператора (до 02:00): опубликован пакет явных сводных счётчиков за последние 24 месяца; entity_id имеет формат <YYYY-MM-DD>:<operator> для единого ключа потока (entity_type, entity_id) без участия sender (SRC-025). |
| [DailyRatingInputManifestLockedEvent](#model-dailyratinginputmanifestlockedevent) | `rating.input_manifest_locked` | `rating_day` | `"special_portal"` | Событие спецпортала (после 02:00): зафиксирован единый список 4 входных пакетов для всех операторов (свежие и fallback за вчера). |
| [RatingReconciliationCompletedEvent](#model-ratingreconciliationcompletedevent) | `rating.reconciliation_completed` | `rating_day` | `"special_portal"` | Событие спецпортала (к 06:00): опубликован итог сверки контрольных сумм (4/4, большинство 3/4 или результаты предыдущего дня). |

<a id="4-перечисления-статусы-коды-отказов-и-роли"></a>
## 4. Перечисления — статусы, коды отказов и роли

| Тип | Значения | Описание |
|---|---|---|
| [Article36Ground](#model-article36ground) | `tax_debt`, `bankruptcy`, `dishonest_executor_registry`, `unfulfilled_court_decisions` | Общеорганизационные основания проверки по ст. 36 ЗРУ-684 (NC-004#N5, Q-030). |
| [AuctionCommandType](#model-auctioncommandtype) | `auction.report_collateral_status`, `auction.submit_bid`, `auction.release_collateral_lock` | Типы межоператорских команд, направляемых оператором участника мастеру аукциона. |
| [AuctionEventType](#model-auctioneventtype) | `auction.announced`, `auction.announcement_updated`, `auction.collateral_status_updated`, `auction.bidding_started`, `auction.bid_accepted`, `auction.bidding_extended`, `auction.paused`, `auction.resumed`, `auction.closing_started`, `auction.completed`, `auction.failed`, `auction.cancelled` | Полный перечень типов межоператорских событий специального аукциона. |
| [AuctionFailureReason](#model-auctionfailurereason) | `no_bids`, `fewer_than_two_bidders` | Основание признания специального аукциона несостоявшимся (NC-009#N2). |
| [AuctionStatus](#model-auctionstatus) | `announced`, `bidding`, `paused`, `closing`, `completed`, `failed`, `cancelled` | Межоператорский статус жизненного цикла специального аукциона (RFC-007). |
| [BidRejectionCode](#model-bidrejectioncode) | `auction_not_in_bidding`, `bidding_window_expired`, `bidder_not_in_shortlist`, `price_not_lower_than_current`, `step_violation`, `equal_price_not_allowed`, `duplicate_consecutive_leader_bid`, `insufficient_collateral`, `insufficient_additional_collateral`, `stale_expected_price`, `invalid_participant_signature` | Типизированные коды доменного отказа при попытке подачи ставки SubmitBidCommand (возвращаются с HTTP 200 OK в SubmitBidResult { accepted: false }; ошибки подписи оператора и прав доступа возвращаются на HTTP-уровне 401/403; NC-009#N5, NC-010#N12, Q-001, Q-002, SRC-025). |
| [CollateralReleaseAction](#model-collateralreleaseaction) | `release`, `hold_until_contract_end` | Требуемое действие оператора участника над заблокированным задатком по итогам завершения аукциона (NC-010#N8, NC-010#N9). |
| [CollateralStatus](#model-collateralstatus) | `required`, `locked`, `additional_locked`, `released`, `forfeited` | Состояние обеспечения (задатка 3 %, сбора 0,5 % и доп. задатка) в межоператорском обмене (NC-010#N5-N10, Q-002). |
| [CommissionAgendaAction](#model-commissionagendaaction) | `inclusion`, `exclusion`, `semiannual_review` | Предмет рассмотрения пункта повестки комиссии по паре участник × код КТРУ (NC-007#N3, NC-007#N17). |
| [CommissionDecisionOutcome](#model-commissiondecisionoutcome) | `included_by_vote`, `included_auto_no_decision_60_plus`, `deferred_no_decision_40_59`, `inclusion_rejected`, `excluded_by_vote`, `retained_on_review` | Итоговый исход рассмотрения пункта повестки комиссией или правилом истечения срока (NC-007#N25-N27). |
| [CommissionOperatorNoteKind](#model-commissionoperatornotekind) | `leading_operator_brief`, `additional_conclusion` | Вид справки или заключения, передаваемого оператором в кабинет комиссии (NC-007#N18, NC-007#N19). |
| [CommissionSessionKind](#model-commissionsessionkind) | `monthly`, `semiannual_review` | Вид сессии голосования комиссии на специальном информационном портале (NC-007#N3, NC-007#N16). |
| [CommissionSessionStatus](#model-commissionsessionstatus) | `open_for_notes`, `voting`, `finalized` | Внешний статус сессии комиссии на специальном портале с точки зрения операторов (NC-007#N19, NC-007#N20, NC-007#N28). |
| [ContractExecutionCommandType](#model-contractexecutioncommandtype) | `contract.submit_termination_explanation`, `contract.report_execution_error` | Типы внешних команд по сведениям об исполнении договора (RFC-009, Q-016). |
| [ContractExecutionEventType](#model-contractexecutioneventtype) | `contract.concluded`, `contract.winner_refused`, `contract.stage_completed`, `contract.term_extended`, `contract.completed`, `contract.terminated`, `contract.dispute_marked`, `contract.dispute_resolved`, `contract.execution_error_resolved` | Перечень типов вебхук-событий исполнения договоров (NC-011#N5-N15, RFC-009). |
| [ContractExecutionStatus](#model-contractexecutionstatus) | `concluded`, `completed`, `terminated` | Статус договора в межоператорском обмене сведениями об исполнении (NC-011#N5-N10, RFC-009). |
| [ContractExtensionReason](#model-contractextensionreason) | `mutual_agreement`, `customer_fault`, `force_majeure` | Основание продления срока исполнения договора, не считающееся отрицательным показателем участника (NC-011#N8, NC-005#N18). |
| [ContractTerminationParty](#model-contractterminationparty) | `participant`, `customer`, `force_majeure`, `mutual_agreement` | Сторона или обстоятельство, ставшие причиной расторжения договора (NC-011#N10, NC-005#N18, NC-005#N19). |
| [CurrencyCode](#model-currencycode) | `UZS` | Валюта специального аукциона. |
| [DisputeResolutionAuthority](#model-disputeresolutionauthority) | `court`, `agency` | Орган, разрешивший спор о причине расторжения договора (NC-011#N14). |
| [ExchangeActorCode](#model-exchangeactorcode) | `uzex`, `ebirja`, `hayotbirja`, `cooperation`, `special_portal` | Участник сетевого обмена: четыре оператора площадок и специальный информационный портал (doc/participants.md, Q-006). |
| [ExecutionErrorAppealStatus](#model-executionerrorappealstatus) | `corrected`, `rejected_with_explanation` | Результат рассмотрения оператором обращения участника об ошибке в сведениях исполнения договора за 5 р.д. (NC-006#N13, NC-006#N14). |
| [LongListCommandType](#model-longlistcommandtype) | `long_list.report_issue`, `long_list.request_leading_transfer` | Типы внешних межоператорских команд к ведущему оператору записи Long list (RFC-008). |
| [LongListIssueStatus](#model-longlistissuestatus) | `open`, `corrected`, `rejected_with_explanation` | Состояние рассмотрения сообщения другого оператора о неверных сведениях в записи Long list (NC-004#N13, NC-004#N14). |
| [LongListStatus](#model-longliststatus) | `active`, `suspended`, `excluded` | Трёхзначный статус в Long list, применяемый на уровне участника целиком и по каждому коду КТРУ (NC-004#N10, SRC-018, Q-018). |
| [OperatorCode](#model-operatorcode) | `uzex`, `ebirja`, `hayotbirja`, `cooperation` | Навигационный код оператора площадки; финальные коды протокола согласуются всеми участниками (doc/participants.md). |
| [OvertimeReason](#model-overtimereason) | `anti_sniping_overtime`, `pause_compensation` | Причина сдвига эффективного времени окончания торгов effective_ends_at. |
| [PauseReason](#model-pausereason) | `non_working_hours`, `administrative_freeze` | Причина перевода идущего аукциона в статус paused. |
| [PortalPrequalificationCommandType](#model-portalprequalificationcommandtype) | `commission.submit_operator_note`, `short_list.submit_appeal` | Типы команд, направляемых операторами на специальный информационный портал (RFC-008, Q-006). |
| [PrequalificationEventType](#model-prequalificationeventtype) | `long_list.record_published`, `long_list.record_updated`, `long_list.status_changed`, `long_list.issue_reported`, `long_list.issue_resolved`, `long_list.leading_operator_transferred`, `commission.session_opened`, `commission.decision_published`, `short_list.admission_updated` | Полный перечень типов вебхук-событий контура предотбора: Long list, комиссия и Short list (RFC-008). |
| [RatingDayStatus](#model-ratingdaystatus) | `collecting_metrics`, `calculating_scores`, `reconciling_checksums`, `published` | Статус суточного цикла расчёта и сверки рейтинга (02:00 -> 04:00 -> 05:00 -> 06:00; NC-006#N2-N6). |
| [RatingEventType](#model-ratingeventtype) | `rating.daily_metrics_published`, `rating.input_manifest_locked`, `rating.reconciliation_completed` | Перечень типов вебхук-событий ежесуточного расчёта и сверки рейтинга (NC-006#N2-N10, RFC-009). |
| [RatingMetricsSourceKind](#model-ratingmetricssourcekind) | `fresh_today`, `previous_day_fallback` | Источник пакета сводных показателей оператора в манифесте суточного расчёта после отсечки 02:00 (NC-006#N2, NC-006#N10, PPT-reconciliation-common-input). |
| [RatingReconciliationOutcome](#model-ratingreconciliationoutcome) | `confirmed_unanimous`, `provisional_majority`, `fallback_previous_day` | Исход сверки контрольных сумм таблиц рейтинга специальным порталом до 05:00 (NC-006#N5-N9, PPT-reconciliation-outcome-known). |
| [RatingScoreBand](#model-ratingscoreband) | `score_60_plus`, `score_40_59`, `below_40` | Диапазон подтверждённого рейтингового балла для правил автоисхода комиссии (NC-005#N15, NC-007#N26, NC-007#N27). |
| [ShortListDecisionBasis](#model-shortlistdecisionbasis) | `commission_vote`, `auto_no_decision_60_plus`, `commission_exclusion`, `long_list_status_sync`, `appeal_resolution` | Основание установления текущего статуса записи ShortListAdmission (RFC-008). |
| [ShortListStatus](#model-shortliststatus) | `active`, `suspended`, `excluded` | Статус записи допуска участника в Short list по коду КТРУ (NC-007#N1, NC-007#N4, PPT-short-list-admission-check). |
| [WorkOrServiceKind](#model-workorservicekind) | `work`, `service` | Вид предмета закупки специального аукциона: работы или услуги из перечня 83 видов (NC-001#N8). |

<a id="5-все-модели-данных"></a>
## 5. Все модели данных

<a id="model-anyauctioncommand"></a>
### `AnyAuctionCommand`

Объединение всех межоператорских команд, принимаемых мастером аукциона от других площадок.

**Объединение:** [ReportCollateralStatusCommand](#model-reportcollateralstatuscommand) · [SubmitBidCommand](#model-submitbidcommand) · [ReleaseCollateralLockCommand](#model-releasecollaterallockcommand)

<a id="model-anyauctionevent"></a>
### `AnyAuctionEvent`

Объединение всех межоператорских вебхук-событий специального аукциона.

**Объединение:** [AuctionAnnouncedEvent](#model-auctionannouncedevent) · [AuctionAnnouncementUpdatedEvent](#model-auctionannouncementupdatedevent) · [AuctionCollateralStatusReportedEvent](#model-auctioncollateralstatusreportedevent) · [AuctionBiddingStartedEvent](#model-auctionbiddingstartedevent) · [AuctionBidAcceptedEvent](#model-auctionbidacceptedevent) · [AuctionBiddingExtendedEvent](#model-auctionbiddingextendedevent) · [AuctionPausedEvent](#model-auctionpausedevent) · [AuctionResumedEvent](#model-auctionresumedevent) · [AuctionClosingStartedEvent](#model-auctionclosingstartedevent) · [AuctionCompletedEvent](#model-auctioncompletedevent) · [AuctionFailedEvent](#model-auctionfailedevent) · [AuctionCancelledEvent](#model-auctioncancelledevent)

<a id="model-anycontractexecutioncommand"></a>
### `AnyContractExecutionCommand`

Объединение внешних межоператорских команд по сведениям об исполнении договоров.

**Объединение:** [SubmitTerminationExplanationCommand](#model-submitterminationexplanationcommand) · [ReportExecutionRecordErrorCommand](#model-reportexecutionrecorderrorcommand)

<a id="model-anycontractexecutionevent"></a>
### `AnyContractExecutionEvent`

Объединение всех вебхук-событий исполнения договоров.

**Объединение:** [ContractConcludedEvent](#model-contractconcludedevent) · [WinnerRefusedContractEvent](#model-winnerrefusedcontractevent) · [ContractStageCompletedEvent](#model-contractstagecompletedevent) · [ContractTermExtendedEvent](#model-contracttermextendedevent) · [ContractCompletedEvent](#model-contractcompletedevent) · [ContractTerminatedEvent](#model-contractterminatedevent) · [ContractDisputeMarkedEvent](#model-contractdisputemarkedevent) · [ContractDisputeResolvedEvent](#model-contractdisputeresolvedevent) · [ExecutionRecordErrorResolvedEvent](#model-executionrecorderrorresolvedevent)

<a id="model-anylonglistcommand"></a>
### `AnyLongListCommand`

Объединение внешних межоператорских команд к ведущему оператору записи Long list.

**Объединение:** [ReportLongListIssueCommand](#model-reportlonglistissuecommand) · [RequestLeadingOperatorTransferCommand](#model-requestleadingoperatortransfercommand)

<a id="model-anyportalprequalificationcommand"></a>
### `AnyPortalPrequalificationCommand`

Объединение команд, направляемых операторами на специальный информационный портал в контуре предотбора.

**Объединение:** [SubmitCommissionOperatorNoteCommand](#model-submitcommissionoperatornotecommand) · [SubmitShortListAppealCommand](#model-submitshortlistappealcommand)

<a id="model-anyprequalificationevent"></a>
### `AnyPrequalificationEvent`

Объединение всех вебхук-событий контура предотбора (Long list, комиссия и Short list).

**Объединение:** [LongListRecordPublishedEvent](#model-longlistrecordpublishedevent) · [LongListRecordUpdatedEvent](#model-longlistrecordupdatedevent) · [LongListStatusChangedEvent](#model-longliststatuschangedevent) · [LongListIssueReportedEvent](#model-longlistissuereportedevent) · [LongListIssueResolvedEvent](#model-longlistissueresolvedevent) · [LongListLeadingOperatorTransferredEvent](#model-longlistleadingoperatortransferredevent) · [CommissionSessionOpenedEvent](#model-commissionsessionopenedevent) · [CommissionDecisionPublishedEvent](#model-commissiondecisionpublishedevent) · [ShortListAdmissionUpdatedEvent](#model-shortlistadmissionupdatedevent)

<a id="model-anyratingevent"></a>
### `AnyRatingEvent`

Объединение всех вебхук-событий ночного расчёта и сверки рейтинга.

**Объединение:** [DailyOperatorMetricsPublishedEvent](#model-dailyoperatormetricspublishedevent) · [DailyRatingInputManifestLockedEvent](#model-dailyratinginputmanifestlockedevent) · [RatingReconciliationCompletedEvent](#model-ratingreconciliationcompletedevent)

<a id="model-article36checksummary"></a>
### `Article36CheckSummary`

Результат ежедневной проверки участника по основаниям ст. 36 ЗРУ-684 (NC-004#N5, NC-004#N12).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `passed` | `boolean` | да | — |
| `checked_at` | `string (date-time)` | да | — |
| `failed_grounds` | Array\<[Article36Ground](#model-article36ground)\> | да | — |
| `summary_message` | `string` | нет | Краткое текстовое пояснение от внешнего источника (например при сводном отказе без раскрытия сумм задолженности). |

<a id="model-article36ground"></a>
### `Article36Ground`

Общеорганизационные основания проверки по ст. 36 ЗРУ-684 (NC-004#N5, Q-030).

**Перечисление (`string`):** `"tax_debt"` · `"bankruptcy"` · `"dishonest_executor_registry"` · `"unfulfilled_court_decisions"`

<a id="model-auctionannouncedevent"></a>
### `AuctionAnnouncedEvent`

Событие: мастер опубликовал прошедшее модерацию объявление и разослал его всем операторам и на спецпортал.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"auction.announced"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [AuctionAnnouncedPayload](#model-auctionannouncedpayload) | да | — |

<a id="model-auctionannouncedpayload"></a>
### `AuctionAnnouncedPayload`

Полезная нагрузка события публикации объявления и объявления мастерства (-> announced; NC-008#N7, ADR-007).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction` | [SpecialAuction](#model-specialauction) | да | — |

<a id="model-auctionannouncementupdatedevent"></a>
### `AuctionAnnouncementUpdatedEvent`

Событие: мастер внёс исправление в объявление новой подписанной записью со ссылкой replaces_operation_id.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"auction.announcement_updated"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [AuctionAnnouncementUpdatedPayload](#model-auctionannouncementupdatedpayload) | да | — |

<a id="model-auctionannouncementupdatedpayload"></a>
### `AuctionAnnouncementUpdatedPayload`

Полезная нагрузка события исправления размещённого объявления новой записью (announced -> announced; PPT-exchange-correction-link, Q-014).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `justification` | `string` | да | — |
| `auction` | [SpecialAuction](#model-specialauction) | да | — |

<a id="model-auctionbidacceptedevent"></a>
### `AuctionBidAcceptedEvent`

Событие: мастер принял ценовое предложение и обновил текущую наименьшую цену аукциона.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"auction.bid_accepted"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [AuctionBidAcceptedPayload](#model-auctionbidacceptedpayload) | да | — |

<a id="model-auctionbidacceptedpayload"></a>
### `AuctionBidAcceptedPayload`

Полезная нагрузка события принятия новой ставки мастером (bidding -> bidding; PPT-bidding-current-price-shared, NC-009#N14).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `status` | `"bidding"` | да | — |
| `bid` | [PublicBidEntry](#model-publicbidentry) | да | Принятая ставка с порядковым номером и обезличенным токеном участия (без раскрытия ИНН до completed). |
| `current_lowest_price` | [PriceMoney](#model-pricemoney) | да | — |
| `unique_bidders_count` | `integer (int32)` | да | (>= 1) |
| `accepted_bids_count` | `integer (int32)` | да | (>= 1) |
| `effective_ends_at` | `string (date-time)` | да | — |
| `extended_from_ends_at` | `string (date-time)` | нет | Если принятие этой ставки вызвало переторжку, здесь фиксируется прежний effective_ends_at (1 команда = 1 событие без конфликта state_version; Q-001, Q-020). |

<a id="model-auctionbidlistresponse"></a>
### `AuctionBidListResponse`

Лента принятых ставок по аукциону.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `state_version` | `integer (int64)` | да | — |
| `status` | [AuctionStatus](#model-auctionstatus) | да | — |
| `items` | Array\<[PublicBidEntry](#model-publicbidentry)\> | да | — |

<a id="model-auctionbiddingextendedevent"></a>
### `AuctionBiddingExtendedEvent`

[ЗАГОТОВКА до Q-001/Q-019] Событие: мастер сдвинул effective_ends_at отдельным переходом (например при компенсации паузы) с собственным инкрементом state_version (Q-028).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"auction.bidding_extended"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [AuctionBiddingExtendedPayload](#model-auctionbiddingextendedpayload) | да | — |

<a id="model-auctionbiddingextendedpayload"></a>
### `AuctionBiddingExtendedPayload`

Полезная нагрузка события продления времени окончания торгов (bidding -> bidding; Q-001, Q-019).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `status` | `"bidding"` | да | — |
| `trigger_bid_id` | `string` | нет | — |
| `previous_ends_at` | `string (date-time)` | да | — |
| `new_effective_ends_at` | `string (date-time)` | да | — |
| `reason` | [OvertimeReason](#model-overtimereason) | да | — |

<a id="model-auctionbiddingstartedevent"></a>
### `AuctionBiddingStartedEvent`

Событие: начался период торгов, открыт приём ставок SubmitBidCommand.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"auction.bidding_started"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [AuctionBiddingStartedPayload](#model-auctionbiddingstartedpayload) | да | — |

<a id="model-auctionbiddingstartedpayload"></a>
### `AuctionBiddingStartedPayload`

Полезная нагрузка события открытия приёма ценовых предложений (announced -> bidding).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `status` | `"bidding"` | да | — |
| `bidding_starts_at` | `string (date-time)` | да | — |
| `scheduled_ends_at` | `string (date-time)` | да | — |
| `effective_ends_at` | `string (date-time)` | да | — |
| `start_price` | [PriceMoney](#model-pricemoney) | да | — |

<a id="model-auctioncancellationinfo"></a>
### `AuctionCancellationInfo`

Информация об отмене аукциона до подведения итогов (Q-014).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `cancelled_at` | `string (date-time)` | да | — |
| `reason_code` | `string` | да | — |
| `reason_text` | `string` | да | — |
| `authority_document` | [DocumentRef](#model-documentref) | нет | — |

<a id="model-auctioncancelledevent"></a>
### `AuctionCancelledEvent`

Событие: аукцион отменён мастером, все заблокированные задатки подлежат разблокировке.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"auction.cancelled"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [AuctionCancelledPayload](#model-auctioncancelledpayload) | да | — |

<a id="model-auctioncancelledpayload"></a>
### `AuctionCancelledPayload`

Полезная нагрузка события отмены аукциона до подведения итогов (announced | bidding | paused -> cancelled; Q-014).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `status` | `"cancelled"` | да | — |
| `cancellation` | [AuctionCancellationInfo](#model-auctioncancellationinfo) | да | — |

<a id="model-auctionclosingstartedevent"></a>
### `AuctionClosingStartedEvent`

Событие: приём ставок завершён, мастер формирует итоговый результат.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"auction.closing_started"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [AuctionClosingStartedPayload](#model-auctionclosingstartedpayload) | да | — |

<a id="model-auctionclosingstartedpayload"></a>
### `AuctionClosingStartedPayload`

Полезная нагрузка события закрытия окна приёма ставок и начала подведения итогов (bidding -> closing).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `status` | `"closing"` | да | — |
| `closed_for_bids_at` | `string (date-time)` | да | — |
| `unique_bidders_count` | `integer (int32)` | да | (>= 0) |
| `accepted_bids_count` | `integer (int32)` | да | (>= 0) |

<a id="model-auctioncollateralstatusreportedevent"></a>
### `AuctionCollateralStatusReportedEvent`

Событие: зафиксировано изменение состояния задатка/доп. задатка без смены статуса аукциона.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"auction.collateral_status_updated"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [AuctionCollateralStatusUpdatedPayload](#model-auctioncollateralstatusupdatedpayload) | да | — |

<a id="model-auctioncollateralstatusupdatedpayload"></a>
### `AuctionCollateralStatusUpdatedPayload`

Полезная нагрузка события обновления статуса задатка и доп. задатка стороны (NC-010#N10, Q-002).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `party_role` | `"customer"` \| `"participant"` | да | — |
| `party_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `collateral_lock_ref` | `string` | да | — |
| `collateral_status` | [CollateralStatus](#model-collateralstatus) | да | — |
| `covered_min_bid_price` | [Money](#model-money) | нет | — |
| `updated_at` | `string (date-time)` | да | — |

<a id="model-auctioncommandtype"></a>
### `AuctionCommandType`

Типы межоператорских команд, направляемых оператором участника мастеру аукциона.

**Перечисление (`string`):** `"auction.report_collateral_status"` · `"auction.submit_bid"` · `"auction.release_collateral_lock"`

<a id="model-auctioncompletedevent"></a>
### `AuctionCompletedEvent`

Событие: аукцион состоялся (>= 2 участников), определён победитель, раскрыты участники и разослан итог всем операторам и на спецпортал.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"auction.completed"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [AuctionCompletedPayload](#model-auctioncompletedpayload) | да | — |

<a id="model-auctioncompletedpayload"></a>
### `AuctionCompletedPayload`

Полезная нагрузка события успешного завершения состоявшегося аукциона (closing -> completed; NC-009#N8-N10).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `status` | `"completed"` | да | — |
| `result` | [AuctionResult](#model-auctionresult) | да | — |

<a id="model-auctioneventtype"></a>
### `AuctionEventType`

Полный перечень типов межоператорских событий специального аукциона.

**Перечисление (`string`):** `"auction.announced"` · `"auction.announcement_updated"` · `"auction.collateral_status_updated"` · `"auction.bidding_started"` · `"auction.bid_accepted"` · `"auction.bidding_extended"` · `"auction.paused"` · `"auction.resumed"` · `"auction.closing_started"` · `"auction.completed"` · `"auction.failed"` · `"auction.cancelled"`

<a id="model-auctionfailedevent"></a>
### `AuctionFailedEvent`

Событие: аукцион признан несостоявшимся (< 2 участников подали ставки); задатки участников подлежат разблокировке.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"auction.failed"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [AuctionFailedPayload](#model-auctionfailedpayload) | да | — |

<a id="model-auctionfailedpayload"></a>
### `AuctionFailedPayload`

Полезная нагрузка события признания аукциона несостоявшимся (closing -> failed; NC-009#N2).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `status` | `"failed"` | да | — |
| `result` | [AuctionResult](#model-auctionresult) | да | — |

<a id="model-auctionfailurereason"></a>
### `AuctionFailureReason`

Основание признания специального аукциона несостоявшимся (NC-009#N2).

**Перечисление (`string`):** `"no_bids"` · `"fewer_than_two_bidders"`

<a id="model-auctionfinancialterms"></a>
### `AuctionFinancialTerms`

Финансовые условия аукциона: стартовая цена, нормативы сбора и задатка, порог антидемпинга (NC-010#N1, N5-N7, N11).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `currency` | [CurrencyCode](#model-currencycode) | да | (default: `"UZS"`) |
| `start_price` | [PriceMoney](#model-pricemoney) | да | — |
| `operator_fee_percent` | `number (decimal)` | да | (default: `0.5`) |
| `base_collateral_percent` | `number (decimal)` | да | (default: `3`) |
| `anti_dumping_discount_percent` | `number (decimal)` | да | (default: `20`) |
| `anti_dumping_trigger_price` | [Money](#model-money) | да | Пороговая сумма (80 % от start_price.with_nds), при достижении или снижении ниже которой требуется дополнительный задаток (NC-010#N7, Q-027). |
| `min_step_amount` | [Money](#model-money) | нет | [ЗАГОТОВКА до Q-001] Опциональный минимальный шаг снижения цены, если он будет установлен регламентом (NC-009#N11, Q-001, Q-028). |

<a id="model-auctionid"></a>
### `AuctionId`

Глобальный идентификатор аукциона между площадками, предварительный формат <master>:<local_id> (Q-007).

**Тип:** `string` (minLength: `3`)

<a id="model-auctionitem"></a>
### `AuctionItem`

Позиция предмета закупки в составе объявления специального аукциона (NC-008#N5).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `item_id` | `integer (int32)` | да | (>= 1) |
| `work_service_kind` | [WorkOrServiceKind](#model-workorservicekind) | да | — |
| `ktru_code` | [KtruCode](#model-ktrucode) | да | — |
| `title` | `string` | да | — |
| `specification` | `string` | да | — |
| `unit_code` | `string` | да | — |
| `quantity` | `number (decimal)` | да | — |
| `unit_start_price` | [PriceMoney](#model-pricemoney) | да | — |
| `line_start_total` | [PriceMoney](#model-pricemoney) | да | — |
| `execution_place` | `string` | да | — |
| `execution_term` | `string` | да | — |
| `current_unit_price` | [PriceMoney](#model-pricemoney) | нет | — |

<a id="model-auctionpausedevent"></a>
### `AuctionPausedEvent`

Событие: торги временно приостановлены мастером с сохранением остатка таймера.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"auction.paused"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [AuctionPausedPayload](#model-auctionpausedpayload) | да | — |

<a id="model-auctionpausedpayload"></a>
### `AuctionPausedPayload`

Полезная нагрузка события постановки торгов на паузу (bidding -> paused).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `status` | `"paused"` | да | — |
| `paused_at` | `string (date-time)` | да | — |
| `remaining_seconds` | `integer (int32)` | да | (>= 0) |
| `reason` | [PauseReason](#model-pausereason) | да | — |
| `comment` | `string` | нет | — |

<a id="model-auctionresult"></a>
### `AuctionResult`

Итоговый результат завершённого или несостоявшегося аукциона (NC-009#N2, NC-009#N8-N10).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `outcome` | `"completed"` \| `"failed"` | да | — |
| `decided_at` | `string (date-time)` | да | — |
| `unique_bidders_count` | `integer (int32)` | да | (>= 0) |
| `accepted_bids_count` | `integer (int32)` | да | (>= 0) |
| `winner` | [OrganizationRef](#model-organizationref) | нет | — |
| `winner_operator` | [OperatorCode](#model-operatorcode) | нет | — |
| `winning_bid_id` | `string` | нет | — |
| `final_price` | [PriceMoney](#model-pricemoney) | нет | — |
| `runner_up` | [OrganizationRef](#model-organizationref) | нет | — |
| `runner_up_operator` | [OperatorCode](#model-operatorcode) | нет | — |
| `failure_reason` | [AuctionFailureReason](#model-auctionfailurereason) | нет | — |
| `participant_outcomes` | Array\<[ParticipantOutcome](#model-participantoutcome)\> | да | — |
| `draft_contract_id` | `string` | нет | — |

<a id="model-auctionresumedevent"></a>
### `AuctionResumedEvent`

Событие: торги возобновлены после паузы.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"auction.resumed"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [AuctionResumedPayload](#model-auctionresumedpayload) | да | — |

<a id="model-auctionresumedpayload"></a>
### `AuctionResumedPayload`

Полезная нагрузка события возобновления торгов после паузы (paused -> bidding).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `status` | `"bidding"` | да | — |
| `resumed_at` | `string (date-time)` | да | — |
| `new_effective_ends_at` | `string (date-time)` | да | — |

<a id="model-auctionschedule"></a>
### `AuctionSchedule`

Расписание и таймеры проведения специального аукциона (NC-008#N5, NC-008#N6, Q-019).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `announced_at` | `string (date-time)` | да | — |
| `bidding_period_start_date` | `string (date)` | да | Первый день периода проведения аукциона из объявления (NC-008#N5). |
| `bidding_period_end_date` | `string (date)` | да | Последний день периода проведения аукциона из объявления (NC-008#N5). |
| `bidding_starts_at` | `string (date-time)` | да | — |
| `scheduled_ends_at` | `string (date-time)` | да | — |
| `effective_ends_at` | `string (date-time)` | да | Фактический момент окончания приёма ставок с учётом продлений и пауз. |
| `paused_remaining_seconds` | `integer (int32)` | нет | Зафиксированный остаток таймера в секундах, когда аукцион находится в статусе paused. (>= 0) |
| `closed_at` | `string (date-time)` | нет | — |

<a id="model-auctionstatus"></a>
### `AuctionStatus`

Межоператорский статус жизненного цикла специального аукциона (RFC-007).

**Перечисление (`string`):** `"announced"` · `"bidding"` · `"paused"` · `"closing"` · `"completed"` · `"failed"` · `"cancelled"`

<a id="model-auctionstatusdescriptor"></a>
### `AuctionStatusDescriptor`

Формальное описание правил конкретного статуса AuctionStatus: допустимые команды, переходы и видимость участников.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `status` | [AuctionStatus](#model-auctionstatus) | да | — |
| `is_terminal` | `boolean` | да | — |
| `accepts_bids` | `boolean` | да | — |
| `accepts_collateral_updates` | `boolean` | да | — |
| `discloses_bidders` | `boolean` | да | Раскрываются ли наименования и ИНН участников ставок в ответах чтения и событиях (NC-009#N14). |
| `allowed_commands` | Array\<[AuctionCommandType](#model-auctioncommandtype)\> | да | — |
| `allowed_next_statuses` | Array\<[AuctionStatus](#model-auctionstatus)\> | да | — |

<a id="model-biditemprice"></a>
### `BidItemPrice`

Разбивка предложенной цены участника по отдельной позиции объявления.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `item_id` | `integer (int32)` | да | (>= 1) |
| `unit_price` | [PriceMoney](#model-pricemoney) | да | — |
| `line_total` | [PriceMoney](#model-pricemoney) | да | — |

<a id="model-bidrejectioncode"></a>
### `BidRejectionCode`

Типизированные коды доменного отказа при попытке подачи ставки SubmitBidCommand (возвращаются с HTTP 200 OK в SubmitBidResult { accepted: false }; ошибки подписи оператора и прав доступа возвращаются на HTTP-уровне 401/403; NC-009#N5, NC-010#N12, Q-001, Q-002, SRC-025).

**Перечисление (`string`):** `"auction_not_in_bidding"` · `"bidding_window_expired"` · `"bidder_not_in_shortlist"` · `"price_not_lower_than_current"` · `"step_violation"` · `"equal_price_not_allowed"` · `"duplicate_consecutive_leader_bid"` · `"insufficient_collateral"` · `"insufficient_additional_collateral"` · `"stale_expected_price"` · `"invalid_participant_signature"`

<a id="model-canonicalparticipantkey"></a>
### `CanonicalParticipantKey`

Канонический ключ участника в расчёте рейтинга и проверке уникальности на торгах (Q-010, Q-011, SRC-025): пара (inn, branch_key), где branch_key == "" для головной организации. Не содержит локальных полей площадки-отправителя.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `inn` | `string` | да | ИНН / STIR организации. |
| `branch_key` | `string` | да | Канонический ключ филиала в межоператорском обмене (пустая строка "" для головной организации). По решению проекта два филиала с одним ИНН считаются разными участниками (Q-010, SRC-025). |

<a id="model-collateralreleaseaction"></a>
### `CollateralReleaseAction`

Требуемое действие оператора участника над заблокированным задатком по итогам завершения аукциона (NC-010#N8, NC-010#N9).

**Перечисление (`string`):** `"release"` · `"hold_until_contract_end"`

<a id="model-collateralstatus"></a>
### `CollateralStatus`

Состояние обеспечения (задатка 3 %, сбора 0,5 % и доп. задатка) в межоператорском обмене (NC-010#N5-N10, Q-002).

**Перечисление (`string`):** `"required"` · `"locked"` · `"additional_locked"` · `"released"` · `"forfeited"`

<a id="model-commanderror"></a>
### `CommandError`

Структурированная ошибка HTTP-уровня (400/401/403/404/409/422/429/5xx). Ожидаемые доменные исходы команд с явным флагом (accepted: false, released: false, received_before_deadline: false) возвращаются с HTTP 200 OK в CommandResponse<TResult>, а не через CommandError (RFC-011, SRC-025).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `code` | `string` | да | — |
| `message` | `string` | да | — |
| `details` | Record\<string, `unknown`\> | нет | — |

<a id="model-commissionagendaaction"></a>
### `CommissionAgendaAction`

Предмет рассмотрения пункта повестки комиссии по паре участник × код КТРУ (NC-007#N3, NC-007#N17).

**Перечисление (`string`):** `"inclusion"` · `"exclusion"` · `"semiannual_review"`

<a id="model-commissionagendaitem"></a>
### `CommissionAgendaItem`

Пункт повестки сессии комиссии на специальном портале в разрезе участник × код КТРУ (NC-007#N17, NC-007#N18, NC-007#N22).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `agenda_item_id` | `string` | да | — |
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `leading_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `long_list_id` | [LongListId](#model-longlistid) | да | — |
| `ktru_code` | [KtruCode](#model-ktrucode) | да | — |
| `agenda_action` | [CommissionAgendaAction](#model-commissionagendaaction) | да | — |
| `rating_score` | `number (decimal)` | да | Подтверждённый общий балл рейтинга как входное поле для комиссии; ночной расчёт формализуется отдельно (SRC-018, NC-005#N15). |
| `rating_band` | [RatingScoreBand](#model-ratingscoreband) | да | — |

<a id="model-commissiondecisionoutcome"></a>
### `CommissionDecisionOutcome`

Итоговый исход рассмотрения пункта повестки комиссией или правилом истечения срока (NC-007#N25-N27).

**Перечисление (`string`):** `"included_by_vote"` · `"included_auto_no_decision_60_plus"` · `"deferred_no_decision_40_59"` · `"inclusion_rejected"` · `"excluded_by_vote"` · `"retained_on_review"`

<a id="model-commissiondecisionpublishedevent"></a>
### `CommissionDecisionPublishedEvent`

Событие спецпортала: решение комиссии подписано председателем и автоматически передано всем операторам для публикации.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события спецпортала (Q-020). |
| `kind` | `"event"` | да | — |
| `type` | `"commission.decision_published"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | `"special_portal"` | да | — |
| `entity_type` | `"commission_session"` | да | — |
| `entity_id` | [CommissionSessionId](#model-commissionsessionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `portal_signature` | [PortalSignature](#model-portalsignature) | да | — |
| `payload` | [CommissionDecisionPublishedPayload](#model-commissiondecisionpublishedpayload) | да | — |

<a id="model-commissiondecisionpublishedpayload"></a>
### `CommissionDecisionPublishedPayload`

Полезная нагрузка события автоматической рассылки опубликованного решения комиссии операторам (NC-007#N15, NC-007#N29, NC-007#N30, PPT-short-list-decision-intake).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `decision` | [CommissionDecisionRecord](#model-commissiondecisionrecord) | да | — |

<a id="model-commissiondecisionrecord"></a>
### `CommissionDecisionRecord`

Опубликованное решение комиссии по паре участник × код КТРУ без раскрытия персональных голосов членов (NC-007#N28-N31, PPT-short-list-decision-intake).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `decision_id` | `string` | да | — |
| `session_id` | [CommissionSessionId](#model-commissionsessionid) | да | — |
| `agenda_item_id` | `string` | да | — |
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `ktru_code` | [KtruCode](#model-ktrucode) | да | — |
| `agenda_action` | [CommissionAgendaAction](#model-commissionagendaaction) | да | — |
| `rating_score` | `number (decimal)` | да | — |
| `quorum_reached` | `boolean` | да | — |
| `votes_for` | `integer (int32)` | да | (>= 0) |
| `votes_against` | `integer (int32)` | да | (>= 0) |
| `against_justifications` | Array\<`string`\> | да | Обязательные письменные обоснования голосов «против» без указания ФИО голосовавших членов (NC-007#N21, NC-007#N30, NC-007#N31). |
| `tie_broken_by_chairman` | `boolean` | нет | — |
| `outcome` | [CommissionDecisionOutcome](#model-commissiondecisionoutcome) | да | — |
| `decided_at` | `string (date-time)` | да | — |
| `chairman_signature` | [OfficialSignature](#model-officialsignature) | да | ЭЦП председателя комиссии, подтверждающая оформленное решение (NC-007#N29). |

<a id="model-commissionoperatornotekind"></a>
### `CommissionOperatorNoteKind`

Вид справки или заключения, передаваемого оператором в кабинет комиссии (NC-007#N18, NC-007#N19).

**Перечисление (`string`):** `"leading_operator_brief"` · `"additional_conclusion"`

<a id="model-commissionsessiondetail"></a>
### `CommissionSessionDetail`

Детальный снимок сессии комиссии вместе с опубликованными решениями (Q-020).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `session_id` | [CommissionSessionId](#model-commissionsessionid) | да | — |
| `state_version` | `integer (int64)` | да | (>= 1) |
| `session_kind` | [CommissionSessionKind](#model-commissionsessionkind) | да | — |
| `status` | [CommissionSessionStatus](#model-commissionsessionstatus) | да | — |
| `opened_at` | `string (date-time)` | да | — |
| `operator_notes_ends_at` | `string (date-time)` | да | Дедлайн подачи дополнительных справок и заключений представителями операторов — 3 рабочих дня после открытия (NC-007#N19). |
| `voting_ends_at` | `string (date-time)` | да | Дедлайн завершения электронного голосования членов комиссии — 5 рабочих дней после открытия (NC-007#N20). |
| `finalized_at` | `string (date-time)` | нет | — |
| `agenda_items` | Array\<[CommissionAgendaItem](#model-commissionagendaitem)\> | да | — |
| `decisions` | Array\<[CommissionDecisionRecord](#model-commissiondecisionrecord)\> | да | — |
| `portal_signature` | [PortalSignature](#model-portalsignature) | нет | ЭЦП специального портала; обязательна в ответе GET-снимка (Q-020). |

<a id="model-commissionsessionid"></a>
### `CommissionSessionId`

Глобальный идентификатор сессии голосования комиссии на специальном портале (RFC-008, NC-007#N16).

**Тип:** `string` (minLength: `3`)

<a id="model-commissionsessionkind"></a>
### `CommissionSessionKind`

Вид сессии голосования комиссии на специальном информационном портале (NC-007#N3, NC-007#N16).

**Перечисление (`string`):** `"monthly"` · `"semiannual_review"`

<a id="model-commissionsessionlistresponse"></a>
### `CommissionSessionListResponse`

Страница списка сессий комиссии на специальном портале (GET /v1/commission/sessions).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `items` | Array\<[CommissionSessionSummary](#model-commissionsessionsummary)\> | да | — |
| `total` | `integer (int32)` | да | — |
| `limit` | `integer (int32)` | да | — |
| `offset` | `integer (int32)` | да | — |

<a id="model-commissionsessionopenedevent"></a>
### `CommissionSessionOpenedEvent`

Событие спецпортала: открыта сессия комиссии, запущены окна 3 р.д. для справок операторов и 5 р.д. для голосования.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события спецпортала (Q-020). |
| `kind` | `"event"` | да | — |
| `type` | `"commission.session_opened"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | `"special_portal"` | да | — |
| `entity_type` | `"commission_session"` | да | — |
| `entity_id` | [CommissionSessionId](#model-commissionsessionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `portal_signature` | [PortalSignature](#model-portalsignature) | да | — |
| `payload` | [CommissionSessionOpenedPayload](#model-commissionsessionopenedpayload) | да | — |

<a id="model-commissionsessionopenedpayload"></a>
### `CommissionSessionOpenedPayload`

Полезная нагрузка события открытия сессии голосования комиссии на специальном портале (NC-007#N16-N20).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `session` | [CommissionSessionSummary](#model-commissionsessionsummary) | да | — |

<a id="model-commissionsessionstatus"></a>
### `CommissionSessionStatus`

Внешний статус сессии комиссии на специальном портале с точки зрения операторов (NC-007#N19, NC-007#N20, NC-007#N28).

**Перечисление (`string`):** `"open_for_notes"` · `"voting"` · `"finalized"`

<a id="model-commissionsessionsummary"></a>
### `CommissionSessionSummary`

Сводка сессии голосования комиссии на специальном информационном портале (NC-007#N16-N20, Q-006).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `session_id` | [CommissionSessionId](#model-commissionsessionid) | да | — |
| `state_version` | `integer (int64)` | да | (>= 1) |
| `session_kind` | [CommissionSessionKind](#model-commissionsessionkind) | да | — |
| `status` | [CommissionSessionStatus](#model-commissionsessionstatus) | да | — |
| `opened_at` | `string (date-time)` | да | — |
| `operator_notes_ends_at` | `string (date-time)` | да | Дедлайн подачи дополнительных справок и заключений представителями операторов — 3 рабочих дня после открытия (NC-007#N19). |
| `voting_ends_at` | `string (date-time)` | да | Дедлайн завершения электронного голосования членов комиссии — 5 рабочих дней после открытия (NC-007#N20). |
| `finalized_at` | `string (date-time)` | нет | — |
| `agenda_items` | Array\<[CommissionAgendaItem](#model-commissionagendaitem)\> | да | — |

<a id="model-confirmedlicensesummary"></a>
### `ConfirmedLicenseSummary`

Подтверждённая ведущим оператором лицензия или разрешение участника по коду КТРУ (NC-004#N6, NC-004#N9, NC-004#N12).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `license_number` | `string` | да | — |
| `issuer` | `string` | да | — |
| `scope` | `string` | нет | — |
| `issued_at` | `string (date-time)` | нет | — |
| `expires_at` | `string (date-time)` | нет | — |
| `is_valid` | `boolean` | да | — |
| `document` | [DocumentRef](#model-documentref) | нет | — |

<a id="model-confirmedresourcesummary"></a>
### `ConfirmedResourceSummary`

Подтверждённые ведущим оператором сведения о работниках или технике по коду КТРУ (NC-004#N6, NC-004#N9, NC-004#N12).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `required` | `boolean` | да | Требуется ли подтверждение по данному направлению («по направлениям, где это требуется», NC-004#N6). |
| `confirmed_count` | `integer (int32)` | да | (>= 0) |
| `summary` | `string` | нет | — |

<a id="model-contractcompletedevent"></a>
### `ContractCompletedEvent`

Событие: договор полностью исполнен; оператор победителя вправе разблокировать удерживаемый задаток.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"contract.completed"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"contract_record"` | да | — |
| `entity_id` | [ContractId](#model-contractid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [ContractCompletedPayload](#model-contractcompletedpayload) | да | — |

<a id="model-contractcompletedpayload"></a>
### `ContractCompletedPayload`

Полезная нагрузка события полного исполнения договора — триггер разблокировки задатка победителя (NC-011#N9, NC-010#N9, PPT-collateral-release-trigger).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `contract_id` | [ContractId](#model-contractid) | да | — |
| `completed_at` | `string (date-time)` | да | — |
| `completed_on_time` | `boolean` | да | — |
| `collateral_release_eligible` | `boolean` | да | — |
| `contract` | [ContractRecord](#model-contractrecord) | да | — |

<a id="model-contractconcludedevent"></a>
### `ContractConcludedEvent`

Событие: зафиксирован заключённый договор с суммой в тийинах, кодом КТРУ и сроком исполнения.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"contract.concluded"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"contract_record"` | да | — |
| `entity_id` | [ContractId](#model-contractid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [ContractConcludedPayload](#model-contractconcludedpayload) | да | — |

<a id="model-contractconcludedpayload"></a>
### `ContractConcludedPayload`

Полезная нагрузка события заключения договора (или выгрузки договора за прошлые 24 месяца; NC-011#N5, NC-011#N15).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `contract` | [ContractRecord](#model-contractrecord) | да | — |

<a id="model-contractdisputemarkedevent"></a>
### `ContractDisputeMarkedEvent`

Событие: расторжение помечено новой записью (replaces_operation_id) как спорное и исключено из расчёта K3 до разрешения спора.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"contract.dispute_marked"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"contract_record"` | да | — |
| `entity_id` | [ContractId](#model-contractid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [ContractDisputeMarkedPayload](#model-contractdisputemarkedpayload) | да | — |

<a id="model-contractdisputemarkedpayload"></a>
### `ContractDisputeMarkedPayload`

Полезная нагрузка новой записи о пометке расторжения спорным после пояснения участника (NC-011#N12, NC-011#N13, PPT-execution-dispute-flag).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `contract_id` | [ContractId](#model-contractid) | да | — |
| `participant_explanation` | `string` | да | — |
| `supporting_documents` | Array\<[DocumentRef](#model-documentref)\> | нет | — |
| `is_disputed` | `true` | да | — |
| `marked_at` | `string (date-time)` | да | — |
| `contract` | [ContractRecord](#model-contractrecord) | да | — |

<a id="model-contractdisputeresolvedevent"></a>
### `ContractDisputeResolvedEvent`

Событие: спор по расторжению разрешён решением суда или Агентства новой подписанной записью (replaces_operation_id).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"contract.dispute_resolved"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"contract_record"` | да | — |
| `entity_id` | [ContractId](#model-contractid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [ContractDisputeResolvedPayload](#model-contractdisputeresolvedpayload) | да | — |

<a id="model-contractdisputeresolvedpayload"></a>
### `ContractDisputeResolvedPayload`

Полезная нагрузка новой записи о разрешении спора по расторжению решением суда или Агентства (NC-011#N14, PPT-execution-dispute-flag).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `contract_id` | [ContractId](#model-contractid) | да | — |
| `resolution_authority` | [DisputeResolutionAuthority](#model-disputeresolutionauthority) | да | — |
| `authority_document` | [DocumentRef](#model-documentref) | да | — |
| `final_fault_party` | [ContractTerminationParty](#model-contractterminationparty) | да | — |
| `is_disputed` | `false` | да | — |
| `resolved_at` | `string (date-time)` | да | — |
| `contract` | [ContractRecord](#model-contractrecord) | да | — |

<a id="model-contractexecutioncommandtype"></a>
### `ContractExecutionCommandType`

Типы внешних команд по сведениям об исполнении договора (RFC-009, Q-016).

**Перечисление (`string`):** `"contract.submit_termination_explanation"` · `"contract.report_execution_error"`

<a id="model-contractexecutioneventtype"></a>
### `ContractExecutionEventType`

Перечень типов вебхук-событий исполнения договоров (NC-011#N5-N15, RFC-009).

**Перечисление (`string`):** `"contract.concluded"` · `"contract.winner_refused"` · `"contract.stage_completed"` · `"contract.term_extended"` · `"contract.completed"` · `"contract.terminated"` · `"contract.dispute_marked"` · `"contract.dispute_resolved"` · `"contract.execution_error_resolved"`

<a id="model-contractexecutionstatus"></a>
### `ContractExecutionStatus`

Статус договора в межоператорском обмене сведениями об исполнении (NC-011#N5-N10, RFC-009).

**Перечисление (`string`):** `"concluded"` · `"completed"` · `"terminated"`

<a id="model-contractextensionreason"></a>
### `ContractExtensionReason`

Основание продления срока исполнения договора, не считающееся отрицательным показателем участника (NC-011#N8, NC-005#N18).

**Перечисление (`string`):** `"mutual_agreement"` · `"customer_fault"` · `"force_majeure"`

<a id="model-contractextensionrecord"></a>
### `ContractExtensionRecord`

Запись о продлении срока исполнения договора по уважительному основанию (NC-011#N8, NC-005#N18).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `contract_id` | [ContractId](#model-contractid) | да | — |
| `previous_due_at` | `string (date-time)` | да | — |
| `new_due_at` | `string (date-time)` | да | — |
| `reason` | [ContractExtensionReason](#model-contractextensionreason) | да | — |
| `supporting_document` | [DocumentRef](#model-documentref) | нет | — |
| `recorded_at` | `string (date-time)` | да | — |

<a id="model-contractid"></a>
### `ContractId`

Глобально уникальный идентификатор договора в межоператорском обмене (PPT-execution-contract-id-unique, RFC-009, Q-007).

**Тип:** `string` (minLength: `3`)

<a id="model-contractlistresponse"></a>
### `ContractListResponse`

Страница реестра договоров и сведений об их исполнении (GET /v1/contracts).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `items` | Array\<[ContractRecord](#model-contractrecord)\> | да | — |
| `total` | `integer (int32)` | да | — |
| `limit` | `integer (int32)` | да | — |
| `offset` | `integer (int32)` | да | — |

<a id="model-contractrecord"></a>
### `ContractRecord`

Карточка договора и сведений о его исполнении в межоператорском обмене (NC-011#N3-N15, PPT-execution-contract-id-unique, PPT-execution-dispute-flag).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `contract_id` | [ContractId](#model-contractid) | да | — |
| `state_version` | `integer (int64)` | да | (>= 1) |
| `recording_operator` | [OperatorCode](#model-operatorcode) | да | Оператор, в электронной системе которого заключён договор и зафиксированы сведения (NC-011#N3, Q-016). |
| `auction_id` | [AuctionId](#model-auctionid) | нет | — |
| `status` | [ContractExecutionStatus](#model-contractexecutionstatus) | да | — |
| `customer` | [OrganizationRef](#model-organizationref) | да | — |
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `participant_operator` | [OperatorCode](#model-operatorcode) | нет | — |
| `ktru_code` | [KtruCode](#model-ktrucode) | да | — |
| `contract_amount` | [PriceMoney](#model-pricemoney) | да | — |
| `concluded_at` | `string (date-time)` | да | — |
| `due_at` | `string (date-time)` | да | — |
| `completed_at` | `string (date-time)` | нет | — |
| `completed_on_time` | `boolean` | нет | — |
| `terminated_at` | `string (date-time)` | нет | — |
| `termination_reason` | `string` | нет | — |
| `termination_fault_party` | [ContractTerminationParty](#model-contractterminationparty) | нет | — |
| `termination_document` | [DocumentRef](#model-documentref) | нет | — |
| `participant_explanation` | `string` | нет | — |
| `is_disputed` | `boolean` | да | Признак спорного расторжения: пока true, расторжение исключено из расчёта K3 до новой записи о разрешении спора (NC-011#N13, PPT-execution-dispute-flag). |
| `is_historical_24m` | `boolean` | да | Признак исторического договора за прошлые 24 месяца до вступления постановления в силу (NC-011#N15, Q-004). |
| `owner_signature` | [OperatorSignature](#model-operatorsignature) | нет | ЭЦП оператора договора; обязательна в ответе GET-снимка (Q-020). |

<a id="model-contractstagecompletedevent"></a>
### `ContractStageCompletedEvent`

Событие: выполнен этап исполнения договора и подписан документ о приёмке.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"contract.stage_completed"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"contract_record"` | да | — |
| `entity_id` | [ContractId](#model-contractid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [ContractStageCompletedPayload](#model-contractstagecompletedpayload) | да | — |

<a id="model-contractstagecompletedpayload"></a>
### `ContractStageCompletedPayload`

Полезная нагрузка события выполнения этапа договора / подписания акта приёмки (NC-011#N7).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `stage` | [ContractStageRecord](#model-contractstagerecord) | да | — |
| `contract` | [ContractRecord](#model-contractrecord) | да | — |

<a id="model-contractstagerecord"></a>
### `ContractStageRecord`

Выполненный этап исполнения договора / подписанный акт приёмки (NC-011#N7).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `stage_id` | `string` | да | — |
| `contract_id` | [ContractId](#model-contractid) | да | — |
| `stage_title` | `string` | да | — |
| `stage_amount` | [PriceMoney](#model-pricemoney) | да | — |
| `completed_at` | `string (date-time)` | да | — |
| `completed_on_time` | `boolean` | да | — |
| `acceptance_document` | [DocumentRef](#model-documentref) | нет | — |

<a id="model-contractstatusdescriptor"></a>
### `ContractStatusDescriptor`

Формальное описание правил статуса договора ContractExecutionStatus.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `status` | [ContractExecutionStatus](#model-contractexecutionstatus) | да | — |
| `is_terminal` | `boolean` | да | — |
| `triggers_winner_collateral_decision` | `boolean` | да | — |
| `allowed_commands` | Array\<[ContractExecutionCommandType](#model-contractexecutioncommandtype)\> | да | — |
| `allowed_next_statuses` | Array\<[ContractExecutionStatus](#model-contractexecutionstatus)\> | да | — |

<a id="model-contracttermextendedevent"></a>
### `ContractTermExtendedEvent`

Событие: срок исполнения договора продлён по взаимному соглашению, вине заказчика или форс-мажору.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"contract.term_extended"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"contract_record"` | да | — |
| `entity_id` | [ContractId](#model-contractid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [ContractTermExtendedPayload](#model-contracttermextendedpayload) | да | — |

<a id="model-contracttermextendedpayload"></a>
### `ContractTermExtendedPayload`

Полезная нагрузка события продления срока исполнения договора (NC-011#N8, NC-005#N18).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `extension` | [ContractExtensionRecord](#model-contractextensionrecord) | да | — |
| `contract` | [ContractRecord](#model-contractrecord) | да | — |

<a id="model-contractterminatedevent"></a>
### `ContractTerminatedEvent`

Событие: договор расторгнут с фиксацией основания, стороны причины и подтверждающего документа.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"contract.terminated"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"contract_record"` | да | — |
| `entity_id` | [ContractId](#model-contractid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [ContractTerminatedPayload](#model-contractterminatedpayload) | да | — |

<a id="model-contractterminatedpayload"></a>
### `ContractTerminatedPayload`

Полезная нагрузка события расторжения договора (NC-011#N10, NC-011#N11, PPT-collateral-release-trigger).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `contract_id` | [ContractId](#model-contractid) | да | — |
| `terminated_at` | `string (date-time)` | да | — |
| `reason_text` | `string` | да | — |
| `fault_party` | [ContractTerminationParty](#model-contractterminationparty) | да | — |
| `supporting_document` | [DocumentRef](#model-documentref) | да | — |
| `participant_explanation` | `string` | нет | — |
| `explanation_due_at` | `string (date-time)` | да | Срок 5 рабочих дней на внесение пояснения участником (NC-011#N12). |
| `is_disputed` | `boolean` | да | — |
| `collateral_release_eligible` | `boolean` | да | — |
| `contract` | [ContractRecord](#model-contractrecord) | да | — |

<a id="model-contractterminationparty"></a>
### `ContractTerminationParty`

Сторона или обстоятельство, ставшие причиной расторжения договора (NC-011#N10, NC-005#N18, NC-005#N19).

**Перечисление (`string`):** `"participant"` · `"customer"` · `"force_majeure"` · `"mutual_agreement"`

<a id="model-criterionscoredetail"></a>
### `CriterionScoreDetail`

Детализация расчёта одного критерия K1–K4 с явным различением пустой базы (0/0) и 0 процентов (PPT-rating-empty-base-distinct, Q-004, Q-011).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `numerator` | `integer (int32)` | да | (>= 0) |
| `denominator` | `integer (int32)` | да | (>= 0) |
| `has_empty_base` | `boolean` | да | Равно true при denominator == 0 («договоры / победы отсутствуют» — не путать с 0 %; PPT-rating-empty-base-distinct). |
| `percentage` | `number (decimal)` \| `null` | да | Рассчитанный процент показателя для отображения (0.00..100.00); null при denominator == 0 (NC-005#N5, Q-004). |
| `percentage_bp` | `integer (int32)` \| `null` | да | Детерминированный процент в целых базисных пунктах (0..10000, где 10000 == 100.00 %, полуцелое округление half-up; null при denominator == 0) для канонического SHA-256 без float-дрейфа (Q-004, Q-011, SRC-025). (>= 0, <= 10000) |
| `points` | `integer (int32)` | да | (>= 0, <= 25) |

<a id="model-currencycode"></a>
### `CurrencyCode`

Валюта специального аукциона.

**Перечисление (`string`):** `"UZS"`

<a id="model-dailyoperatormetricspackage"></a>
### `DailyOperatorMetricsPackage`

Суточный пакет сводных показателей оператора за последние 24 месяца, передаваемый до 02:00 (NC-006#N2, PPT-reconciliation-previous-day-kept).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `rating_day` | [RatingDayId](#model-ratingdayid) | да | — |
| `source_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `state_version` | `integer (int64)` | нет | (>= 1) |
| `window_24m_from` | `string (date-time)` | да | — |
| `window_24m_cutoff_at` | `string (date-time)` | да | — |
| `package_sha256` | `string` | да | — |
| `participants` | Array\<[ParticipantOperatorMetrics](#model-participantoperatormetrics)\> | да | — |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | нет | ЭЦП оператора-отправителя; обязательна в ответе GET-снимка (Q-020). |

<a id="model-dailyoperatormetricspublishedevent"></a>
### `DailyOperatorMetricsPublishedEvent`

Событие оператора (до 02:00): опубликован пакет явных сводных счётчиков за последние 24 месяца; entity_id имеет формат <YYYY-MM-DD>:<operator> для единого ключа потока (entity_type, entity_id) без участия sender (SRC-025).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"rating.daily_metrics_published"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"rating_daily_metrics"` | да | — |
| `entity_id` | [RatingDailyMetricsId](#model-ratingdailymetricsid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [DailyOperatorMetricsPublishedPayload](#model-dailyoperatormetricspublishedpayload) | да | — |

<a id="model-dailyoperatormetricspublishedpayload"></a>
### `DailyOperatorMetricsPublishedPayload`

Полезная нагрузка события публикации оператором суточного пакета сводных показателей до 02:00 (NC-006#N2).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `package` | [DailyOperatorMetricsPackage](#model-dailyoperatormetricspackage) | да | — |

<a id="model-dailyratinginputmanifest"></a>
### `DailyRatingInputManifest`

[ПРЕДЛОЖЕНИЕ СПЕЦПОРТАЛУ, Q-022] Единый манифест входного среза дня из 4 пакетов операторов, исключающий расхождение хешей из-за сетевой гонки в 02:00 (PPT-reconciliation-common-input). Fallback без манифеста — жёсткий cutoff 02:00 по подписанным пакетам.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `rating_day` | [RatingDayId](#model-ratingdayid) | да | — |
| `state_version` | `integer (int64)` | нет | (>= 1) |
| `cutoff_at` | `string (date-time)` | да | — |
| `locked_at` | `string (date-time)` | да | — |
| `inputs` | Array\<[OperatorInputSelection](#model-operatorinputselection)\> | да | — |
| `portal_signature` | [PortalSignature](#model-portalsignature) | нет | ЭЦП специального портала; обязательна в ответе GET-снимка (Q-020). |

<a id="model-dailyratinginputmanifestlockedevent"></a>
### `DailyRatingInputManifestLockedEvent`

Событие спецпортала (после 02:00): зафиксирован единый список 4 входных пакетов для всех операторов (свежие и fallback за вчера).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события спецпортала (Q-020). |
| `kind` | `"event"` | да | — |
| `type` | `"rating.input_manifest_locked"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | `"special_portal"` | да | — |
| `entity_type` | `"rating_day"` | да | — |
| `entity_id` | [RatingDayId](#model-ratingdayid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `portal_signature` | [PortalSignature](#model-portalsignature) | да | — |
| `payload` | [DailyRatingInputManifestLockedPayload](#model-dailyratinginputmanifestlockedpayload) | да | — |

<a id="model-dailyratinginputmanifestlockedpayload"></a>
### `DailyRatingInputManifestLockedPayload`

Полезная нагрузка события фиксации единого манифеста 4 входных пакетов дня сразу после 02:00 (NC-006#N10, PPT-reconciliation-common-input).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `manifest` | [DailyRatingInputManifest](#model-dailyratinginputmanifest) | да | — |

<a id="model-disputeresolutionauthority"></a>
### `DisputeResolutionAuthority`

Орган, разрешивший спор о причине расторжения договора (NC-011#N14).

**Перечисление (`string`):** `"court"` · `"agency"`

<a id="model-documentref"></a>
### `DocumentRef`

Метаданные и контрольная сумма документа объявления или проекта договора.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `document_id` | `string` | да | — |
| `filename` | `string` | да | — |
| `content_type` | `string` | да | — |
| `size_bytes` | `integer (int64)` | да | — |
| `sha256` | `string` | да | SHA-256 содержимого файла в hex-представлении. |
| `download_url` | `string (uri)` | нет | HTTPS-ссылка для чтения файла у владельца объекта. |

<a id="model-eventid"></a>
### `EventId`

Глобально уникальный идентификатор подписанной записи события в межоператорском обмене, используемый в ссылках replaces_operation_id / target_operation_id / metrics_operation_id (Q-020, PPT-exchange-correction-link).

**Тип:** `string` (minLength: `8`)

<a id="model-exchangeactorcode"></a>
### `ExchangeActorCode`

Участник сетевого обмена: четыре оператора площадок и специальный информационный портал (doc/participants.md, Q-006).

**Перечисление (`string`):** `"uzex"` · `"ebirja"` · `"hayotbirja"` · `"cooperation"` · `"special_portal"`

<a id="model-executionerrorappealstatus"></a>
### `ExecutionErrorAppealStatus`

Результат рассмотрения оператором обращения участника об ошибке в сведениях исполнения договора за 5 р.д. (NC-006#N13, NC-006#N14).

**Перечисление (`string`):** `"corrected"` · `"rejected_with_explanation"`

<a id="model-executionrecorderrorresolvedevent"></a>
### `ExecutionRecordErrorResolvedEvent`

Событие: оператор договора ответил на обращение участника об ошибке либо внёс исправляющую запись.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"contract.execution_error_resolved"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"contract_record"` | да | — |
| `entity_id` | [ContractId](#model-contractid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [ExecutionRecordErrorResolvedPayload](#model-executionrecorderrorresolvedpayload) | да | — |

<a id="model-executionrecorderrorresolvedpayload"></a>
### `ExecutionRecordErrorResolvedPayload`

Полезная нагрузка ответа оператора за 5 р.д. на обращение участника об ошибке в сведениях исполнения (NC-006#N14).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `appeal_id` | `string` | да | — |
| `contract_id` | [ContractId](#model-contractid) | да | — |
| `appeal_operation_id` | [IdempotencyKey](#model-idempotencykey) | да | — |
| `resolution_status` | [ExecutionErrorAppealStatus](#model-executionerrorappealstatus) | да | — |
| `correction_operation_id` | [EventId](#model-eventid) | нет | — |
| `explanation` | `string` | да | — |
| `resolved_at` | `string (date-time)` | да | — |

<a id="model-idempotencykey"></a>
### `IdempotencyKey`

Постоянный глобально уникальный ключ идемпотентности команды, передаваемый в HTTP-заголовке Idempotency-Key (ADR-008, RFC-011).

**Тип:** `string` (minLength: `8`)

<a id="model-ktrucode"></a>
### `KtruCode`

Код позиции классификатора товаров, работ и услуг ЕНКТ / КТРУ (Q-008, Q-013).

**Тип:** `string` (minLength: `1`)

<a id="model-leadingoperatorhistoryentry"></a>
### `LeadingOperatorHistoryEntry`

Запись истории владения участником в Long list при назначении и смене ведущего оператора (NC-004#N15, PPT-long-list-record-history).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `operator` | [OperatorCode](#model-operatorcode) | да | — |
| `assigned_at` | `string (date-time)` | да | — |
| `ended_at` | `string (date-time)` | нет | — |
| `transfer_operation_id` | [EventId](#model-eventid) | нет | — |

<a id="model-longlistcodequalification"></a>
### `LongListCodeQualification`

Квалификация и статус участника Long list в разрезе конкретного кода классификатора КТРУ (PPT-long-list-record-structure, SRC-018).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `ktru_code` | [KtruCode](#model-ktrucode) | да | — |
| `code_status` | [LongListStatus](#model-longliststatus) | да | — |
| `status_reason` | `string` | нет | — |
| `licenses_required` | `boolean` | да | — |
| `licenses` | Array\<[ConfirmedLicenseSummary](#model-confirmedlicensesummary)\> | да | — |
| `specialists` | [ConfirmedResourceSummary](#model-confirmedresourcesummary) | да | — |
| `equipment` | [ConfirmedResourceSummary](#model-confirmedresourcesummary) | да | — |
| `included_at` | `string (date-time)` | да | — |
| `licenses_checked_at` | `string (date-time)` | нет | Отметка ежедневной проверки срока действия лицензий и разрешений (NC-004#N12, Q-018). |
| `resources_checked_at` | `string (date-time)` | нет | Отметка проверки работников и техники не реже одного раза в полугодие (NC-004#N12, Q-018). |

<a id="model-longlistcodestatuschange"></a>
### `LongListCodeStatusChange`

Изменение статуса конкретного кода КТРУ внутри события смены статуса Long list (SRC-018, Q-018).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `ktru_code` | [KtruCode](#model-ktrucode) | да | — |
| `previous_status` | [LongListStatus](#model-longliststatus) | да | — |
| `new_status` | [LongListStatus](#model-longliststatus) | да | — |
| `reason` | `string` | нет | — |

<a id="model-longlistcommandtype"></a>
### `LongListCommandType`

Типы внешних межоператорских команд к ведущему оператору записи Long list (RFC-008).

**Перечисление (`string`):** `"long_list.report_issue"` · `"long_list.request_leading_transfer"`

<a id="model-longlisthistoryentry"></a>
### `LongListHistoryEntry`

Элемент полной неизменяемой истории записи Long list для аудита и передачи при смене ведущего оператора (NC-004#N15, PPT-long-list-record-history, Q-020).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `state_version` | `integer (int64)` | да | (>= 1) |
| `event_id` | [EventId](#model-eventid) | да | — |
| `event_type` | `string` | да | — |
| `recorded_by_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `recorded_at` | `string (date-time)` | да | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | — |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `snapshot` | [LongListRecord](#model-longlistrecord) | да | — |

<a id="model-longlisthistoryresponse"></a>
### `LongListHistoryResponse`

Полная история записи Long list, передаваемая новому ведущему оператору и доступная для сверки (GET /v1/long-list/{longListId}/history).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `long_list_id` | [LongListId](#model-longlistid) | да | — |
| `current_leading_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `latest_state_version` | `integer (int64)` | да | (>= 1) |
| `history_sha256` | `string` | да | — |
| `entries` | Array\<[LongListHistoryEntry](#model-longlisthistoryentry)\> | да | — |

<a id="model-longlistid"></a>
### `LongListId`

Глобальный идентификатор записи участника в Long list (RFC-008, Q-018).

**Тип:** `string` (minLength: `3`)

<a id="model-longlistissuerecord"></a>
### `LongListIssueRecord`

Зарегистрированное сообщение другого оператора о неверных сведениях в записи Long list; направляется одновременно ведущему оператору и на спецпортал, срок 3 р.д. считается от записи на портале (NC-004#N13, NC-004#N14, Q-025).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `issue_id` | `string` | да | — |
| `long_list_id` | [LongListId](#model-longlistid) | да | — |
| `issue_operation_id` | [IdempotencyKey](#model-idempotencykey) | да | — |
| `reporter_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `target_operation_id` | [EventId](#model-eventid) | да | — |
| `target_state_version` | `integer (int64)` | да | (>= 1) |
| `ktru_code` | [KtruCode](#model-ktrucode) | нет | — |
| `claim_text` | `string` | да | — |
| `evidence_documents` | Array\<[DocumentRef](#model-documentref)\> | нет | — |
| `status` | [LongListIssueStatus](#model-longlistissuestatus) | да | — |
| `reported_at` | `string (date-time)` | да | — |
| `response_due_at` | `string (date-time)` | да | Нормативный срок ответа или исправления ведущим оператором — 3 рабочих дня от регистрации на спецпортале (NC-004#N14, Q-025). |
| `resolved_at` | `string (date-time)` | нет | — |
| `resolution_operation_id` | [EventId](#model-eventid) | нет | — |
| `correction_operation_id` | [EventId](#model-eventid) | нет | — |
| `explanation` | `string` | нет | — |

<a id="model-longlistissuereportedevent"></a>
### `LongListIssueReportedEvent`

Событие: зафиксировано обоснованное сообщение другого оператора об ошибке в записи Long list (таймер ответа 3 р.д.).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"long_list.issue_reported"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"long_list_record"` | да | — |
| `entity_id` | [LongListId](#model-longlistid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [LongListIssueReportedPayload](#model-longlistissuereportedpayload) | да | — |

<a id="model-longlistissuereportedpayload"></a>
### `LongListIssueReportedPayload`

Полезная нагрузка события регистрации сообщения другого оператора о неверных сведениях в Long list (NC-004#N13).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `issue` | [LongListIssueRecord](#model-longlistissuerecord) | да | — |

<a id="model-longlistissueresolvedevent"></a>
### `LongListIssueResolvedEvent`

Событие: ведущий оператор исправил запись Long list либо дал мотивированный ответ на сообщение об ошибке.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"long_list.issue_resolved"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"long_list_record"` | да | — |
| `entity_id` | [LongListId](#model-longlistid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [LongListIssueResolvedPayload](#model-longlistissueresolvedpayload) | да | — |

<a id="model-longlistissueresolvedpayload"></a>
### `LongListIssueResolvedPayload`

Полезная нагрузка события ответа ведущего оператора на сообщение об ошибке в течение 3 рабочих дней (NC-004#N14, PPT-long-list-error-report).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `issue_id` | `string` | да | — |
| `long_list_id` | [LongListId](#model-longlistid) | да | — |
| `issue_operation_id` | [IdempotencyKey](#model-idempotencykey) | да | Явная ссылка на сообщение об ошибке, на которое даётся ответ или исправление (PPT-long-list-error-report). |
| `resolution_status` | `"corrected"` \| `"rejected_with_explanation"` | да | — |
| `correction_operation_id` | [EventId](#model-eventid) | нет | — |
| `explanation` | `string` | да | — |
| `resolved_at` | `string (date-time)` | да | — |

<a id="model-longlistissuestatus"></a>
### `LongListIssueStatus`

Состояние рассмотрения сообщения другого оператора о неверных сведениях в записи Long list (NC-004#N13, NC-004#N14).

**Перечисление (`string`):** `"open"` · `"corrected"` · `"rejected_with_explanation"`

<a id="model-longlistleadingoperatortransferredevent"></a>
### `LongListLeadingOperatorTransferredEvent`

Событие: завершена смена ведущего оператора записи Long list с передачей полной истории операций.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"long_list.leading_operator_transferred"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"long_list_record"` | да | — |
| `entity_id` | [LongListId](#model-longlistid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [LongListLeadingOperatorTransferredPayload](#model-longlistleadingoperatortransferredpayload) | да | — |

<a id="model-longlistleadingoperatortransferredpayload"></a>
### `LongListLeadingOperatorTransferredPayload`

Полезная нагрузка события передачи участника и полной истории его записи новому ведущему оператору (NC-004#N15, PPT-long-list-record-history).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `long_list_id` | [LongListId](#model-longlistid) | да | — |
| `previous_leading_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `new_leading_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `history_url` | `string (uri)` | да | — |
| `history_sha256` | `string` | да | — |
| `transferred_at` | `string (date-time)` | да | — |
| `record` | [LongListRecord](#model-longlistrecord) | да | — |

<a id="model-longlistlistresponse"></a>
### `LongListListResponse`

Страница каталога записей Long list (GET /v1/long-list).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `items` | Array\<[LongListRecord](#model-longlistrecord)\> | да | — |
| `total` | `integer (int32)` | да | — |
| `limit` | `integer (int32)` | да | — |
| `offset` | `integer (int32)` | да | — |

<a id="model-longlistrecord"></a>
### `LongListRecord`

Запись предварительного списка (Long list), ведомая ведущим оператором и реплицируемая всем операторам и на спецпортал (NC-004#N8-N15, RFC-008).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `long_list_id` | [LongListId](#model-longlistid) | да | — |
| `state_version` | `integer (int64)` | да | (>= 1) |
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `leading_operator` | [OperatorCode](#model-operatorcode) | да | Текущий ведущий оператор — единственный узел, имеющий право изменять запись (PPT-long-list-single-writer). |
| `participant_status` | [LongListStatus](#model-longliststatus) | да | Общий статус участника в Long list (результат общеорганизационных проверок ст. 36; SRC-018, Q-018). |
| `status_reason` | `string` | нет | — |
| `article36_check` | [Article36CheckSummary](#model-article36checksummary) | да | — |
| `code_qualifications` | Array\<[LongListCodeQualification](#model-longlistcodequalification)\> | да | Подтверждённые сведения и индивидуальный code_status по каждому заявленному коду классификатора (PPT-long-list-record-structure, SRC-018). |
| `included_at` | `string (date-time)` | да | — |
| `last_checked_at` | `string (date-time)` | да | — |
| `updated_at` | `string (date-time)` | да | — |
| `leading_operator_history` | Array\<[LeadingOperatorHistoryEntry](#model-leadingoperatorhistoryentry)\> | да | — |
| `owner_signature` | [OperatorSignature](#model-operatorsignature) | нет | ЭЦП текущего ведущего оператора; обязательна в ответе GET-снимка (Q-020, PPT-exchange-creator-signature). |

<a id="model-longlistrecordpublishedevent"></a>
### `LongListRecordPublishedEvent`

Событие: ведущий оператор включил участника в Long list и разослал запись всем операторам и на спецпортал.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"long_list.record_published"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"long_list_record"` | да | — |
| `entity_id` | [LongListId](#model-longlistid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [LongListRecordPublishedPayload](#model-longlistrecordpublishedpayload) | да | — |

<a id="model-longlistrecordpublishedpayload"></a>
### `LongListRecordPublishedPayload`

Полезная нагрузка события первичного включения участника в Long list ведущим оператором (NC-004#N8, PPT-long-list-record-distribution).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `record` | [LongListRecord](#model-longlistrecord) | да | — |

<a id="model-longlistrecordupdatedevent"></a>
### `LongListRecordUpdatedEvent`

Событие: ведущий оператор обновил подтверждённые сведения, коды КТРУ или даты проверок записи Long list (при исправлении — со ссылкой replaces_operation_id).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"long_list.record_updated"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"long_list_record"` | да | — |
| `entity_id` | [LongListId](#model-longlistid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [LongListRecordUpdatedPayload](#model-longlistrecordupdatedpayload) | да | — |

<a id="model-longlistrecordupdatedpayload"></a>
### `LongListRecordUpdatedPayload`

Полезная нагрузка события обновления сведений или исправления записи Long list (NC-004#N11, NC-004#N12, PPT-exchange-correction-link).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `update_reason` | `string` | да | — |
| `record` | [LongListRecord](#model-longlistrecord) | да | — |

<a id="model-longliststatus"></a>
### `LongListStatus`

Трёхзначный статус в Long list, применяемый на уровне участника целиком и по каждому коду КТРУ (NC-004#N10, SRC-018, Q-018).

**Перечисление (`string`):** `"active"` · `"suspended"` · `"excluded"`

<a id="model-longliststatuschangedevent"></a>
### `LongListStatusChangedEvent`

Событие: ведущий оператор изменил статус участника или его квалификации по коду КТРУ (active / suspended / excluded).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"long_list.status_changed"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"long_list_record"` | да | — |
| `entity_id` | [LongListId](#model-longlistid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [LongListStatusChangedPayload](#model-longliststatuschangedpayload) | да | — |

<a id="model-longliststatuschangedpayload"></a>
### `LongListStatusChangedPayload`

Полезная нагрузка события смены статуса участника и/или отдельных кодов КТРУ в Long list (NC-004#N10, SRC-018).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `long_list_id` | [LongListId](#model-longlistid) | да | — |
| `previous_participant_status` | [LongListStatus](#model-longliststatus) | да | — |
| `new_participant_status` | [LongListStatus](#model-longliststatus) | да | — |
| `changed_codes` | Array\<[LongListCodeStatusChange](#model-longlistcodestatuschange)\> | да | — |
| `reason` | `string` | да | — |
| `record` | [LongListRecord](#model-longlistrecord) | да | — |

<a id="model-longliststatusdescriptor"></a>
### `LongListStatusDescriptor`

Формальное описание правил статуса LongListStatus (RFC-008).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `status` | [LongListStatus](#model-longliststatus) | да | — |
| `is_terminal` | `boolean` | да | — |
| `eligible_for_rating_and_commission` | `boolean` | да | — |
| `allowed_commands` | Array\<[LongListCommandType](#model-longlistcommandtype)\> | да | — |
| `allowed_next_statuses` | Array\<[LongListStatus](#model-longliststatus)\> | да | — |

<a id="model-money"></a>
### `Money`

Денежная сумма без налоговой разбивки: задатки, доп. задатки, сборы РКП, пороги и шаг (SRC-017).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `amount` | [Tiyin](#model-tiyin) | да | — |
| `currency` | [CurrencyCode](#model-currencycode) | да | (default: `"UZS"`) |

<a id="model-officialsignature"></a>
### `OfficialSignature`

ЭЦП должностного лица на публикуемом документе, например председателя комиссии на решении (NC-007#N29).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `role` | `string` | да | — |
| `signer_title` | `string` | нет | — |
| `pkcs7_b64` | `string` | да | — |
| `signed_at` | `string (date-time)` | да | — |

<a id="model-operatorcode"></a>
### `OperatorCode`

Навигационный код оператора площадки; финальные коды протокола согласуются всеми участниками (doc/participants.md).

**Перечисление (`string`):** `"uzex"` · `"ebirja"` · `"hayotbirja"` · `"cooperation"`

<a id="model-operatorinputselection"></a>
### `OperatorInputSelection`

Выбор входного пакета конкретного оператора в едином манифесте расчёта дня после отсечки 02:00 (NC-006#N10, NC-006#N11, PPT-reconciliation-common-input, Q-020).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `operator` | [OperatorCode](#model-operatorcode) | да | — |
| `source_kind` | [RatingMetricsSourceKind](#model-ratingmetricssourcekind) | да | — |
| `selected_rating_day` | [RatingDayId](#model-ratingdayid) | да | — |
| `metrics_operation_id` | [EventId](#model-eventid) | да | — |
| `package_sha256` | `string` | да | — |
| `is_late` | `boolean` | да | — |
| `monthly_late_count` | `integer (int32)` | да | Накопленное число опозданий оператора за текущий месяц; свыше 3 учитывается Агентством (NC-006#N11). (>= 0) |

<a id="model-operatorsignature"></a>
### `OperatorSignature`

ЭЦП оператора, создавшего и подписавшего запись межоператорского обмена (PPT-exchange-creator-signature).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `signer_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `pkcs7_b64` | `string` | да | — |
| `signed_at` | `string (date-time)` | да | — |

<a id="model-organizationref"></a>
### `OrganizationRef`

Срез организации или филиала в межоператорском обмене; одного ИНН недостаточно — два филиала с одним ИНН считаются разными участниками (Q-010, SRC-025).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `inn` | `string` | да | ИНН / STIR организации. |
| `branch_key` | `string` | нет | Канонический ключ филиала в межоператорском обмене ("" для головной организации; таблица сопоставления локальных кодов площадок согласуется в Q-010, SRC-025). |
| `source_operator` | [OperatorCode](#model-operatorcode) | да | Оператор, передавший запись организации. |
| `source_company_id` | `string` | да | Локальный идентификатор записи у оператора-источника. |
| `branches` | Record\<string, `string`\> | да | Карта филиальных кодов записи в пространствах кодов, например xt-code, gnk-code, isugf-code. |
| `title` | `string` | да | Наименование организации или филиала для отображения. |
| `is_resident` | `boolean` | нет | Признак резидента Республики Узбекистан по данным источника. |

<a id="model-overtimereason"></a>
### `OvertimeReason`

Причина сдвига эффективного времени окончания торгов effective_ends_at.

**Перечисление (`string`):** `"anti_sniping_overtime"` · `"pause_compensation"`

<a id="model-participantactiveratingresponse"></a>
### `ParticipantActiveRatingResponse`

Действующие подтверждённые рейтинговые показатели конкретного участника (или филиала при указании branch_key) по его кодам КТРУ для отображения в ЛК любого оператора (NC-006#N12, Q-010).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `inn` | `string` | да | — |
| `branch_key` | `string` | нет | — |
| `effective_rating_day` | [RatingDayId](#model-ratingdayid) | да | — |
| `reconciliation_outcome` | [RatingReconciliationOutcome](#model-ratingreconciliationoutcome) | да | — |
| `rows` | Array\<[ParticipantCodeRatingRow](#model-participantcoderatingrow)\> | да | — |

<a id="model-participantcodecounters"></a>
### `ParticipantCodeCounters`

Явные счётчики участника за 24 месяца в разрезе конкретного кода классификатора КТРУ (NC-005#N6, NC-006#N2, Q-004).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `ktru_code` | [KtruCode](#model-ktrucode) | да | — |
| `expired_contracts_count` | `integer (int32)` | да | Договоры по данному коду КТРУ, срок исполнения которых истёк (знаменатель JSH в K1; NC-005#N6). (>= 0) |
| `completed_contracts_count` | `integer (int32)` | да | Полностью исполненные договоры по данному коду КТРУ (числитель BSH в K1; NC-005#N6). (>= 0) |
| `completed_on_time_contracts_count` | `integer (int32)` | да | (>= 0) |
| `concluded_contracts_count` | `integer (int32)` | да | (>= 0) |
| `terminated_participant_fault_count` | `integer (int32)` | да | (>= 0) |
| `auction_wins_count` | `integer (int32)` | да | (>= 0) |
| `contract_refusals_count` | `integer (int32)` | да | (>= 0) |

<a id="model-participantcoderatingrow"></a>
### `ParticipantCodeRatingRow`

Строка канонической таблицы результатов рейтинга в разрезе (inn, branch_key, ktru_code) (NC-005#N6-N15, NC-006#N3, PPT-rating-identical-result, Q-010, Q-011).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `participant_key` | [CanonicalParticipantKey](#model-canonicalparticipantkey) | да | Канонический ключ участника (inn, branch_key), используемый при сортировке и вычислении table_sha256; два филиала с одним ИНН имеют отдельные строки (Q-010, Q-011, SRC-025). |
| `participant` | [OrganizationRef](#model-organizationref) | да | Отображаемый срез организации для ЛК; локальные поля площадки (source_operator, source_company_id, title) исключаются из расчёта table_sha256 (Q-011). |
| `leading_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `long_list_id` | [LongListId](#model-longlistid) | да | — |
| `ktru_code` | [KtruCode](#model-ktrucode) | да | — |
| `k1` | [CriterionScoreDetail](#model-criterionscoredetail) | да | — |
| `k2` | [CriterionScoreDetail](#model-criterionscoredetail) | да | — |
| `k3` | [CriterionScoreDetail](#model-criterionscoredetail) | да | — |
| `k4` | [CriterionScoreDetail](#model-criterionscoredetail) | да | — |
| `total_score` | `integer (int32)` | да | (>= 0, <= 100) |
| `rating_band` | [RatingScoreBand](#model-ratingscoreband) | да | — |

<a id="model-participantoperatormetrics"></a>
### `ParticipantOperatorMetrics`

Срез сводных показателей одного участника в суточном пакете конкретного оператора до 02:00 (NC-006#N2).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `overall_counters` | [ParticipantOverallCounters](#model-participantoverallcounters) | да | — |
| `code_counters` | Array\<[ParticipantCodeCounters](#model-participantcodecounters)\> | да | — |

<a id="model-participantoutcome"></a>
### `ParticipantOutcome`

Итог участия конкретного поставщика для определения судьбы его задатка у обслуживающего оператора (PPT-bidding-result-per-participant).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `rank` | `integer (int32)` | да | (>= 1) |
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `participant_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `best_bid_id` | `string` | да | — |
| `best_bid_amount` | [PriceMoney](#model-pricemoney) | да | — |
| `is_winner` | `boolean` | да | — |
| `is_runner_up` | `boolean` | да | — |
| `collateral_action` | [CollateralReleaseAction](#model-collateralreleaseaction) | да | — |

<a id="model-participantoverallcounters"></a>
### `ParticipantOverallCounters`

Явные общеорганизационные счётчики участника за 24 месяца у одного оператора без коллизии имён JSH/BSH (NC-005#N8-N13, NC-006#N2, RFC-009).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `expired_completed_contracts_count` | `integer (int32)` | да | Полностью исполненные договоры с истёкшим сроком по всем кодам (знаменатель BSH в общем примере K2; NC-005#N8, N21). (>= 0) |
| `completed_on_time_contracts_count` | `integer (int32)` | да | Договоры, исполненные в установленный срок по всем кодам (числитель OʻSh в K2; NC-005#N8, N21). (>= 0) |
| `concluded_contracts_count` | `integer (int32)` | да | Общее количество договоров, заключённых с участником (знаменатель JSH в K3; NC-005#N10). (>= 0) |
| `terminated_participant_fault_count` | `integer (int32)` | да | Договоры, расторгнутые по вине участника без активного флага is_disputed (числитель BSHa в K3; NC-005#N10, PPT-execution-dispute-flag). (>= 0) |
| `excluded_disputed_terminations_count` | `integer (int32)` | да | Справочно: количество спорных расторжений (is_disputed == true), временно исключённых из K3 (NC-011#N13). (>= 0) |
| `auction_wins_count` | `integer (int32)` | да | Общее количество признаний участника победителем (знаменатель GʻTH в K4; NC-005#N12). (>= 0) |
| `contract_refusals_count` | `integer (int32)` | да | Количество отказов от заключения договора после победы (числитель BTH в K4; NC-011#N6, NC-005#N12). (>= 0) |

<a id="model-participantsignature"></a>
### `ParticipantSignature`

ЭЦП уполномоченного представителя участника или заказчика.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `signer_inn` | `string` | да | — |
| `signer_pinfl` | `string` | нет | — |
| `pkcs7_b64` | `string` | да | — |
| `signed_at` | `string (date-time)` | да | — |

<a id="model-pausereason"></a>
### `PauseReason`

Причина перевода идущего аукциона в статус paused.

**Перечисление (`string`):** `"non_working_hours"` · `"administrative_freeze"`

<a id="model-portalprequalificationcommandtype"></a>
### `PortalPrequalificationCommandType`

Типы команд, направляемых операторами на специальный информационный портал (RFC-008, Q-006).

**Перечисление (`string`):** `"commission.submit_operator_note"` · `"short_list.submit_appeal"`

<a id="model-portalsignature"></a>
### `PortalSignature`

ЭЦП специального информационного портала на исходящем событии комиссии или Short list (Q-006, NC-007#N15).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `signer` | `"special_portal"` | да | — |
| `pkcs7_b64` | `string` | да | — |
| `signed_at` | `string (date-time)` | да | — |

<a id="model-prequalificationeventtype"></a>
### `PrequalificationEventType`

Полный перечень типов вебхук-событий контура предотбора: Long list, комиссия и Short list (RFC-008).

**Перечисление (`string`):** `"long_list.record_published"` · `"long_list.record_updated"` · `"long_list.status_changed"` · `"long_list.issue_reported"` · `"long_list.issue_resolved"` · `"long_list.leading_operator_transferred"` · `"commission.session_opened"` · `"commission.decision_published"` · `"short_list.admission_updated"`

<a id="model-pricemoney"></a>
### `PriceMoney`

Ценовая сумма с разбивкой НДС в тийинах; инвариант: with_nds == without_nds + (nds_amount ?? 0). Все ценовые правила спецаукциона (сравнение ставок, скидка >= 20 %, задаток 3 %, сбор 0,5 %, порог покрытия) считаются по with_nds (SRC-017, Q-027).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `currency` | [CurrencyCode](#model-currencycode) | да | (default: `"UZS"`) |
| `without_nds` | [Tiyin](#model-tiyin) | да | Сумма без НДС в тийинах. |
| `with_nds` | [Tiyin](#model-tiyin) | да | Итоговая сумма с учётом НДС в тийинах (при nds_amount == null равна without_nds). |
| `nds_amount` | [Tiyin](#model-tiyin) \| `null` | да | Сумма НДС в тийинах; null — если операция или участник без НДС (неплательщик / освобождение). |
| `nds_rate` | `number (decimal)` \| `null` | да | Ставка НДС в процентах (например 12 или 0); null — если без НДС. |

<a id="model-publicbidentry"></a>
### `PublicBidEntry`

Запись принятого ценового предложения: обезличена во время торгов и раскрыта после completed (NC-009#N7, NC-009#N14).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `bid_id` | `string` | да | — |
| `sequence_no` | `integer (int32)` | да | Единый порядковый номер принятой ставки в книге мастера без совпадения мест (PPT-bidding-single-order). (>= 1) |
| `bid_amount` | [PriceMoney](#model-pricemoney) | да | — |
| `discount_percent` | `number (decimal)` | да | — |
| `accepted_at_master` | `string (date-time)` | да | Момент регистрации предложения в системе мастера, определяющий приоритет (NC-009#N7, NC-009#N9). |
| `participant_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `participation_token` | `string` | да | Обезличенный идентификатор участия для сверки оператором своей ставки без раскрытия ИНН конкурентам. |
| `disclosed_participant` | [OrganizationRef](#model-organizationref) | нет | Заполняется только после перехода аукциона в статус completed (NC-009#N14, NC-009#N15). |

<a id="model-ratingdailymetricsid"></a>
### `RatingDailyMetricsId`

Глобально уникальный идентификатор суточного пакета сводных счётчиков конкретного оператора в формате <YYYY-MM-DD>:<operator> (например 2027-02-09:hayotbirja); позволяет вести единый ключ потока вебхуков (entity_type, entity_id) без участия sender (NC-006#N2, RFC-011, SRC-025).

**Тип:** `string` (pattern: `^[0-9]{4}-[0-9]{2}-[0-9]{2}:(uzex|ebirja|hayotbirja|cooperation)$`)

<a id="model-ratingdayid"></a>
### `RatingDayId`

Дата расчётного суточного цикла рейтинга в формате YYYY-MM-DD (NC-006#N2-N6, RFC-009, Q-019).

**Тип:** `string` (pattern: `^[0-9]{4}-[0-9]{2}-[0-9]{2}$`)

<a id="model-ratingdaystatus"></a>
### `RatingDayStatus`

Статус суточного цикла расчёта и сверки рейтинга (02:00 -> 04:00 -> 05:00 -> 06:00; NC-006#N2-N6).

**Перечисление (`string`):** `"collecting_metrics"` · `"calculating_scores"` · `"reconciling_checksums"` · `"published"`

<a id="model-ratingeventtype"></a>
### `RatingEventType`

Перечень типов вебхук-событий ежесуточного расчёта и сверки рейтинга (NC-006#N2-N10, RFC-009).

**Перечисление (`string`):** `"rating.daily_metrics_published"` · `"rating.input_manifest_locked"` · `"rating.reconciliation_completed"`

<a id="model-ratingmetricssourcekind"></a>
### `RatingMetricsSourceKind`

Источник пакета сводных показателей оператора в манифесте суточного расчёта после отсечки 02:00 (NC-006#N2, NC-006#N10, PPT-reconciliation-common-input).

**Перечисление (`string`):** `"fresh_today"` · `"previous_day_fallback"`

<a id="model-ratingreconciliationcompletedevent"></a>
### `RatingReconciliationCompletedEvent`

Событие спецпортала (к 06:00): опубликован итог сверки контрольных сумм (4/4, большинство 3/4 или результаты предыдущего дня).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события спецпортала (Q-020). |
| `kind` | `"event"` | да | — |
| `type` | `"rating.reconciliation_completed"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | `"special_portal"` | да | — |
| `entity_type` | `"rating_day"` | да | — |
| `entity_id` | [RatingDayId](#model-ratingdayid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `portal_signature` | [PortalSignature](#model-portalsignature) | да | — |
| `payload` | [RatingReconciliationCompletedPayload](#model-ratingreconciliationcompletedpayload) | да | — |

<a id="model-ratingreconciliationcompletedpayload"></a>
### `RatingReconciliationCompletedPayload`

Полезная нагрузка события завершения сверки контрольных сумм таблиц рейтинга к 05:00–06:00 (NC-006#N5-N9, PPT-reconciliation-outcome-known).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `report` | [RatingReconciliationReport](#model-ratingreconciliationreport) | да | — |

<a id="model-ratingreconciliationoutcome"></a>
### `RatingReconciliationOutcome`

Исход сверки контрольных сумм таблиц рейтинга специальным порталом до 05:00 (NC-006#N5-N9, PPT-reconciliation-outcome-known).

**Перечисление (`string`):** `"confirmed_unanimous"` · `"provisional_majority"` · `"fallback_previous_day"`

<a id="model-ratingreconciliationreport"></a>
### `RatingReconciliationReport`

Итоговый протокол сверки контрольных сумм таблиц рейтинга специальным порталом к 05:00–06:00 (NC-006#N5-N9, PPT-reconciliation-outcome-known, Q-020).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `rating_day` | [RatingDayId](#model-ratingdayid) | да | — |
| `state_version` | `integer (int64)` | нет | (>= 1) |
| `outcome` | [RatingReconciliationOutcome](#model-ratingreconciliationoutcome) | да | — |
| `effective_rating_day` | [RatingDayId](#model-ratingdayid) | да | Дата таблицы, действующей с 06:00 (равна вчерашнему подтверждённому дню при fallback_previous_day; NC-006#N9). |
| `effective_table_sha256` | `string` | да | — |
| `effective_table_url` | `string (uri)` | да | HTTPS-ссылка для скачивания канонической таблицы, признанной действующей (единогласие, большинство или предыдущий день). |
| `matching_operators` | Array\<[OperatorCode](#model-operatorcode)\> | да | — |
| `mismatching_operators` | Array\<[OperatorCode](#model-operatorcode)\> | да | — |
| `missing_checksum_operators` | Array\<[OperatorCode](#model-operatorcode)\> | да | — |
| `remediation_due_at` | `string (date-time)` | нет | Срок 1 рабочий день для операторов из mismatching_operators на выявление и устранение расхождения (NC-006#N8). |
| `reconciled_at` | `string (date-time)` | да | — |
| `publish_at` | `string (date-time)` | да | — |
| `portal_signature` | [PortalSignature](#model-portalsignature) | нет | ЭЦП специального портала; обязательна в ответе GET-снимка (Q-020). |

<a id="model-ratingresulttable"></a>
### `RatingResultTable`

Каноническая таблица результатов расчёта рейтинга за сутки, от которой берётся контрольная сумма SHA-256 (NC-006#N3, NC-006#N4, Q-011, Q-020).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `rating_day` | [RatingDayId](#model-ratingdayid) | да | — |
| `manifest_operation_id` | [EventId](#model-eventid) | да | — |
| `calculation_rules_version` | `string` | да | Идентификатор версии правил округления, полуинтервалов и канонизации хеша (открыты в Q-004, Q-011). |
| `table_sha256` | `string` | да | — |
| `rows` | Array\<[ParticipantCodeRatingRow](#model-participantcoderatingrow)\> | да | — |
| `owner_signature` | [OperatorSignature](#model-operatorsignature) | нет | ЭЦП владельца таблицы; обязательна в ответе GET-снимка (Q-020). |

<a id="model-ratingscoreband"></a>
### `RatingScoreBand`

Диапазон подтверждённого рейтингового балла для правил автоисхода комиссии (NC-005#N15, NC-007#N26, NC-007#N27).

**Перечисление (`string`):** `"score_60_plus"` · `"score_40_59"` · `"below_40"`

<a id="model-releasecollaterallockcommand"></a>
### `ReleaseCollateralLockCommand`

[ЗАГОТОВКА до Q-002] Команда ведущего оператора участника мастеру на освобождение ранее заявленной предблокировки задатка (Q-002, Q-028).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `kind` | `"command"` | да | — |
| `type` | `"auction.release_collateral_lock"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [ReleaseCollateralLockPayload](#model-releasecollaterallockpayload) | да | — |

<a id="model-releasecollaterallockpayload"></a>
### `ReleaseCollateralLockPayload`

[ЗАГОТОВКА до Q-002] Данные команды снятия предварительной блокировки задатка участника, не участвующего в лидерстве (доступна в announced, bidding; Q-002, Q-026, Q-028).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `collateral_lock_ref` | `string` | да | — |
| `reason` | `string` | нет | — |

<a id="model-releasecollaterallockresult"></a>
### `ReleaseCollateralLockResult`

Результат обработки команды ReleaseCollateralLockCommand мастером.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `collateral_lock_ref` | `string` | да | — |
| `released` | `boolean` | да | — |
| `decided_at_master` | `string (date-time)` | да | — |
| `rejection_message` | `string` | нет | — |

<a id="model-reportcollateralstatuscommand"></a>
### `ReportCollateralStatusCommand`

Команда оператора участника мастеру о блокировке или увеличении обеспечения участника (HTTPS POST).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `kind` | `"command"` | да | — |
| `type` | `"auction.report_collateral_status"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [ReportCollateralStatusPayload](#model-reportcollateralstatuspayload) | да | — |

<a id="model-reportcollateralstatuspayload"></a>
### `ReportCollateralStatusPayload`

Данные команды подтверждения блокировки задатка и сбора участника в РКП его ведущего оператора (sender обязан совпадать с leading_operator участника в Long list; NC-010#N6, N10, Q-026, Q-027).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `shortlist_admission_ref` | [ShortListAdmissionId](#model-shortlistadmissionid) | да | — |
| `collateral_lock_ref` | `string` | да | — |
| `collateral_status` | `"locked"` \| `"additional_locked"` | да | — |
| `locked_fee_amount` | [Money](#model-money) | да | — |
| `locked_base_collateral_amount` | [Money](#model-money) | да | — |
| `locked_additional_collateral_amount` | [Money](#model-money) | нет | — |
| `covered_min_bid_price` | [Money](#model-money) | да | Минимальный порог цены ставки с НДС (bid_amount.with_nds), который покрывает заблокированный базовый и дополнительный задаток (NC-010#N7, N11, Q-027). |
| `locked_at` | `string (date-time)` | да | — |

<a id="model-reportcollateralstatusresult"></a>
### `ReportCollateralStatusResult`

Результат обработки команды ReportCollateralStatusCommand мастером.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `collateral_lock_ref` | `string` | да | — |
| `accepted` | `boolean` | да | — |
| `covered_min_bid_price` | [Money](#model-money) | да | — |
| `recorded_at_master` | `string (date-time)` | да | — |

<a id="model-reportexecutionrecorderrorcommand"></a>
### `ReportExecutionRecordErrorCommand`

Команда оператора участника оператору договора об ошибке в сведениях исполнения договора (HTTPS POST).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `kind` | `"command"` | да | — |
| `type` | `"contract.report_execution_error"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"contract_record"` | да | — |
| `entity_id` | [ContractId](#model-contractid) | да | — |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [ReportExecutionRecordErrorPayload](#model-reportexecutionrecorderrorpayload) | да | — |

<a id="model-reportexecutionrecorderrorpayload"></a>
### `ReportExecutionRecordErrorPayload`

Данные команды обращения участника к оператору, зафиксировавшему неверные сведения об исполнении договора (срок ответа — 5 р.д.; NC-006#N13, NC-006#N14).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `contract_id` | [ContractId](#model-contractid) | да | — |
| `target_operation_id` | [EventId](#model-eventid) | да | — |
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `claim_text` | `string` | да | — |
| `supporting_documents` | Array\<[DocumentRef](#model-documentref)\> | нет | — |
| `submitted_at_operator` | `string (date-time)` | да | — |
| `participant_signature` | [ParticipantSignature](#model-participantsignature) | да | — |

<a id="model-reportexecutionrecorderrorresult"></a>
### `ReportExecutionRecordErrorResult`

Результат регистрации обращения участника об ошибке в сведениях исполнения договора (ответ за 5 р.д.; NC-006#N14).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `appeal_id` | `string` | да | — |
| `contract_id` | [ContractId](#model-contractid) | да | — |
| `response_due_at` | `string (date-time)` | да | — |
| `recorded_at_operator` | `string (date-time)` | да | — |

<a id="model-reportlonglistissuecommand"></a>
### `ReportLongListIssueCommand`

Команда оператора ведущему оператору и специальному порталу о выявленных неверных сведениях в записи Long list (HTTPS POST, Q-025).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `kind` | `"command"` | да | — |
| `type` | `"long_list.report_issue"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"long_list_record"` | да | — |
| `entity_id` | [LongListId](#model-longlistid) | да | — |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [ReportLongListIssuePayload](#model-reportlonglistissuepayload) | да | — |

<a id="model-reportlonglistissuepayload"></a>
### `ReportLongListIssuePayload`

Данные команды другого оператора о выявленных неверных сведениях в записи Long list; направляется одновременно ведущему оператору и на спецпортал, срок 3 р.д. отсчитывается от регистрации на портале (NC-004#N13, Q-025).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `long_list_id` | [LongListId](#model-longlistid) | да | — |
| `target_operation_id` | [EventId](#model-eventid) | да | Идентификатор event_id оспариваемой версии записи Long list (PPT-long-list-error-report, Q-020). |
| `target_state_version` | `integer (int64)` | да | (>= 1) |
| `ktru_code` | [KtruCode](#model-ktrucode) | нет | — |
| `claim_text` | `string` | да | — |
| `evidence_documents` | Array\<[DocumentRef](#model-documentref)\> | нет | — |

<a id="model-reportlonglistissueresult"></a>
### `ReportLongListIssueResult`

Результат приёма сообщения об ошибке (срок ответа ведущего оператора — 3 рабочих дня от регистрации на спецпортале; NC-004#N14, Q-025).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `issue_id` | `string` | да | — |
| `long_list_id` | [LongListId](#model-longlistid) | да | — |
| `status` | `"open"` | да | — |
| `response_due_at` | `string (date-time)` | да | — |
| `recorded_at` | `string (date-time)` | да | — |

<a id="model-requestleadingoperatortransfercommand"></a>
### `RequestLeadingOperatorTransferCommand`

Команда нового ведущего оператора текущему ведущему оператору на смену ведущего оператора участника (HTTPS POST).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `kind` | `"command"` | да | — |
| `type` | `"long_list.request_leading_transfer"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"long_list_record"` | да | — |
| `entity_id` | [LongListId](#model-longlistid) | да | — |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [RequestLeadingOperatorTransferPayload](#model-requestleadingoperatortransferpayload) | да | — |

<a id="model-requestleadingoperatortransferpayload"></a>
### `RequestLeadingOperatorTransferPayload`

Данные команды нового выбранного оператора текущему ведущему оператору на передачу записи Long list с полной историей; запрещено при наличии активного заблокированного задатка участника в торгах (NC-004#N15, Q-009, Q-026).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `long_list_id` | [LongListId](#model-longlistid) | да | — |
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `current_leading_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `new_leading_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `requested_at_operator` | `string (date-time)` | да | — |
| `statement_document` | [DocumentRef](#model-documentref) | нет | — |
| `participant_signature` | [ParticipantSignature](#model-participantsignature) | да | ЭЦП уполномоченного лица участника, подтверждающая самостоятельный выбор нового ведущего оператора (NC-004#N2, NC-004#N15). |

<a id="model-requestleadingoperatortransferresult"></a>
### `RequestLeadingOperatorTransferResult`

Результат передачи записи Long list новому ведущему оператору.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `long_list_id` | [LongListId](#model-longlistid) | да | — |
| `transferred` | `boolean` | да | — |
| `previous_leading_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `new_leading_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `new_state_version` | `integer (int64)` | да | (>= 1) |
| `history_url` | `string (uri)` | да | — |
| `history_sha256` | `string` | да | — |
| `transferred_at` | `string (date-time)` | да | — |

<a id="model-shortlistadmission"></a>
### `ShortListAdmission`

Запись допуска участника в отобранном списке (Short list) на специальном портале в разрезе участник × код КТРУ (NC-007#N1, NC-007#N4, Q-006, Q-013).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `admission_id` | [ShortListAdmissionId](#model-shortlistadmissionid) | да | Идентификатор записи допуска, передаваемый как shortlist_admission_ref при подаче ставки в аукционе (PPT-short-list-admission-check). |
| `state_version` | `integer (int64)` | да | (>= 1) |
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `leading_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `long_list_id` | [LongListId](#model-longlistid) | да | — |
| `ktru_code` | [KtruCode](#model-ktrucode) | да | — |
| `status` | [ShortListStatus](#model-shortliststatus) | да | — |
| `basis` | [ShortListDecisionBasis](#model-shortlistdecisionbasis) | да | — |
| `last_decision_id` | `string` | нет | — |
| `last_session_id` | [CommissionSessionId](#model-commissionsessionid) | нет | — |
| `included_at` | `string (date-time)` | да | — |
| `updated_at` | `string (date-time)` | да | — |
| `valid_until_review_at` | `string (date-time)` | нет | — |
| `status_reason` | `string` | нет | — |
| `portal_signature` | [PortalSignature](#model-portalsignature) | нет | ЭЦП специального портала; обязательна в ответе GET-снимка (Q-020). |

<a id="model-shortlistadmissionid"></a>
### `ShortListAdmissionId`

Глобальный идентификатор записи допуска участника в Short list по коду КТРУ (RFC-008, Q-006, Q-013).

**Тип:** `string` (minLength: `3`)

<a id="model-shortlistadmissionlistresponse"></a>
### `ShortListAdmissionListResponse`

Страница реестра записей допуска Short list (GET /v1/short-list).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `items` | Array\<[ShortListAdmission](#model-shortlistadmission)\> | да | — |
| `total` | `integer (int32)` | да | — |
| `limit` | `integer (int32)` | да | — |
| `offset` | `integer (int32)` | да | — |

<a id="model-shortlistadmissionupdatedevent"></a>
### `ShortListAdmissionUpdatedEvent`

Событие спецпортала: обновлён статус допуска участника в Short list (active / suspended / excluded) в разрезе участник × код КТРУ.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события спецпортала (Q-020). |
| `kind` | `"event"` | да | — |
| `type` | `"short_list.admission_updated"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | `"special_portal"` | да | — |
| `entity_type` | `"short_list_admission"` | да | — |
| `entity_id` | [ShortListAdmissionId](#model-shortlistadmissionid) | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `portal_signature` | [PortalSignature](#model-portalsignature) | да | — |
| `payload` | [ShortListAdmissionUpdatedPayload](#model-shortlistadmissionupdatedpayload) | да | — |

<a id="model-shortlistadmissionupdatedpayload"></a>
### `ShortListAdmissionUpdatedPayload`

Полезная нагрузка события создания или обновления записи допуска участника в Short list по коду КТРУ (NC-007#N4, PPT-short-list-admission-check, Q-006).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `previous_status` | [ShortListStatus](#model-shortliststatus) | нет | — |
| `admission` | [ShortListAdmission](#model-shortlistadmission) | да | — |

<a id="model-shortlistdecisionbasis"></a>
### `ShortListDecisionBasis`

Основание установления текущего статуса записи ShortListAdmission (RFC-008).

**Перечисление (`string`):** `"commission_vote"` · `"auto_no_decision_60_plus"` · `"commission_exclusion"` · `"long_list_status_sync"` · `"appeal_resolution"`

<a id="model-shortliststatus"></a>
### `ShortListStatus`

Статус записи допуска участника в Short list по коду КТРУ (NC-007#N1, NC-007#N4, PPT-short-list-admission-check).

**Перечисление (`string`):** `"active"` · `"suspended"` · `"excluded"`

<a id="model-shortliststatusdescriptor"></a>
### `ShortListStatusDescriptor`

Формальное описание правил статуса ShortListStatus для проверки допуска к торгам.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `status` | [ShortListStatus](#model-shortliststatus) | да | — |
| `allows_auction_bidding` | `boolean` | да | — |
| `allowed_next_statuses` | Array\<[ShortListStatus](#model-shortliststatus)\> | да | — |

<a id="model-specialauction"></a>
### `SpecialAuction`

Полная межоператорская схема сущности «Специальный аукцион» (RFC-007).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `master_operator` | [OperatorCode](#model-operatorcode) | да | Оператор площадки создания — единственный мастер этого аукциона (ADR-007, PPT-roles-main-operator-known). |
| `state_version` | `integer (int64)` | да | (>= 1) |
| `status` | [AuctionStatus](#model-auctionstatus) | да | — |
| `customer` | [OrganizationRef](#model-organizationref) | да | Государственный заказчик из перечня 21 предприятия (NC-001#N6). |
| `title` | `string` | да | — |
| `ktru_codes` | Array\<[KtruCode](#model-ktrucode)\> | да | — |
| `items` | Array\<[AuctionItem](#model-auctionitem)\> | да | — |
| `execution_place` | `string` | да | — |
| `execution_term` | `string` | да | — |
| `tech_task_documents` | Array\<[DocumentRef](#model-documentref)\> | да | — |
| `draft_contract_document` | [DocumentRef](#model-documentref) | да | — |
| `additional_terms` | `string` | нет | — |
| `financial_terms` | [AuctionFinancialTerms](#model-auctionfinancialterms) | да | — |
| `schedule` | [AuctionSchedule](#model-auctionschedule) | да | — |
| `current_lowest_price` | [PriceMoney](#model-pricemoney) | нет | Текущая наименьшая принятая цена; до первой ставки отсутствует, равна лучшей ставке в ходе торгов (PPT-bidding-current-price-shared). |
| `leading_bid` | [PublicBidEntry](#model-publicbidentry) | нет | — |
| `unique_bidders_count` | `integer (int32)` | да | Число уникальных участников, подавших хотя бы одну принятую ставку; для состоявшегося аукциона требуется >= 2 (NC-009#N2). (>= 0) |
| `accepted_bids_count` | `integer (int32)` | да | (>= 0) |
| `result` | [AuctionResult](#model-auctionresult) | нет | — |
| `cancellation` | [AuctionCancellationInfo](#model-auctioncancellationinfo) | нет | — |
| `previous_auction_id` | [AuctionId](#model-auctionid) | нет | [ЗАГОТОВКА до Q-005] Ссылка на прежний несостоявшийся аукцион при повторном/продлённом раунде (Q-024, Q-028). |
| `master_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `updated_at` | `string (date-time)` | да | — |

<a id="model-specialauctionlistitem"></a>
### `SpecialAuctionListItem`

Краткая строка каталога аукционов для списков и индекса обнаружения (RFC-001).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `master_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `state_version` | `integer (int64)` | да | — |
| `status` | [AuctionStatus](#model-auctionstatus) | да | — |
| `customer` | [OrganizationRef](#model-organizationref) | да | — |
| `title` | `string` | да | — |
| `ktru_codes` | Array\<[KtruCode](#model-ktrucode)\> | да | — |
| `start_price` | [PriceMoney](#model-pricemoney) | да | — |
| `current_lowest_price` | [PriceMoney](#model-pricemoney) | нет | — |
| `bidding_starts_at` | `string (date-time)` | да | — |
| `effective_ends_at` | `string (date-time)` | да | — |
| `unique_bidders_count` | `integer (int32)` | да | — |
| `updated_at` | `string (date-time)` | да | — |

<a id="model-specialauctionlistresponse"></a>
### `SpecialAuctionListResponse`

Постраничная выдача списка специальных аукционов.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `items` | Array\<[SpecialAuctionListItem](#model-specialauctionlistitem)\> | да | — |
| `total` | `integer (int32)` | да | — |
| `limit` | `integer (int32)` | да | — |
| `offset` | `integer (int32)` | да | — |

<a id="model-submitbidcommand"></a>
### `SubmitBidCommand`

Команда оператора участника мастеру на подачу ценового предложения (HTTPS POST).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `kind` | `"command"` | да | — |
| `type` | `"auction.submit_bid"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"special_auction"` | да | — |
| `entity_id` | [AuctionId](#model-auctionid) | да | — |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [SubmitBidPayload](#model-submitbidpayload) | да | — |

<a id="model-submitbidpayload"></a>
### `SubmitBidPayload`

Данные команды подачи ценового предложения участника через его ведущего оператора мастеру (только в статусе bidding; sender обязан совпадать с leading_operator участника; сравнение по bid_amount.with_nds; NC-009#N4-N6, Q-026, Q-027).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `participant` | [OrganizationRef](#model-organizationref) | да | Идентичность участника для различения одного и двух участников мастером (PPT-bidding-participant-identity). |
| `shortlist_admission_ref` | [ShortListAdmissionId](#model-shortlistadmissionid) | да | Ссылка на действующую запись допуска участника в Short list по коду закупки (PPT-short-list-admission-check, Q-013, RFC-008). |
| `collateral_lock_ref` | `string` | да | Ссылка на активную блокировку задатка (и доп. задатка при скидке >= 20 % от start_price.with_nds) у ведущего оператора участника (NC-010#N6, N7, Q-027). |
| `bid_amount` | [PriceMoney](#model-pricemoney) | да | Общая предложенная цена по аукциону с разбивкой НДС участника; сравнение и пороги считаются по with_nds (NC-009#N4, N5, Q-027). |
| `item_prices` | Array\<[BidItemPrice](#model-biditemprice)\> | нет | — |
| `expected_current_lowest_price` | [PriceMoney](#model-pricemoney) | нет | Опциональная ожидаемая текущая цена для защиты от гонки при одновременном снижении. |
| `submitted_at_operator` | `string (date-time)` | да | — |
| `participant_signature` | [ParticipantSignature](#model-participantsignature) | да | — |

<a id="model-submitbidresult"></a>
### `SubmitBidResult`

Предметный результат обработки команды SubmitBidCommand мастером.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `accepted` | `boolean` | да | — |
| `state_version` | `integer (int64)` | да | — |
| `accepted_bid` | [PublicBidEntry](#model-publicbidentry) | нет | — |
| `effective_ends_at` | `string (date-time)` | нет | — |
| `rejection_code` | [BidRejectionCode](#model-bidrejectioncode) | нет | — |
| `rejection_message` | `string` | нет | — |

<a id="model-submitcommissionoperatornotecommand"></a>
### `SubmitCommissionOperatorNoteCommand`

Команда оператора специальному информационному порталу на добавление справки в материалы сессии комиссии (HTTPS POST).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `kind` | `"command"` | да | — |
| `type` | `"commission.submit_operator_note"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"commission_session"` | да | — |
| `entity_id` | [CommissionSessionId](#model-commissionsessionid) | да | — |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [SubmitCommissionOperatorNotePayload](#model-submitcommissionoperatornotepayload) | да | — |

<a id="model-submitcommissionoperatornotepayload"></a>
### `SubmitCommissionOperatorNotePayload`

Данные команды оператора на внесение дополнительной справки или заключения в кабинет комиссии в течение 3 р.д. (NC-007#N18, NC-007#N19).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `session_id` | [CommissionSessionId](#model-commissionsessionid) | да | — |
| `agenda_item_id` | `string` | да | — |
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `ktru_code` | [KtruCode](#model-ktrucode) | да | — |
| `note_kind` | [CommissionOperatorNoteKind](#model-commissionoperatornotekind) | да | — |
| `summary_text` | `string` | да | — |
| `attachments` | Array\<[DocumentRef](#model-documentref)\> | нет | — |

<a id="model-submitcommissionoperatornoteresult"></a>
### `SubmitCommissionOperatorNoteResult`

Результат приёма справки оператора кабинетом комиссии на специальном портале.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `note_id` | `string` | да | — |
| `session_id` | [CommissionSessionId](#model-commissionsessionid) | да | — |
| `agenda_item_id` | `string` | да | — |
| `accepted` | `boolean` | да | — |
| `recorded_at_portal` | `string (date-time)` | да | — |

<a id="model-submitratingchecksumcommand"></a>
### `SubmitRatingChecksumCommand`

Команда оператора специальному порталу на сдачу контрольной суммы суточной таблицы рейтинга до 04:00 (HTTPS POST).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `kind` | `"command"` | да | — |
| `type` | `"rating.submit_checksum"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"rating_day"` | да | — |
| `entity_id` | [RatingDayId](#model-ratingdayid) | да | — |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [SubmitRatingChecksumPayload](#model-submitratingchecksumpayload) | да | — |

<a id="model-submitratingchecksumpayload"></a>
### `SubmitRatingChecksumPayload`

Данные команды оператора специальному порталу с контрольной суммой SHA-256 и ссылкой на рассчитанную таблицу рейтинга до 04:00 (NC-006#N3, NC-006#N4, Q-004, Q-011).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `rating_day` | [RatingDayId](#model-ratingdayid) | да | — |
| `manifest_operation_id` | [EventId](#model-eventid) | да | — |
| `calculation_rules_version` | `string` | да | — |
| `row_count` | `integer (int32)` | да | (>= 0) |
| `table_sha256` | `string` | да | — |
| `result_table_url` | `string (uri)` | да | HTTPS-ссылка на неизменяемый снимок таблицы результатов у оператора для получения таблицы большинства порталом (RFC-009). |
| `calculated_at` | `string (date-time)` | да | — |

<a id="model-submitratingchecksumresult"></a>
### `SubmitRatingChecksumResult`

Результат приёма контрольной суммы таблицы рейтинга специальным порталом.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `rating_day` | [RatingDayId](#model-ratingdayid) | да | — |
| `operator` | [OperatorCode](#model-operatorcode) | да | — |
| `accepted` | `boolean` | да | — |
| `received_before_deadline` | `boolean` | да | — |
| `recorded_at_portal` | `string (date-time)` | да | — |

<a id="model-submitshortlistappealcommand"></a>
### `SubmitShortListAppealCommand`

[ЗАГОТОВКА до Q-005] Команда оператора специальному порталу на регистрацию возражения участника по решению комиссии (Q-005, Q-028, NC-007#N33).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `kind` | `"command"` | да | — |
| `type` | `"short_list.submit_appeal"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"short_list_admission"` | да | — |
| `entity_id` | [ShortListAdmissionId](#model-shortlistadmissionid) | да | — |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [SubmitShortListAppealPayload](#model-submitshortlistappealpayload) | да | — |

<a id="model-submitshortlistappealpayload"></a>
### `SubmitShortListAppealPayload`

[ЗАГОТОВКА до Q-005] Данные команды подачи возражения участника на решение комиссии через его оператора — порядок прил. 7 отсутствует (NC-007#N33, Q-005, Q-028).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `decision_id` | `string` | да | — |
| `admission_id` | [ShortListAdmissionId](#model-shortlistadmissionid) | нет | — |
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `ktru_code` | [KtruCode](#model-ktrucode) | да | — |
| `appeal_text` | `string` | да | — |
| `supporting_documents` | Array\<[DocumentRef](#model-documentref)\> | нет | — |
| `submitted_at_operator` | `string (date-time)` | да | — |
| `participant_signature` | [ParticipantSignature](#model-participantsignature) | да | — |

<a id="model-submitshortlistappealresult"></a>
### `SubmitShortListAppealResult`

[ЗАГОТОВКА до Q-005] Результат регистрации возражения участника на специальном портале (Q-005, Q-028).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `appeal_id` | `string` | да | — |
| `decision_id` | `string` | да | — |
| `accepted` | `boolean` | да | — |
| `recorded_at_portal` | `string (date-time)` | да | — |

<a id="model-submitterminationexplanationcommand"></a>
### `SubmitTerminationExplanationCommand`

Команда оператора участника оператору договора на фиксацию пояснения участника по расторжению (HTTPS POST, открыта развилка Q-016).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `kind` | `"command"` | да | — |
| `type` | `"contract.submit_termination_explanation"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"contract_record"` | да | — |
| `entity_id` | [ContractId](#model-contractid) | да | — |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [SubmitTerminationExplanationPayload](#model-submitterminationexplanationpayload) | да | — |

<a id="model-submitterminationexplanationpayload"></a>
### `SubmitTerminationExplanationPayload`

Данные команды оператора участника оператору договора о внесении пояснения участника по расторжению за 5 р.д. (NC-011#N12, NC-011#N13, Q-016).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `contract_id` | [ContractId](#model-contractid) | да | — |
| `termination_operation_id` | [EventId](#model-eventid) | да | — |
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `explanation_text` | `string` | да | — |
| `disputes_fault` | `boolean` | да | Если true, участник оспаривает вину при расторжении -> договор должен получить флаг is_disputed = true (NC-011#N13, PPT-execution-dispute-flag). |
| `supporting_documents` | Array\<[DocumentRef](#model-documentref)\> | нет | — |
| `submitted_at_operator` | `string (date-time)` | да | — |
| `participant_signature` | [ParticipantSignature](#model-participantsignature) | да | — |

<a id="model-submitterminationexplanationresult"></a>
### `SubmitTerminationExplanationResult`

Результат регистрации пояснения участника по расторжению договора.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `contract_id` | [ContractId](#model-contractid) | да | — |
| `accepted` | `boolean` | да | — |
| `is_disputed` | `boolean` | да | — |
| `recorded_at_operator` | `string (date-time)` | да | — |

<a id="model-tiyin"></a>
### `Tiyin`

Целое количество тийинов (int64 >= 0, 1 UZS = 100 тийинов; SRC-017).

**Тип:** `integer (int64)` (format: `int64`, minimum: `0`)

<a id="model-webhookack"></a>
### `WebhookAck`

Подтверждение приёмки вебхук-события получателем по потоку (entity_type, entity_id) и state_version (HTTP 200 OK, ADR-006, RFC-011, Q-020, SRC-025).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `receiver` | [ExchangeActorCode](#model-exchangeactorcode) | да | — |
| `event_id` | [EventId](#model-eventid) | да | — |
| `sender` | [ExchangeActorCode](#model-exchangeactorcode) | да | — |
| `entity_type` | `string` | да | — |
| `entity_id` | `string` | да | — |
| `state_version` | `integer (int64)` | да | (>= 1) |
| `status` | `"applied"` \| `"stale_ignored"` \| `"resync_triggered"` | да | applied — версия == local+1 применена; stale_ignored — версия <= local (дубль или опоздавший вебхук); resync_triggered — версия > local+1, запущен дозапрос пропущенных записей since_version (Q-020). |
| `received_at` | `string (date-time)` | да | — |

<a id="model-winnercontractrefusalrecord"></a>
### `WinnerContractRefusalRecord`

Сведения об отказе победителя от заключения договора после завершения аукциона — вход для K4 и переход права договора к 2-му участнику в контуре договора (NC-011#N6, NC-005#N12, Q-024).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `refusal_id` | `string` | да | — |
| `state_version` | `integer (int64)` | нет | (>= 1) |
| `auction_id` | [AuctionId](#model-auctionid) | да | — |
| `lot_id` | `string` | нет | Локальный или внешний идентификатор лота, упомянутый в норме (NC-011#N6, Q-007). |
| `recording_operator` | [OperatorCode](#model-operatorcode) | да | — |
| `participant` | [OrganizationRef](#model-organizationref) | да | — |
| `participant_operator` | [OperatorCode](#model-operatorcode) | нет | — |
| `ktru_code` | [KtruCode](#model-ktrucode) | нет | — |
| `refused_at` | `string (date-time)` | да | — |
| `offered_to_runner_up` | `boolean` | нет | Признак перехода предложения заключить договор к участнику со 2-м местом (runner_up; Q-024, NC-009#N16). |
| `supporting_document` | [DocumentRef](#model-documentref) | нет | — |
| `owner_signature` | [OperatorSignature](#model-operatorsignature) | нет | ЭЦП оператора договора; обязательна в ответе GET-снимка (Q-020). |

<a id="model-winnerrefusedcontractevent"></a>
### `WinnerRefusedContractEvent`

Событие: победитель аукциона отказался от заключения договора.

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `event_id` | [EventId](#model-eventid) | да | Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link). |
| `kind` | `"event"` | да | — |
| `type` | `"contract.winner_refused"` | да | — |
| `schema_version` | `"1.0"` | да | — |
| `sender` | [OperatorCode](#model-operatorcode) | да | — |
| `entity_type` | `"contract_refusal"` | да | — |
| `entity_id` | `string` | да | — |
| `state_version` | `integer (int64)` | да | Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025). (>= 1) |
| `created_at` | `string (date-time)` | да | — |
| `causation_id` | [IdempotencyKey](#model-idempotencykey) | нет | — |
| `replaces_operation_id` | [EventId](#model-eventid) | нет | Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020). |
| `operator_signature` | [OperatorSignature](#model-operatorsignature) | да | — |
| `payload` | [WinnerRefusedContractPayload](#model-winnerrefusedcontractpayload) | да | — |

<a id="model-winnerrefusedcontractpayload"></a>
### `WinnerRefusedContractPayload`

Полезная нагрузка события отказа победителя аукциона от заключения договора (NC-011#N6 -> K4).

| Поле | Тип | Обяз. | Описание |
|---|---|---|---|
| `refusal` | [WinnerContractRefusalRecord](#model-winnercontractrefusalrecord) | да | — |

<a id="model-workorservicekind"></a>
### `WorkOrServiceKind`

Вид предмета закупки специального аукциона: работы или услуги из перечня 83 видов (NC-001#N8).

**Перечисление (`string`):** `"work"` · `"service"`
