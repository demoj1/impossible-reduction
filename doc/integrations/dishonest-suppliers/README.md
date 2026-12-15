# Единый реестр недобросовестных исполнителей (проверка ст. 36 ЗРУ-684)

Роль в архитектуре: внешний гос. реестр на стороне **ведущего оператора** участника\
Частота проверки по норме: при включении в Long list (`<= 5` р.д.) и далее **ежедневно** ([NC-004#N5](../../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12), [PPT-long-list-recurring-checks](../../requirements/preproject/PPT-long-list-recurring-checks.md))\
Отражение в общем обмене: `LongListRecord.article36_check` (`Article36Ground.dishonest_executor_registry`) в [prequalification.tsp](../platforms/schemas/prequalification.tsp) ([RFC-008](../../proposals/RFC-008-prequalification-long-short-list.md))\
Статус внешнего источника: `unknown` (единый технический протокол доступа к ЕРНИ для всех четырёх операторов требует подтверждения)

## Отражение в модели обмена

1. Ведущий оператор (`leading_operator`) проверяет отсутствие участника в Едином реестре недобросовестных исполнителей по `OrganizationRef.inn` (с учётом срока действия и досрочного исключения).
2. При наличии действующего включения в реестр ведущий оператор выставляет `Article36Ground.dishonest_executor_registry` в `LongListRecord.article36_check` и публикует смену `participant_status` событием `long_list.status_changed`, что блокирует допуск участника по всем кодам КТРУ.
3. При сопоставлении филиальных структур с общим ИНН применяется единое правило из [Q-010](../../questions/Q-010-company-matching.md).

## Открытые вопросы

- Единый источник и формат синхронизации ЕРНИ для всех операторов — пробел 4 [NC-004](../../../concepts/nc-004-long-list.md).
- Порядок исключения из Short list при попадании в ЕРНИ зависит от отсутствующего приложения 7 ([Q-005](../../questions/Q-005-sources.md)) и правил перехода статуса Long list ([Q-018](../../questions/Q-018-long-list-record-exchange.md)).

## Основания

- [NC-004#N5](../../../concepts/nc-004-long-list.md#N5), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12) — проверка отсутствия в Едином реестре недобросовестных исполнителей при включении и ежедневно.
- [PPT-long-list-recurring-checks](../../requirements/preproject/PPT-long-list-recurring-checks.md).
