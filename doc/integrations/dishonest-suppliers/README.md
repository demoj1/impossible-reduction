# Единый реестр недобросовестных исполнителей (проверка ст. 36 ЗРУ-684)

Роль в архитектуре: внешняя гос. ИС на стороне **ведущего оператора** участника\
Частота проверки по норме: при включении в Long list и далее **ежедневно** ([NC-004#N5](../../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12), [PPT-long-list-recurring-checks](../../requirements/preproject/PPT-long-list-recurring-checks.md))\
Отражение в общем обмене: `LongListRecord.article36_check` (`Article36Ground.dishonest_executor_registry`) в [prequalification.tsp](../platforms/schemas/prequalification.tsp) ([RFC-008](../../proposals/RFC-008-prequalification-long-short-list.md))\
Статус внешнего источника: `unknown` (единый регламентный источник проверки для Long list в проекте ПКМ не детализирован)

## Поток данных

Ведущий оператор (`leading_operator`) ежедневно проверяет отсутствие участника в Едином реестре недобросовестных исполнителей и при попадании в реестр обновляет `participant_status` записи `LongListRecord` событием `long_list.status_changed`, что блокирует допуск участника по всем кодам КТРУ.

## Что остаётся открытым

Порядок исключения из Short list при попадании в ЕРНИ зависит от отсутствующего приложения 7 ([Q-005](../../questions/Q-005-sources.md)) и правил статуса Long list ([Q-018](../../questions/Q-018-long-list-record-exchange.md)).
