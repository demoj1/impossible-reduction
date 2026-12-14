# Транспорт Hayotbirja

Статус общего протокола: принят проектом (`agreed`: [RFC-005](../../../proposals/RFC-005-command-event-read.md), [RFC-006](../../../proposals/RFC-006-https-webhooks.md), [RFC-010](../../../proposals/RFC-010-money-envelopes-and-actors.md), [schemas/main.tsp](../schemas/main.tsp)).\
Статус стендового подключения: базовые URL и сертификаты для межоператорского стенда ещё не назначены ([Q-012](../../../questions/Q-012-operation-delivery.md)).

| Параметр | Целевое правило проекта (`Пачки 1–2`) | Фактический стенд Hayotbirja |
|---|---|---|
| Протокол и направление | Прямой HTTPS: `POST` для команд владельцу и вебхуков событий, `GET` для чтения ([ADR-006](../../../adr/ADR-006-https-webhooks.md)) | Шлюз `gateway` поддерживает HTTPS; выделенные маршруты `/v1/...` ещё не развёрнуты |
| Повторы и идемпотентность | Обязательный `Idempotency-Key` (`idempotency_key`), outbox у отправителя, дедупликация у получателя ([ADR-008](../../../adr/ADR-008-command-event-read.md)) | Требуется реализация под схему [common.tsp](../schemas/common.tsp); TTL и ретраи — [Q-012](../../../questions/Q-012-operation-delivery.md) |
| Защита от старых событий | Монотонный `state_version` в `EventEnvelope` + чтение снимка `HTTPS GET` | Проектная спецификация `v0.3` |
| Подпись сообщений | `OperatorSignature` (`pkcs7_b64`) в конверте ([ADR-009](../../../adr/ADR-009-money-envelopes-and-actors.md)) | Профиль проверки сертификатов согласуется в [Q-012](../../../questions/Q-012-operation-delivery.md) |
| Тестовый `base_url` и mTLS | Публикуется в реестре стендов участников | Не назначен (секреты в репозиторий не помещать) |
