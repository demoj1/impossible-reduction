import "./common.tsp";
import "./execution-and-rating-statuses.tsp";
import "./execution-and-rating.tsp";

namespace SpecialAuctionExchange;

@doc("Данные команды оператора участника оператору договора о внесении пояснения участника по расторжению за 5 р.д. (NC-011#N12, NC-011#N13, Q-016).")
model SubmitTerminationExplanationPayload {
  contract_id: ContractId;
  termination_operation_id: IdempotencyKey;
  participant: OrganizationRef;
  explanation_text: string;

  @doc("Если true, участник оспаривает вину при расторжении -> договор должен получить флаг is_disputed = true (NC-011#N13, PPT-execution-dispute-flag).")
  disputes_fault: boolean;

  supporting_documents?: DocumentRef[];
  submitted_at_operator: utcDateTime;
  participant_signature: ParticipantSignature;
}

@doc("Команда оператора участника оператору договора на фиксацию пояснения участника по расторжению (HTTPS POST, открыта развилка Q-016).")
model SubmitTerminationExplanationCommand
  is CommandEnvelope<
    "contract.submit_termination_explanation",
    SubmitTerminationExplanationPayload,
    "contract_record",
    ContractId
  >;

@doc("Результат регистрации пояснения участника по расторжению договора.")
model SubmitTerminationExplanationResult {
  contract_id: ContractId;
  accepted: boolean;
  is_disputed: boolean;
  recorded_at_operator: utcDateTime;
}

@doc("Данные команды обращения участника к оператору, зафиксировавшему неверные сведения об исполнении договора (срок ответа — 5 р.д.; NC-006#N13, NC-006#N14).")
model ReportExecutionRecordErrorPayload {
  contract_id: ContractId;
  target_operation_id: IdempotencyKey;
  participant: OrganizationRef;
  claim_text: string;
  supporting_documents?: DocumentRef[];
  submitted_at_operator: utcDateTime;
  participant_signature: ParticipantSignature;
}

@doc("Команда оператора участника оператору договора об ошибке в сведениях исполнения договора (HTTPS POST).")
model ReportExecutionRecordErrorCommand
  is CommandEnvelope<
    "contract.report_execution_error",
    ReportExecutionRecordErrorPayload,
    "contract_record",
    ContractId
  >;

@doc("Результат регистрации обращения участника об ошибке в сведениях исполнения договора (ответ за 5 р.д.; NC-006#N14).")
model ReportExecutionRecordErrorResult {
  appeal_id: string;
  contract_id: ContractId;
  response_due_at: utcDateTime;
  recorded_at_operator: utcDateTime;
}

@doc("Объединение внешних межоператорских команд по сведениям об исполнении договоров.")
union AnyContractExecutionCommand {
  submit_termination_explanation: SubmitTerminationExplanationCommand,
  report_execution_error: ReportExecutionRecordErrorCommand,
}

@doc("Данные команды оператора специальному порталу с контрольной суммой SHA-256 и ссылкой на рассчитанную таблицу рейтинга до 04:00 (NC-006#N3, NC-006#N4, Q-004, Q-011).")
model SubmitRatingChecksumPayload {
  rating_day: RatingDayId;
  manifest_operation_id: IdempotencyKey;
  calculation_rules_version: string;

  @minValue(0)
  row_count: int32;

  @pattern("^[0-9a-f]{64}$")
  table_sha256: string;

  @doc("HTTPS-ссылка на неизменяемый снимок таблицы результатов у оператора для получения таблицы большинства порталом (RFC-009).")
  result_table_url: url;

  calculated_at: utcDateTime;
}

@doc("Команда оператора специальному порталу на сдачу контрольной суммы суточной таблицы рейтинга до 04:00 (HTTPS POST).")
model SubmitRatingChecksumCommand
  is CommandEnvelope<
    "rating.submit_checksum",
    SubmitRatingChecksumPayload,
    "rating_day",
    RatingDayId
  >;

@doc("Результат приёма контрольной суммы таблицы рейтинга специальным порталом.")
model SubmitRatingChecksumResult {
  rating_day: RatingDayId;
  operator: OperatorCode;
  accepted: boolean;
  received_before_deadline: boolean;
  recorded_at_portal: utcDateTime;
}
