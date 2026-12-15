import "./common.tsp";
import "./prequalification-statuses.tsp";
import "./execution-and-rating-statuses.tsp";

namespace SpecialAuctionExchange;

@doc("Выполненный этап исполнения договора / подписанный акт приёмки (NC-011#N7).")
model ContractStageRecord {
  stage_id: string;
  contract_id: ContractId;
  stage_title: string;
  stage_amount: PriceMoney;
  completed_at: utcDateTime;
  completed_on_time: boolean;
  acceptance_document?: DocumentRef;
}

@doc("Запись о продлении срока исполнения договора по уважительному основанию (NC-011#N8, NC-005#N18).")
model ContractExtensionRecord {
  contract_id: ContractId;
  previous_due_at: utcDateTime;
  new_due_at: utcDateTime;
  reason: ContractExtensionReason;
  supporting_document?: DocumentRef;
  recorded_at: utcDateTime;
}

@doc("Сведения об отказе победителя от заключения договора после завершения аукциона — вход для K4 и переход права договора к 2-му участнику в контуре договора (NC-011#N6, NC-005#N12, Q-024).")
model WinnerContractRefusalRecord {
  refusal_id: string;

  @minValue(1)
  state_version?: int64;

  auction_id: AuctionId;

  @doc("Локальный или внешний идентификатор лота, упомянутый в норме (NC-011#N6, Q-007).")
  lot_id?: string;

  recording_operator: OperatorCode;
  participant: OrganizationRef;
  participant_operator?: OperatorCode;
  ktru_code?: KtruCode;
  refused_at: utcDateTime;

  @doc("Признак перехода предложения заключить договор к участнику со 2-м местом (runner_up; Q-024, NC-009#N16).")
  offered_to_runner_up?: boolean;

  supporting_document?: DocumentRef;

  @doc("ЭЦП оператора договора; обязательна в ответе GET-снимка (Q-020).")
  owner_signature?: OperatorSignature;
}

@doc("Карточка договора и сведений о его исполнении в межоператорском обмене (NC-011#N3-N15, PPT-execution-contract-id-unique, PPT-execution-dispute-flag).")
model ContractRecord {
  contract_id: ContractId;

  @minValue(1)
  state_version: int64;

  @doc("Оператор, в электронной системе которого заключён договор и зафиксированы сведения (NC-011#N3, Q-016).")
  recording_operator: OperatorCode;

  auction_id?: AuctionId;
  status: ContractExecutionStatus;
  customer: OrganizationRef;
  participant: OrganizationRef;
  participant_operator?: OperatorCode;
  ktru_code: KtruCode;
  contract_amount: PriceMoney;
  concluded_at: utcDateTime;
  due_at: utcDateTime;
  completed_at?: utcDateTime;
  completed_on_time?: boolean;
  terminated_at?: utcDateTime;
  termination_reason?: string;
  termination_fault_party?: ContractTerminationParty;
  termination_document?: DocumentRef;
  participant_explanation?: string;

  @doc("Признак спорного расторжения: пока true, расторжение исключено из расчёта K3 до новой записи о разрешении спора (NC-011#N13, PPT-execution-dispute-flag).")
  is_disputed: boolean;

  @doc("Признак исторического договора за прошлые 24 месяца до вступления постановления в силу (NC-011#N15, Q-004).")
  is_historical_24m: boolean;

  @doc("ЭЦП оператора договора; обязательна в ответе GET-снимка (Q-020).")
  owner_signature?: OperatorSignature;
}

@doc("Страница реестра договоров и сведений об их исполнении (GET /v1/contracts).")
model ContractListResponse {
  items: ContractRecord[];
  total: int32;
  limit: int32;
  offset: int32;
}

