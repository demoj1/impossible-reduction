---
title: "NC-007: Отобранный список (Short list) и комиссия"
concept-id: NC-007
owner: "@unassigned"
status: draft
version: 0.2.0
last-reviewed: 2026-12-10
verified-by:
  legal:
  architect:
verified-date:
lang: ru
tags:
  - audience: legal
  - audience: analyst
  - audience: architect
  - doc-type: concept
sources:
  - doc: "references/laws/pkm-draft-2026-11-10-special-auction_ru-uz.md"
    articles: "пост., п. 2; прил. 2, пп. 4, 6, 7; прил. 3; прил. 6, пп. 1–16"
    edition: "проект ПКМ, файл «00. Qaror loyihasi (10.11.2026).pdf»; номер и дата акта не заполнены"
    sha256: "ad96cecf1941e907f310ad4d570652435207fdf0f2b9500f3afaabfd45b262bb"
    note: "Основной источник; русский текст — перевод AI, приоритет у узбекского"
  - doc: "references/platforms/ebirja/2026-12-09-ebirja-special-auction-description_ru-uz.md"
    articles: "заседания комиссии, сроки возражения"
    edition: "DOCX «Maxsus_auksion_batafsil_va_jarayon_sxemalari.docx», получен 2026-12-09, без версии"
    sha256: "0c273bf5a49227ef27eccdfcafa6b854f8c625770d93e61692d21012d108c280"
    note: "Неформальный источник, уступает проекту"
related:
  - doc/requirements/regulator/VTR-002.md
  - doc/requirements/regulator/VTR-027.md
  - doc/requirements/regulator/VTR-028.md
  - doc/requirements/regulator/VTR-080.md
  - doc/requirements/regulator/VTR-081.md
  - doc/requirements/regulator/VTR-082.md
  - doc/requirements/regulator/VTR-083.md
  - doc/requirements/regulator/VTR-084.md
  - doc/requirements/regulator/VTR-085.md
  - doc/requirements/regulator/VTR-086.md
  - doc/requirements/regulator/VTR-087.md
  - doc/requirements/regulator/VTR-088.md
  - doc/requirements/regulator/VTR-089.md
  - doc/requirements/regulator/VTR-090.md
  - doc/requirements/regulator/VTR-091.md
  - doc/requirements/regulator/VTR-092.md
  - doc/requirements/regulator/VTR-093.md
  - doc/requirements/regulator/VTR-094.md
  - doc/requirements/regulator/VTR-095.md
  - doc/requirements/regulator/VTR-096.md
  - doc/questions/Q-005-sources.md
  - doc/questions/Q-006-admission-owner.md
---

# NC-007: Отобранный список (Short list) и комиссия

> Концепт выведен из **проекта** постановления, а не из принятого акта. Позиция не проверена юристом и архитектором (`verified-by` пуст).

## Идея

Short list — исполнители, прошедшие квалификацию и отобранные голосованием комиссии; только они участвуют в аукционе. Список ведётся на портале по кодам классификатора и полностью пересматривается не реже раза в полугодие. Комиссия: 26 голосующих членов по должности, представители операторов с совещательным голосом, секретарь без голоса; работает только электронно — через кабинет комиссии на портале, голоса подписываются ЭЦП и хранятся неизменяемо, решения автоматически уходят всем операторам. Сессия открывается в первый рабочий день месяца и при полугодовом пересмотре; материалы по каждому участнику собираются автоматически; три рабочих дня операторам на справки, пять — на голосование. Голос «против» — только с письменным обоснованием; голосуют по кодам; при конфликте интересов член заявляет о нём и не голосует. Кворум — две трети голосующих, решение — большинством участвовавших, при равенстве решает председатель. Нет кворума или решения: участник с 60+ баллами считается включённым, с 40–59 — переносится. В решении публикуются число голосов и обоснования «против».

## Источники

| Документ | Пункты | Редакция | SHA-256 оригинала |
|---|---|---|---|
| [pkm-draft-2026-11-10-special-auction_ru-uz.md](../references/laws/pkm-draft-2026-11-10-special-auction_ru-uz.md) | пост., п. 2; прил. 2, пп. 4, 6, 7; прил. 3; прил. 6, пп. 1–16 | проект ПКМ, файл «00. Qaror loyihasi (10.11.2026).pdf»; номер и дата акта не заполнены | `ad96cecf1941…` |
| [2026-12-09-ebirja-special-auction-description_ru-uz.md](../references/platforms/ebirja/2026-12-09-ebirja-special-auction-description_ru-uz.md) | заседания комиссии, сроки возражения | DOCX «Maxsus_auksion_batafsil_va_jarayon_sxemalari.docx», получен 2026-12-09, без версии | `0c273bf5a492…` |

