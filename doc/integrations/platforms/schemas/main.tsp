import "@typespec/http";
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

@service(#{
  title: "Special Auction, Prequalification & Rating Inter-Operator Exchange API (Draft v0.3)",
})
@doc("Межоператорский HTTPS-контракт специального аукциона, контура предотбора (Long list, комиссия, Short list), исполнения договоров и ночной сверки рейтинга (ADR-006, ADR-007, ADR-008, RFC-007, RFC-008, RFC-009, Q-006).")
namespace SpecialAuctionExchange;

@route("/v1/auctions")
interface MasterAuctionReadApi {
  @doc("Каталог объявленных специальных аукционов мастера (обычное чтение HTTPS GET без создания операции, ADR-008).")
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

  @doc("Актуальный снимок специального аукциона у его мастера для чтения и восстановления после пропуска вебхуков (ADR-008, RFC-001).")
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
}

@route("/v1/auctions/{auctionId}/commands")
interface MasterAuctionCommandApi {
  @doc("Подтвердить мастеру блокировку задатка и сбора участника (допустимо в статусах announced и bidding).")
  @route("/collateral")
  @post
  reportCollateralStatus(
    @path auctionId: AuctionId,
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: ReportCollateralStatusCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body record: OperationRecord<ReportCollateralStatusResult>;
      }
    | {
        @statusCode statusCode: 202;
        @body record: OperationRecord<ReportCollateralStatusResult>;
      }
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      }
    | {
        @statusCode statusCode: 422;
        @body error: CommandError;
      };

  @doc("Передать ценовое предложение участника мастеру аукциона (допустимо только в статусе bidding).")
  @route("/bids")
  @post
  submitBid(
    @path auctionId: AuctionId,
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: SubmitBidCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body record: OperationRecord<SubmitBidResult>;
      }
    | {
        @statusCode statusCode: 202;
        @body record: OperationRecord<SubmitBidResult>;
      }
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      }
    | {
        @statusCode statusCode: 422;
        @body error: CommandError;
      };

  @doc("Освободить предварительную блокировку задатка участника без лидерства (кандидат Q-002; статусы announced, bidding).")
  @route("/collateral-release")
  @post
  releaseCollateralLock(
    @path auctionId: AuctionId,
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: ReleaseCollateralLockCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body record: OperationRecord<ReleaseCollateralLockResult>;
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

@route("/v1/long-list")
interface LeadingOperatorLongListReadApi {
  @doc("Каталог записей Long list ведущего оператора (обычное чтение HTTPS GET без создания операции, ADR-008, RFC-008).")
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
}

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
        @body record: OperationRecord<ReportLongListIssueResult>;
      }
    | {
        @statusCode statusCode: 202;
        @body record: OperationRecord<ReportLongListIssueResult>;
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
        @body record: OperationRecord<RequestLeadingOperatorTransferResult>;
      }
    | {
        @statusCode statusCode: 202;
        @body record: OperationRecord<RequestLeadingOperatorTransferResult>;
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
        @body record: OperationRecord<SubmitCommissionOperatorNoteResult>;
      }
    | {
        @statusCode statusCode: 202;
        @body record: OperationRecord<SubmitCommissionOperatorNoteResult>;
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

@route("/v1/short-list/commands")
interface SpecialPortalShortListCommandApi {
  @doc("Подать через оператора подписанное участником возражение на решение комиссии (кандидат Q-005 — прил. 7 отсутствует; NC-007#N33).")
  @route("/appeals")
  @post
  submitShortListAppeal(
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: SubmitShortListAppealCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body record: OperationRecord<SubmitShortListAppealResult>;
      }
    | {
        @statusCode statusCode: 202;
        @body record: OperationRecord<SubmitShortListAppealResult>;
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

  @doc("Актуальный снимок карточки договора и его исполнения по идентификатору (PPT-execution-contract-id-unique).")
  @route("/{contractId}")
  @get
  getContract(@path contractId: ContractId):
    | ContractRecord
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };
}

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
        @body record: OperationRecord<SubmitTerminationExplanationResult>;
      }
    | {
        @statusCode statusCode: 202;
        @body record: OperationRecord<SubmitTerminationExplanationResult>;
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
        @body record: OperationRecord<ReportExecutionRecordErrorResult>;
      }
    | {
        @statusCode statusCode: 202;
        @body record: OperationRecord<ReportExecutionRecordErrorResult>;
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

  @doc("Единый манифест 4 входных пакетов суточного расчёта после отсечки 02:00 (PPT-reconciliation-common-input).")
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
}

