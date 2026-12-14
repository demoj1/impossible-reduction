import "@typespec/http";
import "@typespec/openapi3";
import "./common.tsp";
import "./statuses.tsp";
import "./auction.tsp";
import "./commands.tsp";
import "./events.tsp";

using TypeSpec.Http;

@service(#{
  title: "Special Auction Inter-Operator Exchange API (Draft v0.1)",
})
@doc("Межоператорский HTTPS-контракт специального аукциона: команды к мастеру, вебхуки событий и обычное чтение (ADR-006, ADR-007, ADR-008, RFC-007).")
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
