# RFC-008: Контур предварительного отбора — статусные модели, команды и события Long list, комиссии и Short list (с TypeSpec-схемами)

Статус: agreed\
Версия: v1\
Дата: 2026-12-14\
Пачка на подпись: [Пачка 3 — Предотбор и торги спецаукциона](signoff-packs.md#пачка-3-предотбор-longshort-list-комиссия-и-торги-специального-аукциона)\
Решение проекта: базовый контракт v1 принят проектом — Дмитрий Дубина, 2026-12-14 ([SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md), [SRC-020](../../incoming/session/2026-12-14-rfc-signoff-packs-and-audit.md)) и вынесен на подпись операторам; открытые вопросы `Q-*` сохраняют статус `open`\
Опирается на принятые решения: [RFC-005](RFC-005-command-event-read.md) ([ADR-008](../adr/ADR-008-command-event-read.md)), [RFC-006](RFC-006-https-webhooks.md) ([ADR-006](../adr/ADR-006-https-webhooks.md)), [RFC-010](RFC-010-money-envelopes-and-actors.md) ([ADR-009](../adr/ADR-009-money-envelopes-and-actors.md)), [Q-006](../questions/Q-006-admission-owner.md) (`agreed`)\
Связан с контуром торгов: [RFC-007](RFC-007-special-auction-state-commands-events.md) (`shortlist_admission_ref` при подаче ставки), уточняет объекты квалификации и допуска из [RFC-003](RFC-003-external-api-by-state.md)\
Формальные схемы: [TypeSpec-спецификация обмена](../integrations/platforms/schemas/README.md)\
Сквозное руководство: [Полный путь предотбора: Long list, комиссия и Short list](../integrations/platforms/prequalification-lifecycle.md)

## Основания

- [SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md) — поручение описать и формализовать на TypeSpec контур предварительного отбора (Long list, взаимодействие с кабинетом комиссии и Short list), зафиксировав владение Short list за специальным порталом ([Q-006](../questions/Q-006-admission-owner.md)), двухуровневый статус записи Long list ([Q-018](../questions/Q-018-long-list-record-exchange.md)) и вынесение ночной сверки рейтинга в следующий отдельный шаг · прямо.
- [ADR-006](../adr/ADR-006-https-webhooks.md) и [ADR-008](../adr/ADR-008-command-event-read.md) — прямой HTTPS-транспорт (`POST` для команд и вебхуков с `Idempotency-Key`, `GET` для чтения), повторы отправителем и дедупликация получателем · по принятым решениям проекта.
- [Q-006](../questions/Q-006-admission-owner.md) (`agreed`) — оригинал Short list и кабинет комиссии ведёт внешний специальный информационный портал (`special_portal`) как отдельный узел обмена · по решению проекта.
- Пункты разбора нормы по Long list: [NC-004#N1](../../concepts/nc-004-long-list.md#N1)–[NC-004#N15](../../concepts/nc-004-long-list.md#N15) (выбор ведущего оператора, проверка по четырем основаниям и по кодам классификатора, передача записи всем операторам, состав записи, три значения статуса, периодичность проверок, сообщение об ошибке и 3-дневный ответ, смена ведущего оператора с полной историей) и общие правила обмена [NC-003#N4](../../concepts/nc-003-data-exchange-portal.md#N4)–[NC-003#N6](../../concepts/nc-003-data-exchange-portal.md#N6).
- Пункты разбора нормы по комиссии и Short list: [NC-007#N1](../../concepts/nc-007-short-list-commission.md#N1)–[NC-007#N4](../../concepts/nc-007-short-list-commission.md#N4), [NC-007#N11](../../concepts/nc-007-short-list-commission.md#N11)–[NC-007#N33](../../concepts/nc-007-short-list-commission.md#N33) (ведение Short list на портале по кодам классификатора, электронное голосование в кабинете комиссии, ежемесячные сессии и полугодовой пересмотр, 3 р.д. на справки операторов, 5 р.д. на голосование, кворум и автоисходы для `60+` и `40–59` баллов, подпись председателя, состав публикуемого решения без персональных голосов, возражения) и [NC-008#N9](../../concepts/nc-008-announcement.md#N9).
- Предпроектные требования: [PPT-long-list-single-writer](../requirements/preproject/PPT-long-list-single-writer.md), [PPT-long-list-record-distribution](../requirements/preproject/PPT-long-list-record-distribution.md), [PPT-long-list-record-structure](../requirements/preproject/PPT-long-list-record-structure.md), [PPT-long-list-error-report](../requirements/preproject/PPT-long-list-error-report.md), [PPT-long-list-record-history](../requirements/preproject/PPT-long-list-record-history.md), [PPT-short-list-admission-check](../requirements/preproject/PPT-short-list-admission-check.md), [PPT-short-list-decision-intake](../requirements/preproject/PPT-short-list-decision-intake.md), [PPT-exchange-creator-signature](../requirements/preproject/PPT-exchange-creator-signature.md), [PPT-exchange-correction-link](../requirements/preproject/PPT-exchange-correction-link.md).

## 1. Разделение владения и границы общего провода

В «специальном аукционе» предотбор распадается на **два связанных подконтура с разными владельцами оригинала**:

| Подконтур | Единица учёта в обмене | Кто владеет оригиналом (single writer) | Что остаётся внутри владельца (вне общего провода) |
|---|---|---|---|
| **Long list** (предварительный список) | `LongListRecord` (`участник`, внутри — массив квалификаций по `ktru_code`) | **Ведущий оператор** (`leading_operator: OperatorCode`), выбранный участником ([NC-004#N2](../../concepts/nc-004-long-list.md#N2), [PPT-long-list-single-writer](../requirements/preproject/PPT-long-list-single-writer.md)) | Подача анкеты участником, 5-дневная проверка по гос. ИС и документам ([NC-004#N3](../../concepts/nc-004-long-list.md#N3)–[NC-004#N6](../../concepts/nc-004-long-list.md#N6)), внутренний первичный отказ до включения ([Q-018](../questions/Q-018-long-list-record-exchange.md)) |
| **Кабинет комиссии и Short list** (отобранный список) | `CommissionSessionSummary`, `CommissionDecisionRecord` и `ShortListAdmission` (`участник × ktru_code`) | **Специальный информационный портал** (`special_portal`, [Q-006](../questions/Q-006-admission-owner.md) `agreed`) | Идентификация 26 голосующих членов и секретаря, заявления о конфликте интересов и персональные голоса членов ([NC-007#N6](../../concepts/nc-007-short-list-commission.md#N6)–[NC-007#N14](../../concepts/nc-007-short-list-commission.md#N14), [NC-007#N23](../../concepts/nc-007-short-list-commission.md#N23), [NC-007#N31](../../concepts/nc-007-short-list-commission.md#N31)) |

**Граница с рейтингом ([SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md)):** ночной обмен сводными показателями и сверка хешей (`02:00 / 04:00 / 06:00`, [NC-005](../../concepts/nc-005-rating.md), [NC-006](../../concepts/nc-006-rating-reconciliation.md)) вынесены в следующий самостоятельный RFC. В схемах этого документа подтверждённый балл участника передаётся как готовое входное поле `rating_score` (`decimal`) в материалах и решениях комиссии.

## 2. Статусные модели в общем обмене

### 2.1. Двухуровневый статус записи Long list (`LongListStatus`)

По норме статус в Long list принимает три значения ([NC-004#N10](../../concepts/nc-004-long-list.md#N10)), при этом проверка общеорганизационных оснований идёт по участнику целиком ([NC-004#N5](../../concepts/nc-004-long-list.md#N5)), а лицензии, специалисты и техника подтверждаются по каждому коду классификатора ([NC-004#N6](../../concepts/nc-004-long-list.md#N6), [PPT-long-list-record-structure](../requirements/preproject/PPT-long-list-record-structure.md)). По проектному решению [SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md) ([Q-018](../questions/Q-018-long-list-record-exchange.md)) один и тот же перечень `LongListStatus` применяется на **двух уровнях** `LongListRecord`:

1. `participant_status: LongListStatus` — статус участника в целом (результат ежедневной проверки четырёх общеорганизационных оснований по [NC-004#N5](../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../concepts/nc-004-long-list.md#N12));
2. `code_qualifications[].code_status: LongListStatus` — статус квалификации по конкретному `ktru_code` (результат ежедневной проверки срока лицензий/разрешений и полугодовой проверки работников и техники по [NC-004#N6](../../concepts/nc-004-long-list.md#N6), [NC-004#N12](../../concepts/nc-004-long-list.md#N12)), с раздельными отметками времени каждой проверки.

Эффективно квалификация в Long list по коду `K` действует тогда и только тогда, когда `participant_status == "active"` **и** `code_status(K) == "active"`.

| Статус (`LongListStatus`) | Терминальный | Значение на уровне участника / кода КТРУ |
|---|---|---|
| `active` | Нет | **Активен.** Все обязательные проверки пройдены; запись участвует в расчёте рейтинга и может выноситься на комиссию Short list |
| `suspended` | Нет | **Участие приостановлено.** Выявлено устранимое несоответствие (например истекла лицензия по конкретному коду или временно не пройдена ежедневная проверка) либо идёт разбирательство; может вернуться в `active` после подтверждения или перейти в `excluded` *(точные триггеры — [Q-018](../questions/Q-018-long-list-record-exchange.md))* |
| `excluded` | **Да** (для данной записи/кода до нового включения) | **Исключён из списка.** Участник исключён из Long list целиком либо лишён квалификации по данному коду классификатора |

```
(включение ведущим оператором: long_list.record_published)
                        │
                        ▼
                     active ◄──(восстановление: long_list.status_changed)──┐
                     │    │                                                │
  (приостановка)     │    └──────────────► suspended ──────────────────────┘
                     │                         │
                     ▼                         ▼
                  excluded ◄───────────────────┘
```

Дополнительно сообщение другого оператора об ошибке в записи ([NC-004#N13](../../concepts/nc-004-long-list.md#N13), [NC-004#N14](../../concepts/nc-004-long-list.md#N14)) имеет собственный жизненный цикл `LongListIssueStatus`: `open → corrected | rejected_with_explanation` со сроком ответа ведущего оператора **3 рабочих дня**.

### 2.2. Статусы сессии комиссии (`CommissionSessionStatus`) и исходы (`CommissionDecisionOutcome`)

Сессия открывается на специальном портале в первый рабочий день месяца (`monthly`) и при полугодовом пересмотре (`semiannual_review`, [NC-007#N16](../../concepts/nc-007-short-list-commission.md#N16)):

| Статус (`CommissionSessionStatus`) | Терминальный | Что доступно операторам в общем обмене |
|---|---|---|
| `open_for_notes` | Нет | **Открыт приём справок операторов (первые 3 р.д.).** Голосование на портале запущено, а операторы могут отправлять `SubmitCommissionOperatorNoteCommand` по участникам повестки ([NC-007#N19](../../concepts/nc-007-short-list-commission.md#N19)) |
| `voting` | Нет | **Идёт голосование (4–5-й р.д.).** Окно подачи дополнительных справок операторов закрыто; на портале продолжается 5-дневное голосование членов комиссии ([NC-007#N20](../../concepts/nc-007-short-list-commission.md#N20)) |
| `finalized` | **Да** | **Завершена.** Истёк 5-дневный срок, портал автоматически подсчитал итоги ([NC-007#N28](../../concepts/nc-007-short-list-commission.md#N28)), применил правила отсутствия кворума/решения (`60+` → автовключение по [NC-007#N26](../../concepts/nc-007-short-list-commission.md#N26); `40–59` → перенос на следующую сессию по [NC-007#N27](../../concepts/nc-007-short-list-commission.md#N27)) и разослал решения с подписью председателя ([NC-007#N29](../../concepts/nc-007-short-list-commission.md#N29)) |

### 2.3. Статус допуска в Short list (`ShortListStatus`, разрез `участник × ktru_code`)

Запись `ShortListAdmission` ведётся специальным порталом по паре `участник × ktru_code` ([NC-007#N4](../../concepts/nc-007-short-list-commission.md#N4), [NC-007#N22](../../concepts/nc-007-short-list-commission.md#N22)); её `admission_id` передаётся оператором участника в поле `shortlist_admission_ref` команды `SubmitBidCommand` и `ReportCollateralStatusCommand` специального аукциона ([RFC-007](RFC-007-special-auction-state-commands-events.md), [PPT-short-list-admission-check](../requirements/preproject/PPT-short-list-admission-check.md)).

| Статус (`ShortListStatus`) | Допуск к ставкам `SubmitBidCommand` | Основание перехода |
|---|---|---|
| `active` | **Разрешён** | Решение комиссии о включении (`included_by_vote`), автоматическое включение при `rating_score >= 60` без кворума/решения в срок (`included_auto_no_decision_60_plus`, [NC-007#N26](../../concepts/nc-007-short-list-commission.md#N26)), сохранение при пересмотре (`retained_on_review`) или удовлетворение возражения |
| `suspended` | **Запрещён** (новые ставки отклоняются с `bidder_not_in_shortlist`) | Временная приостановка квалификации по базовой записи Long list либо до рассмотрения вопроса комиссией *(основания прил. 7 открыты в [Q-005](../questions/Q-005-sources.md))* |
| `excluded` | **Запрещён** | Решение комиссии об исключении (`excluded_by_vote`, [NC-007#N5](../../concepts/nc-007-short-list-commission.md#N5)) либо исключение из Long list |

## 3. Команды общего обмена (`HTTPS POST` с `Idempotency-Key`)

В общий протокол вынесены только команды, пересекающие границу между операторами или между оператором и специальным порталом ([ADR-006](../adr/ADR-006-https-webhooks.md), [ADR-008](../adr/ADR-008-command-event-read.md)):

| Команда (TypeSpec-модель) | `type` в конверте | Кто → Кому | Допустимое состояние | Суть и нормативное основание |
|---|---|---|---|---|
| `ReportLongListIssueCommand` | `long_list.report_issue` | Другой оператор → Ведущий оператор **и** `special_portal` ([Q-025](../questions/Q-025-long-list-issue-route.md)) | Запись опубликована (`active` / `suspended`) | Обоснованное сообщение о неверных сведениях в конкретной версии записи ([NC-004#N13](../../concepts/nc-004-long-list.md#N13), [PPT-long-list-error-report](../requirements/preproject/PPT-long-list-error-report.md)). Отправляется напрямую обоим (`reportLongListIssue` ведущему и `registerLongListIssueAtPortal` на спецпортал); таймер 3 р.д. отсчитывается от записи на портале |
| `RequestLeadingOperatorTransferCommand` | `long_list.request_leading_transfer` | Новый ведущий оператор → Текущий ведущий оператор | Любой статус записи, нет незавершённой передачи и **нет активного заблокированного задатка в торгах** ([Q-026](../questions/Q-026-participant-operator-vs-leading.md)) | Запрос на смену ведущего оператора по заявлению участника, подписанному `ParticipantSignature` ([NC-004#N15](../../concepts/nc-004-long-list.md#N15), [PPT-long-list-record-history](../requirements/preproject/PPT-long-list-record-history.md), [Q-009](../questions/Q-009-leading-operator.md)). Передаёт право записи и полную историю новому ведущему оператору |
| `SubmitCommissionOperatorNoteCommand` | `commission.submit_operator_note` | Оператор → `special_portal` | Сессия комиссии в `open_for_notes` (`<= 3` р.д.) | Внесение представителем оператора дополнительной справки или заключения в кабинет комиссии по пункту повестки `участник × ktru_code` ([NC-007#N18](../../concepts/nc-007-short-list-commission.md#N18), [NC-007#N19](../../concepts/nc-007-short-list-commission.md#N19)) |
| `SubmitShortListAppealCommand` *(`[ЗАГОТОВКА до Q-005]`, [Q-028](../questions/Q-028-agreed-scope.md))* | `short_list.submit_appeal` | Оператор участника → `special_portal` | После `commission.decision_published` | Подача подписанного участником (`ParticipantSignature`) возражения на решение комиссии ([NC-007#N33](../../concepts/nc-007-short-list-commission.md#N33); необязательная заготовка до получения приложения 7 — [Q-005](../questions/Q-005-sources.md)) |

## 4. Каталог вебхук-событий (`receivePrequalificationEvent`)

*(Точный HTTP-путь вебхука и всех операций ниже задан единожды в [schemas/main.tsp](../integrations/platforms/schemas/main.tsp).)*

События Long list подписываются ведущим оператором (`EventEnvelope` с `OperatorSignature`, [PPT-exchange-creator-signature](../requirements/preproject/PPT-exchange-creator-signature.md)) и рассылаются трём остальным операторам и на `special_portal`. События комиссии и Short list подписываются специальным порталом (`PortalEventEnvelope` с `PortalSignature`, а решения комиссии — также ЭЦП председателя `OfficialSignature` по [NC-007#N29](../../concepts/nc-007-short-list-commission.md#N29)) и рассылаются всем четырём операторам.

| Событие (TypeSpec-модель) | `type` в конверте | Отправитель | Ключевой состав `payload` |
|---|---|---|---|
| `LongListRecordPublishedEvent` | `long_list.record_published` | `leading_operator` | Первичное включение участника в Long list (`state_version = 1`): `LongListRecord` с проверкой ст. 36 и подтверждёнными `code_qualifications` ([NC-004#N8](../../concepts/nc-004-long-list.md#N8), [PPT-long-list-record-distribution](../requirements/preproject/PPT-long-list-record-distribution.md)) |
| `LongListRecordUpdatedEvent` | `long_list.record_updated` | `leading_operator` | Обновление сведений о лицензиях, кадрах, технике, добавление кодов КТРУ, плановые отметки проверок либо исправление ошибки со ссылкой `replaces_operation_id` ([NC-004#N11](../../concepts/nc-004-long-list.md#N11), [NC-004#N12](../../concepts/nc-004-long-list.md#N12), [PPT-exchange-correction-link](../requirements/preproject/PPT-exchange-correction-link.md)) |
| `LongListStatusChangedEvent` | `long_list.status_changed` | `leading_operator` | Смена `participant_status` и/или `code_status` по конкретным `ktru_code` (`active / suspended / excluded`) с причиной и актуальным снимком записи ([NC-004#N10](../../concepts/nc-004-long-list.md#N10), [SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md)) |
| `LongListIssueReportedEvent` | `long_list.issue_reported` | `leading_operator` | Зарегистрированное сообщение об ошибке от другого оператора (`issue_id`, `reporter_operator`, `target_operation_id`, `response_due_at` +3 р.д.; [NC-004#N13](../../concepts/nc-004-long-list.md#N13)) |
| `LongListIssueResolvedEvent` | `long_list.issue_resolved` | `leading_operator` | Ответ ведущего оператора в течение 3 р.д. со ссылкой на `issue_operation_id`: `corrected` (указывает `correction_operation_id`) либо `rejected_with_explanation` с мотивированным ответом ([NC-004#N14](../../concepts/nc-004-long-list.md#N14), [PPT-long-list-error-report](../requirements/preproject/PPT-long-list-error-report.md)) |
| `LongListLeadingOperatorTransferredEvent` | `long_list.leading_operator_transferred` | Прежний `leading_operator` | Завершённая передача участника от `previous_leading_operator` к `new_leading_operator` со ссылкой и контрольной суммой полной истории записи ([NC-004#N15](../../concepts/nc-004-long-list.md#N15), [PPT-long-list-record-history](../requirements/preproject/PPT-long-list-record-history.md)) |
| `CommissionSessionOpenedEvent` | `commission.session_opened` | `special_portal` | Открытие ежемесячной или полугодовой сессии: `session_id`, повестка `agenda_items` (`участник × ktru_code`, входной `rating_score`), дедлайны 3 р.д. для справок и 5 р.д. для голосования ([NC-007#N16](../../concepts/nc-007-short-list-commission.md#N16)–[NC-007#N20](../../concepts/nc-007-short-list-commission.md#N20)) |
| `CommissionDecisionPublishedEvent` | `commission.decision_published` | `special_portal` | Автоматическая рассылка подписанного председателем решения комиссии по `участник × ktru_code`: исход голосования или автоисхода (`60+` / `40–59`), число голосов `votes_for` / `votes_against` и обезличенные обоснования голосов «против» без ФИО голосовавших ([NC-007#N15](../../concepts/nc-007-short-list-commission.md#N15), [NC-007#N26](../../concepts/nc-007-short-list-commission.md#N26)–[NC-007#N31](../../concepts/nc-007-short-list-commission.md#N31), [PPT-short-list-decision-intake](../requirements/preproject/PPT-short-list-decision-intake.md)) |
| `ShortListAdmissionUpdatedEvent` | `short_list.admission_updated` | `special_portal` | Создание или изменение записи допуска `ShortListAdmission` (`active / suspended / excluded`) по `участник × ktru_code`, используемой операторами для проверки допуска к ставкам ([PPT-short-list-admission-check](../requirements/preproject/PPT-short-list-admission-check.md), [Q-006](../questions/Q-006-admission-owner.md)) |

## 5. Запросы обычного чтения (`HTTPS GET`, без `Idempotency-Key`)

По [ADR-008](../adr/ADR-008-command-event-read.md) для сверки и догоняющего чтения после пропуска вебхуков предусмотрены:

- **На ведущем операторе (`LeadingOperatorLongListReadApi`, [schemas/main.tsp](../integrations/platforms/schemas/main.tsp)):**
  - `listLongListRecords` — список записей Long list ведущего оператора (фильтры `participant_status`, `ktru_code`, `inn`);
  - `listLongListStatuses` — формальное описание статусов `LongListStatusDescriptor[]`;
  - `getLongListRecord` — актуальный снимок `LongListRecord` с `state_version`;
  - `getLongListHistory` — полная неизменяемая история операций записи для аудита и передачи при смене ведущего оператора ([NC-004#N15](../../concepts/nc-004-long-list.md#N15), [PPT-long-list-record-history](../requirements/preproject/PPT-long-list-record-history.md)).
- **На специальном информационном портале (`SpecialPortalPrequalificationReadApi`, [schemas/main.tsp](../integrations/platforms/schemas/main.tsp)):**
  - `listCommissionSessions` и `getCommissionSession` — повестка, сроки и опубликованные решения сессии комиссии;
  - `listShortListAdmissions`, `listShortListStatuses` и `getShortListAdmission` — актуальный реестр и снимок записей допуска `ShortListAdmission` в разрезе `участник × ktru_code`.

## 6. Граница закреплённого контракта и заготовок ([Q-028](../questions/Q-028-agreed-scope.md))

- **Закреплено (идёт на подпись и в реализацию):** владение `LongListRecord` за ведущим оператором, владение `CommissionSessionSummary` / `ShortListAdmission` за `special_portal` ([Q-006](../questions/Q-006-admission-owner.md)), 4 канонических основания `Article36Ground` ([Q-030](../questions/Q-030-article-36-grounds.md)), маршрут жалобы напрямую ведущему и на портал ([Q-025](../questions/Q-025-long-list-issue-route.md)), запрет смены ведущего при активном задатке ([Q-026](../questions/Q-026-participant-operator-vs-leading.md)), дозапрос записей `listLongListEvents` (`since_version`, [Q-020](../questions/Q-020-event-record-recovery.md)), все 9 вебхук-событий и команды `reportLongListIssue`, `registerLongListIssueAtPortal`, `requestLeadingOperatorTransfer`, `submitCommissionOperatorNote`.
- **Заготовки до закрытия `Q-*` (необязательны к реализации до решения вопроса):** команда `submitShortListAppeal` (`Q-005`), точные триггеры `suspended` vs `excluded` (`Q-018`), точные регламентные сроки смены ведущего (`Q-009`), единый ключ филиалов (`Q-010`), многокодовое участие (`Q-013`).

## 7. Связь с открытыми вопросами

| Вопрос | Статус | Как отражён в RFC-008 и TypeSpec-схемах |
|---|---|---|
| [Q-006](../questions/Q-006-admission-owner.md) | **agreed** | Специальный портал (`special_portal`) выделен в `ExchangeActorCode`, владеет `CommissionSessionSummary` и `ShortListAdmission`, рассылает `PortalEventEnvelope` |
| [Q-018](../questions/Q-018-long-list-record-exchange.md) | open (частичное решение [SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md)) | Зафиксирован двухуровневый `LongListStatus` (`participant_status` + `code_status`) и раздельные даты проверок; первичный отказ до включения оставлен внутренним, эскалация споров по замечаниям открыта |
| [Q-009](../questions/Q-009-leading-operator.md) | open | Смена ведущего оператора оформлена командой `RequestLeadingOperatorTransferCommand` с `ParticipantSignature`, событием `LongListLeadingOperatorTransferredEvent` и чтением `/history`; точные регламентные сроки остаются за Q-009 |
| [Q-005](../questions/Q-005-sources.md) | open | Приложение 7 отсутствует: `SubmitShortListAppealCommand` и точные коды исключения из Short list помечены кандидатами (`?`) |
| [Q-010](../questions/Q-010-company-matching.md) | open | Участник передаётся через `OrganizationRef` (`inn` + `branches` + локальный ID источника) |
| [Q-013](../questions/Q-013-shortlist-code-participation.md) | open | `ShortListAdmission` типизирован по `participant × ktru_code`, а его `admission_id` напрямую связывается с `shortlist_admission_ref` в `SpecialAuction` |

## Позиции операторов по v1

| Оператор | Представитель | Позиция | Версия | Дата | Основание / замечание |
|---|---|---|---|---|---|
| UZEX | Не назначен | pending | — | — | Нет подтверждения |
| EBIRJA | Не назначен | pending | — | — | Нет подтверждения |
| Hayotbirja | Не назначен | pending | — | — | Нет подтверждения |
| Cooperation | Не назначен | pending | — | — | Нет подтверждения |
| Special Portal | Не назначен | pending | — | — | Добавлен по Q-022 |

## История версий

- 2026-12-14: v1 подготовлена по поручению пользователя ([SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md)) вместе со сквозным руководством и пакетом TypeSpec-схем.
- 2026-12-14: v1 закреплена решением проекта (`agreed`, [SRC-020](../../incoming/session/2026-12-14-rfc-signoff-packs-and-audit.md)) и включена в [Пачку 3 на подпись операторам](signoff-packs.md). Позиции операторов — `pending`; связанные открытые вопросы `Q-*` оставлены `open`.
- 2026-12-15: уточнено по [SRC-023](../../incoming/session/2026-12-15-cleanup-and-q029-q030.md) и [SRC-024](../../incoming/session/2026-12-15-q020-q028-decisions.md): 4 основания ст. 36 ([Q-030](../questions/Q-030-article-36-grounds.md)), двойная отправка жалобы ведущему и на спецпортал ([Q-025](../questions/Q-025-long-list-issue-route.md)), запрет смены ведущего при активном задатке ([Q-026](../questions/Q-026-participant-operator-vs-leading.md)), разметка заготовок ([Q-028](../questions/Q-028-agreed-scope.md)), добавлен Special Portal ([Q-022](../questions/Q-022-special-portal-role.md)).
