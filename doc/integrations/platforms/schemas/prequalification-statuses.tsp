import "./common.tsp";

namespace SpecialAuctionExchange;

@doc("Трёхзначный статус в Long list, применяемый на уровне участника целиком и по каждому коду КТРУ (NC-004#N10, SRC-018, Q-018).")
enum LongListStatus {
  @doc("Активен: обязательные проверки пройдены, квалификация действует.")
  active: "active",

  @doc("Участие приостановлено: выявлено устранимое несоответствие или истёк срок подтверждения (Q-018).")
  suspended: "suspended",

  @doc("Исключён из списка (или лишён квалификации по конкретному коду КТРУ).")
  excluded: "excluded",
}

@doc("Общеорганизационные основания проверки по ст. 36 ЗРУ-684 (NC-004#N5). Включает сводное значение tax_or_court_debt для объединённой проверки ГНК и БПИ без разделения причин.")
enum Article36Ground {
  tax_debt: "tax_debt",
  bankruptcy: "bankruptcy",
  dishonest_executor_registry: "dishonest_executor_registry",
  unfulfilled_court_decisions: "unfulfilled_court_decisions",

  @doc("Сводный отказ по налоговой и/или судебной задолженности (ГНК + БПИ) из объединённого шлюза без разделения основания.")
  tax_or_court_debt: "tax_or_court_debt",
}

@doc("Состояние рассмотрения сообщения другого оператора о неверных сведениях в записи Long list (NC-004#N13, NC-004#N14).")
enum LongListIssueStatus {
  open: "open",
  corrected: "corrected",
  rejected_with_explanation: "rejected_with_explanation",
}

@doc("Типы внешних межоператорских команд к ведущему оператору записи Long list (RFC-008).")
enum LongListCommandType {
  report_issue: "long_list.report_issue",
  request_leading_transfer: "long_list.request_leading_transfer",
}

@doc("Формальное описание правил статуса LongListStatus (RFC-008).")
model LongListStatusDescriptor {
  status: LongListStatus;
  is_terminal: boolean;
  eligible_for_rating_and_commission: boolean;
  allowed_commands: LongListCommandType[];
  allowed_next_statuses: LongListStatus[];
}

@doc("Вид сессии голосования комиссии на специальном информационном портале (NC-007#N3, NC-007#N16).")
enum CommissionSessionKind {
  @doc("Ежемесячная сессия, открываемая в первый рабочий день месяца.")
  monthly: "monthly",

  @doc("Полный пересмотр Short list не реже одного раза в полугодие.")
  semiannual_review: "semiannual_review",
}

@doc("Внешний статус сессии комиссии на специальном портале с точки зрения операторов (NC-007#N19, NC-007#N20, NC-007#N28).")
enum CommissionSessionStatus {
  @doc("Первые 3 рабочих дня после открытия: голосование запущено, операторы могут подавать дополнительные справки.")
  open_for_notes: "open_for_notes",

  @doc("4–5-й рабочие дни: приём справок операторов закрыт, продолжается голосование членов комиссии.")
  voting: "voting",

  @doc("Терминальный: 5 рабочих дней истекли, итоги подсчитаны и решения опубликованы.")
  finalized: "finalized",
}

@doc("Предмет рассмотрения пункта повестки комиссии по паре участник × код КТРУ (NC-007#N3, NC-007#N17).")
enum CommissionAgendaAction {
  inclusion: "inclusion",
  exclusion: "exclusion",
  semiannual_review: "semiannual_review",
}

@doc("Диапазон подтверждённого рейтингового балла для правил автоисхода комиссии (NC-005#N15, NC-007#N26, NC-007#N27).")
enum RatingScoreBand {
  score_60_plus: "score_60_plus",
  score_40_59: "score_40_59",
  below_40: "below_40",
}

@doc("Вид справки или заключения, передаваемого оператором в кабинет комиссии (NC-007#N18, NC-007#N19).")
enum CommissionOperatorNoteKind {
  leading_operator_brief: "leading_operator_brief",
  additional_conclusion: "additional_conclusion",
}

@doc("Итоговый исход рассмотрения пункта повестки комиссией или правилом истечения срока (NC-007#N25-N27).")
enum CommissionDecisionOutcome {
  @doc("Включён в Short list большинством голосов при наличии кворума (NC-007#N25).")
  included_by_vote: "included_by_vote",

  @doc("Включён в Short list автоматически: балл >= 60, а кворума нет либо решение не принято в 5 р.д. (NC-007#N26).")
  included_auto_no_decision_60_plus: "included_auto_no_decision_60_plus",

  @doc("Перенесён на следующую сессию: балл 40–59, а кворума нет либо решение не принято в 5 р.д. (NC-007#N27).")
  deferred_no_decision_40_59: "deferred_no_decision_40_59",

  @doc("Отказано во включении большинством голосов с обязательными письменными обоснованиями голосов «против» (NC-007#N21, NC-007#N25).")
  inclusion_rejected: "inclusion_rejected",

  @doc("Исключён из Short list решением комиссии (NC-007#N5, NC-007#N21; основания прил. 7 — Q-005).")
  excluded_by_vote: "excluded_by_vote",

  @doc("Сохранён в Short list по итогам рассмотрения вопроса об исключении или полугодового пересмотра.")
  retained_on_review: "retained_on_review",
}

@doc("Статус записи допуска участника в Short list по коду КТРУ (NC-007#N1, NC-007#N4, PPT-short-list-admission-check).")
enum ShortListStatus {
  @doc("Допуск действует: участник вправе подавать ставки в специальных аукционах по данному коду КТРУ (NC-008#N9).")
  active: "active",

  @doc("Допуск временно приостановлен (например при приостановке базовой записи Long list; прил. 7 — Q-005).")
  suspended: "suspended",

  @doc("Исключён из Short list по данному коду КТРУ.")
  excluded: "excluded",
}

@doc("Основание установления текущего статуса записи ShortListAdmission (RFC-008).")
enum ShortListDecisionBasis {
  commission_vote: "commission_vote",
  auto_no_decision_60_plus: "auto_no_decision_60_plus",
  commission_exclusion: "commission_exclusion",
  long_list_status_sync: "long_list_status_sync",
  appeal_resolution: "appeal_resolution",
}

@doc("Типы команд, направляемых операторами на специальный информационный портал (RFC-008, Q-006).")
enum PortalPrequalificationCommandType {
  submit_operator_note: "commission.submit_operator_note",
  submit_appeal: "short_list.submit_appeal",
}

@doc("Формальное описание правил статуса ShortListStatus для проверки допуска к торгам.")
model ShortListStatusDescriptor {
  status: ShortListStatus;
  allows_auction_bidding: boolean;
  allowed_next_statuses: ShortListStatus[];
}
