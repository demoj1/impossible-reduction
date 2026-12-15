# RFC-009: События исполнения договоров и ежесуточный обмен/сверка рейтинга (`02:00 / 04:00 / 06:00`, с TypeSpec-схемами)

Статус: agreed\
Версия: v1\
Дата: 2026-12-14\
Пачка на подпись: [Пачка 4 — Исполнение договоров и ночной рейтинг](signoff-packs.md#пачка-4-исполнение-договоров-ночной-рейтинг-0200--0400--0600-и-общие-замечания-регулятору)\
Решение проекта: базовый контракт v1 принят проектом — Дмитрий Дубина, 2026-12-14 ([SRC-019](../../incoming/session/2026-12-14-rating-critique-and-exchange.md), [SRC-020](../../incoming/session/2026-12-14-rfc-signoff-packs-and-audit.md)) и вынесен на подпись операторам; все открытые вопросы `Q-*` сохранены в статусе `open`\
Опирается на принятые решения: [RFC-005](RFC-005-command-event-read.md) ([ADR-008](../adr/ADR-008-command-event-read.md)), [RFC-006](RFC-006-https-webhooks.md) ([ADR-006](../adr/ADR-006-https-webhooks.md)), [RFC-010](RFC-010-money-envelopes-and-actors.md) ([ADR-009](../adr/ADR-009-money-envelopes-and-actors.md)), [Q-006](../questions/Q-006-admission-owner.md) (`agreed`)\
Связан с контурами: [RFC-007](RFC-007-special-auction-state-commands-events.md) (разблокировка задатка победителя после завершения/расторжения договора) и [RFC-008](RFC-008-prequalification-long-short-list.md) (подача `rating_score` и `rating_band` в повестку комиссии Short list)\
Разбор дефектов нормы: [Инженерный и математический разбор дефектов ночной хеш-сверки и методики рейтинга](../research/rating-reconciliation-critique.md)\
Формальные схемы: [TypeSpec-спецификация обмена](../integrations/platforms/schemas/README.md)\
Сквозное руководство: [Полный путь сведений об исполнении договоров и ночной сверки рейтинга](../integrations/platforms/rating-and-execution-lifecycle.md)\
Каноническая сериализация и `SHA-256`: [Спецификация канонической сериализации таблицы рейтинга (`canonical-rating-v1`)](../integrations/platforms/rating-hash-spec.md)

## Основания

- [SRC-019](../../incoming/session/2026-12-14-rating-critique-and-exchange.md) — поручение зафиксировать доказуемые дефекты ночной хеш-сверки и дописать формат обмена сведениями об исполнении договоров и ежесуточного расчёта рейтинга, оставив нерешённые вопросы `Q-*` открытыми · прямо.
- [Разбор дефектов ночной хеш-сверки и методики `K1–K4`](../research/rating-reconciliation-critique.md) — доказательство гонки отсечки `02:00`, необратимости голого хеша в `04:00`, коллизии `JSH`/`BSH`, размерности `(participant, ktru_code)`, дыры округления `69,9 … 70,0` и деления `0 / 0` в `K3` · см. исследование.
- [ADR-006](../adr/ADR-006-https-webhooks.md) и [ADR-008](../adr/ADR-008-command-event-read.md) — прямой HTTPS-транспорт (`POST` для команд и вебхуков с `Idempotency-Key`, `GET` для чтения) · по принятым решениям проекта.
- Пункты разбора нормы по договорам и исполнению: [NC-011#N1](../../concepts/nc-011-contract-execution.md#N1)–[NC-011#N15](../../concepts/nc-011-contract-execution.md#N15) (шесть обязательных видов сведений, фиксация в день события, пояснение участника за 5 р.д., отметка «спорная» с исключением из `K3`, разрешение спора новой записью, выгрузка договоров за прошлые 24 месяца) и [NC-010#N9](../../concepts/nc-010-fees-collateral.md#N9) (удержание задатка победителя до исполнения или расторжения договора).
- Пункты разбора нормы по рейтингу и сверке: [NC-005#N1](../../concepts/nc-005-rating.md#N1)–[NC-005#N21](../../concepts/nc-005-rating.md#N21) и [NC-006#N1](../../concepts/nc-006-rating-reconciliation.md#N1)–[NC-006#N14](../../concepts/nc-006-rating-reconciliation.md#N14) (сводные показатели до `02:00`, независимый расчёт и хеш до `04:00`, сверка порталом до `05:00`, публикация с `06:00`, большинство / предыдущий день / учёт опозданий, просмотр исходных фактов в ЛК любого оператора и 5-дневный ответ на обращение участника об ошибке).
- Предпроектные требования: [PPT-execution-contract-id-unique](../requirements/preproject/PPT-execution-contract-id-unique.md), [PPT-execution-dispute-flag](../requirements/preproject/PPT-execution-dispute-flag.md), [PPT-collateral-release-trigger](../requirements/preproject/PPT-collateral-release-trigger.md), [PPT-rating-identical-result](../requirements/preproject/PPT-rating-identical-result.md), [PPT-rating-empty-base-distinct](../requirements/preproject/PPT-rating-empty-base-distinct.md), [PPT-reconciliation-common-input](../requirements/preproject/PPT-reconciliation-common-input.md), [PPT-reconciliation-previous-day-kept](../requirements/preproject/PPT-reconciliation-previous-day-kept.md), [PPT-reconciliation-outcome-known](../requirements/preproject/PPT-reconciliation-outcome-known.md), [PPT-reconciliation-common-keys](../requirements/preproject/PPT-reconciliation-common-keys.md), [PPT-rating-fact-traceability](../requirements/preproject/PPT-rating-fact-traceability.md), [PPT-exchange-creator-signature](../requirements/preproject/PPT-exchange-creator-signature.md), [PPT-exchange-correction-link](../requirements/preproject/PPT-exchange-correction-link.md).

## 1. Два слоя контура: дневные факты договоров и ночной цикл рейтинга

Контур нельзя свести к одному ночному пакету агрегатов по двум обязательным требованиям нормы:
1. Участник в личном кабинете **любого** оператора должен видеть не только баллы `K1–K4`, но и конкретные записи об исполнении договоров и оператора, который их зафиксировал ([NC-006#N12](../../concepts/nc-006-rating-reconciliation.md#N12), [PPT-rating-fact-traceability](../requirements/preproject/PPT-rating-fact-traceability.md)).
2. Оператор победителя удерживает задаток и доп. задаток до исполнения либо расторжения договора ([NC-010#N9](../../concepts/nc-010-fees-collateral.md#N9)), поэтому обязан получать событие завершения/расторжения договора от оператора, у которого заключён договор ([PPT-collateral-release-trigger](../requirements/preproject/PPT-collateral-release-trigger.md)).

Поэтому обмен разделён на **дневной поток фактов исполнения (`NC-011`)** и **ночной цикл расчёта и сверки (`02:00 → 04:00 → 05:00 → 06:00`, `NC-005` / `NC-006`)**.

---

## 2. Подконтур А: Договор и сведения об исполнении (`NC-011`)

### 2.1. Владелец записи и статусы (`ContractExecutionStatus`)

Оригинал сведений об исполнении ведёт **оператор, в электронной системе которого заключён договор** (`recording_operator: OperatorCode`, [NC-011#N3](../../concepts/nc-011-contract-execution.md#N3)). Вопрос о том, на чьей площадке подписывается новый договор спецаукциона при участии заказчика и победителя через разных операторов, остаётся открытым в [Q-016](../questions/Q-016-contract-across-operators.md) — схема параметризует `recording_operator`, `auction_id?` и `participant_operator?`, работая и для новых договоров спецаукциона, и для исторических договоров за прошлые 24 месяца (`is_historical_24m: true`, [NC-011#N15](../../concepts/nc-011-contract-execution.md#N15)).

| Сущность / Статус | Терминальный | Влияние на задаток победителя и показатели `K1–K4` |
|---|---|---|
| `WinnerContractRefusalRecord` (вне договора) | **Да** | Отказ победителя от заключения договора по `auction_id` / `lot_id` ([NC-011#N6](../../concepts/nc-011-contract-execution.md#N6)). Увеличивает счётчик отказов в **`K4`**; решение по задатку принимает оператор участника |
| `ContractRecord`: `concluded` | Нет | Договор заключён ([NC-011#N5](../../concepts/nc-011-contract-execution.md#N5)); принимаются сведения об этапах ([NC-011#N7](../../concepts/nc-011-contract-execution.md#N7)) и продлении срока ([NC-011#N8](../../concepts/nc-011-contract-execution.md#N8)). Входит в знаменатель заключённых договоров **`K3`** |
| `ContractRecord`: `completed` | **Да** | Договор полностью исполнен с признаком `completed_on_time` ([NC-011#N9](../../concepts/nc-011-contract-execution.md#N9)). Освобождает задаток победителя (`collateral_release_eligible = true`, [PPT-collateral-release-trigger](../requirements/preproject/PPT-collateral-release-trigger.md)); входит в **`K1`** и **`K2`** |
| `ContractRecord`: `terminated` | **Да** | Договор расторгнут с указанием стороны причины `fault_party` (`participant | customer | force_majeure | mutual_agreement`, [NC-011#N10](../../concepts/nc-011-contract-execution.md#N10)). Триггерит решение по задатку победителя. В числитель **`K3`** входит **только** при `fault_party == "participant"` **и** `is_disputed == false` ([NC-005#N18](../../concepts/nc-005-rating.md#N18), [NC-011#N13](../../concepts/nc-011-contract-execution.md#N13), [PPT-execution-dispute-flag](../requirements/preproject/PPT-execution-dispute-flag.md)) |

### 2.2. Межоператорские команды по сведениям об исполнении

Если участник работает через своего оператора (`sender != recording_operator`), его оператор пересылает `recording_operator` две команды поверх `HTTPS POST` с `Idempotency-Key`:

| Команда (TypeSpec-модель) | `type` в конверте | Срок и назначение |
|---|---|---|
| `SubmitTerminationExplanationCommand` *(связана с открытым [Q-016](../questions/Q-016-contract-across-operators.md))* | `contract.submit_termination_explanation` | Передача подписанного участником (`ParticipantSignature`) пояснения по расторжению в течение **5 рабочих дней** ([NC-011#N12](../../concepts/nc-011-contract-execution.md#N12)). При несогласии сторон порождает новую запись `ContractDisputeMarkedEvent` (`is_disputed = true`, `replaces_operation_id`) |
| `ReportExecutionRecordErrorCommand` | `contract.report_execution_error` | Обращение участника к `recording_operator` о неверно зафиксированных сведениях исполнения ([NC-006#N13](../../concepts/nc-006-rating-reconciliation.md#N13)). Обязывает `recording_operator` за **5 рабочих дней** выпустить исправление новой записью либо `ExecutionRecordErrorResolvedEvent` с мотивированным отказом ([NC-006#N14](../../concepts/nc-006-rating-reconciliation.md#N14)) |

---

## 3. Подконтур Б: Ночной расчёт и сверка рейтинга (`02:00 → 04:00 → 05:00 → 06:00`)

Схема точно реализует суточный цикл из [NC-006#N2](../../concepts/nc-006-rating-reconciliation.md#N2)–[NC-006#N11](../../concepts/nc-006-rating-reconciliation.md#N11) и включает технические предохранители против доказанных поломок из [разбора дефектов](../research/rating-reconciliation-critique.md):

```
До 02:00   Операторы 1..4 ──(вебхук rating.daily_metrics_published)──► Все операторы + special_portal
~02:00     special_portal ──(вебхук rating.input_manifest_locked)────► Все операторы (единый список 4 входов: fresh / yesterday)
До 04:00   Операторы 1..4 ──(команда rating.submit_checksum + URL)───► special_portal
До 05:00   special_portal сверяет 4 хеша (4/4 | большинство 3/4 | откат на вчера)
К  06:00   special_portal ──(вебхук rating.reconciliation_completed)─► Все операторы (публикация с 06:00)
```

### 3.1. Как решены ловушки пакета `02:00` и таблицы `04:00`

1. **Раздельные счётчики вместо двусмысленных `JSH`/`BSH` (дефект № 3 и [PPT-rating-empty-base-distinct](../requirements/preproject/PPT-rating-empty-base-distinct.md)):**
   - В `ParticipantOperatorMetrics` передаются отдельно:
     - `overall_counters` по участнику в целом (`expired_completed_contracts_count`, `completed_on_time_contracts_count`, `concluded_contracts_count`, `terminated_participant_fault_count` без спорных `is_disputed`, `excluded_disputed_terminations_count`, `auction_wins_count`, `contract_refusals_count`);
     - `code_counters[]` по каждому `ktru_code` (`expired_contracts_count`, `completed_contracts_count` и все остальные счётчики в разрезе кода).
   - Благодаря этому пакет `02:00` однозначно поддерживает и расчёт по общему примеру нормы (`K1` по коду, `K2–K4` общие), и полностью покодовый расчёт, пока [Q-004](../questions/Q-004-rating.md) остаётся открытым.
2. **Единый манифест входного среза дня `DailyRatingInputManifest` (дефект № 1 и [PPT-reconciliation-common-input](../requirements/preproject/PPT-reconciliation-common-input.md)):**
   - Сразу после отсечки `02:00` `special_portal` рассылает событие `rating.input_manifest_locked`, где по каждому из 4 операторов зафиксирован ровно один `metrics_operation_id` и `package_sha256`: `fresh_today` либо `previous_day_fallback` с флагом `is_late = true` и счётчиком опозданий за месяц ([NC-006#N10](../../concepts/nc-006-rating-reconciliation.md#N10), [NC-006#N11](../../concepts/nc-006-rating-reconciliation.md#N11)). Все 4 оператора считают строго от этого манифеста.
3. **Строка таблицы `(inn, branch_key, ktru_code)` и явный `has_empty_base` (дефекты № 4 и № 6, [Q-010](../questions/Q-010-company-matching.md)):**
   - Каждая строка `ParticipantCodeRatingRow` идентифицируется каноническим ключом `(participant_key.inn, participant_key.branch_key, ktru_code)` (два филиала с одним ИНН — отдельные строки, [SRC-025](../../incoming/session/2026-12-15-http-errors-branches-bidding-hash.md)) и содержит детализацию `k1..k4: CriterionScoreDetail` (`numerator`, `denominator`, `has_empty_base`, `percentage`, целое `percentage_bp` без float, `points`) + `total_score` (`0..100`) и `rating_band` (`score_60_plus | score_40_59 | below_40`). Правила детерминированного расчёта `table_sha256` с исключением локальных полей площадки — в [rating-hash-spec.md](../integrations/platforms/rating-hash-spec.md).
4. **Передача `table_sha256` вместе с `result_table_url` и `calculation_rules_version` (дефект № 2):**
   - В команде `SubmitRatingChecksumCommand` (`submitRatingChecksum` в [main.tsp](../integrations/platforms/schemas/main.tsp)) до `04:00` оператор передаёт `table_sha256` и неизменяемый `result_table_url` (операция `getDailyRatingTable`), чтобы `special_portal` мог забрать и проверить по `SHA-256` реальную таблицу большинства при исходе `3 : 1` и раздать её всем к `06:00`.

### 3.2. Статусы суточного цикла (`RatingDayStatus`) и исходы сверки (`RatingReconciliationOutcome`)

| Исход сверки (`RatingReconciliationOutcome`) | Условие | Какая таблица действует с `06:00` и последствия |
|---|---|---|
| `confirmed_unanimous` | Все `4/4` контрольные суммы совпали ([NC-006#N6](../../concepts/nc-006-rating-reconciliation.md#N6)) | Таблица текущего дня подтверждена и публикуется с `06:00` у всех операторов и на портале |
| `provisional_majority` | Контрольные суммы не совпали, но есть большинство (`3/4`, либо `2/3` при непереданном хеше; [NC-006#N7](../../concepts/nc-006-rating-reconciliation.md#N7)) | Временно действует таблица большинства; операторы из `mismatching_operators` обязаны за **1 рабочий день** выявить и устранить причину расхождения ([NC-006#N8](../../concepts/nc-006-rating-reconciliation.md#N8)) |
| `fallback_previous_day` | Большинство не определено (`2 : 2` или все разные; [NC-006#N9](../../concepts/nc-006-rating-reconciliation.md#N9)) | Продолжают действовать подтверждённые результаты `effective_rating_day` предыдущего дня ([PPT-reconciliation-previous-day-kept](../requirements/preproject/PPT-reconciliation-previous-day-kept.md)) |

---

## 4. Сводный каталог событий и запросов чтения

### 4.1. Вебхук-события исполнения договоров (`receiveExecutionEvent` в [main.tsp](../integrations/platforms/schemas/main.tsp))

| Событие (TypeSpec-модель) | `type` | Отправитель | Назначение |
|---|---|---|---|
| `ContractConcludedEvent` | `contract.concluded` | `recording_operator` | Заключён договор (`PriceMoney` в тийинах, срок, `ktru_code`, признак `is_historical_24m`; [NC-011#N5](../../concepts/nc-011-contract-execution.md#N5), [NC-011#N15](../../concepts/nc-011-contract-execution.md#N15)) |
| `WinnerRefusedContractEvent` | `contract.winner_refused` | `recording_operator` | Победитель отказался от заключения договора ([NC-011#N6](../../concepts/nc-011-contract-execution.md#N6) → `K4`) |
| `ContractStageCompletedEvent` | `contract.stage_completed` | `recording_operator` | Выполнен этап / подписан акт приёмки с суммой `PriceMoney` и признаком соблюдения срока ([NC-011#N7](../../concepts/nc-011-contract-execution.md#N7)) |
| `ContractTermExtendedEvent` | `contract.term_extended` | `recording_operator` | Срок исполнения продлён (взаимное соглашение, вина заказчика, форс-мажор; [NC-011#N8](../../concepts/nc-011-contract-execution.md#N8)) |
| `ContractCompletedEvent` | `contract.completed` | `recording_operator` | Договор полностью исполнен (`completed_on_time`, сигнал разблокировки задатка победителя; [NC-011#N9](../../concepts/nc-011-contract-execution.md#N9), [PPT-collateral-release-trigger](../requirements/preproject/PPT-collateral-release-trigger.md)) |
| `ContractTerminatedEvent` | `contract.terminated` | `recording_operator` | Договор расторгнут (`fault_party`, документ, `is_disputed`, сигнал по задатку; [NC-011#N10](../../concepts/nc-011-contract-execution.md#N10)) |
| `ContractDisputeMarkedEvent` | `contract.dispute_marked` | `recording_operator` | Новая запись (`replaces_operation_id`): приложено пояснение участника, выставлен флаг `is_disputed = true` (исключение из `K3`; [NC-011#N12](../../concepts/nc-011-contract-execution.md#N12), [NC-011#N13](../../concepts/nc-011-contract-execution.md#N13)) |
| `ContractDisputeResolvedEvent` | `contract.dispute_resolved` | `recording_operator` | Новая запись (`replaces_operation_id`): спор разрешён судом или Агентством, `is_disputed = false`, установлена итоговая сторона причины ([NC-011#N14](../../concepts/nc-011-contract-execution.md#N14)) |
| `ExecutionRecordErrorResolvedEvent` | `contract.execution_error_resolved` | `recording_operator` | Ответ за 5 р.д. на обращение участника об ошибке в записи исполнения ([NC-006#N14](../../concepts/nc-006-rating-reconciliation.md#N14)) |

### 4.2. Команды и вебхук-события ночного рейтинга (`submitRatingChecksum`, `receiveRatingEvent` в [main.tsp](../integrations/platforms/schemas/main.tsp))

| Модель | Вид и `type` | Кто → Кому | Окно суточного цикла |
|---|---|---|---|
| `DailyOperatorMetricsPublishedEvent` | Событие `rating.daily_metrics_published` | Каждый оператор → Все операторы + `special_portal` | **До `02:00`** ([NC-006#N2](../../concepts/nc-006-rating-reconciliation.md#N2)) |
| `DailyRatingInputManifestLockedEvent` | Событие `rating.input_manifest_locked` | `special_portal` → Все 4 оператора | **Сразу после `02:00`** (фиксация 4 входов и опозданий; [NC-006#N10](../../concepts/nc-006-rating-reconciliation.md#N10), [PPT-reconciliation-common-input](../requirements/preproject/PPT-reconciliation-common-input.md)) |
| `SubmitRatingChecksumCommand` | Команда `rating.submit_checksum` | Каждый оператор → `special_portal` | **До `04:00`** ([NC-006#N3](../../concepts/nc-006-rating-reconciliation.md#N3), [NC-006#N4](../../concepts/nc-006-rating-reconciliation.md#N4)) |
| `RatingReconciliationCompletedEvent` | Событие `rating.reconciliation_completed` | `special_portal` → Все 4 оператора | **Сверка до `05:00`, публикация с `06:00`** ([NC-006#N5](../../concepts/nc-006-rating-reconciliation.md#N5)–[NC-006#N9](../../concepts/nc-006-rating-reconciliation.md#N9)) |

### 4.3. Запросы обычного чтения (`HTTPS GET`)

- `listContracts`, `getContract`, `listContractEvents` (`?since_version=N`) и `getWinnerContractRefusal` ([main.tsp](../integrations/platforms/schemas/main.tsp)) — чтение карточек, отказов победителя и дозапрос пропущенных подписанных записей исполнения договоров у `recording_operator` ([NC-006#N12](../../concepts/nc-006-rating-reconciliation.md#N12), [PPT-rating-fact-traceability](../requirements/preproject/PPT-rating-fact-traceability.md), [Q-020](../questions/Q-020-event-record-recovery.md));
- `getOperatorDailyMetrics` и `listRatingEvents` (`?since_version=N`) — чтение суточного пакета сводных счётчиков оператора и дозапрос пропущенных событий суточного цикла рейтинга;
- `getDailyRatingTable` — чтение рассчитанной канонической таблицы результатов (у оператора при сверке и на `special_portal` для действующего итога);
- `getDailyRatingReconciliation` и `getParticipantActiveRatings` — чтение протокола сверки дня и действующих баллов участника по кодам КТРУ.

---

## 5. Граница закреплённого контракта, предложение спецпорталу и заготовки ([Q-022](../questions/Q-022-special-portal-role.md), [Q-028](../questions/Q-028-agreed-scope.md))

- **Закреплено (идёт на подпись и в реализацию):** дневные события исполнения договоров (включая `WinnerRefusedContractEvent` с переходом права договора ко 2-му месту по [Q-024](../questions/Q-024-auction-after-result.md) и флаг `is_disputed`), явные раздельные счётчики `overall_counters` / `code_counters` до `02:00`, уникальный `entity_id = <YYYY-MM-DD>:<operator>` (`RatingDailyMetricsId`) для единого ключа потока `(entity_type, entity_id)` без коллизии 4 пакетов дня ([Q-020](../questions/Q-020-event-record-recovery.md), [SRC-025](../../incoming/session/2026-12-15-http-errors-branches-bidding-hash.md)), сдача `table_sha256` + `result_table_url` до `04:00`, итог сверки к `06:00` и дозапрос записей `since_version`.
- **Предложение владельцу `special_portal` (с fallback, [Q-022](../questions/Q-022-special-portal-role.md)):** публикация единого манифеста входного среза после `02:00` (`DailyRatingInputManifestLockedEvent`) — если портал не примет эту обязанность, операторы используют запасной вариант с жёстким cutoff `02:00` по подписанным пакетам и фиксированным буфером приёма.
- **Заготовки до закрытия `Q-*`:** точная формула `K3` при `0` договоров, полуинтервалы и канонизация `SHA-256` (`Q-004`, `Q-011`), детали межплощадочного подписания договора (`Q-016`), часовой пояс и секунды отсечек (`Q-019`).

## 6. Открытые вопросы (сохраняют статус `open`, решением не закрываются)

| Открытый вопрос | Что остаётся нерешённым и параметризовано в схемах |
|---|---|
| [Q-004](../questions/Q-004-rating.md) (`open`) | Правило `K3` при `0` договоров, точные полуинтервалы без дыры `69,9 … 70,0`, охват `K2–K4` (общий или по коду), холодный старт в День 1, порядок для новых участников без истории договоров и учёт прошлых не-спецаукционных договоров ([ разбор дефектов ](../research/rating-reconciliation-critique.md)) |
| [Q-011](../questions/Q-011-hashing.md) (`open`) | Каноническая сериализация `RatingResultTable` для `SHA-256` (порядок строк, формат дробей, кодировка, фильтр статусов Long list) |
| [Q-016](../questions/Q-016-contract-across-operators.md) (`open`) | В чьей системе подписывается договор при разных площадках заказчика и победителя, срок подписания до фиксации отказа победителя и кто/когда выставляет флаг `is_disputed` |
| [Q-019](../questions/Q-019-time-and-deadlines.md) (`open`) | Часовой пояс (`Asia/Tashkent`, `UTC+5`) и точная секунда суточного среза для отсечки `02:00 / 04:00 / 05:00 / 06:00` и окна «последние 24 месяца» |
| [Q-003](../questions/Q-003-data-scope.md) (`open`) | Глубина хранения первичных документов исполнения договоров на специальном портале |
| [Q-010](../questions/Q-010-company-matching.md) (`open`) | Правило агрегации договоров филиалов и головной организации при расчёте `K1–K4` |

## Позиции операторов по v1

| Оператор | Представитель | Позиция | Версия | Дата | Основание / замечание |
|---|---|---|---|---|---|
| UZEX | Не назначен | pending | — | — | Нет подтверждения |
| EBIRJA | Не назначен | pending | — | — | Нет подтверждения |
| Hayotbirja | Не назначен | pending | — | — | Нет подтверждения |
| Cooperation | Не назначен | pending | — | — | Нет подтверждения |
| Special Portal | Не назначен | pending | — | — | Добавлен по Q-022 |

## История версий

- 2026-12-14: v1 подготовлена по поручению пользователя ([SRC-019](../../incoming/session/2026-12-14-rating-critique-and-exchange.md)) вместе с критическим разбором ночной сверки, сквозным руководством и TypeSpec-схемами.
- 2026-12-14: v1 закреплена решением проекта (`agreed`, [SRC-020](../../incoming/session/2026-12-14-rfc-signoff-packs-and-audit.md)) и включена в [Пачку 4 на подпись операторам](signoff-packs.md). Все связанные вопросы `Q-*` оставлены `open`; позиции операторов — `pending`.
- 2026-12-15: уточнено по [SRC-024](../../incoming/session/2026-12-15-q020-q028-decisions.md) и [SRC-025](../../incoming/session/2026-12-15-http-errors-branches-bidding-hash.md): единый ключ потока `(entity_type, entity_id)` с `RatingDailyMetricsId = <YYYY-MM-DD>:<operator>`, `event_id` и дозапрос записей `listContractEvents` / `listRatingEvents` ([Q-020](../questions/Q-020-event-record-recovery.md)), добавлен Special Portal и пометка fallback для манифеста `02:00` ([Q-022](../questions/Q-022-special-portal-role.md)), отказ победителя и переход ко 2-му месту закреплены в контуре договора ([Q-024](../questions/Q-024-auction-after-result.md)), добавлена разметка заготовок ([Q-028](../questions/Q-028-agreed-scope.md)), `participant_key = (inn, branch_key)` ([Q-010](../questions/Q-010-company-matching.md)) и спецификация канонического `SHA-256` ([rating-hash-spec.md](../integrations/platforms/rating-hash-spec.md)).
