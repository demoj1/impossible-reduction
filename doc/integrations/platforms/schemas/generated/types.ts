// AUTO-GENERATED FROM TypeSpec (doc/integrations/platforms/schemas/main.tsp).
// DO NOT EDIT BY HAND — run 'make generate'.

/**
 * Объединение всех межоператорских команд, принимаемых мастером аукциона от других площадок.
 */
export type AnyAuctionCommand = ReportCollateralStatusCommand | SubmitBidCommand | ReleaseCollateralLockCommand;

/**
 * Объединение всех межоператорских вебхук-событий специального аукциона.
 */
export type AnyAuctionEvent = AuctionAnnouncedEvent | AuctionAnnouncementUpdatedEvent | AuctionCollateralStatusReportedEvent | AuctionBiddingStartedEvent | AuctionBidAcceptedEvent | AuctionBiddingExtendedEvent | AuctionPausedEvent | AuctionResumedEvent | AuctionClosingStartedEvent | AuctionCompletedEvent | AuctionFailedEvent | AuctionCancelledEvent;

/**
 * Объединение внешних межоператорских команд по сведениям об исполнении договоров.
 */
export type AnyContractExecutionCommand = SubmitTerminationExplanationCommand | ReportExecutionRecordErrorCommand;

/**
 * Объединение всех вебхук-событий исполнения договоров.
 */
export type AnyContractExecutionEvent = ContractConcludedEvent | WinnerRefusedContractEvent | ContractStageCompletedEvent | ContractTermExtendedEvent | ContractCompletedEvent | ContractTerminatedEvent | ContractDisputeMarkedEvent | ContractDisputeResolvedEvent | ExecutionRecordErrorResolvedEvent;

/**
 * Объединение внешних межоператорских команд к ведущему оператору записи Long list.
 */
export type AnyLongListCommand = ReportLongListIssueCommand | RequestLeadingOperatorTransferCommand;

/**
 * Объединение команд, направляемых операторами на специальный информационный портал в контуре предотбора.
 */
export type AnyPortalPrequalificationCommand = SubmitCommissionOperatorNoteCommand | SubmitShortListAppealCommand;

/**
 * Объединение всех вебхук-событий контура предотбора (Long list, комиссия и Short list).
 */
export type AnyPrequalificationEvent = LongListRecordPublishedEvent | LongListRecordUpdatedEvent | LongListStatusChangedEvent | LongListIssueReportedEvent | LongListIssueResolvedEvent | LongListLeadingOperatorTransferredEvent | CommissionSessionOpenedEvent | CommissionDecisionPublishedEvent | ShortListAdmissionUpdatedEvent;

/**
 * Объединение всех вебхук-событий ночного расчёта и сверки рейтинга.
 */
export type AnyRatingEvent = DailyOperatorMetricsPublishedEvent | DailyRatingInputManifestLockedEvent | RatingReconciliationCompletedEvent;

/**
 * Результат ежедневной проверки участника по основаниям ст. 36 ЗРУ-684 (NC-004#N5, NC-004#N12).
 */
export interface Article36CheckSummary {
  passed: boolean;
  checked_at: string;
  failed_grounds: Article36Ground[];
  /**
   * Краткое текстовое пояснение от внешнего источника (например при сводном отказе без раскрытия сумм задолженности).
   */
  summary_message?: string;
}

/**
 * Общеорганизационные основания проверки по ст. 36 ЗРУ-684 (NC-004#N5, Q-030).
 */
export type Article36Ground = "tax_debt" | "bankruptcy" | "dishonest_executor_registry" | "unfulfilled_court_decisions";

/**
 * Событие: мастер опубликовал прошедшее модерацию объявление и разослал его всем операторам и на спецпортал.
 */
export interface AuctionAnnouncedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "auction.announced";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: AuctionAnnouncedPayload;
}

/**
 * Полезная нагрузка события публикации объявления и объявления мастерства (-> announced; NC-008#N7, ADR-007).
 */
export interface AuctionAnnouncedPayload {
  auction: SpecialAuction;
}

/**
 * Событие: мастер внёс исправление в объявление новой подписанной записью со ссылкой replaces_operation_id.
 */
export interface AuctionAnnouncementUpdatedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "auction.announcement_updated";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: AuctionAnnouncementUpdatedPayload;
}

/**
 * Полезная нагрузка события исправления размещённого объявления новой записью (announced -> announced; PPT-exchange-correction-link, Q-014).
 */
export interface AuctionAnnouncementUpdatedPayload {
  justification: string;
  auction: SpecialAuction;
}

/**
 * Событие: мастер принял ценовое предложение и обновил текущую наименьшую цену аукциона.
 */
export interface AuctionBidAcceptedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "auction.bid_accepted";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: AuctionBidAcceptedPayload;
}

/**
 * Полезная нагрузка события принятия новой ставки мастером (bidding -> bidding; PPT-bidding-current-price-shared, NC-009#N14).
 */
export interface AuctionBidAcceptedPayload {
  auction_id: AuctionId;
  status: "bidding";
  /**
   * Принятая ставка с порядковым номером и обезличенным токеном участия (без раскрытия ИНН до completed).
   */
  bid: PublicBidEntry;
  current_lowest_price: PriceMoney;
  unique_bidders_count: number;
  accepted_bids_count: number;
  effective_ends_at: string;
  /**
   * Если принятие этой ставки вызвало переторжку, здесь фиксируется прежний effective_ends_at (1 команда = 1 событие без конфликта state_version; Q-001, Q-020).
   */
  extended_from_ends_at?: string;
}

/**
 * Лента принятых ставок по аукциону.
 */
export interface AuctionBidListResponse {
  auction_id: AuctionId;
  state_version: number;
  status: AuctionStatus;
  items: PublicBidEntry[];
}

/**
 * [ЗАГОТОВКА до Q-001/Q-019] Событие: мастер сдвинул effective_ends_at отдельным переходом (например при компенсации паузы) с собственным инкрементом state_version (Q-028).
 */
export interface AuctionBiddingExtendedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "auction.bidding_extended";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: AuctionBiddingExtendedPayload;
}

/**
 * Полезная нагрузка события продления времени окончания торгов (bidding -> bidding; Q-001, Q-019).
 */
export interface AuctionBiddingExtendedPayload {
  auction_id: AuctionId;
  status: "bidding";
  trigger_bid_id?: string;
  previous_ends_at: string;
  new_effective_ends_at: string;
  reason: OvertimeReason;
}

/**
 * Событие: начался период торгов, открыт приём ставок SubmitBidCommand.
 */
export interface AuctionBiddingStartedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "auction.bidding_started";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: AuctionBiddingStartedPayload;
}

/**
 * Полезная нагрузка события открытия приёма ценовых предложений (announced -> bidding).
 */
export interface AuctionBiddingStartedPayload {
  auction_id: AuctionId;
  status: "bidding";
  bidding_starts_at: string;
  scheduled_ends_at: string;
  effective_ends_at: string;
  start_price: PriceMoney;
}

/**
 * Информация об отмене аукциона до подведения итогов (Q-014).
 */
export interface AuctionCancellationInfo {
  cancelled_at: string;
  reason_code: string;
  reason_text: string;
  authority_document?: DocumentRef;
}

/**
 * Событие: аукцион отменён мастером, все заблокированные задатки подлежат разблокировке.
 */
export interface AuctionCancelledEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "auction.cancelled";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: AuctionCancelledPayload;
}

/**
 * Полезная нагрузка события отмены аукциона до подведения итогов (announced | bidding | paused -> cancelled; Q-014).
 */
export interface AuctionCancelledPayload {
  auction_id: AuctionId;
  status: "cancelled";
  cancellation: AuctionCancellationInfo;
}

/**
 * Событие: приём ставок завершён, мастер формирует итоговый результат.
 */
export interface AuctionClosingStartedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "auction.closing_started";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: AuctionClosingStartedPayload;
}

/**
 * Полезная нагрузка события закрытия окна приёма ставок и начала подведения итогов (bidding -> closing).
 */
export interface AuctionClosingStartedPayload {
  auction_id: AuctionId;
  status: "closing";
  closed_for_bids_at: string;
  unique_bidders_count: number;
  accepted_bids_count: number;
}

/**
 * Событие: зафиксировано изменение состояния задатка/доп. задатка без смены статуса аукциона.
 */
export interface AuctionCollateralStatusReportedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "auction.collateral_status_updated";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: AuctionCollateralStatusUpdatedPayload;
}

/**
 * Полезная нагрузка события обновления статуса задатка и доп. задатка стороны (NC-010#N10, Q-002).
 */
export interface AuctionCollateralStatusUpdatedPayload {
  auction_id: AuctionId;
  party_role: "customer" | "participant";
  party_operator: OperatorCode;
  collateral_lock_ref: string;
  collateral_status: CollateralStatus;
  covered_min_bid_price?: Money;
  updated_at: string;
}

/**
 * Типы межоператорских команд, направляемых оператором участника мастеру аукциона.
 */
export type AuctionCommandType = "auction.report_collateral_status" | "auction.submit_bid" | "auction.release_collateral_lock";

/**
 * Событие: аукцион состоялся (>= 2 участников), определён победитель, раскрыты участники и разослан итог всем операторам и на спецпортал.
 */
export interface AuctionCompletedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "auction.completed";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: AuctionCompletedPayload;
}

/**
 * Полезная нагрузка события успешного завершения состоявшегося аукциона (closing -> completed; NC-009#N8-N10).
 */
export interface AuctionCompletedPayload {
  auction_id: AuctionId;
  status: "completed";
  result: AuctionResult;
}

/**
 * Полный перечень типов межоператорских событий специального аукциона.
 */
export type AuctionEventType = "auction.announced" | "auction.announcement_updated" | "auction.collateral_status_updated" | "auction.bidding_started" | "auction.bid_accepted" | "auction.bidding_extended" | "auction.paused" | "auction.resumed" | "auction.closing_started" | "auction.completed" | "auction.failed" | "auction.cancelled";

/**
 * Событие: аукцион признан несостоявшимся (< 2 участников подали ставки); задатки участников подлежат разблокировке.
 */
export interface AuctionFailedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "auction.failed";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: AuctionFailedPayload;
}

/**
 * Полезная нагрузка события признания аукциона несостоявшимся (closing -> failed; NC-009#N2).
 */
export interface AuctionFailedPayload {
  auction_id: AuctionId;
  status: "failed";
  result: AuctionResult;
}

/**
 * Основание признания специального аукциона несостоявшимся (NC-009#N2).
 */
export type AuctionFailureReason = "no_bids" | "fewer_than_two_bidders";

/**
 * Финансовые условия аукциона: стартовая цена, нормативы сбора и задатка, порог антидемпинга (NC-010#N1, N5-N7, N11).
 */
export interface AuctionFinancialTerms {
  currency: CurrencyCode;
  start_price: PriceMoney;
  operator_fee_percent: number;
  base_collateral_percent: number;
  anti_dumping_discount_percent: number;
  /**
   * Пороговая сумма (80 % от start_price.with_nds), при достижении или снижении ниже которой требуется дополнительный задаток (NC-010#N7, Q-027).
   */
  anti_dumping_trigger_price: Money;
  /**
   * [ЗАГОТОВКА до Q-001] Опциональный минимальный шаг снижения цены, если он будет установлен регламентом (NC-009#N11, Q-001, Q-028).
   */
  min_step_amount?: Money;
}

/**
 * Глобальный идентификатор аукциона между площадками, предварительный формат <master>:<local_id> (Q-007).
 */
export type AuctionId = string;

/**
 * Позиция предмета закупки в составе объявления специального аукциона (NC-008#N5).
 */
