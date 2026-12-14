# Жизненные циклы, состояния и переходы модели

Статус: согласовано проектом (`v1` по [4 пачкам RFC](../proposals/signoff-packs.md), [TypeSpec `v0.3`](../integrations/platforms/schemas/README.md); позиции остальных операторов — `pending`).\
Связанные документы: [сущности модели](entities.md), [сценарии проверки](../scenarios/README.md), сквозные руководства [предотбора](../integrations/platforms/prequalification-lifecycle.md), [аукциона](../integrations/platforms/auction-lifecycle.md) и [договоров/рейтинга](../integrations/platforms/rating-and-execution-lifecycle.md).

Ниже сведены все внешние конечные автоматы общего обмена: кто инициирует переход, кто принимает решение, при каком условии переход допустим и какие события/последствия он порождает.

---

## 1. Запись Long list и споры по сведениям ([RFC-008](../proposals/RFC-008-prequalification-long-short-list.md), [prequalification-statuses.tsp](../integrations/platforms/schemas/prequalification-statuses.tsp))

**Двухуровневый статус `LongListStatus` (`active | suspended | excluded`):** ведётся одновременно на уровне участника (`participant_status` — проверки ст. 36 ЗРУ-684) и по каждому коду КТРУ внутри записи (`code_qualifications[].code_status` — лицензии, кадры и техника). Квалификация по коду `K` действует при `participant_status == "active"` **и** `code_status(K) == "active"`.