@route("/v1/rating/days/{ratingDay}/commands")
interface SpecialPortalRatingCommandApi {
  @doc("Передать специальному порталу до 04:00 контрольную сумму SHA-256 и ссылку на рассчитанную таблицу рейтинга (NC-006#N4, Q-004, Q-011).")
  @route("/checksums")
  @post
  submitRatingChecksum(
    @path ratingDay: RatingDayId,
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body command: SubmitRatingChecksumCommand,
  ):
    | {
        @statusCode statusCode: 200;
        @body record: OperationRecord<SubmitRatingChecksumResult>;
      }
    | {
        @statusCode statusCode: 202;
        @body record: OperationRecord<SubmitRatingChecksumResult>;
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

@route("/v1/webhooks")
interface OperatorEventWebhookApi {
  @doc("Входящий HTTPS-вебхук оператора-получателя (и специального портала) для приёма событий аукциона с дедупликацией по Idempotency-Key (ADR-006, ADR-008).")
  @route("/auction-events")
  @post
  receiveAuctionEvent(
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body event: AnyAuctionEvent,
  ):
    | {
        @statusCode statusCode: 200;
        @body ack: WebhookAck;
      }
    | {
        @statusCode statusCode: 202;
        @body ack: WebhookAck;
      }
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      };

  @doc("Входящий HTTPS-вебхук операторов и специального портала для приёма событий Long list, комиссии и Short list с дедупликацией по Idempotency-Key (ADR-006, ADR-008, RFC-008).")
  @route("/prequalification-events")
  @post
  receivePrequalificationEvent(
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body event: AnyPrequalificationEvent,
  ):
    | {
        @statusCode statusCode: 200;
        @body ack: WebhookAck;
      }
    | {
        @statusCode statusCode: 202;
        @body ack: WebhookAck;
      }
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      };

  @doc("Входящий HTTPS-вебхук операторов и специального портала для приёма сведений об исполнении договоров с дедупликацией по Idempotency-Key (ADR-006, ADR-008, RFC-009).")
  @route("/execution-events")
  @post
  receiveExecutionEvent(
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body event: AnyContractExecutionEvent,
  ):
    | {
        @statusCode statusCode: 200;
        @body ack: WebhookAck;
      }
    | {
        @statusCode statusCode: 202;
        @body ack: WebhookAck;
      }
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      };

  @doc("Входящий HTTPS-вебхук операторов и специального портала для приёма пакетов сводных показателей 02:00, манифеста входов и итога сверки рейтинга 06:00 (ADR-006, ADR-008, RFC-009).")
  @route("/rating-events")
  @post
  receiveRatingEvent(
    @header("Idempotency-Key") idempotencyKey: IdempotencyKey,
    @body event: AnyRatingEvent,
  ):
    | {
        @statusCode statusCode: 200;
        @body ack: WebhookAck;
      }
    | {
        @statusCode statusCode: 202;
        @body ack: WebhookAck;
      }
    | {
        @statusCode statusCode: 409;
        @body error: CommandError;
      };
}

@route("/v1/operations")
interface OperationStatusReadApi {
  @doc("Проверка состояния и сохранённого результата ранее отправленной команды или вебхука по Idempotency-Key (ADR-008, Q-012).")
  @route("/{idempotencyKey}")
  @get
  getOperation(@path idempotencyKey: IdempotencyKey):
    | OperationRecord
    | {
        @statusCode statusCode: 404;
        @body error: CommandError;
      };
}
