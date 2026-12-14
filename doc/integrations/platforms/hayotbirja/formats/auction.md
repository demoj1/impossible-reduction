# Аукцион на понижение Hayotbirja (`reduction`): статусы, поля и действия

Статус: фактическое устройство действующего аукциона Hayotbirja по локальному коду. Не является межоператорским контрактом.\
Проверено: 2026-12-14, локальный код `ms_pp` (`HEAD 7000adab1a`, ветка `release/REL-0003` / `uz_prod`) и `gateway` (`Gateway.PProcessor.Entity.Reduction`), только чтение.

## Три профиля одного типа `reduction`

В `ms_pp` все классические электронные аукционы на понижение имеют `type: "reduction"` и общее ядро (`MsPP.Engines.UZLogic.ChangeStatus`, `ReductionUtils`, `ReductionVat`, `Clearing` и общие плагины `UZPlugins`), разделяясь на три движка:

| Движок `ms_pp` | Назначение | Ключевые отличия в коде |
|---|---|---|
| `MsPP.Engines.UZReduction` | Корпоративный аукцион (госпредприятия / корп. заказчики) | Создаётся из позиции плана/ПГЗ v4; срок торгов `shop_period`: 5–365 р.д.; публикация модератором без шага ИСУГФ |
| `MsPP.Engines.UZReductionGos` | Бюджетный аукцион (`gos: true`, флаг `/procedures/reduction/gos`) | Создаётся из ПГЗ v4, бюджетных заявок ИСУГФ (`src: "claim"`) или агентской закупки; единый счёт КЛС; после одобрения модератором проходит `wait_agree` (согласование ИСУГФ) |
| `MsPP.Engines.UZLocalReductionGos` | Местный аукцион (`local_reduction: true`, флаг `/procedures/reduction/gos/local_reduction`) | Только бюджетный заказчик, 1 товар ЕНКТ, предоплата 30–100 %, фиксированный срок торгов 2 р.д.; публикация и подача ставки — только при наличии действующего сертификата местного производителя |

Во всех трёх профилях предмет — **только товары** (по кодам ЕНКТ/КТРУ), валюта — **только `UZS`**, структура — **однолотовая** (`lots[1].items[1..N]`), шаг снижения зашит при создании как **`step = price * 0.02` (2 % стартовой цены каждой позиции)**, а при активном признаке `N547: true` уже первая ставка снижает стартовую цену на один шаг (2 %).

## Статусная модель в `ms_pp`

Движок использует **9 базовых стадий** (`stages/*.ex`) и **3 динамических статуса плагинов** (`wait_central_portal`, `freeze`, `check_affilation_and_debts`):

| Статус (`state["status"]`) | Источник в коде | Смысл состояния |
|---|---|---|
| `draft` | `stages/draft.ex` | Черновик создан заказчиком (позиция плана/ПГЗ связана), заполняются условия поставки, график оплаты, ТЗ, `e_malumotnoma`, справка Кооперации |
| `moderated` | `stages/moderated.ex`, `change_status.ex` | Отправлен заказчиком с ЭЦП на модерацию площадки; в РКП заблокированы задаток (3 %) и сбор заказчика; запрошены ИИ-подсказки (`AIClient.send_to_ai/1`) |
| `rejected` | `stages/rejected.ex`, `dislike_reduction.ex` | Отклонён модератором (13 причин + комментарий + файлы, средства заказчика разблокированы) либо получен отказ ИСУГФ (`isugf_request_error`) |
| `wait_agree` | `stages/wait_agree.ex` | Ожидание ответа ИСУГФ / подтверждения публикации после одобрения модератором (для бюджетных заказчиков и ГУП) |
| `wait_central_portal` | `publish_reduction_new.ex` | Промежуточное ожидание регистрации торга во внешнем ЦП АГЗ, если синхронный вызов при публикации вернул ошибку |
| `publicated` | `stages/published.ex` (`Stages.Publicated`) | **Торги идут:** открыт таймер `close_at`, принимаются ставки `add_bet` в рабочее время (09:00–18:00 р.д.), работает автопродление `+10 минут` |
| `wait` | `stages/wait.ex`, `update_fields_in_state.ex` | **Пауза вне рабочего времени:** если переторжка `+10 минут` выходит за конец рабочего дня, торги засыпают в `wait` до следующего рабочего утра и возвращаются в `publicated` с остатком таймера |
| `freeze` | `uz_plugins/froze_procedure.ex` | Заморозка процедуры сисопом (например, по жалобе/предписанию) с приостановкой расписаний |
| `check_affilation_and_debts` | `uz_plugins/check_affilation_and_debts_plugin.ex` | Асинхронная предзакрывающая проверка аффилированности и долгов (ГНК / МИБ) участников перед определением победителя (при активном флаге `/procedures/affil_check` или `L015`) |
| `close` | `stages/close.ex`, `change_status.ex` (`do_close_procedure/3`) | **Торги завершены.** Объединяет **оба** исхода: и состоявшийся аукцион (`count_part >= 1`, выбран победитель `win: true`, при `>= 2` — резервный `rwin: true`, создан договор в `ms_contract`), и несостоявшийся (`count_part == 0`, победителя нет, средства заказчика разблокированы, торг в ЦП/ИСУГФ отменён) |
| `cancel` | `stages/cancel.ex`, `cancel_rejected_procedure.ex` | Отменён заказчиком из `publicated` (с причиной из справочника `S336` и ЭЦП) либо из `rejected` (для агентских гос/ГУП) |
| `delete_proc` | `stages/delete_proc.ex` | Удалён заказчиком из `draft` или `rejected`; позиция плана/ПГЗ освобождена |

