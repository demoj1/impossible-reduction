# Текущее состояние

Обновлено: 2026-12-14.

Текущая позиция проекта: у каждой площадки свой мини-ЦП; создатель аукциона объявляет себя мастером и ведёт аукцион, тогда как оригинал Short list и кабинет комиссии ведутся на внешнем специальном информационном портале ([Q-006](questions/Q-006-admission-owner.md), `agreed`). Операторы — UZEX, EBIRJA, Hayotbirja, Cooperation. Решения сейчас принимает проект; операторы подключаются по мере работы, итоговое ТЗ и протокол согласуются вместе — [порядок](participants.md). Решением проекта приняты три базовых столпа обмена: мастерство площадки создания ([RFC-004](proposals/RFC-004-auction-master.md), [ADR-007](adr/ADR-007-auction-master.md)), идемпотентные команды/события с обычным чтением ([RFC-005](proposals/RFC-005-command-event-read.md), [ADR-008](adr/ADR-008-command-event-read.md)) и транспорт HTTPS + вебхуки ([RFC-006](proposals/RFC-006-https-webhooks.md), [ADR-006](adr/ADR-006-https-webhooks.md)). Позиции операторов по принятым решениям пока `pending`.

Первоначальная модель выделяла допуск и закупку. Черновик [RFC-003](proposals/RFC-003-external-api-by-state.md) уточняет верхний уровень и внешний API по состояниям · по [SRC-014](../incoming/session/2026-12-11-business-objects-external-api.md); методы пока не утверждены. Владение допуском закреплено за специальным информационным порталом — [Q-006](questions/Q-006-admission-owner.md) (`agreed`, [SRC-018](../incoming/session/2026-12-14-prequalification-lists-design.md)). Прежняя схема единственного ЦП и ADR-001 требуют пересмотра; они отражают предыдущую итерацию.

Исторические границы: [ADR-001](adr/ADR-001-central-portal.md). Источники: [реестр](../incoming/README.md).

Базовые [RFC-004 о мастере аукциона](proposals/RFC-004-auction-master.md) ([ADR-007](adr/ADR-007-auction-master.md)) и [RFC-005 о гарантиях обмена](proposals/RFC-005-command-event-read.md) ([ADR-008](adr/ADR-008-command-event-read.md)) приняты решением проекта (`agreed`) · по [SRC-017](../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md). На них опираются черновики RFC-001/003/007/008/009 и принятый по транспорту [RFC-006](proposals/RFC-006-https-webhooks.md).

Модель обмена конкретизируется в [контракте](integrations/platforms/exchange.md), draft, поверх принятого HTTPS-транспорта с вебхуками и `Idempotency-Key` ([ADR-006](adr/ADR-006-https-webhooks.md)) и принятых гарантий [ADR-008](adr/ADR-008-command-event-read.md). [Q-012](questions/Q-012-operation-delivery.md) остаётся открытым для прикладных параметров реализации.

Сейчас собираем [форматы площадок](integrations/platforms/README.md). Порядок принятия решений и операторы — в [участниках](participants.md).

## Что уже есть

- [Разбор дефектов ночной хеш-сверки и методики `K1–K4`](research/rating-reconciliation-critique.md), [RFC-009](proposals/RFC-009-contract-execution-and-nightly-rating.md), draft, и [полный путь договоров и ночного рейтинга](integrations/platforms/rating-and-execution-lifecycle.md) — доказательство 7 системных поломок буквального ночного хеш-консенсуса с числовыми примерами и полный формат обмена событиями договоров (`NC-011`, флаг спора и разблокировка задатка победителя) и суточного цикла рейтинга (`02:00 / 04:00 / 06:00`) без закрытия открытых вопросов `Q-004`, `Q-011`, `Q-016`, `Q-019` · по [SRC-019](../incoming/session/2026-12-14-rating-critique-and-exchange.md).
- [Полный путь предотбора: Long list, комиссия и Short list](integrations/platforms/prequalification-lifecycle.md) и [RFC-008](proposals/RFC-008-prequalification-long-short-list.md), draft — сквозной сценарий и TypeSpec-модели предварительного отбора: двухуровневый статус в `LongListRecord` у ведущего оператора, сообщения об ошибках (`<= 3` р.д.), смена ведущего оператора с историей, а также сессии комиссии, решения и записи допуска `ShortListAdmission` (`участник × код КТРУ`) на специальном портале · по [SRC-018](../incoming/session/2026-12-14-prequalification-lists-design.md).
- [Полный путь «специального аукциона»: от создания до закрытия](integrations/platforms/auction-lifecycle.md) — сквозное межоператорское руководство с JSON-примерами: выход аукциона в обмен (`auction.announced`), получение другими площадками, предблокировка задатка и подача ставки, приём и рассылка чужих ставок, движение по статусам и закрытие (`completed` / `failed`).
- [RFC-007: статусная модель, команды и события спецаукциона](proposals/RFC-007-special-auction-state-commands-events.md), draft, и компилируемый пакет [TypeSpec-схем](integrations/platforms/schemas/README.md) — формальные схемы всех трёх контуров обмена (`SpecialAuction`, предотбор `LongListRecord` / `ShortListAdmission`, исполнение договоров `ContractRecord` и ночной рейтинг `RatingResultTable`) · по [SRC-017](../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md), [SRC-018](../incoming/session/2026-12-14-prequalification-lists-design.md), [SRC-019](../incoming/session/2026-12-14-rating-critique-and-exchange.md).
- [Действующий аукцион Hayotbirja (`reduction`)](integrations/platforms/hayotbirja/formats/auction.md) по коду `ms_pp` и его [сравнение со спецаукционом](research/hayotbirja-vs-special-auction.md).
- [RFC-003: внешний API мастера по состояниям](proposals/RFC-003-external-api-by-state.md), draft — общий список «объект → статус → метод» по трём объектам · см. RFC.

