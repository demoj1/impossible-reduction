---
title: "Реестр ППТ — предпроектных требований"
owner: "@unassigned"
status: draft
tags:
  - audience: analyst
  - audience: architect
  - doc-type: section-index
related:
  - concepts/README.md
  - doc/adr/ADR-005-knowledge-homes.md
---

# ППТ — предпроектные требования

ППТ — то, что проект обязан выполнить и что известно до выбора решения. Это **вывод**: утверждение, которого нет в тексте основания, но которое следует из него без вариантов. Здесь и только здесь записаны такие выводы.

```
concepts/NC-NNN#Nk (что сказано в норме) ─┐
                                           ├→ ППТ (что обязан выполнить проект) → Q / RFC / ADR / модель (как выполняем)
принятые решения (ADR, RFC, Q)           ─┘
```

Общая таблица домов знаний — в [AGENTS.md](../../../AGENTS.md); решение — [ADR-005](../../adr/ADR-005-knowledge-homes.md) · по ADR-005; поручение пользователя — [SRC-009](../../../incoming/session/2026-12-10-knowledge-homes.md) · прямо.

## Три проверки перед записью ППТ

| Проверка | Вопрос | Если нет |
|---|---|---|
| Не повтор | Говорит ли требование то, чего нет в пункте разбора или в тексте решения? | ППТ не нужен: достаточно ссылки на пункт разбора |
| Не выбор | Следует ли оно без вариантов — любой разумный проект обязан это выполнить? | Это Q, RFC или ADR |
| Основание принято | Основание — пункт разбора либо принятое решение, а не пробел источника и не предложение? | Сначала ответ в Q; до него ППТ не пишется |

## Что сюда не кладём

| Знание | Куда |
|---|---|
| Что сказано в норме, адрес в источнике, страница PDF | пункт разбора в [concepts/](../../../concepts/README.md) |
| Чего в норме нет или что в ней спорно | «Противоречия и пробелы» разбора и Q |
| Способ выполнить требование: API, формат, транспорт, хранение | [RFC](../../proposals/README.md), [ADR](../../adr/README.md) |
| Предложение из материалов площадки | [Q](../../questions/README.md), если предложение ценное |
| Поле или поведение конкретной площадки | `doc/integrations/platforms/<оператор>/formats/` |

## Правила ведения

- **Основание.** Пункт разбора `NC-NNN#Nk` или принятое решение: ADR в accepted, RFC в agreed, Q в agreed или closed. Решение в proposed, review или open основанием не служит. Строка основания: `- [NC-004#N8](…) — <что взято из основания> · <сигнал>`; сигнал — `по <ID>` или `так как <объяснение вывода>`.
- **Адрес закона не повторяется.** ППТ получает его через пункт разбора. Если ППТ опирается на часть пункта, дробится пункт разбора.
- **Неопределённость наследуется.** `basis_status` — статус самого слабого основания. Все нынешние ППТ выведены из проекта ПКМ в переводе AI: `basis_status: draft`.
- **Кого касается.** `scope: exchange` — общий межоператорский обмен; `scope: operator` — каждый оператор у себя.
- **ID** — `PPT-<тег>`, файл `PPT-<тег>.md`; тег — английский kebab-case из 2–4 слов. Номера не используются: у выводов нет порядка источника.
- **Статус** — из словаря doc-doc (draft, active, deprecated, archived, cancelled). Проверку отражают `verified-by` и `verified-date`; агент их не заполняет.
- **Изменение основания.** Изменился пункт разбора или решение — ППТ пересматривается; снятое требование получает deprecated с причиной, файл и тег остаются.
- **Выполнение.** Модель, контракт, RFC и ADR ссылаются на ППТ, который выполняют. Обратные списки в карточке не ведутся; раздел «Выполнение» называет только статус.

## Реестр

Все требования — выводы AI-агента от 2026-12-10, архитектором и юристом не проверены. Всего 29: 7 по Long list и 22 по остальным областям. Требование может опираться на пункты нескольких концептов; раздел реестра называет его главную область.

### Long list

