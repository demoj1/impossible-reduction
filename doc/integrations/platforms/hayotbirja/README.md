# Hayotbirja

Статус сбора: по локальному коду `tpro` описаны действующий движок аукциона `reduction` (`ms_pp`), справочник КТРУ и минимальный срез реестра организаций (`ms_company`), а также подготовлено сопоставление с общим TypeSpec-контрактом `v0.3`. Представитель — в [реестре участников](../../../participants.md).

- [Форматы данных и сообщений площадки](formats/README.md):
  - [Действующий аукцион `reduction` (`ms_pp`)](formats/auction.md) и его [сравнение со спецаукционом](../../../research/hayotbirja-vs-special-auction.md);
  - [Организации (`ms_company`): поля и `branches`](formats/organizations.md) ([Q-010](../../../questions/Q-010-company-matching.md));
  - [КТРУ / ЕНКТ (`ms_integration`, `ms_dict`)](formats/ktru.md) ([Q-008](../../../questions/Q-008-allowed-ktru-codes.md)).
- [Сопоставление полей Hayotbirja с общими TypeSpec-схемами](mapping.md) ([общие TypeSpec-схемы](../schemas/README.md)).
- [Машиночитаемые схемы площадки](schemas/README.md) и [примеры](examples/README.md).
- [Транспорт и параметры стенда](transport.md).
- [Входящие наблюдения и SQL](../../../../incoming/platforms/hayotbirja/README.md).
- [Пачки RFC на подпись](../../../proposals/signoff-packs.md) и [общие вопросы](../../../questions/README.md).
