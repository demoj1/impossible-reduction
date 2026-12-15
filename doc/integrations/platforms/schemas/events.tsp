import "./common.tsp";
import "./statuses.tsp";
import "./auction.tsp";

namespace SpecialAuctionExchange;

@doc("Полный перечень типов межоператорских событий специального аукциона.")
enum AuctionEventType {
  announced: "auction.announced",
  announcement_updated: "auction.announcement_updated",
  collateral_status_updated: "auction.collateral_status_updated",
  bidding_started: "auction.bidding_started",
  bid_accepted: "auction.bid_accepted",
  bidding_extended: "auction.bidding_extended",
  paused: "auction.paused",
  resumed: "auction.resumed",
  closing_started: "auction.closing_started",
  completed: "auction.completed",
  failed: "auction.failed",
  cancelled: "auction.cancelled",
}

@doc("Полезная нагрузка события публикации объявления и объявления мастерства (-> announced; NC-008#N7, ADR-007).")
model AuctionAnnouncedPayload {
  auction: SpecialAuction;
}

@doc("Событие: мастер опубликовал прошедшее модерацию объявление и разослал его всем операторам и на спецпортал.")
model AuctionAnnouncedEvent is EventEnvelope<
  "auction.announced",
  AuctionAnnouncedPayload
>;

@doc("Полезная нагрузка события исправления размещённого объявления новой записью (announced -> announced; PPT-exchange-correction-link, Q-014).")
model AuctionAnnouncementUpdatedPayload {
  justification: string;
  auction: SpecialAuction;
}

@doc("Событие: мастер внёс исправление в объявление новой подписанной записью со ссылкой replaces_operation_id.")
model AuctionAnnouncementUpdatedEvent is EventEnvelope<
  "auction.announcement_updated",
  AuctionAnnouncementUpdatedPayload
>;

@doc("Полезная нагрузка события обновления статуса задатка и доп. задатка стороны (NC-010#N10, Q-002).")
model AuctionCollateralStatusUpdatedPayload {
  auction_id: AuctionId;
  party_role: "customer" | "participant";
  party_operator: OperatorCode;
  collateral_lock_ref: string;
  collateral_status: CollateralStatus;
  covered_min_bid_price?: Money;
  updated_at: utcDateTime;
}

@doc("Событие: зафиксировано изменение состояния задатка/доп. задатка без смены статуса аукциона.")
model AuctionCollateralStatusReportedEvent is EventEnvelope<
  "auction.collateral_status_updated",
  AuctionCollateralStatusUpdatedPayload
>;

@doc("Полезная нагрузка события открытия приёма ценовых предложений (announced -> bidding).")
model AuctionBiddingStartedPayload {
  auction_id: AuctionId;
  status: AuctionStatus.bidding;
  bidding_starts_at: utcDateTime;
  scheduled_ends_at: utcDateTime;
  effective_ends_at: utcDateTime;
  start_price: PriceMoney;
}

@doc("Событие: начался период торгов, открыт приём ставок SubmitBidCommand.")
model AuctionBiddingStartedEvent is EventEnvelope<
  "auction.bidding_started",
  AuctionBiddingStartedPayload
>;

@doc("Полезная нагрузка события принятия новой ставки мастером (bidding -> bidding; PPT-bidding-current-price-shared, NC-009#N14).")
model AuctionBidAcceptedPayload {
  auction_id: AuctionId;
  status: AuctionStatus.bidding;

  @doc("Принятая ставка с порядковым номером и обезличенным токеном участия (без раскрытия ИНН до completed).")
  bid: PublicBidEntry;

  current_lowest_price: PriceMoney;

  @minValue(1)
  unique_bidders_count: int32;

  @minValue(1)
  accepted_bids_count: int32;

  effective_ends_at: utcDateTime;

  @doc("Если принятие этой ставки вызвало переторжку, здесь фиксируется прежний effective_ends_at (1 команда = 1 событие без конфликта state_version; Q-001, Q-020).")
  extended_from_ends_at?: utcDateTime;
}

@doc("Событие: мастер принял ценовое предложение и обновил текущую наименьшую цену аукциона.")
model AuctionBidAcceptedEvent is EventEnvelope<
  "auction.bid_accepted",
  AuctionBidAcceptedPayload
>;