@doc("Явные общеорганизационные счётчики участника за 24 месяца у одного оператора без коллизии имён JSH/BSH (NC-005#N8-N13, NC-006#N2, RFC-009).")
model ParticipantOverallCounters {
  @doc("Полностью исполненные договоры с истёкшим сроком по всем кодам (знаменатель BSH в общем примере K2; NC-005#N8, N21).")
  @minValue(0)
  expired_completed_contracts_count: int32;

  @doc("Договоры, исполненные в установленный срок по всем кодам (числитель OʻSh в K2; NC-005#N8, N21).")
  @minValue(0)
  completed_on_time_contracts_count: int32;

  @doc("Общее количество договоров, заключённых с участником (знаменатель JSH в K3; NC-005#N10).")
  @minValue(0)
  concluded_contracts_count: int32;

  @doc("Договоры, расторгнутые по вине участника без активного флага is_disputed (числитель BSHa в K3; NC-005#N10, PPT-execution-dispute-flag).")
  @minValue(0)
  terminated_participant_fault_count: int32;

  @doc("Справочно: количество спорных расторжений (is_disputed == true), временно исключённых из K3 (NC-011#N13).")
  @minValue(0)
  excluded_disputed_terminations_count: int32;

  @doc("Общее количество признаний участника победителем (знаменатель GʻTH в K4; NC-005#N12).")
  @minValue(0)
  auction_wins_count: int32;

  @doc("Количество отказов от заключения договора после победы (числитель BTH в K4; NC-011#N6, NC-005#N12).")
  @minValue(0)
  contract_refusals_count: int32;
}

@doc("Явные счётчики участника за 24 месяца в разрезе конкретного кода классификатора КТРУ (NC-005#N6, NC-006#N2, Q-004).")
model ParticipantCodeCounters {
  ktru_code: KtruCode;

  @doc("Договоры по данному коду КТРУ, срок исполнения которых истёк (знаменатель JSH в K1; NC-005#N6).")
  @minValue(0)
  expired_contracts_count: int32;

  @doc("Полностью исполненные договоры по данному коду КТРУ (числитель BSH в K1; NC-005#N6).")
  @minValue(0)
  completed_contracts_count: int32;

  @minValue(0)
  completed_on_time_contracts_count: int32;

  @minValue(0)
  concluded_contracts_count: int32;

  @minValue(0)
  terminated_participant_fault_count: int32;

  @minValue(0)
  auction_wins_count: int32;

  @minValue(0)
  contract_refusals_count: int32;
}

@doc("Срез сводных показателей одного участника в суточном пакете конкретного оператора до 02:00 (NC-006#N2).")
model ParticipantOperatorMetrics {
  participant: OrganizationRef;
  overall_counters: ParticipantOverallCounters;
  code_counters: ParticipantCodeCounters[];
}

@doc("Суточный пакет сводных показателей оператора за последние 24 месяца, передаваемый до 02:00 (NC-006#N2, PPT-reconciliation-previous-day-kept).")
model DailyOperatorMetricsPackage {
  rating_day: RatingDayId;
  source_operator: OperatorCode;

  @minValue(1)
  state_version?: int64;

  window_24m_from: utcDateTime;
  window_24m_cutoff_at: utcDateTime;

  @pattern("^[0-9a-f]{64}$")
  package_sha256: string;

  participants: ParticipantOperatorMetrics[];

  @doc("ЭЦП оператора-отправителя; обязательна в ответе GET-снимка (Q-020).")
  operator_signature?: OperatorSignature;
}

@doc("Выбор входного пакета конкретного оператора в едином манифесте расчёта дня после отсечки 02:00 (NC-006#N10, NC-006#N11, PPT-reconciliation-common-input, Q-020).")
model OperatorInputSelection {
  operator: OperatorCode;
  source_kind: RatingMetricsSourceKind;
  selected_rating_day: RatingDayId;
  metrics_operation_id: EventId;

  @pattern("^[0-9a-f]{64}$")
  package_sha256: string;

  is_late: boolean;

  @doc("Накопленное число опозданий оператора за текущий месяц; свыше 3 учитывается Агентством (NC-006#N11).")
  @minValue(0)
  monthly_late_count: int32;
}

@doc("[ПРЕДЛОЖЕНИЕ СПЕЦПОРТАЛУ, Q-022] Единый манифест входного среза дня из 4 пакетов операторов, исключающий расхождение хешей из-за сетевой гонки в 02:00 (PPT-reconciliation-common-input). Fallback без манифеста — жёсткий cutoff 02:00 по подписанным пакетам.")
model DailyRatingInputManifest {
  rating_day: RatingDayId;

  @minValue(1)
  state_version?: int64;

  cutoff_at: utcDateTime;
  locked_at: utcDateTime;

  @minItems(4)
  @maxItems(4)
  inputs: OperatorInputSelection[];

  @doc("ЭЦП специального портала; обязательна в ответе GET-снимка (Q-020).")
  portal_signature?: PortalSignature;
}

