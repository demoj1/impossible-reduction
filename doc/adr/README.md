# Архитектурные решения

- [ADR-001 — ЦП и границы операторов](ADR-001-central-portal.md) — accepted, положения из беседы.
- [ADR-002 — прежний путь](ADR-002-auction-master.md) — superseded; предложение перенесено в базовый [RFC-004](../proposals/RFC-004-auction-master.md) и принято в [ADR-007](ADR-007-auction-master.md).
- [ADR-003 — прежний путь](ADR-003-command-event-read.md) — superseded; предложение перенесено в базовый [RFC-005](../proposals/RFC-005-command-event-read.md) и принято в [ADR-008](ADR-008-command-event-read.md).

- [ADR-004 — API мастера для чтения состояния](ADR-004-auction-state-api.md) — proposed; решение проекта не принято, лист — RFC-001.
- [ADR-005 — Дома знаний: разбор нормы, ППТ и решения](ADR-005-knowledge-homes.md) — accepted 2026-12-10, решение пользователя (SRC-010); порядок ведения документации.
- [ADR-006 — Прямой HTTPS-обмен (команды, вебхуки событий и чтение) между операторами](ADR-006-https-webhooks.md) — accepted 2026-12-14, решение проекта ([SRC-016](../../incoming/session/2026-12-14-https-webhooks-transport.md)); лист — [RFC-006](../proposals/RFC-006-https-webhooks.md), заменяет прежнее предложение о WebSocket ([RFC-002](../proposals/RFC-002-websocket.md)).
- [ADR-007 — Площадка создания — мастер конкретного аукциона](ADR-007-auction-master.md) — accepted 2026-12-14, решение проекта ([SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md)); лист — [RFC-004](../proposals/RFC-004-auction-master.md); частично заменяет ADR-001 по координации отдельных аукционов.
- [ADR-008 — Надёжная доставка команд и событий по ключу идемпотентности и обычное чтение](ADR-008-command-event-read.md) — accepted 2026-12-14, решение проекта ([SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md)); лист — [RFC-005](../proposals/RFC-005-command-event-read.md).
- [ADR-009 — Денежные суммы в тийинах (`Money`, `PriceMoney`), единые конверты и акторы обмена](ADR-009-money-envelopes-and-actors.md) — accepted 2026-12-14, решение проекта ([SRC-017](../../incoming/session/2026-12-14-accept-foundational-rfcs-and-auction-typespec.md), [SRC-020](../../incoming/session/2026-12-14-rfc-signoff-packs-and-audit.md)); лист — [RFC-010](../proposals/RFC-010-money-envelopes-and-actors.md).

Перенос ADR-002/003 в приоритетные RFC выполнен по [SRC-015](../../incoming/session/2026-12-11-foundational-rfcs.md) · прямо; старые номера и пути сохранены для истории.

Новые варианты обсуждай в [RFC](../proposals/README.md); ADR фиксирует выбор по [шаблону](../templates/adr.md). ADR в proposed допустим как проект будущего решения. accepted ставится по решению проекта — прямому решению пользователя либо agreed-версии связанного RFC или Q ([порядок](../participants.md)); позиции операторов здесь не дублируются.

Основание введения RFC: [SRC-008](../../incoming/session/2026-12-10-api-websocket-rfc.md) — поручение пользователя · прямо.

Нормы ПКМ записаны в разборе [concepts/](../../concepts/README.md), выводы из них — в [ППТ](../requirements/preproject/README.md); [ВТР](../requirements/regulator/README.md) — прежняя форма, все карточки закрыты. Новые ADR ссылаются на применимые ППТ и пункты разбора и описывают выбранную реализацию; внешние требования не переименовываем в архитектурные решения.