export interface AuctionItem {
  item_id: number;
  work_service_kind: WorkOrServiceKind;
  ktru_code: KtruCode;
  title: string;
  specification: string;
  unit_code: string;
  quantity: number;
  unit_start_price: PriceMoney;
  line_start_total: PriceMoney;
  execution_place: string;
  execution_term: string;
  current_unit_price?: PriceMoney;
}

/**
 * Событие: торги временно приостановлены мастером с сохранением остатка таймера.
 */
export interface AuctionPausedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "auction.paused";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: AuctionPausedPayload;
}

/**
 * Полезная нагрузка события постановки торгов на паузу (bidding -> paused).
 */
export interface AuctionPausedPayload {
  auction_id: AuctionId;
  status: "paused";
  paused_at: string;
  remaining_seconds: number;
  reason: PauseReason;
  comment?: string;
}

/**
 * Итоговый результат завершённого или несостоявшегося аукциона (NC-009#N2, NC-009#N8-N10).
 */
export interface AuctionResult {
  outcome: "completed" | "failed";
  decided_at: string;
  unique_bidders_count: number;
  accepted_bids_count: number;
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

/**
 * Событие: торги возобновлены после паузы.
 */
export interface AuctionResumedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "auction.resumed";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: AuctionResumedPayload;
}

/**
 * Полезная нагрузка события возобновления торгов после паузы (paused -> bidding).
 */
export interface AuctionResumedPayload {
  auction_id: AuctionId;
  status: "bidding";
  resumed_at: string;
  new_effective_ends_at: string;
}

/**
 * Расписание и таймеры проведения специального аукциона (NC-008#N5, NC-008#N6, Q-019).
 */
export interface AuctionSchedule {
  announced_at: string;
  /**
   * Первый день периода проведения аукциона из объявления (NC-008#N5).
   */
  bidding_period_start_date: string;
  /**
   * Последний день периода проведения аукциона из объявления (NC-008#N5).
   */
  bidding_period_end_date: string;
  bidding_starts_at: string;
  scheduled_ends_at: string;
  /**
   * Фактический момент окончания приёма ставок с учётом продлений и пауз.
   */
  effective_ends_at: string;
  /**
   * Зафиксированный остаток таймера в секундах, когда аукцион находится в статусе paused.
   */
  paused_remaining_seconds?: number;
  closed_at?: string;
}

/**
 * Межоператорский статус жизненного цикла специального аукциона (RFC-007).
 */
export type AuctionStatus = "announced" | "bidding" | "paused" | "closing" | "completed" | "failed" | "cancelled";

/**
 * Формальное описание правил конкретного статуса AuctionStatus: допустимые команды, переходы и видимость участников.
 */
export interface AuctionStatusDescriptor {
  status: AuctionStatus;
  is_terminal: boolean;
  accepts_bids: boolean;
  accepts_collateral_updates: boolean;
  /**
   * Раскрываются ли наименования и ИНН участников ставок в ответах чтения и событиях (NC-009#N14).
   */
  discloses_bidders: boolean;
  allowed_commands: AuctionCommandType[];
  allowed_next_statuses: AuctionStatus[];
}

/**
 * Разбивка предложенной цены участника по отдельной позиции объявления.
 */
export interface BidItemPrice {
  item_id: number;
  unit_price: PriceMoney;
  line_total: PriceMoney;
}

/**
 * Типизированные коды доменного отказа при попытке подачи ставки SubmitBidCommand (возвращаются с HTTP 200 OK в SubmitBidResult { accepted: false }; ошибки подписи оператора и прав доступа возвращаются на HTTP-уровне 401/403; NC-009#N5, NC-010#N12, Q-001, Q-002, SRC-025).
 */
export type BidRejectionCode = "auction_not_in_bidding" | "bidding_window_expired" | "bidder_not_in_shortlist" | "price_not_lower_than_current" | "step_violation" | "equal_price_not_allowed" | "duplicate_consecutive_leader_bid" | "insufficient_collateral" | "insufficient_additional_collateral" | "stale_expected_price" | "invalid_participant_signature";

/**
 * Канонический ключ участника в расчёте рейтинга и проверке уникальности на торгах (Q-010, Q-011, SRC-025): пара (inn, branch_key), где branch_key == "" для головной организации. Не содержит локальных полей площадки-отправителя.
 */
export interface CanonicalParticipantKey {
  /**
   * ИНН / STIR организации.
   */
  inn: string;
  /**
   * Канонический ключ филиала в межоператорском обмене (пустая строка "" для головной организации). По решению проекта два филиала с одним ИНН считаются разными участниками (Q-010, SRC-025).
   */
  branch_key: string;
}

/**
 * Требуемое действие оператора участника над заблокированным задатком по итогам завершения аукциона (NC-010#N8, NC-010#N9).
 */
export type CollateralReleaseAction = "release" | "hold_until_contract_end";

/**
 * Состояние обеспечения (задатка 3 %, сбора 0,5 % и доп. задатка) в межоператорском обмене (NC-010#N5-N10, Q-002).
 */
export type CollateralStatus = "required" | "locked" | "additional_locked" | "released" | "forfeited";

/**
 * Структурированная ошибка HTTP-уровня (400/401/403/404/409/422/429/5xx). Ожидаемые доменные исходы команд с явным флагом (accepted: false, released: false, received_before_deadline: false) возвращаются с HTTP 200 OK в CommandResponse<TResult>, а не через CommandError (RFC-011, SRC-025).
 */
export interface CommandError {
  code: string;
  message: string;
  details?: Record<string, unknown>;
}

/**
 * Предмет рассмотрения пункта повестки комиссии по паре участник × код КТРУ (NC-007#N3, NC-007#N17).
 */
export type CommissionAgendaAction = "inclusion" | "exclusion" | "semiannual_review";

/**
 * Пункт повестки сессии комиссии на специальном портале в разрезе участник × код КТРУ (NC-007#N17, NC-007#N18, NC-007#N22).
 */
export interface CommissionAgendaItem {
  agenda_item_id: string;
  participant: OrganizationRef;
  leading_operator: OperatorCode;
  long_list_id: LongListId;
  ktru_code: KtruCode;
  agenda_action: CommissionAgendaAction;
  /**
   * Подтверждённый общий балл рейтинга как входное поле для комиссии; ночной расчёт формализуется отдельно (SRC-018, NC-005#N15).
   */
  rating_score: number;
  rating_band: RatingScoreBand;
}

/**
 * Итоговый исход рассмотрения пункта повестки комиссией или правилом истечения срока (NC-007#N25-N27).
 */
export type CommissionDecisionOutcome = "included_by_vote" | "included_auto_no_decision_60_plus" | "deferred_no_decision_40_59" | "inclusion_rejected" | "excluded_by_vote" | "retained_on_review";

/**
 * Событие спецпортала: решение комиссии подписано председателем и автоматически передано всем операторам для публикации.
 */
export interface CommissionDecisionPublishedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события спецпортала (Q-020).
   */
  event_id: EventId;
  kind: "event";
  type: "commission.decision_published";
  schema_version: "1.0";
  sender: "special_portal";
  entity_type: "commission_session";
  entity_id: CommissionSessionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  portal_signature: PortalSignature;
  payload: CommissionDecisionPublishedPayload;
}

/**
 * Полезная нагрузка события автоматической рассылки опубликованного решения комиссии операторам (NC-007#N15, NC-007#N29, NC-007#N30, PPT-short-list-decision-intake).
 */
export interface CommissionDecisionPublishedPayload {
  decision: CommissionDecisionRecord;
}

/**
 * Опубликованное решение комиссии по паре участник × код КТРУ без раскрытия персональных голосов членов (NC-007#N28-N31, PPT-short-list-decision-intake).
 */
export interface CommissionDecisionRecord {
  decision_id: string;
  session_id: CommissionSessionId;
  agenda_item_id: string;
  participant: OrganizationRef;
  ktru_code: KtruCode;
  agenda_action: CommissionAgendaAction;
  rating_score: number;
  quorum_reached: boolean;
  votes_for: number;
  votes_against: number;
  /**
   * Обязательные письменные обоснования голосов «против» без указания ФИО голосовавших членов (NC-007#N21, NC-007#N30, NC-007#N31).
   */
  against_justifications: string[];
  tie_broken_by_chairman?: boolean;
  outcome: CommissionDecisionOutcome;
  decided_at: string;
  /**
   * ЭЦП председателя комиссии, подтверждающая оформленное решение (NC-007#N29).
   */
  chairman_signature: OfficialSignature;
}

/**
 * Вид справки или заключения, передаваемого оператором в кабинет комиссии (NC-007#N18, NC-007#N19).
 */
export type CommissionOperatorNoteKind = "leading_operator_brief" | "additional_conclusion";

/**
 * Детальный снимок сессии комиссии вместе с опубликованными решениями (Q-020).
 */
export interface CommissionSessionDetail {
  session_id: CommissionSessionId;
  state_version: number;
  session_kind: CommissionSessionKind;
  status: CommissionSessionStatus;
  opened_at: string;
  /**
   * Дедлайн подачи дополнительных справок и заключений представителями операторов — 3 рабочих дня после открытия (NC-007#N19).
   */
  operator_notes_ends_at: string;
  /**
   * Дедлайн завершения электронного голосования членов комиссии — 5 рабочих дней после открытия (NC-007#N20).
   */
  voting_ends_at: string;
  finalized_at?: string;
  agenda_items: CommissionAgendaItem[];
  decisions: CommissionDecisionRecord[];
  /**
   * ЭЦП специального портала; обязательна в ответе GET-снимка (Q-020).
   */
  portal_signature?: PortalSignature;
}

/**
 * Глобальный идентификатор сессии голосования комиссии на специальном портале (RFC-008, NC-007#N16).
 */
export type CommissionSessionId = string;

/**
 * Вид сессии голосования комиссии на специальном информационном портале (NC-007#N3, NC-007#N16).
 */
export type CommissionSessionKind = "monthly" | "semiannual_review";

/**
 * Страница списка сессий комиссии на специальном портале (GET /v1/commission/sessions).
 */
export interface CommissionSessionListResponse {
  items: CommissionSessionSummary[];
  total: number;
  limit: number;
  offset: number;
}

/**
 * Событие спецпортала: открыта сессия комиссии, запущены окна 3 р.д. для справок операторов и 5 р.д. для голосования.
 */
export interface CommissionSessionOpenedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события спецпортала (Q-020).
   */
  event_id: EventId;
  kind: "event";
  type: "commission.session_opened";
  schema_version: "1.0";
  sender: "special_portal";
  entity_type: "commission_session";
  entity_id: CommissionSessionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  portal_signature: PortalSignature;
  payload: CommissionSessionOpenedPayload;
}

/**
 * Полезная нагрузка события открытия сессии голосования комиссии на специальном портале (NC-007#N16-N20).
 */
export interface CommissionSessionOpenedPayload {
  session: CommissionSessionSummary;
}

/**
 * Внешний статус сессии комиссии на специальном портале с точки зрения операторов (NC-007#N19, NC-007#N20, NC-007#N28).
 */
export type CommissionSessionStatus = "open_for_notes" | "voting" | "finalized";

/**
 * Сводка сессии голосования комиссии на специальном информационном портале (NC-007#N16-N20, Q-006).
 */
export interface CommissionSessionSummary {
  session_id: CommissionSessionId;
  state_version: number;
  session_kind: CommissionSessionKind;
  status: CommissionSessionStatus;
  opened_at: string;
  /**
   * Дедлайн подачи дополнительных справок и заключений представителями операторов — 3 рабочих дня после открытия (NC-007#N19).
   */
  operator_notes_ends_at: string;
  /**
   * Дедлайн завершения электронного голосования членов комиссии — 5 рабочих дней после открытия (NC-007#N20).
   */
  voting_ends_at: string;
  finalized_at?: string;
  agenda_items: CommissionAgendaItem[];
}

