# Классификатор: КТРУ / ЕНКТ

Потребность: известна\
Данные: known\
Транспорт существующей интеграции Hayotbirja: RabbitMQ (AMQP)\
Отражение в общем обмене: скаляр `KtruCode` в [common.tsp](../platforms/schemas/common.tsp) ([RFC-007](../../proposals/RFC-007-special-auction-state-commands-events.md)–[RFC-010](../../proposals/RFC-010-money-envelopes-and-actors.md)); привязка к 83 видам работ/услуг — [Q-008](../../questions/Q-008-allowed-ktru-codes.md), проверка кода при допуске — [Q-013](../../questions/Q-013-shortlist-code-participation.md)\
Обновлено: 2026-12-14

## Источник и назначение

Для остальных операторов подготовлена [карточка данных Hayotbirja](../platforms/hayotbirja/formats/ktru.md): фактические поля БД, предметные ключи, реальные примеры и ограничения. Проверено на тестовом стенде 2026-12-10.

По уточнению пользователя от 2026-12-09 классификатор берём из КТРУ, с которым уже есть интеграция. В коде входящие сообщения обозначены ENKT (ЕНКТ).

Для допуска, закупки и рейтинга нужны единые коды работ и услуг. Из источника получаем коды, иерархию, названия, состояние активности и связанные сведения. Классификатор на карте отмечен зелёным: источник и предметные данные известны.

## Как сейчас получаем обновления

1. AMQP-провайдер в ms_integration читает очередь `xt_digest`.
2. JSON декодируется, входящее сообщение журналируется в QueueLog и передаётся асинхронному MessageProcessor.
3. Enkt.Processing выбирает обработчик по `TYPE`: `ENKT`, `ENKT_PROPERTIES`, `ENKT_PROP_VALUES`, `ENKT_EXPENSE`.
4. Обработчик ENKT проверяет пакет, нормализует коды и даты, отфильтровывает некорректные записи и названия.
5. Данные передаются через XRPC в common: `MsDict.RPCHandlerUZ.import_enkt_dict`. Локальные справочники ведёт ms_dict.

Это существующий путь tpro, не утверждённая схема развёртывания нового ЦП.

## Формат обновлений

Конверт ENKT: `DIGEST_ID`, `TYPE`, `PAYLOAD`; `REQUEST_ID` может отсутствовать.
В PAYLOAD: `ID`, `PAGENUM`, `PAGECNT`, `DATA`; также предусмотрен UID.

Поля записи: `CODE`, `PARENT`, `IS_LEAF`, `STATE` (A/P), `NAME` с локалями, `DATE_OPEN`, `DATE_CLOSE`, `CHANGE` (F/I/U/D), ссылки `NEXT_VERSION` и `PREVIOUS_VERSION`.
Само наличие поля CHANGE не доказывает отдельную реализацию каждой операции: поведение импорта следует проверять по обработчику.
Схема локальных позиций ref_enkt_products содержит также тип позиции; пассивное состояние отражается через deleted_at, повторная запись сопоставляется по code.

## Запрос каталога

Есть `GetCatalog.send/2`: отправляет `GET_CATALOG` с `DATE_BEGIN`, `DATE_END` (DDMMYYYY либо пустая строка) и пустым `ENKT_CODE`.

Запрос публикуется в exchange `common`, routing key `enkt.request`; `REPLY_TO` и AMQP reply_to — `xt.digest`.
Очередь потребителя называется `xt_digest`: не путать её с reply_to. Binding и конфигурация брокера в этой проверке не исследовались.

## Гарантии и ограничения

AMQP ack следует после журналирования и постановки в асинхронный обработчик, а не после завершения импорта в ms_dict. Ошибки при приёме могут приводить к reject/requeue; некорректный JSON журналируется отдельно. Некорректные элементы ENKT фильтруются, поэтому ack не гарантирует импорт каждой записи.

Порядок доставки, устранение повторов по DIGEST_ID, восстановление пропущенных страниц, первичная загрузка ЦП и влияние деактивации кода на существующие допуски пока не определены для нового проекта.

## Основания

Уточнение пользователя 2026-12-09; проверено по локальному коду соседних сервисов `tpro` (`ms_integration` `HEAD 7abd1ca` и `common/ms_dict`), без обращения к живому брокеру:

- AMQP-провайдер: `ms_integration/lib/ms_integration/providers/amqp.ex`
- Маршрутизация и асинхронная обработка: `ms_integration/lib/ms_integration/processors/message_processor.ex`
- Диспетчер ENKT и отправка запросов: `ms_integration/lib/ms_integration/services/enkt/processing.ex`
- Обработка ENKT: `ms_integration/lib/ms_integration/services/enkt/enkt.ex`
- Запрос каталога: `ms_integration/lib/ms_integration/services/enkt/get_catalog.ex`
- Локальная схема позиций: `common/apps/ms_dict/lib/ms_dict/schema/ref_enkt_products.ex`
