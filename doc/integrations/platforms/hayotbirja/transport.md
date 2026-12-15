# Транспорт Hayotbirja

Статус общего протокола: принят проектом (`agreed`: [RFC-005](../../../proposals/RFC-005-command-event-read.md), [RFC-006](../../../proposals/RFC-006-https-webhooks.md), [RFC-010](../../../proposals/RFC-010-money-envelopes-and-actors.md), [RFC-011](../../../proposals/RFC-011-idempotency-header-and-state-version.md), [schemas/main.tsp](../schemas/main.tsp)).\
Статус стендового подключения: базовые URL и сертификаты для межоператорского стенда ещё не назначены ([Q-012](../../../questions/Q-012-operation-delivery.md)).

| Параметр | Целевое правило проекта (`Пачки 1–2`) | Статус стенда Hayotbirja |
|---|---|---|
| Протокол и направление | Прямой HTTPS: синхронные `POST`-команды, `POST`-вебхуки событий и `GET` для чтения ([ADR-006](../../../adr/ADR-006-https-webhooks.md)) | Межоператорские эндпоинты из [main.tsp](../schemas/main.tsp) ещё не развёрнуты |
| Повторы и идемпотентность | HTTP-заголовок `Idempotency-Key` на командах, outbox у отправителя, дедупликация у получателя ([ADR-008](../../../adr/ADR-008-command-event-read.md), [RFC-011](../../../proposals/RFC-011-idempotency-header-and-state-version.md)) | Требуется реализация под схему [common.tsp](../schemas/common.tsp); параметры эксплуатации — [Q-012](../../../questions/Q-012-operation-delivery.md) |
| Защита от старых событий | Монотонный `state_version` в `EventEnvelope` + чтение снимка `HTTPS GET` | Проектная спецификация `v0.4` |
| Подпись сообщений | `OperatorSignature` (`pkcs7_b64`) в конверте ([ADR-009](../../../adr/ADR-009-money-envelopes-and-actors.md)) | Профиль проверки сертификатов согласуется в [Q-012](../../../questions/Q-012-operation-delivery.md) |
| Тестовый `base_url` и mTLS | Публикуется в реестре стендов участников | Не назначен (секреты в репозиторий не помещать) |