/**
 * Подтверждённая ведущим оператором лицензия или разрешение участника по коду КТРУ (NC-004#N6, NC-004#N9, NC-004#N12).
 */
export interface ConfirmedLicenseSummary {
  license_number: string;
  issuer: string;
  scope?: string;
  issued_at?: string;
  expires_at?: string;
  is_valid: boolean;
  document?: DocumentRef;
}

/**
 * Подтверждённые ведущим оператором сведения о работниках или технике по коду КТРУ (NC-004#N6, NC-004#N9, NC-004#N12).
 */
export interface ConfirmedResourceSummary {
  /**
   * Требуется ли подтверждение по данному направлению («по направлениям, где это требуется», NC-004#N6).
   */
  required: boolean;
  confirmed_count: number;
  summary?: string;
}

/**
 * Событие: договор полностью исполнен; оператор победителя вправе разблокировать удерживаемый задаток.
 */
export interface ContractCompletedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "contract.completed";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "contract_record";
  entity_id: ContractId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: ContractCompletedPayload;
}

/**
 * Полезная нагрузка события полного исполнения договора — триггер разблокировки задатка победителя (NC-011#N9, NC-010#N9, PPT-collateral-release-trigger).
 */
export interface ContractCompletedPayload {
  contract_id: ContractId;
  completed_at: string;
  completed_on_time: boolean;
  collateral_release_eligible: boolean;
  contract: ContractRecord;
}

/**
 * Событие: зафиксирован заключённый договор с суммой в тийинах, кодом КТРУ и сроком исполнения.
 */
export interface ContractConcludedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "contract.concluded";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "contract_record";
  entity_id: ContractId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: ContractConcludedPayload;
}

/**
 * Полезная нагрузка события заключения договора (или выгрузки договора за прошлые 24 месяца; NC-011#N5, NC-011#N15).
 */
export interface ContractConcludedPayload {
  contract: ContractRecord;
}

/**
 * Событие: расторжение помечено новой записью (replaces_operation_id) как спорное и исключено из расчёта K3 до разрешения спора.
 */
export interface ContractDisputeMarkedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "contract.dispute_marked";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "contract_record";
  entity_id: ContractId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: ContractDisputeMarkedPayload;
}

/**
 * Полезная нагрузка новой записи о пометке расторжения спорным после пояснения участника (NC-011#N12, NC-011#N13, PPT-execution-dispute-flag).
 */
export interface ContractDisputeMarkedPayload {
  contract_id: ContractId;
  participant_explanation: string;
  supporting_documents?: DocumentRef[];
  is_disputed: true;
  marked_at: string;
  contract: ContractRecord;
}

/**
 * Событие: спор по расторжению разрешён решением суда или Агентства новой подписанной записью (replaces_operation_id).
 */
export interface ContractDisputeResolvedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "contract.dispute_resolved";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "contract_record";
  entity_id: ContractId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: ContractDisputeResolvedPayload;
}

/**
 * Полезная нагрузка новой записи о разрешении спора по расторжению решением суда или Агентства (NC-011#N14, PPT-execution-dispute-flag).
 */
export interface ContractDisputeResolvedPayload {
  contract_id: ContractId;
  resolution_authority: DisputeResolutionAuthority;
  authority_document: DocumentRef;
  final_fault_party: ContractTerminationParty;
  is_disputed: false;
  resolved_at: string;
  contract: ContractRecord;
}

/**
 * Типы внешних команд по сведениям об исполнении договора (RFC-009, Q-016).
 */
export type ContractExecutionCommandType = "contract.submit_termination_explanation" | "contract.report_execution_error";

/**
 * Перечень типов вебхук-событий исполнения договоров (NC-011#N5-N15, RFC-009).
 */
export type ContractExecutionEventType = "contract.concluded" | "contract.winner_refused" | "contract.stage_completed" | "contract.term_extended" | "contract.completed" | "contract.terminated" | "contract.dispute_marked" | "contract.dispute_resolved" | "contract.execution_error_resolved";

/**
 * Статус договора в межоператорском обмене сведениями об исполнении (NC-011#N5-N10, RFC-009).
 */
export type ContractExecutionStatus = "concluded" | "completed" | "terminated";

/**
 * Основание продления срока исполнения договора, не считающееся отрицательным показателем участника (NC-011#N8, NC-005#N18).
 */
export type ContractExtensionReason = "mutual_agreement" | "customer_fault" | "force_majeure";

/**
 * Запись о продлении срока исполнения договора по уважительному основанию (NC-011#N8, NC-005#N18).
 */
export interface ContractExtensionRecord {
  contract_id: ContractId;
  previous_due_at: string;
  new_due_at: string;
  reason: ContractExtensionReason;
  supporting_document?: DocumentRef;
  recorded_at: string;
}

/**
 * Глобально уникальный идентификатор договора в межоператорском обмене (PPT-execution-contract-id-unique, RFC-009, Q-007).
 */
export type ContractId = string;

/**
 * Страница реестра договоров и сведений об их исполнении (GET /v1/contracts).
 */
export interface ContractListResponse {
  items: ContractRecord[];
  total: number;
  limit: number;
  offset: number;
}

/**
 * Карточка договора и сведений о его исполнении в межоператорском обмене (NC-011#N3-N15, PPT-execution-contract-id-unique, PPT-execution-dispute-flag).
 */
export interface ContractRecord {
  contract_id: ContractId;
  state_version: number;
  /**
   * Оператор, в электронной системе которого заключён договор и зафиксированы сведения (NC-011#N3, Q-016).
   */
  recording_operator: OperatorCode;
  auction_id?: AuctionId;
  status: ContractExecutionStatus;
  customer: OrganizationRef;
  participant: OrganizationRef;
  participant_operator?: OperatorCode;
  ktru_code: KtruCode;
  contract_amount: PriceMoney;
  concluded_at: string;
  due_at: string;
  completed_at?: string;
  completed_on_time?: boolean;
  terminated_at?: string;
  termination_reason?: string;
  termination_fault_party?: ContractTerminationParty;
  termination_document?: DocumentRef;
  participant_explanation?: string;
  /**
   * Признак спорного расторжения: пока true, расторжение исключено из расчёта K3 до новой записи о разрешении спора (NC-011#N13, PPT-execution-dispute-flag).
   */
  is_disputed: boolean;
  /**
   * Признак исторического договора за прошлые 24 месяца до вступления постановления в силу (NC-011#N15, Q-004).
   */
  is_historical_24m: boolean;
  /**
   * ЭЦП оператора договора; обязательна в ответе GET-снимка (Q-020).
   */
  owner_signature?: OperatorSignature;
}

/**
 * Событие: выполнен этап исполнения договора и подписан документ о приёмке.
 */
export interface ContractStageCompletedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "contract.stage_completed";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "contract_record";
  entity_id: ContractId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: ContractStageCompletedPayload;
}

/**
 * Полезная нагрузка события выполнения этапа договора / подписания акта приёмки (NC-011#N7).
 */
export interface ContractStageCompletedPayload {
  stage: ContractStageRecord;
  contract: ContractRecord;
}

/**
 * Выполненный этап исполнения договора / подписанный акт приёмки (NC-011#N7).
 */
export interface ContractStageRecord {
  stage_id: string;
  contract_id: ContractId;
  stage_title: string;
  stage_amount: PriceMoney;
  completed_at: string;
  completed_on_time: boolean;
  acceptance_document?: DocumentRef;
}

/**
 * Формальное описание правил статуса договора ContractExecutionStatus.
 */
export interface ContractStatusDescriptor {
  status: ContractExecutionStatus;
  is_terminal: boolean;
  triggers_winner_collateral_decision: boolean;
  allowed_commands: ContractExecutionCommandType[];
  allowed_next_statuses: ContractExecutionStatus[];
}

/**
 * Событие: срок исполнения договора продлён по взаимному соглашению, вине заказчика или форс-мажору.
 */
export interface ContractTermExtendedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "contract.term_extended";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "contract_record";
  entity_id: ContractId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: ContractTermExtendedPayload;
}

/**
 * Полезная нагрузка события продления срока исполнения договора (NC-011#N8, NC-005#N18).
 */
export interface ContractTermExtendedPayload {
  extension: ContractExtensionRecord;
  contract: ContractRecord;
}

/**
 * Событие: договор расторгнут с фиксацией основания, стороны причины и подтверждающего документа.
 */
export interface ContractTerminatedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "contract.terminated";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "contract_record";
  entity_id: ContractId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: ContractTerminatedPayload;
}

/**
 * Полезная нагрузка события расторжения договора (NC-011#N10, NC-011#N11, PPT-collateral-release-trigger).
 */
export interface ContractTerminatedPayload {
  contract_id: ContractId;
  terminated_at: string;
  reason_text: string;
  fault_party: ContractTerminationParty;
  supporting_document: DocumentRef;
  participant_explanation?: string;
  /**
   * Срок 5 рабочих дней на внесение пояснения участником (NC-011#N12).
   */
  explanation_due_at: string;
  is_disputed: boolean;
  collateral_release_eligible: boolean;
  contract: ContractRecord;
}

/**
 * Сторона или обстоятельство, ставшие причиной расторжения договора (NC-011#N10, NC-005#N18, NC-005#N19).
 */
export type ContractTerminationParty = "participant" | "customer" | "force_majeure" | "mutual_agreement";

/**
 * Детализация расчёта одного критерия K1–K4 с явным различением пустой базы (0/0) и 0 процентов (PPT-rating-empty-base-distinct, Q-004, Q-011).
 */
export interface CriterionScoreDetail {
  numerator: number;
  denominator: number;
  /**
   * Равно true при denominator == 0 («договоры / победы отсутствуют» — не путать с 0 %; PPT-rating-empty-base-distinct).
   */
  has_empty_base: boolean;
  /**
   * Рассчитанный процент показателя для отображения (0.00..100.00); null при denominator == 0 (NC-005#N5, Q-004).
   */
  percentage: number | null;
  /**
   * Детерминированный процент в целых базисных пунктах (0..10000, где 10000 == 100.00 %, полуцелое округление half-up; null при denominator == 0) для канонического SHA-256 без float-дрейфа (Q-004, Q-011, SRC-025).
   */
  percentage_bp: number | null;
  points: number;
}

/**
 * Валюта специального аукциона.
 */
export type CurrencyCode = "UZS";

/**
 * Суточный пакет сводных показателей оператора за последние 24 месяца, передаваемый до 02:00 (NC-006#N2, PPT-reconciliation-previous-day-kept).
 */
export interface DailyOperatorMetricsPackage {
  rating_day: RatingDayId;
  source_operator: OperatorCode;
  state_version?: number;
  window_24m_from: string;
  window_24m_cutoff_at: string;
  package_sha256: string;
  participants: ParticipantOperatorMetrics[];
  /**
   * ЭЦП оператора-отправителя; обязательна в ответе GET-снимка (Q-020).
   */
  operator_signature?: OperatorSignature;
}

/**
 * Событие оператора (до 02:00): опубликован пакет явных сводных счётчиков за последние 24 месяца; entity_id имеет формат <YYYY-MM-DD>:<operator> для единого ключа потока (entity_type, entity_id) без участия sender (SRC-025).
 */
export interface DailyOperatorMetricsPublishedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "rating.daily_metrics_published";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "rating_daily_metrics";
  entity_id: RatingDailyMetricsId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: DailyOperatorMetricsPublishedPayload;
}

/**
 * Полезная нагрузка события публикации оператором суточного пакета сводных показателей до 02:00 (NC-006#N2).
 */
