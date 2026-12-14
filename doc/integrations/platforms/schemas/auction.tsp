import "./common.tsp";
import "./statuses.tsp";

namespace SpecialAuctionExchange;

@doc("Вид предмета закупки специального аукциона: работы или услуги из перечня 83 видов (NC-001#N8).")
enum WorkOrServiceKind {
  work: "work",
  service: "service",
}

@doc("Позиция предмета закупки в составе объявления специального аукциона (NC-008#N5).")
model AuctionItem {
  @minValue(1)
  item_id: int32;

  work_service_kind: WorkOrServiceKind;
  ktru_code: KtruCode;
  title: string;
  specification: string;
  unit_code: string;
  quantity: decimal;
  unit_start_price: PriceMoney;
  line_start_total: PriceMoney;
  execution_place: string;
  execution_term: string;
  current_unit_price?: PriceMoney;
}

@doc("Финансовые условия аукциона: стартовая цена, нормативы сбора и задатка, порог антидемпинга (NC-010#N1, N5-N7, N11).")
model AuctionFinancialTerms {
  currency: CurrencyCode = CurrencyCode.UZS;
  start_price: PriceMoney;
  operator_fee_percent: decimal = 0.5;
  base_collateral_percent: decimal = 3.0;
  anti_dumping_discount_percent: decimal = 20.0;

  @doc("Пороговая сумма (80 % от start_price), при достижении или снижении ниже которой требуется дополнительный задаток (NC-010#N7).")
  anti_dumping_trigger_price: Money;

  @doc("Опциональный минимальный шаг снижения цены, если он будет установлен регламентом (NC-009#N11, Q-001).")
  min_step_amount?: Money;
}

@doc("Расписание и таймеры проведения специального аукциона (NC-008#N5, NC-008#N6, Q-019).")
model AuctionSchedule {
  announced_at: utcDateTime;

  @doc("Первый день периода проведения аукциона из объявления (NC-008#N5).")
  bidding_period_start_date: plainDate;

  @doc("Последний день периода проведения аукциона из объявления (NC-008#N5).")
  bidding_period_end_date: plainDate;

  bidding_starts_at: utcDateTime;
  scheduled_ends_at: utcDateTime;

  @doc("Фактический момент окончания приёма ставок с учётом продлений и пауз.")
  effective_ends_at: utcDateTime;

  @doc("Зафиксированный остаток таймера в секундах, когда аукцион находится в статусе paused.")
  @minValue(0)
  paused_remaining_seconds?: int32;

  closed_at?: utcDateTime;
}

@doc("Запись принятого ценового предложения: обезличена во время торгов и раскрыта после completed (NC-009#N7, NC-009#N14).")
model PublicBidEntry {
  bid_id: string;

  @doc("Единый порядковый номер принятой ставки в книге мастера без совпадения мест (PPT-bidding-single-order).")
  @minValue(1)
  sequence_no: int32;

  bid_amount: PriceMoney;
  discount_percent: decimal;

  @doc("Момент регистрации предложения в системе мастера, определяющий приоритет (NC-009#N7, NC-009#N9).")
  accepted_at_master: utcDateTime;

  participant_operator: OperatorCode;

  @doc("Обезличенный идентификатор участия для сверки оператором своей ставки без раскрытия ИНН конкурентам.")
  participation_token: string;

  @doc("Заполняется только после перехода аукциона в статус completed (NC-009#N14, NC-009#N15).")
  disclosed_participant?: OrganizationRef;
}

@doc("Итог участия конкретного поставщика для определения судьбы его задатка у обслуживающего оператора (PPT-bidding-result-per-participant).")
model ParticipantOutcome {
  @minValue(1)
  rank: int32;

  participant: OrganizationRef;
  participant_operator: OperatorCode;
  best_bid_id: string;
  best_bid_amount: PriceMoney;
  is_winner: boolean;
  is_runner_up: boolean;
  collateral_action: CollateralReleaseAction;
}

@doc("Итоговый результат завершённого или несостоявшегося аукциона (NC-009#N2, NC-009#N8-N10).")
model AuctionResult {
  outcome: "completed" | "failed";
  decided_at: utcDateTime;

  @minValue(0)
  unique_bidders_count: int32;

  @minValue(0)
  accepted_bids_count: int32;

  winner?: OrganizationRef;
  winner_operator?: OperatorCode;
  winning_bid_id?: string;
  final_price?: PriceMoney;
  runner_up?: OrganizationRef;
  runner_up_operator?: OperatorCode;
  failure_reason?: AuctionFailureReason;
  participant_outcomes: ParticipantOutcome[];
  draft_contract_id?: string;
}

