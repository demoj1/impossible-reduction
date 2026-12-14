import "./common.tsp";
import "./prequalification-statuses.tsp";
import "./prequalification.tsp";

namespace SpecialAuctionExchange;

@doc("Полный перечень типов вебхук-событий контура предотбора: Long list, комиссия и Short list (RFC-008).")
enum PrequalificationEventType {
  long_list_record_published: "long_list.record_published",
  long_list_record_updated: "long_list.record_updated",
  long_list_status_changed: "long_list.status_changed",
  long_list_issue_reported: "long_list.issue_reported",
  long_list_issue_resolved: "long_list.issue_resolved",
  long_list_leading_operator_transferred: "long_list.leading_operator_transferred",
  commission_session_opened: "commission.session_opened",
  commission_decision_published: "commission.decision_published",
  short_list_admission_updated: "short_list.admission_updated",
}

@doc("Полезная нагрузка события первичного включения участника в Long list ведущим оператором (NC-004#N8, PPT-long-list-record-distribution).")
model LongListRecordPublishedPayload {
  record: LongListRecord;
}

@doc("Событие: ведущий оператор включил участника в Long list и разослал запись всем операторам и на спецпортал.")
model LongListRecordPublishedEvent
  is EventEnvelope<
    "long_list.record_published",
    LongListRecordPublishedPayload,
    "long_list_record",
    LongListId
  >;

@doc("Полезная нагрузка события обновления сведений или исправления записи Long list (NC-004#N11, NC-004#N12, PPT-exchange-correction-link).")
model LongListRecordUpdatedPayload {
  update_reason: string;
  record: LongListRecord;
}

@doc("Событие: ведущий оператор обновил подтверждённые сведения, коды КТРУ или даты проверок записи Long list (при исправлении — со ссылкой replaces_operation_id).")
model LongListRecordUpdatedEvent
  is EventEnvelope<
    "long_list.record_updated",
    LongListRecordUpdatedPayload,
    "long_list_record",
    LongListId
  >;

@doc("Изменение статуса конкретного кода КТРУ внутри события смены статуса Long list (SRC-018, Q-018).")
model LongListCodeStatusChange {
  ktru_code: KtruCode;
  previous_status: LongListStatus;
  new_status: LongListStatus;
  reason?: string;
}

@doc("Полезная нагрузка события смены статуса участника и/или отдельных кодов КТРУ в Long list (NC-004#N10, SRC-018).")
model LongListStatusChangedPayload {
  long_list_id: LongListId;
  previous_participant_status: LongListStatus;
  new_participant_status: LongListStatus;
  changed_codes: LongListCodeStatusChange[];
  reason: string;
  record: LongListRecord;
}

@doc("Событие: ведущий оператор изменил статус участника или его квалификации по коду КТРУ (active / suspended / excluded).")
model LongListStatusChangedEvent
  is EventEnvelope<
    "long_list.status_changed",
    LongListStatusChangedPayload,
    "long_list_record",
    LongListId
  >;

@doc("Полезная нагрузка события регистрации сообщения другого оператора о неверных сведениях в Long list (NC-004#N13).")
model LongListIssueReportedPayload {
  issue: LongListIssueRecord;
}

@doc("Событие: зафиксировано обоснованное сообщение другого оператора об ошибке в записи Long list (таймер ответа 3 р.д.).")
model LongListIssueReportedEvent
  is EventEnvelope<
    "long_list.issue_reported",
    LongListIssueReportedPayload,
    "long_list_record",
    LongListId
  >;

@doc("Полезная нагрузка события ответа ведущего оператора на сообщение об ошибке в течение 3 рабочих дней (NC-004#N14, PPT-long-list-error-report).")
model LongListIssueResolvedPayload {
  issue_id: string;
  long_list_id: LongListId;

  @doc("Явная ссылка на сообщение об ошибке, на которое даётся ответ или исправление (PPT-long-list-error-report).")
  issue_operation_id: IdempotencyKey;

  resolution_status: LongListIssueStatus.corrected | LongListIssueStatus.rejected_with_explanation;
  correction_operation_id?: IdempotencyKey;
  explanation: string;
  resolved_at: utcDateTime;
}