export interface DailyOperatorMetricsPublishedPayload {
  package: DailyOperatorMetricsPackage;
}

/**
 * [ПРЕДЛОЖЕНИЕ СПЕЦПОРТАЛУ, Q-022] Единый манифест входного среза дня из 4 пакетов операторов, исключающий расхождение хешей из-за сетевой гонки в 02:00 (PPT-reconciliation-common-input). Fallback без манифеста — жёсткий cutoff 02:00 по подписанным пакетам.
 */
export interface DailyRatingInputManifest {
  rating_day: RatingDayId;
  state_version?: number;
  cutoff_at: string;
  locked_at: string;
  inputs: OperatorInputSelection[];
  /**
   * ЭЦП специального портала; обязательна в ответе GET-снимка (Q-020).
   */
  portal_signature?: PortalSignature;
}

/**
 * Событие спецпортала (после 02:00): зафиксирован единый список 4 входных пакетов для всех операторов (свежие и fallback за вчера).
 */
export interface DailyRatingInputManifestLockedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события спецпортала (Q-020).
   */
  event_id: EventId;
  kind: "event";
  type: "rating.input_manifest_locked";
  schema_version: "1.0";
  sender: "special_portal";
  entity_type: "rating_day";
  entity_id: RatingDayId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  portal_signature: PortalSignature;
  payload: DailyRatingInputManifestLockedPayload;
}

/**
 * Полезная нагрузка события фиксации единого манифеста 4 входных пакетов дня сразу после 02:00 (NC-006#N10, PPT-reconciliation-common-input).
 */
export interface DailyRatingInputManifestLockedPayload {
  manifest: DailyRatingInputManifest;
}

/**
 * Орган, разрешивший спор о причине расторжения договора (NC-011#N14).
 */
export type DisputeResolutionAuthority = "court" | "agency";

/**
 * Метаданные и контрольная сумма документа объявления или проекта договора.
 */
export interface DocumentRef {
  document_id: string;
  filename: string;
  content_type: string;
  size_bytes: number;
  /**
   * SHA-256 содержимого файла в hex-представлении.
   */
  sha256: string;
  /**
   * HTTPS-ссылка для чтения файла у владельца объекта.
   */
  download_url?: string;
}

/**
 * Глобально уникальный идентификатор подписанной записи события в межоператорском обмене, используемый в ссылках replaces_operation_id / target_operation_id / metrics_operation_id (Q-020, PPT-exchange-correction-link).
 */
export type EventId = string;

/**
 * Участник сетевого обмена: четыре оператора площадок и специальный информационный портал (doc/participants.md, Q-006).
 */
export type ExchangeActorCode = "uzex" | "ebirja" | "hayotbirja" | "cooperation" | "special_portal";

/**
 * Результат рассмотрения оператором обращения участника об ошибке в сведениях исполнения договора за 5 р.д. (NC-006#N13, NC-006#N14).
 */
export type ExecutionErrorAppealStatus = "corrected" | "rejected_with_explanation";

/**
 * Событие: оператор договора ответил на обращение участника об ошибке либо внёс исправляющую запись.
 */
export interface ExecutionRecordErrorResolvedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "contract.execution_error_resolved";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "contract_record";
  entity_id: ContractId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: ExecutionRecordErrorResolvedPayload;
}

/**
 * Полезная нагрузка ответа оператора за 5 р.д. на обращение участника об ошибке в сведениях исполнения (NC-006#N14).
 */
export interface ExecutionRecordErrorResolvedPayload {
  appeal_id: string;
  contract_id: ContractId;
  appeal_operation_id: IdempotencyKey;
  resolution_status: ExecutionErrorAppealStatus;
  correction_operation_id?: EventId;
  explanation: string;
  resolved_at: string;
}

/**
 * Постоянный глобально уникальный ключ идемпотентности команды, передаваемый в HTTP-заголовке Idempotency-Key (ADR-008, RFC-011).
 */
export type IdempotencyKey = string;

/**
 * Код позиции классификатора товаров, работ и услуг ЕНКТ / КТРУ (Q-008, Q-013).
 */
export type KtruCode = string;

/**
 * Запись истории владения участником в Long list при назначении и смене ведущего оператора (NC-004#N15, PPT-long-list-record-history).
 */
export interface LeadingOperatorHistoryEntry {
  operator: OperatorCode;
  assigned_at: string;
  ended_at?: string;
  transfer_operation_id?: EventId;
}

/**
 * Квалификация и статус участника Long list в разрезе конкретного кода классификатора КТРУ (PPT-long-list-record-structure, SRC-018).
 */
export interface LongListCodeQualification {
  ktru_code: KtruCode;
  code_status: LongListStatus;
  status_reason?: string;
  licenses_required: boolean;
  licenses: ConfirmedLicenseSummary[];
  specialists: ConfirmedResourceSummary;
  equipment: ConfirmedResourceSummary;
  included_at: string;
  /**
   * Отметка ежедневной проверки срока действия лицензий и разрешений (NC-004#N12, Q-018).
   */
  licenses_checked_at?: string;
  /**
   * Отметка проверки работников и техники не реже одного раза в полугодие (NC-004#N12, Q-018).
   */
  resources_checked_at?: string;
}

/**
 * Изменение статуса конкретного кода КТРУ внутри события смены статуса Long list (SRC-018, Q-018).
 */
export interface LongListCodeStatusChange {
  ktru_code: KtruCode;
  previous_status: LongListStatus;
  new_status: LongListStatus;
  reason?: string;
}

/**
 * Типы внешних межоператорских команд к ведущему оператору записи Long list (RFC-008).
 */
export type LongListCommandType = "long_list.report_issue" | "long_list.request_leading_transfer";

/**
 * Элемент полной неизменяемой истории записи Long list для аудита и передачи при смене ведущего оператора (NC-004#N15, PPT-long-list-record-history, Q-020).
 */
export interface LongListHistoryEntry {
  state_version: number;
  event_id: EventId;
  event_type: string;
  recorded_by_operator: OperatorCode;
  recorded_at: string;
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  snapshot: LongListRecord;
}

/**
 * Полная история записи Long list, передаваемая новому ведущему оператору и доступная для сверки (GET /v1/long-list/{longListId}/history).
 */
export interface LongListHistoryResponse {
  long_list_id: LongListId;
  current_leading_operator: OperatorCode;
  latest_state_version: number;
  history_sha256: string;
  entries: LongListHistoryEntry[];
}

/**
 * Глобальный идентификатор записи участника в Long list (RFC-008, Q-018).
 */
export type LongListId = string;

/**
 * Зарегистрированное сообщение другого оператора о неверных сведениях в записи Long list; направляется одновременно ведущему оператору и на спецпортал, срок 3 р.д. считается от записи на портале (NC-004#N13, NC-004#N14, Q-025).
 */
export interface LongListIssueRecord {
  issue_id: string;
  long_list_id: LongListId;
  issue_operation_id: IdempotencyKey;
  reporter_operator: OperatorCode;
  target_operation_id: EventId;
  target_state_version: number;
  ktru_code?: KtruCode;
  claim_text: string;
  evidence_documents?: DocumentRef[];
  status: LongListIssueStatus;
  reported_at: string;
  /**
   * Нормативный срок ответа или исправления ведущим оператором — 3 рабочих дня от регистрации на спецпортале (NC-004#N14, Q-025).
   */
  response_due_at: string;
  resolved_at?: string;
  resolution_operation_id?: EventId;
  correction_operation_id?: EventId;
  explanation?: string;
}

/**
 * Событие: зафиксировано обоснованное сообщение другого оператора об ошибке в записи Long list (таймер ответа 3 р.д.).
 */
export interface LongListIssueReportedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "long_list.issue_reported";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "long_list_record";
  entity_id: LongListId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: LongListIssueReportedPayload;
}

/**
 * Полезная нагрузка события регистрации сообщения другого оператора о неверных сведениях в Long list (NC-004#N13).
 */
export interface LongListIssueReportedPayload {
  issue: LongListIssueRecord;
}

/**
 * Событие: ведущий оператор исправил запись Long list либо дал мотивированный ответ на сообщение об ошибке.
 */
export interface LongListIssueResolvedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "long_list.issue_resolved";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "long_list_record";
  entity_id: LongListId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: LongListIssueResolvedPayload;
}

/**
 * Полезная нагрузка события ответа ведущего оператора на сообщение об ошибке в течение 3 рабочих дней (NC-004#N14, PPT-long-list-error-report).
 */
export interface LongListIssueResolvedPayload {
  issue_id: string;
  long_list_id: LongListId;
  /**
   * Явная ссылка на сообщение об ошибке, на которое даётся ответ или исправление (PPT-long-list-error-report).
   */
  issue_operation_id: IdempotencyKey;
  resolution_status: "corrected" | "rejected_with_explanation";
  correction_operation_id?: EventId;
  explanation: string;
  resolved_at: string;
}

/**
 * Состояние рассмотрения сообщения другого оператора о неверных сведениях в записи Long list (NC-004#N13, NC-004#N14).
 */
export type LongListIssueStatus = "open" | "corrected" | "rejected_with_explanation";

/**
 * Событие: завершена смена ведущего оператора записи Long list с передачей полной истории операций.
 */
export interface LongListLeadingOperatorTransferredEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "long_list.leading_operator_transferred";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "long_list_record";
  entity_id: LongListId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: LongListLeadingOperatorTransferredPayload;
}

/**
 * Полезная нагрузка события передачи участника и полной истории его записи новому ведущему оператору (NC-004#N15, PPT-long-list-record-history).
 */
export interface LongListLeadingOperatorTransferredPayload {
  long_list_id: LongListId;
  previous_leading_operator: OperatorCode;
  new_leading_operator: OperatorCode;
  history_url: string;
  history_sha256: string;
  transferred_at: string;
  record: LongListRecord;
}

/**
 * Страница каталога записей Long list (GET /v1/long-list).
 */
export interface LongListListResponse {
  items: LongListRecord[];
  total: number;
  limit: number;
  offset: number;
}

/**
 * Запись предварительного списка (Long list), ведомая ведущим оператором и реплицируемая всем операторам и на спецпортал (NC-004#N8-N15, RFC-008).
 */
export interface LongListRecord {
  long_list_id: LongListId;
  state_version: number;
  participant: OrganizationRef;
  /**
   * Текущий ведущий оператор — единственный узел, имеющий право изменять запись (PPT-long-list-single-writer).
   */
  leading_operator: OperatorCode;
  /**
   * Общий статус участника в Long list (результат общеорганизационных проверок ст. 36; SRC-018, Q-018).
   */
  participant_status: LongListStatus;
  status_reason?: string;
  article36_check: Article36CheckSummary;
  /**
   * Подтверждённые сведения и индивидуальный code_status по каждому заявленному коду классификатора (PPT-long-list-record-structure, SRC-018).
   */
  code_qualifications: LongListCodeQualification[];
  included_at: string;
  last_checked_at: string;
  updated_at: string;
  leading_operator_history: LeadingOperatorHistoryEntry[];
  /**
   * ЭЦП текущего ведущего оператора; обязательна в ответе GET-снимка (Q-020, PPT-exchange-creator-signature).
   */
  owner_signature?: OperatorSignature;
}

/**
 * Событие: ведущий оператор включил участника в Long list и разослал запись всем операторам и на спецпортал.
 */
export interface LongListRecordPublishedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "long_list.record_published";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "long_list_record";
  entity_id: LongListId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: LongListRecordPublishedPayload;
}

/**
 * Полезная нагрузка события первичного включения участника в Long list ведущим оператором (NC-004#N8, PPT-long-list-record-distribution).
 */
export interface LongListRecordPublishedPayload {
  record: LongListRecord;
}