| Переход | Инициатор | Кто решает (владелец) | Условие | Событие и последствия |
|---|---|---|---|---|
| `(нет в обмене) → active` | Поставщик (внутренняя заявка) | `leading_operator` | Пройдены проверки ст. 36 и подтверждены требования хотя бы по одному коду КТРУ (за `<= 5` р.д., [NC-004#N4](../../concepts/nc-004-long-list.md#N4)–[NC-004#N7](../../concepts/nc-004-long-list.md#N7)) | `long_list.record_published` (`v1`): запись реплицируется всем операторам и на `special_portal`, включается в суточный рейтинг |
| `active → suspended` (участник или код) | Ежедневная/полугодовая проверка либо подтверждённое замечание | `leading_operator` | Истекла лицензия по коду, не пройдена проверка или идёт устранение несоответствия ([NC-004#N12](../../concepts/nc-004-long-list.md#N12), [Q-018](../questions/Q-018-long-list-record-exchange.md)) | `long_list.status_changed`: затронутый код (или весь участник) блокируется; сигнал на `special_portal` для синхронизации допуска |
| `suspended → active` | Повторная проверка / обновление документов | `leading_operator` | Устранено основание приостановки | `long_list.status_changed` (и/или `long_list.record_updated`) |
| `active | suspended → excluded` | Проверка или решение по основаниям нормы | `leading_operator` | Неустранимое несоответствие требованиям ([Q-018](../questions/Q-018-long-list-record-exchange.md)) | `long_list.status_changed`: прекращение квалификации по коду или участнику целиком |
| Замечание: `(нет) → open → corrected | rejected_with_explanation` | Другой оператор (`ReportLongListIssueCommand`) | `leading_operator` | Указана оспариваемая версия `target_operation_id` и обоснование ([NC-004#N13](../../concepts/nc-004-long-list.md#N13)) | `long_list.issue_reported` (таймер `<= 3` р.д.) → либо `long_list.record_updated` (`replaces_operation_id`) + `long_list.issue_resolved` (`corrected`), либо мотивированный отказ ([NC-004#N14](../../concepts/nc-004-long-list.md#N14)) |
| Смена ведущего оператора (`L1 → L2`) | Поставщик через `L2` (`RequestLeadingOperatorTransferCommand` + `ParticipantSignature`) | Текущий `L1` передаёт право записи `L2` | Валидна ЭЦП участника, сформирован снимок полной истории с `history_sha256` ([NC-004#N15](../../concepts/nc-004-long-list.md#N15), [Q-009](../questions/Q-009-leading-operator.md)) | `long_list.leading_operator_transferred`: `long_list_id` и история сохраняются, со следующей `state_version` писателем становится `L2` |

---

## 2. Сессия комиссии и допуск Short list ([RFC-008](../proposals/RFC-008-prequalification-long-short-list.md), [Q-006](../questions/Q-006-admission-owner.md) `agreed`)

| Объект и переход | Инициатор | Кто решает | Условие | Событие и последствия |
|---|---|---|---|---|
| Сессия: `(нет) → open_for_notes` | Секретарь комиссии (1-й р.д. месяца / полугодовой пересмотр) | `special_portal` | Сформирована повестка по `участник × ktru_code` (кандидаты `60+`, `40–59` и вопросы исключения; [NC-007#N16](../../concepts/nc-007-short-list-commission.md#N16), [NC-007#N17](../../concepts/nc-007-short-list-commission.md#N17)) | `commission.session_opened`: открыто окно `<= 3` р.д. для команды `SubmitCommissionOperatorNoteCommand` и `<= 5` р.д. для голосования |
| Сессия: `open_for_notes → voting` | Таймер 3 рабочих дней | `special_portal` | `now > operator_notes_ends_at` ([NC-007#N19](../../concepts/nc-007-short-list-commission.md#N19)) | Приём дополнительных справок операторов закрыт; продолжается голосование членов комиссии |
| Сессия: `voting → finalized` | Таймер 5 рабочих дней + ЭЦП председателя | `special_portal` | При кворуме `>= 2/3` — большинство голосов ([NC-007#N24](../../concepts/nc-007-short-list-commission.md#N24), [NC-007#N25](../../concepts/nc-007-short-list-commission.md#N25)); без кворума/решения в срок: `60+` → `included_auto_no_decision_60_plus` ([NC-007#N26](../../concepts/nc-007-short-list-commission.md#N26)), `40–59` → `deferred_no_decision_40_59` ([NC-007#N27](../../concepts/nc-007-short-list-commission.md#N27)) | `commission.decision_published` (голоса «за»/«против» и обезличенные обоснования «против») + обновление `ShortListAdmission` |
| Допуск `ShortListAdmission`: `(нет) | suspended → active` | Итог сессии комиссии / решение по возражению | `special_portal` | Исход `included_by_vote`, `included_auto_no_decision_60_plus` или `retained_on_review` | `short_list.admission_updated` (`status = "active"`): разрешена подача ставок по `ktru_code` ([PPT-short-list-admission-check](../requirements/preproject/PPT-short-list-admission-check.md)) |
| Допуск `ShortListAdmission`: `active → suspended | excluded` | Решение комиссии об исключении или потеря статуса в Long list | `special_portal` | Исход `excluded_by_vote` либо синхронизация с `LongListRecord` (детали прил. 7 и влияние на идущий аукцион — [Q-005](../questions/Q-005-sources.md), `SC-002`) | `short_list.admission_updated`: новые ставки отклоняются с `bidder_not_in_shortlist` |

---

## 3. «Специальный аукцион» и задатки ([RFC-007](../proposals/RFC-007-special-auction-state-commands-events.md), [statuses.tsp](../integrations/platforms/schemas/statuses.tsp))

| Переход `AuctionStatus` | Инициатор | Кто решает | Условие | Событие и последствия |
|---|---|---|---|---|
| `(модерация у мастера) → announced` | `master_operator` после модерации `<= 1` р.д. | `master_operator` | Заказчик из перечня 21, предмет из 83 видов, заблокированы 3 % + 0,5 % заказчика, до `bidding_starts_at >= 2` р.д. ([NC-008#N2](../../concepts/nc-008-announcement.md#N2)–[NC-008#N7](../../concepts/nc-008-announcement.md#N7)) | `auction.announced`: размещение у всех операторов; открыт приём `ReportCollateralStatusCommand`, ставки ещё не принимаются |
| `announced → bidding` | Таймер `bidding_starts_at` | `master_operator` | Наступило время старта торгов | `auction.bidding_started`: открыт приём `SubmitBidCommand` |
| `bidding → bidding` (приём ставки) | Поставщик через своего оператора (`SubmitBidCommand`) | `master_operator` | Участник `active` в Short list по коду, цена ниже текущей наименьшей ([Q-001](../questions/Q-001-bid-authority.md)), покрыт задаток 3 % (и доп. задаток при скидке `>= 20 %`, [Q-002](../questions/Q-002-collateral.md)), валидны ЭЦП | `auction.bid_accepted` (обезличенный `participation_token`, новая `current_lowest_price`) + при переторжке `auction.bidding_extended`. Отказ возвращается только отправителю в `OperationRecord` |
| `bidding ↔ paused` | Регламентное окно / предписание | `master_operator` | Внерабочее окно или заморозка по жалобе ([Q-001](../questions/Q-001-bid-authority.md), [Q-019](../questions/Q-019-time-and-deadlines.md)) | `auction.paused` / `auction.resumed` (остаток таймера сохраняется, ставки в `paused` не принимаются) |
| `bidding → closing` | Таймер `effective_ends_at` | `master_operator` | Истекло эффективное время торгов | `auction.closing_started`: приём ставок атомарно закрыт |
| `closing → completed` | Финализация книги ставок | `master_operator` | Принятые ставки есть от **`>= 2` уникальных участников** ([NC-009#N2](../../concepts/nc-009-bidding.md#N2)) | `auction.completed`: участники раскрываются; проигравшим — `release` задатков ([NC-010#N8](../../concepts/nc-010-fees-collateral.md#N8)), победителю — `hold_until_contract_end` ([NC-010#N9](../../concepts/nc-010-fees-collateral.md#N9)) |
| `closing → failed` | Финализация книги ставок | `master_operator` | Ставки подали `0` или `1` участник | `auction.failed`: все заблокированные задатки участников освобождаются |
| `announced | bidding | paused → cancelled` | Решение заказчика / предписание органа | `master_operator` | До подведения итогов ([Q-014](../questions/Q-014-announcement-states.md)) | `auction.cancelled`: все задатки участников освобождаются |

---

## 4. Договор, спорное расторжение и суточный цикл рейтинга ([RFC-009](../proposals/RFC-009-contract-execution-and-nightly-rating.md), [execution-and-rating-statuses.tsp](../integrations/platforms/schemas/execution-and-rating-statuses.tsp))

### 4.1. Договор и флаг спора (`ContractExecutionStatus` + `is_disputed`)

| Переход / факт | Инициатор | Кто решает | Условие | Событие, задаток и рейтинг |
|---|---|---|---|---|
| Отказ от договора (вне `ContractRecord`) | Неподписание / отказ победителя | `recording_operator` | Победитель отказался от заключения договора ([NC-011#N6](../../concepts/nc-011-contract-execution.md#N6), [Q-016](../questions/Q-016-contract-across-operators.md)) | `contract.winner_refused`: увеличивает счётчик отказов в **`K4`** |
| `(победа) → concluded` | Подписание электронного договора (или выгрузка за 24 мес.) | `recording_operator` | Договор заключён по итоговой цене победителя ([NC-011#N1](../../concepts/nc-011-contract-execution.md#N1), [NC-011#N5](../../concepts/nc-011-contract-execution.md#N5)) | `contract.concluded`: входит в знаменатель заключённых договоров **`K3`**; далее возможны `contract.stage_completed` и `contract.term_extended` |
| `concluded → completed` | Подписание финальной приёмки | `recording_operator` | Обязательства выполнены полностью ([NC-011#N9](../../concepts/nc-011-contract-execution.md#N9)) | `contract.completed` (`collateral_release_eligible = true`): площадка победителя разблокирует задаток ([PPT-collateral-release-trigger](../requirements/preproject/PPT-collateral-release-trigger.md)); учитывается в **`K1`** и **`K2`** |
| `concluded → terminated` | Заказчик / соглашение / форс-мажор | `recording_operator` | Указаны основание, `fault_party` и подтверждающий документ ([NC-011#N10](../../concepts/nc-011-contract-execution.md#N10), [NC-011#N11](../../concepts/nc-011-contract-execution.md#N11)) | `contract.terminated`: открыто окно `<= 5` р.д. на пояснение участника; триггер решения по задатку |
| Спор по расторжению: `is_disputed: false → true` | Поставщик (`SubmitTerminationExplanationCommand` за `<= 5` р.д.) | `recording_operator` | Стороны не пришли к согласию по вине участника ([NC-011#N12](../../concepts/nc-011-contract-execution.md#N12), [NC-011#N13](../../concepts/nc-011-contract-execution.md#N13)) | Новая запись `contract.dispute_marked` (`replaces_operation_id`): договор **исключается из числителя `K3`** ([PPT-execution-dispute-flag](../requirements/preproject/PPT-execution-dispute-flag.md)) |
| Разрешение спора: `is_disputed: true → false` | Решение суда или Агентства | `recording_operator` | Наличие вступившего в силу акта `authority_document` ([NC-011#N14](../../concepts/nc-011-contract-execution.md#N14)) | Новая запись `contract.dispute_resolved` (`replaces_operation_id`): восстанавливает учёт (или неучёт) в **`K3`** по `final_fault_party` |

### 4.2. Суточный цикл рейтинга (`RatingDayStatus`: `02:00 → 04:00 → 05:00 → 06:00`)

| Фаза суток | Окно времени ([Q-019](../questions/Q-019-time-and-deadlines.md)) | Действие и событие / команда | Правило отказа и последствия |
|---|---|---|---|
| `collecting_metrics` | До `02:00` | Каждый из 4 операторов рассылает `rating.daily_metrics_published` (`overall_counters` + `code_counters`) | Не успел до отсечки → фиксируется опоздание (`> 3` за месяц учитывается Агентством, [NC-006#N11](../../concepts/nc-006-rating-reconciliation.md#N11)) |
| Замок входного среза | Сразу после `02:00` | `special_portal` рассылает `rating.input_manifest_locked` из ровно 4 пакетов | За опоздавшего оператора для всех 4 площадок синхронно назначается его вчерашний пакет (`previous_day_fallback`, [PPT-reconciliation-common-input](../requirements/preproject/PPT-reconciliation-common-input.md)) |
| `calculating_scores` | До `04:00` | Все 4 оператора считают строки `(participant, ktru_code)` и шлют на портал `SubmitRatingChecksumCommand` (`table_sha256` + `result_table_url`) | Различение `0/0` (`has_empty_base = true`) и `0 %` ([PPT-rating-empty-base-distinct](../requirements/preproject/PPT-rating-empty-base-distinct.md)); открытые вопросы формулы — [Q-004](../questions/Q-004-rating.md), [Q-011](../questions/Q-011-hashing.md) |
| `reconciling_checksums → published` | До `05:00` сверка, с `06:00` публикация | `special_portal` рассылает `rating.reconciliation_completed` | `4/4` → `confirmed_unanimous`; есть большинство (`3/4`) → `provisional_majority` (отклонившемуся `1` р.д. на устранение, [NC-006#N8](../../concepts/nc-006-rating-reconciliation.md#N8)); нет большинства (`2:2`) → `fallback_previous_day` ([NC-006#N9](../../concepts/nc-006-rating-reconciliation.md#N9)) |
