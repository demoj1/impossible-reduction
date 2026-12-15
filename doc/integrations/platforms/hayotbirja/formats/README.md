# Форматы Hayotbirja для общего обмена

Здесь фиксируются только **внешние форматы данных**, с которыми площадка Hayotbirja выходит в общий межоператорский контракт ([общие TypeSpec-схемы](../../schemas/README.md)). Внутреннее устройство площадки сюда не включается ([AGENTS.md](../../../../../AGENTS.md)).

| Область | Срез данных Hayotbirja | Связь с общим контрактом (`TypeSpec v0.4`) |
|---|---|---|
| Организация и филиалы | [Минимальный срез и филиальные коды `branches`](organizations.md) | Маппится в `OrganizationRef` ([common.tsp](../../schemas/common.tsp)); склейка филиалов — [Q-010](../../../../questions/Q-010-company-matching.md) |
| КТРУ / ЕНКТ | [Представление кодов, типов и локалей](ktru.md) | Строковый `KtruCode`; перечень 83 видов — [Q-008](../../../../questions/Q-008-allowed-ktru-codes.md) |
| Аукцион, ставки, РКП и закрытие | Целевой формат общего обмена | [RFC-007](../../../../proposals/RFC-007-special-auction-state-commands-events.md), [auction.tsp](../../schemas/auction.tsp) |
| Предотбор (Long list, Short list) | Целевой формат общего обмена | [RFC-008](../../../../proposals/RFC-008-prequalification-long-short-list.md), [prequalification.tsp](../../schemas/prequalification.tsp) |
| Договор, этапы и ночной рейтинг | Целевой формат общего обмена | [RFC-009](../../../../proposals/RFC-009-contract-execution-and-nightly-rating.md), [execution-and-rating.tsp](../../schemas/execution-and-rating.tsp) |

Разногласия и открытые параметры — в [общих вопросах](../../../../questions/README.md).
