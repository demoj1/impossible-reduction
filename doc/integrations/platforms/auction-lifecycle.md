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
  participant M as Мастер (hayotbirja)
  participant P as Площадка участника (ebirja)
  participant O as Остальные операторы + Спецпортал
  actor S as Поставщик (на ebirja)

  Note over M: Внутренняя подготовка у Мастера (чёрный ящик):<br/>заказчик, комплаенс, блок 3%+0.5% и модерация <= 1 р.д.
  par 1. Публикация аукциона в общий контур (вебхуки без Idempotency-Key)
    M->>P: receiveAuctionEvent (auction.announced, state_version=1)
    M->>O: receiveAuctionEvent (auction.announced, state_version=1)
  end
  Note over M,O: Предторговая экспозиция >= 2 р.д. (status = announced)
  S->>P: Участие -> проверка Short list + блок 3% и 0.5% в РКП P
  P->>M: reportCollateralStatus (Idempotency-Key)
  M-->>P: 200 OK CommandResponse (covered_min_bid_price)
  M->>P: receiveAuctionEvent (auction.bidding_started, status=bidding)
  S->>P: Ввод цены PriceMoney + ЭЦП
  P->>M: submitBid (Idempotency-Key, SubmitBidCommand)
  M->>M: Очередь аукциона: проверки -> sequence_no, state_version++ (+переторжка)
  M-->>P: 200 OK CommandResponse<SubmitBidResult> (accepted=true)
  par Вебхук новой цены (участник обезличен)
    M->>P: receiveAuctionEvent (auction.bid_accepted)
    M->>O: receiveAuctionEvent (auction.bid_accepted)
  end
  M->>M: Наступил effective_ends_at -> closing -> проверка >= 2 участников
  alt >= 2 уникальных участников со ставками
    M->>P: receiveAuctionEvent (auction.completed, раскрыты участники)
    Note over P: Победителю — держать задаток до конца договора; остальным — разблокировать
  else 0 или 1 участник
    M->>P: receiveAuctionEvent (auction.failed)
    Note over P: Разблокировать задатки всем участникам
  end
