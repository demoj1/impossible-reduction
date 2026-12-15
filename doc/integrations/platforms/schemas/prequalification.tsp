import "./common.tsp";
import "./prequalification-statuses.tsp";

namespace SpecialAuctionExchange;

@doc("Результат ежедневной проверки участника по основаниям ст. 36 ЗРУ-684 (NC-004#N5, NC-004#N12).")
model Article36CheckSummary {
  passed: boolean;
  checked_at: utcDateTime;
  failed_grounds: Article36Ground[];

  @doc("Краткое текстовое пояснение от внешнего источника (например при сводном отказе без раскрытия сумм задолженности).")
  summary_message?: string;
}

@doc("Подтверждённая ведущим оператором лицензия или разрешение участника по коду КТРУ (NC-004#N6, NC-004#N9, NC-004#N12).")
model ConfirmedLicenseSummary {
  license_number: string;
  issuer: string;
  scope?: string;
  issued_at?: utcDateTime;
  expires_at?: utcDateTime;
  is_valid: boolean;
  document?: DocumentRef;
}

@doc("Подтверждённые ведущим оператором сведения о работниках или технике по коду КТРУ (NC-004#N6, NC-004#N9, NC-004#N12).")
model ConfirmedResourceSummary {
  @doc("Требуется ли подтверждение по данному направлению («по направлениям, где это требуется», NC-004#N6).")
  required: boolean;

  @minValue(0)
  confirmed_count: int32;

  summary?: string;
}

@doc("Квалификация и статус участника Long list в разрезе конкретного кода классификатора КТРУ (PPT-long-list-record-structure, SRC-018).")
model LongListCodeQualification {
  ktru_code: KtruCode;
  code_status: LongListStatus;
  status_reason?: string;
  licenses_required: boolean;
  licenses: ConfirmedLicenseSummary[];
  specialists: ConfirmedResourceSummary;
  equipment: ConfirmedResourceSummary;
  included_at: utcDateTime;

  @doc("Отметка ежедневной проверки срока действия лицензий и разрешений (NC-004#N12, Q-018).")
  licenses_checked_at?: utcDateTime;

  @doc("Отметка проверки работников и техники не реже одного раза в полугодие (NC-004#N12, Q-018).")
  resources_checked_at?: utcDateTime;
}

@doc("Запись истории владения участником в Long list при назначении и смене ведущего оператора (NC-004#N15, PPT-long-list-record-history).")
model LeadingOperatorHistoryEntry {
  operator: OperatorCode;
  assigned_at: utcDateTime;
  ended_at?: utcDateTime;
  transfer_operation_id?: EventId;
}

@doc("Запись предварительного списка (Long list), ведомая ведущим оператором и реплицируемая всем операторам и на спецпортал (NC-004#N8-N15, RFC-008).")
model LongListRecord {
  long_list_id: LongListId;

  @minValue(1)
  state_version: int64;

  participant: OrganizationRef;

  @doc("Текущий ведущий оператор — единственный узел, имеющий право изменять запись (PPT-long-list-single-writer).")
  leading_operator: OperatorCode;

  @doc("Общий статус участника в Long list (результат общеорганизационных проверок ст. 36; SRC-018, Q-018).")
  participant_status: LongListStatus;

  status_reason?: string;
  article36_check: Article36CheckSummary;

  @doc("Подтверждённые сведения и индивидуальный code_status по каждому заявленному коду классификатора (PPT-long-list-record-structure, SRC-018).")
  @minItems(1)
  code_qualifications: LongListCodeQualification[];

  included_at: utcDateTime;
  last_checked_at: utcDateTime;
  updated_at: utcDateTime;

  @minItems(1)
  leading_operator_history: LeadingOperatorHistoryEntry[];

  @doc("ЭЦП текущего ведущего оператора; обязательна в ответе GET-снимка (Q-020, PPT-exchange-creator-signature).")
  owner_signature?: OperatorSignature;
}

@doc("Зарегистрированное сообщение другого оператора о неверных сведениях в записи Long list; направляется одновременно ведущему оператору и на спецпортал, срок 3 р.д. считается от записи на портале (NC-004#N13, NC-004#N14, Q-025).")
model LongListIssueRecord {
  issue_id: string;
  long_list_id: LongListId;
  issue_operation_id: IdempotencyKey;
  reporter_operator: OperatorCode;
  target_operation_id: EventId;

  @minValue(1)
  target_state_version: int64;

  ktru_code?: KtruCode;
  claim_text: string;
  evidence_documents?: DocumentRef[];
  status: LongListIssueStatus;
  reported_at: utcDateTime;

  @doc("Нормативный срок ответа или исправления ведущим оператором — 3 рабочих дня от регистрации на спецпортале (NC-004#N14, Q-025).")
  response_due_at: utcDateTime;

  resolved_at?: utcDateTime;
  resolution_operation_id?: EventId;
  correction_operation_id?: EventId;
  explanation?: string;
}

@doc("Элемент полной неизменяемой истории записи Long list для аудита и передачи при смене ведущего оператора (NC-004#N15, PPT-long-list-record-history, Q-020).")
model LongListHistoryEntry {
  @minValue(1)
  state_version: int64;

  event_id: EventId;
  event_type: string;
  recorded_by_operator: OperatorCode;
  recorded_at: utcDateTime;
  replaces_operation_id?: EventId;
  operator_signature: OperatorSignature;
  snapshot: LongListRecord;
}