| ППТ | Требование | Кого касается | Основание |
|---|---|---|---|
| [PPT-long-list-single-writer](PPT-long-list-single-writer.md) | Запись изменяет только её ведущий оператор | exchange | NC-004#N2, N3, N11, N13, N14 |
| [PPT-long-list-record-distribution](PPT-long-list-record-distribution.md) | Каждый оператор принимает записи, созданные другими | exchange | NC-004#N8 |
| [PPT-long-list-record-structure](PPT-long-list-record-structure.md) | Сведения привязаны к коду; статус из трёх значений; общее обозначение оператора | exchange | NC-004#N6, N8, N9, N10 |
| [PPT-long-list-error-report](PPT-long-list-error-report.md) | Сообщение об ошибке указывает на запись, ответ — на сообщение | exchange | NC-004#N13, N14 |
| [PPT-long-list-record-history](PPT-long-list-record-history.md) | История записи ведётся с её создания и переходит новому ведущему | exchange | NC-004#N2, N11, N15 |
| [PPT-long-list-deadline-evidence](PPT-long-list-deadline-evidence.md) | Моменты начала и конца сроков фиксируются | operator | NC-004#N4, N7, N14 |
| [PPT-long-list-recurring-checks](PPT-long-list-recurring-checks.md) | Проверки повторяемы ежедневно по каждой записи | operator | NC-004#N5, N12 |

### Роли и обмен

| ППТ | Требование | Кого касается | Основание |
|---|---|---|---|
| [PPT-roles-main-operator-known](PPT-roles-main-operator-known.md) | У каждого аукциона один основной оператор, и он известен всем операторам | exchange | NC-002#N2, N3; NC-009#N6; NC-008#N7 |
| [PPT-exchange-creator-signature](PPT-exchange-creator-signature.md) | Подпись оператора-создателя доходит до каждого получателя сведения и проверяется им | exchange | NC-003#N4, N5; NC-002#N8 |
| [PPT-exchange-correction-link](PPT-exchange-correction-link.md) | Исправление — новая запись, которая указывает исправляемую; хранятся обе | exchange | NC-003#N6; NC-006#N14; NC-011#N14 |
| [PPT-exchange-no-home-advantage](PPT-exchange-no-home-advantage.md) | Основной оператор не даёт своим участникам преимущества в обмене | exchange | NC-003#N7; NC-002#N4; NC-008#N7; NC-009#N7 |

### Рейтинг и сверка

| ППТ | Требование | Кого касается | Основание |
|---|---|---|---|
| [PPT-rating-identical-result](PPT-rating-identical-result.md) | Из одинаковых входных данных каждый оператор получает одну и ту же таблицу результатов | exchange | NC-006#N1, N4, N5, N6; NC-005#N5 |
| [PPT-rating-empty-base-distinct](PPT-rating-empty-base-distinct.md) | «Нет договоров» отличается от «0 процентов» | exchange | NC-005#N7, N9, N13 |
| [PPT-reconciliation-common-input](PPT-reconciliation-common-input.md) | Все операторы считают рейтинг от одного и того же набора сводных показателей | exchange | NC-006#N3, N10, N4, N6 |
| [PPT-reconciliation-previous-day-kept](PPT-reconciliation-previous-day-kept.md) | Оператор хранит вчерашние сводные показатели каждого оператора и последние подтверждённые результаты | operator | NC-006#N10, N9 |
| [PPT-reconciliation-outcome-known](PPT-reconciliation-outcome-known.md) | Каждый оператор знает исход сверки и вид действующего результата | exchange | NC-006#N5, N6, N7, N9, N8 |
| [PPT-reconciliation-common-keys](PPT-reconciliation-common-keys.md) | Участник и код классификатора обозначены у всех операторов одинаково | exchange | NC-006#N2, N3; NC-011#N5 |
| [PPT-rating-fact-traceability](PPT-rating-fact-traceability.md) | У любого оператора по каждому показателю доступны исходные сведения и оператор, который их зафиксировал | exchange | NC-006#N12, N13; NC-011#N4 |

### Short list и объявление

| ППТ | Требование | Кого касается | Основание |
|---|---|---|---|
| [PPT-short-list-admission-check](PPT-short-list-admission-check.md) | Ценовое предложение принимается только от участника, включённого в Short list | exchange | NC-007#N1, N4, N15; NC-008#N9 |
| [PPT-short-list-decision-intake](PPT-short-list-decision-intake.md) | Оператор принимает решения комиссии с портала без ручного участия и публикует их в полученном составе | exchange | NC-007#N15, N29, N30, N22 |
| [PPT-announcement-full-content](PPT-announcement-full-content.md) | Объявление передаётся всем операторам целиком и размещается без изменений | exchange | NC-008#N5, N7, N8, N3; NC-002#N4 |

