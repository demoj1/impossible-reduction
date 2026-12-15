# Транспорт EBIRJA

Статус общего протокола: вынесен на подпись в [Пачках 1–2 RFC](../../../proposals/signoff-packs.md) (`pending` со стороны EBIRJA).\
Статус стендового подключения: `unknown` (в полученных DOCX `SRC-001`/`SRC-002` сетевой протокол и стенды не описаны).

| Параметр | Предлагаемый общий контракт проекта ([ADR-006](../../../adr/ADR-006-https-webhooks.md), [ADR-008](../../../adr/ADR-008-command-event-read.md)) | Данные стенда EBIRJA |
|---|---|---|
| Протокол и маршруты | Прямой HTTPS (`POST` команды/вебхуки, `GET` чтение) по [schemas/main.tsp](../schemas/main.tsp) | Позиция `pending` |
| Идемпотентность и порядок | `Idempotency-Key` + `state_version` ([common.tsp](../schemas/common.tsp), [Q-012](../../../questions/Q-012-operation-delivery.md)) | Не согласовано |
| Аутентификация канала и ЭЦП | mTLS / токены ([Q-012](../../../questions/Q-012-operation-delivery.md)) + `OperatorSignature` (`pkcs7_b64`) | Не предоставлено |
| Тестовый контур (`base_url`) | Обмен URL тестовых стендов между 4 площадками и спецпорталом | Не предоставлен (секреты не помещать) |
