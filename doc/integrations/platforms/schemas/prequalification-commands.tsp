import "./common.tsp";
import "./prequalification-statuses.tsp";
import "./prequalification.tsp";

namespace SpecialAuctionExchange;

@doc("Данные команды другого оператора о выявленных неверных сведениях в записи Long list (NC-004#N13, PPT-long-list-error-report).")
model ReportLongListIssuePayload {
  long_list_id: LongListId;

  @doc("Ключ идемпотентности оспариваемой версии записи Long list (PPT-long-list-error-report).")
  target_operation_id: IdempotencyKey;

  @minValue(1)
  target_state_version: int64;

  ktru_code?: KtruCode;
  claim_text: string;
  evidence_documents?: DocumentRef[];
}

@doc("Команда оператора ведущему оператору записи Long list о выявленных неверных сведениях (HTTPS POST).")
model ReportLongListIssueCommand
  is CommandEnvelope<
    "long_list.report_issue",
    ReportLongListIssuePayload,
    "long_list_record",
    LongListId
  >;

@doc("Результат приёма сообщения об ошибке ведущим оператором (срок ответа — 3 рабочих дня; NC-004#N14).")
model ReportLongListIssueResult {
  issue_id: string;
  long_list_id: LongListId;
  status: LongListIssueStatus.open;
  response_due_at: utcDateTime;
  recorded_at_leading_operator: utcDateTime;
}

@doc("Данные команды нового выбранного оператора текущему ведущему оператору на передачу записи Long list с полной историей (NC-004#N15, PPT-long-list-record-history, Q-009).")
model RequestLeadingOperatorTransferPayload {
  long_list_id: LongListId;
  participant: OrganizationRef;
  current_leading_operator: OperatorCode;
  new_leading_operator: OperatorCode;
  requested_at_operator: utcDateTime;
  statement_document?: DocumentRef;

  @doc("ЭЦП уполномоченного лица участника, подтверждающая самостоятельный выбор нового ведущего оператора (NC-004#N2, NC-004#N15).")
  participant_signature: ParticipantSignature;
}

@doc("Команда нового ведущего оператора текущему ведущему оператору на смену ведущего оператора участника (HTTPS POST).")
model RequestLeadingOperatorTransferCommand
  is CommandEnvelope<
    "long_list.request_leading_transfer",
    RequestLeadingOperatorTransferPayload,
    "long_list_record",
    LongListId
  >;

@doc("Результат передачи записи Long list новому ведущему оператору.")
model RequestLeadingOperatorTransferResult {
  long_list_id: LongListId;
  transferred: boolean;
  previous_leading_operator: OperatorCode;
  new_leading_operator: OperatorCode;

  @minValue(1)
  new_state_version: int64;

  history_url: url;

  @pattern("^[0-9a-f]{64}$")
  history_sha256: string;

  transferred_at: utcDateTime;
}

@doc("Объединение внешних межоператорских команд к ведущему оператору записи Long list.")
union AnyLongListCommand {
  report_issue: ReportLongListIssueCommand,
  request_leading_transfer: RequestLeadingOperatorTransferCommand,
}

@doc("Данные команды оператора на внесение дополнительной справки или заключения в кабинет комиссии в течение 3 р.д. (NC-007#N18, NC-007#N19).")
model SubmitCommissionOperatorNotePayload {
  session_id: CommissionSessionId;
  agenda_item_id: string;
  participant: OrganizationRef;
  ktru_code: KtruCode;
  note_kind: CommissionOperatorNoteKind;
  summary_text: string;
  attachments?: DocumentRef[];
}

@doc("Команда оператора специальному информационному порталу на добавление справки в материалы сессии комиссии (HTTPS POST).")
model SubmitCommissionOperatorNoteCommand
  is CommandEnvelope<
    "commission.submit_operator_note",
    SubmitCommissionOperatorNotePayload,
    "commission_session",
    CommissionSessionId
  >;

@doc("Результат приёма справки оператора кабинетом комиссии на специальном портале.")
model SubmitCommissionOperatorNoteResult {
  note_id: string;
  session_id: CommissionSessionId;
  agenda_item_id: string;
  accepted: boolean;
  recorded_at_portal: utcDateTime;
}

@doc("Данные команды подачи возражения участника на решение комиссии через его оператора (кандидат Q-005 — порядок прил. 7 отсутствует; NC-007#N33).")
model SubmitShortListAppealPayload {
  decision_id: string;
  admission_id?: ShortListAdmissionId;
  participant: OrganizationRef;
  ktru_code: KtruCode;
  appeal_text: string;
  supporting_documents?: DocumentRef[];
  submitted_at_operator: utcDateTime;
  participant_signature: ParticipantSignature;
}

@doc("Команда оператора специальному порталу на регистрацию возражения участника по решению комиссии (кандидат Q-005, NC-007#N33).")
model SubmitShortListAppealCommand
  is CommandEnvelope<
    "short_list.submit_appeal",
    SubmitShortListAppealPayload,
    "short_list_admission",
    ShortListAdmissionId
  >;

@doc("Результат регистрации возражения участника на специальном портале (кандидат Q-005).")
model SubmitShortListAppealResult {
  appeal_id: string;
  decision_id: string;
  accepted: boolean;
  recorded_at_portal: utcDateTime;
}

@doc("Объединение команд, направляемых операторами на специальный информационный портал в контуре предотбора.")
union AnyPortalPrequalificationCommand {
  submit_operator_note: SubmitCommissionOperatorNoteCommand,
  submit_appeal: SubmitShortListAppealCommand,
}