### Торги и задаток

| ППТ | Требование | Кого касается | Основание |
|---|---|---|---|
| [PPT-bidding-single-order](PPT-bidding-single-order.md) | У аукциона один порядок ценовых предложений; двух предложений на одном месте не бывает | exchange | NC-009#N7, N9 |
| [PPT-bidding-current-price-shared](PPT-bidding-current-price-shared.md) | Текущая наименьшая цена доводится до участников всех операторов | exchange | NC-009#N5; NC-003#N7; NC-002#N4 |
| [PPT-bidding-participant-identity](PPT-bidding-participant-identity.md) | В ценовом предложении участник обозначен так, что основной оператор отличает одного участника от двух | exchange | NC-009#N2, N8, N6 |
| [PPT-bidding-result-per-participant](PPT-bidding-result-per-participant.md) | По результату аукциона каждый оператор определяет исход для каждого своего участника | exchange | NC-009#N10; NC-010#N8, N9 |
| [PPT-collateral-release-trigger](PPT-collateral-release-trigger.md) | Оператор, удерживающий задаток победителя, узнаёт об исполнении или расторжении договора | exchange | NC-010#N9, N6; NC-011#N3, N9, N10 |

### Договор и исполнение

| ППТ | Требование | Кого касается | Основание |
|---|---|---|---|
| [PPT-execution-contract-id-unique](PPT-execution-contract-id-unique.md) | ID договора не повторяется у разных операторов | exchange | NC-011#N5, N7, N8, N9, N10, N4 |
| [PPT-execution-dispute-flag](PPT-execution-dispute-flag.md) | Спорное расторжение помечено в обмене и не входит в K3 до новой записи | exchange | NC-011#N13, N14; NC-003#N6 |

### Сроки

| ППТ | Требование | Кого касается | Основание |
|---|---|---|---|
| [PPT-operator-deadline-evidence](PPT-operator-deadline-evidence.md) | Моменты начала и конца сроков оператора фиксируются | operator | NC-008#N3, N6; NC-011#N4, N12; NC-006#N2, N4, N8, N14, N11; NC-002#N5 |

## Покрытие: пункт разбора → ППТ

Таблица проверяет, что каждый пункт разбора рассмотрен: у него есть ППТ либо записано, почему следствия нет. Это единственный обратный список, который ведётся вручную.