Ссылка на источник действительна для этой редакции. Новая редакция источника — новый файл в `references/`, а концепт пересматривается с записью в «Истории версий».

## Требования (ВТР)

Дословные предписания с пунктами и страницами PDF — в карточках ВТР; здесь они не пересказываются.

- [VTR-002](../doc/requirements/regulator/VTR-002.md) — Комплект утверждаемых положений
- [VTR-027](../doc/requirements/regulator/VTR-027.md) — Расчёт и отбор после Long list
- [VTR-028](../doc/requirements/regulator/VTR-028.md) — Место ведения и пересмотр Short list
- [VTR-080](../doc/requirements/regulator/VTR-080.md) — Состав и роли комиссии
- [VTR-081](../doc/requirements/regulator/VTR-081.md) — Членство по должности
- [VTR-082](../doc/requirements/regulator/VTR-082.md) — Кабинет на портале и идентификация
- [VTR-083](../doc/requirements/regulator/VTR-083.md) — Подписание и неизменяемость голосов
- [VTR-084](../doc/requirements/regulator/VTR-084.md) — Открытие сессии и состав рассматриваемых участников
- [VTR-085](../doc/requirements/regulator/VTR-085.md) — Автоматическое формирование материалов
- [VTR-086](../doc/requirements/regulator/VTR-086.md) — Дополнительные сведения операторов
- [VTR-087](../doc/requirements/regulator/VTR-087.md) — Срок голосования
- [VTR-088](../doc/requirements/regulator/VTR-088.md) — Голоса за и против
- [VTR-089](../doc/requirements/regulator/VTR-089.md) — Голосование по кодам и конфликт интересов
- [VTR-090](../doc/requirements/regulator/VTR-090.md) — Кворум
- [VTR-091](../doc/requirements/regulator/VTR-091.md) — Большинство и решающий голос
- [VTR-092](../doc/requirements/regulator/VTR-092.md) — Отсутствие решения или кворума
- [VTR-093](../doc/requirements/regulator/VTR-093.md) — Оформление итогов голосования
- [VTR-094](../doc/requirements/regulator/VTR-094.md) — Публичность решения и индивидуальных голосов
- [VTR-095](../doc/requirements/regulator/VTR-095.md) — Обязанности секретаря
- [VTR-096](../doc/requirements/regulator/VTR-096.md) — Право обжалования

## Противоречия и пробелы источника

1. **Приложения № 7 нет** в полученном файле, хотя на него ссылаются пост., п. 2; прил. 2, п. 7; прил. 6, пп. 4 и 16. Основания включения и исключения, порядок пересмотра и возражения неизвестны. Реестр ВТР не дополняет его из других материалов — Q-005.
2. Неформальный источник: описание EBIRJA называет 10 рабочих дней на возражение и 5 на повторное рассмотрение — предположительно из инфографики или прил. 7; в проекте этого нет, и в концепт как норма не берётся.
3. Расхождение: в описании EBIRJA заседания «1-го числа каждого месяца», в проекте — в первый рабочий день месяца (прил. 6, п. 4). Приоритет у проекта.
4. Владение допуском при нескольких мини-ЦП — Q-006.

## Позиция и открытые вопросы

Позиция по толкованию не выработана. Спорные места решаются в вопросах, а не в тексте концепта:

- [Q-005](../doc/questions/Q-005-sources.md) — Какой исходный регламент используем и как разрешаем расхождения?
- [Q-006](../doc/questions/Q-006-admission-owner.md) — Владение допуском при нескольких мини-ЦП

## История версий

| Версия | Дата | Изменение |
|---|---|---|
| 0.1.0 | 2026-12-10 | Создан разложением выжимки проекта ПКМ (`references/README.md`) и сверкой с текстом проекта |
| 0.2.0 | 2026-12-10 | Добавлены ссылки на ВТР пунктов, названных в `sources`: VTR-002, VTR-027 |
