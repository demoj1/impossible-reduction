# Обработка ошибок и сбоев: что делает оператор по каждой команде

Статус: рабочее руководство к базовому контракту `v0.6` ([TypeSpec-схемы](schemas/README.md), [RFC-011](../../proposals/RFC-011-idempotency-header-and-state-version.md), [SRC-025](../../../incoming/session/2026-12-15-http-errors-branches-bidding-hash.md)).\
Связанные документы: [HTTP-маршруты (единственный источник — `main.tsp`)](schemas/main.tsp), [команды, события и чтение](exchange.md), сквозные гайды ([аукцион](auction-lifecycle.md), [предотбор](prequalification-lifecycle.md), [договоры и рейтинг](rating-and-execution-lifecycle.md)), [сценарии проверки](../../scenarios/README.md).

Этот документ отвечает на практический вопрос разработчика любой из 4 площадок: **«Я вызвал команду или получил вебхук, что-то пошло не так — мне ретраить, разблокировать деньги в РКП, перечитывать снимок через `GET` или показывать ошибку пользователю?»**

Точные HTTP-пути всех операций не дублируются здесь — см. единственный источник [main.tsp](schemas/main.tsp); ниже указаны канонические имена операций и моделей из [schemas/](schemas/README.md).

---

## 1. Единый контракт HTTP-кодов (`200 OK` vs `422` vs `400/401/403/404/409/429`)

Все `41` операции в [main.tsp](schemas/main.tsp) используют единые наборы ответов (`StandardCommandErrors`, `StandardReadListErrors`, `StandardReadItemErrors`, `StandardWebhookErrors`) и жёсткое разграничение между доменным исходом (`200 OK`) и HTTP-ошибкой (`CommandError`):

| HTTP-код | Модель тела | Сохранять в `command_results` (30 дней)? | Ретраить? | Когда строго применяется |
|---|---|---|---|---|
| **`200 OK`** | `CommandResponse<TResult>` / `WebhookAck` / снимок | **Да** (для команд) | **Нет** | Команда прошла проверку схемы, подписи оператора и прав доступа и обработана доменной логикой — **включая ожидаемые структурированные отказы**, для которых в `TResult` есть явный флаг: `SubmitBidResult { accepted: false, rejection_code }`, `ReleaseCollateralLockResult { released: false }`, `SubmitRatingChecksumResult { received_before_deadline: false }` |
| **`400 Bad Request`** | `CommandError` | **Нет** | **Нет** | Битый JSON, нарушение TypeSpec-схемы, отсутствует обязательный заголовок `Idempotency-Key` |
| **`401 Unauthorized`** | `CommandError` | **Нет** | **Нет** | Ошибка аутентификации канала (mTLS/токен) либо невалидная/просроченная `OperatorSignature` / `PortalSignature` |
| **`403 Forbidden`** | `CommandError` | **Нет** | **Нет** | Подпись отправителя валидна, но он не уполномочен на действие (например, `sender != leading_operator` участника по [Q-026](../../questions/Q-026-participant-operator-vs-leading.md) или попытка писать в чужую сущность) |
| **`404 Not Found`** | `CommandError` | **Нет** | **Нет** | Сущность `auctionId` / `longListId` / `contractId` / `ratingDay` не найдена у этого владельца |
| **`409 Conflict`** | `CommandError` | **Нет** | **Нет** | Тот же `Idempotency-Key` отправлен повторно с другим `body_sha256` (баг отправителя) |
| **`422 Unprocessable Entity`** | `CommandError` | **Да** (для команд) | **Нет** | Синтаксически валидная команда от уполномоченного отправителя нарушает **предусловие состояния, срок или инвариант сущности** и не имеет структурированного флага отказа в `TResult` (например: аукцион не в `announced/bidding`, закрыто окно 3/5 р.д., активный задаток блокирует смену ведущего оператора, несовпадение `manifest_operation_id`) |
| **`429 Too Many Requests`** | `CommandError` (+ опционально `Retry-After`) | **Нет** | **Да** | Превышен лимит частоты запросов; повторять с учётом `Retry-After` / backoff и **тем же `Idempotency-Key`** |
| **`500 / 502 / 503 / 504`, `timeout`, обрыв TCP/TLS** | `CommandError` или нет тела | **Нет** | **Да** | Временный сбой сети/сервера; повторять с backoff до 24 ч (для ставок — пока торги открыты) и **тем же `Idempotency-Key`** |

