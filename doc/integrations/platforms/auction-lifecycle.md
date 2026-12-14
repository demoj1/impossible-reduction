# Полный путь «специального аукциона»: от создания до закрытия

Статус: draft (сквозное руководство проекта `v0.1` по [RFC-007](../../proposals/RFC-007-special-auction-state-commands-events.md) и [SRC-017](../../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md)).\
Основа: принятые проектом [ADR-006](../../adr/ADR-006-https-webhooks.md) (HTTPS + вебхуки), [ADR-007](../../adr/ADR-007-auction-master.md) (мастер на площадке создания), [ADR-008](../../adr/ADR-008-command-event-read.md) (идемпотентные команды/события и обычное чтение) и компилируемые [TypeSpec-схемы](schemas/README.md).

В примере ниже для наглядности ролей:
- **`hayotbirja`** — площадка, которую выбрал заказчик (**Мастер** этого аукциона);
- **`ebirja`**, **`uzex`**, **`cooperation`** — остальные операторы (принимают объявление и проводят своих участников);
- **Спецпортал** — специальный информационный портал из проекта ПКМ (получает копии записей обмена и ведёт оригинал Short list).

В другом аукционе роли симметрично меняются ([ADR-001](../../adr/ADR-001-central-portal.md), [ADR-007](../../adr/ADR-007-auction-master.md)). Все денежные суммы передаются строго в целых **тийинах** (`int64`, `1 UZS = 100 тийинов`) через `Money` и `PriceMoney` ([schemas/common.tsp](schemas/common.tsp)).

## Сквозная диаграмма взаимодействия

```mermaid
sequenceDiagram
  autonumber
  actor C as Заказчик
  participant M as Мастер (hayotbirja)
  participant P as Площадка участника (ebirja)
  participant O as Остальные операторы + Спецпортал
  actor S as Поставщик (на ebirja)

  C->>M: CreateAuctionDraft -> Комплаенс -> SubmitToModeration (ЭЦП + блок 3% и 0.5% в РКП M)
  M->>M: Модерация (<= 1 р.д.) -> AnnounceAuction (status=announced, state_version=1)
  par Вебхуки публикации (HTTPS POST + Idempotency-Key)
    M->>P: POST /v1/webhooks/auction-events (auction.announced)
    M->>O: POST /v1/webhooks/auction-events (auction.announced)
  end
  Note over M,O: Предторговая экспозиция >= 2 р.д. (status = announced)
  S->>P: Заявка на участие -> проверка Short list + блок 3% и 0.5% в РКП P
  P->>M: POST /v1/auctions/{id}/commands/collateral (Idempotency-Key)
  M-->>P: 200 OK OperationRecord (covered_min_bid_price)
  M->>M: Наступил bidding_starts_at -> StartBidding (status=bidding, state_version=3)
  M->>P: POST /v1/webhooks/auction-events (auction.bidding_started)
  S->>P: Ввод цены PriceMoney + ЭЦП
  P->>M: POST /v1/auctions/{id}/commands/bids (Idempotency-Key, SubmitBidCommand)
  M->>M: Очередь аукциона: проверки -> sequence_no, state_version=4 (+переторжка)
  M-->>P: 200 OK OperationRecord<SubmitBidResult> (accepted=true)
  par Вебхук новой цены (участник обезличен)
    M->>P: POST /v1/webhooks/auction-events (auction.bid_accepted)
    M->>O: POST /v1/webhooks/auction-events (auction.bid_accepted)
  end
  M->>M: Наступил effective_ends_at -> closing -> проверка >= 2 участников
  alt >= 2 уникальных участников со ставками
    M->>M: Победитель = мин. цена (при равенстве — первый у M) -> status=completed
    M->>P: POST /v1/webhooks/auction-events (auction.completed, раскрыты участники)
    Note over P: Победителю — держать задаток до конца договора; остальным — разблокировать
  else 0 или 1 участник
    M->>M: status=failed
    M->>P: POST /v1/webhooks/auction-events (auction.failed)
    Note over P: Разблокировать задатки всем участникам
  end
```

---

## 1. Как создать аукцион (путь на Мастере до публикации)

Создание до выхода в общий обмен происходит **внутри площадки, выбранной заказчиком** (`MasterAuctionDraft` в [auction.tsp](schemas/auction.tsp), команды `MasterLifecycleCommandType` в [commands.tsp](schemas/commands.tsp)). Остальные площадки черновики не видят (если иное не выберут в [Q-014](../../questions/Q-014-announcement-states.md)).

### Шаги на стороне Мастера

