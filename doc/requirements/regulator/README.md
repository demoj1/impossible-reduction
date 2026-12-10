---
title: "Реестр ВТР — внешних требований регулятора (прежняя форма)"
owner: "@unassigned"
status: draft
tags:
  - audience: legal
  - audience: analyst
  - audience: architect
  - doc-type: meta
---

# ВТР — внешние требования регулятора (прежняя форма)

ВТР — карточка одной нормы проекта ПКМ: пересказ предписания с пунктом и страницей источника. Это **прежняя форма** записи того, что сказано в норме. По [ADR-005](../../adr/ADR-005-knowledge-homes.md) дом этого знания — пункты разбора в [concepts/](../../../concepts/README.md); вывод из нормы, обязательный для проекта, — [ППТ](../preproject/README.md). Общая таблица домов знаний — в [AGENTS.md](../../../AGENTS.md).

Источник: [SRC-004, проект ПКМ из файла от 10.11.2026](../../../incoming/regulation/2026-11-10/README.md). Дата извлечения: 2026-12-10.
Из 24 страниц была выделена **101 карточка**. Получены приложения 1–6, приложение 7 отсутствует. **Все карточки закрыты 2026-12-10**: их нормы перенесены в 166 пунктов разбора 11 концептов.

## Что с карточками можно делать

- **Новые карточки не создаются.** Новая или уточнённая норма записывается пунктом разбора.
- **Все карточки закрыты** (`status: deprecated`). Закрытая карточка нормой не является: её текст сохранён для истории и старых ссылок, а действует пункт разбора, названный в отсылке вверху карточки. Карточки не правятся и не цитируются как норма; новые ссылки ставятся на пункт разбора или ППТ.
- Технический вывод, выбор реализации и трактовка в карточку не вносятся: ППТ, RFC/ADR и Q.
- Отметки «Неопределённость / ограничение» и «Разрыв» из карточек перенесены в раздел «Противоречия и пробелы» соответствующего разбора.

## Перенос в разбор

Каждая область переносилась целиком:

1. Концепт области переведён в форму по пунктам; каждая норма её карточек стала пунктом `NC-NNN#Nk` с адресом в источнике.
2. Каждая карточка получила `status: deprecated` и отсылку на свои пункты.
3. В [покрытии](coverage.md) у пунктов источника названы пункты разбора.
4. Из пунктов разбора выведены ППТ; таблица «пункт разбора → ППТ» — в [реестре ППТ](../preproject/README.md).
5. Ссылки на закрытые карточки в Q, RFC, ADR и модели заменяются при очередной правке этих документов: норма → пункт разбора, требование к проекту → ППТ. До замены ссылка ведёт на карточку с отсылкой.

| Область (концепт) | Карточки | Состояние |
|---|---|---|
| Область применения (NC-001) | 001–007, 010, 011 | перенесена 2026-12-10: N1–N14 |
| Роли операторов (NC-002) | 013, 014, 034 частью, 098, 099, 101 | перенесена 2026-12-10: N1–N8 |
| Обмен и портал (NC-003) | 008, 009, 016–020, 050, 097, 100 | перенесена 2026-12-10: N1–N17 |
| Long list (NC-004) | 012 частью, 015, 021–026 | перенесена 2026-12-10: N1–N15 |
| Рейтинг (NC-005) | 027 частью, 062–072 | перенесена 2026-12-10: N1–N21 |
| Сверка рейтинга (NC-006) | 073–079 | перенесена 2026-12-10: N1–N14 |
| Short list и комиссия (NC-007) | 012 частью, 027 частью, 028, 080–096 | перенесена 2026-12-10: N1–N33 |
| Объявление (NC-008) | 029–033, 034 частью | перенесена 2026-12-10: N1–N9 |
| Торги (NC-009) | 043–049 | перенесена 2026-12-10: N1–N10 |
| Сбор и задаток (NC-010) | 035–042 | перенесена 2026-12-10: N1–N10 |
| Договор и исполнение (NC-011) | 051–061 | перенесена 2026-12-10: N1–N15 |

Карточка, чья норма разошлась по нескольким концептам, названа в строке главного из них; полный список её пунктов — в отсылке карточки и в реестре ниже. Из пунктов выведено 29 ППТ.

