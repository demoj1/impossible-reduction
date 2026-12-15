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
  title: "Special Auction, Prequalification & Rating Inter-Operator Exchange API (Draft v0.5)",
})
@info(#{ version: "0.5.0" })
@doc("Межоператорский HTTPS-контракт специального аукциона, контура предотбора (Long list, комиссия, Short list), исполнения договоров и ночной сверки рейтинга (ADR-006..ADR-009, RFC-004..RFC-011, Q-006, Q-020..Q-030).")
namespace SpecialAuctionExchange;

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
  ): SpecialAuctionListResponse;

  @doc("Формальное описание статусной модели аукциона, допустимых команд и переходов.")
  @route("/statuses")
  @get
  listAuctionStatuses(): AuctionStatusDescriptor[];

  @doc("Актуальный снимок специального аукциона у его мастера для чтения и восстановления после пропуска вебхуков (ADR-008, RFC-001, RFC-011).")
  @route("/{auctionId}")
  @get
  getAuction(@path auctionId: AuctionId):
    | SpecialAuction
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };

  @doc("Лента принятых ставок по аукциону (обезличена до статуса completed, раскрыта после completed; NC-009#N14).")
  @route("/{auctionId}/bids")
  @get
  listAuctionBids(@path auctionId: AuctionId):
    | AuctionBidListResponse
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };

  @doc("Дозапрос пропущенных подписанных записей событий аукциона после указанной версии state_version (Q-020, RFC-011).")
  @route("/{auctionId}/events")
  @get
  listAuctionEvents(
    @path auctionId: AuctionId,
    @query since_version?: int64 = 0,
    @query limit?: int32 = 100,
  ):
    | EventLogPage<AnyAuctionEvent>
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };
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
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      }
    | {
        @statusCode statusCode: 422;
        @body error: CommandError;
      };

  @doc("Синхронно передать ценовое предложение участника мастеру аукциона (только в статусе bidding; повтор POST с тем же Idempotency-Key возвращает сохранённый ответ).")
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
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      }
    | {
        @statusCode statusCode: 422;
        @body error: CommandError;
      };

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
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      }
    | {
        @statusCode statusCode: 422;
        @body error: CommandError;
      };
}

@tag("Long List Read")
@route("/v1/long-list")
interface LeadingOperatorLongListReadApi {
  @doc("Каталог записей Long list ведущего оператора (обычное чтение HTTPS GET, ADR-008, RFC-008).")
  @get
  listLongListRecords(
    @query participant_status?: LongListStatus,
    @query ktru_code?: KtruCode,
    @query inn?: string,
    @query limit?: int32 = 20,
    @query offset?: int32 = 0,
  ): LongListListResponse;

  @doc("Формальное описание правил двухуровневого статуса LongListStatus.")
  @route("/statuses")
  @get
  listLongListStatuses(): LongListStatusDescriptor[];

  @doc("Актуальный снимок записи Long list у её ведущего оператора (ADR-008, RFC-008).")
  @route("/{longListId}")
  @get
  getLongListRecord(@path longListId: LongListId):
    | LongListRecord
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };

  @doc("Полная неизменяемая история операций записи Long list для сверки и смены ведущего оператора (NC-004#N15, PPT-long-list-record-history).")
  @route("/{longListId}/history")
  @get
  getLongListHistory(@path longListId: LongListId):
    | LongListHistoryResponse
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };

  @doc("Дозапрос пропущенных подписанных записей событий Long list после указанной версии state_version (Q-020, RFC-011).")
  @route("/{longListId}/events")
  @get
  listLongListEvents(
    @path longListId: LongListId,
    @query since_version?: int64 = 0,
    @query limit?: int32 = 100,
  ):
    | EventLogPage<AnyPrequalificationEvent>
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };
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
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      }
    | {
        @statusCode statusCode: 422;
        @body error: CommandError;
      };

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
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      }
    | {
        @statusCode statusCode: 422;
        @body error: CommandError;
      };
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
  ): CommissionSessionListResponse;

  @doc("Снимок сессии комиссии с повесткой и опубликованными решениями (NC-007#N18, NC-007#N29, NC-007#N30).")
  @route("/{sessionId}")
  @get
  getCommissionSession(@path sessionId: CommissionSessionId):
    | CommissionSessionDetail
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };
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
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      }
    | {
        @statusCode statusCode: 422;
        @body error: CommandError;
      };
}

@tag("Short List Read")
@route("/v1/short-list")
interface SpecialPortalShortListReadApi {
  @doc("Реестр записей допуска Short list на специальном информационном портале в разрезе участник × код КТРУ (NC-007#N4, Q-006, Q-013).")
  @get
  listShortListAdmissions(
    @query status?: ShortListStatus,
    @query ktru_code?: KtruCode,
    @query inn?: string,
    @query leading_operator?: OperatorCode,
    @query limit?: int32 = 20,
    @query offset?: int32 = 0,
  ): ShortListAdmissionListResponse;

  @doc("Формальное описание статусов допуска ShortListStatus.")
  @route("/statuses")
  @get
  listShortListStatuses(): ShortListStatusDescriptor[];

  @doc("Актуальный снимок записи допуска ShortListAdmission по её идентификатору (PPT-short-list-admission-check).")
  @route("/{admissionId}")
  @get
  getShortListAdmission(@path admissionId: ShortListAdmissionId):
    | ShortListAdmission
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };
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
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      }
    | {
        @statusCode statusCode: 422;
        @body error: CommandError;
      };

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
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      }
    | {
        @statusCode statusCode: 422;
        @body error: CommandError;
      };
}

