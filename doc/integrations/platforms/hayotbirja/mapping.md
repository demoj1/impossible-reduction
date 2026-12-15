# Сопоставление данных Hayotbirja с общим контрактом (`TypeSpec v0.4`)

Статус: сопоставление внешних полей, которые Hayotbirja передаёт и принимает в рамках [общих TypeSpec-схем](../schemas/README.md) ([4 пачки RFC](../../../proposals/signoff-packs.md)). Подробности срезов — в [организациях](formats/organizations.md) и [КТРУ](formats/ktru.md).

| Область обмена | Представление Hayotbirja на границе обмена | Поле общего формата (`TypeSpec`) | Правило преобразования / ограничение | Основание / вопрос |
|---|---|---|---|---|
| Организация | Локальный идентификатор записи (`id`) | `OrganizationRef.source_company_id` (`string`) | Сериализовать строкой вместе с `source_operator = "hayotbirja"`; не использовать как глобальный ключ | [common.tsp](../schemas/common.tsp), [Q-010](../../../questions/Q-010-company-matching.md) |
| Организация | 9-значный ИНН (`inn`) | `OrganizationRef.inn` | Прямой перенос; при филиалах дополняется картой `branches` | [Q-010](../../../questions/Q-010-company-matching.md) |
| Организация | Наименование (`fulltitle` / `title`) | `OrganizationRef.title` | Полное или краткое наименование для отображения | [formats/organizations.md](formats/organizations.md) |
| Организация | Карта филиальных кодов (`branches`) | `OrganizationRef.branches` (`Record<string>`) | Сохранять ключи пространств (в том числе `xt-code`) без потери | [Q-010](../../../questions/Q-010-company-matching.md) |
| Организация | Признак резидентства (`is_resident`) | `OrganizationRef.is_resident` | Опциональный флаг; внешняя проверка резидентства — [Q-015](../../../questions/Q-015-participation-checks.md) | [formats/organizations.md](formats/organizations.md) |
| Классификатор | Строковый код позиции КТРУ | `KtruCode` (`string`) | Единое правило нормализации разделителей согласуется между операторами | [formats/ktru.md](formats/ktru.md), [Q-008](../../../questions/Q-008-allowed-ktru-codes.md) |
| Аукцион | Идентификатор лота мастера | `SpecialAuction.auction_id` (`AuctionId`) | Префиксировать кодом мастера (`"hayotbirja:<id>"`) | [auction.tsp](../schemas/auction.tsp), [Q-007](../../../questions/Q-007-auction-id.md) |
| Аукцион | Цены позиций, ставки и суммы договоров | `PriceMoney` (`without_nds`, `with_nds`, `nds_amount`, `nds_rate` в **тийинах** `Tiyin`) | Передавать строго целыми тийинами (`int64 >= 0`, `1 UZS = 100 тийинов`) | [RFC-010](../../../proposals/RFC-010-money-envelopes-and-actors.md), [ADR-009](../../../adr/ADR-009-money-envelopes-and-actors.md) |
| Задатки и сборы | Блокировки и разблокировки в локальном РКП | `Money { amount: Tiyin, currency: "UZS" }` | Целые тийины; разблокировка проигравшим — после закрытия аукциона, победителю — по завершению/расторжению договора | [RFC-007](../../../proposals/RFC-007-special-auction-state-commands-events.md), [RFC-009](../../../proposals/RFC-009-contract-execution-and-nightly-rating.md), [Q-002](../../../questions/Q-002-collateral.md) |
