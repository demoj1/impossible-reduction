# Неисполненные обязательства по судебным решениям (проверка ст. 36 ЗРУ-684)

Роль в архитектуре: внешняя гос. ИС (БПИ / исполнительное производство) на стороне **ведущего оператора** участника\
Частота проверки по норме: при включении в Long list (`<= 5` р.д.) и далее **ежедневно** ([NC-004#N5](../../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12), [PPT-long-list-recurring-checks](../../requirements/preproject/PPT-long-list-recurring-checks.md))\
Отражение в общем обмене: `LongListRecord.article36_check` (`Article36Ground.unfulfilled_court_decisions`) в [prequalification.tsp](../platforms/schemas/prequalification.tsp) ([RFC-008](../../proposals/RFC-008-prequalification-long-short-list.md))\
Статус внешнего источника: `unknown` (единый государственный API БПИ и формат ответа нормой не закреплены)

## Отражение в модели обмена

1. Ежедневную проверку выполняет **ведущий оператор (`leading_operator`)** поставщика и транслирует результат всем площадкам и на `special_portal` в `LongListRecord.article36_check`.
2. При выявлении неисполненных обязательств по судебным решениям фиксируется `Article36Ground.unfulfilled_court_decisions`.
3. Ошибка доступности внешнего источника не приравнивается к отсутствию задолженности.

## Открытые вопросы

- Какой государственный источник предоставляет сведения БПИ всем операторам и разделяется ли он с налоговой проверкой — пробел 4 [NC-004](../../../concepts/nc-004-long-list.md), [Q-030](../../questions/Q-030-article-36-grounds.md).
- Реакция общеорганизационного статуса `participant_status` (`suspended` vs `excluded`) при выявлении задолженности — [Q-018](../../questions/Q-018-long-list-record-exchange.md).

## Основания

- [NC-004#N5](../../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12) — проверка отсутствия неисполненных обязательств по судебным решениям при включении и ежедневно.
- [PPT-long-list-recurring-checks](../../requirements/preproject/PPT-long-list-recurring-checks.md).
