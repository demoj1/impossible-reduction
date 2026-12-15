import "@typespec/http";
import "@typespec/openapi";
import "@typespec/openapi3";
import "./common.tsp";
import "./statuses.tsp";
import "./auction.tsp";
import "./commands.tsp";
import "./events.tsp";
import "./prequalification-statuses.tsp";
import "./prequalification.tsp";
import "./prequalification-commands.tsp";
import "./prequalification-events.tsp";
import "./execution-and-rating-statuses.tsp";
import "./execution-and-rating.tsp";
import "./execution-and-rating-commands.tsp";
import "./execution-and-rating-events.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;

@service(#{
  title: "Special Auction, Prequalification & Rating Inter-Operator Exchange API (Draft v0.6)",
})
@info(#{ version: "0.6.0" })
@doc("Межоператорский HTTPS-контракт специального аукциона, контура предотбора (Long list, комиссия, Short list), исполнения договоров и ночной сверки рейтинга (ADR-006..ADR-009, RFC-004..RFC-011, Q-006, Q-010, Q-020..Q-030, SRC-025).")
namespace SpecialAuctionExchange;

alias BadRequestError = {
  @statusCode statusCode: 400;
  @body error: CommandError;
};

alias UnauthorizedError = {
  @statusCode statusCode: 401;
  @body error: CommandError;
};

alias ForbiddenError = {
  @statusCode statusCode: 403;
  @body error: CommandError;
};

alias NotFoundError = {
  @statusCode statusCode: 404;
  @body error: CommandError;
};

alias ConflictError = {
  @statusCode statusCode: 409;
  @body error: CommandError;
};

alias UnprocessableEntityError = {
  @statusCode statusCode: 422;
  @body error: CommandError;
};

alias TooManyRequestsError = {
  @statusCode statusCode: 429;
  @header("Retry-After") retryAfter?: string;
  @body error: CommandError;
};

alias StandardReadListErrors =
  | BadRequestError
  | UnauthorizedError
  | ForbiddenError
  | TooManyRequestsError;

alias StandardReadItemErrors = StandardReadListErrors | NotFoundError;

alias StandardCommandErrors =
  | BadRequestError
  | UnauthorizedError
  | ForbiddenError
  | NotFoundError
  | ConflictError
  | UnprocessableEntityError
  | TooManyRequestsError;

alias StandardWebhookErrors =
  | BadRequestError
  | UnauthorizedError
  | ForbiddenError
  | TooManyRequestsError;

@tag("Auction Read")
@route("/v1/auctions")
interface MasterAuctionReadApi {
  @doc("Каталог объявленных специальных аукционов мастера (обычное чтение HTTPS GET, ADR-008).")
  @get
  listAuctions(
    @query status?: AuctionStatus,
    @query ktru_code?: KtruCode,
    @query limit?: int32 = 20,
    @query offset?: int32 = 0,
  ): SpecialAuctionListResponse | StandardReadListErrors;

  @doc("Формальное описание статусной модели аукциона, допустимых команд и переходов.")
  @route("/statuses")
  @get
  listAuctionStatuses(): AuctionStatusDescriptor[] | StandardReadListErrors;

  @doc("Актуальный снимок специального аукциона у его мастера для чтения и восстановления после пропуска вебхуков (ADR-008, RFC-001, RFC-011).")
  @route("/{auctionId}")
  @get
  getAuction(@path auctionId: AuctionId):
    | SpecialAuction
    | StandardReadItemErrors;

  @doc("Лента принятых ставок по аукциону (обезличена до статуса completed, раскрыта после completed; NC-009#N14).")
  @route("/{auctionId}/bids")
  @get
  listAuctionBids(@path auctionId: AuctionId):
    | AuctionBidListResponse
    | StandardReadItemErrors;

  @doc("Дозапрос пропущенных подписанных записей событий аукциона после указанной версии state_version (Q-020, RFC-011).")
  @route("/{auctionId}/events")
  @get
  listAuctionEvents(
    @path auctionId: AuctionId,
    @query since_version?: int64 = 0,
    @query limit?: int32 = 100,
  ): EventLogPage<AnyAuctionEvent> | StandardReadItemErrors;
}

@tag("Auction Commands")
@route("/v1/auctions/{auctionId}/commands")
interface MasterAuctionCommandApi {
  @doc("Синхронно подтвердить мастеру блокировку задатка и сбора участника (статусы announced, bidding; повтор POST с тем же Idempotency-Key возвращает сохранённый ответ).")
  @route("/collateral")
  @post
  reportCollateralStatus(
    @path auctionId: AuctionId,
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: ReportCollateralStatusCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body response: CommandResponse<ReportCollateralStatusResult>;
      }
    | StandardCommandErrors;

  @doc("Синхронно передать ценовое предложение участника мастеру аукциона (только в статусе bidding; доменные отказы торгов возвращаются с 200 OK в SubmitBidResult { accepted: false }; повтор POST с тем же Idempotency-Key возвращает сохранённый ответ).")
  @route("/bids")
  @post
  submitBid(
    @path auctionId: AuctionId,
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: SubmitBidCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body response: CommandResponse<SubmitBidResult>;
      }
    | StandardCommandErrors;

  @doc("[ЗАГОТОВКА до Q-002] Синхронно освободить предварительную блокировку задатка участника без лидерства (статусы announced, bidding; Q-002, Q-028).")
  @route("/collateral-release")
  @post
  releaseCollateralLock(
    @path auctionId: AuctionId,
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: ReleaseCollateralLockCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body response: CommandResponse<ReleaseCollateralLockResult>;
      }
    | StandardCommandErrors;
}

@tag("Long List Read")
@route("/v1/long-list")
interface LeadingOperatorLongListReadApi {
  @doc("Каталог записей Long list ведущего оператора (обычное чтение HTTPS GET, ADR-008, RFC-008, Q-010).")
  @get
  listLongListRecords(
    @query participant_status?: LongListStatus,
    @query ktru_code?: KtruCode,
    @query inn?: string,
    @query branch_key?: string,
    @query limit?: int32 = 20,
    @query offset?: int32 = 0,
  ): LongListListResponse | StandardReadListErrors;

  @doc("Формальное описание правил двухуровневого статуса LongListStatus.")
  @route("/statuses")
  @get
  listLongListStatuses(): LongListStatusDescriptor[] | StandardReadListErrors;

  @doc("Актуальный снимок записи Long list у её ведущего оператора (ADR-008, RFC-008).")
  @route("/{longListId}")
  @get
  getLongListRecord(@path longListId: LongListId):
    | LongListRecord
    | StandardReadItemErrors;

  @doc("Полная неизменяемая история операций записи Long list для сверки и смены ведущего оператора (NC-004#N15, PPT-long-list-record-history).")
  @route("/{longListId}/history")
  @get
  getLongListHistory(@path longListId: LongListId):
    | LongListHistoryResponse
    | StandardReadItemErrors;

  @doc("Дозапрос пропущенных подписанных записей событий Long list после указанной версии state_version (Q-020, RFC-011).")
  @route("/{longListId}/events")
  @get
  listLongListEvents(
    @path longListId: LongListId,
    @query since_version?: int64 = 0,
    @query limit?: int32 = 100,
  ): EventLogPage<AnyPrequalificationEvent> | StandardReadItemErrors;
}

@tag("Long List Commands")
@route("/v1/long-list/{longListId}/commands")
interface LeadingOperatorLongListCommandApi {
  @doc("Направить ведущему оператору обоснованное сообщение о неверных сведениях в записи Long list (срок ответа — 3 р.д.; NC-004#N13, NC-004#N14).")
  @route("/issues")
  @post
  reportLongListIssue(
    @path longListId: LongListId,
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: ReportLongListIssueCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body response: CommandResponse<ReportLongListIssueResult>;
      }
    | StandardCommandErrors;

  @doc("Запросить у текущего ведущего оператора передачу записи Long list новому выбранному оператору с полной историей (NC-004#N15, Q-009).")
  @route("/transfer")
  @post
  requestLeadingOperatorTransfer(
    @path longListId: LongListId,
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: RequestLeadingOperatorTransferCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body response: CommandResponse<RequestLeadingOperatorTransferResult>;
      }
    | StandardCommandErrors;
}

@tag("Commission Read")
@route("/v1/commission/sessions")
interface SpecialPortalCommissionReadApi {
  @doc("Список сессий голосования комиссии на специальном информационном портале (NC-007#N16, Q-006).")
  @get
  listCommissionSessions(
    @query status?: CommissionSessionStatus,
    @query session_kind?: CommissionSessionKind,
    @query limit?: int32 = 20,
    @query offset?: int32 = 0,
  ): CommissionSessionListResponse | StandardReadListErrors;

  @doc("Снимок сессии комиссии с повесткой и опубликованными решениями (NC-007#N18, NC-007#N29, NC-007#N30).")
  @route("/{sessionId}")
  @get
  getCommissionSession(@path sessionId: CommissionSessionId):
    | CommissionSessionDetail
    | StandardReadItemErrors;
}

@tag("Commission Commands")
@route("/v1/commission/sessions/{sessionId}/commands")
interface SpecialPortalCommissionCommandApi {
  @doc("Внести от имени оператора дополнительную справку или заключение в кабинет комиссии в течение 3 р.д. после открытия сессии (NC-007#N19).")
  @route("/operator-notes")
  @post
  submitCommissionOperatorNote(
    @path sessionId: CommissionSessionId,
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: SubmitCommissionOperatorNoteCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body response: CommandResponse<SubmitCommissionOperatorNoteResult>;
      }
    | StandardCommandErrors;
}

@tag("Short List Read")
@route("/v1/short-list")
interface SpecialPortalShortListReadApi {
  @doc("Реестр записей допуска Short list на специальном информационном портале в разрезе (участник/филиал) × код КТРУ (NC-007#N4, Q-006, Q-010, Q-013).")
  @get
  listShortListAdmissions(
    @query status?: ShortListStatus,
    @query ktru_code?: KtruCode,
    @query inn?: string,
    @query branch_key?: string,
    @query leading_operator?: OperatorCode,
    @query limit?: int32 = 20,
    @query offset?: int32 = 0,
  ): ShortListAdmissionListResponse | StandardReadListErrors;

  @doc("Формальное описание статусов допуска ShortListStatus.")
  @route("/statuses")
  @get
  listShortListStatuses(): ShortListStatusDescriptor[] | StandardReadListErrors;

  @doc("Актуальный снимок записи допуска ShortListAdmission по её идентификатору (PPT-short-list-admission-check).")
  @route("/{admissionId}")
  @get
  getShortListAdmission(@path admissionId: ShortListAdmissionId):
    | ShortListAdmission
    | StandardReadItemErrors;
}

@tag("Short List Commands")
@route("/v1/short-list/commands")
interface SpecialPortalShortListCommandApi {
  @doc("[ЗАГОТОВКА до Q-005] Подать через оператора подписанное участником возражение на решение комиссии — порядок прил. 7 отсутствует (NC-007#N33, Q-005, Q-028).")
  @route("/appeals")
  @post
  submitShortListAppeal(
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: SubmitShortListAppealCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body response: CommandResponse<SubmitShortListAppealResult>;
      }
    | StandardCommandErrors;

  @doc("Зарегистрировать на специальном портале сообщение другого оператора о неверных сведениях в записи Long list — направляется напрямую ведущему оператору и порталу, срок 3 р.д. отсчитывается от записи на портале (NC-004#N13, Q-025).")
  @route("/long-list/{longListId}/issues")
  @post
  registerLongListIssueAtPortal(
    @path longListId: LongListId,
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: ReportLongListIssueCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body response: CommandResponse<ReportLongListIssueResult>;
      }
    | StandardCommandErrors;
}

@tag("Contracts Read")
@route("/v1/contracts")
interface OperatorContractExecutionReadApi {
  @doc("Реестр договоров и сведений об их исполнении у оператора договора для отображения в ЛК любого оператора и трассировки рейтинга (NC-006#N12, NC-011#N3-N15, PPT-rating-fact-traceability, Q-010).")
  @get
  listContracts(
    @query status?: ContractExecutionStatus,
    @query participant_inn?: string,
    @query branch_key?: string,
    @query ktru_code?: KtruCode,
    @query is_disputed?: boolean,
    @query limit?: int32 = 20,
    @query offset?: int32 = 0,
  ): ContractListResponse | StandardReadListErrors;

  @doc("Формальное описание статусов договора ContractExecutionStatus.")
  @route("/statuses")
  @get
  listContractStatuses(): ContractStatusDescriptor[] | StandardReadListErrors;

  @doc("Актуальный снимок карточки договора и его исполнения по идентификатору с подписью владельца (PPT-execution-contract-id-unique, Q-020).")
  @route("/{contractId}")
  @get
  getContract(@path contractId: ContractId):
    | ContractRecord
    | StandardReadItemErrors;

  @doc("Дозапрос пропущенных подписанных записей событий договора после указанной версии state_version (Q-020, RFC-011).")
  @route("/{contractId}/events")
  @get
  listContractEvents(
    @path contractId: ContractId,
    @query since_version?: int64 = 0,
    @query limit?: int32 = 100,
  ): EventLogPage<AnyContractExecutionEvent> | StandardReadItemErrors;

  @doc("Снимок записи об отказе победителя от заключения договора (NC-011#N6, Q-020, Q-024).")
  @route("/refusals/{refusalId}")
  @get
  getWinnerContractRefusal(@path refusalId: string):
    | WinnerContractRefusalRecord
    | StandardReadItemErrors;
}

@tag("Contracts Commands")
@route("/v1/contracts/{contractId}/commands")
interface OperatorContractExecutionCommandApi {
  @doc("Передать оператору договора подписанное участником пояснение по расторжению в течение 5 р.д. (NC-011#N12, NC-011#N13, Q-016).")
  @route("/termination-explanation")
  @post
  submitTerminationExplanation(
    @path contractId: ContractId,
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: SubmitTerminationExplanationCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body response: CommandResponse<SubmitTerminationExplanationResult>;
      }
    | StandardCommandErrors;

  @doc("Направить оператору договора обращение участника об ошибке в зафиксированных сведениях исполнения (срок ответа — 5 р.д.; NC-006#N13, NC-006#N14).")
  @route("/error-appeals")
  @post
  reportExecutionRecordError(
    @path contractId: ContractId,
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: ReportExecutionRecordErrorCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body response: CommandResponse<ReportExecutionRecordErrorResult>;
      }
    | StandardCommandErrors;
}

@tag("Rating Read")
@route("/v1/rating")
interface NightlyRatingReadApi {
  @doc("Суточный пакет сводных показателей конкретного оператора за 24 месяца (NC-006#N2, PPT-reconciliation-previous-day-kept).")
  @route("/days/{ratingDay}/operator-metrics/{operatorCode}")
  @get
  getOperatorDailyMetrics(
    @path ratingDay: RatingDayId,
    @path operatorCode: OperatorCode,
  ): DailyOperatorMetricsPackage | StandardReadItemErrors;

  @doc("Единый манифест входных пакетов суточного расчёта после отсечки 02:00 (PPT-reconciliation-common-input).")
  @route("/days/{ratingDay}/manifest")
  @get
  getDailyRatingManifest(@path ratingDay: RatingDayId):
    | DailyRatingInputManifest
    | StandardReadItemErrors;

  @doc("Каноническая таблица результатов расчёта рейтинга за сутки (у оператора при сверке и на спецпортале для действующего итога; NC-006#N3-N7).")
  @route("/days/{ratingDay}/table")
  @get
  getDailyRatingTable(@path ratingDay: RatingDayId):
    | RatingResultTable
    | StandardReadItemErrors;

  @doc("Протокол сверки контрольных сумм рейтинга за сутки (NC-006#N5-N9, PPT-reconciliation-outcome-known).")
  @route("/days/{ratingDay}/reconciliation")
  @get
  getDailyRatingReconciliation(@path ratingDay: RatingDayId):
    | RatingReconciliationReport
    | StandardReadItemErrors;

  @doc("Действующие рейтинговые показатели участника (или конкретного филиала по branch_key) по кодам КТРУ для отображения в ЛК любого оператора (NC-006#N12, Q-010).")
  @route("/participants/{inn}")
  @get
  getParticipantActiveRatings(@path inn: string, @query branch_key?: string):
    | ParticipantActiveRatingResponse
    | StandardReadItemErrors;

  @doc("Дозапрос пропущенных подписанных записей событий суточного цикла рейтинга после указанной версии state_version (Q-020, RFC-011).")
  @route("/days/{ratingDay}/events")
  @get
  listRatingEvents(
    @path ratingDay: RatingDayId,
    @query since_version?: int64 = 0,
    @query limit?: int32 = 100,
  ): EventLogPage<AnyRatingEvent> | StandardReadItemErrors;
}

@tag("Rating Commands")
@route("/v1/rating/days/{ratingDay}/commands")
interface SpecialPortalRatingCommandApi {
  @doc("Синхронно передать специальному порталу до 04:00 контрольную сумму SHA-256 и ссылку на рассчитанную таблицу рейтинга (NC-006#N4, Q-004, Q-011).")
  @route("/checksums")
  @post
  submitRatingChecksum(
    @path ratingDay: RatingDayId,
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: SubmitRatingChecksumCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body response: CommandResponse<SubmitRatingChecksumResult>;
      }
    | StandardCommandErrors;
}

@tag("Event Webhooks")
@route("/v1/webhooks")
interface OperatorEventWebhookApi {
  @doc("Входящий HTTPS-вебхук событий аукциона; дедупликация, порядок и обнаружение пропусков выполняются по единому ключу потока (entity_type, entity_id) и state_version без Idempotency-Key (ADR-006, RFC-011, Q-020, SRC-025).")
  @route("/auction-events")
  @post
  receiveAuctionEvent(@body event: AnyAuctionEvent):
    | {
        @statusCode statusCode: 200;
        @body ack: WebhookAck;
      }
    | StandardWebhookErrors;

  @doc("Входящий HTTPS-вебхук событий предотбора (Long list, комиссия, Short list); дедупликация и порядок — по единому ключу потока (entity_type, entity_id) и state_version без Idempotency-Key — не ломается при смене ведущего оператора Long list (ADR-006, RFC-008, RFC-011, Q-020, SRC-025).")
  @route("/prequalification-events")
  @post
  receivePrequalificationEvent(@body event: AnyPrequalificationEvent):
    | {
        @statusCode statusCode: 200;
        @body ack: WebhookAck;
      }
    | StandardWebhookErrors;

  @doc("Входящий HTTPS-вебхук событий исполнения договоров; дедупликация и порядок — по единому ключу потока (entity_type, entity_id) и state_version без Idempotency-Key (ADR-006, RFC-009, RFC-011, Q-020, SRC-025).")
  @route("/execution-events")
  @post
  receiveExecutionEvent(@body event: AnyContractExecutionEvent):
    | {
        @statusCode statusCode: 200;
        @body ack: WebhookAck;
      }
    | StandardWebhookErrors;

  @doc("Входящий HTTPS-вебхук ночного цикла рейтинга (02:00, манифест, сверка 06:00); дедупликация и порядок — по единому ключу потока (entity_type, entity_id) и state_version без Idempotency-Key, где пакеты 4 операторов имеют entity_id = <YYYY-MM-DD>:<operator> (ADR-006, RFC-009, RFC-011, Q-020, SRC-025).")
  @route("/rating-events")
  @post
  receiveRatingEvent(@body event: AnyRatingEvent):
    | {
        @statusCode statusCode: 200;
        @body ack: WebhookAck;
      }
    | StandardWebhookErrors;
}