| Пункт разбора | ППТ либо причина отсутствия |
|---|---|
| NC-001#N1 | следствия нет: цель акта |
| NC-001#N2 | следствия нет: дата и область применения |
| NC-001#N3 | следствия нет: отсылка к Закону, текст которого не получен (пробел 4) |
| NC-001#N4 | следствия нет: предмет Положения |
| NC-001#N5 | следствия нет: состав акта |
| NC-001#N6 | следствия нет: кто проверяет заказчика по перечню, не сказано (пробел 9); обозначение заказчика — Q-010 |
| NC-001#N7 | следствия нет: определение объекта |
| NC-001#N8 | следствия нет: закрытость перечня и коды не определены (пробелы 1, 6, 9; Q-008) |
| NC-001#N9 | следствия нет: обязанность заказчика; состав объявления — NC-008#N5 |
| NC-001#N10 | следствия нет: ограничения нет — требование не возникает |
| NC-001#N11 | следствия нет: кто проверяет резидентство, не сказано (пробел 8) |
| NC-001#N12 | следствия нет: обязанности заказчиков и контролирующих органов |
| NC-001#N13 | следствия нет: обязанности заказчиков и контролирующих органов |
| NC-001#N14 | следствия нет: обязанности заказчиков и контролирующих органов |
| NC-001#N15 | следствия нет: основание вида закупки, требования к системе не предъявляет |
| NC-001#N16 | следствия нет: применимость условий Закона к специальному аукциону не определена (пробел 10, Q-005) |
| NC-001#N17 | следствия нет: противоречит объекту специального аукциона, вопрос юристу (пробел 10) |
| NC-002#N1 | следствия нет: определение |
| NC-002#N2 | roles-main-operator-known |
| NC-002#N3 | roles-main-operator-known |
| NC-002#N4 | exchange-no-home-advantage, announcement-full-content, bidding-current-price-shared |
| NC-002#N5 | operator-deadline-evidence |
| NC-002#N6 | следствия нет: ответственность заказчика |
| NC-002#N7 | следствия нет: отсылка к законодательству |
| NC-002#N8 | exchange-creator-signature |
| NC-003#N1 | следствия нет: определение; состав обмена раскрыт нормами областей |
| NC-003#N2 | следствия нет: способ назван, условия — технический регламент (пробел 1) |
| NC-003#N3 | следствия нет: предмет приложения |
| NC-003#N4 | exchange-creator-signature |
| NC-003#N5 | exchange-creator-signature |
| NC-003#N6 | exchange-correction-link, execution-dispute-flag |
| NC-003#N7 | exchange-no-home-advantage, bidding-current-price-shared |
| NC-003#N8 | следствия нет: состав копии и записи для портала не определён (пробел 4, Q-003) |
| NC-003#N9 | следствия нет: функция портала; сверка рейтинга — NC-006 |
| NC-003#N10 | следствия нет: обязанность уполномоченного органа |
| NC-003#N11 | следствия нет: перечень функций интеграции, раскрыт нормами областей |
| NC-003#N12 | следствия нет: технический регламент не получен (пробел 1) |
| NC-003#N13 | следствия нет: технический регламент не получен (пробел 1) |
| NC-003#N14 | следствия нет: технический регламент не получен (пробел 1) |
| NC-003#N15 | следствия нет: меры безопасности не заданы (пробел 7) |
| NC-003#N16 | следствия нет: начало срока и состав журнала не определены (пробел 8); срок назван нормой |
| NC-003#N17 | следствия нет: способ доступа не задан |
| NC-004#N1 | следствия нет: определение |
| NC-004#N2 | long-list-single-writer, long-list-record-history |
| NC-004#N3 | long-list-single-writer |
| NC-004#N4 | long-list-deadline-evidence |
| NC-004#N5 | long-list-recurring-checks |
| NC-004#N6 | long-list-record-structure |
| NC-004#N7 | long-list-deadline-evidence |
| NC-004#N8 | long-list-record-distribution, long-list-record-structure |
| NC-004#N9 | long-list-record-structure |
| NC-004#N10 | long-list-record-structure |
| NC-004#N11 | long-list-single-writer, long-list-record-history |
| NC-004#N12 | long-list-recurring-checks |
| NC-004#N13 | long-list-error-report, long-list-single-writer |
| NC-004#N14 | long-list-error-report, long-list-deadline-evidence, long-list-single-writer |
| NC-004#N15 | long-list-record-history |
| NC-005#N1 | следствия нет: повторило бы норму |
| NC-005#N2 | следствия нет: предмет Методики |
| NC-005#N3 | следствия нет: момент отсчёта периода не определён (пробел 8) |
| NC-005#N4 | следствия нет: шкала задана нормой |
| NC-005#N5 | rating-identical-result |
| NC-005#N6 | следствия нет: формула; обозначения неоднозначны (пробел 1) |
| NC-005#N7 | rating-empty-base-distinct |
| NC-005#N8 | следствия нет: формула; охват не назван (пробелы 1, 2) |
| NC-005#N9 | rating-empty-base-distinct |
| NC-005#N10 | следствия нет: формула (пробелы 1–3) |
| NC-005#N11 | следствия нет: случай без договоров не описан (пробел 3) |
| NC-005#N12 | следствия нет: формула; охват не назван (пробел 2) |
| NC-005#N13 | rating-empty-base-distinct |
| NC-005#N14 | следствия нет: формула |
| NC-005#N15 | следствия нет: применение порогов — у комиссии на портале (NC-007) |
| NC-005#N16 | следствия нет: ограничение отсутствует |
| NC-005#N17 | следствия нет: назначение правила не названо (пробелы 5, 10) |
| NC-005#N18 | следствия нет: влияние на знаменатели не определено (пробел 9) |
| NC-005#N19 | следствия нет: источник назван нормой; состав сведения — NC-011#N10 |
| NC-005#N20 | следствия нет: примеры |
| NC-005#N21 | следствия нет: примеры |
| NC-006#N1 | rating-identical-result |
| NC-006#N2 | reconciliation-common-keys, operator-deadline-evidence |
| NC-006#N3 | reconciliation-common-input, reconciliation-common-keys |
| NC-006#N4 | rating-identical-result, reconciliation-common-input, operator-deadline-evidence |
| NC-006#N5 | rating-identical-result, reconciliation-outcome-known |
| NC-006#N6 | rating-identical-result, reconciliation-common-input, reconciliation-outcome-known |
| NC-006#N7 | reconciliation-outcome-known |
| NC-006#N8 | reconciliation-outcome-known, operator-deadline-evidence |
| NC-006#N9 | reconciliation-previous-day-kept, reconciliation-outcome-known |
| NC-006#N10 | reconciliation-common-input, reconciliation-previous-day-kept |
| NC-006#N11 | operator-deadline-evidence |
| NC-006#N12 | rating-fact-traceability |
| NC-006#N13 | rating-fact-traceability |
| NC-006#N14 | exchange-correction-link, operator-deadline-evidence |
| NC-007#N1 | short-list-admission-check |
| NC-007#N2 | следствия нет: действие комиссии на портале |
| NC-007#N3 | следствия нет: приложения 7 нет (пробел 1) |
| NC-007#N4 | short-list-admission-check |
| NC-007#N5 | следствия нет: состав и статус комиссии — вне обмена операторов |
| NC-007#N6 | следствия нет: состав и статус комиссии — вне обмена операторов |
| NC-007#N7 | следствия нет: состав и статус комиссии — вне обмена операторов |
| NC-007#N8 | следствия нет: состав и статус комиссии — вне обмена операторов |
| NC-007#N9 | следствия нет: состав и статус комиссии — вне обмена операторов |
| NC-007#N10 | следствия нет: состав и статус комиссии — вне обмена операторов |
| NC-007#N11 | следствия нет: работа кабинета комиссии на портале |
| NC-007#N12 | следствия нет: работа кабинета комиссии на портале |
| NC-007#N13 | следствия нет: работа кабинета комиссии на портале |
| NC-007#N14 | следствия нет: работа кабинета комиссии на портале |
| NC-007#N15 | short-list-admission-check, short-list-decision-intake |
| NC-007#N16 | следствия нет: действия секретаря и портала |
| NC-007#N17 | следствия нет: действия секретаря и портала |
| NC-007#N18 | следствия нет: источник справки и пояснений не определён (пробел 9) |
| NC-007#N19 | следствия нет: действие представителя оператора в кабинете портала; способ не определён (пробелы 10, 11) |
| NC-007#N20 | следствия нет: голосование на портале |
| NC-007#N21 | следствия нет: голосование на портале |
| NC-007#N22 | short-list-decision-intake |
| NC-007#N23 | следствия нет: голосование на портале |
| NC-007#N24 | следствия нет: голосование на портале |
| NC-007#N25 | следствия нет: голосование на портале |
| NC-007#N26 | следствия нет: голосование на портале |
| NC-007#N27 | следствия нет: голосование на портале |
| NC-007#N28 | следствия нет: голосование на портале |
| NC-007#N29 | short-list-decision-intake |
| NC-007#N30 | short-list-decision-intake |
| NC-007#N31 | следствия нет: работа портала и секретаря |
| NC-007#N32 | следствия нет: работа портала и секретаря |
| NC-007#N33 | следствия нет: приложения 7 нет (пробел 1) |
| NC-008#N1 | следствия нет: действие заказчика до оператора |
| NC-008#N2 | следствия нет: шаг заказчика; роль основного оператора — NC-002#N3 |
| NC-008#N3 | announcement-full-content, operator-deadline-evidence |
| NC-008#N4 | следствия нет: возврат заказчику — без межоператорского обмена |
| NC-008#N5 | announcement-full-content |
| NC-008#N6 | operator-deadline-evidence |
| NC-008#N7 | roles-main-operator-known, exchange-no-home-advantage, announcement-full-content |
| NC-008#N8 | announcement-full-content |
| NC-008#N9 | short-list-admission-check |
| NC-008#N10 | следствия нет: проект задаёт своё размещение у всех операторов (NC-008#N7, N8); соотношение — пробел 10, Q-014 |
| NC-008#N11 | следствия нет: срок расходится с проектом (пробел 8, Q-005) |
| NC-008#N12 | следствия нет: состав расходится с проектом (пробел 9, Q-005) |
| NC-008#N13 | следствия нет: запрет адресован заказчику; вывод повторил бы норму |
| NC-008#N14 | следствия нет: где возникает заявка при нескольких операторах, не определено (пробел 10, Q-014) |
| NC-009#N1 | следствия нет: принцип |
| NC-009#N2 | bidding-participant-identity |
| NC-009#N3 | следствия нет: право заказчика |
| NC-009#N4 | следствия нет: повторило бы норму; приём предложений — Q-001 |
| NC-009#N5 | bidding-current-price-shared |
| NC-009#N6 | roles-main-operator-known, bidding-participant-identity |
| NC-009#N7 | exchange-no-home-advantage, bidding-single-order |
| NC-009#N8 | bidding-participant-identity |
| NC-009#N9 | bidding-single-order |
| NC-009#N10 | bidding-result-per-participant |
| NC-009#N11 | следствия нет: размер шага не задан (пробел 14, Q-001) |
| NC-009#N12 | следствия нет: связь обеспечения с допуском — пробел 13, Q-002 |
| NC-009#N13 | следствия нет: вывод повторил бы норму; в проекте то же — NC-009#N4 |
| NC-009#N14 | следствия нет: раскрытие участников при нескольких операторах не определено (пробел 12, Q-001) |
| NC-009#N15 | следствия нет: победитель покрыт проектом (NC-009#N8); правило окончания — пробел 4, Q-001 |
| NC-009#N16 | следствия нет: применимость к специальному аукциону не определена (пробел 11, Q-016) |
| NC-009#N17 | следствия нет: применимость к специальному аукциону не определена (пробел 11, Q-016) |
| NC-009#N18 | следствия нет: расходится с проектом (пробел 10, Q-005) |
| NC-009#N19 | следствия нет: расходится с проектом (пробел 10, Q-005) |
| NC-010#N1 | следствия нет: размер задан нормой |
| NC-010#N2 | следствия нет: размер задан нормой |
| NC-010#N3 | следствия нет: кто и когда перечисляет, не сказано (пробел 6) |
| NC-010#N4 | следствия нет: расчёты между операторами не описаны (пробел 8) |
| NC-010#N5 | следствия нет: расчёты заказчика со своим оператором |
| NC-010#N6 | collateral-release-trigger |
| NC-010#N7 | следствия нет: момент внесения и размер не определены (пробелы 1, 3; Q-002) |
| NC-010#N8 | bidding-result-per-participant |
| NC-010#N9 | bidding-result-per-participant, collateral-release-trigger |
| NC-010#N10 | следствия нет: состав и получатели не определены (пробел 7, Q-002) |
| NC-010#N11 | следствия нет: размер и потолок заданы нормой; вывод повторил бы пункт |
| NC-010#N12 | следствия нет: проект отсылает к ПКМ-276 только за размером; применимость отклонения к специальному аукциону не определена (пробел 3, Q-002) |
| NC-011#N1 | следствия нет: где подписывается договор, не определено (пробел 9) |
| NC-011#N2 | следствия нет: условия договора |
| NC-011#N3 | collateral-release-trigger |
| NC-011#N4 | rating-fact-traceability, execution-contract-id-unique, operator-deadline-evidence |
| NC-011#N5 | reconciliation-common-keys, execution-contract-id-unique |
| NC-011#N6 | следствия нет: ID лота и его связь с договором не определены (пробел 5) |
| NC-011#N7 | execution-contract-id-unique |
| NC-011#N8 | execution-contract-id-unique |
| NC-011#N9 | collateral-release-trigger, execution-contract-id-unique |
| NC-011#N10 | collateral-release-trigger, execution-contract-id-unique |
| NC-011#N11 | следствия нет: кто вносит сведения, не сказано (пробел 7) |
| NC-011#N12 | operator-deadline-evidence |
| NC-011#N13 | execution-dispute-flag |
| NC-011#N14 | exchange-correction-link, execution-dispute-flag |
| NC-011#N15 | следствия нет: состав прошлых сведений не определён (пробел 2) |