- [Сравнение API мастера и локальных копий](research/auction-state-placement.md) — инженерная оценка по обсуждению; [RFC-001](proposals/RFC-001-auction-state.md) и [ADR-004](adr/ADR-004-auction-state-api.md) предлагают API по умолчанию (решения проекта по ним нет · см. [SRC-008](../incoming/session/2026-12-10-api-websocket-rfc.md)). По транспорту принят прямой HTTPS-обмен и вебхуки с `Idempotency-Key` — [RFC-006](proposals/RFC-006-https-webhooks.md) (agreed), [ADR-006](adr/ADR-006-https-webhooks.md) (accepted) · по [SRC-016](../incoming/session/2026-12-14-https-webhooks-transport.md); прежний [RFC-002](proposals/RFC-002-websocket.md) о WebSocket — superseded.

- [Организации Hayotbirja для торгов](integrations/platforms/hayotbirja/formats/organizations.md): минимальные поля, branches и источники. [Q-010](questions/Q-010-company-matching.md) — сопоставление компаний с учётом филиалов.

- Дома знаний разделены ([ADR-005](adr/ADR-005-knowledge-homes.md), accepted): норма — в [разборе по пунктам](../concepts/README.md), вывод из неё — в [ППТ](requirements/preproject/README.md), выбор — в Q/RFC/ADR. Перенесены все одиннадцать областей; ссылки в вопросах, RFC и ADR ведут на пункты разбора.

- [101 карточка ВТР из проекта ПКМ](requirements/regulator/README.md) — прежняя форма записи нормы; все закрыты, норма перенесена в [разбор по пунктам](../concepts/README.md) (185 пунктов), выводы — в [29 ППТ](requirements/preproject/README.md). Охвачены все пункты полученных приложений 1–6: [покрытие источника](requirements/regulator/coverage.md), перечни 21 заказчика и 83 работ/услуг. Приложение 7 остаётся пробелом.

- [Проект ПКМ и сверка](research/pkm-2026-11-10.md): основной оператор ведёт аукцион, специальный портал ведёт Short list и комиссию. Ведущий оператор входит в общую запись Long list — требуется пересмотр прежнего INT. Приложение 7 не получено.

- [Данные КТРУ у Hayotbirja для участников](integrations/platforms/hayotbirja/formats/ktru.md): источник RMQ, поля хранения, примеры из тестовой БД и ограничения.

- Входящие DOCX EBIRJA и их [разбор](research/ebirja.md).
- [Список сущностей](model/entities.md), предварительные [состояния и операции](model/lifecycles.md).
- [Карта интеграций](diagrams/cp-integration-map.svg), карточки источников и обмена.
- Вопросы, сценарии и шаблоны для продолжения работы.

## Следующая итерация

1. Разрешить [Q-001](questions/Q-001-bid-authority.md): кто окончательно принимает ставку.
2. Уточнить сведения квалификации и договоров, которые нужны ЦП.
3. Для каждой операции назначить инициатора, принимающего решение и получателей результата.
4. Проверить статусы на сценариях смены оператора, исключения во время торгов и исправления исполнения.

Открытые вопросы находятся в [реестре](questions/README.md). Документы EBIRJA не содержат готового межоператорского протокола.
