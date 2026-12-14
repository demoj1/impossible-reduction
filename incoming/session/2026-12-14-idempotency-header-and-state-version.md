# SRC-021 — Выжимка беседы 2026-12-14: упрощённый протокол надёжности (`Idempotency-Key` на синхронных командах + `state_version` на вебхуках)

Дата: 2026-12-14\
Участники: пользователь, агент.

## Принятые решения пользователя

1. Убрать дублирующее поле `idempotency_key` из JSON-тел команд и событий; на командах передавать ключ **только в HTTP-заголовке `Idempotency-Key`**.
2. Радикально упростить протокол доставки при сохранении всех гарантий ([RFC-011](../../doc/proposals/RFC-011-idempotency-header-and-state-version.md)):
   - **Вебхуки (`POST /v1/webhooks/*-events`):** без `Idempotency-Key`, без отдельной таблицы дедупликации и TTL — дубли, порядок и пропуски закрываются одним монотонным `state_version` (`<= local` → `200 OK stale_ignored`, `== local + 1` → `applied`, `> local + 1` → `GET` снимка).
   - **Команды (`POST .../commands/*`):** строго синхронный `POST` (`200 OK` с `CommandResponse` или ошибка `4xx`) в одной БД-транзакции с таблицей `command_results(idempotency_key PK, body_sha256, status_code, response_json, created_at)` на **30 дней** при окне ретраев отправителя до **24 часов**.
   - **Убрать лишнюю сложность:** `OperationStatus` (`accepted / processing / succeeded / rejected`), `202 Accepted` и отдельный эндпоинт `GET /v1/operations/{idempotencyKey}` — при непонятном исходе отправитель просто повторяет тот же `POST` с тем же `Idempotency-Key`.
3. Оформить это в понятном [RFC-011](../../doc/proposals/RFC-011-idempotency-header-and-state-version.md) с примерами аварий, матрицей ретраев и листом подписей операторов, и привести весь репозиторий в единый вид.