### Граф основных переходов

```
[создание] ──► draft ──(send_to_moderation + ЭЦП + блок РКП)──► moderated
                │ ▲                                              │     │
   (delete_proc)│ │(draft_procedure, пока нет ставок)            │     ├──(dislike_reduction)──► rejected
                ▼ │                                              │     │                          │   │
            delete_proc      ┌───────────────────────────────────┘     │(publish_reduction, гос)  │   ├─► moderated
                             ▼ (publish_reduction, корп.)              ▼                          │   └─► delete_proc / cancel
                        publicated ◄────────────────────────────── wait_agree ──(ошибка ИСУГФ)────┘
                        │  │   ▲  │      (или через wait_central_portal)
        (cancel_proc)   │  │   │  └──(переторжка за 18:00: wait_procedure)──► wait
               ▼        │  │   └─────(утро р.д.: open_procedure)──────────────┘
             cancel     │  └──(freeze_procedure / warmup_procedure)─────────► freeze
                        │
                        └──(close_procedure по close_at)──► [check_affilation_and_debts] ──► close
                                                                                               ├── win=true (≥1 участник) → ms_contract
                                                                                               └── без ставок (0 участников) → continue_reduction (3 р.д.)
```

## Действия по статусам

Чтение карточки и позиций (`get_proc`, `get_lots`, `get_items`, `get_rights`) доступно на всех рабочих стадиях (в `cancel` у `UZReduction` и `UZReductionGos` в `@methods` оставлены только `get_lots` и `get_items`). Ниже перечислены **изменяющие и предметные действия**:

