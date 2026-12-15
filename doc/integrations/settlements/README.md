# Расчётный контур / РКП — задатки и комиссионные сборы

Роль в архитектуре: локальная расчётно-клиринговая палата (РКП) у каждого оператора + межоператорское подтверждение блокировок по HTTPS\
Данные на общем проводе: `known` — денежный тип `Money` в целых тийинах (`Tiyin`), `ReportCollateralStatusCommand`, `AuctionCollateralStatusReportedEvent`, исходы `ParticipantOutcome` и сигнал `collateral_release_eligible` ([RFC-007](../../proposals/RFC-007-special-auction-state-commands-events.md), [RFC-009](../../proposals/RFC-009-contract-execution-and-nightly-rating.md), [RFC-010](../../proposals/RFC-010-money-envelopes-and-actors.md))

## Как работает клиринг между площадками

1. **Деньги остаются в РКП оператора своей стороны:** заказчик блокирует сбор `0,5 %` и задаток `3 %` в РКП мастер-оператора до публикации объявления ([NC-010#N5](../../../concepts/nc-010-fees-collateral.md#N5)), а каждый участник блокирует сбор `0,5 %`, задаток `3 %` и (при снижении цены на `20 %` и более) дополнительный задаток в РКП **своего** выбранного оператора ([NC-010#N6](../../../concepts/nc-010-fees-collateral.md#N6), [NC-010#N7](../../../concepts/nc-010-fees-collateral.md#N7), [NC-010#N11](../../../concepts/nc-010-fees-collateral.md#N11)).
2. **Подтверждение мастеру без распределённой транзакции:** оператор участника подтверждает мастеру аукциона покрытый порог цены ставки `covered_min_bid_price` командой `ReportCollateralStatusCommand` и ссылкой `collateral_lock_ref` в `SubmitBidCommand` ([NC-010#N10](../../../concepts/nc-010-fees-collateral.md#N10)).
3. **Разблокировка по событиям жизненного цикла:**
   - при `auction.failed`, `auction.cancelled` и для всех не-победителей при `auction.completed` (`collateral_action = "release"`) оператор участника освобождает задаток сразу после завершения торгов ([NC-010#N8](../../../concepts/nc-010-fees-collateral.md#N8));
   - у победителя (`collateral_action = "hold_until_contract_end"`) задаток удерживается его оператором до получения `contract.completed` или `contract.terminated` ([NC-010#N9](../../../concepts/nc-010-fees-collateral.md#N9), [PPT-collateral-release-trigger](../../requirements/preproject/PPT-collateral-release-trigger.md)).

## Минимальные требования к границе локального РКП и модели обмена

Чтобы локальный РКП любой площадки корректно стыковался с межоператорским контрактом:
- каждая операция блокировки/разблокировки имеет идемпотентный идентификатор (UUID), на который ссылается `collateral_lock_ref` в общих командах и событиях;
- суммы на общем проводе всегда передаются через `Money` в целых тийинах (`Tiyin`, `int64 >= 0`), даже если внутренний РКП площадки оперирует сумами;
- локальный РКП должен однозначно различать исходы `выполнено`, `недостаточно средств` и `повтор операции` до отправки подтверждения мастеру аукциона.

## Открытые вопросы

- [Q-002](../../questions/Q-002-collateral.md) — точный момент внесения доп. задатка и допустимость досрочной разблокировки предблокировки до закрытия торгов.
- [Q-017](../../questions/Q-017-interoperator-settlements.md) — регламент перечисления `10 %` комиссионного сбора Агентству на содержание спецпортала ([NC-010#N3](../../../concepts/nc-010-fees-collateral.md#N3)) и взаиморасчётов при удержании задатка нарушившего обязательства участника.

## Основания

- [NC-010#N1](../../../concepts/nc-010-fees-collateral.md#N1)–[NC-010#N11](../../../concepts/nc-010-fees-collateral.md#N11) — сборы `0,5 %`, задаток `3 %`, доп. задаток при снижении `>= 20 %`, удержание и разблокировка.
- [PPT-collateral-release-trigger](../../requirements/preproject/PPT-collateral-release-trigger.md), [RFC-007](../../proposals/RFC-007-special-auction-state-commands-events.md), [RFC-009](../../proposals/RFC-009-contract-execution-and-nightly-rating.md), [RFC-010](../../proposals/RFC-010-money-envelopes-and-actors.md).
