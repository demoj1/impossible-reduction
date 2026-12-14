# Налоговые сведения (проверка ст. 36 ЗРУ-684)

Роль в архитектуре: внешняя гос. ИС на стороне **ведущего оператора** участника\
Частота проверки по норме: при включении в Long list (`<= 5` р.д.) и далее **ежедневно** ([NC-004#N5](../../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12), [PPT-long-list-recurring-checks](../../requirements/preproject/PPT-long-list-recurring-checks.md))\
Отражение в общем обмене: `LongListRecord.article36_check` (`Article36Ground.tax_debt`) в [prequalification.tsp](../platforms/schemas/prequalification.tsp) ([RFC-008](../../proposals/RFC-008-prequalification-long-short-list.md))\
Статус внешнего источника: `unknown` (конкретный сервис ГНК и пороговые правила в тексте проекта ПКМ не названы)

## Поток данных

1. К государственной налоговой ИС обращается **только текущий ведущий оператор (`leading_operator`)** поставщика — остальным площадкам не нужно дублировать ежедневный опрос по чужим участникам ([PPT-long-list-single-writer](../../requirements/preproject/PPT-long-list-single-writer.md)).
2. Результат ежедневной сверки фиксируется в `article36_check` (`passed`, `checked_at`, `failed_grounds`). При выявлении задолженности ведущий оператор меняет `participant_status` записи Long list (`long_list.status_changed`) и рассылает вебхук остальным операторам и на `special_portal`.

## Что остаётся открытым

- Какая именно государственная ИС и какой критерий задолженности нормативно обязательны — пробел 4 [NC-004](../../../concepts/nc-004-long-list.md) ([вопросы автору нормы](../../../concepts/README.md#вопросы-автору-нормы)).
- Переводить ли `participant_status` при отрицательной ежедневной проверке сразу в `suspended` или `excluded` — [Q-018](../../questions/Q-018-long-list-record-exchange.md).