@doc("Событие: ведущий оператор исправил запись Long list либо дал мотивированный ответ на сообщение об ошибке.")
model LongListIssueResolvedEvent
  is EventEnvelope<
    "long_list.issue_resolved",
    LongListIssueResolvedPayload,
    "long_list_record",
    LongListId
  >;

@doc("Полезная нагрузка события передачи участника и полной истории его записи новому ведущему оператору (NC-004#N15, PPT-long-list-record-history).")
model LongListLeadingOperatorTransferredPayload {
  long_list_id: LongListId;
  previous_leading_operator: OperatorCode;
  new_leading_operator: OperatorCode;
  history_url: url;

  @pattern("^[0-9a-f]{64}$")
  history_sha256: string;

  transferred_at: utcDateTime;
  record: LongListRecord;
}

@doc("Событие: завершена смена ведущего оператора записи Long list с передачей полной истории операций.")
model LongListLeadingOperatorTransferredEvent
  is EventEnvelope<
    "long_list.leading_operator_transferred",
    LongListLeadingOperatorTransferredPayload,
    "long_list_record",
    LongListId
  >;

@doc("Полезная нагрузка события открытия сессии голосования комиссии на специальном портале (NC-007#N16-N20).")
model CommissionSessionOpenedPayload {
  session: CommissionSessionSummary;
}

@doc("Событие спецпортала: открыта сессия комиссии, запущены окна 3 р.д. для справок операторов и 5 р.д. для голосования.")
model CommissionSessionOpenedEvent
  is PortalEventEnvelope<
    "commission.session_opened",
    CommissionSessionOpenedPayload,
    "commission_session",
    CommissionSessionId
  >;

@doc("Полезная нагрузка события автоматической рассылки опубликованного решения комиссии операторам (NC-007#N15, NC-007#N29, NC-007#N30, PPT-short-list-decision-intake).")
model CommissionDecisionPublishedPayload {
  decision: CommissionDecisionRecord;
}

@doc("Событие спецпортала: решение комиссии подписано председателем и автоматически передано всем операторам для публикации.")
model CommissionDecisionPublishedEvent
  is PortalEventEnvelope<
    "commission.decision_published",
    CommissionDecisionPublishedPayload,
    "commission_session",
    CommissionSessionId
  >;

@doc("Полезная нагрузка события создания или обновления записи допуска участника в Short list по коду КТРУ (NC-007#N4, PPT-short-list-admission-check, Q-006).")
model ShortListAdmissionUpdatedPayload {
  previous_status?: ShortListStatus;
  admission: ShortListAdmission;
}

@doc("Событие спецпортала: обновлён статус допуска участника в Short list (active / suspended / excluded) в разрезе участник × код КТРУ.")
model ShortListAdmissionUpdatedEvent
  is PortalEventEnvelope<
    "short_list.admission_updated",
    ShortListAdmissionUpdatedPayload,
    "short_list_admission",
    ShortListAdmissionId
  >;

@doc("Объединение всех вебхук-событий контура предотбора (Long list, комиссия и Short list).")
union AnyPrequalificationEvent {
  long_list_record_published: LongListRecordPublishedEvent,
  long_list_record_updated: LongListRecordUpdatedEvent,
  long_list_status_changed: LongListStatusChangedEvent,
  long_list_issue_reported: LongListIssueReportedEvent,
  long_list_issue_resolved: LongListIssueResolvedEvent,
  long_list_leading_operator_transferred: LongListLeadingOperatorTransferredEvent,
  commission_session_opened: CommissionSessionOpenedEvent,
  commission_decision_published: CommissionDecisionPublishedEvent,
  short_list_admission_updated: ShortListAdmissionUpdatedEvent,
}
