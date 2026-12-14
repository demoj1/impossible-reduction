import "./common.tsp";
import "./statuses.tsp";
import "./auction.tsp";

namespace SpecialAuctionExchange;

@doc("Данные команды подтверждения блокировки задатка и сбора участника в РКП его оператора (доступна в announced, bidding; NC-010#N6, N10, Q-002).")
model ReportCollateralStatusPayload {
  auction_id: AuctionId;
  participant: OrganizationRef;
  participant_operator: OperatorCode;
  shortlist_admission_ref: string;
  collateral_lock_ref: string;
  collateral_status: CollateralStatus.locked | CollateralStatus.additional_locked;
  locked_fee_amount: Money;
  locked_base_collateral_amount: Money;
  locked_additional_collateral_amount?: Money;

  @doc("Минимальный порог цены ставки, который покрывает заблокированный базовый и дополнительный задаток (NC-010#N7, N11).")
  covered_min_bid_price: Money;

  locked_at: utcDateTime;
}

@doc("Команда оператора участника мастеру о блокировке или увеличении обеспечения участника (HTTPS POST).")
model ReportCollateralStatusCommand
  is CommandEnvelope<"auction.report_collateral_status", ReportCollateralStatusPayload>;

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

@doc("Данные команды подачи ценового предложения участника через его оператора мастеру (доступна только в статусе bidding; NC-009#N4-N6).")
model SubmitBidPayload {
  auction_id: AuctionId;

  @doc("Идентичность участника для различения одного и двух участников мастером (PPT-bidding-participant-identity).")
  participant: OrganizationRef;

  participant_operator: OperatorCode;

  @doc("Ссылка на действующую запись допуска участника в Short list по коду закупки (PPT-short-list-admission-check, Q-013).")
  shortlist_admission_ref: string;

  @doc("Ссылка на активную блокировку задатка (и доп. задатка при скидке >= 20 %) у оператора участника (NC-010#N6, N7, Q-002).")
  collateral_lock_ref: string;

  @doc("Общая предложенная цена по аукциону с разбивкой НДС участника, ниже прежней цены участника и текущей наименьшей цены (NC-009#N4, N5, Q-001).")
  bid_amount: PriceMoney;

  item_prices?: BidItemPrice[];

  @doc("Опциональная ожидаемая текущая цена для защиты от гонки при одновременном снижении.")
  expected_current_lowest_price?: PriceMoney;

  submitted_at_operator: utcDateTime;
  participant_signature: ParticipantSignature;
}

@doc("Команда оператора участника мастеру на подачу ценового предложения (HTTPS POST).")
model SubmitBidCommand is CommandEnvelope<"auction.submit_bid", SubmitBidPayload>;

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

@doc("Данные команды снятия предварительной блокировки задатка участника, не участвующего в лидерстве (доступна в announced, bidding; кандидат Q-002).")
model ReleaseCollateralLockPayload {
  auction_id: AuctionId;
  participant: OrganizationRef;
  participant_operator: OperatorCode;
  collateral_lock_ref: string;
  reason?: string;
}

@doc("Команда оператора участника мастеру на освобождение ранее заявленной предблокировки задатка (кандидат Q-002).")
model ReleaseCollateralLockCommand
  is CommandEnvelope<"auction.release_collateral_lock", ReleaseCollateralLockPayload>;

@doc("Результат обработки команды ReleaseCollateralLockCommand мастером.")
model ReleaseCollateralLockResult {
  auction_id: AuctionId;
  collateral_lock_ref: string;
  released: boolean;
  decided_at_master: utcDateTime;
  rejection_message?: string;
}

@doc("Объединение всех межоператорских команд, принимаемых мастером аукциона от других площадок.")
union AnyPeerAuctionCommand {
  report_collateral_status: ReportCollateralStatusCommand,
  submit_bid: SubmitBidCommand,
  release_collateral_lock: ReleaseCollateralLockCommand,
}

@doc("Локальная команда заказчика на площадке мастера: создать черновик специального аукциона (-> draft; NC-008#N5).")
model CreateAuctionDraftMasterCommand {
  type: MasterLifecycleCommandType.create_draft;
  master_operator: OperatorCode;
  customer: OrganizationRef;
  title: string;
  items: CreateAuctionItemInput[];
  execution_place: string;
  execution_term: string;
  tech_task_documents: DocumentRef[];
  draft_contract_document: DocumentRef;
  additional_terms?: string;
  bidding_period_start_date: plainDate;
  bidding_period_end_date: plainDate;
  created_at: utcDateTime;
}

@doc("Локальная команда заказчика на площадке мастера: отправить черновик на предварительный комплаенс-контроль (draft | moderation_rejected -> compliance_review; NC-008#N1).")
model SubmitToComplianceMasterCommand {
  type: MasterLifecycleCommandType.submit_to_compliance;
  local_draft_id: string;
  submitted_at: utcDateTime;
}

