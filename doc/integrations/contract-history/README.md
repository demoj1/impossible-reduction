# История договоров и сведения об исполнении (окно 24 месяца)

Роль в архитектуре: локальные базы договоров всех 4 операторов, реплицируемые в общий обмен\
Данные на общем проводе: `known` — `ContractRecord`, `WinnerContractRefusalRecord` и ночной пакет `DailyOperatorMetricsPackage` в [execution-and-rating.tsp](../platforms/schemas/execution-and-rating.tsp) ([RFC-009](../../proposals/RFC-009-contract-execution-and-nightly-rating.md))\
Транспорт: прямой HTTPS — вебхуки `receiveExecutionEvent` (в день события) и `receiveRatingEvent` (до `02:00`), чтение `listContracts` / `getContract` ([main.tsp](../platforms/schemas/main.tsp))

## Потоки данных в целевой модели

1. **Текущие договоры спецаукциона ([NC-011#N3](../../../concepts/nc-011-contract-execution.md#N3)–[NC-011#N14](../../../concepts/nc-011-contract-execution.md#N14)):** оператор договора (`recording_operator`) в день события рассылает 6 видов сведений (`concluded`, `winner_refused`, `stage_completed`, `term_extended`, `completed`, `terminated`), а также записи о спорном расторжении (`is_disputed = true`, исключение из `K3`) и его разрешении.
2. **Историческая выгрузка за прошлые 24 месяца ([NC-011#N15](../../../concepts/nc-011-contract-execution.md#N15)):** передаётся теми же моделями `ContractRecord` с признаком `is_historical_24m = true`, чтобы в ЛК любого оператора участник видел первичный перечень своих договоров и их источник ([NC-006#N12](../../../concepts/nc-006-rating-reconciliation.md#N12), [PPT-rating-fact-traceability](../../requirements/preproject/PPT-rating-fact-traceability.md)).
3. **Ежесуточная агрегация до `02:00` ([NC-006#N2](../../../concepts/nc-006-rating-reconciliation.md#N2)):** каждый оператор формирует по своей базе раздельные счётчики `overall_counters` и `code_counters` для расчёта `K1–K4` (сквозной сценарий — [rating-and-execution-lifecycle.md](../platforms/rating-and-execution-lifecycle.md)).

## Открытые вопросы

- [Q-004](../../questions/Q-004-rating.md) — какие виды прошлых (не-спецаукционных) договоров за 24 месяца входят в базу `K1–K4` и от какой даты отсчитывается 24-месячное окно.
- [Q-016](../../questions/Q-016-contract-across-operators.md) — в чьей системе подписывается новый договор при участии заказчика и победителя через разных операторов.
- [Q-003](../../questions/Q-003-data-scope.md) — объём хранения первичных файлов договоров/актов на `special_portal`.