1. **Черновик (`-> draft`, `CreateAuctionDraftMasterCommand`):**
   - Заказчик проверяется по перечню 21 предприятия ([NC-001#N6](../../../concepts/nc-001-scope.md#N6), маппинг ИНН/филиалов — [Q-010](../../questions/Q-010-company-matching.md), [Q-015](../../questions/Q-015-participation-checks.md)).
   - Заполняются позиции работ/услуг (`work` / `service`, коды `ktru_code` — [Q-008](../../questions/Q-008-allowed-ktru-codes.md)), стартовые цены `PriceMoney` в тийинах, срок и место выполнения, файлы ТЗ и файл проекта договора (`DocumentRef` с `sha256`), первый и последний день торгов ([NC-008#N5](../../../concepts/nc-008-announcement.md#N5)).
   - Система считает `AuctionFinancialTerms`: стартовую сумму `start_price: PriceMoney`, норматив сбора `0.5 %` ([NC-010#N1](../../../concepts/nc-010-fees-collateral.md#N1)), задатка `3.0 %` ([NC-010#N5](../../../concepts/nc-010-fees-collateral.md#N5)) и порог антидемпинга `anti_dumping_trigger_price` (`80 %` от стартовой цены, [NC-010#N7](../../../concepts/nc-010-fees-collateral.md#N7)).
2. **Предварительный комплаенс заказчика (`draft -> compliance_review`, `SubmitToComplianceMasterCommand` → `DecideComplianceMasterCommand`):**
   - Комплаенс-служба заказчика проверяет объявление ([NC-008#N1](../../../concepts/nc-008-announcement.md#N1)): при отказе возвращает в `draft` с замечаниями, при одобрении ставит `compliance_approved = true`.
3. **Отправка на окончательную модерацию оператору (`-> operator_moderation`, `SubmitToOperatorModerationMasterCommand`):**
   - В РКП Мастера блокируются **задаток 3 % и сбор 0,5 % заказчика** (`customer_collateral_lock_ref`, [NC-010#N5](../../../concepts/nc-010-fees-collateral.md#N5)).
   - Заказчик подписывает объявление ЭЦП (`ParticipantSignature`), заявка поступает модератору Мастера ([NC-008#N2](../../../concepts/nc-008-announcement.md#N2)).
4. **Модерация Мастера в течение 1 рабочего дня ([NC-008#N3](../../../concepts/nc-008-announcement.md#N3)):**
   - **Отказ (`RejectModerationMasterCommand` → `moderation_rejected`):** возврат заказчику с причинами ([NC-008#N4](../../../concepts/nc-008-announcement.md#N4)), средства заказчика в РКП разблокируются; после правки заказчик отправляет повторно.
   - **Одобрение и публикация (`AnnounceAuctionMasterCommand` → `announced`):**
     1. Проверяется, что до `bidding_starts_at` остаётся **не менее 2 рабочих дней** экспозиции ([NC-008#N6](../../../concepts/nc-008-announcement.md#N6); коллизия с 5 р.д. Закона — [Q-005](../../questions/Q-005-sources.md), точные часы — [Q-019](../../questions/Q-019-time-and-deadlines.md)).
     2. Присваивается глобальный `auction_id` (проектный вид `"hayotbirja:2026-000145"`, шаблон — [Q-007](../../questions/Q-007-auction-id.md)), создаётся `SpecialAuction` со `status = "announced"` и `state_version = 1`, подписывается ЭЦП оператора-мастера (`OperatorSignature`, [PPT-exchange-creator-signature](../../requirements/preproject/PPT-exchange-creator-signature.md)).
     3. В одной транзакции со стейтом Мастер кладёт в `outbox` событие **`AuctionAnnouncedEvent`** для всех остальных операторов и Спецпортала ([NC-008#N7](../../../concepts/nc-008-announcement.md#N7)).

### Пример исходящего вебхука создания (`POST /v1/webhooks/auction-events`)

Заголовок HTTP: `Idempotency-Key: evt-hb-ann-2026-000145-v1`

```json
{
  "idempotency_key": "evt-hb-ann-2026-000145-v1",
  "kind": "event",
  "type": "auction.announced",
  "schema_version": "1.0",
  "sender": "hayotbirja",
  "entity_type": "special_auction",
  "entity_id": "hayotbirja:2026-000145",
  "state_version": 1,
  "created_at": "2027-02-10T06:00:00Z",
  "operator_signature": {
    "signer_operator": "hayotbirja",
    "pkcs7_b64": "MIIHbAYJKoZIhvcNAQcCoIIHX...",
    "signed_at": "2027-02-10T06:00:00Z"
  },
  "payload": {
    "auction": {
      "auction_id": "hayotbirja:2026-000145",
      "master_operator": "hayotbirja",
      "state_version": 1,
      "status": "announced",
      "customer": {
        "inn": "200000001",
        "source_operator": "hayotbirja",
        "source_company_id": "10452",
        "branches": { "xt-code": "001" },
        "title": "AJ Navoiy KMK",
        "is_resident": true
      },
      "title": "Техническое обслуживание АСУ ТП карьера",
      "ktru_codes": ["72.20.10.000-00001"],
      "items": [
        {
          "item_id": 1,
          "work_service_kind": "service",
          "ktru_code": "72.20.10.000-00001",
          "title": "Обслуживание АСУ ТП",
          "specification": "Регламентное ТО по приложению №1",
          "unit_code": "service_month",
          "quantity": 12,
          "unit_start_price": {
            "currency": "UZS",
            "without_nds": 1000000000,
            "with_nds": 1120000000,
            "nds_amount": 120000000,
            "nds_rate": 12
          },
          "line_start_total": {
            "currency": "UZS",
            "without_nds": 12000000000,
            "with_nds": 13440000000,
            "nds_amount": 1440000000,
            "nds_rate": 12
          },
          "execution_place": "Навоийская область, г. Зарафшан",
          "execution_term": "12 месяцев с даты заключения договора"
        }
      ],
      "execution_place": "Навоийская область, г. Зарафшан",
      "execution_term": "12 месяцев с даты заключения договора",
      "tech_task_documents": [
        {
          "document_id": "doc-tz-01",
          "filename": "tech_task.pdf",
          "content_type": "application/pdf",
          "size_bytes": 482910,
          "sha256": "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
          "download_url": "https://api.hayotbirja.uz/v1/documents/doc-tz-01"
        }
      ],
      "draft_contract_document": {
        "document_id": "doc-contract-01",
        "filename": "draft_contract.pdf",
        "content_type": "application/pdf",
        "size_bytes": 315200,
        "sha256": "8f434346648f6b96df89dda901c5176b10a6d83961dd3c1ac88b59b2dc327aa4",
        "download_url": "https://api.hayotbirja.uz/v1/documents/doc-contract-01"
      },
      "financial_terms": {
        "currency": "UZS",
        "start_price": {
          "currency": "UZS",
          "without_nds": 12000000000,
          "with_nds": 13440000000,
          "nds_amount": 1440000000,
          "nds_rate": 12
        },
        "operator_fee_percent": 0.5,
        "base_collateral_percent": 3.0,
        "anti_dumping_discount_percent": 20.0,
        "anti_dumping_trigger_price": {
          "amount": 10752000000,
          "currency": "UZS"
        }
      },
      "schedule": {
        "announced_at": "2027-02-10T06:00:00Z",
        "bidding_period_start_date": "2027-02-15",
        "bidding_period_end_date": "2027-02-16",
        "bidding_starts_at": "2027-02-15T04:00:00Z",
        "scheduled_ends_at": "2027-02-16T13:00:00Z",
        "effective_ends_at": "2027-02-16T13:00:00Z"
      },
      "unique_bidders_count": 0,
      "accepted_bids_count": 0,
      "master_signature": {
        "signer_operator": "hayotbirja",
        "pkcs7_b64": "MIIHbAYJKoZIhvcNAQcCoIIHX...",
        "signed_at": "2027-02-10T06:00:00Z"
      },
      "updated_at": "2027-02-10T06:00:00Z"
    }
  }
}
```
*(В примере: `120_000_000.00 UZS` без НДС = `12_000_000_000` тийинов; с НДС 12 % = `13_440_000_000` тийинов).*

---

## 2. Как получить созданный аукцион (на другой платформе)

Другая площадка (например `ebirja`) получает и поддерживает карточку чужого аукциона двумя способами ([ADR-006](../../adr/ADR-006-https-webhooks.md), [ADR-008](../../adr/ADR-008-command-event-read.md)):

### А. Основной поток — входящий вебхук (`POST /v1/webhooks/auction-events`)

1. Проверить заголовок `Idempotency-Key` и поле `idempotency_key` в своей таблице входящих операций:
   - ключ уже обработан с тем же содержимым → вернуть `200 OK` (`WebhookAck { status: "duplicate_ignored" }`), повторно ничего не менять;
   - тот же ключ пришёл с другим телом → вернуть `409 Conflict` (`CommandError`).
2. Проверить `operator_signature` (`pkcs7_b64` отправителя) и убедиться, что `sender == payload.auction.master_operator` (другая площадка не может объявить себя мастером чужого `auction_id` — [ADR-007](../../adr/ADR-007-auction-master.md)).
3. Сохранить у себя индекс/проекцию `SpecialAuction` (`auction_id`, `master_operator = "hayotbirja"`, `state_version = 1`, `status = "announced"`), опубликовать объявление в своей витрине ([NC-008#N8](../../../concepts/nc-008-announcement.md#N8), [PPT-announcement-full-content](../../requirements/preproject/PPT-announcement-full-content.md)) и вернуть `200 OK` (`WebhookAck { status: "accepted" }`).
4. Получив `200 OK`, Мастер помечает доставку для `ebirja` завершённой. Если `ebirja` была недоступна или вернула `5xx`/`429`, воркер `outbox` Мастера продолжает ретраить `POST` с **тем же `Idempotency-Key`**, не блокируя доставку в `uzex` и `cooperation`.

### Б. Обычное чтение и восстановление после сбоя (`HTTPS GET`)

Чтение не создаёт долговечных операций и не требует `Idempotency-Key` ([ADR-008](../../adr/ADR-008-command-event-read.md)):
- `GET https://<master>/v1/auctions?status=announced&limit=50&offset=0` — постраничный каталог объявленных торгов Мастера;
- `GET https://<master>/v1/auctions/{auctionId}` — полный актуальный снимок `SpecialAuction` с текущим `state_version`;
- `GET https://<master>/v1/auctions/{auctionId}/bids` — актуальная лента принятых ставок.

**Защита от отката (`state_version`):** если у площадки локально уже сохранён снимок со `state_version = 7`, а по сети запоздал старый вебхук со `state_version <= 7`, площадка подтверждает вебхук `200 OK` (чтобы Мастер снял его с ретраев), но локальное состояние **не перезаписывает**. Если пришёл вебхук со `state_version > local + 1` (дырка), площадка перечитывает `GET /v1/auctions/{auctionId}`.

---

## 3. Как подать ставку (путь от поставщика через свою площадку)

### Шаг 3.1. Проверка допуска и блокировка обеспечения (`announced` или `bidding`)

Чтобы не устраивать распределённую транзакцию между Мастером и чужим РКП в момент клика по ставке, блокировка средств выполняется на стороне оператора участника (`ebirja`) заранее:

1. `ebirja` проверяет по локальной проекции Short list, что её участник — резидент и имеет **действующий допуск Short list** по коду закупки (`shortlist_admission_ref`, [PPT-short-list-admission-check](../../requirements/preproject/PPT-short-list-admission-check.md), [Q-013](../../questions/Q-013-shortlist-code-participation.md)).
2. В РКП `ebirja` блокируются:
   - комиссионный сбор **0,5 %** от стартовой цены (`67_200_000` тийинов в примере выше, [NC-010#N1](../../../concepts/nc-010-fees-collateral.md#N1), [NC-010#N6](../../../concepts/nc-010-fees-collateral.md#N6));
   - базовый задаток **3 %** от стартовой цены (`403_200_000` тийинов, [NC-010#N6](../../../concepts/nc-010-fees-collateral.md#N6)) — он покрывает ставки вплоть до порога `-20 %` (`covered_min_bid_price = 10_752_000_000` тийинов);
   - если участник собирается снижать цену на **20 % и более** ниже стартовой — дополнительно блокируется `locked_additional_collateral_amount` по правилу ПКМ-276 п. 54 (разница цен с потолком 100 / 1 000 БРВ, [NC-010#N7](../../../concepts/nc-010-fees-collateral.md#N7), [NC-010#N11](../../../concepts/nc-010-fees-collateral.md#N11)), уменьшая `covered_min_bid_price`.
3. `ebirja` отправляет Мастеру `POST /v1/auctions/{auctionId}/commands/collateral` (`Idempotency-Key` + `ReportCollateralStatusCommand`, [NC-010#N10](../../../concepts/nc-010-fees-collateral.md#N10), [Q-002](../../questions/Q-002-collateral.md)). Мастер фиксирует `collateral_lock_ref` и рассылает `AuctionCollateralStatusReportedEvent`.

### Шаг 3.2. Отправка ставки (`только в статусе bidding`)

1. Когда аукцион перешёл в `bidding`, участник на `ebirja` вводит свою цену `bid_amount: PriceMoney` (например, неплательщик НДС ставит `11_500_000_000` тийинов с `nds_amount: null, nds_rate: null`, а плательщик 12 % — свои `without_nds`, `nds_amount`, `with_nds`) и подписывает ЭЦП (`ParticipantSignature`).
2. `ebirja` сохраняет команду с новым постоянным `Idempotency-Key` в свой `outbox`, подписывает `OperatorSignature` и синхронно вызывает Мастера: `POST /v1/auctions/hayotbirja:2026-000145/commands/bids`.
3. **Участники самого Мастера (`hayotbirja`)** подают ставки в **ту же самую внутреннюю очередь процесса аукциона** по тем же правилам проверки и регистрации времени ([PPT-exchange-no-home-advantage](../../requirements/preproject/PPT-exchange-no-home-advantage.md)).
4. **Потеря ответа / таймаут:** если HTTP-соединение оборвалось, `ebirja` **не создаёт новый ключ**, а повторяет `POST .../commands/bids` с **тем же `Idempotency-Key`** (или читает `GET /v1/operations/{idempotencyKey}`). Повтор вернёт сохранённый `OperationRecord<SubmitBidResult>` без создания дубля ставки ([ADR-008](../../adr/ADR-008-command-event-read.md)).

### Пример команды подачи ставки (`POST /v1/auctions/{auctionId}/commands/bids`)

Заголовок HTTP: `Idempotency-Key: cmd-ebirja-bid-77a19c04`

```json
{
  "idempotency_key": "cmd-ebirja-bid-77a19c04",
  "kind": "command",
  "type": "auction.submit_bid",
  "schema_version": "1.0",
  "sender": "ebirja",
  "entity_type": "special_auction",
  "entity_id": "hayotbirja:2026-000145",
  "created_at": "2027-02-15T05:12:03Z",
  "operator_signature": {
    "signer_operator": "ebirja",
    "pkcs7_b64": "MIIHYwYJKoZIhvcNAQcCoIIHVD...",
    "signed_at": "2027-02-15T05:12:03Z"
  },
  "payload": {
    "auction_id": "hayotbirja:2026-000145",
    "participant": {
      "inn": "305112233",
      "source_operator": "ebirja",
      "source_company_id": "eb-8891",
      "branches": {},
      "title": "MChJ TehnoServis Navoi",
      "is_resident": true
    },
    "participant_operator": "ebirja",
    "shortlist_admission_ref": "sl-2027-305112233-72.20.10",
    "collateral_lock_ref": "lock-ebirja-2026-000145-8891",
    "bid_amount": {
      "currency": "UZS",
      "without_nds": 11000000000,
      "with_nds": 12320000000,
      "nds_amount": 1320000000,
      "nds_rate": 12
    },
    "expected_current_lowest_price": {
      "currency": "UZS",
      "without_nds": 11500000000,
      "with_nds": 11500000000,
      "nds_amount": null,
      "nds_rate": null
    },
    "submitted_at_operator": "2027-02-15T05:12:02Z",
    "participant_signature": {
      "signer_inn": "305112233",
      "signer_pinfl": "31205851230012",
      "pkcs7_b64": "MIIHcwYJKoZIhvcNAQcCoIIHZD...",
      "signed_at": "2027-02-15T05:12:02Z"
    }
  }
}
```

---

## 4. Как получать ставки от других платформ

У этого вопроса **две стороны**: как Мастер обрабатывает входящие команды ставок от соседей, и как остальные площадки получают поток принятых ставок от Мастера.

### 4.1. Сторона Мастера: приём `POST /v1/auctions/{auctionId}/commands/bids`

На стороне Мастера каждый активный аукцион обрабатывает команды **строго последовательно** (один сериализованный процесс/актор на `auction_id`, чтобы не было двух ставок на одном месте — [PPT-bidding-single-order](../../requirements/preproject/PPT-bidding-single-order.md)):

1. **Дедупликация по `Idempotency-Key`:** если ключ уже записан — вернуть сохранённый `OperationRecord<SubmitBidResult>` (`200 OK`); если тело отличается — `409 Conflict`.
2. **Проверка подписей:** валидировать `operator_signature` (`sender`) и `participant_signature` участника (`invalid_operator_signature` / `invalid_participant_signature`).
3. **Проверка окна и статуса:** `status == "bidding"` и `now_master < effective_ends_at` (иначе `auction_not_in_bidding` или `bidding_window_expired`).
4. **Проверка допуска Short list:** участник имеет активный допуск по коду закупки (`bidder_not_in_shortlist`, [PPT-short-list-admission-check](../../requirements/preproject/PPT-short-list-admission-check.md)).
5. **Проверка цены:**
   - цена ниже прежней цены этого участника ([NC-009#N4](../../../concepts/nc-009-bidding.md#N4)) и ниже `current_lowest_price` ([NC-009#N5](../../../concepts/nc-009-bidding.md#N5); база сравнения `without_nds` vs `with_nds`, шаг и случай равных цен — [Q-001](../../questions/Q-001-bid-authority.md)) → иначе `price_not_lower_than_current` / `step_violation`;
   - если передан `expected_current_lowest_price` и цена уже ушла ниже — `stale_expected_price`.
6. **Проверка задатка:** активный `collateral_lock_ref` участника покрывает предложенную цену (`insufficient_collateral` либо `insufficient_additional_collateral` при снижении `>= 20 %`, [NC-010#N7](../../../concepts/nc-010-fees-collateral.md#N7), [NC-010#N12](../../../concepts/nc-010-fees-collateral.md#N12)).
7. **Развилка результата:**
   - **Бизнес-отказ:** сохранить в `OperationRecord` результат `{ accepted: false, rejection_code, rejection_message }`, вернуть вызвавшему оператору; **остальным площадкам отказ НЕ рассылается**.
   - **Ставка принята:** в одной транзакции:
     - присвоить `sequence_no = accepted_bids_count + 1` и `accepted_at_master = now_master` ([NC-009#N7](../../../concepts/nc-009-bidding.md#N7));
     - обновить `current_lowest_price`, `leading_bid` и пересчитать `unique_bidders_count` по уникальным участникам ([PPT-bidding-participant-identity](../../requirements/preproject/PPT-bidding-participant-identity.md));
     - сгенерировать для связки `(auction_id, participant)` стабильный обезличенный `participation_token` (например HMAC), **скрыв `disclosed_participant`** до завершения торгов ([NC-009#N14](../../../concepts/nc-009-bidding.md#N14));
     - при срабатывании переторжки сдвинуть `effective_ends_at` и записать в `outbox` `AuctionBiddingExtendedEvent`;
     - увеличить `state_version` на `+1`, записать в `outbox` **`AuctionBidAcceptedEvent`** (с `causation_id = command.idempotency_key`) для всех операторов и Спецпортала и вернуть отправителю `200 OK` `OperationRecord<SubmitBidResult>`.

### 4.2. Сторона остальных платформ: приём вебхука `auction.bid_accepted`

1. Площадка принимает `POST /v1/webhooks/auction-events` с `AuctionBidAcceptedEvent` (`Idempotency-Key`).
2. Проверяет `Idempotency-Key`, подпись Мастера и `state_version`:
   - если `state_version == local.state_version + 1` — обновляет у себя `current_lowest_price`, `effective_ends_at`, `unique_bidders_count`, добавляет ставку в локальную ленту и мгновенно обновляет экран торгов своим пользователям ([PPT-bidding-current-price-shared](../../requirements/preproject/PPT-bidding-current-price-shared.md));
   - если `state_version > local.state_version + 1` — запрашивает у Мастера `GET /v1/auctions/{auctionId}` и `GET /v1/auctions/{auctionId}/bids`.
3. Входящий `AuctionBidAcceptedEvent` **не содержит ИНН и названия чужого участника** — только `participant_operator`, `participation_token`, `sequence_no`, `bid_amount` и `accepted_at_master`. Своему участнику его оператор подсвечивает «Ваше предложение» по совпадению со своей отправленной командой.

---

## 5. Как двигать аукцион по статусам (все переходы и события)

После выхода в `announced` статусную машину двигает **только Мастер**; остальные платформы синхронизируют статус по вебхукам Мастера (и снимку `GET`):

| Из статуса | Триггер / Команда на Мастере | Новый статус | Вебхук всем операторам и Спецпорталу | Что делают остальные платформы |
|---|---|---|---|---|
| `(operator_moderation)` | Модератор одобрил (`AnnounceAuctionMasterCommand`) | `announced` | `auction.announced` (`state_version = 1`) | Публикуют карточку в каталоге; открывают своим участникам предблокировку задатка |
| `announced` | Исправление объявления новой записью (`UpdateAnnouncementMasterCommand`, [Q-014](../../questions/Q-014-announcement-states.md)) | `announced` | `auction.announcement_updated` (`replaces_operation_id`) | Сохраняют новую версию объявления с историей исправления ([PPT-exchange-correction-link](../../requirements/preproject/PPT-exchange-correction-link.md)) |
| `announced`, `bidding` | Команда `ReportCollateralStatusCommand` от оператора участника | *(не меняется)* | `auction.collateral_status_updated` | Мастер учитывает лимит покрытия `covered_min_bid_price` участника |
| `announced` | Таймер `bidding_starts_at` (`StartBiddingMasterCommand`) | `bidding` | `auction.bidding_started` | Открывают кнопку подачи ставки своим допущенным участникам |
| `bidding` | Принята ставка (`SubmitBidCommand`) | `bidding` | `auction.bid_accepted` (+ `auction.bidding_extended` при переторжке) | Обновляют текущую цену, ленту ставок и таймер `effective_ends_at` |
| `bidding` | Конец рабочего окна / предписание о заморозке (`PauseAuctionMasterCommand`, [Q-001](../../questions/Q-001-bid-authority.md), [Q-019](../../questions/Q-019-time-and-deadlines.md)) | `paused` | `auction.paused` (`remaining_seconds`) | Блокируют подачу ставок, останавливают обратный отсчёт таймера на экране |
| `paused` | Начало рабочего окна / снятие заморозки (`ResumeAuctionMasterCommand`) | `bidding` | `auction.resumed` (`new_effective_ends_at`) | Возобновляют таймер и приём ставок |
| `announced`, `bidding`, `paused` | Отмена заказчиком с ЭЦП или предписанием (`CancelAuctionMasterCommand`, [Q-014](../../questions/Q-014-announcement-states.md)) | `cancelled` | `auction.cancelled` | Закрывают карточку как отменённую и **разблокируют задатки** всех своих участников |
| `bidding` | Таймер `effective_ends_at` (`CloseBiddingMasterCommand`) | `closing` → `completed` / `failed` | `auction.closing_started`, затем `auction.completed` или `auction.failed` | Фиксируют итог, раскрывают победителя и обрабатывают задатки в своих РКП (см. раздел 6) |

---

## 6. Как аукцион закроется (подведение итогов, задатки в РКП и договор)

Когда у Мастера наступает `effective_ends_at`:

1. **Барьер закрытия (`bidding -> closing`):**
   - Процесс аукциона на Мастере переходит в `closing` (`CloseBiddingMasterCommand`), перестаёт принимать новые `SubmitBidCommand` и рассылает `AuctionClosingStartedEvent`.
2. **Проверка порога 2 участников ([NC-009#N2](../../../concepts/nc-009-bidding.md#N2)):**
   Мастер проверяет `unique_bidders_count` (число разных организаций/филиалов с принятыми ставками; две ставки одного участника считаются за `1` — [PPT-bidding-participant-identity](../../requirements/preproject/PPT-bidding-participant-identity.md)).

### Ветка А. `unique_bidders_count >= 2` → Аукцион состоялся (`closing -> completed`)

1. **Определение победителя:**
   - Ранг `1` (`winner`) — участник с наименьшей ценой ([NC-009#N8](../../../concepts/nc-009-bidding.md#N8)); если одинаковую наименьшую цену подали двое (в случае допустимости по [Q-001](../../questions/Q-001-bid-authority.md)), побеждает ставка с меньшим `sequence_no` / более ранним `accepted_at_master` ([NC-009#N9](../../../concepts/nc-009-bidding.md#N9)).
   - Ранг `2` фиксируется в `runner_up` (на случай перехода права договора при отказе победителя по ст. 54 Закона — [NC-009#N16](../../../concepts/nc-009-bidding.md#N16), [Q-016](../../questions/Q-016-contract-across-operators.md)).
2. **Раскрытие участников и команды для РКП (`participant_outcomes`):**
   - Во всех `participant_outcomes` и ленте ставок раскрываются `OrganizationRef` участников ([NC-009#N14](../../../concepts/nc-009-bidding.md#N14), [NC-009#N15](../../../concepts/nc-009-bidding.md#N15)).
   - У победителя ставится `collateral_action: "hold_until_contract_end"` — оператор победителя (`ebirja`) **оставляет заблокированными его задаток 3 % и дополнительный задаток** до получения события об исполнении или расторжении договора ([NC-010#N9](../../../concepts/nc-010-fees-collateral.md#N9), [PPT-collateral-release-trigger](../../requirements/preproject/PPT-collateral-release-trigger.md)).
   - У всех остальных участников ставится `collateral_action: "release"` — их операторы **автоматически разблокируют их задатки и доп. задатки** в своих РКП ([NC-010#N8](../../../concepts/nc-010-fees-collateral.md#N8), [PPT-bidding-result-per-participant](../../requirements/preproject/PPT-bidding-result-per-participant.md)).
3. **Формирование договора и рассылка результата:**
   - Мастер формирует проект электронного договора по `final_price` победителя (`draft_contract_id`, [NC-002#N2](../../../concepts/nc-002-operator-roles.md#N2), [NC-011#N1](../../../concepts/nc-011-contract-execution.md#N1); порядок межплощадочного подписания — [Q-016](../../questions/Q-016-contract-across-operators.md)).
   - Мастер переводит аукцион в терминальный статус `completed` и рассылает вебхук **`AuctionCompletedEvent`** всем операторам и на Спецпортал ([NC-009#N10](../../../concepts/nc-009-bidding.md#N10)).

#### Пример вебхука завершения (`AuctionCompletedEvent`)

```json
{
  "idempotency_key": "evt-hb-comp-2026-000145-v9",
  "kind": "event",
  "type": "auction.completed",
  "schema_version": "1.0",
  "sender": "hayotbirja",
  "entity_type": "special_auction",
  "entity_id": "hayotbirja:2026-000145",
  "state_version": 9,
  "created_at": "2027-02-16T13:00:02Z",
  "operator_signature": {
    "signer_operator": "hayotbirja",
    "pkcs7_b64": "MIIHbAYJKoZIhvcNAQcCoIIHX...",
    "signed_at": "2027-02-16T13:00:02Z"
  },
  "payload": {
    "auction_id": "hayotbirja:2026-000145",
    "status": "completed",
    "result": {
      "outcome": "completed",
      "decided_at": "2027-02-16T13:00:02Z",
      "unique_bidders_count": 2,
      "accepted_bids_count": 4,
      "winner": {
        "inn": "305112233",
        "source_operator": "ebirja",
        "source_company_id": "eb-8891",
        "branches": {},
        "title": "MChJ TehnoServis Navoi",
        "is_resident": true
      },
      "winner_operator": "ebirja",
      "winning_bid_id": "bid-0004",
      "final_price": {
        "currency": "UZS",
        "without_nds": 11000000000,
        "with_nds": 12320000000,
        "nds_amount": 1320000000,
        "nds_rate": 12
      },
      "runner_up": {
        "inn": "308994411",
        "source_operator": "uzex",
        "source_company_id": "uz-4410",
        "branches": {},
        "title": "MChJ PromAvtomatika",
        "is_resident": true
      },
      "runner_up_operator": "uzex",
      "participant_outcomes": [
        {
          "rank": 1,
          "participant": {
            "inn": "305112233",
            "source_operator": "ebirja",
            "source_company_id": "eb-8891",
            "branches": {},
            "title": "MChJ TehnoServis Navoi",
            "is_resident": true
          },
          "participant_operator": "ebirja",
          "best_bid_id": "bid-0004",
          "best_bid_amount": {
            "currency": "UZS",
            "without_nds": 11000000000,
            "with_nds": 12320000000,
            "nds_amount": 1320000000,
            "nds_rate": 12
          },
          "is_winner": true,
          "is_runner_up": false,
          "collateral_action": "hold_until_contract_end"
        },
        {
          "rank": 2,
          "participant": {
            "inn": "308994411",
            "source_operator": "uzex",
            "source_company_id": "uz-4410",
            "branches": {},
            "title": "MChJ PromAvtomatika",
            "is_resident": true
          },
          "participant_operator": "uzex",
          "best_bid_id": "bid-0003",
          "best_bid_amount": {
            "currency": "UZS",
            "without_nds": 11500000000,
            "with_nds": 11500000000,
            "nds_amount": null,
            "nds_rate": null
          },
          "is_winner": false,
          "is_runner_up": true,
          "collateral_action": "release"
        }
      ],
      "draft_contract_id": "hayotbirja:contract-2027-000145"
    }
  }
}
```

### Ветка Б. `unique_bidders_count < 2` (`0` или `1` участник) → Аукцион не состоялся (`closing -> failed`)

1. Победитель **не** определяется (`outcome: "failed"`, `failure_reason: "no_bids"` при `0` или `"fewer_than_two_bidders"` при `1` участнике — в отличие от обычного аукциона Hayotbirja, где `1` участник побеждает).
2. Во всех `participant_outcomes` (если был `1` участник) выставляется `collateral_action: "release"`.
3. Мастер переводит аукцион в `failed` и рассылает вебхук **`AuctionFailedEvent`** всем операторам и на Спецпортал.
4. Все операторы разблокируют задатки своих участников; заказчик на площадке Мастера может объявить спецаукцион повторно или выбрать иную процедуру по закону ([NC-009#N3](../../../concepts/nc-009-bidding.md#N3); коллизия с 3-дневным продлением по ст. 55 Закона — [Q-005](../../questions/Q-005-sources.md)).

---

## 7. Параметры, вынесенные в конфигурацию протокола до закрытия вопросов `Q-*`

Схемы и поток выше полностью готовы к кодогенерации, а следующие 6 бизнес-параметров держатся явными настройками до утверждения в соответствующих вопросах:

| Параметр в коде | Где решается |
|---|---|
| По какому полю `PriceMoney` сравниваются ставки (`without_nds` или `with_nds`), размер шага, допустимость равной цены и окно переторжки (`+10 мин`) | [Q-001](../../questions/Q-001-bid-authority.md) |
| От `with_nds` или `without_nds` считаются 3 % задатка и 0,5 % сбора, судьба сбора проигравших и задатка заказчика | [Q-002](../../questions/Q-002-collateral.md) |
| Финальный регулярный шаблон `AuctionId` и кодов `OperatorCode` | [Q-007](../../questions/Q-007-auction-id.md) |
| Справочник ИНН/филиалов 21 заказчика и кодов КТРУ для 83 видов работ/услуг | [Q-008](../../questions/Q-008-allowed-ktru-codes.md), [Q-010](../../questions/Q-010-company-matching.md), [Q-013](../../questions/Q-013-shortlist-code-participation.md) |
| Схема взаимной HTTP-аутентификации (mTLS / токены), канонизация JSON под `pkcs7_b64`, расписание ретраев и TTL хранения `Idempotency-Key` | [Q-012](../../questions/Q-012-operation-delivery.md) |
| Часовой пояс (`Asia/Tashkent`), рабочие часы торгов (`09:00–18:00` или `24/7`) и норматив экспозиции (`2` р.д. проекта ПКМ vs `5` р.д. ЗРУ-684) | [Q-019](../../questions/Q-019-time-and-deadlines.md), [Q-005](../../questions/Q-005-sources.md) |
