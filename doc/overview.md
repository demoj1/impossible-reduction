# Текущее состояние

Обновлено: 2026-12-14.

Текущая позиция проекта: у каждой площадки свой мини-ЦП; создатель аукциона объявляет себя мастером и ведёт аукцион. Операторы — UZEX, EBIRJA, Hayotbirja, Cooperation. Решения сейчас принимает проект; операторы подключаются по мере работы, итоговое ТЗ и протокол согласуются вместе — [порядок](participants.md). Решением проекта принят межоператорский транспорт HTTPS + вебхуки ([RFC-006](proposals/RFC-006-https-webhooks.md), [ADR-006](adr/ADR-006-https-webhooks.md)); решений проекта по открытым вопросам и позиций операторов пока нет.

Первоначальная модель выделяла допуск и закупку. Черновик [RFC-003](proposals/RFC-003-external-api-by-state.md) уточняет верхний уровень и внешний API по состояниям · по [SRC-014](../incoming/session/2026-12-11-business-objects-external-api.md); методы пока не утверждены. Владение допуском при нескольких мини-ЦП — [Q-006](questions/Q-006-admission-owner.md). Прежняя схема единственного ЦП и ADR-001 требуют пересмотра; они отражают предыдущую итерацию.

Исторические границы: [ADR-001](adr/ADR-001-central-portal.md). Источники: [реестр](../incoming/README.md).

Первый приоритет — базовые [RFC-004 о мастере аукциона](proposals/RFC-004-auction-master.md) и [RFC-005 о гарантиях обмена](proposals/RFC-005-command-event-read.md), оба draft. В них перенесены предложения ADR-002 и ADR-003 · по [SRC-015](../incoming/session/2026-12-11-foundational-rfcs.md). На них опираются черновики RFC-001/003 и принятый по транспорту [RFC-006](proposals/RFC-006-https-webhooks.md); перенос не означает принятие базовых предложений.

Модель обмена конкретизируется в [контракте](integrations/platforms/exchange.md), draft, поверх принятого HTTPS-транспорта с вебхуками и `Idempotency-Key` ([ADR-006](adr/ADR-006-https-webhooks.md)) и направления RFC-005. [Q-012](questions/Q-012-operation-delivery.md) остаётся открытым для параметров реализации.

Сейчас собираем [форматы площадок](integrations/platforms/README.md). Порядок принятия решений и операторы — в [участниках](participants.md).

## Что уже есть

- [RFC-003: внешний API мастера по состояниям](proposals/RFC-003-external-api-by-state.md), draft — список «объект → статус → метод» с кандидатами и открытыми полномочиями · см. RFC.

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