@doc("Детализация расчёта одного критерия K1–K4 с явным различением пустой базы (0/0) и 0 процентов (PPT-rating-empty-base-distinct, Q-004, Q-011).")
model CriterionScoreDetail {
  @minValue(0)
  numerator: int32;

  @minValue(0)
  denominator: int32;

  @doc("Равно true при denominator == 0 («договоры / победы отсутствуют» — не путать с 0 %; PPT-rating-empty-base-distinct).")
  has_empty_base: boolean;

  @doc("Рассчитанный процент показателя для отображения (0.00..100.00); null при denominator == 0 (NC-005#N5, Q-004).")
  percentage: decimal | null;

  @doc("Детерминированный процент в целых базисных пунктах (0..10000, где 10000 == 100.00 %, полуцелое округление half-up; null при denominator == 0) для канонического SHA-256 без float-дрейфа (Q-004, Q-011, SRC-025).")
  @minValue(0)
  @maxValue(10000)
  percentage_bp: int32 | null;

  @minValue(0)
  @maxValue(25)
  points: int32;
}

@doc("Строка канонической таблицы результатов рейтинга в разрезе (inn, branch_key, ktru_code) (NC-005#N6-N15, NC-006#N3, PPT-rating-identical-result, Q-010, Q-011).")
model ParticipantCodeRatingRow {
  @doc("Канонический ключ участника (inn, branch_key), используемый при сортировке и вычислении table_sha256; два филиала с одним ИНН имеют отдельные строки (Q-010, Q-011, SRC-025).")
  participant_key: CanonicalParticipantKey;

  @doc("Отображаемый срез организации для ЛК; локальные поля площадки (source_operator, source_company_id, title) исключаются из расчёта table_sha256 (Q-011).")
  participant: OrganizationRef;

  leading_operator: OperatorCode;
  long_list_id: LongListId;
  ktru_code: KtruCode;
  k1: CriterionScoreDetail;
  k2: CriterionScoreDetail;
  k3: CriterionScoreDetail;
  k4: CriterionScoreDetail;

  @minValue(0)
  @maxValue(100)
  total_score: int32;

  rating_band: RatingScoreBand;
}

@doc("Каноническая таблица результатов расчёта рейтинга за сутки, от которой берётся контрольная сумма SHA-256 (NC-006#N3, NC-006#N4, Q-011, Q-020).")
model RatingResultTable {
  rating_day: RatingDayId;
  manifest_operation_id: EventId;

  @doc("Идентификатор версии правил округления, полуинтервалов и канонизации хеша (открыты в Q-004, Q-011).")
  calculation_rules_version: string;

  @pattern("^[0-9a-f]{64}$")
  table_sha256: string;

  rows: ParticipantCodeRatingRow[];

  @doc("ЭЦП владельца таблицы; обязательна в ответе GET-снимка (Q-020).")
  owner_signature?: OperatorSignature;
}

@doc("Итоговый протокол сверки контрольных сумм таблиц рейтинга специальным порталом к 05:00–06:00 (NC-006#N5-N9, PPT-reconciliation-outcome-known, Q-020).")
model RatingReconciliationReport {
  rating_day: RatingDayId;

  @minValue(1)
  state_version?: int64;

  outcome: RatingReconciliationOutcome;

  @doc("Дата таблицы, действующей с 06:00 (равна вчерашнему подтверждённому дню при fallback_previous_day; NC-006#N9).")
  effective_rating_day: RatingDayId;

  @pattern("^[0-9a-f]{64}$")
  effective_table_sha256: string;

  @doc("HTTPS-ссылка для скачивания канонической таблицы, признанной действующей (единогласие, большинство или предыдущий день).")
  effective_table_url: url;

  matching_operators: OperatorCode[];
  mismatching_operators: OperatorCode[];
  missing_checksum_operators: OperatorCode[];

  @doc("Срок 1 рабочий день для операторов из mismatching_operators на выявление и устранение расхождения (NC-006#N8).")
  remediation_due_at?: utcDateTime;

  reconciled_at: utcDateTime;
  publish_at: utcDateTime;

  @doc("ЭЦП специального портала; обязательна в ответе GET-снимка (Q-020).")
  portal_signature?: PortalSignature;
}

@doc("Действующие подтверждённые рейтинговые показатели конкретного участника (или филиала при указании branch_key) по его кодам КТРУ для отображения в ЛК любого оператора (NC-006#N12, Q-010).")
model ParticipantActiveRatingResponse {
  inn: string;
  branch_key?: string;
  effective_rating_day: RatingDayId;
  reconciliation_outcome: RatingReconciliationOutcome;
  rows: ParticipantCodeRatingRow[];
}
