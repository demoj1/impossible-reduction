import "./common.tsp";
import "./execution-and-rating-statuses.tsp";
import "./execution-and-rating.tsp";

namespace SpecialAuctionExchange;

@doc("Перечень типов вебхук-событий исполнения договоров (NC-011#N5-N15, RFC-009).")
enum ContractExecutionEventType {
  concluded: "contract.concluded",
  winner_refused: "contract.winner_refused",
  stage_completed: "contract.stage_completed",
  term_extended: "contract.term_extended",
  completed: "contract.completed",
  terminated: "contract.terminated",
  dispute_marked: "contract.dispute_marked",
  dispute_resolved: "contract.dispute_resolved",
  execution_error_resolved: "contract.execution_error_resolved",
}

@doc("Полезная нагрузка события заключения договора (или выгрузки договора за прошлые 24 месяца; NC-011#N5, NC-011#N15).")
model ContractConcludedPayload {
  contract: ContractRecord;
}

@doc("Событие: зафиксирован заключённый договор с суммой в тийинах, кодом КТРУ и сроком исполнения.")
model ContractConcludedEvent is EventEnvelope<
  "contract.concluded",
  ContractConcludedPayload,
  "contract_record",
  ContractId
>;

@doc("Полезная нагрузка события отказа победителя аукциона от заключения договора (NC-011#N6 -> K4).")
model WinnerRefusedContractPayload {
  refusal: WinnerContractRefusalRecord;
}

@doc("Событие: победитель аукциона отказался от заключения договора.")
model WinnerRefusedContractEvent is EventEnvelope<
  "contract.winner_refused",
  WinnerRefusedContractPayload,
  "contract_refusal",
  string
>;

@doc("Полезная нагрузка события выполнения этапа договора / подписания акта приёмки (NC-011#N7).")
model ContractStageCompletedPayload {
  stage: ContractStageRecord;
  contract: ContractRecord;
}

@doc("Событие: выполнен этап исполнения договора и подписан документ о приёмке.")
model ContractStageCompletedEvent is EventEnvelope<
  "contract.stage_completed",
  ContractStageCompletedPayload,
  "contract_record",
  ContractId
>;

@doc("Полезная нагрузка события продления срока исполнения договора (NC-011#N8, NC-005#N18).")
model ContractTermExtendedPayload {
  extension: ContractExtensionRecord;
  contract: ContractRecord;
}

@doc("Событие: срок исполнения договора продлён по взаимному соглашению, вине заказчика или форс-мажору.")
model ContractTermExtendedEvent is EventEnvelope<
  "contract.term_extended",
  ContractTermExtendedPayload,
  "contract_record",
  ContractId
>;

@doc("Полезная нагрузка события полного исполнения договора — триггер разблокировки задатка победителя (NC-011#N9, NC-010#N9, PPT-collateral-release-trigger).")
model ContractCompletedPayload {
  contract_id: ContractId;
  completed_at: utcDateTime;
  completed_on_time: boolean;
  collateral_release_eligible: boolean;
  contract: ContractRecord;
}

@doc("Событие: договор полностью исполнен; оператор победителя вправе разблокировать удерживаемый задаток.")
model ContractCompletedEvent is EventEnvelope<
  "contract.completed",
  ContractCompletedPayload,
  "contract_record",
  ContractId
>;

@doc("Полезная нагрузка события расторжения договора (NC-011#N10, NC-011#N11, PPT-collateral-release-trigger).")
model ContractTerminatedPayload {
  contract_id: ContractId;
  terminated_at: utcDateTime;
  reason_text: string;
  fault_party: ContractTerminationParty;
  supporting_document: DocumentRef;
  participant_explanation?: string;

  @doc("Срок 5 рабочих дней на внесение пояснения участником (NC-011#N12).")
  explanation_due_at: utcDateTime;

  is_disputed: boolean;
  collateral_release_eligible: boolean;
  contract: ContractRecord;
}

@doc("Событие: договор расторгнут с фиксацией основания, стороны причины и подтверждающего документа.")
model ContractTerminatedEvent is EventEnvelope<
  "contract.terminated",
  ContractTerminatedPayload,
  "contract_record",
  ContractId
>;

@doc("Полезная нагрузка новой записи о пометке расторжения спорным после пояснения участника (NC-011#N12, NC-011#N13, PPT-execution-dispute-flag).")
model ContractDisputeMarkedPayload {
  contract_id: ContractId;
  participant_explanation: string;
  supporting_documents?: DocumentRef[];
  is_disputed: true;
  marked_at: utcDateTime;
  contract: ContractRecord;
}

@doc("Событие: расторжение помечено новой записью (replaces_operation_id) как спорное и исключено из расчёта K3 до разрешения спора.")
model ContractDisputeMarkedEvent is EventEnvelope<
  "contract.dispute_marked",
  ContractDisputeMarkedPayload,
  "contract_record",
  ContractId
