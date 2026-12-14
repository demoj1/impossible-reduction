# Лицензии и разрешительные документы

Роль в архитектуре: внешние гос. реестры лицензий на стороне **ведущего оператора** участника\
Частота проверки по норме: при включении по коду КТРУ и далее **ежедневно** (по направлениям, где требуется лицензия/разрешение; [NC-004#N6](../../../concepts/nc-004-long-list.md#N6), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12))\
Отражение в общем обмене: `LongListCodeQualification.licenses` (`ConfirmedLicenseSummary[]`) и индивидуальный `code_status` по коду КТРУ в [prequalification.tsp](../platforms/schemas/prequalification.tsp) ([RFC-008](../../proposals/RFC-008-prequalification-long-short-list.md))\
Статус внешнего источника: `unknown`

## Поток данных

1. Ведущий оператор подтверждает наличие и срок действия лицензий/разрешений отдельно по каждому заявленному `ktru_code` (`licenses_required`, `ConfirmedLicenseSummary`, `licenses_checked_at`).
2. Благодаря двухуровневому статусу ([SRC-018](../../../incoming/session/2026-12-14-prequalification-lists-design.md)) истечение лицензии по одному коду КТРУ переводит в `suspended`/`excluded` только `code_status` этого направления, не блокируя остальные коды поставщика.

## Что остаётся открытым

Нормативный справочник «какой код КТРУ из 83 видов требует какой лицензии и в какой гос. ИС проверяется» в проекте ПКМ отсутствует — пробел 4 [NC-004](../../../concepts/nc-004-long-list.md) и [Q-008](../../questions/Q-008-allowed-ktru-codes.md).
