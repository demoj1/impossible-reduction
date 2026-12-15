import "./common.tsp";
import "./statuses.tsp";
import "./auction.tsp";

namespace SpecialAuctionExchange;

@doc("Данные команды подтверждения блокировки задатка и сбора участника в РКП его ведущего оператора (sender обязан совпадать с leading_operator участника в Long list; NC-010#N6, N10, Q-026, Q-027).")
model ReportCollateralStatusPayload {
  auction_id: AuctionId;
  participant: OrganizationRef;
  shortlist_admission_ref: ShortListAdmissionId;
  collateral_lock_ref: string;
  collateral_status:
    | CollateralStatus.locked
    | CollateralStatus.additional_locked;
  locked_fee_amount: Money;
  locked_base_collateral_amount: Money;
  locked_additional_collateral_amount?: Money;

  @doc("Минимальный порог цены ставки с НДС (bid_amount.with_nds), который покрывает заблокированный базовый и дополнительный задаток (NC-010#N7, N11, Q-027).")
  covered_min_bid_price: Money;

  locked_at: utcDateTime;
}

@doc("Команда оператора участника мастеру о блокировке или увеличении обеспечения участника (HTTPS POST).")
model ReportCollateralStatusCommand is CommandEnvelope<
  "auction.report_collateral_status",
  ReportCollateralStatusPayload
>;

@doc("Результат обработки команды ReportCollateralStatusCommand мастером.")
model ReportCollateralStatusResult {
  auction_id: AuctionId;
  collateral_lock_ref: string;
  accepted: boolean;
  covered_min_bid_price: Money;
  recorded_at_master: utcDateTime;
}

@doc("Разбивка предложенной цены участника по отдельной позиции объявления.")
model BidItemPrice {
  @minValue(1)
  item_id: int32;

  unit_price: PriceMoney;
  line_total: PriceMoney;
}

@doc("Данные команды подачи ценового предложения участника через его ведущего оператора мастеру (только в статусе bidding; sender обязан совпадать с leading_operator участника; сравнение по bid_amount.with_nds; NC-009#N4-N6, Q-026, Q-027).")
model SubmitBidPayload {
  auction_id: AuctionId;

  @doc("Идентичность участника для различения одного и двух участников мастером (PPT-bidding-participant-identity).")
  participant: OrganizationRef;

  @doc("Ссылка на действующую запись допуска участника в Short list по коду закупки (PPT-short-list-admission-check, Q-013, RFC-008).")
  shortlist_admission_ref: ShortListAdmissionId;

  @doc("Ссылка на активную блокировку задатка (и доп. задатка при скидке >= 20 % от start_price.with_nds) у ведущего оператора участника (NC-010#N6, N7, Q-027).")
  collateral_lock_ref: string;

  @doc("Общая предложенная цена по аукциону с разбивкой НДС участника; сравнение и пороги считаются по with_nds (NC-009#N4, N5, Q-027).")
  bid_amount: PriceMoney;

  item_prices?: BidItemPrice[];

  @doc("Опциональная ожидаемая текущая цена для защиты от гонки при одновременном снижении.")
  expected_current_lowest_price?: PriceMoney;

  submitted_at_operator: utcDateTime;
  participant_signature: ParticipantSignature;
}

@doc("Команда оператора участника мастеру на подачу ценового предложения (HTTPS POST).")
model SubmitBidCommand is CommandEnvelope<
  "auction.submit_bid",
  SubmitBidPayload
>;

@doc("Предметный результат обработки команды SubmitBidCommand мастером.")
model SubmitBidResult {
  auction_id: AuctionId;
  accepted: boolean;
  state_version: int64;
  accepted_bid?: PublicBidEntry;
  effective_ends_at?: utcDateTime;
  rejection_code?: BidRejectionCode;
  rejection_message?: string;
}

@doc("[ЗАГОТОВКА до Q-002] Данные команды снятия предварительной блокировки задатка участника, не участвующего в лидерстве (доступна в announced, bidding; Q-002, Q-026, Q-028).")
model ReleaseCollateralLockPayload {
  auction_id: AuctionId;
  participant: OrganizationRef;
  collateral_lock_ref: string;
  reason?: string;
}

@doc("[ЗАГОТОВКА до Q-002] Команда ведущего оператора участника мастеру на освобождение ранее заявленной предблокировки задатка (Q-002, Q-028).")
model ReleaseCollateralLockCommand is CommandEnvelope<
  "auction.release_collateral_lock",
  ReleaseCollateralLockPayload
>;

@doc("Результат обработки команды ReleaseCollateralLockCommand мастером.")
model ReleaseCollateralLockResult {
  auction_id: AuctionId;
  collateral_lock_ref: string;
  released: boolean;
  decided_at_master: utcDateTime;
  rejection_message?: string;
}

@doc("Объединение всех межоператорских команд, принимаемых мастером аукциона от других площадок.")
union AnyAuctionCommand {
  report_collateral_status: ReportCollateralStatusCommand,
  submit_bid: SubmitBidCommand,
  release_collateral_lock: ReleaseCollateralLockCommand,
}