>;

@doc("Полезная нагрузка новой записи о разрешении спора по расторжению решением суда или Агентства (NC-011#N14, PPT-execution-dispute-flag).")
model ContractDisputeResolvedPayload {
  contract_id: ContractId;
  resolution_authority: DisputeResolutionAuthority;
  authority_document: DocumentRef;
  final_fault_party: ContractTerminationParty;
  is_disputed: false;
  resolved_at: utcDateTime;
  contract: ContractRecord;
}

@doc("Событие: спор по расторжению разрешён решением суда или Агентства новой подписанной записью (replaces_operation_id).")
model ContractDisputeResolvedEvent is EventEnvelope<
  "contract.dispute_resolved",
  ContractDisputeResolvedPayload,
  "contract_record",
  ContractId
>;

@doc("Полезная нагрузка ответа оператора за 5 р.д. на обращение участника об ошибке в сведениях исполнения (NC-006#N14).")
model ExecutionRecordErrorResolvedPayload {
  appeal_id: string;
  contract_id: ContractId;
  appeal_operation_id: IdempotencyKey;
  resolution_status: ExecutionErrorAppealStatus;
  correction_operation_id?: EventId;
  explanation: string;
  resolved_at: utcDateTime;
}

@doc("Событие: оператор договора ответил на обращение участника об ошибке либо внёс исправляющую запись.")
model ExecutionRecordErrorResolvedEvent is EventEnvelope<
  "contract.execution_error_resolved",
  ExecutionRecordErrorResolvedPayload,
  "contract_record",
  ContractId
>;

@doc("Объединение всех вебхук-событий исполнения договоров.")
union AnyContractExecutionEvent {
  concluded: ContractConcludedEvent,
  winner_refused: WinnerRefusedContractEvent,
  stage_completed: ContractStageCompletedEvent,
  term_extended: ContractTermExtendedEvent,
  completed: ContractCompletedEvent,
  terminated: ContractTerminatedEvent,
  dispute_marked: ContractDisputeMarkedEvent,
  dispute_resolved: ContractDisputeResolvedEvent,
  execution_error_resolved: ExecutionRecordErrorResolvedEvent,
}

@doc("Перечень типов вебхук-событий ежесуточного расчёта и сверки рейтинга (NC-006#N2-N10, RFC-009).")
enum RatingEventType {
  daily_metrics_published: "rating.daily_metrics_published",
  input_manifest_locked: "rating.input_manifest_locked",
  reconciliation_completed: "rating.reconciliation_completed",
}

@doc("Полезная нагрузка события публикации оператором суточного пакета сводных показателей до 02:00 (NC-006#N2).")
model DailyOperatorMetricsPublishedPayload {
  package: DailyOperatorMetricsPackage;
}

@doc("Событие оператора (до 02:00): опубликован пакет явных сводных счётчиков за последние 24 месяца; entity_id имеет формат <YYYY-MM-DD>:<operator> для единого ключа потока (entity_type, entity_id) без участия sender (SRC-025).")
model DailyOperatorMetricsPublishedEvent is EventEnvelope<
  "rating.daily_metrics_published",
  DailyOperatorMetricsPublishedPayload,
  "rating_daily_metrics",
  RatingDailyMetricsId
>;

@doc("Полезная нагрузка события фиксации единого манифеста 4 входных пакетов дня сразу после 02:00 (NC-006#N10, PPT-reconciliation-common-input).")
model DailyRatingInputManifestLockedPayload {
  manifest: DailyRatingInputManifest;
}

@doc("Событие спецпортала (после 02:00): зафиксирован единый список 4 входных пакетов для всех операторов (свежие и fallback за вчера).")
model DailyRatingInputManifestLockedEvent is PortalEventEnvelope<
  "rating.input_manifest_locked",
  DailyRatingInputManifestLockedPayload,
  "rating_day",
  RatingDayId
>;

@doc("Полезная нагрузка события завершения сверки контрольных сумм таблиц рейтинга к 05:00–06:00 (NC-006#N5-N9, PPT-reconciliation-outcome-known).")
model RatingReconciliationCompletedPayload {
  report: RatingReconciliationReport;
}

@doc("Событие спецпортала (к 06:00): опубликован итог сверки контрольных сумм (4/4, большинство 3/4 или результаты предыдущего дня).")
model RatingReconciliationCompletedEvent is PortalEventEnvelope<
  "rating.reconciliation_completed",
  RatingReconciliationCompletedPayload,
  "rating_day",
  RatingDayId
>;

@doc("Объединение всех вебхук-событий ночного расчёта и сверки рейтинга.")
union AnyRatingEvent {
  daily_metrics_published: DailyOperatorMetricsPublishedEvent,
  input_manifest_locked: DailyRatingInputManifestLockedEvent,
  reconciliation_completed: RatingReconciliationCompletedEvent,
}