> **Главное правило (`F43` закрыто):** для каждой команды есть **ровно один** способ вернуть конкретный отказ — либо структурированный `200 OK` (`SubmitBidResult`, `ReleaseCollateralLockResult`, `SubmitRatingChecksumResult`), либо `422 Unprocessable Entity` (`CommandError`). Смешивать `200 OK` и `422` для одной и той же причины запрещено. Ошибки подписи самого оператора и прав доступа всегда отдаются на HTTP-уровне (`401 / 403`), а ошибка ЭЦП *участника* в ставке (`invalid_participant_signature`) — как `200 OK { accepted: false }`, потому что межоператорский запрос площадки валиден.

### Пять железных «нельзя» при любом сбое
1. **Нельзя генерировать новый `Idempotency-Key` после таймаута** — сначала повторяй старый `POST` (или сверь факт операцией чтения у владельца).
2. **Нельзя разблокировать задаток в РКП при таймауте на `reportCollateralStatus` или `releaseCollateralLock`** — деньги можно освободить только после явного отказа мастера (при блокировке) или явного `released: true` / терминального события `auction.completed / failed / cancelled`.
3. **Нельзя трактовать техническую ошибку (`5xx` / `timeout`) как «проверка пройдена» или «ставка не дошла»** — исход неизвестен, пока не получен `200` / `4xx` или не сверен снимок.
4. **Нельзя ретраить `400 / 401 / 403 / 409 / 422`** — бесконечные ретраи битого запроса только забьют очередь и поймают `429`.
5. **Нельзя откатывать локальное состояние от старого вебхука** — если `event.state_version <= local.state_version`, всегда отдаём `200 OK` (`stale_ignored`) и ничего не меняем.

---

## 2. Контур «специального аукциона» (`MasterAuctionCommandApi` в [main.tsp](schemas/main.tsp))

### 2.1. `reportCollateralStatus` (`ReportCollateralStatusCommand`, [commands.tsp](schemas/commands.tsp))
*Оператор участника уже заблокировал сбор 0,5 % + задаток 3 % (или доп. задаток) в своём РКП и сообщает об этом мастеру.*

| Сбой / ошибка | Класс | Что делать оператору-отправителю |
|---|---|---|
| `timeout` / обрыв / `429` / `5xx` | Техническая | **Деньги в РКП НЕ разблокировать!** Ретраить тот же `POST` с тем же `Idempotency-Key` (раз в 2–10 сек), пока мастер не ответит или не придёт `auction.completed / failed / cancelled` |
| `422` — аукцион уже в `closing / completed / failed / cancelled` | Бизнесовая | **Немедленно разблокировать деньги участнику в своём РКП**, перечитать `getAuction` ([main.tsp](schemas/main.tsp)) и показать пользователю актуальный статус торгов |
| `422` — участник не в Short list (`bidder_not_in_shortlist`) или некорректная сумма покрытия (`covered_min_bid_price`) | Бизнесовая | **Разблокировать деньги в РКП** (если это первичная блокировка, а не доп. задаток при уже активной ставке!), перечитать `getShortListAdmission` ([main.tsp](schemas/main.tsp)) и показать причину в UI |
| `401 / 403` — ошибка ЭЦП оператора / канала | Протокольная | Не ретраить, срочный алерт дежурному. Если первичная блокировка не ушла — отменить локальный блок и сообщить пользователю о тех. сбое |
| `409 Conflict` | Баг клиента | Повтор `Idempotency-Key` с другим телом. Алерт разработчикам, деньги не трогать до разбора |

---

### 2.2. `submitBid` (`SubmitBidCommand`, [commands.tsp](schemas/commands.tsp), коды отказов — `BidRejectionCode` в [statuses.tsp](schemas/statuses.tsp))
*Самая критичная по времени команда (идёт живой торг, секунды решают исход).*

