# RFC-007: Статусная модель, команды и события «специального аукциона» (с TypeSpec-схемами)

Статус: draft\
Версия: v1\
Дата: 2026-12-14\
Решение проекта: проектный черновик модели и схем по поручению [SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md); формально в `agreed` пока не переведён\
Опирается на принятые решения: [RFC-004](RFC-004-auction-master.md) ([ADR-007](../adr/ADR-007-auction-master.md)), [RFC-005](RFC-005-command-event-read.md) ([ADR-008](../adr/ADR-008-command-event-read.md)), [RFC-006](RFC-006-https-webhooks.md) ([ADR-006](../adr/ADR-006-https-webhooks.md))\
Уточняет: контур объекта «Закупка / аукцион» из [RFC-003](RFC-003-external-api-by-state.md)\
Формальные схемы: [TypeSpec-спецификация аукциона](../integrations/platforms/schemas/README.md)\
Сквозное руководство: [Полный путь аукциона от создания до закрытия](../integrations/platforms/auction-lifecycle.md)

## Основания

- [SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md) — поручение сравнить действующий аукцион Hayotbirja со спецаукционом, спроектировать статусную модель, команды и события и описать их схемами TypeSpec · прямо.
- [Сравнение аукциона Hayotbirja и спецаукциона](../research/hayotbirja-vs-special-auction.md) — выявленные расхождения с текущим движком `ms_pp` (`reduction`) · см. сравнение.
- [ADR-006](../adr/ADR-006-https-webhooks.md), [ADR-007](../adr/ADR-007-auction-master.md), [ADR-008](../adr/ADR-008-command-event-read.md) — прямой HTTPS + вебхуки, мастер на площадке создания, идемпотентные команды/события с `Idempotency-Key` и обычное `HTTPS GET` чтение · по принятым решениям проекта.
- Пункты разбора нормы: [NC-008#N1](../../concepts/nc-008-announcement.md#N1)–[NC-008#N9](../../concepts/nc-008-announcement.md#N9) (модерация, состав и рассылка объявления, экспозиция `>= 2` р.д.), [NC-009#N1](../../concepts/nc-009-bidding.md#N1)–[NC-009#N10](../../concepts/nc-009-bidding.md#N10) и [NC-009#N14](../../concepts/nc-009-bidding.md#N14) (понижение цены, порог 2 участников, передача ставок в реальном времени, порядок, скрытие участников, рассылка результата), [NC-010#N1](../../concepts/nc-010-fees-collateral.md#N1)–[NC-010#N12](../../concepts/nc-010-fees-collateral.md#N12) (сбор 0,5 %, задаток 3 %, доп. задаток при скидке `>= 20 %`, обмен состоянием задатка, разблокировка).
- Предпроектные требования: [PPT-roles-main-operator-known](../requirements/preproject/PPT-roles-main-operator-known.md), [PPT-exchange-creator-signature](../requirements/preproject/PPT-exchange-creator-signature.md), [PPT-exchange-correction-link](../requirements/preproject/PPT-exchange-correction-link.md), [PPT-exchange-no-home-advantage](../requirements/preproject/PPT-exchange-no-home-advantage.md), [PPT-short-list-admission-check](../requirements/preproject/PPT-short-list-admission-check.md), [PPT-announcement-full-content](../requirements/preproject/PPT-announcement-full-content.md), [PPT-bidding-single-order](../requirements/preproject/PPT-bidding-single-order.md), [PPT-bidding-current-price-shared](../requirements/preproject/PPT-bidding-current-price-shared.md), [PPT-bidding-participant-identity](../requirements/preproject/PPT-bidding-participant-identity.md), [PPT-bidding-result-per-participant](../requirements/preproject/PPT-bidding-result-per-participant.md).

## 1. Статусная модель аукциона

Жизненный цикл делится на **внутренний предпубликационный контур мастера** (не рассылается другим площадкам, пока иное не выбрано в [Q-014](../questions/Q-014-announcement-states.md)) и **общий межоператорский контур** (`AuctionStatus`), видимый всем четырём операторам и специальному порталу.

### 1.1. Внутренние статусы на площадке мастера (`MasterInternalAuctionStatus`)

| Статус | Смысл | Основание |
|---|---|---|
| `draft` | Заказчик формирует объявление, ТЗ и проект договора | По аналогии с `draft` в [аукционе Hayotbirja](../integrations/platforms/hayotbirja/formats/auction.md) |
| `compliance_review` | Предварительная модерация комплаенс-службой заказчика | [NC-008#N1](../../concepts/nc-008-announcement.md#N1) |
| `operator_moderation` | Окончательная модерация основным оператором (срок — 1 р.д.; блок задатка 3 % и сбора 0,5 % заказчика в РКП мастера) | [NC-008#N2](../../concepts/nc-008-announcement.md#N2), [NC-008#N3](../../concepts/nc-008-announcement.md#N3), [NC-010#N5](../../concepts/nc-010-fees-collateral.md#N5) |
| `moderation_rejected` | Возвращено заказчику с причинами отклонения на доработку или удаление | [NC-008#N4](../../concepts/nc-008-announcement.md#N4) |

Успешное завершение `operator_moderation` переводит аукцион в первый межоператорский статус **`announced`** и порождает рассылку `AuctionAnnouncedEvent`.

### 1.2. Межоператорские статусы (`AuctionStatus`)

| Статус | Терминальный | Что означает и зачем выделен отдельно |
|---|---|---|
| `announced` | Нет | **Объявлен (экспозиция до торгов).** Объявление прошло модерацию у мастера и разослано всем операторам ([NC-008#N7](../../concepts/nc-008-announcement.md#N7)). Висит минимум 2 р.д. до открытия торгов ([NC-008#N6](../../concepts/nc-008-announcement.md#N6)). Операторы принимают у своих участников обеспечение и могут сообщать его статус мастеру; ценовые предложения ещё **не** принимаются |
| `bidding` | Нет | **Торги идут.** Окно приёма ставок открыто (`bidding_starts_at <= now < effective_ends_at`). Мастер принимает `SubmitBidCommand` от всех операторов, ведёт единый порядок ставок и рассылает `AuctionBidAcceptedEvent` с новой наименьшей ценой без раскрытия наименований участников ([NC-009#N14](../../concepts/nc-009-bidding.md#N14)) |
| `paused` | Нет | **Пауза / приостановка.** Временная остановка таймера торгов (ночное/нерабочее окно при переносе переторжки по опыту `wait` в Hayotbirja либо административная приостановка по жалобе/предписанию по опыту `freeze`). Ставки не принимаются до возврата в `bidding` или отмены в `cancelled` *(проектное предложение; правила часов и пауз — [Q-001](../questions/Q-001-bid-authority.md), [Q-019](../questions/Q-019-time-and-deadlines.md))* |
| `closing` | Нет | **Подведение итогов.** Приём новых ставок закрыт по наступлении `effective_ends_at`, мастер атомарно финализирует книгу ставок, проверяет порог `>= 2` уникальных участников ([NC-009#N2](../../concepts/nc-009-bidding.md#N2)) и формирует итоговый протокол |
| `completed` | **Да** | **Состоялся.** Ценовые предложения подали `>= 2` участников; определён победитель (`winner`) и итоговая цена ([NC-009#N8](../../concepts/nc-009-bidding.md#N8), [NC-009#N9](../../concepts/nc-009-bidding.md#N9)). Имена раскрываются; не-победителям разблокируются задатки ([NC-010#N8](../../concepts/nc-010-fees-collateral.md#N8)), у победителя задаток удерживается до исполнения/расторжения договора ([NC-010#N9](../../concepts/nc-010-fees-collateral.md#N9)) |
| `failed` | **Да** | **Не состоялся.** К моменту закрытия принятые ставки есть менее чем от двух участников (`0` или `1` участник, [NC-009#N2](../../concepts/nc-009-bidding.md#N2)). Победитель не определяется; все заблокированные задатки участников освобождаются |
| `cancelled` | **Да** | **Отменён.** Аукцион отменён мастером по решению заказчика или предписанию уполномоченного органа до подведения итогов ([Q-014](../questions/Q-014-announcement-states.md)); все задатки освобождаются |

### 1.3. Граф межоператорских переходов

```
(модерация у мастера пройдена)
              │
              ▼
          announced ──────────────────────(CancelAuction)─────────────────────┐
              │                                                               │
      (StartBidding по расписанию)                                            │
              ▼                                                               ▼
           bidding ◄──(ResumeAuction)──► paused ──(CancelAuction)──────► cancelled
              │                            ▲
              ├──────(CancelAuction)───────┴──────────────────────────────────┘
              │
      (CloseBidding по effective_ends_at)
              ▼
           closing
           │     │
 (≥2 уч.)  │     │ (<2 уч.)
           ▼     ▼
     completed  failed
```

## 2. Команды и их доступность по статусам

Разделяем **межоператорские команды** (`PeerCommand` — внешний оператор отправляет `HTTPS POST` мастеру с `Idempotency-Key` по [ADR-006](../adr/ADR-006-https-webhooks.md) и [ADR-008](../adr/ADR-008-command-event-read.md)) и **локальные команды жизненного цикла мастера** (`MasterLifecycleCommand` — выполняются самим мастером по действию заказчика/модератора/таймера и порождают межоператорские вебхук-события).

### 2.1. Межоператорские команды к мастеру (`HTTPS POST` от оператора участника)

| Команда (TypeSpec-модель) | `type` в конверте | Допустимые `AuctionStatus` | Кто отправляет | Условия принятия мастером | Переход статуса / порождаемые события |
|---|---|---|---|---|---|
| `ReportCollateralStatusCommand` | `auction.report_collateral_status` | `announced`, `bidding` | Оператор участника | Участник есть в Short list по коду закупки; подпись оператора валидна; сумма покрывает 3 % + сбор 0,5 % (и доп. задаток при необходимости) · [NC-010#N6](../../concepts/nc-010-fees-collateral.md#N6), [NC-010#N10](../../concepts/nc-010-fees-collateral.md#N10), [Q-002](../questions/Q-002-collateral.md) | Статус аукциона не меняется; порождает `AuctionCollateralStatusReportedEvent` |
| `SubmitBidCommand` | `auction.submit_bid` | **Только `bidding`** | Оператор участника | 1) Аукцион в `bidding` и `now < effective_ends_at`; 2) участник в Short list ([PPT-short-list-admission-check](../requirements/preproject/PPT-short-list-admission-check.md)); 3) `bid_amount` ниже текущей наименьшей цены ([NC-009#N5](../../concepts/nc-009-bidding.md#N5); нюанс равных цен и шага — [Q-001](../questions/Q-001-bid-authority.md)); 4) подтверждён базовый задаток 3 %, а при `bid_amount <= 0.8 * start_price` — и доп. задаток ([NC-010#N7](../../concepts/nc-010-fees-collateral.md#N7), [NC-010#N11](../../concepts/nc-010-fees-collateral.md#N11), [Q-002](../questions/Q-002-collateral.md)); 5) валидны ЭЦП участника и подпись оператора | Остаётся `bidding`; увеличивает `state_version`, порождает `AuctionBidAcceptedEvent` (и `AuctionBiddingExtendedEvent`, если сработало правило переторжки) |
| `ReleaseCollateralLockCommand` *(кандидат `?`, [Q-002](../questions/Q-002-collateral.md))* | `auction.release_collateral_lock` | `announced`, `bidding` | Оператор участника | Участник **не** подавал ставок (либо не является лидером — по решению [Q-002](../questions/Q-002-collateral.md) о досрочном выходе из предблокировки по аналогии с `disable_fast_participantion_reduction`) | Статус аукциона не меняется; освобождает учётную запись предблокировки и порождает `AuctionCollateralStatusReportedEvent` (`released`) |

Отказ по бизнес-правилу (`BidRejectionReason` / `CommandError`) возвращается отправителю как результат команды (`status: "rejected"`) и сохраняется за тем же `Idempotency-Key`; в публичное событие для остальных площадок отклонённая попытка ставки не превращается · по [exchange.md](../integrations/platforms/exchange.md).

### 2.2. Команды жизненного цикла на стороне мастера (источники событий)

| Команда мастера (TypeSpec-модель) | `type` | Из статуса → В статус | Инициатор у мастера | Порождаемое межоператорское событие |
|---|---|---|---|---|
| `AnnounceAuctionCommand` | `master.auction.announce` | `(operator_moderation)` → `announced` | Модератор мастера (после блокировки 3 % + 0,5 % заказчика и проверки `>= 2` р.д. до старта) | `AuctionAnnouncedEvent` |
| `UpdateAnnouncementCommand` *(кандидат `?`, [Q-014](../questions/Q-014-announcement-states.md))* | `master.auction.update_announcement` | `announced` → `announced` | Заказчик + модератор мастера (исправление новой записью) | `AuctionAnnouncementUpdatedEvent` |
| `StartBiddingCommand` | `master.auction.start_bidding` | `announced` → `bidding` | Таймер мастера при наступлении `bidding_starts_at` | `AuctionBiddingStartedEvent` |
| `PauseAuctionCommand` *(кандидат `?`, [Q-001](../questions/Q-001-bid-authority.md), [Q-019](../questions/Q-019-time-and-deadlines.md))* | `master.auction.pause` | `bidding` → `paused` | Таймер окончания рабочего окна либо уполномоченный администратор по предписанию | `AuctionPausedEvent` |
| `ResumeAuctionCommand` *(кандидат `?`)* | `master.auction.resume` | `paused` → `bidding` | Таймер начала рабочего окна либо снятие заморозки | `AuctionResumedEvent` |
| `CloseBiddingCommand` | `master.auction.close_bidding` | `bidding` → `closing` → `completed` / `failed` | Таймер мастера по `effective_ends_at` | `AuctionClosingStartedEvent`, затем `AuctionCompletedEvent` (`>= 2` уч.) или `AuctionFailedEvent` (`< 2` уч.) |
| `CancelAuctionCommand` *(кандидат `?`, [Q-014](../questions/Q-014-announcement-states.md))* | `master.auction.cancel` | `announced` / `bidding` / `paused` → `cancelled` | Заказчик с ЭЦП или предписание органа контроля | `AuctionCancelledEvent` |

## 3. Каталог межоператорских событий (вебхуки `HTTPS POST`)

Каждое событие упаковывается в `EventEnvelope<TPayload>` с уникальным `idempotency_key` (и заголовком `Idempotency-Key`), монотонным номером версии аукциона `state_version`, ссылкой `causation_id` на породившую команду и ЭЦП создавшего оператора (`OperatorSignature`, [PPT-exchange-creator-signature](../requirements/preproject/PPT-exchange-creator-signature.md)). Копия записи об обмене передаётся на специальный информационный портал ([NC-003#N2](../../concepts/nc-003-data-exchange-portal.md#N2)).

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
- **`PriceMoney` (`{ currency, without_nds, with_nds, nds_amount, nds_rate }`)** — все цены позиций, стартовая цена, ставка участника, текущая наименьшая цена и финальная цена договора (`nds_amount` и `nds_rate` равны `null` для операций/участников без НДС; инвариант `with_nds == without_nds + (nds_amount ?? 0)`). База сравнения ставок мастером (`without_nds` или `with_nds`) фиксируется отдельно в [Q-001](../questions/Q-001-bid-authority.md).

В соответствии с [ADR-008](../adr/ADR-008-command-event-read.md):

- `GET /v1/auctions` — каталог объявленных аукционов мастера с фильтрацией по статусу, коду КТРУ и пагинацией;
- `GET /v1/auctions/{auctionId}` — актуальный снимок `SpecialAuction` с текущим `state_version` (для прямого чтения по [RFC-001](RFC-001-auction-state.md) и восстановления после пропуска вебхуков);
- `GET /v1/auctions/{auctionId}/bids` — обезличенная лента принятых ставок во время `bidding` и раскрытая — после `completed`;
- `GET /v1/operations/{idempotencyKey}` — статус (`accepted | processing | succeeded | rejected`) и результат ранее отправленной команды или вебхука.

## 5. Связь с открытыми вопросами (что схема параметризует, но не закрывает сама)

| Вопрос | Как отражён в TypeSpec-схемах |
|---|---|
| [Q-001](../questions/Q-001-bid-authority.md) | В `SubmitBidCommand` и `BidRejectionReason` заложены коды для шага, равных цен и переторжки; выбор точного бизнес-правила остаётся за Q-001 |
| [Q-002](../questions/Q-002-collateral.md) | Поддержаны оба варианта подтверждения обеспечения: предварительный `ReportCollateralStatusCommand` и ссылка `collateral_lock_ref` внутри `SubmitBidCommand` |
| [Q-007](../questions/Q-007-auction-id.md) | `AuctionId` описан строковым скаляром с примером композитного формата (`<master>:<local_id>`); окончательный шаблон закрепит Q-007 |
| [Q-010](../questions/Q-010-company-matching.md) | `OrganizationRef` передаёт `inn` вместе с картой филиальных кодов `branches` и локальным ID источника, не сводя компанию к одному ИНН |
| [Q-012](../questions/Q-012-operation-delivery.md) | Конверты `CommandEnvelope` / `EventEnvelope`, HTTP-заголовок `Idempotency-Key` и `state_version` типизированы; TTL и расписание ретраев остаются в Q-012 |
| [Q-013](../questions/Q-013-shortlist-code-participation.md) | В аукционе и ставке передаются `ktru_codes` и `shortlist_admission_ref` |
| [Q-014](../questions/Q-014-announcement-states.md) | Предпубликационные статусы оставлены внутренними у мастера, а `UpdateAnnouncement` и `CancelAuction` выделены явно |

## Позиции операторов по v1

| Оператор | Представитель | Позиция | Версия | Дата | Основание / замечание |
|---|---|---|---|---|---|
| UZEX | Не назначен | pending | — | — | Нет подтверждения |
| EBIRJA | Не назначен | pending | — | — | Нет подтверждения |
| Hayotbirja | Не назначен | pending | — | — | Нет подтверждения |
| Cooperation | Не назначен | pending | — | — | Нет подтверждения |

## История версий

- 2026-12-14: v1 подготовлена в статусе `draft` по поручению пользователя ([SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md)) вместе с полным пакетом TypeSpec-схем.
