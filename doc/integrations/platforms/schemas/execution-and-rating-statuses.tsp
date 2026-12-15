import "./common.tsp";

namespace SpecialAuctionExchange;

@doc("Статус договора в межоператорском обмене сведениями об исполнении (NC-011#N5-N10, RFC-009).")
enum ContractExecutionStatus {
  @doc("Договор заключён и исполняется; возможны этапы исполнения и продление срока (NC-011#N5, N7, N8).")
  concluded: "concluded",

  @doc("Терминальный: договор полностью исполнен; триггер разблокировки задатка победителя (NC-011#N9, PPT-collateral-release-trigger).")
  completed: "completed",

  @doc("Терминальный: договор расторгнут с фиксацией стороны причины и флага спора (NC-011#N10-N14, PPT-execution-dispute-flag).")
  terminated: "terminated",
}

@doc("Основание продления срока исполнения договора, не считающееся отрицательным показателем участника (NC-011#N8, NC-005#N18).")
enum ContractExtensionReason {
  mutual_agreement: "mutual_agreement",
  customer_fault: "customer_fault",
  force_majeure: "force_majeure",
}

@doc("Сторона или обстоятельство, ставшие причиной расторжения договора (NC-011#N10, NC-005#N18, NC-005#N19).")
enum ContractTerminationParty {
  participant: "participant",
  customer: "customer",
  force_majeure: "force_majeure",
  mutual_agreement: "mutual_agreement",
}

@doc("Орган, разрешивший спор о причине расторжения договора (NC-011#N14).")
enum DisputeResolutionAuthority {
  court: "court",
  agency: "agency",
}

@doc("Результат рассмотрения оператором обращения участника об ошибке в сведениях исполнения договора за 5 р.д. (NC-006#N13, NC-006#N14).")
enum ExecutionErrorAppealStatus {
  corrected: "corrected",
  rejected_with_explanation: "rejected_with_explanation",
}

@doc("Типы внешних команд по сведениям об исполнении договора (RFC-009, Q-016).")
enum ContractExecutionCommandType {
  submit_termination_explanation: "contract.submit_termination_explanation",
  report_execution_error: "contract.report_execution_error",
}

@doc("Формальное описание правил статуса договора ContractExecutionStatus.")
model ContractStatusDescriptor {
  status: ContractExecutionStatus;
  is_terminal: boolean;
  triggers_winner_collateral_decision: boolean;
  allowed_commands: ContractExecutionCommandType[];
  allowed_next_statuses: ContractExecutionStatus[];
}

@doc("Источник пакета сводных показателей оператора в манифесте суточного расчёта после отсечки 02:00 (NC-006#N2, NC-006#N10, PPT-reconciliation-common-input).")
enum RatingMetricsSourceKind {
  @doc("Оператор передал сводные показатели за текущий день в установленный срок до 02:00.")
  fresh_today: "fresh_today",

  @doc("Оператор опоздал к 02:00: всеми площадками синхронно применяются его данные за предыдущий день (NC-006#N10).")
  previous_day_fallback: "previous_day_fallback",
}

@doc("Статус суточного цикла расчёта и сверки рейтинга (02:00 -> 04:00 -> 05:00 -> 06:00; NC-006#N2-N6).")
enum RatingDayStatus {
  collecting_metrics: "collecting_metrics",
  calculating_scores: "calculating_scores",
  reconciling_checksums: "reconciling_checksums",
  published: "published",
}

@doc("Исход сверки контрольных сумм таблиц рейтинга специальным порталом до 05:00 (NC-006#N5-N9, PPT-reconciliation-outcome-known).")
enum RatingReconciliationOutcome {
  @doc("Все контрольные суммы 4 операторов совпали: результат подтверждён и публикуется с 06:00 (NC-006#N6).")
  confirmed_unanimous: "confirmed_unanimous",

  @doc("Контрольные суммы разошлись, но определено большинство: временно применяется результат большинства, расхождение устраняется за 1 р.д. (NC-006#N7, NC-006#N8).")
  provisional_majority: "provisional_majority",

  @doc("Большинство не определено (например 2:2): действуют подтверждённые результаты предыдущего дня (NC-006#N9, PPT-reconciliation-previous-day-kept).")
  fallback_previous_day: "fallback_previous_day",
}