| Статус | Действие (метод `ms_pp`) | Кто вызывает | ЭЦП / Финансы (РКП) | Переход / эффект |
|---|---|---|---|---|
| `draft` | `create_procedure` | Заказчик (`reduction.create`) | Без ЭЦП; расчёт ориентира задатка и сбора | Создаёт стейт `draft`, связывает позицию ПГЗ/плана/заявки |
| `draft` | `upd_value`, `upd_field` | Заказчик (`creator`) | Без ЭЦП | Редактирование полей лота, графика оплаты (`gr_pay`), источников финансирования, особых условий (`conditions_big`), ТЗ, справок |
| `draft` | `send_to_moderation` | Заказчик (`creator`) | **ЭЦП обязательна**; **блок задатка (3 %) и сбора заказчика в РКП** | Собирает неизменяемый текст условий на 3 языках, проверяет ЕНКТ и 3 р.д. экспозиции ПГЗ, отправляет в ИИ-проверку → `moderated` |
| `draft` | `delete_proc` | Заказчик (`creator`) | Без ЭЦП | Освобождает позицию ПГЗ/плана → `delete_proc` |
| `moderated` | `publish_reduction` | Модератор | Списание `e_malumotnoma`; регистрация торга в ЦП АГЗ | Вычисляет `open_at` / `close_at` по рабочему календарю. Корп. → `publicated` (при сбое ЦП → `wait_central_portal`); бюджет/ГУП → `wait_agree` |
| `moderated` | `dislike_reduction` | Модератор | **Разблокировка средств заказчика в РКП** | Записывает коды из 13 причин, текст и файлы → `rejected` |
| `moderated` | `draft_procedure` | Заказчик (`creator`) | Разблокировка средств заказчика | Отзыв с модерации обратно в `draft` |
| `wait_agree` | `isugf_request_success` / `publish_reduction` | Интеграция ИСУГФ / Заказчик | Подтверждение бюджетной заявки | Публикует торг → `publicated` (либо `wait_central_portal`) |
| `wait_agree` | `isugf_request_error` | Интеграция ИСУГФ | Отмена использования `e_malumotnoma` | Фиксирует ошибку ИСУГФ → `rejected` |
| `wait_agree` | `draft_procedure` | Заказчик (`creator`) | Разблокировка / откат | Возврат в `draft` |
| `wait_central_portal` | `publish_reduction` | Таймер / Модератор / Сисоп | Повтор регистрации в ЦП | После ответа ЦП → `publicated` |
| `rejected` | `upd_value`, `upd_field` | Заказчик (`creator`) | Без ЭЦП | Исправление замечаний модератора |
| `rejected` | `send_to_moderation` | Заказчик (`creator`) | **ЭЦП** + повторный **блок средств заказчика в РКП** | Повторная отправка → `moderated` |
| `rejected` | `delete_proc` | Заказчик (`creator`) | Без ЭЦП | Удаление → `delete_proc` |
| `rejected` | `cancel_rejected_procedure` | Заказчик / Сисоп | Причина + файл (агентские гос/ГУП) | Отмена отклонённой процедуры → `cancel` |
| `publicated` | `add_bet` | Поставщик (`reduction.bet`, активная компания) | **ЭЦП на каждую ставку**; **блок задатка (3 %) + сбора у нового лидера и разблок у перебитого** (кроме `fast_and_furious`) | Оставляет `publicated` (или уводит в `wait` при ночном переносе переторжки). Ставит цену `(last_price - step) * amount` по всем позициям; указывает страну происхождения, лицензию (`N117`), сертификат локализации. Если до `close_at` < 10 мин — сдвигает `close_at = now + 10 мин` |
| `publicated` | `enable_fast_participantion_reduction` | Поставщик (`reduction.bet`) | **Предварительный блок в РКП максимума задатка и сбора с антидемпингом** | Включает режим «быстрое участие»: последующие `add_bet` этого участника не ходят синхронно в РКП |
| `publicated` | `disable_fast_participantion_reduction` | Поставщик (если он не текущий лидер) | **Разблокировка средств быстрого участия** | Выключает «быстрое участие» |
| `publicated` | `log_bet` | Любой пользователь | Только чтение | Возвращает ленту ставок (цена, % снижения, отметка ЭЦП; **имена компаний скрыты до `close`**, кроме собственной ставки) |
| `publicated` | `draft_procedure` | Заказчик (`creator`) | **Разрешено только пока ставок 0**; разблок РКП | Возврат опубликованного аукциона без ставок в `draft` |
| `publicated` | `cancel_procedure` | Заказчик (`creator`) | **ЭЦП**, причина из справочника `S336`; разблок РКП | Отмена торгов без комиссии → `cancel` |
| `publicated` | `wait_procedure` | Планировщик (`schedules`) | Без ЭЦП | Пауза торгов на нерабочее время → `wait` |
| `publicated` | `close_procedure` | Планировщик по `close_at` (или сисоп досрочно) | При `count_part == 0` разблок заказчика; при `>= 2` доп. блок сбора у резервного победителя (`rwin`) | Если включён `affil_check` → `check_affilation_and_debts`, иначе сразу `do_close_procedure` → `close` (при `>= 1` участнике формирует договор в `ms_contract`) |
| `publicated` | `freeze_procedure` | Сисоп | Без ЭЦП | Приостановка процедуры → `freeze` |
| `wait` | `open_procedure` | Планировщик (начало р.д.) | Без ЭЦП | Возобновление приёма ставок → `publicated` |
| `freeze` | `warmup_procedure` / `stop_lot` | Сисоп | Без ЭЦП | Снятие заморозки или остановка лота |
| `check_affilation_and_debts` | `send_request_debts_affil`, `check_results_debts_affil` | Планировщик / Система | Разблок отстранённых участников | Отстраняет аффилированных/должников и вызывает закрытие → `close` |
| `close` | `get_proc`, `get_participants`, `log_bet` | Участники / Заказчик / Публично | Только чтение | Имена участников и победителя (`win`, `rwin`) раскрыты |
| `close` | `unblock_fast_and_furious` | Поставщик / Система | Разблок остатка быстрого участия не-победителям | Снятие блокировки быстрого участия |
| `close` (0 ставок) | `continue_reduction` / `continue_as_selection` | Заказчик (`creator`), в течение 3 р.д. после `close` | Без нового сбора / по правилам новой процедуры | Создаёт новый аукцион на 3 р.д. со ссылкой на прежний либо переобъявляет закупку отбором наилучших предложений |
| `close` / `publicated` | `continue_reduction_on_date_time`, `recreate_contract` | Сисоп | Служебное восстановление: повторный блок средств заказчика, снятие победителя | Административное переоткрытие торгов до заданной даты или пересоздание договора |