/**
 * Событие: ведущий оператор обновил подтверждённые сведения, коды КТРУ или даты проверок записи Long list (при исправлении — со ссылкой replaces_operation_id).
 */
export interface LongListRecordUpdatedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "long_list.record_updated";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "long_list_record";
  entity_id: LongListId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: LongListRecordUpdatedPayload;
}

/**
 * Полезная нагрузка события обновления сведений или исправления записи Long list (NC-004#N11, NC-004#N12, PPT-exchange-correction-link).
 */
export interface LongListRecordUpdatedPayload {
  update_reason: string;
  record: LongListRecord;
}

/**
 * Трёхзначный статус в Long list, применяемый на уровне участника целиком и по каждому коду КТРУ (NC-004#N10, SRC-018, Q-018).
 */
export type LongListStatus = "active" | "suspended" | "excluded";

/**
 * Событие: ведущий оператор изменил статус участника или его квалификации по коду КТРУ (active / suspended / excluded).
 */
export interface LongListStatusChangedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "long_list.status_changed";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "long_list_record";
  entity_id: LongListId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: LongListStatusChangedPayload;
}

/**
 * Полезная нагрузка события смены статуса участника и/или отдельных кодов КТРУ в Long list (NC-004#N10, SRC-018).
 */
export interface LongListStatusChangedPayload {
  long_list_id: LongListId;
  previous_participant_status: LongListStatus;
  new_participant_status: LongListStatus;
  changed_codes: LongListCodeStatusChange[];
  reason: string;
  record: LongListRecord;
}

/**
 * Формальное описание правил статуса LongListStatus (RFC-008).
 */
export interface LongListStatusDescriptor {
  status: LongListStatus;
  is_terminal: boolean;
  eligible_for_rating_and_commission: boolean;
  allowed_commands: LongListCommandType[];
  allowed_next_statuses: LongListStatus[];
}

/**
 * Денежная сумма без налоговой разбивки: задатки, доп. задатки, сборы РКП, пороги и шаг (SRC-017).
 */
export interface Money {
  amount: Tiyin;
  currency: CurrencyCode;
}

/**
 * ЭЦП должностного лица на публикуемом документе, например председателя комиссии на решении (NC-007#N29).
 */
export interface OfficialSignature {
  role: string;
  signer_title?: string;
  pkcs7_b64: string;
  signed_at: string;
}

/**
 * Навигационный код оператора площадки; финальные коды протокола согласуются всеми участниками (doc/participants.md).
 */
export type OperatorCode = "uzex" | "ebirja" | "hayotbirja" | "cooperation";

/**
 * Выбор входного пакета конкретного оператора в едином манифесте расчёта дня после отсечки 02:00 (NC-006#N10, NC-006#N11, PPT-reconciliation-common-input, Q-020).
 */
export interface OperatorInputSelection {
  operator: OperatorCode;
  source_kind: RatingMetricsSourceKind;
  selected_rating_day: RatingDayId;
  metrics_operation_id: EventId;
  package_sha256: string;
  is_late: boolean;
  /**
   * Накопленное число опозданий оператора за текущий месяц; свыше 3 учитывается Агентством (NC-006#N11).
   */
  monthly_late_count: number;
}

/**
 * ЭЦП оператора, создавшего и подписавшего запись межоператорского обмена (PPT-exchange-creator-signature).
 */
export interface OperatorSignature {
  signer_operator: OperatorCode;
  pkcs7_b64: string;
  signed_at: string;
}

/**
 * Срез организации или филиала в межоператорском обмене; одного ИНН недостаточно — два филиала с одним ИНН считаются разными участниками (Q-010, SRC-025).
 */
export interface OrganizationRef {
  /**
   * ИНН / STIR организации.
   */
  inn: string;
  /**
   * Канонический ключ филиала в межоператорском обмене ("" для головной организации; таблица сопоставления локальных кодов площадок согласуется в Q-010, SRC-025).
   */
  branch_key?: string;
  /**
   * Оператор, передавший запись организации.
   */
  source_operator: OperatorCode;
  /**
   * Локальный идентификатор записи у оператора-источника.
   */
  source_company_id: string;
  /**
   * Карта филиальных кодов записи в пространствах кодов, например xt-code, gnk-code, isugf-code.
   */
  branches: Record<string, string>;
  /**
   * Наименование организации или филиала для отображения.
   */
  title: string;
  /**
   * Признак резидента Республики Узбекистан по данным источника.
   */
  is_resident?: boolean;
}

/**
 * Причина сдвига эффективного времени окончания торгов effective_ends_at.
 */
export type OvertimeReason = "anti_sniping_overtime" | "pause_compensation";

/**
 * Действующие подтверждённые рейтинговые показатели конкретного участника (или филиала при указании branch_key) по его кодам КТРУ для отображения в ЛК любого оператора (NC-006#N12, Q-010).
 */
export interface ParticipantActiveRatingResponse {
  inn: string;
  branch_key?: string;
  effective_rating_day: RatingDayId;
  reconciliation_outcome: RatingReconciliationOutcome;
  rows: ParticipantCodeRatingRow[];
}

/**
 * Явные счётчики участника за 24 месяца в разрезе конкретного кода классификатора КТРУ (NC-005#N6, NC-006#N2, Q-004).
 */
export interface ParticipantCodeCounters {
  ktru_code: KtruCode;
  /**
   * Договоры по данному коду КТРУ, срок исполнения которых истёк (знаменатель JSH в K1; NC-005#N6).
   */
  expired_contracts_count: number;
  /**
   * Полностью исполненные договоры по данному коду КТРУ (числитель BSH в K1; NC-005#N6).
   */
  completed_contracts_count: number;
  completed_on_time_contracts_count: number;
  concluded_contracts_count: number;
  terminated_participant_fault_count: number;
  auction_wins_count: number;
  contract_refusals_count: number;
}

/**
 * Строка канонической таблицы результатов рейтинга в разрезе (inn, branch_key, ktru_code) (NC-005#N6-N15, NC-006#N3, PPT-rating-identical-result, Q-010, Q-011).
 */
export interface ParticipantCodeRatingRow {
  /**
   * Канонический ключ участника (inn, branch_key), используемый при сортировке и вычислении table_sha256; два филиала с одним ИНН имеют отдельные строки (Q-010, Q-011, SRC-025).
   */
  participant_key: CanonicalParticipantKey;
  /**
   * Отображаемый срез организации для ЛК; локальные поля площадки (source_operator, source_company_id, title) исключаются из расчёта table_sha256 (Q-011).
   */
  participant: OrganizationRef;
  leading_operator: OperatorCode;
  long_list_id: LongListId;
  ktru_code: KtruCode;
  k1: CriterionScoreDetail;
  k2: CriterionScoreDetail;
  k3: CriterionScoreDetail;
  k4: CriterionScoreDetail;
  total_score: number;
  rating_band: RatingScoreBand;
}

/**
 * Срез сводных показателей одного участника в суточном пакете конкретного оператора до 02:00 (NC-006#N2).
 */
export interface ParticipantOperatorMetrics {
  participant: OrganizationRef;
  overall_counters: ParticipantOverallCounters;
  code_counters: ParticipantCodeCounters[];
}

/**
 * Итог участия конкретного поставщика для определения судьбы его задатка у обслуживающего оператора (PPT-bidding-result-per-participant).
 */
export interface ParticipantOutcome {
  rank: number;
  participant: OrganizationRef;
  participant_operator: OperatorCode;
  best_bid_id: string;
  best_bid_amount: PriceMoney;
  is_winner: boolean;
  is_runner_up: boolean;
  collateral_action: CollateralReleaseAction;
}

/**
 * Явные общеорганизационные счётчики участника за 24 месяца у одного оператора без коллизии имён JSH/BSH (NC-005#N8-N13, NC-006#N2, RFC-009).
 */
export interface ParticipantOverallCounters {
  /**
   * Полностью исполненные договоры с истёкшим сроком по всем кодам (знаменатель BSH в общем примере K2; NC-005#N8, N21).
   */
  expired_completed_contracts_count: number;
  /**
   * Договоры, исполненные в установленный срок по всем кодам (числитель OʻSh в K2; NC-005#N8, N21).
   */
  completed_on_time_contracts_count: number;
  /**
   * Общее количество договоров, заключённых с участником (знаменатель JSH в K3; NC-005#N10).
   */
  concluded_contracts_count: number;
  /**
   * Договоры, расторгнутые по вине участника без активного флага is_disputed (числитель BSHa в K3; NC-005#N10, PPT-execution-dispute-flag).
   */
  terminated_participant_fault_count: number;
  /**
   * Справочно: количество спорных расторжений (is_disputed == true), временно исключённых из K3 (NC-011#N13).
   */
  excluded_disputed_terminations_count: number;
  /**
   * Общее количество признаний участника победителем (знаменатель GʻTH в K4; NC-005#N12).
   */
  auction_wins_count: number;
  /**
   * Количество отказов от заключения договора после победы (числитель BTH в K4; NC-011#N6, NC-005#N12).
   */
  contract_refusals_count: number;
}

/**
 * ЭЦП уполномоченного представителя участника или заказчика.
 */
export interface ParticipantSignature {
  signer_inn: string;
  signer_pinfl?: string;
  pkcs7_b64: string;
  signed_at: string;
}

/**
 * Причина перевода идущего аукциона в статус paused.
 */
export type PauseReason = "non_working_hours" | "administrative_freeze";

/**
 * Типы команд, направляемых операторами на специальный информационный портал (RFC-008, Q-006).
 */
export type PortalPrequalificationCommandType = "commission.submit_operator_note" | "short_list.submit_appeal";

/**
 * ЭЦП специального информационного портала на исходящем событии комиссии или Short list (Q-006, NC-007#N15).
 */
export interface PortalSignature {
  signer: "special_portal";
  pkcs7_b64: string;
  signed_at: string;
}

/**
 * Полный перечень типов вебхук-событий контура предотбора: Long list, комиссия и Short list (RFC-008).
 */
export type PrequalificationEventType = "long_list.record_published" | "long_list.record_updated" | "long_list.status_changed" | "long_list.issue_reported" | "long_list.issue_resolved" | "long_list.leading_operator_transferred" | "commission.session_opened" | "commission.decision_published" | "short_list.admission_updated";

/**
 * Ценовая сумма с разбивкой НДС в тийинах; инвариант: with_nds == without_nds + (nds_amount ?? 0). Все ценовые правила спецаукциона (сравнение ставок, скидка >= 20 %, задаток 3 %, сбор 0,5 %, порог покрытия) считаются по with_nds (SRC-017, Q-027).
 */
export interface PriceMoney {
  currency: CurrencyCode;
  /**
   * Сумма без НДС в тийинах.
   */
  without_nds: Tiyin;
  /**
   * Итоговая сумма с учётом НДС в тийинах (при nds_amount == null равна without_nds).
   */
  with_nds: Tiyin;
  /**
   * Сумма НДС в тийинах; null — если операция или участник без НДС (неплательщик / освобождение).
   */
  nds_amount: Tiyin | null;
  /**
   * Ставка НДС в процентах (например 12 или 0); null — если без НДС.
   */
  nds_rate: number | null;
}

/**
 * Запись принятого ценового предложения: обезличена во время торгов и раскрыта после completed (NC-009#N7, NC-009#N14).
 */
export interface PublicBidEntry {
  bid_id: string;
  /**
   * Единый порядковый номер принятой ставки в книге мастера без совпадения мест (PPT-bidding-single-order).
   */
  sequence_no: number;
  bid_amount: PriceMoney;
  discount_percent: number;
  /**
   * Момент регистрации предложения в системе мастера, определяющий приоритет (NC-009#N7, NC-009#N9).
   */
  accepted_at_master: string;
  participant_operator: OperatorCode;
  /**
   * Обезличенный идентификатор участия для сверки оператором своей ставки без раскрытия ИНН конкурентам.
   */
  participation_token: string;
  /**
   * Заполняется только после перехода аукциона в статус completed (NC-009#N14, NC-009#N15).
   */
  disclosed_participant?: OrganizationRef;
}

