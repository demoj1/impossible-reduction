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

using TypeSpec.Http;

@service(#{
  title: "Special Auction & Prequalification Inter-Operator Exchange API (Draft v0.2)",
})
@doc("Межоператорский HTTPS-контракт специального аукциона и контура предотбора (Long list, комиссия, Short list): команды, вебхуки событий и обычное чтение (ADR-006, ADR-007, ADR-008, RFC-007, RFC-008, Q-006).")
namespace SpecialAuctionExchange;

@route("/v1/auctions")
interface MasterAuctionReadApi {
  @doc("Каталог объявленных специальных аукционов мастера (обычное чтение HTTPS GET без создания операции, ADR-008).")
  @get
  op listAuctions(
    @query status?: AuctionStatus,
    @query ktru_code?: KtruCode,
    @query limit?: int32 = 20,
    @query offset?: int32 = 0,
  ): SpecialAuctionListResponse;

  @doc("Формальное описание статусной модели аукциона, допустимых команд и переходов.")
  @route("/statuses")
  @get
  op listAuctionStatuses(): AuctionStatusDescriptor[];

  @doc("Актуальный снимок специального аукциона у его мастера для чтения и восстановления после пропуска вебхуков (ADR-008, RFC-001).")
  @route("/{auctionId}")
  @get
  op getAuction(@path auctionId: AuctionId): SpecialAuction | {
    @statusCode statusCode: 404;
    @body error: CommandError;
  };

  @doc("Лента принятых ставок по аукциону (обезличена до статуса completed, раскрыта после completed; NC-009#N14).")
  @route("/{auctionId}/bids")
  @get
  op listAuctionBids(@path auctionId: AuctionId): AuctionBidListResponse | {
    @statusCode statusCode: 404;
    @body error: CommandError;
  };
}

@route("/v1/auctions/{auctionId}/commands")
interface MasterAuctionCommandApi {
  @doc("Подтвердить мастеру блокировку задатка и сбора участника (допустимо в статусах announced и bidding).")
  @route("/collateral")
  @post
  op reportCollateralStatus(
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
  op submitBid(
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
  op releaseCollateralLock(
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
  op listLongListRecords(
    @query participant_status?: LongListStatus,
    @query ktru_code?: KtruCode,
    @query inn?: string,
    @query limit?: int32 = 20,
    @query offset?: int32 = 0,
  ): LongListListResponse;

  @doc("Формальное описание правил двухуровневого статуса LongListStatus.")
  @route("/statuses")
  @get
  op listLongListStatuses(): LongListStatusDescriptor[];

  @doc("Актуальный снимок записи Long list у её ведущего оператора (ADR-008, RFC-008).")
  @route("/{longListId}")
  @get
  op getLongListRecord(@path longListId: LongListId): LongListRecord | {
    @statusCode statusCode: 404;
    @body error: CommandError;
  };

  @doc("Полная неизменяемая история операций записи Long list для сверки и смены ведущего оператора (NC-004#N15, PPT-long-list-record-history).")
  @route("/{longListId}/history")
  @get
  op getLongListHistory(@path longListId: LongListId): LongListHistoryResponse | {
    @statusCode statusCode: 404;
    @body error: CommandError;
  };
}

@route("/v1/long-list/{longListId}/commands")
interface LeadingOperatorLongListCommandApi {
  @doc("Направить ведущему оператору обоснованное сообщение о неверных сведениях в записи Long list (срок ответа — 3 р.д.; NC-004#N13, NC-004#N14).")
  @route("/issues")
  @post
  op reportLongListIssue(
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
  op requestLeadingOperatorTransfer(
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
  op listCommissionSessions(
    @query status?: CommissionSessionStatus,
    @query session_kind?: CommissionSessionKind,
    @query limit?: int32 = 20,
    @query offset?: int32 = 0,
  ): CommissionSessionListResponse;

  @doc("Снимок сессии комиссии с повесткой и опубликованными решениями (NC-007#N18, NC-007#N29, NC-007#N30).")
  @route("/{sessionId}")
  @get
  op getCommissionSession(@path sessionId: CommissionSessionId): CommissionSessionDetail | {
    @statusCode statusCode: 404;
    @body error: CommandError;
  };
}

@route("/v1/commission/sessions/{sessionId}/commands")
interface SpecialPortalCommissionCommandApi {
  @doc("Внести от имени оператора дополнительную справку или заключение в кабинет комиссии в течение 3 р.д. после открытия сессии (NC-007#N19).")
  @route("/operator-notes")
  @post
  op submitCommissionOperatorNote(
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
  op listShortListAdmissions(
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
  op listShortListStatuses(): ShortListStatusDescriptor[];

  @doc("Актуальный снимок записи допуска ShortListAdmission по её идентификатору (PPT-short-list-admission-check).")
  @route("/{admissionId}")
  @get
  op getShortListAdmission(@path admissionId: ShortListAdmissionId): ShortListAdmission | {
    @statusCode statusCode: 404;
    @body error: CommandError;
  };
}

@route("/v1/short-list/commands")
interface SpecialPortalShortListCommandApi {
  @doc("Подать через оператора подписанное участником возражение на решение комиссии (кандидат Q-005 — прил. 7 отсутствует; NC-007#N33).")
  @route("/appeals")
  @post
  op submitShortListAppeal(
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

@route("/v1/webhooks")
interface OperatorEventWebhookApi {
  @doc("Входящий HTTPS-вебхук оператора-получателя (и специального портала) для приёма событий аукциона с дедупликацией по Idempotency-Key (ADR-006, ADR-008).")
  @route("/auction-events")
  @post
  op receiveAuctionEvent(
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
  op receivePrequalificationEvent(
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
}

@route("/v1/operations")
interface OperationStatusReadApi {
  @doc("Проверка состояния и сохранённого результата ранее отправленной команды или вебхука по Idempotency-Key (ADR-008, Q-012).")
  @route("/{idempotencyKey}")
  @get
  op getOperation(@path idempotencyKey: IdempotencyKey): OperationRecord | {
    @statusCode statusCode: 404;
    @body error: CommandError;
  };
}