## Правила, по которым велись карточки

Правила сохранены, чтобы закрытые карточки оставались читаемыми; к новым записям они не применяются.

- ID и имя файла — VTR-NNN (латиница, doc-doc stable-id-naming N30); прежняя запись ВТР-NNN не используется. Класс VTR: схема адреса — номер, род — Результат (объявлены в AGENTS.md). Номера стабильны и не переиспользуются.
- Frontmatter карточки: title, owner, status, tags (audience, doc-type: requirement) по doc-doc vocabularies; поля id, extraction, source, source_status, source_refs, pdf_pages — локальные. status — из словаря doc-doc (draft/active/deprecated/archived/cancelled); состояние реализации в status не хранится.
- Строка раздела «Основание» — по правилу выводимости в AGENTS.md: `SRC-NNN, <приложение, пункт>, стр. N — <что сказано в пункте> · <сигнал>`.
- Карточка содержит текст требования, место в источнике и физические страницы PDF. Формулировки переведены на русский; при споре проверять оригинал.
- extraction: extracted означает «извлечено из источника», а не «реализовано», «согласовано операторами» или «нормативно утверждено». source_status=draft относится к полученному проекту.
- Отсутствующее приложение 7 не дополнялось правилами из инфографики или DOCX. Это пробел, отражённый в Q-005.

[Покрытие всех пунктов](coverage.md) · [Перечни заказчиков и работ/услуг](catalogs.md) · [Шаблон](../../templates/regulator-requirement.md)

## Реестр

### Область применения

