# Налоговые сведения (проверка ст. 36 ЗРУ-684)

Роль в архитектуре: внешняя гос. ИС на стороне **ведущего оператора** участника\
Частота проверки по норме: при включении в Long list (`<= 5` р.д.) и далее **ежедневно** ([NC-004#N5](../../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12), [PPT-long-list-recurring-checks](../../requirements/preproject/PPT-long-list-recurring-checks.md))\
Отражение в общем обмене: `LongListRecord.article36_check` (`Article36Ground.tax_debt`) в [prequalification.tsp](../platforms/schemas/prequalification.tsp) ([RFC-008](../../proposals/RFC-008-prequalification-long-short-list.md))\
Статус внешнего источника: `unknown` (единый государственный API и формат ответа нормой не закреплены)

## Отражение в модели обмена

1. К внешнему государственному источнику обращается **только текущий ведущий оператор (`leading_operator`)** поставщика — остальным площадкам не нужно дублировать ежедневный опрос по чужим участникам ([PPT-long-list-single-writer](../../requirements/preproject/PPT-long-list-single-writer.md)).
2. Результат проверки фиксируется в `LongListRecord.article36_check` (`passed`, `checked_at`, `failed_grounds` со значением `Article36Ground.tax_debt`) и реплицируется всем операторам и на `special_portal`.
3. Техническая ошибка опроса внешнего источника не должна трактоваться как положительное прохождение проверки (`passed = true`).

## Открытые вопросы

- Какой государственный источник и формат ответа используются всеми операторами для проверки налоговой задолженности — пробел 4 [NC-004](../../../concepts/nc-004-long-list.md) ([вопросы автору нормы](../../../concepts/README.md#вопросы-автору-нормы)).
- Требуется ли учитывать в схеме сводный ответ «налоговая и/или судебная задолженность» при отсутствии раздельных источников — [Q-030](../../questions/Q-030-article-36-grounds.md).
- Переводить ли `participant_status` при отрицательной ежедневной проверке в `suspended` или `excluded` — [Q-018](../../questions/Q-018-long-list-record-exchange.md).

## Основания

- [NC-004#N5](../../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12) — проверка отсутствия налоговой задолженности при включении и ежедневно.
- [PPT-long-list-recurring-checks](../../requirements/preproject/PPT-long-list-recurring-checks.md), [PPT-long-list-single-writer](../../requirements/preproject/PPT-long-list-single-writer.md).
