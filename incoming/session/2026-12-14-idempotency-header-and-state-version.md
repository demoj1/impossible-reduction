# SRC-021 — Выжимка беседы 2026-12-14: `Idempotency-Key` только в HTTP-заголовке и RFC по `state_version`

Дата: 2026-12-14\
Участники: пользователь, агент.

## Принятые решения пользователя

1. Передавать ключ идемпотентности **только в HTTP-заголовке `Idempotency-Key`** и убрать дублирующее поле `idempotency_key` из тел `CommandEnvelope`, `EventEnvelope` и `PortalEventEnvelope` (в ответах `OperationRecord` и `WebhookAck` поле сохраняется как идентификатор сохранённой операции).
2. Оформить понятное человеческое обоснование в формате RFC с листом подписей операторов ([RFC-011](../../doc/proposals/RFC-011-idempotency-header-and-state-version.md)): зачем в прямом HTTPS-обмене обязательны оба механизма — `Idempotency-Key` (только в заголовке) и монотонный `state_version`, и какие именно поломки произойдут в проде без них.