@tag("Contracts Read")
@route("/v1/contracts")
interface OperatorContractExecutionReadApi {
  @doc("Реестр договоров и сведений об их исполнении у оператора договора для отображения в ЛК любого оператора и трассировки рейтинга (NC-006#N12, NC-011#N3-N15, PPT-rating-fact-traceability).")
  @get
  listContracts(
    @query status?: ContractExecutionStatus,
    @query participant_inn?: string,
    @query ktru_code?: KtruCode,
    @query is_disputed?: boolean,
    @query limit?: int32 = 20,
    @query offset?: int32 = 0,
  ): ContractListResponse;

  @doc("Формальное описание статусов договора ContractExecutionStatus.")
  @route("/statuses")
  @get
  listContractStatuses(): ContractStatusDescriptor[];

  @doc("Актуальный снимок карточки договора и его исполнения по идентификатору с подписью владельца (PPT-execution-contract-id-unique, Q-020).")
  @route("/{contractId}")
  @get
  getContract(@path contractId: ContractId):
    | ContractRecord
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };

  @doc("Дозапрос пропущенных подписанных записей событий договора после указанной версии state_version (Q-020, RFC-011).")
  @route("/{contractId}/events")
  @get
  listContractEvents(
    @path contractId: ContractId,
    @query since_version?: int64 = 0,
    @query limit?: int32 = 100,
  ):
    | EventLogPage<AnyContractExecutionEvent>
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };

  @doc("Снимок записи об отказе победителя от заключения договора (NC-011#N6, Q-020, Q-024).")
  @route("/refusals/{refusalId}")
  @get
  getWinnerContractRefusal(@path refusalId: string):
    | WinnerContractRefusalRecord
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };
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
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      }
    | {
        @statusCode statusCode: 422;
        @body error: CommandError;
      };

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
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      }
    | {
        @statusCode statusCode: 422;
        @body error: CommandError;
      };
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
  ):
    | DailyOperatorMetricsPackage
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };

  @doc("Единый манифест входных пакетов суточного расчёта после отсечки 02:00 (PPT-reconciliation-common-input).")
  @route("/days/{ratingDay}/manifest")
  @get
  getDailyRatingManifest(@path ratingDay: RatingDayId):
    | DailyRatingInputManifest
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };

  @doc("Каноническая таблица результатов расчёта рейтинга за сутки (у оператора при сверке и на спецпортале для действующего итога; NC-006#N3-N7).")
  @route("/days/{ratingDay}/table")
  @get
  getDailyRatingTable(@path ratingDay: RatingDayId):
    | RatingResultTable
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };

  @doc("Протокол сверки контрольных сумм рейтинга за сутки (NC-006#N5-N9, PPT-reconciliation-outcome-known).")
  @route("/days/{ratingDay}/reconciliation")
  @get
  getDailyRatingReconciliation(@path ratingDay: RatingDayId):
    | RatingReconciliationReport
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };

  @doc("Действующие рейтинговые показатели участника по кодам КТРУ для отображения в ЛК любого оператора (NC-006#N12).")
  @route("/participants/{inn}")
  @get
  getParticipantActiveRatings(@path inn: string):
    | ParticipantActiveRatingResponse
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };

  @doc("Дозапрос пропущенных подписанных записей событий суточного цикла рейтинга после указанной версии state_version (Q-020, RFC-011).")
  @route("/days/{ratingDay}/events")
  @get
  listRatingEvents(
    @path ratingDay: RatingDayId,
    @query since_version?: int64 = 0,
    @query limit?: int32 = 100,
  ):
    | EventLogPage<AnyRatingEvent>
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };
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
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      }
    | {
        @statusCode statusCode: 422;
        @body error: CommandError;
      };
}

@tag("Event Webhooks")
@route("/v1/webhooks")
interface OperatorEventWebhookApi {
  @doc("Входящий HTTPS-вебхук событий аукциона; дедупликация, порядок и обнаружение пропусков выполняются по составному ключу потока (entity_type, entity_id, sender) и state_version без Idempotency-Key (ADR-006, RFC-011, Q-020).")
  @route("/auction-events")
  @post
  receiveAuctionEvent(@body event: AnyAuctionEvent): {
    @statusCode statusCode: 200;
    @body ack: WebhookAck;
  };

  @doc("Входящий HTTPS-вебхук событий предотбора (Long list, комиссия, Short list); дедупликация и порядок — по (entity_type, entity_id, sender) и state_version без Idempotency-Key (ADR-006, RFC-008, RFC-011, Q-020).")
  @route("/prequalification-events")
  @post
  receivePrequalificationEvent(@body event: AnyPrequalificationEvent): {
    @statusCode statusCode: 200;
    @body ack: WebhookAck;
  };

  @doc("Входящий HTTPS-вебхук событий исполнения договоров; дедупликация и порядок — по (entity_type, entity_id, sender) и state_version без Idempotency-Key (ADR-006, RFC-009, RFC-011, Q-020).")
  @route("/execution-events")
  @post
  receiveExecutionEvent(@body event: AnyContractExecutionEvent): {
    @statusCode statusCode: 200;
    @body ack: WebhookAck;
  };

  @doc("Входящий HTTPS-вебхук ночного цикла рейтинга (02:00, манифест, сверка 06:00); дедупликация и порядок — по (entity_type, entity_id, sender) и state_version без Idempotency-Key — устраняет коллизию пакетов 4 операторов за одну дату (ADR-006, RFC-009, RFC-011, Q-020).")
  @route("/rating-events")
  @post
  receiveRatingEvent(@body event: AnyRatingEvent): {
    @statusCode statusCode: 200;
    @body ack: WebhookAck;
  };
}