## Ключевые данные стейта аукциона Hayotbirja

| Поле / путь в `state` | Тип | Смысл |
|---|---|---|
| `proc_id` | integer / string | Локальный ID процедуры в `ms_pp` |
| `lot_id` | string | Номер лота из `ms_claim` (`build_lot_id(proc_id, "reduction", ...)`) |
| `type`, `gos`, `local_reduction` | `"reduction"`, boolean, boolean | Признаки профиля движка |
| `status` | string | Текущий статус из таблицы выше |
| `company_id`, `inn`, `company_data` | bigint, string, map | Локальный `id` и срез заказчика из `ms_company` (см. [формат организаций](organizations.md)) |
| `fields.shop_period.value` | integer | Длительность торгов в рабочих днях |
| `fields.open_at.value`, `fields.close_at.value`, `end_at` | ISO-8601 datetime | Момент публикации, плановый/продлённый момент закрытия и фактическое время завершения |
| `fields.totalcost.value` | float | Текущая общая цена лота (стартовая до первой ставки, затем цена лидера); стартовая сохраняется в `totalcost_clone` |
| `fields.sum_currency.value` | `"UZS"` | Валюта аукциона |
| `lots[1].items[i].fields` | map | Позиция: `product` (`{id, name}` ЕНКТ), `product_properties`, `spec`, `amount`, `unit`, `price` (стартовая за ед.), `step` (`price * 0.02`), `last_price` (текущая за ед.), `delivery_days`, `delivery_graph`, `country_of_origin`, `prod_year`, `vat`, `kls` |
| `participants[team_id]` | map | Последнее активное состояние участника: `price`, `created_at`, `params` (страны, лицензии, сертификаты), `fast_and_furious`, `win`, `rwin`, `contragent_price` |
| `last_proposal` | bigint (`team_id`) | Локальный `company_id` текущего лидера (запрещает две ставки подряд от одного и того же `team_id`) |
| `log_bet` | list of maps | Журнал всех принятых ставок: `price`, `time`, `auth.team_id`, `auth.id`, подпись ЭЦП, выбранные сертификаты |

## Важные особенности текущей реализации (для сравнения со спецаукционом)

1. **Подача ставки без ввода цены:** поставщик в `add_bet` не присылает произвольную сумму — сервер сам шагает ровно на `-2 %` от каждой позиции (`gen_bet_value/1`), а лидеру запрещено делать две ставки подряд.
2. **Блокировка РКП «только у текущего лидера»:** в обычном режиме при новой ставке `ms_pp` синхронно блокирует задаток (3 %) и сбор у нового лидера и тут же **снимает блокировку у предыдущего лидера** (`clearing_block_unblock/2`), кроме тех, кто включил `fast_and_furious`.
3. **Аукцион с 1 участником считается состоявшимся:** в `do_close_procedure/3` ветка `count_part == 1` назначает единственного подавшего ставку победителем (`win: true`) и создаёт договор в `ms_contract`.
4. **Единый статус `close` для победы и провала:** при 0 ставок статус всё равно `close` (а не `not_realized`), отличие только в `last_proposal == nil` и отсутствии `win: true`.
5. **Рабочее окно 09:00–18:00 и статус `wait`:** ставки вне рабочих часов отклоняются, а ночная переторжка переводит сам аукцион в отдельный статус `wait`.

## Источники проверки

- Код `ms_pp`: `lib/ms_pp/api/create_procedure/entity/reduction.ex`, `lib/ms_pp/engines/uz_reduction/*`, `lib/ms_pp/engines/uz_reduction_gos/*`, `lib/ms_pp/engines/uz_local_reduction_gos/*`, `lib/ms_pp/engines/uz_logic/change_status.ex`, `lib/ms_pp/engines/uz_plugins/{publish_reduction_new,dislike_reduction,draft_ad,update_fields_in_state,fast_and_furious_reduction,continue_reduction,continue_reduction_on_datetime,froze_procedure,check_affilation_and_debts_plugin,cancel_rejected_procedure,log_bet}.ex`.
- Код `gateway`: `lib/gateway/processors/pp_processor/entity/reduction.ex`.