| Сбой / ошибка (`BidRejectionCode` или HTTP) | Класс | Что делать оператору-отправителю |
|---|---|---|
| `timeout` / обрыв / `429` / `5xx` во время торгов | Техническая | **Не создавать новый `Idempotency-Key`!** Повторять тот же `POST` с коротким интервалом (1–3 сек) до ответа `200`/`4xx` либо до закрытия окна торгов. Если торги уже успели закрыться, пока висел таймаут — вызвать `listAuctionBids` ([main.tsp](schemas/main.tsp)) и проверить, попала ли ставка в ленту |
| `200 OK` (`accepted: false`) — `stale_expected_price` или `price_not_lower_than_current` | Бизнесовая | Кто-то успел перебить цену раньше. Перечитать `getAuction`, мгновенно обновить текущую цену в UI и предложить участнику ввести новую ставку (с **новым** `Idempotency-Key` и новой ЭЦП) |
| `200 OK` (`accepted: false`) — `step_violation`, `equal_price_not_allowed`, `duplicate_consecutive_leader_bid` | Бизнесовая | Показать понятное сообщение в UI («шаг снижения не соблюдён» / «вы уже текущий лидер»); деньги в РКП не трогать |
| `200 OK` (`accepted: false`) — `insufficient_collateral` или `insufficient_additional_collateral` | Бизнесовая | Показать участнику точную нехватку задатка (или доп. задатка при снижении `>= 20 %`), предложить доблокировать в РКП → сначала провести `reportCollateralStatus`, затем новую ставку |
| `200 OK` (`accepted: false`) — `bidder_not_in_shortlist` | Бизнесовая | Локальная проекция Short list отстала (участника исключили/приостановили). Вызвать `getShortListAdmission`, обновить кэш, заблокировать подачу ставок в UI |
| `200 OK` (`accepted: false`) — `auction_not_in_bidding` или `bidding_window_expired` | Бизнесовая | Торги на паузе или уже закрываются. Перечитать `getAuction`, обновить статус и таймер на экране, убрать кнопку ставки |
| `200 OK` (`accepted: false`) — `invalid_participant_signature` | Бизнесовая | ЭЦП участника не прошла проверку на мастере (просрочен ключ / битый PKCS#7). Попросить участника переподписать ставку |
| `401 Unauthorized` / `403 Forbidden` | Протокольная | Проблема подписи/сертификата самого оператора или `sender != leading_operator` ([Q-026](../../questions/Q-026-participant-operator-vs-leading.md)). Немедленный алерт дежурному, показать пользователю временную недоступность |

---

### 2.3. `releaseCollateralLock` (`ReleaseCollateralLockCommand`, [commands.tsp](schemas/commands.tsp))
*Запрос снять предварительную блокировку задатка до конца торгов (кандидат [Q-002](../../questions/Q-002-collateral.md)).*

| Сбой / ошибка | Класс | Что делать оператору-отправителю |
|---|---|---|
| `timeout` / обрыв / `429` / `5xx` | Техническая | **КАТЕГОРИЧЕСКИ НЕ разблокировать деньги в РКП!** Ретраить тот же `POST` с тем же `Idempotency-Key` до явного ответа `200 OK { released: true }` либо до прихода `auction.completed / failed / cancelled` |
| `200 OK` (`released: false`) — участник сейчас лидер / активная ставка | Бизнесовая | Оставить деньги в блоке, показать пользователю причину (`rejection_message`): разблокировка произойдёт автоматически по итогу аукциона |
| `422` — аукцион уже в `closing / completed / failed / cancelled` | Бизнесовая | Перечитать `getAuction` и действовать по терминальному исходу торгов (не-победителю разблокировать по `AuctionCompletedEvent` / `AuctionFailedEvent`) |
| `200 OK` (`released: true`) | Успех | Только после этого ответа разблокировать сумму в локальном РКП (по идемпотентному UUID операции РКП) |

---

## 3. Контур предотбора (`LeadingOperatorLongListCommandApi`, `SpecialPortalCommissionCommandApi`, `SpecialPortalShortListCommandApi` в [main.tsp](schemas/main.tsp))

### 3.1. `reportLongListIssue` (`ReportLongListIssueCommand`, [prequalification-commands.tsp](schemas/prequalification-commands.tsp))
*Другой оператор сообщает ведущему оператору о неверных сведениях в Long list (срок ответа — 3 р.д.).*

| Сбой / ошибка | Класс | Что делать оператору-отправителю |
|---|---|---|
| `timeout` / обрыв / `429` / `5xx` | Техническая | Ретраить из `outbox` с тем же `Idempotency-Key` до 24 ч. Если ведущий оператор недоступен дольше 24 ч — эскалировать в поддержку/Агентство |
| `404 Not Found` или `422` — запись передана другому ведущему оператору | Бизнесовая | Перечитать актуальный `leading_operator` (`getLongListRecord` в [main.tsp](schemas/main.tsp) или проекция) и перенаправить команду текущему ведущему оператору с новым `Idempotency-Key` |
| `422` — устаревшая `target_state_version` (ошибка уже исправлена в более свежей версии) | Бизнесовая | Вызвать `getLongListRecord`, проверить исправлена ли проблема; если да — закрыть внутреннюю задачу без повторной отправки |

---

### 3.2. `requestLeadingOperatorTransfer` (`RequestLeadingOperatorTransferCommand`, [prequalification-commands.tsp](schemas/prequalification-commands.tsp))
*Новый выбранный поставщиком оператор запрашивает у старого ведущего оператора передачу записи Long list с историей.*

| Сбой / ошибка | Класс | Что делать оператору-отправителю |
|---|---|---|
| `timeout` / обрыв / `429` / `5xx` | Техническая | Ретраить тот же `POST` с тем же `Idempotency-Key` до 24 ч. При длительной недоступности старого оператора — эскалация на `special_portal` / Агентство ([Q-009](../../questions/Q-009-leading-operator.md)) |
| `422` — `current_leading_operator` уже не владелец (запись ушла третьему оператору) | Бизнесовая | Перечитать актуального владельца записи и отправить запрос новому `leading_operator` |
| `422` — невалидная `participant_signature` (ЭЦП поставщика) | Бизнесовая | Вернуть заявление поставщику на повторное подписание |
| После `200 OK` не скачивается `history_url` или не сошёлся `history_sha256` | Техническая / целостность | Повторять чтение `getLongListHistory` / `history_url` до совпадения `history_sha256`; до получения целой истории не выпускать новые версии записи и поднять инцидент |

---

### 3.3. `submitCommissionOperatorNote` (`SubmitCommissionOperatorNoteCommand`, [prequalification-commands.tsp](schemas/prequalification-commands.tsp))
*Оператор подаёт справку/заключение в кабинет комиссии на `special_portal` (окно — первые 3 р.д. сессии).*

| Сбой / ошибка | Класс | Что делать оператору-отправителю |
|---|---|---|
| `timeout` / обрыв / `429` / `5xx` | Техническая | Ретраить из `outbox` с тем же `Idempotency-Key` вплоть до дедлайна `operator_notes_ends_at`; при приближении к дедлайну (`< 2 ч`) — алерт дежурному |
| `422` — окно 3 р.д. закрылось (`status == "voting"` или `"finalized"`) | Бизнесовая | Прекратить отправку, перечитать `getCommissionSession` ([main.tsp](schemas/main.tsp)), уведомить сотрудника, что срок подачи справок истёк |
| `422` — неизвестный `agenda_item_id` | Бизнесовая | Перечитать `getCommissionSession` и сверить актуальный список пунктов повестки |

---

### 3.4. `submitShortListAppeal` (`SubmitShortListAppealCommand`, [prequalification-commands.tsp](schemas/prequalification-commands.tsp))
*Подача подписанного участником возражения на решение комиссии на `special_portal` (кандидат [Q-005](../../questions/Q-005-sources.md)).*

| Сбой / ошибка | Класс | Что делать оператору-отправителю |
|---|---|---|
| `timeout` / обрыв / `429` / `5xx` | Техническая | Ретраить из `outbox` с тем же `Idempotency-Key` до 24 ч, показать участнику статус «отправляется на портал» |
| `422` — пропущен срок обжалования / решение не подлежит обжалованию / невалидная `participant_signature` | Бизнесовая | Показать участнику точную причину отказа; при ошибке ЭЦП предложить переподписать |

---

## 4. Контур договоров и ночного рейтинга (`OperatorContractExecutionCommandApi`, `SpecialPortalRatingCommandApi` в [main.tsp](schemas/main.tsp))

### 4.1. `submitTerminationExplanation` (`SubmitTerminationExplanationCommand`, [execution-and-rating-commands.tsp](schemas/execution-and-rating-commands.tsp))
*Пояснение участника по расторжению договора (окно — 5 р.д., включает флаг спора `is_disputed = true` для исключения из `K3`).*

| Сбой / ошибка | Класс | Что делать оператору-отправителю |
|---|---|---|
| `timeout` / обрыв / `429` / `5xx` | Техническая | Ретраить из `outbox` с тем же `Idempotency-Key` до 24 ч; при риске срыва 5-дневного окна — эскалировать в поддержку оператора договора и Агентство |
| `422` — истёк срок 5 р.д. или договор не в статусе `terminated` | Бизнесовая | Перечитать `getContract` ([main.tsp](schemas/main.tsp)), обновить локальную карточку и показать причину участнику |
| `422` — невалидная `participant_signature` | Бизнесовая | Попросить участника переподписать пояснение |

---

### 4.2. `reportExecutionRecordError` (`ReportExecutionRecordErrorCommand`, [execution-and-rating-commands.tsp](schemas/execution-and-rating-commands.tsp))
*Обращение участника к оператору договора об ошибке в сведениях исполнения (срок ответа — 5 р.д.).*

| Сбой / ошибка | Класс | Что делать оператору-отправителю |
|---|---|---|
| `timeout` / обрыв / `429` / `5xx` | Техническая | Ретраить из `outbox` с тем же `Idempotency-Key` до 24 ч |
| `422` — неверная `target_operation_id` (сведения уже исправлены) или невалидная ЭЦП | Бизнесовая | Перечитать `getContract`; если ошибка уже исправлена — показать обновлённую карточку участнику, иначе переформировать обращение |

---

### 4.3. `submitRatingChecksum` (`SubmitRatingChecksumCommand`, [execution-and-rating-commands.tsp](schemas/execution-and-rating-commands.tsp))
*Сдача `table_sha256` и `result_table_url` на `special_portal` до жёсткой отсечки `04:00`.*

| Сбой / ошибка | Класс | Что делать оператору-отправителю |
|---|---|---|
| `timeout` / обрыв / `429` / `5xx` до `04:00` | Техническая | **Агрессивный ретрай** каждые 10–30 сек с тем же `Idempotency-Key` + мгновенный алерт ночному дежурному (пропуск `04:00` выводит оператора из кворума дня!) |
| `422` — несовпадение `manifest_operation_id` | Бизнесовая | Оператор посчитал рейтинг от чужого/устаревшего набора пакетов. Немедленно перечитать `getDailyRatingManifest` ([main.tsp](schemas/main.tsp)), пересчитать таблицу строго по пакетам манифеста и отправить с **новым** `Idempotency-Key` до `04:00` |
| `200 OK` (`received_before_deadline: false`) — сдача после `04:00` | Бизнесовая (опоздание) | Сдача зафиксирована как опоздавшая (оператор не попадает в кворум дня). Ждать `rating.reconciliation_completed` к `06:00`, при `provisional_majority` сверить свою таблицу с `effective_table_url` большинства и устранить расхождение за **1 р.д.** ([NC-006#N8](../../../concepts/nc-006-rating-reconciliation.md#N8)) |
| `422` — цикл дня уже финализирован (`reconciled` / `published`) | Бизнесовая | Приём сумм за этот день закрыт окончательно; перечитать `getDailyRatingReconciliation` ([main.tsp](schemas/main.tsp)) |
| Портал не смог скачать `result_table_url` при сверке | Техническая | Убедиться, что операция `getDailyRatingTable` ([main.tsp](schemas/main.tsp)) доступна по HTTPS без задержек и отдаёт байт-в-байт тот же файл, по которому считался `table_sha256` |

---

## 5. Сбои при доставке и приёме вебхуков (`OperatorEventWebhookApi` в [main.tsp](schemas/main.tsp))

| Ситуация | Кто реагирует | Что делать |
|---|---|---|
| Получатель вебхука отвечает `timeout` / `429` / `5xx` | Отправитель (`outbox`) | Ретраить с экспоненциальным backoff до 24 ч **независимо от остальных получателей** (падение одного оператора не тормозит доставку остальным трём). После 24 ч — перевести в dead-letter и поднять алерт; восстановившийся оператор сам догонит состояние операциями чтения из [main.tsp](schemas/main.tsp) |
| Вебхук пришёл с `event.state_version <= local.state_version` | Получатель | Ничего не менять, вернуть `200 OK` (`WebhookAck { status: "stale_ignored" }`) — это дубль или запоздавший ретрай |
| Вебхук пришёл с `event.state_version > local.state_version + 1` | Получатель | Пропущено 1+ событий. Вызвать соответствующий `get*` снимок у владельца (`getAuction`, `getLongListRecord`, `getShortListAdmission`, `getContract` в [main.tsp](schemas/main.tsp)), обновить проекцию и вернуть `200 OK` (`resync_triggered`) |
| Не прошла проверка `operator_signature` / `portal_signature` или `sender` не совпадает с владельцем сущности | Получатель | Отклонить с `401 / 403` (отправитель не ретраит), залогировать событие безопасности и поднять алерт дежурным обеих сторон |
| Битый JSON / несоответствие схеме | Получатель | Вернуть `400 Bad Request` с `CommandError`; отправитель останавливает ретраи и чинит сериализацию |

---

## Что остаётся согласовать

- Точное расписание backoff (интервалы и лимиты попыток), сетевые таймауты и список обязательных кодов ошибок в `CommandError.code` — [Q-012](../../questions/Q-012-operation-delivery.md).
- Эскалация при длительной недоступности старого `leading_operator` во время смены оператора — [Q-009](../../questions/Q-009-leading-operator.md).
