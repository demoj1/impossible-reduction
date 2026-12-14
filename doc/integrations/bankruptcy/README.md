# Сведения о банкротстве (проверка ст. 36 ЗРУ-684)

Роль в архитектуре: внешняя гос. ИС на стороне **ведущего оператора** участника\
Частота проверки по норме: при включении в Long list и далее **ежедневно** ([NC-004#N5](../../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12), [PPT-long-list-recurring-checks](../../requirements/preproject/PPT-long-list-recurring-checks.md))\
Отражение в общем обмене: `LongListRecord.article36_check` (`Article36Ground.bankruptcy`) в [prequalification.tsp](../platforms/schemas/prequalification.tsp) ([RFC-008](../../proposals/RFC-008-prequalification-long-short-list.md))\
Статус внешнего источника: `unknown`

## Поток данных

Ведущий оператор (`leading_operator`) проверяет отсутствие процедур банкротства/неплатёжеспособности участника и публикует результат в `article36_check` записи `LongListRecord`, управляя общеорганизационным статусом `participant_status`.

## Что остаётся открытым

Конкретный государственный реестр и перечень стадий неплатёжеспособности в тексте проекта ПКМ не названы — пробел 4 [NC-004](../../../concepts/nc-004-long-list.md); реакция статуса (`suspended` vs `excluded`) — [Q-018](../../questions/Q-018-long-list-record-exchange.md).