/**
 * Глобально уникальный идентификатор суточного пакета сводных счётчиков конкретного оператора в формате <YYYY-MM-DD>:<operator> (например 2027-02-09:hayotbirja); позволяет вести единый ключ потока вебхуков (entity_type, entity_id) без участия sender (NC-006#N2, RFC-011, SRC-025).
 */
export type RatingDailyMetricsId = string;

/**
 * Дата расчётного суточного цикла рейтинга в формате YYYY-MM-DD (NC-006#N2-N6, RFC-009, Q-019).
 */
export type RatingDayId = string;

/**
 * Статус суточного цикла расчёта и сверки рейтинга (02:00 -> 04:00 -> 05:00 -> 06:00; NC-006#N2-N6).
 */
export type RatingDayStatus = "collecting_metrics" | "calculating_scores" | "reconciling_checksums" | "published";

/**
 * Перечень типов вебхук-событий ежесуточного расчёта и сверки рейтинга (NC-006#N2-N10, RFC-009).
 */
export type RatingEventType = "rating.daily_metrics_published" | "rating.input_manifest_locked" | "rating.reconciliation_completed";

/**
 * Источник пакета сводных показателей оператора в манифесте суточного расчёта после отсечки 02:00 (NC-006#N2, NC-006#N10, PPT-reconciliation-common-input).
 */
export type RatingMetricsSourceKind = "fresh_today" | "previous_day_fallback";

/**
 * Событие спецпортала (к 06:00): опубликован итог сверки контрольных сумм (4/4, большинство 3/4 или результаты предыдущего дня).
 */
export interface RatingReconciliationCompletedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события спецпортала (Q-020).
   */
  event_id: EventId;
  kind: "event";
  type: "rating.reconciliation_completed";
  schema_version: "1.0";
  sender: "special_portal";
  entity_type: "rating_day";
  entity_id: RatingDayId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  portal_signature: PortalSignature;
  payload: RatingReconciliationCompletedPayload;
}

/**
 * Полезная нагрузка события завершения сверки контрольных сумм таблиц рейтинга к 05:00–06:00 (NC-006#N5-N9, PPT-reconciliation-outcome-known).
 */
export interface RatingReconciliationCompletedPayload {
  report: RatingReconciliationReport;
}

/**
 * Исход сверки контрольных сумм таблиц рейтинга специальным порталом до 05:00 (NC-006#N5-N9, PPT-reconciliation-outcome-known).
 */
export type RatingReconciliationOutcome = "confirmed_unanimous" | "provisional_majority" | "fallback_previous_day";

/**
 * Итоговый протокол сверки контрольных сумм таблиц рейтинга специальным порталом к 05:00–06:00 (NC-006#N5-N9, PPT-reconciliation-outcome-known, Q-020).
 */
export interface RatingReconciliationReport {
  rating_day: RatingDayId;
  state_version?: number;
  outcome: RatingReconciliationOutcome;
  /**
   * Дата таблицы, действующей с 06:00 (равна вчерашнему подтверждённому дню при fallback_previous_day; NC-006#N9).
   */
  effective_rating_day: RatingDayId;
  effective_table_sha256: string;
  /**
   * HTTPS-ссылка для скачивания канонической таблицы, признанной действующей (единогласие, большинство или предыдущий день).
   */
  effective_table_url: string;
  matching_operators: OperatorCode[];
  mismatching_operators: OperatorCode[];
  missing_checksum_operators: OperatorCode[];
  /**
   * Срок 1 рабочий день для операторов из mismatching_operators на выявление и устранение расхождения (NC-006#N8).
   */
  remediation_due_at?: string;
  reconciled_at: string;
  publish_at: string;
  /**
   * ЭЦП специального портала; обязательна в ответе GET-снимка (Q-020).
   */
  portal_signature?: PortalSignature;
}

/**
 * Каноническая таблица результатов расчёта рейтинга за сутки, от которой берётся контрольная сумма SHA-256 (NC-006#N3, NC-006#N4, Q-011, Q-020).
 */
export interface RatingResultTable {
  rating_day: RatingDayId;
  manifest_operation_id: EventId;
  /**
   * Идентификатор версии правил округления, полуинтервалов и канонизации хеша (открыты в Q-004, Q-011).
   */
  calculation_rules_version: string;
  table_sha256: string;
  rows: ParticipantCodeRatingRow[];
  /**
   * ЭЦП владельца таблицы; обязательна в ответе GET-снимка (Q-020).
   */
  owner_signature?: OperatorSignature;
}

/**
 * Диапазон подтверждённого рейтингового балла для правил автоисхода комиссии (NC-005#N15, NC-007#N26, NC-007#N27).
 */
export type RatingScoreBand = "score_60_plus" | "score_40_59" | "below_40";

/**
 * [ЗАГОТОВКА до Q-002] Команда ведущего оператора участника мастеру на освобождение ранее заявленной предблокировки задатка (Q-002, Q-028).
 */
export interface ReleaseCollateralLockCommand {
  kind: "command";
  type: "auction.release_collateral_lock";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  created_at: string;
  causation_id?: IdempotencyKey;
  operator_signature: OperatorSignature;
  payload: ReleaseCollateralLockPayload;
}

/**
 * [ЗАГОТОВКА до Q-002] Данные команды снятия предварительной блокировки задатка участника, не участвующего в лидерстве (доступна в announced, bidding; Q-002, Q-026, Q-028).
 */
export interface ReleaseCollateralLockPayload {
  auction_id: AuctionId;
  participant: OrganizationRef;
  collateral_lock_ref: string;
  reason?: string;
}

/**
 * Результат обработки команды ReleaseCollateralLockCommand мастером.
 */
export interface ReleaseCollateralLockResult {
  auction_id: AuctionId;
  collateral_lock_ref: string;
  released: boolean;
  decided_at_master: string;
  rejection_message?: string;
}

/**
 * Команда оператора участника мастеру о блокировке или увеличении обеспечения участника (HTTPS POST).
 */
export interface ReportCollateralStatusCommand {
  kind: "command";
  type: "auction.report_collateral_status";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  created_at: string;
  causation_id?: IdempotencyKey;
  operator_signature: OperatorSignature;
  payload: ReportCollateralStatusPayload;
}

/**
 * Данные команды подтверждения блокировки задатка и сбора участника в РКП его ведущего оператора (sender обязан совпадать с leading_operator участника в Long list; NC-010#N6, N10, Q-026, Q-027).
 */
export interface ReportCollateralStatusPayload {
  auction_id: AuctionId;
  participant: OrganizationRef;
  shortlist_admission_ref: ShortListAdmissionId;
  collateral_lock_ref: string;
  collateral_status: "locked" | "additional_locked";
  locked_fee_amount: Money;
  locked_base_collateral_amount: Money;
  locked_additional_collateral_amount?: Money;
  /**
   * Минимальный порог цены ставки с НДС (bid_amount.with_nds), который покрывает заблокированный базовый и дополнительный задаток (NC-010#N7, N11, Q-027).
   */
  covered_min_bid_price: Money;
  locked_at: string;
}

/**
 * Результат обработки команды ReportCollateralStatusCommand мастером.
 */
export interface ReportCollateralStatusResult {
  auction_id: AuctionId;
  collateral_lock_ref: string;
  accepted: boolean;
  covered_min_bid_price: Money;
  recorded_at_master: string;
}

/**
 * Команда оператора участника оператору договора об ошибке в сведениях исполнения договора (HTTPS POST).
 */
export interface ReportExecutionRecordErrorCommand {
  kind: "command";
  type: "contract.report_execution_error";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "contract_record";
  entity_id: ContractId;
  created_at: string;
  causation_id?: IdempotencyKey;
  operator_signature: OperatorSignature;
  payload: ReportExecutionRecordErrorPayload;
}

/**
 * Данные команды обращения участника к оператору, зафиксировавшему неверные сведения об исполнении договора (срок ответа — 5 р.д.; NC-006#N13, NC-006#N14).
 */
export interface ReportExecutionRecordErrorPayload {
  contract_id: ContractId;
  target_operation_id: EventId;
  participant: OrganizationRef;
  claim_text: string;
  supporting_documents?: DocumentRef[];
  submitted_at_operator: string;
  participant_signature: ParticipantSignature;
}

/**
 * Результат регистрации обращения участника об ошибке в сведениях исполнения договора (ответ за 5 р.д.; NC-006#N14).
 */
export interface ReportExecutionRecordErrorResult {
  appeal_id: string;
  contract_id: ContractId;
  response_due_at: string;
  recorded_at_operator: string;
}

/**
 * Команда оператора ведущему оператору и специальному порталу о выявленных неверных сведениях в записи Long list (HTTPS POST, Q-025).
 */
export interface ReportLongListIssueCommand {
  kind: "command";
  type: "long_list.report_issue";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "long_list_record";
  entity_id: LongListId;
  created_at: string;
  causation_id?: IdempotencyKey;
  operator_signature: OperatorSignature;
  payload: ReportLongListIssuePayload;
}

/**
 * Данные команды другого оператора о выявленных неверных сведениях в записи Long list; направляется одновременно ведущему оператору и на спецпортал, срок 3 р.д. отсчитывается от регистрации на портале (NC-004#N13, Q-025).
 */
export interface ReportLongListIssuePayload {
  long_list_id: LongListId;
  /**
   * Идентификатор event_id оспариваемой версии записи Long list (PPT-long-list-error-report, Q-020).
   */
  target_operation_id: EventId;
  target_state_version: number;
  ktru_code?: KtruCode;
  claim_text: string;
  evidence_documents?: DocumentRef[];
}

/**
 * Результат приёма сообщения об ошибке (срок ответа ведущего оператора — 3 рабочих дня от регистрации на спецпортале; NC-004#N14, Q-025).
 */
export interface ReportLongListIssueResult {
  issue_id: string;
  long_list_id: LongListId;
  status: "open";
  response_due_at: string;
  recorded_at: string;
}

/**
 * Команда нового ведущего оператора текущему ведущему оператору на смену ведущего оператора участника (HTTPS POST).
 */
export interface RequestLeadingOperatorTransferCommand {
  kind: "command";
  type: "long_list.request_leading_transfer";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "long_list_record";
  entity_id: LongListId;
  created_at: string;
  causation_id?: IdempotencyKey;
  operator_signature: OperatorSignature;
  payload: RequestLeadingOperatorTransferPayload;
}

/**
 * Данные команды нового выбранного оператора текущему ведущему оператору на передачу записи Long list с полной историей; запрещено при наличии активного заблокированного задатка участника в торгах (NC-004#N15, Q-009, Q-026).
 */
export interface RequestLeadingOperatorTransferPayload {
  long_list_id: LongListId;
  participant: OrganizationRef;
  current_leading_operator: OperatorCode;
  new_leading_operator: OperatorCode;
  requested_at_operator: string;
  statement_document?: DocumentRef;
  /**
   * ЭЦП уполномоченного лица участника, подтверждающая самостоятельный выбор нового ведущего оператора (NC-004#N2, NC-004#N15).
   */
  participant_signature: ParticipantSignature;
}

/**
 * Результат передачи записи Long list новому ведущему оператору.
 */
export interface RequestLeadingOperatorTransferResult {
  long_list_id: LongListId;
  transferred: boolean;
  previous_leading_operator: OperatorCode;
  new_leading_operator: OperatorCode;
  new_state_version: number;
  history_url: string;
  history_sha256: string;
  transferred_at: string;
}

