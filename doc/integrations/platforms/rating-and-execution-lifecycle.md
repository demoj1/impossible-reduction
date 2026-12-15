# Полный путь сведений об исполнении договоров и ночной сверки рейтинга (`02:00 / 04:00 / 06:00`)

Статус: draft (сквозное руководство проекта `v0.1` по [RFC-009](../../proposals/RFC-009-contract-execution-and-nightly-rating.md) и [SRC-019](../../../incoming/session/2026-12-14-rating-critique-and-exchange.md)).\
Связанный разбор: [Инженерный и математический разбор дефектов ночной хеш-сверки и методики `K1–K4`](../../research/rating-reconciliation-critique.md).\
Основа: принятые проектом [ADR-006](../../adr/ADR-006-https-webhooks.md) (HTTPS + вебхуки), [ADR-008](../../adr/ADR-008-command-event-read.md) (идемпотентные команды/события и обычное чтение) и компилируемые [TypeSpec-схемы](schemas/README.md). Открытые развилки ([Q-004](../../questions/Q-004-rating.md), [Q-011](../../questions/Q-011-hashing.md), [Q-016](../../questions/Q-016-contract-across-operators.md), [Q-019](../../questions/Q-019-time-and-deadlines.md)) не закрыты и явно параметризованы в полях.

## Сквозная диаграмма взаимодействия

```mermaid
sequenceDiagram
  autonumber
  participant M as Оператор договора (hayotbirja)
  participant E as Оператор поставщика (ebirja)
  participant O as Остальные операторы (uzex, cooperation)
  participant P as Спецпортал (special_portal)

  Note over M,P: ДЕНЬ: фиксация событий договоров в день наступления (NC-011)
  M->>E: receiveExecutionEvent (contract.concluded, PriceMoney в тийинах)
  M->>E: receiveExecutionEvent (contract.completed -> разблокировать задаток победителя!)
  M->>E: receiveExecutionEvent (contract.terminated, fault_party=participant)
  E->>M: submitTerminationExplanation (<= 5 р.д., не согласен)
  M->>P: receiveExecutionEvent (contract.dispute_marked, is_disputed=true -> не входит в K3)

  Note over M,P: НОЧЬ (00:00 - 06:00): независимый расчёт и хеш-сверка рейтинга (NC-005, NC-006)
  par 1. До 02:00 — операторы рассылают явные счётчики за 24 мес.
    M->>P: receiveRatingEvent (rating.daily_metrics_published)
    E->>P: receiveRatingEvent (rating.daily_metrics_published)
    O->>P: (допустим, cooperation опоздал к 02:00)
  end

  par 2. Сразу после 02:00 — Спецпортал фиксирует единый манифест 4 входов дня
    P->>M: receiveRatingEvent (rating.input_manifest_locked: cooperation -> previous_day_fallback)
    P->>E: receiveRatingEvent (rating.input_manifest_locked: cooperation -> previous_day_fallback)
  end

  par 3. До 04:00 — все 4 оператора считают таблицу (participant x ktru_code) и шлют хеш + URL
    M->>P: submitRatingChecksum (table_sha256, result_table_url)
    E->>P: submitRatingChecksum (table_sha256, result_table_url)
  end

  Note over P: 4. До 05:00 — Спецпортал сверяет хеши (4/4 | большинство 3/4 | откат на вчера)
  par 5. К 06:00 — рассылка вердикта сверки и публикация рейтинга с 06:00
    P->>M: receiveRatingEvent (rating.reconciliation_completed)
    P->>E: receiveRatingEvent (rating.reconciliation_completed)
  end
```

---

## 1. Дневной поток: события договоров, разблокировка задатка и спорное расторжение

