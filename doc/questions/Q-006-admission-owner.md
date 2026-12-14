# Q-006: Владение допуском при нескольких мини-ЦП

Статус: agreed\
Создан: 2026-12-10\
Решение проекта: принято — Дмитрий Дубина, 2026-12-14 ([SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md))\
Кому адресован: UZEX, EBIRJA, Hayotbirja, Cooperation

## Вопрос

Мастерство аукциона распределено по площадкам. Кто ведёт оригинал допуска и распространяет изменения: единый источник или один из мини-ЦП? Ранее предполагался единый ЦП; новое правило допуска не согласовано.

Источник: [беседа](../../incoming/session/2026-12-10.md).

## Решение проекта (v1, принято 2026-12-14)

1. Оригинал **Short list** (в разрезе `участник × код классификатора`) и **кабинет комиссии** ведутся на едином внешнем **специальном информационном портале** (`special_portal`), а не распределяются между мини-ЦП отдельных операторов · по [NC-007#N4](../../concepts/nc-007-short-list-commission.md#N4), [NC-007#N11](../../concepts/nc-007-short-list-commission.md#N11), [NC-007#N12](../../concepts/nc-007-short-list-commission.md#N12) и решению проекта [SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md).
2. Специальный портал выступает отдельным системным узлом общего обмена: рассылает всем четырём операторам вебхуки об открытии сессий комиссии, опубликованных решениях комиссии ([NC-007#N15](../../concepts/nc-007-short-list-commission.md#N15), [PPT-short-list-decision-intake](../requirements/preproject/PPT-short-list-decision-intake.md)) и изменениях записей допуска Short list, а также предоставляет `HTTPS GET` для чтения и сверки снимков.
3. Операторы поддерживают локальное представление Short list по событиям специального портала для быстрой проверки права участия и приёма ставок ([PPT-short-list-admission-check](../requirements/preproject/PPT-short-list-admission-check.md)) и направляют на специальный портал команды подачи дополнительных справок в кабинет комиссии ([NC-007#N19](../../concepts/nc-007-short-list-commission.md#N19)) и возражений участников ([NC-007#N33](../../concepts/nc-007-short-list-commission.md#N33); детали приложения 7 открыты в [Q-005](Q-005-sources.md)).

## Уточнение по первоисточнику, 2026-12-10

По разбору проекта ПКМ Short list ведётся на специальном портале ([NC-007#N4](../../concepts/nc-007-short-list-commission.md#N4)); там же работает комиссия ([NC-007#N11](../../concepts/nc-007-short-list-commission.md#N11), [NC-007#N12](../../concepts/nc-007-short-list-commission.md#N12)), и оттуда её решения передаются всем операторам ([NC-007#N15](../../concepts/nc-007-short-list-commission.md#N15)) · по указанным пунктам. Локальные мини-ЦП для торгов не означают распределённую выдачу допуска. Нужно согласовать отражение этой отдельной роли в архитектуре; приложение 7 отсутствует.

Источник: [SRC-004](../../incoming/regulation/2026-11-10/qaror-loyihasi.pdf); [подробная сверка](../research/pkm-2026-11-10.md). Позиции операторов остаются pending.

## Позиции операторов

Версия решения: v1 (принята проектом 2026-12-14, [SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md)).
[Операторы](../participants.md) подключаются по мере работы; строка pending решению не мешает.

| Оператор | Представитель | Позиция | Версия | Дата | Основание / замечание |
|---|---|---|---|---|---|
| UZEX | Не назначен | pending | — | — | Нет подтверждения |
| EBIRJA | Не назначен | pending | — | — | Нет подтверждения |
| Hayotbirja | Не назначен | pending | — | — | Нет подтверждения |
| Cooperation | Не назначен | pending | — | — | Нет подтверждения |

## Применение решения

Отражено в [RFC-008](../proposals/RFC-008-prequalification-long-short-list.md), сквозном руководстве [prequalification-lifecycle.md](../integrations/platforms/prequalification-lifecycle.md) и [TypeSpec-схемах](../integrations/platforms/schemas/README.md). Вопрос остаётся в статусе `agreed` до завершения общей ревизии исторических формулировок `ADR-001` и `entities.md`.

## История версий и позиций

- 2026-12-10: вопрос открыт по итогам разбора проекта ПКМ.
- 2026-12-14: подготовлена и принята решением проекта версия v1 (`agreed`, автор решения — Дмитрий Дубина, [SRC-018](../../incoming/session/2026-12-14-prequalification-lists-design.md)). Позиции операторов — `pending`.

## Связанные пункты разбора

- [NC-007#N3](../../concepts/nc-007-short-list-commission.md#N3), [NC-007#N4](../../concepts/nc-007-short-list-commission.md#N4) — пересмотр и место ведения Short list
- [NC-007#N11](../../concepts/nc-007-short-list-commission.md#N11), [NC-007#N12](../../concepts/nc-007-short-list-commission.md#N12), [NC-007#N13](../../concepts/nc-007-short-list-commission.md#N13) — кабинет комиссии на портале и идентификация
- [NC-007#N14](../../concepts/nc-007-short-list-commission.md#N14), [NC-007#N15](../../concepts/nc-007-short-list-commission.md#N15) — подпись и неизменность голосов, передача решений операторам
- [NC-007#N26](../../concepts/nc-007-short-list-commission.md#N26), [NC-007#N27](../../concepts/nc-007-short-list-commission.md#N27) — отсутствие решения или кворума