| ВТР | Требование |
|---|---|
| [VTR-001](VTR-001.md) | Введение специального аукциона — закрыта → [NC-001#N2](../../../concepts/nc-001-scope.md#N2), [NC-001#N4](../../../concepts/nc-001-scope.md#N4) |
| [VTR-002](VTR-002.md) | Комплект утверждаемых положений — закрыта → [NC-001#N5](../../../concepts/nc-001-scope.md#N5) |
| [VTR-003](VTR-003.md) | Разрешённые заказчики — закрыта → [NC-001#N6](../../../concepts/nc-001-scope.md#N6) |
| [VTR-004](VTR-004.md) | Разрешённые работы и услуги — закрыта → [NC-001#N7](../../../concepts/nc-001-scope.md#N7), [NC-001#N8](../../../concepts/nc-001-scope.md#N8), [NC-001#N9](../../../concepts/nc-001-scope.md#N9) |
| [VTR-005](VTR-005.md) | Резидентство участников — закрыта → [NC-001#N11](../../../concepts/nc-001-scope.md#N11) |
| [VTR-006](VTR-006.md) | Отсутствие ограничения стоимости — закрыта → [NC-001#N10](../../../concepts/nc-001-scope.md#N10) |
| [VTR-007](VTR-007.md) | Общие аукционные правила и специальные положения — закрыта → [NC-001#N3](../../../concepts/nc-001-scope.md#N3) |
| [VTR-008](VTR-008.md) | Срок и охват технологической интеграции — закрыта → [NC-003#N10](../../../concepts/nc-003-data-exchange-portal.md#N10), [NC-003#N11](../../../concepts/nc-003-data-exchange-portal.md#N11) |
| [VTR-009](VTR-009.md) | Технический регламент — закрыта → [NC-003#N12](../../../concepts/nc-003-data-exchange-portal.md#N12), [NC-003#N13](../../../concepts/nc-003-data-exchange-portal.md#N13), [NC-003#N14](../../../concepts/nc-003-data-exchange-portal.md#N14) |
| [VTR-010](VTR-010.md) | Мониторинг договоров — закрыта → [NC-001#N12](../../../concepts/nc-001-scope.md#N12), [NC-001#N13](../../../concepts/nc-001-scope.md#N13) |
| [VTR-011](VTR-011.md) | Контроль исполнения постановления — закрыта → [NC-001#N14](../../../concepts/nc-001-scope.md#N14) |

### Роли и общие данные

| ВТР | Требование |
|---|---|
| [VTR-012](VTR-012.md) | Определения Long list и Short list — закрыта → [NC-004#N1](../../../concepts/nc-004-long-list.md#N1), [NC-007#N1](../../../concepts/nc-007-short-list-commission.md#N1) |
| [VTR-013](VTR-013.md) | Требования к оператору — закрыта → [NC-002#N1](../../../concepts/nc-002-operator-roles.md#N1) |
| [VTR-014](VTR-014.md) | Основной оператор аукциона — закрыта → [NC-002#N2](../../../concepts/nc-002-operator-roles.md#N2), [NC-002#N5](../../../concepts/nc-002-operator-roles.md#N5), [NC-009#N7](../../../concepts/nc-009-bidding.md#N7), [NC-009#N8](../../../concepts/nc-009-bidding.md#N8) |
| [VTR-015](VTR-015.md) | Ведущий оператор поставщика — закрыта → [NC-004#N2](../../../concepts/nc-004-long-list.md#N2), [NC-004#N3](../../../concepts/nc-004-long-list.md#N3) |
| [VTR-016](VTR-016.md) | Прямой обмен и записи для портала — закрыта → [NC-003#N1](../../../concepts/nc-003-data-exchange-portal.md#N1), [NC-003#N2](../../../concepts/nc-003-data-exchange-portal.md#N2), [NC-008#N7](../../../concepts/nc-008-announcement.md#N7), [NC-009#N10](../../../concepts/nc-009-bidding.md#N10) |
| [VTR-017](VTR-017.md) | Равенство наборов данных — закрыта → [NC-003#N3](../../../concepts/nc-003-data-exchange-portal.md#N3), [NC-003#N5](../../../concepts/nc-003-data-exchange-portal.md#N5) |
| [VTR-018](VTR-018.md) | Подпись и ответственность источника — закрыта → [NC-003#N4](../../../concepts/nc-003-data-exchange-portal.md#N4) |
| [VTR-019](VTR-019.md) | Исправление новой записью — закрыта → [NC-003#N6](../../../concepts/nc-003-data-exchange-portal.md#N6) |
| [VTR-020](VTR-020.md) | Портал как наблюдатель и орган сверки — закрыта → [NC-003#N3](../../../concepts/nc-003-data-exchange-portal.md#N3), [NC-003#N8](../../../concepts/nc-003-data-exchange-portal.md#N8), [NC-003#N9](../../../concepts/nc-003-data-exchange-portal.md#N9) |

### Квалификация и допуск

| ВТР | Требование |
|---|---|
| [VTR-021](VTR-021.md) | Первичная проверка поставщика — закрыта → [NC-004#N4](../../../concepts/nc-004-long-list.md#N4), [NC-004#N5](../../../concepts/nc-004-long-list.md#N5), [NC-004#N6](../../../concepts/nc-004-long-list.md#N6) |
| [VTR-022](VTR-022.md) | Результат квалификации — закрыта → [NC-004#N7](../../../concepts/nc-004-long-list.md#N7), [NC-004#N8](../../../concepts/nc-004-long-list.md#N8) |
| [VTR-023](VTR-023.md) | Состав записи Long list — закрыта → [NC-004#N9](../../../concepts/nc-004-long-list.md#N9), [NC-004#N10](../../../concepts/nc-004-long-list.md#N10) |
| [VTR-024](VTR-024.md) | Регулярные проверки Long list — закрыта → [NC-004#N11](../../../concepts/nc-004-long-list.md#N11), [NC-004#N12](../../../concepts/nc-004-long-list.md#N12) |
| [VTR-025](VTR-025.md) | Исправление ошибки по сигналу другого оператора — закрыта → [NC-004#N13](../../../concepts/nc-004-long-list.md#N13), [NC-004#N14](../../../concepts/nc-004-long-list.md#N14) |
| [VTR-026](VTR-026.md) | Смена ведущего оператора — закрыта → [NC-004#N15](../../../concepts/nc-004-long-list.md#N15) |
| [VTR-027](VTR-027.md) | Расчёт и отбор после Long list — закрыта → [NC-005#N1](../../../concepts/nc-005-rating.md#N1), [NC-005#N2](../../../concepts/nc-005-rating.md#N2), [NC-007#N2](../../../concepts/nc-007-short-list-commission.md#N2) |
| [VTR-028](VTR-028.md) | Место ведения и пересмотр Short list — закрыта → [NC-007#N3](../../../concepts/nc-007-short-list-commission.md#N3), [NC-007#N4](../../../concepts/nc-007-short-list-commission.md#N4) |

### Объявление и участие

| ВТР | Требование |
|---|---|
| [VTR-029](VTR-029.md) | Предварительная модерация — закрыта → [NC-008#N1](../../../concepts/nc-008-announcement.md#N1) |
| [VTR-030](VTR-030.md) | Окончательная модерация — закрыта → [NC-008#N2](../../../concepts/nc-008-announcement.md#N2), [NC-008#N3](../../../concepts/nc-008-announcement.md#N3), [NC-008#N4](../../../concepts/nc-008-announcement.md#N4), [NC-002#N3](../../../concepts/nc-002-operator-roles.md#N3) |
| [VTR-031](VTR-031.md) | Данные объявления — закрыта → [NC-008#N5](../../../concepts/nc-008-announcement.md#N5) |
| [VTR-032](VTR-032.md) | Срок публикации — закрыта → [NC-008#N6](../../../concepts/nc-008-announcement.md#N6) |
| [VTR-033](VTR-033.md) | Рассылка и публикация объявления у всех — закрыта → [NC-008#N7](../../../concepts/nc-008-announcement.md#N7), [NC-008#N8](../../../concepts/nc-008-announcement.md#N8) |
| [VTR-034](VTR-034.md) | Участие через выбранного оператора — закрыта → [NC-008#N9](../../../concepts/nc-008-announcement.md#N9), [NC-002#N4](../../../concepts/nc-002-operator-roles.md#N4) |

### Обеспечение и сборы

| ВТР | Требование |
|---|---|
| [VTR-035](VTR-035.md) | Единый комиссионный сбор — закрыта → [NC-010#N1](../../../concepts/nc-010-fees-collateral.md#N1), [NC-010#N2](../../../concepts/nc-010-fees-collateral.md#N2) |
| [VTR-036](VTR-036.md) | Предоплата заказчика — закрыта → [NC-010#N5](../../../concepts/nc-010-fees-collateral.md#N5) |
| [VTR-037](VTR-037.md) | Взнос участника — закрыта → [NC-010#N6](../../../concepts/nc-010-fees-collateral.md#N6) |
| [VTR-038](VTR-038.md) | Отчисления на специальный портал — закрыта → [NC-010#N3](../../../concepts/nc-010-fees-collateral.md#N3) |
| [VTR-039](VTR-039.md) | Распределение остатка сбора — закрыта → [NC-010#N4](../../../concepts/nc-010-fees-collateral.md#N4) |
| [VTR-040](VTR-040.md) | Дополнительный задаток — закрыта → [NC-010#N7](../../../concepts/nc-010-fees-collateral.md#N7) |
| [VTR-041](VTR-041.md) | Разблокировка и сохранение блокировки обеспечения — закрыта → [NC-010#N8](../../../concepts/nc-010-fees-collateral.md#N8), [NC-010#N9](../../../concepts/nc-010-fees-collateral.md#N9) |
| [VTR-042](VTR-042.md) | Обмен состояниями обеспечения — закрыта → [NC-010#N10](../../../concepts/nc-010-fees-collateral.md#N10) |

### Торги

| ВТР | Требование |
|---|---|
| [VTR-043](VTR-043.md) | Понижение цены — закрыта → [NC-009#N1](../../../concepts/nc-009-bidding.md#N1), [NC-009#N4](../../../concepts/nc-009-bidding.md#N4), [NC-009#N5](../../../concepts/nc-009-bidding.md#N5) |
| [VTR-044](VTR-044.md) | Не менее двух участников — закрыта → [NC-009#N2](../../../concepts/nc-009-bidding.md#N2) |
| [VTR-045](VTR-045.md) | Действия после несостоявшихся торгов — закрыта → [NC-009#N3](../../../concepts/nc-009-bidding.md#N3) |
| [VTR-046](VTR-046.md) | Передача ставки без изменения — закрыта → [NC-009#N6](../../../concepts/nc-009-bidding.md#N6) |
| [VTR-047](VTR-047.md) | Порядок ставок и победитель — закрыта → [NC-009#N7](../../../concepts/nc-009-bidding.md#N7), [NC-009#N8](../../../concepts/nc-009-bidding.md#N8) |
| [VTR-048](VTR-048.md) | Равные минимальные цены — закрыта → [NC-009#N9](../../../concepts/nc-009-bidding.md#N9) |
| [VTR-049](VTR-049.md) | Рассылка результата — закрыта → [NC-009#N10](../../../concepts/nc-009-bidding.md#N10) |
| [VTR-050](VTR-050.md) | Равные условия обмена — закрыта → [NC-003#N7](../../../concepts/nc-003-data-exchange-portal.md#N7) |

### Договор и исполнение

| ВТР | Требование |
|---|---|
| [VTR-051](VTR-051.md) | Электронный договор по цене победителя — закрыта → [NC-011#N1](../../../concepts/nc-011-contract-execution.md#N1) |
| [VTR-052](VTR-052.md) | Оплата по фактической приёмке — закрыта → [NC-011#N2](../../../concepts/nc-011-contract-execution.md#N2) |
| [VTR-053](VTR-053.md) | Источник и срок передачи исполнения — закрыта → [NC-011#N3](../../../concepts/nc-011-contract-execution.md#N3), [NC-011#N4](../../../concepts/nc-011-contract-execution.md#N4) |
| [VTR-054](VTR-054.md) | Данные события заключения договора — закрыта → [NC-011#N5](../../../concepts/nc-011-contract-execution.md#N5) |
| [VTR-055](VTR-055.md) | Данные отказа победителя от договора — закрыта → [NC-011#N6](../../../concepts/nc-011-contract-execution.md#N6) |
| [VTR-056](VTR-056.md) | Данные исполнения этапа — закрыта → [NC-011#N7](../../../concepts/nc-011-contract-execution.md#N7) |
| [VTR-057](VTR-057.md) | Данные продления срока — закрыта → [NC-011#N8](../../../concepts/nc-011-contract-execution.md#N8) |
| [VTR-058](VTR-058.md) | Данные полного исполнения — закрыта → [NC-011#N9](../../../concepts/nc-011-contract-execution.md#N9) |
| [VTR-059](VTR-059.md) | Данные расторжения и объяснение — закрыта → [NC-011#N10](../../../concepts/nc-011-contract-execution.md#N10), [NC-011#N11](../../../concepts/nc-011-contract-execution.md#N11), [NC-011#N12](../../../concepts/nc-011-contract-execution.md#N12) |
| [VTR-060](VTR-060.md) | Спорное расторжение — закрыта → [NC-011#N13](../../../concepts/nc-011-contract-execution.md#N13), [NC-011#N14](../../../concepts/nc-011-contract-execution.md#N14) |
| [VTR-061](VTR-061.md) | Передача исторического исполнения — закрыта → [NC-011#N15](../../../concepts/nc-011-contract-execution.md#N15) |

### Рейтинг

| ВТР | Требование |
|---|---|
| [VTR-062](VTR-062.md) | Период данных рейтинга — закрыта → [NC-005#N2](../../../concepts/nc-005-rating.md#N2), [NC-005#N3](../../../concepts/nc-005-rating.md#N3) |
| [VTR-063](VTR-063.md) | Общий балл — закрыта → [NC-005#N4](../../../concepts/nc-005-rating.md#N4), [NC-005#N14](../../../concepts/nc-005-rating.md#N14) |
| [VTR-064](VTR-064.md) | Точность процентов и границы интервалов — закрыта → [NC-005#N5](../../../concepts/nc-005-rating.md#N5) |
| [VTR-065](VTR-065.md) | K1: исполнение по коду — закрыта → [NC-005#N6](../../../concepts/nc-005-rating.md#N6), [NC-005#N7](../../../concepts/nc-005-rating.md#N7), [NC-005#N20](../../../concepts/nc-005-rating.md#N20) |
| [VTR-066](VTR-066.md) | K2: исполнение в срок — закрыта → [NC-005#N8](../../../concepts/nc-005-rating.md#N8), [NC-005#N9](../../../concepts/nc-005-rating.md#N9), [NC-005#N20](../../../concepts/nc-005-rating.md#N20), [NC-005#N21](../../../concepts/nc-005-rating.md#N21) |
| [VTR-067](VTR-067.md) | K3: расторжения по вине участника — закрыта → [NC-005#N10](../../../concepts/nc-005-rating.md#N10), [NC-005#N11](../../../concepts/nc-005-rating.md#N11), [NC-005#N20](../../../concepts/nc-005-rating.md#N20) |
| [VTR-068](VTR-068.md) | K4: отказы после победы — закрыта → [NC-005#N12](../../../concepts/nc-005-rating.md#N12), [NC-005#N13](../../../concepts/nc-005-rating.md#N13), [NC-005#N20](../../../concepts/nc-005-rating.md#N20) |
| [VTR-069](VTR-069.md) | Порог направления на комиссию — закрыта → [NC-005#N15](../../../concepts/nc-005-rating.md#N15), [NC-005#N16](../../../concepts/nc-005-rating.md#N16) |
| [VTR-070](VTR-070.md) | Приоритет при равных баллах — закрыта → [NC-005#N17](../../../concepts/nc-005-rating.md#N17) |
| [VTR-071](VTR-071.md) | Исключения из негативных показателей — закрыта → [NC-005#N18](../../../concepts/nc-005-rating.md#N18), [NC-005#N19](../../../concepts/nc-005-rating.md#N19) |
| [VTR-072](VTR-072.md) | Контрольный пример итогового рейтинга — закрыта → [NC-005#N20](../../../concepts/nc-005-rating.md#N20), [NC-005#N21](../../../concepts/nc-005-rating.md#N21) |

### Сверка рейтинга

| ВТР | Требование |
|---|---|
| [VTR-073](VTR-073.md) | Независимый единый алгоритм — закрыта → [NC-006#N1](../../../concepts/nc-006-rating-reconciliation.md#N1) |
| [VTR-074](VTR-074.md) | Агрегаты до 02:00 — закрыта → [NC-006#N2](../../../concepts/nc-006-rating-reconciliation.md#N2) |
| [VTR-075](VTR-075.md) | Расчёт и хеш до 04:00 — закрыта → [NC-006#N3](../../../concepts/nc-006-rating-reconciliation.md#N3), [NC-006#N4](../../../concepts/nc-006-rating-reconciliation.md#N4) |
| [VTR-076](VTR-076.md) | Сравнение до 05:00 и публикация с 06:00 — закрыта → [NC-006#N5](../../../concepts/nc-006-rating-reconciliation.md#N5), [NC-006#N6](../../../concepts/nc-006-rating-reconciliation.md#N6) |
| [VTR-077](VTR-077.md) | Расхождение результатов — закрыта → [NC-006#N7](../../../concepts/nc-006-rating-reconciliation.md#N7), [NC-006#N8](../../../concepts/nc-006-rating-reconciliation.md#N8), [NC-006#N9](../../../concepts/nc-006-rating-reconciliation.md#N9) |
| [VTR-078](VTR-078.md) | Опоздание агрегатов — закрыта → [NC-006#N10](../../../concepts/nc-006-rating-reconciliation.md#N10), [NC-006#N11](../../../concepts/nc-006-rating-reconciliation.md#N11) |
| [VTR-079](VTR-079.md) | Просмотр и оспаривание фактов рейтинга — закрыта → [NC-006#N12](../../../concepts/nc-006-rating-reconciliation.md#N12), [NC-006#N13](../../../concepts/nc-006-rating-reconciliation.md#N13), [NC-006#N14](../../../concepts/nc-006-rating-reconciliation.md#N14) |

### Комиссия

| ВТР | Требование |
|---|---|
| [VTR-080](VTR-080.md) | Состав и роли комиссии — закрыта → [NC-007#N6](../../../concepts/nc-007-short-list-commission.md#N6), [NC-007#N7](../../../concepts/nc-007-short-list-commission.md#N7), [NC-007#N8](../../../concepts/nc-007-short-list-commission.md#N8) |
| [VTR-081](VTR-081.md) | Членство по должности — закрыта → [NC-007#N9](../../../concepts/nc-007-short-list-commission.md#N9), [NC-007#N10](../../../concepts/nc-007-short-list-commission.md#N10) |
| [VTR-082](VTR-082.md) | Кабинет на портале и идентификация — закрыта → [NC-007#N5](../../../concepts/nc-007-short-list-commission.md#N5), [NC-007#N11](../../../concepts/nc-007-short-list-commission.md#N11), [NC-007#N12](../../../concepts/nc-007-short-list-commission.md#N12), [NC-007#N13](../../../concepts/nc-007-short-list-commission.md#N13) |
| [VTR-083](VTR-083.md) | Подписание и неизменяемость голосов — закрыта → [NC-007#N14](../../../concepts/nc-007-short-list-commission.md#N14), [NC-007#N15](../../../concepts/nc-007-short-list-commission.md#N15) |
| [VTR-084](VTR-084.md) | Открытие сессии и состав рассматриваемых участников — закрыта → [NC-007#N16](../../../concepts/nc-007-short-list-commission.md#N16), [NC-007#N17](../../../concepts/nc-007-short-list-commission.md#N17) |
| [VTR-085](VTR-085.md) | Автоматическое формирование материалов — закрыта → [NC-007#N18](../../../concepts/nc-007-short-list-commission.md#N18) |
| [VTR-086](VTR-086.md) | Дополнительные сведения операторов — закрыта → [NC-007#N19](../../../concepts/nc-007-short-list-commission.md#N19) |
| [VTR-087](VTR-087.md) | Срок голосования — закрыта → [NC-007#N20](../../../concepts/nc-007-short-list-commission.md#N20) |
| [VTR-088](VTR-088.md) | Голоса за и против — закрыта → [NC-007#N21](../../../concepts/nc-007-short-list-commission.md#N21) |
| [VTR-089](VTR-089.md) | Голосование по кодам и конфликт интересов — закрыта → [NC-007#N22](../../../concepts/nc-007-short-list-commission.md#N22), [NC-007#N23](../../../concepts/nc-007-short-list-commission.md#N23) |
| [VTR-090](VTR-090.md) | Кворум — закрыта → [NC-007#N24](../../../concepts/nc-007-short-list-commission.md#N24) |
| [VTR-091](VTR-091.md) | Большинство и решающий голос — закрыта → [NC-007#N25](../../../concepts/nc-007-short-list-commission.md#N25) |
| [VTR-092](VTR-092.md) | Отсутствие решения или кворума — закрыта → [NC-007#N26](../../../concepts/nc-007-short-list-commission.md#N26), [NC-007#N27](../../../concepts/nc-007-short-list-commission.md#N27) |
| [VTR-093](VTR-093.md) | Оформление итогов голосования — закрыта → [NC-007#N28](../../../concepts/nc-007-short-list-commission.md#N28), [NC-007#N29](../../../concepts/nc-007-short-list-commission.md#N29) |
| [VTR-094](VTR-094.md) | Публичность решения и индивидуальных голосов — закрыта → [NC-007#N30](../../../concepts/nc-007-short-list-commission.md#N30), [NC-007#N31](../../../concepts/nc-007-short-list-commission.md#N31) |
| [VTR-095](VTR-095.md) | Обязанности секретаря — закрыта → [NC-007#N32](../../../concepts/nc-007-short-list-commission.md#N32) |
| [VTR-096](VTR-096.md) | Право обжалования — закрыта → [NC-007#N33](../../../concepts/nc-007-short-list-commission.md#N33) |

### Контроль и безопасность

| ВТР | Требование |
|---|---|
| [VTR-097](VTR-097.md) | Информационная безопасность — закрыта → [NC-003#N15](../../../concepts/nc-003-data-exchange-portal.md#N15) |
| [VTR-098](VTR-098.md) | Ответственность основного оператора и заказчика — закрыта → [NC-002#N5](../../../concepts/nc-002-operator-roles.md#N5), [NC-002#N6](../../../concepts/nc-002-operator-roles.md#N6) |
| [VTR-099](VTR-099.md) | Общая ответственность за нарушения — закрыта → [NC-002#N7](../../../concepts/nc-002-operator-roles.md#N7) |
| [VTR-100](VTR-100.md) | Аудит и доступ контролирующих органов — закрыта → [NC-003#N16](../../../concepts/nc-003-data-exchange-portal.md#N16), [NC-003#N17](../../../concepts/nc-003-data-exchange-portal.md#N17) |
| [VTR-101](VTR-101.md) | Умышленно неверные данные — закрыта → [NC-002#N8](../../../concepts/nc-002-operator-roles.md#N8) |
