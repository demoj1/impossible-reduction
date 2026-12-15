# Полный путь предотбора: Long list, комиссия и Short list

Статус: draft (сквозное руководство проекта `v0.1` по [RFC-008](../../proposals/RFC-008-prequalification-long-short-list.md) и [SRC-018](../../../incoming/session/2026-12-14-prequalification-lists-design.md)).\
Основа: принятые проектом [ADR-006](../../adr/ADR-006-https-webhooks.md) (HTTPS + вебхуки), [ADR-008](../../adr/ADR-008-command-event-read.md) (идемпотентные команды/события и обычное чтение), [Q-006](../../questions/Q-006-admission-owner.md) (`agreed`: оригинал Short list и кабинет комиссии на специальном портале) и компилируемые [TypeSpec-схемы](schemas/README.md).

В этом контуре два владельца данных, и важно их не путать:
- **В Long list хозяин конкретной записи — ведущий оператор (`leading_operator`)**, которого выбрал сам поставщик ([NC-004#N2](../../../concepts/nc-004-long-list.md#N2), [PPT-long-list-single-writer](../../requirements/preproject/PPT-long-list-single-writer.md)). В примере ниже поставщик сначала выбирает **`ebirja`**, а позже переходит на **`hayotbirja`**.
- **В комиссии и Short list хозяин оригинала — специальный информационный портал (`special_portal`)** ([Q-006](../../questions/Q-006-admission-owner.md) `agreed`, [NC-007#N4](../../../concepts/nc-007-short-list-commission.md#N4), [NC-007#N12](../../../concepts/nc-007-short-list-commission.md#N12)). Все четыре оператора принимают от него решения комиссии и записи допуска `ShortListAdmission`, чтобы без ручного участия публиковать решения ([PPT-short-list-decision-intake](../../requirements/preproject/PPT-short-list-decision-intake.md)) и проверять право подачи ставок в спецаукционе ([PPT-short-list-admission-check](../../requirements/preproject/PPT-short-list-admission-check.md)).

Ночной расчёт и сверка хешей рейтинга (`02:00 / 04:00 / 06:00`) здесь не описываются — они вынесены в следующий отдельный шаг ([SRC-018](../../../incoming/session/2026-12-14-prequalification-lists-design.md)), а балл `rating_score` приходит в сессию комиссии уже посчитанным.

## Сквозная диаграмма взаимодействия

```mermaid
sequenceDiagram
  autonumber
  actor S as Поставщик
  participant L as Ведущий оператор (ebirja)
  participant H as Другой оператор (hayotbirja)
  participant P as Спецпортал (special_portal)

  Note over S,L: Внутренняя проверка анкеты у ведущего оператора <= 5 р.д.<br/>(ст. 36 ЗРУ-684 + лицензии, кадры и техника по кодам КТРУ)
  par 1. Публикация записи Long list в общий обмен
    L->>H: receivePrequalificationEvent (long_list.record_published, v1)
    L->>P: receivePrequalificationEvent (long_list.record_published, v1)
  end

  Note over L,H: 2. Сообщение другого оператора об ошибке в записи и ответ <= 3 р.д.
  H->>L: reportLongListIssue (ReportLongListIssueCommand)
  L-->>H: 200 OK CommandResponse (issue_id, response_due_at)
  L->>P: receivePrequalificationEvent (long_list.issue_reported)
  L->>H: receivePrequalificationEvent (long_list.record_updated, replaces_operation_id)
  L->>H: receivePrequalificationEvent (long_list.issue_resolved, corrected)

  Note over P,H: 3. Ежемесячная сессия комиссии на Спецпортале (1-й р.д. месяца)
  par Открытие сессии комиссии (3 р.д. на справки, 5 р.д. на голосование)
    P->>L: receivePrequalificationEvent (commission.session_opened)
    P->>H: receivePrequalificationEvent (commission.session_opened)
  end
  L->>P: submitCommissionOperatorNote (<= 3 р.д.)
  P-->>L: 200 OK CommandResponse
  Note over P: Члены комиссии голосуют с ЭЦП в кабинете портала <= 5 р.д.<br/>(или срабатывает правило автоисхода 60+ / переноса 40-59)
  par 4. Публикация решения комиссии и допуска Short list
    P->>L: receivePrequalificationEvent (commission.decision_published)
    P->>H: receivePrequalificationEvent (commission.decision_published)
    P->>L: receivePrequalificationEvent (short_list.admission_updated, active)
    P->>H: receivePrequalificationEvent (short_list.admission_updated, active)
  end

  Note over S,H: 5. Смена ведущего оператора (ebirja -> hayotbirja) с полной историей
  S->>H: Заявление о переходе + ЭЦП участника
  H->>L: requestLeadingOperatorTransfer (RequestLeadingOperatorTransferCommand)
  L-->>H: 200 OK CommandResponse (history_url, new_state_version)
  H->>L: getLongListHistory
  L->>P: receivePrequalificationEvent (long_list.leading_operator_transferred)
```

---

## 1. Публикация записи Long list ведущим оператором

Как именно поставщик заполняет анкету у выбранного им оператора и как модератор в течение 5 рабочих дней сверяет его с гос. ИС ([NC-004#N3](../../../concepts/nc-004-long-list.md#N3)–[NC-004#N7](../../../concepts/nc-004-long-list.md#N7)) — внутренняя кухня ведущего оператора. В общий межоператорский провод запись выходит в момент положительного решения о включении ([NC-004#N8](../../../concepts/nc-004-long-list.md#N8)):

- Запись несёт **двухуровневый статус** (`active | suspended | excluded`, [SRC-018](../../../incoming/session/2026-12-14-prequalification-lists-design.md)):
  - `participant_status` — общий статус организации по результатам ежедневной проверки четырёх оснований ст. 36 ([NC-004#N5](../../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12));
  - `code_qualifications[].code_status` — отдельный статус по каждому коду КТРУ с подтверждёнными лицензиями, работниками и техникой и раздельными отметками проверок (`licenses_checked_at` — ежедневно, `resources_checked_at` — раз в полугодие; [NC-004#N6](../../../concepts/nc-004-long-list.md#N6), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12)).

### Пример вебхука включения в Long list (`receivePrequalificationEvent`)

*(Точный HTTP-путь операции см. в [schemas/main.tsp](schemas/main.tsp). Вебхуки передаются без `Idempotency-Key` — дедупликация и порядок по `(entity_id, state_version)`, [RFC-011](../../proposals/RFC-011-idempotency-header-and-state-version.md).)*

```json
{
  "event_id": "evt-eb-ll-2027-00042-v1",
  "kind": "event",
  "type": "long_list.record_published",
  "schema_version": "1.0",
  "sender": "ebirja",
  "entity_type": "long_list_record",
  "entity_id": "ebirja:ll-2027-00042",
  "state_version": 1,
  "created_at": "2027-01-20T09:00:00Z",
  "operator_signature": {
    "signer_operator": "ebirja",
    "pkcs7_b64": "MIIHbAYJKoZIhvcNAQcCoIIHX...",
    "signed_at": "2027-01-20T09:00:00Z"
  },
  "payload": {
    "record": {
      "long_list_id": "ebirja:ll-2027-00042",
      "state_version": 1,
      "participant": {
        "inn": "305112233",
        "source_operator": "ebirja",
        "source_company_id": "eb-8841",
        "branches": {
          "gnk-code": "000"
        },
        "title": "MChJ PromAvtomatika Servis",
        "is_resident": true
      },
      "leading_operator": "ebirja",
      "participant_status": "active",
      "article36_check": {
        "passed": true,
        "checked_at": "2027-01-20T08:30:00Z",
        "failed_grounds": []
      },
      "code_qualifications": [
        {
          "ktru_code": "72.20.10.000-00001",
          "code_status": "active",
          "licenses_required": true,
          "licenses": [
            {
              "license_number": "LIC-UZ-2025-9912",
              "issuer": "Комитет промышленной, радиационной и ядерной безопасности",
              "scope": "Обслуживание опасных производственных систем АСУ ТП",
              "issued_at": "2025-04-10T00:00:00Z",
              "expires_at": "2030-04-10T00:00:00Z",
              "is_valid": true
            }
          ],
          "specialists": {
            "required": true,
            "confirmed_count": 14,
            "summary": "Инженеры АСУ ТП и КИПиА с подтверждённой аттестацией"
          },
          "equipment": {
            "required": true,
            "confirmed_count": 6,
            "summary": "Передвижные лаборатории диагностики и стенды калибровки"
          },
          "included_at": "2027-01-20T09:00:00Z",
          "licenses_checked_at": "2027-01-20T08:35:00Z",
          "resources_checked_at": "2027-01-20T08:40:00Z"
        }
      ],
      "included_at": "2027-01-20T09:00:00Z",
      "last_checked_at": "2027-01-20T08:40:00Z",
      "updated_at": "2027-01-20T09:00:00Z",
      "leading_operator_history": [
        {
          "operator": "ebirja",
          "assigned_at": "2027-01-20T09:00:00Z"
        }
      ]
    }
  }
}
```

Все операторы и `special_portal` сохраняют запись в локальной проекции Long list ([PPT-long-list-record-distribution](../../requirements/preproject/PPT-long-list-record-distribution.md)) и отвечают `200 OK` с `WebhookAck`. Изменять запись вправе **только** её текущий `leading_operator` (`ebirja`, [PPT-long-list-single-writer](../../requirements/preproject/PPT-long-list-single-writer.md)).

---

## 2. Ежедневные проверки, сообщение другого оператора об ошибке и исправление

1. **Плановая смена статуса ведущим оператором:** если при ежедневной проверке ст. 36 обнаружилась налоговая задолженность, `ebirja` рассылает `long_list.status_changed` с `participant_status = "suspended"`. Если же истекла лицензия только по одному коду КТРУ, меняется лишь `code_status = "suspended"` у этого кода, а остальные направления поставщика остаются `active` ([SRC-018](../../../incoming/session/2026-12-14-prequalification-lists-design.md)).
2. **Сообщение об ошибке от другого оператора ([NC-004#N13](../../../concepts/nc-004-long-list.md#N13), [PPT-long-list-error-report](../../requirements/preproject/PPT-long-list-error-report.md)):** допустим, `hayotbirja` обнаружила, что в записи указано неверное число аттестованных специалистов, и отправляет команду ведущему оператору:

### Пример команды о неверных сведениях (`reportLongListIssue`)

*(Операция `reportLongListIssue` в [schemas/main.tsp](schemas/main.tsp), `longListId = ebirja:ll-2027-00042`.)*

Заголовок HTTP: `Idempotency-Key: cmd-hb-ll-issue-0091`

```json
{
  "kind": "command",
  "type": "long_list.report_issue",
  "schema_version": "1.0",
  "sender": "hayotbirja",
  "entity_type": "long_list_record",
  "entity_id": "ebirja:ll-2027-00042",
  "created_at": "2027-01-22T10:15:00Z",
  "operator_signature": {
    "signer_operator": "hayotbirja",
    "pkcs7_b64": "MIIHbAYJKoZIhvcNAQcCoIIHX...",
    "signed_at": "2027-01-22T10:15:00Z"
  },
  "payload": {
    "long_list_id": "ebirja:ll-2027-00042",
    "target_operation_id": "evt-eb-ll-2027-00042-v1",
    "target_state_version": 1,
    "ktru_code": "72.20.10.000-00001",
    "claim_text": "Два аттестата промышленной безопасности из заявленных 14 аннулированы реестром органа 2027-01-15.",
    "evidence_documents": [
      {
        "document_id": "doc-check-77",
        "filename": "registry_extract_2027_01_15.pdf",
        "content_type": "application/pdf",
        "size_bytes": 128400,
        "sha256": "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b",
        "download_url": "https://api.hayotbirja.uz/v1/documents/doc-check-77"
      }
    ]
  }
}
```

Ведущий оператор регистрирует обращение, рассылает всем операторам и на `special_portal` событие `long_list.issue_reported` с дедлайном `response_due_at` (**+3 рабочих дня**, [NC-004#N14](../../../concepts/nc-004-long-list.md#N14)) и в пределах 3 р.д.:
- либо выпускает новую версию записи `long_list.record_updated` с полем `replaces_operation_id: "evt-eb-ll-2027-00042-v1"` ([PPT-exchange-correction-link](../../requirements/preproject/PPT-exchange-correction-link.md)) и следом `long_list.issue_resolved` (`resolution_status: "corrected"`, `correction_operation_id`);
- либо рассылает `long_list.issue_resolved` (`resolution_status: "rejected_with_explanation"`) с мотивированным ответом, привязанным к `issue_operation_id: "cmd-hb-ll-issue-0091"`.

---

## 3. Сессия комиссии на Спецпортале и справки операторов

В первый рабочий день месяца (или при полугодовом пересмотре, [NC-007#N16](../../../concepts/nc-007-short-list-commission.md#N16)) секретарь открывает сессию в кабинете комиссии на `special_portal`. Спецпортал автоматически включает в повестку кандидатов по рассчитанному рейтингу (`60+` и `40–59` баллов) и дела об исключении ([NC-007#N17](../../../concepts/nc-007-short-list-commission.md#N17)) и рассылает всем четырём операторам вебхук `commission.session_opened`:

### Пример вебхука открытия сессии комиссии (`receivePrequalificationEvent`)

```json
{
  "event_id": "evt-portal-cs-2027-02-v1",
  "kind": "event",
  "type": "commission.session_opened",
  "schema_version": "1.0",
  "sender": "special_portal",
  "entity_type": "commission_session",
  "entity_id": "portal:cs-2027-02",
  "state_version": 1,
  "created_at": "2027-02-01T04:00:00Z",
  "portal_signature": {
    "signer": "special_portal",
    "pkcs7_b64": "MIIHbAYJKoZIhvcNAQcCoIIHX...",
    "signed_at": "2027-02-01T04:00:00Z"
  },
  "payload": {
    "session": {
      "session_id": "portal:cs-2027-02",
      "state_version": 1,
      "session_kind": "monthly",
      "status": "open_for_notes",
      "opened_at": "2027-02-01T04:00:00Z",
      "operator_notes_ends_at": "2027-02-04T13:00:00Z",
      "voting_ends_at": "2027-02-08T13:00:00Z",
      "agenda_items": [
        {
          "agenda_item_id": "item-2027-02-001",
          "participant": {
            "inn": "305112233",
            "source_operator": "ebirja",
            "source_company_id": "eb-8841",
            "branches": {
              "gnk-code": "000"
            },
            "title": "MChJ PromAvtomatika Servis",
            "is_resident": true
          },
          "leading_operator": "ebirja",
          "long_list_id": "ebirja:ll-2027-00042",
          "ktru_code": "72.20.10.000-00001",
          "agenda_action": "inclusion",
          "rating_score": 74.5,
          "rating_band": "score_60_plus"
        }
      ]
    }
  }
}
```

### Подача справки оператором в кабинет комиссии (`<= 3` рабочих дней, [NC-007#N19](../../../concepts/nc-007-short-list-commission.md#N19))

Пока сессия в статусе `open_for_notes` (`now <= operator_notes_ends_at`), ведущий или любой другой оператор может передать на `special_portal` дополнительную справку/заключение по участнику (операция `submitCommissionOperatorNote` в [schemas/main.tsp](schemas/main.tsp) для `sessionId = portal:cs-2027-02`):

Заголовок HTTP: `Idempotency-Key: cmd-eb-cs-note-2027-02-001`

```json
{
  "kind": "command",
  "type": "commission.submit_operator_note",
  "schema_version": "1.0",
  "sender": "ebirja",
  "entity_type": "commission_session",
  "entity_id": "portal:cs-2027-02",
  "created_at": "2027-02-02T07:20:00Z",
  "operator_signature": {
    "signer_operator": "ebirja",
    "pkcs7_b64": "MIIHbAYJKoZIhvcNAQcCoIIHX...",
    "signed_at": "2027-02-02T07:20:00Z"
  },
  "payload": {
    "session_id": "portal:cs-2027-02",
    "agenda_item_id": "item-2027-02-001",
    "participant": {
      "inn": "305112233",
      "source_operator": "ebirja",
      "source_company_id": "eb-8841",
      "branches": {
        "gnk-code": "000"
      },
      "title": "MChJ PromAvtomatika Servis",
      "is_resident": true
    },
    "ktru_code": "72.20.10.000-00001",
    "note_kind": "leading_operator_brief",
    "summary_text": "По результатам выездной и реестровой сверки подтверждены 12 действующих инженеров и 6 единиц техники.",
    "attachments": []
  }
}
```

---

## 4. Итог голосования комиссии и выдача допуска Short list

По истечении 5 рабочих дней (`voting_ends_at`) специальный портал автоматически подсчитывает голоса ([NC-007#N28](../../../concepts/nc-007-short-list-commission.md#N28)):
- если кворум (`>= 2/3` от 26 голосующих членов, [NC-007#N24](../../../concepts/nc-007-short-list-commission.md#N24)) набран — решение принимается большинством (при равенстве решает голос председателя, [NC-007#N25](../../../concepts/nc-007-short-list-commission.md#N25));
- если кворума нет или решение не принято в срок: при `rating_score >= 60` участник автоматически включается в Short list (`included_auto_no_decision_60_plus`, [NC-007#N26](../../../concepts/nc-007-short-list-commission.md#N26)), а при `40–59` баллах вопрос переносится на следующую сессию (`deferred_no_decision_40_59`, [NC-007#N27](../../../concepts/nc-007-short-list-commission.md#N27)).

Спецпортал рассылает операторам два события:
1. **`commission.decision_published`** — для автоматической публикации решения комиссии у всех операторов с числом голосов «за» / «против», письменными обоснованиями голосов «против» (без раскрытия ФИО голосовавших — [NC-007#N30](../../../concepts/nc-007-short-list-commission.md#N30), [NC-007#N31](../../../concepts/nc-007-short-list-commission.md#N31)) и ЭЦП председателя ([NC-007#N29](../../../concepts/nc-007-short-list-commission.md#N29), [PPT-short-list-decision-intake](../../requirements/preproject/PPT-short-list-decision-intake.md));
2. **`short_list.admission_updated`** — актуальная карточка допуска `ShortListAdmission` в разрезе `участник × ktru_code`.

### Пример вебхуков решения комиссии и активации Short list

```json
{
  "event_id": "evt-portal-cs-dec-2027-02-001",
  "kind": "event",
  "type": "commission.decision_published",
  "schema_version": "1.0",
  "sender": "special_portal",
  "entity_type": "commission_session",
  "entity_id": "portal:cs-2027-02",
  "state_version": 2,
  "created_at": "2027-02-08T13:05:00Z",
  "portal_signature": {
    "signer": "special_portal",
    "pkcs7_b64": "MIIHbAYJKoZIhvcNAQcCoIIHX...",
    "signed_at": "2027-02-08T13:05:00Z"
  },
  "payload": {
    "decision": {
      "decision_id": "portal:dec-2027-02-001",
      "session_id": "portal:cs-2027-02",
      "agenda_item_id": "item-2027-02-001",
      "participant": {
        "inn": "305112233",
        "source_operator": "ebirja",
        "source_company_id": "eb-8841",
        "branches": {
          "gnk-code": "000"
        },
        "title": "MChJ PromAvtomatika Servis",
        "is_resident": true
      },
      "ktru_code": "72.20.10.000-00001",
      "agenda_action": "inclusion",
      "rating_score": 74.5,
      "quorum_reached": true,
      "votes_for": 19,
      "votes_against": 2,
      "against_justifications": [
        "Недостаточный опыт обслуживания объектов мощностью свыше 50 МВт за последние 12 месяцев.",
        "Замечание по комплектности выездной лаборатории в прошлом квартале."
      ],
      "tie_broken_by_chairman": false,
      "outcome": "included_by_vote",
      "decided_at": "2027-02-08T13:00:05Z",
      "chairman_signature": {
        "role": "commission_chairman",
        "signer_title": "Председатель комиссии",
        "pkcs7_b64": "MIIHcQYJKoZIhvcNAQcCoIIHYj...",
        "signed_at": "2027-02-08T13:04:30Z"
      }
    }
  }
}
```

И следом карточка допуска `ShortListAdmission` (обрати внимание на `admission_id: "portal:sl-2027-00891"` — именно это значение потом уходит в `shortlist_admission_ref` команды `SubmitBidCommand` в [полном пути аукциона](auction-lifecycle.md)!):

```json
{
  "event_id": "evt-portal-sl-2027-00891-v1",
  "kind": "event",
  "type": "short_list.admission_updated",
  "schema_version": "1.0",
  "sender": "special_portal",
  "entity_type": "short_list_admission",
  "entity_id": "portal:sl-2027-00891",
  "state_version": 1,
  "causation_id": "evt-portal-cs-dec-2027-02-001",
  "created_at": "2027-02-08T13:05:10Z",
  "portal_signature": {
    "signer": "special_portal",
    "pkcs7_b64": "MIIHbAYJKoZIhvcNAQcCoIIHX...",
    "signed_at": "2027-02-08T13:05:10Z"
  },
  "payload": {
    "admission": {
      "admission_id": "portal:sl-2027-00891",
      "state_version": 1,
      "participant": {
        "inn": "305112233",
        "source_operator": "ebirja",
        "source_company_id": "eb-8841",
        "branches": {
          "gnk-code": "000"
        },
        "title": "MChJ PromAvtomatika Servis",
        "is_resident": true
      },
      "leading_operator": "ebirja",
      "long_list_id": "ebirja:ll-2027-00042",
      "ktru_code": "72.20.10.000-00001",
      "status": "active",
      "basis": "commission_vote",
      "last_decision_id": "portal:dec-2027-02-001",
      "last_session_id": "portal:cs-2027-02",
      "included_at": "2027-02-08T13:05:10Z",
      "updated_at": "2027-02-08T13:05:10Z",
      "valid_until_review_at": "2027-08-01T00:00:00Z"
    }
  }
}
```

---

## 5. Смена ведущего оператора с передачей полной истории

Если поставщик решил перейти от `ebirja` к `hayotbirja` ([NC-004#N15](../../../concepts/nc-004-long-list.md#N15), [PPT-long-list-record-history](../../requirements/preproject/PPT-long-list-record-history.md), [Q-009](../../questions/Q-009-leading-operator.md)):

1. Поставщик подписывает ЭЦП заявление о выборе нового ведущего оператора на `hayotbirja`.
2. `hayotbirja` отправляет текущему ведущему оператору `ebirja` команду `requestLeadingOperatorTransfer` (`RequestLeadingOperatorTransferCommand`, [schemas/main.tsp](schemas/main.tsp)) с `ParticipantSignature`.
3. `ebirja` проверяет подпись участника, закрывает свою запись в `leading_operator_history`, переключает `leading_operator` на `"hayotbirja"`, формирует снимок полной истории (доступен через `getLongListHistory` с SHA-256) и рассылает всем операторам и на `special_portal` финальное событие от своего имени — `long_list.leading_operator_transferred`.
4. Начиная со следующей версии `state_version`, единственным писателем этой записи `LongListRecord` становится `hayotbirja`, при этом глобальный `long_list_id` и накопленный допуск `ShortListAdmission` участника не теряются.

---

## 6. Чтение и восстановление состояния (`HTTPS GET`)

Если оператор пропустил вебхук или сверяет витрину после сбоя ([ADR-008](../../adr/ADR-008-command-event-read.md); точные URL-пути см. в [schemas/main.tsp](schemas/main.tsp)):
- снимок записи Long list и её полная история читаются у текущего ведущего оператора: `getLongListRecord` и `getLongListHistory`;
- актуальный допуск Short list и решения комиссии читаются на специальном портале: `listShortListAdmissions` (с фильтрами `inn`, `ktru_code`), `getShortListAdmission` и `getCommissionSession`;
- при непонятном исходе команды (таймаут / обрыв / `5xx`) просто повторяй исходный `POST` с тем же заголовком `Idempotency-Key` — вернётся сохранённый `CommandResponse` ([RFC-011](../../proposals/RFC-011-idempotency-header-and-state-version.md)).