/**
 * Запись допуска участника в отобранном списке (Short list) на специальном портале в разрезе участник × код КТРУ (NC-007#N1, NC-007#N4, Q-006, Q-013).
 */
export interface ShortListAdmission {
  /**
   * Идентификатор записи допуска, передаваемый как shortlist_admission_ref при подаче ставки в аукционе (PPT-short-list-admission-check).
   */
  admission_id: ShortListAdmissionId;
  state_version: number;
  participant: OrganizationRef;
  leading_operator: OperatorCode;
  long_list_id: LongListId;
  ktru_code: KtruCode;
  status: ShortListStatus;
  basis: ShortListDecisionBasis;
  last_decision_id?: string;
  last_session_id?: CommissionSessionId;
  included_at: string;
  updated_at: string;
  valid_until_review_at?: string;
  status_reason?: string;
  /**
   * ЭЦП специального портала; обязательна в ответе GET-снимка (Q-020).
   */
  portal_signature?: PortalSignature;
}

/**
 * Глобальный идентификатор записи допуска участника в Short list по коду КТРУ (RFC-008, Q-006, Q-013).
 */
export type ShortListAdmissionId = string;

/**
 * Страница реестра записей допуска Short list (GET /v1/short-list).
 */
export interface ShortListAdmissionListResponse {
  items: ShortListAdmission[];
  total: number;
  limit: number;
  offset: number;
}

/**
 * Событие спецпортала: обновлён статус допуска участника в Short list (active / suspended / excluded) в разрезе участник × код КТРУ.
 */
export interface ShortListAdmissionUpdatedEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события спецпортала (Q-020).
   */
  event_id: EventId;
  kind: "event";
  type: "short_list.admission_updated";
  schema_version: "1.0";
  sender: "special_portal";
  entity_type: "short_list_admission";
  entity_id: ShortListAdmissionId;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  portal_signature: PortalSignature;
  payload: ShortListAdmissionUpdatedPayload;
}

/**
 * Полезная нагрузка события создания или обновления записи допуска участника в Short list по коду КТРУ (NC-007#N4, PPT-short-list-admission-check, Q-006).
 */
export interface ShortListAdmissionUpdatedPayload {
  previous_status?: ShortListStatus;
  admission: ShortListAdmission;
}

/**
 * Основание установления текущего статуса записи ShortListAdmission (RFC-008).
 */
export type ShortListDecisionBasis = "commission_vote" | "auto_no_decision_60_plus" | "commission_exclusion" | "long_list_status_sync" | "appeal_resolution";

/**
 * Статус записи допуска участника в Short list по коду КТРУ (NC-007#N1, NC-007#N4, PPT-short-list-admission-check).
 */
export type ShortListStatus = "active" | "suspended" | "excluded";

/**
 * Формальное описание правил статуса ShortListStatus для проверки допуска к торгам.
 */
export interface ShortListStatusDescriptor {
  status: ShortListStatus;
  allows_auction_bidding: boolean;
  allowed_next_statuses: ShortListStatus[];
}

/**
 * Полная межоператорская схема сущности «Специальный аукцион» (RFC-007).
 */
export interface SpecialAuction {
  auction_id: AuctionId;
  /**
   * Оператор площадки создания — единственный мастер этого аукциона (ADR-007, PPT-roles-main-operator-known).
   */
  master_operator: OperatorCode;
  state_version: number;
  status: AuctionStatus;
  /**
   * Государственный заказчик из перечня 21 предприятия (NC-001#N6).
   */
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
  /**
   * Текущая наименьшая принятая цена; до первой ставки отсутствует, равна лучшей ставке в ходе торгов (PPT-bidding-current-price-shared).
   */
  current_lowest_price?: PriceMoney;
  leading_bid?: PublicBidEntry;
  /**
   * Число уникальных участников, подавших хотя бы одну принятую ставку; для состоявшегося аукциона требуется >= 2 (NC-009#N2).
   */
  unique_bidders_count: number;
  accepted_bids_count: number;
  result?: AuctionResult;
  cancellation?: AuctionCancellationInfo;
  /**
   * [ЗАГОТОВКА до Q-005] Ссылка на прежний несостоявшийся аукцион при повторном/продлённом раунде (Q-024, Q-028).
   */
  previous_auction_id?: AuctionId;
  master_signature: OperatorSignature;
  updated_at: string;
}

/**
 * Краткая строка каталога аукционов для списков и индекса обнаружения (RFC-001).
 */
export interface SpecialAuctionListItem {
  auction_id: AuctionId;
  master_operator: OperatorCode;
  state_version: number;
  status: AuctionStatus;
  customer: OrganizationRef;
  title: string;
  ktru_codes: KtruCode[];
  start_price: PriceMoney;
  current_lowest_price?: PriceMoney;
  bidding_starts_at: string;
  effective_ends_at: string;
  unique_bidders_count: number;
  updated_at: string;
}

/**
 * Постраничная выдача списка специальных аукционов.
 */
export interface SpecialAuctionListResponse {
  items: SpecialAuctionListItem[];
  total: number;
  limit: number;
  offset: number;
}

/**
 * Команда оператора участника мастеру на подачу ценового предложения (HTTPS POST).
 */
export interface SubmitBidCommand {
  kind: "command";
  type: "auction.submit_bid";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  created_at: string;
  causation_id?: IdempotencyKey;
  operator_signature: OperatorSignature;
  payload: SubmitBidPayload;
}

/**
 * Данные команды подачи ценового предложения участника через его ведущего оператора мастеру (только в статусе bidding; sender обязан совпадать с leading_operator участника; сравнение по bid_amount.with_nds; NC-009#N4-N6, Q-026, Q-027).
 */
export interface SubmitBidPayload {
  auction_id: AuctionId;
  /**
   * Идентичность участника для различения одного и двух участников мастером (PPT-bidding-participant-identity).
   */
  participant: OrganizationRef;
  /**
   * Ссылка на действующую запись допуска участника в Short list по коду закупки (PPT-short-list-admission-check, Q-013, RFC-008).
   */
  shortlist_admission_ref: ShortListAdmissionId;
  /**
   * Ссылка на активную блокировку задатка (и доп. задатка при скидке >= 20 % от start_price.with_nds) у ведущего оператора участника (NC-010#N6, N7, Q-027).
   */
  collateral_lock_ref: string;
  /**
   * Общая предложенная цена по аукциону с разбивкой НДС участника; сравнение и пороги считаются по with_nds (NC-009#N4, N5, Q-027).
   */
  bid_amount: PriceMoney;
  item_prices?: BidItemPrice[];
  /**
   * Опциональная ожидаемая текущая цена для защиты от гонки при одновременном снижении.
   */
  expected_current_lowest_price?: PriceMoney;
  submitted_at_operator: string;
  participant_signature: ParticipantSignature;
}

/**
 * Предметный результат обработки команды SubmitBidCommand мастером.
 */
export interface SubmitBidResult {
  auction_id: AuctionId;
  accepted: boolean;
  state_version: number;
  accepted_bid?: PublicBidEntry;
  effective_ends_at?: string;
  rejection_code?: BidRejectionCode;
  rejection_message?: string;
}

/**
 * Команда оператора специальному информационному порталу на добавление справки в материалы сессии комиссии (HTTPS POST).
 */
export interface SubmitCommissionOperatorNoteCommand {
  kind: "command";
  type: "commission.submit_operator_note";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "commission_session";
  entity_id: CommissionSessionId;
  created_at: string;
  causation_id?: IdempotencyKey;
  operator_signature: OperatorSignature;
  payload: SubmitCommissionOperatorNotePayload;
}

/**
 * Данные команды оператора на внесение дополнительной справки или заключения в кабинет комиссии в течение 3 р.д. (NC-007#N18, NC-007#N19).
 */
export interface SubmitCommissionOperatorNotePayload {
  session_id: CommissionSessionId;
  agenda_item_id: string;
  participant: OrganizationRef;
  ktru_code: KtruCode;
  note_kind: CommissionOperatorNoteKind;
  summary_text: string;
  attachments?: DocumentRef[];
}

/**
 * Результат приёма справки оператора кабинетом комиссии на специальном портале.
 */
export interface SubmitCommissionOperatorNoteResult {
  note_id: string;
  session_id: CommissionSessionId;
  agenda_item_id: string;
  accepted: boolean;
  recorded_at_portal: string;
}

/**
 * Команда оператора специальному порталу на сдачу контрольной суммы суточной таблицы рейтинга до 04:00 (HTTPS POST).
 */
export interface SubmitRatingChecksumCommand {
  kind: "command";
  type: "rating.submit_checksum";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "rating_day";
  entity_id: RatingDayId;
  created_at: string;
  causation_id?: IdempotencyKey;
  operator_signature: OperatorSignature;
  payload: SubmitRatingChecksumPayload;
}

/**
 * Данные команды оператора специальному порталу с контрольной суммой SHA-256 и ссылкой на рассчитанную таблицу рейтинга до 04:00 (NC-006#N3, NC-006#N4, Q-004, Q-011).
 */
export interface SubmitRatingChecksumPayload {
  rating_day: RatingDayId;
  manifest_operation_id: EventId;
  calculation_rules_version: string;
  row_count: number;
  table_sha256: string;
  /**
   * HTTPS-ссылка на неизменяемый снимок таблицы результатов у оператора для получения таблицы большинства порталом (RFC-009).
   */
  result_table_url: string;
  calculated_at: string;
}

/**
 * Результат приёма контрольной суммы таблицы рейтинга специальным порталом.
 */
export interface SubmitRatingChecksumResult {
  rating_day: RatingDayId;
  operator: OperatorCode;
  accepted: boolean;
  received_before_deadline: boolean;
  recorded_at_portal: string;
}

/**
 * [ЗАГОТОВКА до Q-005] Команда оператора специальному порталу на регистрацию возражения участника по решению комиссии (Q-005, Q-028, NC-007#N33).
 */
export interface SubmitShortListAppealCommand {
  kind: "command";
  type: "short_list.submit_appeal";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "short_list_admission";
  entity_id: ShortListAdmissionId;
  created_at: string;
  causation_id?: IdempotencyKey;
  operator_signature: OperatorSignature;
  payload: SubmitShortListAppealPayload;
}

/**
 * [ЗАГОТОВКА до Q-005] Данные команды подачи возражения участника на решение комиссии через его оператора — порядок прил. 7 отсутствует (NC-007#N33, Q-005, Q-028).
 */
export interface SubmitShortListAppealPayload {
  decision_id: string;
  admission_id?: ShortListAdmissionId;
  participant: OrganizationRef;
  ktru_code: KtruCode;
  appeal_text: string;
  supporting_documents?: DocumentRef[];
  submitted_at_operator: string;
  participant_signature: ParticipantSignature;
}

/**
 * [ЗАГОТОВКА до Q-005] Результат регистрации возражения участника на специальном портале (Q-005, Q-028).
 */
export interface SubmitShortListAppealResult {
  appeal_id: string;
  decision_id: string;
  accepted: boolean;
  recorded_at_portal: string;
}

/**
 * Команда оператора участника оператору договора на фиксацию пояснения участника по расторжению (HTTPS POST, открыта развилка Q-016).
 */
export interface SubmitTerminationExplanationCommand {
  kind: "command";
  type: "contract.submit_termination_explanation";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "contract_record";
  entity_id: ContractId;
  created_at: string;
  causation_id?: IdempotencyKey;
  operator_signature: OperatorSignature;
  payload: SubmitTerminationExplanationPayload;
}

/**
 * Данные команды оператора участника оператору договора о внесении пояснения участника по расторжению за 5 р.д. (NC-011#N12, NC-011#N13, Q-016).
 */
