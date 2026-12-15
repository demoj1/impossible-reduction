# Сведения о банкротстве (проверка ст. 36 ЗРУ-684)

Роль в архитектуре: внешняя гос. ИС на стороне **ведущего оператора** участника\
Частота проверки по норме: при включении в Long list (`<= 5` р.д.) и далее **ежедневно** ([NC-004#N5](../../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12), [PPT-long-list-recurring-checks](../../requirements/preproject/PPT-long-list-recurring-checks.md))\
Отражение в общем обмене: `LongListRecord.article36_check` (`Article36Ground.bankruptcy`) в [prequalification.tsp](../platforms/schemas/prequalification.tsp) ([RFC-008](../../proposals/RFC-008-prequalification-long-short-list.md))\
Статус внешнего источника: `unknown` (единый государственный реестр банкротств и правила сопоставления статусов нормой не закреплены)

## Отражение в модели обмена

1. Ежедневную проверку выполняет **ведущий оператор (`leading_operator`)** поставщика ([PPT-long-list-single-writer](../../requirements/preproject/PPT-long-list-single-writer.md)).
2. При выявлении состояния банкротства ведущий оператор фиксирует `Article36Ground.bankruptcy` в `LongListRecord.article36_check`, обновляет `participant_status` и рассылает событие `long_list.status_changed`.

## Открытые вопросы

- Какой государственный источник является каноническим для проверки банкротства юридических лиц и индивидуальных предпринимателей — пробел 4 [NC-004](../../../concepts/nc-004-long-list.md) ([вопросы автору нормы](../../../concepts/README.md#вопросы-автору-нормы)).
- Реакция статуса Long list (`suspended` vs `excluded`) — [Q-018](../../questions/Q-018-long-list-record-exchange.md).

## Основания

- [NC-004#N5](../../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12) — проверка отсутствия процедуры банкротства при включении и ежедневно.
- [PPT-long-list-recurring-checks](../../requirements/preproject/PPT-long-list-recurring-checks.md).