@doc("Полезная нагрузка события продления времени окончания торгов (bidding -> bidding; Q-001, Q-019).")
model AuctionBiddingExtendedPayload {
  auction_id: AuctionId;
  status: AuctionStatus.bidding;
  trigger_bid_id?: string;
  previous_ends_at: utcDateTime;
  new_effective_ends_at: utcDateTime;
  reason: OvertimeReason;
}

@doc("[ЗАГОТОВКА до Q-001/Q-019] Событие: мастер сдвинул effective_ends_at отдельным переходом (например при компенсации паузы) с собственным инкрементом state_version (Q-028).")
model AuctionBiddingExtendedEvent is EventEnvelope<
  "auction.bidding_extended",
  AuctionBiddingExtendedPayload
>;

@doc("Полезная нагрузка события постановки торгов на паузу (bidding -> paused).")
model AuctionPausedPayload {
  auction_id: AuctionId;
  status: AuctionStatus.paused;
  paused_at: utcDateTime;

  @minValue(0)
  remaining_seconds: int32;

  reason: PauseReason;
  comment?: string;
}

@doc("Событие: торги временно приостановлены мастером с сохранением остатка таймера.")
model AuctionPausedEvent is EventEnvelope<
  "auction.paused",
  AuctionPausedPayload
>;

@doc("Полезная нагрузка события возобновления торгов после паузы (paused -> bidding).")
model AuctionResumedPayload {
  auction_id: AuctionId;
  status: AuctionStatus.bidding;
  resumed_at: utcDateTime;
  new_effective_ends_at: utcDateTime;
}

@doc("Событие: торги возобновлены после паузы.")
model AuctionResumedEvent is EventEnvelope<
  "auction.resumed",
  AuctionResumedPayload
>;

@doc("Полезная нагрузка события закрытия окна приёма ставок и начала подведения итогов (bidding -> closing).")
model AuctionClosingStartedPayload {
  auction_id: AuctionId;
  status: AuctionStatus.closing;
  closed_for_bids_at: utcDateTime;

  @minValue(0)
  unique_bidders_count: int32;

  @minValue(0)
  accepted_bids_count: int32;
}

@doc("Событие: приём ставок завершён, мастер формирует итоговый результат.")
model AuctionClosingStartedEvent is EventEnvelope<
  "auction.closing_started",
  AuctionClosingStartedPayload
>;

@doc("Полезная нагрузка события успешного завершения состоявшегося аукциона (closing -> completed; NC-009#N8-N10).")
model AuctionCompletedPayload {
  auction_id: AuctionId;
  status: AuctionStatus.completed;
  result: AuctionResult;
}

@doc("Событие: аукцион состоялся (>= 2 участников), определён победитель, раскрыты участники и разослан итог всем операторам и на спецпортал.")
model AuctionCompletedEvent is EventEnvelope<
  "auction.completed",
  AuctionCompletedPayload
>;

@doc("Полезная нагрузка события признания аукциона несостоявшимся (closing -> failed; NC-009#N2).")
model AuctionFailedPayload {
  auction_id: AuctionId;
  status: AuctionStatus.failed;
  result: AuctionResult;
}

@doc("Событие: аукцион признан несостоявшимся (< 2 участников подали ставки); задатки участников подлежат разблокировке.")
model AuctionFailedEvent is EventEnvelope<
  "auction.failed",
  AuctionFailedPayload
>;

@doc("Полезная нагрузка события отмены аукциона до подведения итогов (announced | bidding | paused -> cancelled; Q-014).")
model AuctionCancelledPayload {
  auction_id: AuctionId;
  status: AuctionStatus.cancelled;
  cancellation: AuctionCancellationInfo;
}

@doc("Событие: аукцион отменён мастером, все заблокированные задатки подлежат разблокировке.")
model AuctionCancelledEvent is EventEnvelope<
  "auction.cancelled",
  AuctionCancelledPayload
>;

@doc("Объединение всех межоператорских вебхук-событий специального аукциона.")
union AnyAuctionEvent {
  announced: AuctionAnnouncedEvent,
  announcement_updated: AuctionAnnouncementUpdatedEvent,
  collateral_status_updated: AuctionCollateralStatusReportedEvent,
  bidding_started: AuctionBiddingStartedEvent,
  bid_accepted: AuctionBidAcceptedEvent,
  bidding_extended: AuctionBiddingExtendedEvent,
  paused: AuctionPausedEvent,
  resumed: AuctionResumedEvent,
  closing_started: AuctionClosingStartedEvent,
  completed: AuctionCompletedEvent,
  failed: AuctionFailedEvent,
  cancelled: AuctionCancelledEvent,
}