Таблица охватывает все 185 пунктов 11 концептов. Теги даны без приставки `PPT-`.

## Покрытие: принятое решение → ППТ

Рассмотрено 2026-12-10 по поручению пользователя ([SRC-010](../../../incoming/session/2026-12-10-decision-process.md)). Основанием служат только принятые решения; ADR-002, ADR-003, ADR-004, RFC-001, RFC-002 и все вопросы на эту дату не приняты. Оценка — AI-агента, человеком не проверена.

Актуализация 2026-12-11: предложения ADR-002/003 перенесены в базовые [RFC-004](../../proposals/RFC-004-auction-master.md) и [RFC-005](../../proposals/RFC-005-command-event-read.md), draft · по [SRC-015](../../../incoming/session/2026-12-11-foundational-rfcs.md). Перенос не делает их принятыми основаниями ППТ; прежние пути сохранены для истории.

Актуализация 2026-12-14: решением проекта приняты базовые [RFC-004](../../proposals/RFC-004-auction-master.md) ([ADR-007](../../adr/ADR-007-auction-master.md)), [RFC-005](../../proposals/RFC-005-command-event-read.md) ([ADR-008](../../adr/ADR-008-command-event-read.md)), транспорт прямого HTTPS-обмена и вебхуков с `Idempotency-Key` — [RFC-006](../../proposals/RFC-006-https-webhooks.md) ([ADR-006](../../adr/ADR-006-https-webhooks.md)), базовый провод в тийинах и конвертах — [RFC-010](../../proposals/RFC-010-money-envelopes-and-actors.md) ([ADR-009](../../adr/ADR-009-money-envelopes-and-actors.md)), владение оригиналом Short list и кабинетом комиссии на специальном информационном портале — [Q-006](../../questions/Q-006-admission-owner.md) (`agreed`), а также базовые версии `v1` предметных протоколов [RFC-007](../../proposals/RFC-007-special-auction-state-commands-events.md), [RFC-008](../../proposals/RFC-008-prequalification-long-short-list.md) и [RFC-009](../../proposals/RFC-009-contract-execution-and-nightly-rating.md) ([пачки на подпись](../../proposals/signoff-packs.md)) · по [SRC-016](../../../incoming/session/2026-12-14-https-webhooks-transport.md)–[SRC-020](../../../incoming/session/2026-12-14-rfc-signoff-packs-and-audit.md); прежний RFC-002 переведён в `superseded`.