@doc("Полная история записи Long list, передаваемая новому ведущему оператору и доступная для сверки (GET /v1/long-list/{longListId}/history).")
model LongListHistoryResponse {
  long_list_id: LongListId;
  current_leading_operator: OperatorCode;

  @minValue(1)
  latest_state_version: int64;

  @pattern("^[0-9a-f]{64}$")
  history_sha256: string;

  entries: LongListHistoryEntry[];
}

@doc("Страница каталога записей Long list (GET /v1/long-list).")
model LongListListResponse {
  items: LongListRecord[];
  total: int32;
  limit: int32;
  offset: int32;
}

@doc("Пункт повестки сессии комиссии на специальном портале в разрезе участник × код КТРУ (NC-007#N17, NC-007#N18, NC-007#N22).")
model CommissionAgendaItem {
  agenda_item_id: string;
  participant: OrganizationRef;
  leading_operator: OperatorCode;
  long_list_id: LongListId;
  ktru_code: KtruCode;
  agenda_action: CommissionAgendaAction;

  @doc("Подтверждённый общий балл рейтинга как входное поле для комиссии; ночной расчёт формализуется отдельно (SRC-018, NC-005#N15).")
  rating_score: decimal;

  rating_band: RatingScoreBand;
}

@doc("Опубликованное решение комиссии по паре участник × код КТРУ без раскрытия персональных голосов членов (NC-007#N28-N31, PPT-short-list-decision-intake).")
model CommissionDecisionRecord {
  decision_id: string;
  session_id: CommissionSessionId;
  agenda_item_id: string;
  participant: OrganizationRef;
  ktru_code: KtruCode;
  agenda_action: CommissionAgendaAction;
  rating_score: decimal;
  quorum_reached: boolean;

  @minValue(0)
  votes_for: int32;

  @minValue(0)
  votes_against: int32;

  @doc("Обязательные письменные обоснования голосов «против» без указания ФИО голосовавших членов (NC-007#N21, NC-007#N30, NC-007#N31).")
  against_justifications: string[];

  tie_broken_by_chairman?: boolean;
  outcome: CommissionDecisionOutcome;
  decided_at: utcDateTime;

  @doc("ЭЦП председателя комиссии, подтверждающая оформленное решение (NC-007#N29).")
  chairman_signature: OfficialSignature;
}

@doc("Сводка сессии голосования комиссии на специальном информационном портале (NC-007#N16-N20, Q-006).")
model CommissionSessionSummary {
  session_id: CommissionSessionId;

  @minValue(1)
  state_version: int64;

  session_kind: CommissionSessionKind;
  status: CommissionSessionStatus;
  opened_at: utcDateTime;

  @doc("Дедлайн подачи дополнительных справок и заключений представителями операторов — 3 рабочих дня после открытия (NC-007#N19).")
  operator_notes_ends_at: utcDateTime;

  @doc("Дедлайн завершения электронного голосования членов комиссии — 5 рабочих дней после открытия (NC-007#N20).")
  voting_ends_at: utcDateTime;

  finalized_at?: utcDateTime;
  agenda_items: CommissionAgendaItem[];
}

@doc("Детальный снимок сессии комиссии вместе с опубликованными решениями (Q-020).")
model CommissionSessionDetail {
  ...CommissionSessionSummary;
  decisions: CommissionDecisionRecord[];

  @doc("ЭЦП специального портала; обязательна в ответе GET-снимка (Q-020).")
  portal_signature?: PortalSignature;
}

@doc("Страница списка сессий комиссии на специальном портале (GET /v1/commission/sessions).")
model CommissionSessionListResponse {
  items: CommissionSessionSummary[];
  total: int32;
  limit: int32;
  offset: int32;
}

@doc("Запись допуска участника в отобранном списке (Short list) на специальном портале в разрезе участник × код КТРУ (NC-007#N1, NC-007#N4, Q-006, Q-013).")
model ShortListAdmission {
  @doc("Идентификатор записи допуска, передаваемый как shortlist_admission_ref при подаче ставки в аукционе (PPT-short-list-admission-check).")
  admission_id: ShortListAdmissionId;

  @minValue(1)
  state_version: int64;

  participant: OrganizationRef;
  leading_operator: OperatorCode;
  long_list_id: LongListId;
  ktru_code: KtruCode;
  status: ShortListStatus;
  basis: ShortListDecisionBasis;
  last_decision_id?: string;
  last_session_id?: CommissionSessionId;
  included_at: utcDateTime;
  updated_at: utcDateTime;
  valid_until_review_at?: utcDateTime;
  status_reason?: string;

  @doc("ЭЦП специального портала; обязательна в ответе GET-снимка (Q-020).")
  portal_signature?: PortalSignature;
}

@doc("Страница реестра записей допуска Short list (GET /v1/short-list).")
model ShortListAdmissionListResponse {
  items: ShortListAdmission[];
  total: int32;
  limit: int32;
  offset: int32;
}