```

---

## 1. Как аукцион появляется в общем контуре (публикация Мастером)

Как заказчик заполняет черновик, проходит свой комплаенс ([NC-008#N1](../../../concepts/nc-008-announcement.md#N1)) и модерацию оператора ([NC-008#N2](../../../concepts/nc-008-announcement.md#N2)–[NC-008#N4](../../../concepts/nc-008-announcement.md#N4)) — **внутренняя реализация площадки заказчика**, в общий межоператорский протокол она не входит (если иное не выберут в [Q-014](../../questions/Q-014-announcement-states.md)).

Для всех операторов точка создания аукциона — это выход готового, прошедшего модерацию объявления в сеть:

1. **Что Мастер обязан гарантировать перед публикацией:**
   - заказчик входит в перечень 21 предприятия ([NC-001#N6](../../../concepts/nc-001-scope.md#N6)), предмет — работы/услуги из перечня 83 видов ([NC-001#N8](../../../concepts/nc-001-scope.md#N8)), в РКП Мастера заблокированы сбор 0,5 % и задаток 3 % заказчика ([NC-010#N5](../../../concepts/nc-010-fees-collateral.md#N5));
   - до старта торгов `bidding_starts_at` остаётся **не менее 2 рабочих дней** экспозиции ([NC-008#N6](../../../concepts/nc-008-announcement.md#N6); коллизия с 5 р.д. Закона — [Q-005](../../questions/Q-005-sources.md), точные часы — [Q-019](../../questions/Q-019-time-and-deadlines.md));
   - заполнен полный состав объявления ([NC-008#N5](../../../concepts/nc-008-announcement.md#N5), [PPT-announcement-full-content](../../requirements/preproject/PPT-announcement-full-content.md)): позиции, цены `PriceMoney` в тийинах, ТЗ и проект договора (`DocumentRef` с `sha256` и `download_url`).
2. **Публикация в обмен:**
   - Мастер присваивает глобальный `auction_id` (проектный формат `"hayotbirja:2026-000145"`, [Q-007](../../questions/Q-007-auction-id.md)), формирует `SpecialAuction` со `status = "announced"` и `state_version = 1` и подписывает своей ЭЦП (`OperatorSignature`, [PPT-exchange-creator-signature](../../requirements/preproject/PPT-exchange-creator-signature.md)).
   - Мастер ставит в `outbox` вебхук **`AuctionAnnouncedEvent`** и рассылает его всем остальным операторам и на Спецпортал ([NC-008#N7](../../../concepts/nc-008-announcement.md#N7), [ADR-006](../../adr/ADR-006-https-webhooks.md), [ADR-007](../../adr/ADR-007-auction-master.md)).

### Пример исходящего вебхука создания (`receiveAuctionEvent`)

*(Точный HTTP-путь операции см. в [schemas/main.tsp](schemas/main.tsp). Вебхуки ходят без `Idempotency-Key` — дедупликация и порядок по `(entity_id, state_version)`, см. [RFC-011](../../proposals/RFC-011-idempotency-header-and-state-version.md).)*

```json
{
  "event_id": "evt-hb-auc-2026-000145-v1",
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

### А. Основной поток — входящий вебхук (`receiveAuctionEvent`)

1. Проверить `operator_signature` (`pkcs7_b64` отправителя) и убедиться, что `sender == payload.auction.master_operator` (другая площадка не может объявить себя мастером чужого `auction_id` — [ADR-007](../../adr/ADR-007-auction-master.md)).
2. Проверить `state_version` по составному ключу потока `(entity_type, entity_id, sender)` (в данном примере `1`):
   - если `event.state_version <= local.state_version` → ничего не менять, вернуть `200 OK` (`WebhookAck { status: "stale_ignored" }`);
   - если `event.state_version > local.state_version + 1` → пропуск событий, дозапросить пропущенные подписанные записи через `listAuctionEvents` (`?since_version=<local>`, [schemas/main.tsp](schemas/main.tsp), [Q-020](../../questions/Q-020-event-record-recovery.md)) и вернуть `200 OK` (`WebhookAck { status: "resync_triggered" }`).
3. Сохранить у себя индекс/проекцию `SpecialAuction` (`auction_id`, `master_operator = "hayotbirja"`, `state_version = 1`, `status = "announced"`), опубликовать объявление в своей витрине ([NC-008#N8](../../../concepts/nc-008-announcement.md#N8), [PPT-announcement-full-content](../../requirements/preproject/PPT-announcement-full-content.md)) и вернуть `200 OK` (`WebhookAck { status: "applied" }`).
4. Получив `200 OK`, Мастер помечает доставку для `ebirja` завершённой. Если `ebirja` была недоступна или вернула `5xx`/`429`, воркер `outbox` Мастера продолжает ретраить тот же вебхук, не блокируя доставку в `uzex` и `cooperation`.

### Б. Обычное чтение и восстановление после сбоя (`HTTPS GET`)

Чтение не создаёт долговечных операций и не требует `Idempotency-Key` ([ADR-008](../../adr/ADR-008-command-event-read.md); точные URL-пути заданы в [schemas/main.tsp](schemas/main.tsp)):
- `listAuctions` (фильтры `status`, `limit`, `offset`) — постраничный каталог объявленных торгов Мастера;
- `getAuction` — полный актуальный снимок `SpecialAuction` с текущим `state_version`;
- `listAuctionBids` — актуальная лента принятых ставок.

**Защита от отката (`state_version`):** если у площадки локально уже сохранён снимок со `state_version = 7`, а по сети запоздал старый вебхук со `state_version <= 7`, площадка подтверждает вебхук `200 OK` (чтобы Мастер снял его с ретраев), но локальное состояние **не перезаписывает**. Если пришёл вебхук со `state_version > local + 1` (дырка), площадка перечитывает снимок через `getAuction`.

---

## 3. Как подать ставку (путь от поставщика через свою площадку)

### Шаг 3.1. Проверка допуска и блокировка обеспечения (`announced` или `bidding`)

Чтобы не устраивать распределённую транзакцию между Мастером и чужим РКП в момент клика по ставке, блокировка средств выполняется на стороне оператора участника (`ebirja`) заранее:

1. `ebirja` проверяет по локальной проекции Short list, что её участник — резидент и имеет **действующий допуск Short list** по коду закупки (`shortlist_admission_ref`, [PPT-short-list-admission-check](../../requirements/preproject/PPT-short-list-admission-check.md), [Q-013](../../questions/Q-013-shortlist-code-participation.md)).
2. В РКП `ebirja` блокируются:
   - комиссионный сбор **0,5 %** от стартовой цены (`67_200_000` тийинов в примере выше, [NC-010#N1](../../../concepts/nc-010-fees-collateral.md#N1), [NC-010#N6](../../../concepts/nc-010-fees-collateral.md#N6));
   - базовый задаток **3 %** от стартовой цены (`403_200_000` тийинов, [NC-010#N6](../../../concepts/nc-010-fees-collateral.md#N6)) — он покрывает ставки вплоть до порога `-20 %` (`covered_min_bid_price = 10_752_000_000` тийинов);
   - если участник собирается снижать цену на **20 % и более** ниже стартовой — дополнительно блокируется `locked_additional_collateral_amount` по правилу ПКМ-276 п. 54 (разница цен с потолком 100 / 1 000 БРВ, [NC-010#N7](../../../concepts/nc-010-fees-collateral.md#N7), [NC-010#N11](../../../concepts/nc-010-fees-collateral.md#N11)), уменьшая `covered_min_bid_price`.
3. `ebirja` отправляет Мастеру команду `reportCollateralStatus` (`Idempotency-Key` + `ReportCollateralStatusCommand`, [schemas/main.tsp](schemas/main.tsp), [NC-010#N10](../../../concepts/nc-010-fees-collateral.md#N10), [Q-002](../../questions/Q-002-collateral.md)). Мастер фиксирует `collateral_lock_ref` и рассылает `AuctionCollateralStatusReportedEvent`.

### Шаг 3.2. Отправка ставки (`только в статусе bidding`)

1. Когда аукцион перешёл в `bidding`, участник на `ebirja` вводит свою цену `bid_amount: PriceMoney` (например, неплательщик НДС ставит `11_500_000_000` тийинов с `nds_amount: null, nds_rate: null`, а плательщик 12 % — свои `without_nds`, `nds_amount`, `with_nds`) и подписывает ЭЦП (`ParticipantSignature`).
2. `ebirja` сохраняет команду с новым постоянным `Idempotency-Key` в свой `outbox`, подписывает `OperatorSignature` и синхронно вызывает у Мастера операцию `submitBid` ([schemas/main.tsp](schemas/main.tsp)) для `auctionId = hayotbirja:2026-000145`.
3. **Участники самого Мастера (`hayotbirja`)** подают ставки в **ту же самую внутреннюю очередь процесса аукциона** по тем же правилам проверки и регистрации времени ([PPT-exchange-no-home-advantage](../../requirements/preproject/PPT-exchange-no-home-advantage.md)).
4. **Потеря ответа / таймаут:** если HTTP-соединение оборвалось, `ebirja` **не создаёт новый ключ**, а просто повторяет `submitBid` с **тем же `Idempotency-Key`**. Повтор вернёт сохранённый `CommandResponse<SubmitBidResult>` из `command_results` без создания дубля ставки ([RFC-011](../../proposals/RFC-011-idempotency-header-and-state-version.md)).

### Пример команды подачи ставки (`submitBid`)

Заголовок HTTP: `Idempotency-Key: cmd-ebirja-bid-77a19c04`

```json
{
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
      "source_company_id": "eb-8841",
      "branches": {
        "gnk-code": "000"
      },
      "title": "MChJ PromAvtomatika Servis",
      "is_resident": true
    },
    "shortlist_admission_ref": "portal:sl-2027-00891",
    "collateral_lock_ref": "lock-ebirja-2026-000145-8841",
    "bid_amount": {
      "currency": "UZS",
      "without_nds": 10500000000,
      "with_nds": 11760000000,
      "nds_amount": 1260000000,
      "nds_rate": 12
    },
    "expected_current_lowest_price": {
      "currency": "UZS",
      "without_nds": 12000000000,
      "with_nds": 12000000000,
      "nds_amount": null,
      "nds_rate": null
    },
    "submitted_at_operator": "2027-02-15T05:12:02Z",
    "participant_signature": {
      "signer_inn": "305112233",
      "signer_pinfl": "00000000000000",
      "pkcs7_b64": "MIIHcwYJKoZIhvcNAQcCoIIHZD...",
      "signed_at": "2027-02-15T05:12:02Z"
    }
  }
}
```

---

## 4. Как получать ставки от других платформ

У этого вопроса **две стороны**: как Мастер обрабатывает входящие команды ставок от соседей, и как остальные площадки получают поток принятых ставок от Мастера.

### 4.1. Сторона Мастера: приём команды `submitBid`

На стороне Мастера каждый активный аукцион обрабатывает команды **строго последовательно** (один сериализованный процесс/актор на `auction_id`, чтобы не было двух ставок на одном месте — [PPT-bidding-single-order](../../requirements/preproject/PPT-bidding-single-order.md)):

1. **Дедупликация по `Idempotency-Key`:** если ключ уже записан в `command_results` с тем же `body_sha256` — вернуть сохранённый `CommandResponse<SubmitBidResult>` (`200 OK`); если тело отличается — `409 Conflict`.
2. **Проверка подписей:** валидировать `operator_signature` (`sender`) и `participant_signature` участника (`invalid_operator_signature` / `invalid_participant_signature`).
3. **Проверка окна и статуса:** `status == "bidding"` и `now_master < effective_ends_at` (иначе `auction_not_in_bidding` или `bidding_window_expired`).
4. **Проверка допуска Short list:** участник имеет активный допуск по коду закупки (`bidder_not_in_shortlist`, [PPT-short-list-admission-check](../../requirements/preproject/PPT-short-list-admission-check.md)).
5. **Проверка цены:**
   - цена ниже прежней цены этого участника ([NC-009#N4](../../../concepts/nc-009-bidding.md#N4)) и ниже `current_lowest_price` ([NC-009#N5](../../../concepts/nc-009-bidding.md#N5); база сравнения `without_nds` vs `with_nds`, шаг и случай равных цен — [Q-001](../../questions/Q-001-bid-authority.md)) → иначе `price_not_lower_than_current` / `step_violation`;
   - если передан `expected_current_lowest_price` и цена уже ушла ниже — `stale_expected_price`.
6. **Проверка задатка:** активный `collateral_lock_ref` участника покрывает предложенную цену (`insufficient_collateral` либо `insufficient_additional_collateral` при снижении `>= 20 %`, [NC-010#N7](../../../concepts/nc-010-fees-collateral.md#N7), [NC-010#N12](../../../concepts/nc-010-fees-collateral.md#N12)).
7. **Развилка результата:**
   - **Бизнес-отказ:** в той же транзакции сохранить в `command_results` ответ `{ accepted: false, rejection_code, rejection_message }` и вернуть вызвавшему оператору; **остальным площадкам отказ НЕ рассылается**.
   - **Ставка принята:** в одной транзакции:
     - присвоить `sequence_no = accepted_bids_count + 1` и `accepted_at_master = now_master` ([NC-009#N7](../../../concepts/nc-009-bidding.md#N7));
     - обновить `current_lowest_price`, `leading_bid` и пересчитать `unique_bidders_count` по уникальным участникам ([PPT-bidding-participant-identity](../../requirements/preproject/PPT-bidding-participant-identity.md));
     - сгенерировать для связки `(auction_id, participant)` стабильный обезличенный `participation_token` (например HMAC), **скрыв `disclosed_participant`** до завершения торгов ([NC-009#N14](../../../concepts/nc-009-bidding.md#N14));
     - при срабатывании переторжки сдвинуть `effective_ends_at` и записать в `outbox` `AuctionBiddingExtendedEvent`;
     - увеличить `state_version` на `+1`, записать в `outbox` **`AuctionBidAcceptedEvent`** (с `causation_id`, равным заголовку `Idempotency-Key` команды) для всех операторов и Спецпортала, сохранить ответ в `command_results` и вернуть отправителю `200 OK` `CommandResponse<SubmitBidResult>`.

### 4.2. Сторона остальных платформ: приём вебхука `auction.bid_accepted`

1. Площадка принимает вебхук `receiveAuctionEvent` ([schemas/main.tsp](schemas/main.tsp)) с `AuctionBidAcceptedEvent` (без `Idempotency-Key`).
2. Проверяет подпись Мастера и `state_version`:
   - если `state_version <= local.state_version` — возвращает `200 OK` (`stale_ignored`), состояние не меняет;
   - если `state_version == local.state_version + 1` — обновляет у себя `current_lowest_price`, `effective_ends_at`, `unique_bidders_count`, добавляет ставку в локальную ленту и мгновенно обновляет экран торгов своим пользователям ([PPT-bidding-current-price-shared](../../requirements/preproject/PPT-bidding-current-price-shared.md));
   - если `state_version > local.state_version + 1` — запрашивает у Мастера `getAuction` и `listAuctionBids`.
3. Входящий `AuctionBidAcceptedEvent` **не содержит ИНН и названия чужого участника** — только `participant_operator`, `participation_token`, `sequence_no`, `bid_amount` и `accepted_at_master`. Своему участнику его оператор подсвечивает «Ваше предложение» по совпадению со своей отправленной командой.

---

## 5. Как двигать аукцион по статусам (все переходы и события)

После выхода в `announced` статусную машину двигает **только Мастер**; остальные платформы синхронизируют статус по вебхукам Мастера (и снимку `GET`):

| Из статуса | Условие перехода | Новый статус | Вебхук всем операторам и Спецпорталу | Что делают остальные платформы |
|---|---|---|---|---|
| *(выход в обмен)* | Модерация у Мастера завершена | `announced` | `auction.announced` (`state_version = 1`) | Публикуют карточку в каталоге; открывают своим участникам предблокировку задатка |
| `announced` | Исправление объявления у Мастера новой записью ([Q-014](../../questions/Q-014-announcement-states.md)) | `announced` | `auction.announcement_updated` (`replaces_operation_id`) | Сохраняют новую версию объявления с историей исправления ([PPT-exchange-correction-link](../../requirements/preproject/PPT-exchange-correction-link.md)) |
| `announced`, `bidding` | Внешняя команда `ReportCollateralStatusCommand` от оператора участника | *(не меняется)* | `auction.collateral_status_updated` | Мастер учитывает лимит покрытия `covered_min_bid_price` участника |
| `announced` | Наступление `bidding_starts_at` у Мастера | `bidding` | `auction.bidding_started` | Открывают кнопку подачи ставки своим допущенным участникам |
| `bidding` | Принята ставка (`SubmitBidCommand`) | `bidding` | `auction.bid_accepted` (+ `auction.bidding_extended` при переторжке) | Обновляют текущую цену, ленту ставок и таймер `effective_ends_at` |
| `bidding` | Конец рабочего окна / предписание о заморозке ([Q-001](../../questions/Q-001-bid-authority.md), [Q-019](../../questions/Q-019-time-and-deadlines.md)) | `paused` | `auction.paused` (`remaining_seconds`) | Блокируют подачу ставок, останавливают обратный отсчёт таймера на экране |
| `paused` | Начало рабочего окна / снятие заморозки | `bidding` | `auction.resumed` (`new_effective_ends_at`) | Возобновляют таймер и приём ставок |
| `announced`, `bidding`, `paused` | Отмена аукциона у Мастера с обоснованием ([Q-014](../../questions/Q-014-announcement-states.md)) | `cancelled` | `auction.cancelled` | Закрывают карточку как отменённую и **разблокируют задатки** всех своих участников |
| `bidding` | Наступление `effective_ends_at` у Мастера | `closing` → `completed` / `failed` | `auction.closing_started`, затем `auction.completed` или `auction.failed` | Фиксируют итог, раскрывают победителя и обрабатывают задатки в своих РКП (см. раздел 6) |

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

*(Без `Idempotency-Key` — дедупликация по `state_version = 9`.)*

```json
{
  "event_id": "evt-hb-auc-2026-000145-v9",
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
        "source_company_id": "eb-8841",
        "branches": {
          "gnk-code": "000"
        },
        "title": "MChJ PromAvtomatika Servis",
        "is_resident": true
      },
      "winner_operator": "ebirja",
      "winning_bid_id": "bid-0004",
      "final_price": {
        "currency": "UZS",
        "without_nds": 10500000000,
        "with_nds": 11760000000,
        "nds_amount": 1260000000,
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
            "source_company_id": "eb-8841",
            "branches": {
              "gnk-code": "000"
            },
            "title": "MChJ PromAvtomatika Servis",
            "is_resident": true
          },
          "participant_operator": "ebirja",
          "best_bid_id": "bid-0004",
          "best_bid_amount": {
            "currency": "UZS",
            "without_nds": 10500000000,
            "with_nds": 11760000000,
            "nds_amount": 1260000000,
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
            "without_nds": 12000000000,
            "with_nds": 12000000000,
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
