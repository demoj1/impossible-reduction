# Реестр организаций и филиалов

Роль в архитектуре: идентификация заказчиков (перечень 21 предприятия) и поставщиков между 4 площадками и спецпорталом\
Данные на общем проводе: `OrganizationRef` в [common.tsp](../platforms/schemas/common.tsp) ([RFC-010](../../proposals/RFC-010-money-envelopes-and-actors.md))\
Фактические данные Hayotbirja: `known` — [formats/organizations.md](../platforms/hayotbirja/formats/organizations.md)

## Как устроено в модели обмена

- Организация является общей предметной сущностью и не принадлежит одному оператору ([ADR-001](../../adr/ADR-001-central-portal.md)).
- Поскольку одного 9-значного ИНН (`inn`) недостаточно для различения головной компании и её филиалов, во всех командах и событиях передаётся структура `OrganizationRef`: `inn`, `source_operator`, `source_company_id`, карта филиальных кодов `branches` (`xt-code`, `gnk-code`, `isugf-code`), `title` и `is_resident?`.
- На стороне Hayotbirja локальный реестр `ms_company` обновляет реквизиты из ГНК (`update_company_info_from_gnk/3`); подробный разбор полей и ограничений — в [formats/organizations.md](../platforms/hayotbirja/formats/organizations.md).

## Открытые вопросы

- [Q-010](../../questions/Q-010-company-matching.md) — единый ключ сопоставления филиалов между площадками и уровень агрегации (`головная организация` vs `филиал`) для Long list, Short list и рейтинга.
- [Q-015](../../questions/Q-015-participation-checks.md) — кто и по какому справочнику проверяет принадлежность заказчика к перечню 21 предприятия ([NC-001#N6](../../../concepts/nc-001-scope.md#N6)) и резидентство поставщика ([NC-001#N11](../../../concepts/nc-001-scope.md#N11)).