@doc("Локальная команда комплаенс-службы заказчика: одобрить объявление или вернуть на доработку (compliance_review -> compliance_approved | draft; NC-008#N1, N2).")
model DecideComplianceMasterCommand {
  type: MasterLifecycleCommandType.decide_compliance;
  local_draft_id: string;
  approved: boolean;
  reviewer_id: string;
  reasons?: ModerationRejectionReason[];
  decided_at: utcDateTime;
}

@doc("Локальная команда заказчика на площадке мастера: заблокировать 3 % задатка + 0,5 % сбора в РКП мастера и направить объявление на окончательную модерацию оператору (1 р.д.; -> operator_moderation; NC-008#N2, NC-010#N5).")
model SubmitToOperatorModerationMasterCommand {
  type: MasterLifecycleCommandType.submit_to_moderation;
  local_draft_id: string;
  customer_collateral_lock_ref: string;
  locked_fee_amount: Money;
  locked_collateral_amount: Money;
  customer_signature: ParticipantSignature;
  submitted_at: utcDateTime;
}

@doc("Локальная команда модератора мастера: отклонить объявление с причинами и разблокировать средства заказчика (operator_moderation -> moderation_rejected; NC-008#N4).")
model RejectModerationMasterCommand {
  type: MasterLifecycleCommandType.reject_moderation;
  local_draft_id: string;
  moderator_id: string;
  reasons: ModerationRejectionReason[];
  rejected_at: utcDateTime;
}

@doc("Локальная команда мастера: завершить модерацию, объявить мастерство и опубликовать аукцион (operator_moderation -> announced).")
model AnnounceAuctionMasterCommand {
  type: MasterLifecycleCommandType.announce;
  local_draft_id?: string;
  auction_id: AuctionId;
  moderator_id: string;
  customer_collateral_lock_ref: string;
  auction_snapshot: SpecialAuction;
  master_signature: OperatorSignature;
}

@doc("Локальная команда мастера: внести исправление в объявление новой записью в статусе announced (кандидат Q-014).")
model UpdateAnnouncementMasterCommand {
  type: MasterLifecycleCommandType.update_announcement;
  auction_id: AuctionId;
  replaces_operation_id: IdempotencyKey;
  justification: string;
  updated_snapshot: SpecialAuction;
  master_signature: OperatorSignature;
}

@doc("Локальная команда таймера мастера: открыть приём ценовых предложений при наступлении bidding_starts_at (announced -> bidding).")
model StartBiddingMasterCommand {
  type: MasterLifecycleCommandType.start_bidding;
  auction_id: AuctionId;
  triggered_at: utcDateTime;
}

@doc("Локальная команда мастера: приостановить торги в статусе bidding (bidding -> paused; Q-001, Q-019).")
model PauseAuctionMasterCommand {
  type: MasterLifecycleCommandType.pause;
  auction_id: AuctionId;
  reason: PauseReason;
  comment?: string;
  paused_at: utcDateTime;
}

@doc("Локальная команда мастера: возобновить торги из статуса paused (paused -> bidding).")
model ResumeAuctionMasterCommand {
  type: MasterLifecycleCommandType.resume;
  auction_id: AuctionId;
  resumed_at: utcDateTime;
  new_effective_ends_at: utcDateTime;
}

@doc("Локальная команда таймера мастера: закрыть окно ставок и подвести итог (bidding -> closing -> completed | failed).")
model CloseBiddingMasterCommand {
  type: MasterLifecycleCommandType.close_bidding;
  auction_id: AuctionId;
  triggered_at: utcDateTime;
}

@doc("Локальная команда мастера: отменить аукцион из статусов announced, bidding или paused (кандидат Q-014).")
model CancelAuctionMasterCommand {
  type: MasterLifecycleCommandType.cancel;
  auction_id: AuctionId;
  cancellation: AuctionCancellationInfo;
  customer_or_authority_signature: ParticipantSignature;
  master_signature: OperatorSignature;
}

@doc("Объединение всех локальных команд жизненного цикла на стороне мастера (от создания черновика до завершения торгов).")
union AnyMasterLifecycleCommand {
  create_draft: CreateAuctionDraftMasterCommand,
  submit_to_compliance: SubmitToComplianceMasterCommand,
  decide_compliance: DecideComplianceMasterCommand,
  submit_to_moderation: SubmitToOperatorModerationMasterCommand,
  reject_moderation: RejectModerationMasterCommand,
  announce: AnnounceAuctionMasterCommand,
  update_announcement: UpdateAnnouncementMasterCommand,
  start_bidding: StartBiddingMasterCommand,
  pause: PauseAuctionMasterCommand,
  resume: ResumeAuctionMasterCommand,
  close_bidding: CloseBiddingMasterCommand,
  cancel: CancelAuctionMasterCommand,
}