| Решение | Положение | ППТ либо причина отсутствия |
|---|---|---|
| [ADR-001](../../adr/ADR-001-central-portal.md) | ЦП координирует общий процесс | следствия нет: в части отдельных аукционов заменено принятым [ADR-007](../../adr/ADR-007-auction-master.md) ([RFC-004](../../proposals/RFC-004-auction-master.md)) |
| ADR-001 | Hayotbirja и другие операторы имеют одинаковую роль | следствия нет: вывод совпал бы с текстом решения; равенство условий обмена уже покрыто из нормы — exchange-no-home-advantage |
| ADR-001 | Организации общие и не принадлежат операторам | следствия нет: единая идентичность организаций названа в самом решении («Последствия»); способ — выбор, [Q-010](../../questions/Q-010-company-matching.md) |
| ADR-001 | Связь организации с ведущим оператором — внутренняя сущность ЦП | следствия нет: противоречит норме ([NC-004#N9](../../../concepts/nc-004-long-list.md#N9)), пересмотр — [Q-009](../../questions/Q-009-leading-operator.md) |
| ADR-001 | Допуск ведётся в ЦП; площадки получают его состояние и изменения | следствия нет: уточнено принятым решением [Q-006](../../questions/Q-006-admission-owner.md) (`agreed` — оригинал Short list и кабинет комиссии ведёт внешний специальный портал) |
| ADR-001 | Площадки передают сведения для квалификации и рейтинга | следствия нет: покрыто требованиями из нормы (разделы Long list, «Рейтинг и сверка», «Договор и исполнение») |
| ADR-001 | ЭЦП — внешняя интеграция; авторизация — внутренняя система прав | следствия нет: вывод совпал бы с текстом решения |
| [ADR-005](../../adr/ADR-005-knowledge-homes.md) | Дома знаний | следствия нет: порядок ведения документации, к системе требований не предъявляет |
| [ADR-006](../../adr/ADR-006-https-webhooks.md) / [RFC-006](../../proposals/RFC-006-https-webhooks.md) | Прямой HTTPS (`POST` для команд и вебхуков с `Idempotency-Key`, `GET` для чтения) без WebSocket и общей шины | следствия нет: обязанности поддерживать входящий HTTPS-эндпоинт, исходящую очередь повторов и хранение ключей дедупликации названы в самом решении («Последствия»); конкретные маршруты, аутентификация, таймауты и сроки хранения — выбор в [Q-012](../../questions/Q-012-operation-delivery.md) |
| [ADR-007](../../adr/ADR-007-auction-master.md) / [RFC-004](../../proposals/RFC-004-auction-master.md) | Площадка создания — единственный мастер конкретного аукциона | следствия нет: известность одного основного оператора уже покрыта из нормы ([PPT-roles-main-operator-known](PPT-roles-main-operator-known.md)), маршрутизация команд мастеру и запрет второго мастера названы в самом решении; формат глобального ID и правила гонок ставок — выбор в [Q-007](../../questions/Q-007-auction-id.md), [Q-001](../../questions/Q-001-bid-authority.md) |
| [ADR-008](../../adr/ADR-008-command-event-read.md) / [RFC-005](../../proposals/RFC-005-command-event-read.md) | Идемпотентные команды и события (повторы отправителем, дедупликация получателем, запрос операции по ключу) и обычное чтение со снимком | следствия нет: обязанности исходящего журнала, таблицы дедупликации, запроса статуса по ключу и чтения снимка прямо записаны в тексте решения; конкретные TTL, расписание повторов и коды ответов — выбор в [Q-012](../../questions/Q-012-operation-delivery.md) |
| [Q-006](../../questions/Q-006-admission-owner.md) (`agreed`) | Оригинал Short list и кабинет комиссии ведёт внешний специальный информационный портал (`special_portal`), передавая решения и допуски операторам | следствия нет: проверка включения в Short list при приёме ставок и автоматический приём/публикация решений комиссии с портала уже покрыты из нормы ([PPT-short-list-admission-check](PPT-short-list-admission-check.md), [PPT-short-list-decision-intake](PPT-short-list-decision-intake.md)), а конкретные маршруты и схемы оформлены в [RFC-008](../../proposals/RFC-008-prequalification-long-short-list.md) |
| [ADR-009](../../adr/ADR-009-money-envelopes-and-actors.md) / [RFC-010](../../proposals/RFC-010-money-envelopes-and-actors.md) (`agreed`) | Деньги в целых тийинах (`Money`, `PriceMoney`), единые конверты с подписью и `state_version`, 5 сетевых акторов | следствия нет: все правила представления сумм и конвертов прямо заданы в самом решении и [common.tsp](../../integrations/platforms/schemas/common.tsp); подпись создателя и ссылка исправления уже покрыты из нормы ([PPT-exchange-creator-signature](PPT-exchange-creator-signature.md), [PPT-exchange-correction-link](PPT-exchange-correction-link.md)) |
| [RFC-007](../../proposals/RFC-007-special-auction-state-commands-events.md), [RFC-008](../../proposals/RFC-008-prequalification-long-short-list.md), [RFC-009](../../proposals/RFC-009-contract-execution-and-nightly-rating.md) (`agreed`, v1) | Базовые статусные модели, команды, события и TypeSpec-схемы спецаукциона, предотбора, договоров и ночной сверки рейтинга | следствия нет: эти RFC сами являются конкретной реализацией существующих 29 ППТ на уровне протокола обмена, а оставшиеся нормативные пробелы явно вынесены в открытые вопросы `Q-*` |

Итог: из принятых решений ADR-001, ADR-005..009, Q-006 и RFC-004..010 отдельных новых карточек ППТ не выведено: их прямые обязанности названы в самих решениях и TypeSpec-схемах либо уже покрыты 29 ППТ из нормы, а оставшиеся параметры относятся к выборам в открытых вопросах Q.
