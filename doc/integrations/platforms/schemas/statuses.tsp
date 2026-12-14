import "./common.tsp";

namespace SpecialAuctionExchange;

@doc("Внутренние предпубликационные статусы объявления на площадке мастера до выхода в общий обмен (NC-008#N1-N4, Q-014).")
enum MasterInternalAuctionStatus {
  @doc("Черновик объявления у заказчика.")
  draft: "draft",

  @doc("Предварительная модерация структурой комплаенс-контроля заказчика (NC-008#N1).")
  compliance_review: "compliance_review",

  @doc("Окончательная модерация основным оператором в течение 1 р.д. (NC-008#N2, NC-008#N3).")
  operator_moderation: "operator_moderation",

  @doc("Возвращено заказчику с причинами отклонения по итогам модерации (NC-008#N4).")
  moderation_rejected: "moderation_rejected",
}

@doc("Межоператорский статус жизненного цикла специального аукциона (RFC-007).")
enum AuctionStatus {
  @doc("Объявление прошло модерацию и разослано всем операторам; экспозиция >= 2 р.д. до торгов, ставки ещё не принимаются (NC-008#N6-N8).")
  announced: "announced",

  @doc("Торги идут: мастер принимает команды ставок SubmitBidCommand от всех операторов (NC-009#N4-N7).")
  bidding: "bidding",

  @doc("Временная пауза торгов: нерабочее окно или приостановка по предписанию; таймер заморожен, ставки не принимаются (Q-001, Q-019).")
  paused: "paused",

  @doc("Приём ставок закрыт по времени окончания; мастер атомарно проверяет порог >= 2 участников и формирует итог.")
  closing: "closing",

  @doc("Терминальный: аукцион состоялся (>= 2 участников со ставками), определён победитель, участники раскрыты (NC-009#N8-N10).")
  completed: "completed",

  @doc("Терминальный: аукцион признан несостоявшимся (< 2 участников подали ставки, NC-009#N2).")
  failed: "failed",

  @doc("Терминальный: аукцион отменён мастером до подведения итогов по решению заказчика или предписанию (Q-014).")
  cancelled: "cancelled",
}

@doc("Типы межоператорских команд, направляемых оператором участника мастеру аукциона.")
enum PeerCommandType {
  report_collateral_status: "auction.report_collateral_status",
  submit_bid: "auction.submit_bid",
  release_collateral_lock: "auction.release_collateral_lock",
}

@doc("Типы локальных команд управления жизненным циклом на стороне мастера (от создания черновика до закрытия торгов).")
enum MasterLifecycleCommandType {
  create_draft: "master.auction.create_draft",
  submit_to_compliance: "master.auction.submit_to_compliance",
  decide_compliance: "master.auction.decide_compliance",
  submit_to_moderation: "master.auction.submit_to_moderation",
  reject_moderation: "master.auction.reject_moderation",
  announce: "master.auction.announce",
  update_announcement: "master.auction.update_announcement",
  start_bidding: "master.auction.start_bidding",
  pause: "master.auction.pause",
  resume: "master.auction.resume",
  close_bidding: "master.auction.close_bidding",
  cancel: "master.auction.cancel",
}

@doc("Состояние обеспечения (задатка 3 %, сбора 0,5 % и доп. задатка) в межоператорском обмене (NC-010#N5-N10, Q-002).")
enum CollateralStatus {
  required: "required",
  locked: "locked",
  additional_locked: "additional_locked",
  released: "released",
  forfeited: "forfeited",
}

@doc("Требуемое действие оператора участника над заблокированным задатком по итогам завершения аукциона (NC-010#N8, NC-010#N9).")
enum CollateralReleaseAction {
  @doc("Разблокировать задаток и дополнительный задаток участника, не ставшего победителем (NC-010#N8).")
  release: "release",

  @doc("Удерживать задаток и дополнительный задаток победителя до исполнения или расторжения договора (NC-010#N9).")
  hold_until_contract_end: "hold_until_contract_end",
}

@doc("Причина перевода идущего аукциона в статус paused.")
enum PauseReason {
  non_working_hours: "non_working_hours",
  administrative_freeze: "administrative_freeze",
}

@doc("Причина сдвига эффективного времени окончания торгов effective_ends_at.")
enum OvertimeReason {
  anti_sniping_overtime: "anti_sniping_overtime",
  pause_compensation: "pause_compensation",
}

@doc("Основание признания специального аукциона несостоявшимся (NC-009#N2).")
enum AuctionFailureReason {
  no_bids: "no_bids",
  fewer_than_two_bidders: "fewer_than_two_bidders",
}

@doc("Типизированные коды бизнес-отказа при попытке подачи ставки SubmitBidCommand (NC-009#N5, NC-010#N12, Q-001, Q-002).")
enum BidRejectionCode {
  auction_not_in_bidding: "auction_not_in_bidding",
  bidding_window_expired: "bidding_window_expired",
  bidder_not_in_shortlist: "bidder_not_in_shortlist",
  price_not_lower_than_current: "price_not_lower_than_current",
  step_violation: "step_violation",
  equal_price_not_allowed: "equal_price_not_allowed",
  duplicate_consecutive_leader_bid: "duplicate_consecutive_leader_bid",
  insufficient_collateral: "insufficient_collateral",
  insufficient_additional_collateral: "insufficient_additional_collateral",
  stale_expected_price: "stale_expected_price",
  invalid_participant_signature: "invalid_participant_signature",
  invalid_operator_signature: "invalid_operator_signature",
}

@doc("Формальное описание правил конкретного статуса AuctionStatus: допустимые команды, переходы и видимость участников.")
model AuctionStatusDescriptor {
  status: AuctionStatus;
  is_terminal: boolean;
  accepts_bids: boolean;
  accepts_collateral_updates: boolean;

  @doc("Раскрываются ли наименования и ИНН участников ставок в ответах чтения и событиях (NC-009#N14).")
  discloses_bidders: boolean;

  allowed_peer_commands: PeerCommandType[];
  allowed_master_commands: MasterLifecycleCommandType[];
  allowed_next_statuses: AuctionStatus[];
}
