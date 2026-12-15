# RFC-007: Статусная модель, команды и события «специального аукциона» (с TypeSpec-схемами)

Статус: agreed\
Версия: v1\
Дата: 2026-12-14\
Пачка на подпись: [Пачка 3 — Предотбор и торги спецаукциона](signoff-packs.md#пачка-3-предотбор-longshort-list-комиссия-и-торги-специального-аукциона)\
Решение проекта: базовый контракт v1 принят проектом — Дмитрий Дубина, 2026-12-14 ([SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md), [SRC-020](../../incoming/session/2026-12-14-rfc-signoff-packs-and-audit.md)) и вынесен на подпись операторам; открытые вопросы `Q-*` сохраняют статус `open`\
Опирается на принятые решения: [RFC-004](RFC-004-auction-master.md) ([ADR-007](../adr/ADR-007-auction-master.md)), [RFC-005](RFC-005-command-event-read.md) ([ADR-008](../adr/ADR-008-command-event-read.md)), [RFC-006](RFC-006-https-webhooks.md) ([ADR-006](../adr/ADR-006-https-webhooks.md)), [RFC-010](RFC-010-money-envelopes-and-actors.md) ([ADR-009](../adr/ADR-009-money-envelopes-and-actors.md))\
Уточняет: контур объекта «Закупка / аукцион» из [RFC-003](RFC-003-external-api-by-state.md)\
Формальные схемы: [TypeSpec-спецификация аукциона](../integrations/platforms/schemas/README.md)\
Сквозное руководство: [Полный путь аукциона от создания до закрытия](../integrations/platforms/auction-lifecycle.md)\
Правила торгов и обеспечения по норме: [Правила торгов, обеспечения и времени](../integrations/platforms/bidding-and-collateral-rules.md)

## Основания

- [SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md) — поручение спроектировать статусную модель, команды и события специального аукциона и описать их схемами TypeSpec · прямо.
- [ADR-006](../adr/ADR-006-https-webhooks.md), [ADR-007](../adr/ADR-007-auction-master.md), [ADR-008](../adr/ADR-008-command-event-read.md) — прямой HTTPS + вебхуки, мастер на площадке создания, идемпотентные команды/события с `Idempotency-Key` и обычное `HTTPS GET` чтение · по принятым решениям проекта.
- Пункты разбора нормы: [NC-008#N1](../../concepts/nc-008-announcement.md#N1)–[NC-008#N9](../../concepts/nc-008-announcement.md#N9) (модерация, состав и рассылка объявления, экспозиция `>= 2` р.д.), [NC-009#N1](../../concepts/nc-009-bidding.md#N1)–[NC-009#N10](../../concepts/nc-009-bidding.md#N10) и [NC-009#N14](../../concepts/nc-009-bidding.md#N14) (понижение цены, порог 2 участников, передача ставок в реальном времени, порядок, скрытие участников, рассылка результата), [NC-010#N1](../../concepts/nc-010-fees-collateral.md#N1)–[NC-010#N12](../../concepts/nc-010-fees-collateral.md#N12) (сбор 0,5 %, задаток 3 %, доп. задаток при скидке `>= 20 %`, обмен состоянием задатка, разблокировка).
- Предпроектные требования: [PPT-roles-main-operator-known](../requirements/preproject/PPT-roles-main-operator-known.md), [PPT-exchange-creator-signature](../requirements/preproject/PPT-exchange-creator-signature.md), [PPT-exchange-correction-link](../requirements/preproject/PPT-exchange-correction-link.md), [PPT-exchange-no-home-advantage](../requirements/preproject/PPT-exchange-no-home-advantage.md), [PPT-short-list-admission-check](../requirements/preproject/PPT-short-list-admission-check.md), [PPT-announcement-full-content](../requirements/preproject/PPT-announcement-full-content.md), [PPT-bidding-single-order](../requirements/preproject/PPT-bidding-single-order.md), [PPT-bidding-current-price-shared](../requirements/preproject/PPT-bidding-current-price-shared.md), [PPT-bidding-participant-identity](../requirements/preproject/PPT-bidding-participant-identity.md), [PPT-bidding-result-per-participant](../requirements/preproject/PPT-bidding-result-per-participant.md).

## 1. Статусная модель аукциона в общем обмене

Предпубликационная подготовка объявления (черновик заказчика, его предварительный комплаенс по [NC-008#N1](../../concepts/nc-008-announcement.md#N1), блокировка средств заказчика по [NC-010#N5](../../concepts/nc-010-fees-collateral.md#N5) и модерация основным оператором за 1 р.д. по [NC-008#N2](../../concepts/nc-008-announcement.md#N2)–[NC-008#N4](../../concepts/nc-008-announcement.md#N4)) является **внутренней ответственностью площадки заказчика** и в межоператорский протокол и схемы не входит (если иное не будет выбрано в [Q-014](../questions/Q-014-announcement-states.md)). Для всех остальных операторов и специального портала аукцион рождается сразу в статусе **`announced`** событием `AuctionAnnouncedEvent`.

### 1.1. Межоператорские статусы (`AuctionStatus`)

| Статус | Терминальный | Что означает и зачем выделен отдельно |
|---|---|---|
| `announced` | Нет | **Объявлен (экспозиция до торгов).** Объявление прошло модерацию у мастера и разослано всем операторам ([NC-008#N7](../../concepts/nc-008-announcement.md#N7)). Висит минимум 2 р.д. до открытия торгов ([NC-008#N6](../../concepts/nc-008-announcement.md#N6)). Операторы принимают у своих участников обеспечение и могут сообщать его статус мастеру; ценовые предложения ещё **не** принимаются |
| `bidding` | Нет | **Торги идут.** Окно приёма ставок открыто (`bidding_starts_at <= now < effective_ends_at`). Мастер принимает `SubmitBidCommand` от всех операторов, ведёт единый порядок ставок и рассылает `AuctionBidAcceptedEvent` с новой наименьшей ценой без раскрытия наименований участников ([NC-009#N14](../../concepts/nc-009-bidding.md#N14)) |
| `paused` | Нет | **Пауза / приостановка.** Временная остановка таймера торгов (ночное/нерабочее окно при переносе переторжки по опыту `wait` в Hayotbirja либо административная приостановка по жалобе/предписанию по опыту `freeze`). Ставки не принимаются до возврата в `bidding` или отмены в `cancelled` *(проектное предложение; правила часов и пауз — [Q-001](../questions/Q-001-bid-authority.md), [Q-019](../questions/Q-019-time-and-deadlines.md))* |
| `closing` | Нет | **Подведение итогов.** Приём новых ставок закрыт по наступлении `effective_ends_at`, мастер атомарно финализирует книгу ставок, проверяет порог `>= 2` уникальных участников ([NC-009#N2](../../concepts/nc-009-bidding.md#N2)) и формирует итоговый протокол |
| `completed` | **Да** | **Состоялся.** Ценовые предложения подали `>= 2` участников; определён победитель (`winner`) и итоговая цена ([NC-009#N8](../../concepts/nc-009-bidding.md#N8), [NC-009#N9](../../concepts/nc-009-bidding.md#N9)). Имена раскрываются; не-победителям разблокируются задатки ([NC-010#N8](../../concepts/nc-010-fees-collateral.md#N8)), у победителя задаток удерживается до исполнения/расторжения договора ([NC-010#N9](../../concepts/nc-010-fees-collateral.md#N9)) |
| `failed` | **Да** | **Не состоялся.** К моменту закрытия принятые ставки есть менее чем от двух участников (`0` или `1` участник, [NC-009#N2](../../concepts/nc-009-bidding.md#N2)). Победитель не определяется; все заблокированные задатки участников освобождаются |
| `cancelled` | **Да** | **Отменён.** Аукцион отменён мастером по решению заказчика или предписанию уполномоченного органа до подведения итогов ([Q-014](../questions/Q-014-announcement-states.md)); все задатки освобождаются |

### 1.2. Граф межоператорских переходов

```
(выход в обмен после модерации у мастера: auction.announced)
              │
              ▼
          announced ────────────────────(auction.cancelled)────────────────────┐
              │                                                                │
      (auction.bidding_started)                                                │
              ▼                                                                ▼
           bidding ◄──(auction.resumed / auction.paused)──► paused ──────► cancelled
              │                                                                ▲
              ├─────────────────────────(auction.cancelled)────────────────────┘
              │
      (auction.closing_started)
              ▼
           closing
           │     │
 (≥2 уч.)  │     │ (<2 уч.)
           ▼     ▼
     completed  failed
```

## 2. Межоператорские команды к мастеру (`HTTPS POST`)

В общем контракте описываются **только команды, которые один оператор отправляет мастеру аукциона** поверх `HTTPS POST` с `Idempotency-Key` ([ADR-006](../adr/ADR-006-https-webhooks.md), [ADR-008](../adr/ADR-008-command-event-read.md)). Собственные внутренние триггеры мастера (таймеры начала и конца торгов, пауза, отмена) внешним API не являются и проявляются для остальных операторов через события раздела 3.

| Команда (TypeSpec-модель) | `type` в конверте | Допустимые `AuctionStatus` | Кто отправляет | Условия принятия мастером | Переход статуса / порождаемые события |
|---|---|---|---|---|---|
| `ReportCollateralStatusCommand` | `auction.report_collateral_status` | `announced`, `bidding` | Оператор участника | Участник есть в Short list по коду закупки; подпись оператора валидна; сумма покрывает 3 % + сбор 0,5 % (и доп. задаток при необходимости) · [NC-010#N6](../../concepts/nc-010-fees-collateral.md#N6), [NC-010#N10](../../concepts/nc-010-fees-collateral.md#N10), [Q-002](../questions/Q-002-collateral.md) | Статус аукциона не меняется; порождает `AuctionCollateralStatusReportedEvent` |
| `SubmitBidCommand` | `auction.submit_bid` | **Только `bidding`** | Оператор участника | 1) Аукцион в `bidding` и `now < effective_ends_at`; 2) участник в Short list ([PPT-short-list-admission-check](../requirements/preproject/PPT-short-list-admission-check.md)); 3) `bid_amount` ниже текущей наименьшей цены ([NC-009#N5](../../concepts/nc-009-bidding.md#N5); нюанс равных цен и шага — [Q-001](../questions/Q-001-bid-authority.md)); 4) подтверждён базовый задаток 3 %, а при `bid_amount <= 0.8 * start_price` — и доп. задаток ([NC-010#N7](../../concepts/nc-010-fees-collateral.md#N7), [NC-010#N11](../../concepts/nc-010-fees-collateral.md#N11), [Q-002](../questions/Q-002-collateral.md)); 5) валидны ЭЦП участника и подпись оператора | Остаётся `bidding`; увеличивает `state_version`, порождает `AuctionBidAcceptedEvent` (и `AuctionBiddingExtendedEvent`, если сработало правило переторжки) |
| `ReleaseCollateralLockCommand` *(кандидат `?`, [Q-002](../questions/Q-002-collateral.md))* | `auction.release_collateral_lock` | `announced`, `bidding` | Оператор участника | Участник **не** подавал ставок (либо не является лидером — по решению [Q-002](../questions/Q-002-collateral.md) о досрочном выходе из предблокировки по аналогии с `disable_fast_participantion_reduction`) | Статус аукциона не меняется; освобождает учётную запись предблокировки и порождает `AuctionCollateralStatusReportedEvent` (`released`) |

Доменный отказ ставки (`SubmitBidResult { accepted: false, rejection_code }`) и отказа досрочного снятия блокировки (`ReleaseCollateralLockResult { released: false }`) возвращается отправителю с `HTTP 200 OK` (`CommandResponse<TResult>`), а нарушение предусловия статуса для `reportCollateralStatus` — с `HTTP 422 Unprocessable Entity` (`CommandError`), и оба сохраняются в `command_results` за тем же `Idempotency-Key` на 30 дней; в публичное событие для остальных площадок отклонённая попытка не превращается · по [error-handling.md](../integrations/platforms/error-handling.md) и [RFC-011](RFC-011-idempotency-header-and-state-version.md).

## 3. Каталог межоператорских событий (вебхуки `HTTPS POST`)

Каждое событие упаковывается в `EventEnvelope<TPayload>` с монотонным номером версии аукциона `state_version` (для дедупликации и порядка без `Idempotency-Key`, [RFC-011](RFC-011-idempotency-header-and-state-version.md)), ссылкой `causation_id` на породившую команду и ЭЦП создавшего оператора (`OperatorSignature`, [PPT-exchange-creator-signature](../requirements/preproject/PPT-exchange-creator-signature.md)). Копия записи об обмене передаётся на специальный информационный портал ([NC-003#N2](../../concepts/nc-003-data-exchange-portal.md#N2)).

| Событие (TypeSpec-модель) | `type` в конверте | Статус после события | Ключевой состав `payload` |
|---|---|---|---|
| `AuctionAnnouncedEvent` | `auction.announced` | `announced` | Полный снимок `SpecialAuction`: `master_operator`, заказчик, предмет, позиции, ТЗ, проект договора, `start_price`, порог доп. задатка, даты и время торгов ([PPT-announcement-full-content](../requirements/preproject/PPT-announcement-full-content.md)) |
| `AuctionAnnouncementUpdatedEvent` | `auction.announcement_updated` | `announced` | `replaces_operation_id` ([PPT-exchange-correction-link](../requirements/preproject/PPT-exchange-correction-link.md)), обоснование, обновлённые поля объявления |
| `AuctionCollateralStatusReportedEvent` | `auction.collateral_status_updated` | `announced` / `bidding` (без смены) | Сторона (`customer` / `participant`), `participant_operator`, `collateral_status` (`locked`, `additional_locked`, `released`, `forfeited`), покрытый минимум цены предложения ([NC-010#N10](../../concepts/nc-010-fees-collateral.md#N10)) |
| `AuctionBiddingStartedEvent` | `auction.bidding_started` | `bidding` | `bidding_starts_at`, `scheduled_ends_at`, `effective_ends_at`, `start_price` |
| `AuctionBidAcceptedEvent` | `auction.bid_accepted` | `bidding` | `bid_id`, `sequence_no` ([PPT-bidding-single-order](../requirements/preproject/PPT-bidding-single-order.md)), `bid_amount` = новая `current_lowest_price` ([PPT-bidding-current-price-shared](../requirements/preproject/PPT-bidding-current-price-shared.md)), `accepted_at_master`, `participant_operator`, обезличенный `participation_token` (без ИНН и названия до закрытия — [NC-009#N14](../../concepts/nc-009-bidding.md#N14)), `unique_bidders_count`, `accepted_bids_count`, актуальный `effective_ends_at` |
| `AuctionBiddingExtendedEvent` | `auction.bidding_extended` | `bidding` | `trigger_bid_id`, `previous_ends_at`, `new_effective_ends_at`, `reason` (`anti_sniping_overtime` / `pause_compensation`) |
| `AuctionPausedEvent` | `auction.paused` | `paused` | `paused_at`, `remaining_seconds`, `reason`, `comment` |
| `AuctionResumedEvent` | `auction.resumed` | `bidding` | `resumed_at`, `new_effective_ends_at` |
| `AuctionClosingStartedEvent` | `auction.closing_started` | `closing` | `closed_for_bids_at`, `accepted_bids_count`, `unique_bidders_count` |
| `AuctionCompletedEvent` | `auction.completed` | `completed` | `completed_at`, `winner: OrganizationRef`, `winner_operator`, `winning_bid_id`, `final_price`, `runner_up?`, полный список `participant_outcomes` (ранг, лучшая цена, действие с задатком `hold_until_contract_end` / `release` — [PPT-bidding-result-per-participant](../requirements/preproject/PPT-bidding-result-per-participant.md)), `draft_contract_ref?` |
| `AuctionFailedEvent` | `auction.failed` | `failed` | `failed_at`, `reason` (`no_bids` / `fewer_than_two_bidders`), `unique_bidders_count`, список участников для разблокировки задатков |
| `AuctionCancelledEvent` | `auction.cancelled` | `cancelled` | `cancelled_at`, `reason_code`, `reason_text`, `authority_document?` |

## 4. Формат денег и обычные запросы чтения (`HTTPS GET`, без `Idempotency-Key`)

По решению проекта ([SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md)) все суммы передаются строго в **тийинах** (`Tiyin`, `int64 >= 0`, `1 UZS = 100 тийинов`) с разделением на два типа в [common.tsp](../integrations/platforms/schemas/common.tsp):
- **`Money` (`{ amount, currency }`)** — суммы без налоговой разбивки: блокировки задатка 3 %, дополнительного задатка, сбора 0,5 %, порог покрытия `covered_min_bid_price`, триггер антидемпинга и минимальный шаг;
- **`PriceMoney` (`{ currency, without_nds, with_nds, nds_amount, nds_rate }`)** — все цены позиций, стартовая цена, ставка участника, текущая наименьшая цена и финальная цена договора (`nds_amount` и `nds_rate` равны `null` для операций/участников без НДС; инвариант `with_nds == without_nds + (nds_amount ?? 0)`). По решению проекта [Q-027](../questions/Q-027-price-base-with-vat.md) ([SRC-024](../../incoming/session/2026-12-15-q020-q028-decisions.md)) **все ценовые правила (сравнение ставок, порог `-20 %`, задаток `3 %`, сбор `0,5 %`, `covered_min_bid_price`) рассчитываются по `with_nds`**.

В соответствии с [ADR-008](../adr/ADR-008-command-event-read.md) и [Q-020](../questions/Q-020-event-record-recovery.md):

- `listAuctions` ([main.tsp](../integrations/platforms/schemas/main.tsp)) — каталог объявленных аукционов мастера с фильтрацией по статусу, коду КТРУ и пагинацией;
- `getAuction` — актуальный подписанный снимок `SpecialAuction` с текущим `state_version` (для первичного старта и сверки);
- `listAuctionBids` — обезличенная лента принятых ставок во время `bidding` и раскрытая — после `completed`;
- `listAuctionEvents` (`?since_version=N`) — дозапрос пропущенных подписанных записей событий аукциона;
- Мастер ставит вебхук в `outbox` в той же транзакции, что и обновление цены для своего UI (без ожидания HTTP-ответа других площадок), а все принятые и отклонённые команды сохраняет в аудит-журнале `command_results` ([Q-023](../questions/Q-023-equal-conditions-in-bidding.md)). Статусы `completed` и `failed` терминальны для торгов; отказ победителя и переход ко 2-му участнику ведутся в контуре договора ([Q-024](../questions/Q-024-auction-after-result.md)). Ставки и уведомления о задатке принимаются только от текущего `leading_operator` участника ([Q-026](../questions/Q-026-participant-operator-vs-leading.md)).

## 5. Граница закреплённого контракта и заготовок ([Q-028](../questions/Q-028-agreed-scope.md))

- **Закреплено (идёт на подпись и в реализацию):** статусы `announced`, `bidding`, `closing`, `completed`, `failed`, `cancelled`, команды `reportCollateralStatus` и `submitBid` (от `leading_operator`, сравнение по `with_nds`), все события с `event_id` и дозапрос `listAuctionEvents`.
- **Заготовки до закрытия `Q-*` (необязательны к реализации до решения вопроса):** команда `releaseCollateralLock` (`Q-002`), минимальный шаг `min_step_amount` и отдельное событие `AuctionBiddingExtendedEvent` (`Q-001`, `Q-019`), поле `previous_auction_id` (`Q-005`), точные основания отмены/исправления объявления (`Q-014`).

## 6. Связь с открытыми вопросами (что схема параметризует, но не закрывает сама)

| Вопрос | Как отражён в TypeSpec-схемах |
|---|---|
| [Q-001](../questions/Q-001-bid-authority.md) | В `SubmitBidCommand` и `BidRejectionCode` заложены коды для шага, равных цен и переторжки; выбор точного бизнес-правила остаётся за Q-001 |
| [Q-002](../questions/Q-002-collateral.md) | Поддержаны оба варианта подтверждения обеспечения: предварительный `ReportCollateralStatusCommand` и ссылка `collateral_lock_ref` внутри `SubmitBidCommand`; `releaseCollateralLock` помечена заготовкой |
| [Q-007](../questions/Q-007-auction-id.md) | `AuctionId` описан строковым скаляром с примером композитного формата (`<master>:<local_id>`); окончательный шаблон закрепит Q-007 |
| [Q-010](../questions/Q-010-company-matching.md) | `OrganizationRef` передаёт `inn` вместе с картой филиальных кодов `branches` и локальным ID источника, не сводя компанию к одному ИНН |
| [Q-012](../questions/Q-012-operation-delivery.md) | Конверты `CommandEnvelope` / `EventEnvelope`, HTTP-заголовок `Idempotency-Key`, `event_id` и `state_version` типизированы; TTL, mTLS и SLA остаются в Q-012 |
| [Q-013](../questions/Q-013-shortlist-code-participation.md) | В аукционе и ставке передаются `ktru_codes` и `shortlist_admission_ref` |
| [Q-014](../questions/Q-014-announcement-states.md) | Предпубликационные статусы оставлены внутренними у мастера, а события `AuctionAnnouncementUpdatedEvent` и `AuctionCancelledEvent` выделены явно |

## Позиции участников по v1

| Участник | Представитель | Позиция | Версия | Дата | Основание / замечание |
|---|---|---|---|---|---|
| UZEX | Не назначен | pending | — | — | Нет подтверждения |
| EBIRJA | Не назначен | pending | — | — | Нет подтверждения |
| Hayotbirja | Не назначен | pending | — | — | Нет подтверждения |
| Cooperation | Не назначен | pending | — | — | Нет подтверждения |
| Special Portal | Не назначен | pending | — | — | Добавлен по Q-022 |

## История версий

- 2026-12-14: v1 подготовлена по поручению пользователя ([SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md)) вместе с полным пакетом TypeSpec-схем.
- 2026-12-14: v1 закреплена решением проекта (`agreed`, [SRC-020](../../incoming/session/2026-12-14-rfc-signoff-packs-and-audit.md)) и включена в [Пачку 3 на подпись операторам](signoff-packs.md). Позиции операторов — `pending`; уточняющие вопросы `Q-*` оставлены `open`.
- 2026-12-15: уточнено по [SRC-024](../../incoming/session/2026-12-15-q020-q028-decisions.md): сравнение цен и пороги строго по `with_nds` ([Q-027](../questions/Q-027-price-base-with-vat.md)), привязка ставки к `leading_operator` без дубля `participant_operator` ([Q-026](../questions/Q-026-participant-operator-vs-leading.md)), `completed`/`failed` конечны ([Q-024](../questions/Q-024-auction-after-result.md)), равные условия через outbox + аудит `command_results` ([Q-023](../questions/Q-023-equal-conditions-in-bidding.md)), разметка заготовок ([Q-028](../questions/Q-028-agreed-scope.md)), добавлен Special Portal ([Q-022](../questions/Q-022-special-portal-role.md)) и дозапрос `listAuctionEvents` ([Q-020](../questions/Q-020-event-record-recovery.md)).
