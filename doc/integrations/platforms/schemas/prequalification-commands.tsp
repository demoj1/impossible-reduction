import "./common.tsp";
import "./prequalification-statuses.tsp";
import "./prequalification.tsp";

namespace SpecialAuctionExchange;

@doc("Данные команды другого оператора о выявленных неверных сведениях в записи Long list; направляется одновременно ведущему оператору и на спецпортал, срок 3 р.д. отсчитывается от регистрации на портале (NC-004#N13, Q-025).")
model ReportLongListIssuePayload {
  long_list_id: LongListId;

  @doc("Идентификатор event_id оспариваемой версии записи Long list (PPT-long-list-error-report, Q-020).")
  target_operation_id: EventId;

  @minValue(1)
  target_state_version: int64;

  ktru_code?: KtruCode;
  claim_text: string;
  evidence_documents?: DocumentRef[];
}

@doc("Команда оператора ведущему оператору и специальному порталу о выявленных неверных сведениях в записи Long list (HTTPS POST, Q-025).")
model ReportLongListIssueCommand is CommandEnvelope<
  "long_list.report_issue",
  ReportLongListIssuePayload,
  "long_list_record",
  LongListId
>;

@doc("Результат приёма сообщения об ошибке (срок ответа ведущего оператора — 3 рабочих дня от регистрации на спецпортале; NC-004#N14, Q-025).")
model ReportLongListIssueResult {
  issue_id: string;
  long_list_id: LongListId;
  status: LongListIssueStatus.open;
  response_due_at: utcDateTime;
  recorded_at: utcDateTime;
}

@doc("Данные команды нового выбранного оператора текущему ведущему оператору на передачу записи Long list с полной историей; запрещено при наличии активного заблокированного задатка участника в торгах (NC-004#N15, Q-009, Q-026).")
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
model RequestLeadingOperatorTransferCommand is CommandEnvelope<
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
model SubmitCommissionOperatorNoteCommand is CommandEnvelope<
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

@doc("[ЗАГОТОВКА до Q-005] Данные команды подачи возражения участника на решение комиссии через его оператора — порядок прил. 7 отсутствует (NC-007#N33, Q-005, Q-028).")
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

@doc("[ЗАГОТОВКА до Q-005] Команда оператора специальному порталу на регистрацию возражения участника по решению комиссии (Q-005, Q-028, NC-007#N33).")
model SubmitShortListAppealCommand is CommandEnvelope<
  "short_list.submit_appeal",
  SubmitShortListAppealPayload,
  "short_list_admission",
  ShortListAdmissionId
>;

@doc("[ЗАГОТОВКА до Q-005] Результат регистрации возражения участника на специальном портале (Q-005, Q-028).")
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