1. **Заключение и полное исполнение договора ([NC-011#N5](../../../concepts/nc-011-contract-execution.md#N5), [NC-011#N9](../../../concepts/nc-011-contract-execution.md#N9)):** когда договор исполнен, `recording_operator` (`hayotbirja`) рассылает `contract.completed` с `collateral_release_eligible: true`. Для площадки победителя (`ebirja`) это официальный триггер разблокировать его 3 % задатка ([NC-010#N9](../../../concepts/nc-010-fees-collateral.md#N9), [PPT-collateral-release-trigger](../../requirements/preproject/PPT-collateral-release-trigger.md)), а для всех площадок — факт в копилку `K1` и `K2`.
2. **Расторжение и флаг «спорная» ([NC-011#N10](../../../concepts/nc-011-contract-execution.md#N10)–[NC-011#N14](../../../concepts/nc-011-contract-execution.md#N14), [PPT-execution-dispute-flag](../../requirements/preproject/PPT-execution-dispute-flag.md)):** если заказчик указал вину участника (`fault_party: "participant"`), у участника есть 5 рабочих дней на пояснение. Если стороны не пришли к согласию, выпускается новая запись (`replaces_operation_id`) с `is_disputed: true` — и пока суд или Агентство не разрешат спор новой записью `contract.dispute_resolved`, этот договор **не попадает в числитель `K3`**.

### Пример вебхука полного исполнения договора (`receiveExecutionEvent`)

*(Точный HTTP-путь операции см. в [schemas/main.tsp](schemas/main.tsp). Вебхуки передаются без `Idempotency-Key` — дедупликация и порядок по `(entity_id, state_version)`, [RFC-011](../../proposals/RFC-011-idempotency-header-and-state-version.md).)*

```json
{
  "event_id": "evt-hb-cnt-2027-00145-v3",
  "kind": "event",
  "type": "contract.completed",
  "schema_version": "1.0",
  "sender": "hayotbirja",
  "entity_type": "contract_record",
  "entity_id": "hayotbirja:cnt-2027-00145",
  "state_version": 3,
  "created_at": "2028-02-20T14:20:00Z",
  "operator_signature": {
    "signer_operator": "hayotbirja",
    "pkcs7_b64": "MIIHbAYJKoZIhvcNAQcCoIIHX...",
    "signed_at": "2028-02-20T14:20:00Z"
  },
  "payload": {
    "contract_id": "hayotbirja:cnt-2027-00145",
    "completed_at": "2028-02-20T14:15:00Z",
    "completed_on_time": true,
    "collateral_release_eligible": true,
    "contract": {
      "contract_id": "hayotbirja:cnt-2027-00145",
      "state_version": 3,
      "recording_operator": "hayotbirja",
      "auction_id": "hayotbirja:2026-000145",
      "status": "completed",
      "customer": {
        "inn": "200000001",
        "source_operator": "hayotbirja",
        "source_company_id": "10452",
        "branches": {
          "xt-code": "001"
        },
        "title": "AJ Navoiy KMK",
        "is_resident": true
      },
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
      "participant_operator": "ebirja",
      "ktru_code": "72.20.10.000-00001",
      "contract_amount": {
        "currency": "UZS",
        "without_nds": 10500000000,
        "with_nds": 11760000000,
        "nds_amount": 1260000000,
        "nds_rate": 12
      },
      "concluded_at": "2027-02-20T10:00:00Z",
      "due_at": "2028-02-25T23:59:59Z",
      "completed_at": "2028-02-20T14:15:00Z",
      "completed_on_time": true,
      "is_disputed": false,
      "is_historical_24m": false
    }
  }
}
```

---

## 2. Ночь, шаг 1 (до `02:00`): публикация раздельных сводных счётчиков оператора

Чтобы не наступить на коллизию имён `JSH`/`BSH` (доказана в [разборе дефектов, п. 3](../../research/rating-reconciliation-critique.md)), в пакете `rating.daily_metrics_published` передаются явные семантические счётчики отдельно по участнику в целом (`overall_counters`) и отдельно по каждому коду КТРУ (`code_counters`):

```json
{
  "event_id": "evt-hb-metrics-2027-02-09",
  "kind": "event",
  "type": "rating.daily_metrics_published",
  "schema_version": "1.0",
  "sender": "hayotbirja",
  "entity_type": "rating_daily_metrics",
  "entity_id": "2027-02-09:hayotbirja",
  "state_version": 1,
  "created_at": "2027-02-08T20:45:00Z",
  "operator_signature": {
    "signer_operator": "hayotbirja",
    "pkcs7_b64": "MIIHbAYJKoZIhvcNAQcCoIIHX...",
    "signed_at": "2027-02-08T20:45:00Z"
  },
  "payload": {
    "package": {
      "rating_day": "2027-02-09",
      "source_operator": "hayotbirja",
      "window_24m_from": "2025-02-09T00:00:00+05:00",
      "window_24m_cutoff_at": "2027-02-09T00:00:00+05:00",
      "package_sha256": "4b227777d4dd1fc61c6f884f48641d02b4d121d3fd328cb08b5531fcacdabf8a",
      "participants": [
        {
          "participant": {
            "inn": "305112233",
            "source_operator": "hayotbirja",
            "source_company_id": "hb-91204",
            "branches": {},
            "title": "MChJ PromAvtomatika Servis",
            "is_resident": true
          },
          "overall_counters": {
            "expired_completed_contracts_count": 6,
            "completed_on_time_contracts_count": 5,
            "concluded_contracts_count": 12,
            "terminated_participant_fault_count": 0,
            "excluded_disputed_terminations_count": 1,
            "auction_wins_count": 12,
            "contract_refusals_count": 0
          },
          "code_counters": [
            {
              "ktru_code": "72.20.10.000-00001",
              "expired_contracts_count": 5,
              "completed_contracts_count": 4,
              "completed_on_time_contracts_count": 4,
              "concluded_contracts_count": 8,
              "terminated_participant_fault_count": 0,
              "auction_wins_count": 8,
              "contract_refusals_count": 0
            }
          ]
        }
      ]
    }
  }
}
```

---

## 3. Ночь, шаг 2 (сразу после `02:00`): замок входного среза дня от Спецпортала

Чтобы из-за сетевых миллисекунд около `02:00:00` две площадки не взяли свежий пакет `cooperation`, а две — вчерашний ([PPT-reconciliation-common-input](../../requirements/preproject/PPT-reconciliation-common-input.md)), `special_portal` публикует единый манифест `rating.input_manifest_locked`:

```json
{
  "event_id": "evt-portal-manifest-2027-02-09",
  "kind": "event",
  "type": "rating.input_manifest_locked",
  "schema_version": "1.0",
  "sender": "special_portal",
  "entity_type": "rating_day",
  "entity_id": "2027-02-09",
  "state_version": 1,
  "created_at": "2027-02-08T21:01:00Z",
  "portal_signature": {
    "signer": "special_portal",
    "pkcs7_b64": "MIIHbAYJKoZIhvcNAQcCoIIHX...",
    "signed_at": "2027-02-08T21:01:00Z"
  },
  "payload": {
    "manifest": {
      "rating_day": "2027-02-09",
      "cutoff_at": "2027-02-08T21:00:00Z",
      "locked_at": "2027-02-08T21:01:00Z",
      "inputs": [
        {
          "operator": "uzex",
          "source_kind": "fresh_today",
          "selected_rating_day": "2027-02-09",
          "metrics_operation_id": "evt-uzex-metrics-2027-02-09",
          "package_sha256": "1111111111111111111111111111111111111111111111111111111111111111",
          "is_late": false,
          "monthly_late_count": 0
        },
        {
          "operator": "ebirja",
          "source_kind": "fresh_today",
          "selected_rating_day": "2027-02-09",
          "metrics_operation_id": "evt-ebirja-metrics-2027-02-09",
          "package_sha256": "2222222222222222222222222222222222222222222222222222222222222222",
          "is_late": false,
          "monthly_late_count": 0
        },
        {
          "operator": "hayotbirja",
          "source_kind": "fresh_today",
          "selected_rating_day": "2027-02-09",
          "metrics_operation_id": "evt-hb-metrics-2027-02-09",
          "package_sha256": "4b227777d4dd1fc61c6f884f48641d02b4d121d3fd328cb08b5531fcacdabf8a",
          "is_late": false,
          "monthly_late_count": 0
        },
        {
          "operator": "cooperation",
          "source_kind": "previous_day_fallback",
          "selected_rating_day": "2027-02-08",
          "metrics_operation_id": "evt-coop-metrics-2027-02-08",
          "package_sha256": "3333333333333333333333333333333333333333333333333333333333333333",
          "is_late": true,
          "monthly_late_count": 1
        }
      ]
    }
  }
}
```

---

## 4. Ночь, шаг 3 (до `04:00`): отправка контрольной суммы и ссылки на таблицу

Каждый оператор считает по 4 пакетам манифеста каноническую таблицу строк `(inn, branch_key, ktru_code)`, вычисляет `table_sha256` строго по [спецификации канонического хеша `canonical-rating-v1`](rating-hash-spec.md) и отправляет на `special_portal` команду `submitRatingChecksum` (`SubmitRatingChecksumCommand` для `ratingDay = 2027-02-09`, HTTP-путь см. в [schemas/main.tsp](schemas/main.tsp)):

Заголовок HTTP: `Idempotency-Key: cmd-hb-checksum-2027-02-09`

```json
{
  "kind": "command",
  "type": "rating.submit_checksum",
  "schema_version": "1.0",
  "sender": "hayotbirja",
  "entity_type": "rating_day",
  "entity_id": "2027-02-09",
  "created_at": "2027-02-08T22:30:00Z",
  "causation_id": "evt-portal-manifest-2027-02-09",
  "operator_signature": {
    "signer_operator": "hayotbirja",
    "pkcs7_b64": "MIIHbAYJKoZIhvcNAQcCoIIHX...",
    "signed_at": "2027-02-08T22:30:00Z"
  },
  "payload": {
    "rating_day": "2027-02-09",
    "manifest_operation_id": "evt-portal-manifest-2027-02-09",
    "calculation_rules_version": "draft-v1",
    "row_count": 418,
    "table_sha256": "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08",
    "result_table_url": "https://api.hayotbirja.uz/v1/rating/days/2027-02-09/table",
    "calculated_at": "2027-02-08T22:29:50Z"
  }
}
```

---

## 5. Ночь, шаг 4 (`05:00` → публикация с `06:00`): вердикт сверки от Спецпортала

До `05:00` `special_portal` сверяет присланные `table_sha256`, скачивает и проверяет по хешу таблицу победившего большинства/единогласия и рассылает всем операторам `rating.reconciliation_completed` для публикации с `06:00` ([NC-006#N5](../../../concepts/nc-006-rating-reconciliation.md#N5)–[NC-006#N9](../../../concepts/nc-006-rating-reconciliation.md#N9), [PPT-reconciliation-outcome-known](../../requirements/preproject/PPT-reconciliation-outcome-known.md)):

```json
{
  "event_id": "evt-portal-reconcile-2027-02-09",
  "kind": "event",
  "type": "rating.reconciliation_completed",
  "schema_version": "1.0",
  "sender": "special_portal",
  "entity_type": "rating_day",
  "entity_id": "2027-02-09",
  "state_version": 2,
  "created_at": "2027-02-08T23:45:00Z",
  "portal_signature": {
    "signer": "special_portal",
    "pkcs7_b64": "MIIHbAYJKoZIhvcNAQcCoIIHX...",
    "signed_at": "2027-02-08T23:45:00Z"
  },
  "payload": {
    "report": {
      "rating_day": "2027-02-09",
      "outcome": "provisional_majority",
      "effective_rating_day": "2027-02-09",
      "effective_table_sha256": "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08",
      "effective_table_url": "https://api.special-portal.uz/v1/rating/days/2027-02-09/table",
      "matching_operators": ["uzex", "ebirja", "hayotbirja"],
      "mismatching_operators": ["cooperation"],
      "missing_checksum_operators": [],
      "remediation_due_at": "2027-02-10T13:00:00Z",
      "reconciled_at": "2027-02-08T23:45:00Z",
      "publish_at": "2027-02-09T01:00:00Z"
    }
  }
}
```

Именно подтверждённые строки этой таблицы (`total_score` и `rating_band` по `участник × ktru_code`) в 1-й рабочий день следующего месяца попадают во входное поле `rating_score` сессии комиссии `commission.session_opened` из [полного пути предотбора](prequalification-lifecycle.md)!