export interface SubmitTerminationExplanationPayload {
  contract_id: ContractId;
  termination_operation_id: EventId;
  participant: OrganizationRef;
  explanation_text: string;
  /**
   * Если true, участник оспаривает вину при расторжении -> договор должен получить флаг is_disputed = true (NC-011#N13, PPT-execution-dispute-flag).
   */
  disputes_fault: boolean;
  supporting_documents?: DocumentRef[];
  submitted_at_operator: string;
  participant_signature: ParticipantSignature;
}

/**
 * Результат регистрации пояснения участника по расторжению договора.
 */
export interface SubmitTerminationExplanationResult {
  contract_id: ContractId;
  accepted: boolean;
  is_disputed: boolean;
  recorded_at_operator: string;
}

/**
 * Целое количество тийинов (int64 >= 0, 1 UZS = 100 тийинов; SRC-017).
 */
export type Tiyin = number;

/**
 * Подтверждение приёмки вебхук-события получателем по потоку (entity_type, entity_id) и state_version (HTTP 200 OK, ADR-006, RFC-011, Q-020, SRC-025).
 */
export interface WebhookAck {
  receiver: ExchangeActorCode;
  event_id: EventId;
  sender: ExchangeActorCode;
  entity_type: string;
  entity_id: string;
  state_version: number;
  /**
   * applied — версия == local+1 применена; stale_ignored — версия <= local (дубль или опоздавший вебхук); resync_triggered — версия > local+1, запущен дозапрос пропущенных записей since_version (Q-020).
   */
  status: "applied" | "stale_ignored" | "resync_triggered";
  received_at: string;
}

/**
 * Сведения об отказе победителя от заключения договора после завершения аукциона — вход для K4 и переход права договора к 2-му участнику в контуре договора (NC-011#N6, NC-005#N12, Q-024).
 */
export interface WinnerContractRefusalRecord {
  refusal_id: string;
  state_version?: number;
  auction_id: AuctionId;
  /**
   * Локальный или внешний идентификатор лота, упомянутый в норме (NC-011#N6, Q-007).
   */
  lot_id?: string;
  recording_operator: OperatorCode;
  participant: OrganizationRef;
  participant_operator?: OperatorCode;
  ktru_code?: KtruCode;
  refused_at: string;
  /**
   * Признак перехода предложения заключить договор к участнику со 2-м местом (runner_up; Q-024, NC-009#N16).
   */
  offered_to_runner_up?: boolean;
  supporting_document?: DocumentRef;
  /**
   * ЭЦП оператора договора; обязательна в ответе GET-снимка (Q-020).
   */
  owner_signature?: OperatorSignature;
}

/**
 * Событие: победитель аукциона отказался от заключения договора.
 */
export interface WinnerRefusedContractEvent {
  /**
   * Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).
   */
  event_id: EventId;
  kind: "event";
  type: "contract.winner_refused";
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "contract_refusal";
  entity_id: string;
  /**
   * Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).
   */
  state_version: number;
  created_at: string;
  causation_id?: IdempotencyKey;
  /**
   * Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).
   */
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  payload: WinnerRefusedContractPayload;
}

/**
 * Полезная нагрузка события отказа победителя аукциона от заключения договора (NC-011#N6 -> K4).
 */
export interface WinnerRefusedContractPayload {
  refusal: WinnerContractRefusalRecord;
}

/**
 * Вид предмета закупки специального аукциона: работы или услуги из перечня 83 видов (NC-001#N8).
 */
export type WorkOrServiceKind = "work" | "service";

/** Каталог всех HTTP-операций межоператорского API из main.tsp. */
export const API_OPERATIONS = {
  listAuctions: { method: "GET", path: "/v1/auctions", tag: "Auction Read", operationId: "MasterAuctionReadApi_listAuctions" },
  listAuctionStatuses: { method: "GET", path: "/v1/auctions/statuses", tag: "Auction Read", operationId: "MasterAuctionReadApi_listAuctionStatuses" },
  getAuction: { method: "GET", path: "/v1/auctions/{auctionId}", tag: "Auction Read", operationId: "MasterAuctionReadApi_getAuction" },
  listAuctionBids: { method: "GET", path: "/v1/auctions/{auctionId}/bids", tag: "Auction Read", operationId: "MasterAuctionReadApi_listAuctionBids" },
  submitBid: { method: "POST", path: "/v1/auctions/{auctionId}/commands/bids", tag: "Auction Commands", operationId: "MasterAuctionCommandApi_submitBid" },
  reportCollateralStatus: { method: "POST", path: "/v1/auctions/{auctionId}/commands/collateral", tag: "Auction Commands", operationId: "MasterAuctionCommandApi_reportCollateralStatus" },
  releaseCollateralLock: { method: "POST", path: "/v1/auctions/{auctionId}/commands/collateral-release", tag: "Auction Commands", operationId: "MasterAuctionCommandApi_releaseCollateralLock" },
  listAuctionEvents: { method: "GET", path: "/v1/auctions/{auctionId}/events", tag: "Auction Read", operationId: "MasterAuctionReadApi_listAuctionEvents" },
  listCommissionSessions: { method: "GET", path: "/v1/commission/sessions", tag: "Commission Read", operationId: "SpecialPortalCommissionReadApi_listCommissionSessions" },
  getCommissionSession: { method: "GET", path: "/v1/commission/sessions/{sessionId}", tag: "Commission Read", operationId: "SpecialPortalCommissionReadApi_getCommissionSession" },
  submitCommissionOperatorNote: { method: "POST", path: "/v1/commission/sessions/{sessionId}/commands/operator-notes", tag: "Commission Commands", operationId: "SpecialPortalCommissionCommandApi_submitCommissionOperatorNote" },
  listContracts: { method: "GET", path: "/v1/contracts", tag: "Contracts Read", operationId: "OperatorContractExecutionReadApi_listContracts" },
  getWinnerContractRefusal: { method: "GET", path: "/v1/contracts/refusals/{refusalId}", tag: "Contracts Read", operationId: "OperatorContractExecutionReadApi_getWinnerContractRefusal" },
  listContractStatuses: { method: "GET", path: "/v1/contracts/statuses", tag: "Contracts Read", operationId: "OperatorContractExecutionReadApi_listContractStatuses" },
  getContract: { method: "GET", path: "/v1/contracts/{contractId}", tag: "Contracts Read", operationId: "OperatorContractExecutionReadApi_getContract" },
  reportExecutionRecordError: { method: "POST", path: "/v1/contracts/{contractId}/commands/error-appeals", tag: "Contracts Commands", operationId: "OperatorContractExecutionCommandApi_reportExecutionRecordError" },
  submitTerminationExplanation: { method: "POST", path: "/v1/contracts/{contractId}/commands/termination-explanation", tag: "Contracts Commands", operationId: "OperatorContractExecutionCommandApi_submitTerminationExplanation" },
  listContractEvents: { method: "GET", path: "/v1/contracts/{contractId}/events", tag: "Contracts Read", operationId: "OperatorContractExecutionReadApi_listContractEvents" },
  listLongListRecords: { method: "GET", path: "/v1/long-list", tag: "Long List Read", operationId: "LeadingOperatorLongListReadApi_listLongListRecords" },
  listLongListStatuses: { method: "GET", path: "/v1/long-list/statuses", tag: "Long List Read", operationId: "LeadingOperatorLongListReadApi_listLongListStatuses" },
  getLongListRecord: { method: "GET", path: "/v1/long-list/{longListId}", tag: "Long List Read", operationId: "LeadingOperatorLongListReadApi_getLongListRecord" },
  reportLongListIssue: { method: "POST", path: "/v1/long-list/{longListId}/commands/issues", tag: "Long List Commands", operationId: "LeadingOperatorLongListCommandApi_reportLongListIssue" },
  requestLeadingOperatorTransfer: { method: "POST", path: "/v1/long-list/{longListId}/commands/transfer", tag: "Long List Commands", operationId: "LeadingOperatorLongListCommandApi_requestLeadingOperatorTransfer" },
  listLongListEvents: { method: "GET", path: "/v1/long-list/{longListId}/events", tag: "Long List Read", operationId: "LeadingOperatorLongListReadApi_listLongListEvents" },
  getLongListHistory: { method: "GET", path: "/v1/long-list/{longListId}/history", tag: "Long List Read", operationId: "LeadingOperatorLongListReadApi_getLongListHistory" },
  submitRatingChecksum: { method: "POST", path: "/v1/rating/days/{ratingDay}/commands/checksums", tag: "Rating Commands", operationId: "SpecialPortalRatingCommandApi_submitRatingChecksum" },
  listRatingEvents: { method: "GET", path: "/v1/rating/days/{ratingDay}/events", tag: "Rating Read", operationId: "NightlyRatingReadApi_listRatingEvents" },
  getDailyRatingManifest: { method: "GET", path: "/v1/rating/days/{ratingDay}/manifest", tag: "Rating Read", operationId: "NightlyRatingReadApi_getDailyRatingManifest" },
  getOperatorDailyMetrics: { method: "GET", path: "/v1/rating/days/{ratingDay}/operator-metrics/{operatorCode}", tag: "Rating Read", operationId: "NightlyRatingReadApi_getOperatorDailyMetrics" },
  getDailyRatingReconciliation: { method: "GET", path: "/v1/rating/days/{ratingDay}/reconciliation", tag: "Rating Read", operationId: "NightlyRatingReadApi_getDailyRatingReconciliation" },
  getDailyRatingTable: { method: "GET", path: "/v1/rating/days/{ratingDay}/table", tag: "Rating Read", operationId: "NightlyRatingReadApi_getDailyRatingTable" },
  getParticipantActiveRatings: { method: "GET", path: "/v1/rating/participants/{inn}", tag: "Rating Read", operationId: "NightlyRatingReadApi_getParticipantActiveRatings" },
  listShortListAdmissions: { method: "GET", path: "/v1/short-list", tag: "Short List Read", operationId: "SpecialPortalShortListReadApi_listShortListAdmissions" },
  submitShortListAppeal: { method: "POST", path: "/v1/short-list/commands/appeals", tag: "Short List Commands", operationId: "SpecialPortalShortListCommandApi_submitShortListAppeal" },
  registerLongListIssueAtPortal: { method: "POST", path: "/v1/short-list/commands/long-list/{longListId}/issues", tag: "Short List Commands", operationId: "SpecialPortalShortListCommandApi_registerLongListIssueAtPortal" },
  listShortListStatuses: { method: "GET", path: "/v1/short-list/statuses", tag: "Short List Read", operationId: "SpecialPortalShortListReadApi_listShortListStatuses" },
  getShortListAdmission: { method: "GET", path: "/v1/short-list/{admissionId}", tag: "Short List Read", operationId: "SpecialPortalShortListReadApi_getShortListAdmission" },
  receiveAuctionEvent: { method: "POST", path: "/v1/webhooks/auction-events", tag: "Event Webhooks", operationId: "OperatorEventWebhookApi_receiveAuctionEvent" },
  receiveExecutionEvent: { method: "POST", path: "/v1/webhooks/execution-events", tag: "Event Webhooks", operationId: "OperatorEventWebhookApi_receiveExecutionEvent" },
  receivePrequalificationEvent: { method: "POST", path: "/v1/webhooks/prequalification-events", tag: "Event Webhooks", operationId: "OperatorEventWebhookApi_receivePrequalificationEvent" },
  receiveRatingEvent: { method: "POST", path: "/v1/webhooks/rating-events", tag: "Event Webhooks", operationId: "OperatorEventWebhookApi_receiveRatingEvent" },
} as const;

export type ApiOperationName = keyof typeof API_OPERATIONS;
