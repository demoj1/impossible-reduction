# Форматы Hayotbirja

Здесь фиксируются **фактические внутренние форматы** сервисов Hayotbirja (`tpro`), отдельно от целевого межоператорского контракта в [общих TypeSpec-схемах](../../schemas/README.md).

| Область | Фактическое состояние в Hayotbirja (`tpro`) | Связь с общим контрактом (`TypeSpec v0.3`) |
|---|---|---|
| Организация и филиалы | [Описано по `ms_company` и тестовой БД](organizations.md) | Маппится в `OrganizationRef` ([common.tsp](../../schemas/common.tsp)); склейка филиалов — [Q-010](../../../../questions/Q-010-company-matching.md) |
| КТРУ / ЕНКТ | [Описано по `ms_integration` и `ms_dict`](ktru.md) | Строковый `KtruCode`; перечень 83 видов — [Q-008](../../../../questions/Q-008-allowed-ktru-codes.md) |
| Аукцион, ставки, РКП и закрытие | [Описан действующий `reduction` (`ms_pp`)](auction.md) | Расхождения разобраны в [сравнении](../../../../research/hayotbirja-vs-special-auction.md); целевой контракт — [RFC-007](../../../../proposals/RFC-007-special-auction-state-commands-events.md) |
| Предотбор (Long list, Short list) | В `ms_pp` есть только корпоративный `purchase_channel` одного заказчика | Новый контур по [RFC-008](../../../../proposals/RFC-008-prequalification-long-short-list.md) ([prequalification.tsp](../../schemas/prequalification.tsp)) |
| Договор, этапы и ночной рейтинг | Локальный формат `ms_contract` ещё не выгружен в эту папку | Целевой межоператорский формат закреплён в [RFC-009](../../../../proposals/RFC-009-contract-execution-and-nightly-rating.md) ([execution-and-rating.tsp](../../schemas/execution-and-rating.tsp)) |

Разногласия и открытые параметры — в [общих вопросах](../../../../questions/README.md).
