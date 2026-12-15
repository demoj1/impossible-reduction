# ЭЦП (электронная цифровая подпись)

Роль в архитектуре: проверка и формирование PKCS#7-подписей у каждого оператора и на `special_portal`\
Данные на общем проводе: `known` ([common.tsp](../platforms/schemas/common.tsp), [RFC-010](../../proposals/RFC-010-money-envelopes-and-actors.md))\
Статус межплощадочного профиля: единый профиль проверки PKCS#7 и канонизации согласуется в [Q-012](../../questions/Q-012-operation-delivery.md)

## Где используется в общем обмене

1. **`OperatorSignature`** — обязательная ЭЦП оператора-создателя на каждой межоператорской команде и каждом вебхук-событии оператора ([NC-003#N4](../../../concepts/nc-003-data-exchange-portal.md#N4), [PPT-exchange-creator-signature](../../requirements/preproject/PPT-exchange-creator-signature.md)). Получатель обязан проверять подпись создателя.
2. **`PortalSignature`** — ЭЦП `special_portal` на исходящих вебхуках сессий/решений комиссии, записей Short list и ночной сверки рейтинга ([Q-006](../../questions/Q-006-admission-owner.md)).
3. **`OfficialSignature`** — ЭЦП должностного лица на публикуемом акте, в частности подпись председателя комиссии на `CommissionDecisionRecord` ([NC-007#N29](../../../concepts/nc-007-short-list-commission.md#N29)).
4. **`ParticipantSignature`** — ЭЦП уполномоченного представителя участника (`signer_inn`, `signer_pinfl?`, `pkcs7_b64`, `signed_at`) при подаче ставки `SubmitBidCommand`, смене ведущего оператора `RequestLeadingOperatorTransferCommand`, подаче возражения и пояснении по расторжению договора.

## Требования к верификации PKCS#7 на узлах обмена

При верификации входящей подписи `pkcs7_b64` узел-получатель проверяет:
- криптографическую валидность подписи и наличие доверенного штампа времени;
- действительность цепочки сертификата на момент подписания и срок его действия;
- соответствие реквизитов подписанта (ИНН/ПИНФЛ из сертификата) заявленному субъекту действия.

Авторизацию прав конкретного пользователя действовать от имени организации выполняет площадка, через которую подано действие, а не сам криптопровайдер ([ADR-001](../../adr/ADR-001-central-portal.md)).

## Что остаётся уточнить ([Q-012](../../questions/Q-012-operation-delivery.md))

Каноническая форма подписываемых байтов конверта (`detached` или `attached` PKCS#7, единое требование к штампу времени и проверке отзыва сертификата CRL/OCSP) для единообразной верификации между четырьмя площадками и спецпорталом.

## Основания

- [NC-003#N4](../../../concepts/nc-003-data-exchange-portal.md#N4), [NC-007#N29](../../../concepts/nc-007-short-list-commission.md#N29) — подпись создателя записи обмена и подпись председателя комиссии.
- [PPT-exchange-creator-signature](../../requirements/preproject/PPT-exchange-creator-signature.md), [ADR-001](../../adr/ADR-001-central-portal.md), [RFC-010](../../proposals/RFC-010-money-envelopes-and-actors.md).