@doc("Полная межоператорская схема сущности «Специальный аукцион» (RFC-007).")
model SpecialAuction {
  auction_id: AuctionId;

  @doc("Оператор площадки создания — единственный мастер этого аукциона (ADR-007, PPT-roles-main-operator-known).")
  master_operator: OperatorCode;

  @minValue(1)
  state_version: int64;

  status: AuctionStatus;

  @doc("Государственный заказчик из перечня 21 предприятия (NC-001#N6).")
  customer: OrganizationRef;

  title: string;
  ktru_codes: KtruCode[];
  items: AuctionItem[];
  execution_place: string;
  execution_term: string;
  tech_task_documents: DocumentRef[];
  draft_contract_document: DocumentRef;
  additional_terms?: string;
  financial_terms: AuctionFinancialTerms;
  schedule: AuctionSchedule;

  @doc("Текущая наименьшая принятая цена; до первой ставки отсутствует, равна лучшей ставке в ходе торгов (PPT-bidding-current-price-shared).")
  current_lowest_price?: PriceMoney;

  leading_bid?: PublicBidEntry;

  @doc("Число уникальных участников, подавших хотя бы одну принятую ставку; для состоявшегося аукциона требуется >= 2 (NC-009#N2).")
  @minValue(0)
  unique_bidders_count: int32;

  @minValue(0)
  accepted_bids_count: int32;

  result?: AuctionResult;
  cancellation?: AuctionCancellationInfo;
  master_signature: OperatorSignature;
  updated_at: utcDateTime;
}

@doc("Краткая строка каталога аукционов для списков и индекса обнаружения (RFC-001).")
model SpecialAuctionListItem {
  auction_id: AuctionId;
  master_operator: OperatorCode;
  state_version: int64;
  status: AuctionStatus;
  customer: OrganizationRef;
  title: string;
  ktru_codes: KtruCode[];
  start_price: PriceMoney;
  current_lowest_price?: PriceMoney;
  bidding_starts_at: utcDateTime;
  effective_ends_at: utcDateTime;
  unique_bidders_count: int32;
  updated_at: utcDateTime;
}

@doc("Постраничная выдача списка специальных аукционов.")
model SpecialAuctionListResponse {
  items: SpecialAuctionListItem[];
  total: int32;
  limit: int32;
  offset: int32;
}

@doc("Входная позиция работ или услуг при создании черновика аукциона заказчиком на площадке мастера (NC-008#N5).")
model CreateAuctionItemInput {
  work_service_kind: WorkOrServiceKind;
  ktru_code: KtruCode;
  title: string;
  specification: string;
  unit_code: string;
  quantity: decimal;
  unit_start_price: PriceMoney;
  line_start_total: PriceMoney;
  execution_place: string;
  execution_term: string;
}

@doc("Замечание или причина возврата объявления на предварительном комплаенсе либо модерации оператора (NC-008#N1, NC-008#N4).")
model ModerationRejectionReason {
  code: string;
  message: string;
  attachment?: DocumentRef;
}

@doc("Внутреннее представление создаваемого аукциона на площадке мастера до выхода в общий статус announced (NC-008#N1-N6).")
model MasterAuctionDraft {
  @doc("Локальный идентификатор черновика на площадке мастера до или в момент присвоения глобального AuctionId (Q-007).")
  local_draft_id: string;

  auction_id?: AuctionId;
  master_operator: OperatorCode;
  internal_status: MasterInternalAuctionStatus;
  compliance_approved: boolean;
  customer: OrganizationRef;
  title: string;
  ktru_codes: KtruCode[];
  items: AuctionItem[];
  execution_place: string;
  execution_term: string;
  tech_task_documents: DocumentRef[];
  draft_contract_document: DocumentRef;
  additional_terms?: string;
  bidding_period_start_date: plainDate;
  bidding_period_end_date: plainDate;
  financial_terms: AuctionFinancialTerms;

  @doc("Ссылка на блокировку задатка 3 % и сбора 0,5 % заказчика в РКП мастера перед окончательной модерацией (NC-010#N5).")
  customer_collateral_lock_ref?: string;

  rejection_reasons?: ModerationRejectionReason[];
  created_at: utcDateTime;
  updated_at: utcDateTime;
}

@doc("Лента принятых ставок по аукциону.")
model AuctionBidListResponse {
  auction_id: AuctionId;
  state_version: int64;
  status: AuctionStatus;
  items: PublicBidEntry[];
}
