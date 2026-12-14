# Неисполненные обязательства по судебным решениям (проверка ст. 36 ЗРУ-684)

Роль в архитектуре: внешняя гос. ИС (исполнительное производство / МИБ) на стороне **ведущего оператора** участника\
Частота проверки по норме: при включении в Long list и далее **ежедневно** ([NC-004#N5](../../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12), [PPT-long-list-recurring-checks](../../requirements/preproject/PPT-long-list-recurring-checks.md))\
Отражение в общем обмене: `LongListRecord.article36_check` (`Article36Ground.unfulfilled_court_decisions`) в [prequalification.tsp](../platforms/schemas/prequalification.tsp) ([RFC-008](../../proposals/RFC-008-prequalification-long-short-list.md))\
Статус внешнего источника: `unknown`

## Поток данных

В действующем аукционе Hayotbirja (`ms_pp`, см. [formats/auction.md](../platforms/hayotbirja/formats/auction.md)) проверка исполнительных производств выполняется при подаче ставки. В целевой модели спецаукциона ежедневную проверку по ст. 36 ведёт **ведущий оператор** поставщика и транслирует её итог всем площадкам в `LongListRecord.article36_check`.

## Что остаётся открытым

Точный государственный источник, виды судебных обязательств и реакция статуса при выявлении записи — пробел 4 [NC-004](../../../concepts/nc-004-long-list.md) и [Q-018](../../questions/Q-018-long-list-record-exchange.md).
