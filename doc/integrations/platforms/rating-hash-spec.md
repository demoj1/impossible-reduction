# Спецификация канонической сериализации и `SHA-256` таблицы рейтинга (`canonical-rating-v1`)

Статус: рабочая спецификация проекта к контракту `v0.6` ([RFC-009](../../proposals/RFC-009-contract-execution-and-nightly-rating.md), [execution-and-rating.tsp](schemas/execution-and-rating.tsp), [SRC-025](../../../incoming/session/2026-12-15-http-errors-branches-bidding-hash.md)).\
Связанные документы: [Q-011](../../questions/Q-011-hashing.md), [Q-004](../../questions/Q-004-rating.md), [Q-010](../../questions/Q-010-company-matching.md), [разбор дефектов хеш-сверки](../../research/rating-reconciliation-critique.md), [полный путь договоров и рейтинга](rating-and-execution-lifecycle.md).

Эта спецификация устраняет главную техническую причину расхождения ночной сверки в `04:00` ([NC-006#N4](../../../concepts/nc-006-rating-reconciliation.md#N4)–[NC-006#N9](../../../concepts/nc-006-rating-reconciliation.md#N9), [PPT-rating-identical-result](../../requirements/preproject/PPT-rating-identical-result.md)): **4 независимых реализации на разных стеках обязаны получать байт-в-байт одинаковый `table_sha256` из одного входного среза**.

> Математические развилки самой формулы (`K3` при `0 / 0`, полуинтервалы без дыры `69,9 … 70,0`, общий или покодовый охват `K2–K4`) остаются открытыми в [Q-004](../../questions/Q-004-rating.md) и версионируются полем `calculation_rules_version`. Этот документ фиксирует **детерминированную упаковку уже посчитанной таблицы в `SHA-256`**.

---

## 1. Область хеширования: что входит и что строго исключено

Чтобы `table_sha256` не расходился из-за локальных полей разных площадок (дефект [F30](../../research/exchange-model-v1-review.md#F30)), из `RatingResultTable` ([execution-and-rating.tsp](schemas/execution-and-rating.tsp)) формируется **каноническая проекция** `CanonicalRatingPayload`.

### 1.1. Входит в канонический вход `SHA-256`

- `calculation_rules_version` (`string`) — идентификатор версии правил расчёта и канонизации (например `"canonical-rating-v1"`).
- `manifest_operation_id` (`EventId`) — идентификатор единого входного манифеста дня `02:00` (`DailyRatingInputManifestLockedEvent.event_id`; при запасном варианте без манифеста по [Q-022](../../questions/Q-022-special-portal-role.md) — конкатенация 4 `package_sha256` в порядке `cooperation`, `ebirja`, `hayotbirja`, `uzex`).
- `rating_day` (`RatingDayId`, `"YYYY-MM-DD"`) — расчётная дата цикла.
- `rows` (`CanonicalRatingRow[]`) — строго отсортированный массив канонических строк по всем участникам и кодам КТРУ из входного среза.

### 1.2. Строго ИСКЛЮЧЕНО из расчёта `SHA-256`

| Исключённое поле | Почему исключено |
|---|---|
| `table_sha256`, `owner_signature`, `calculated_at` | Производное значение, собственная ЭЦП оператора и локальное время расчёта — заведомо разные у 4 операторов |
| `participant` (`OrganizationRef`: `source_operator`, `source_company_id`, `branches`, `title`, `is_resident`) | Зависят от того, какая площадка и с каким названием/локальным ID хранит организацию; замена на канонический ключ `(inn, branch_key)` устраняет ложные расхождения |
| `leading_operator`, `long_list_id` | Служебные реквизиты маршрутизации, которые могут смениться в момент передачи записи |
| `k1..k4.percentage` (`decimal`) | Отображаемое десятичное число (`83.33` vs `83.3333333` vs `80.0` в разных JSON-сериализаторах); вместо него в хеш идёт целое `percentage_bp` |

---

## 2. Каноническая структура строки и отсутствие плавающей точки

Каждая строка `CanonicalRatingRow` содержит **ровно 9 полей** (ключи перечислены в обязательном алфавитном порядке):

| Поле | Тип JSON | Правило формирования |
|---|---|---|
| `branch_key` | `string` | Канонический ключ филиала из `participant_key.branch_key`; `""` (пустая строка) для головной организации. Два филиала с одним ИНН — **две разные строки** ([Q-010](../../questions/Q-010-company-matching.md), [SRC-025](../../../incoming/session/2026-12-15-http-errors-branches-bidding-hash.md)) |
| `inn` | `string` | Ровно 9 ASCII-цифр (`^[0-9]{9}$`) без пробелов |
| `k1`, `k2`, `k3`, `k4` | `object` | Объект критерия с ровно 5 полями (см. ниже) |
| `ktru_code` | `string` | Код КТРУ в нормализации Unicode NFC, без ведущих и завершающих пробелов |
| `rating_band` | `string` | Одно из `"score_60_plus"`, `"score_40_59"`, `"below_40"` |
| `total_score` | `integer` | Целое `0..100`, строго равное `k1.points + k2.points + k3.points + k4.points` |

Каждый объект критерия (`k1`, `k2`, `k3`, `k4`) содержит **ровно 5 полей** (в алфавитном порядке):

| Поле | Тип JSON | Правило формирования |
|---|---|---|
| `denominator` | `integer` | Целое `>= 0` (знаменатель критерия) |
| `has_empty_base` | `boolean` | Строго `denominator == 0` ([PPT-rating-empty-base-distinct](../../requirements/preproject/PPT-rating-empty-base-distinct.md)) |
| `numerator` | `integer` | Целое `>= 0` (числитель критерия) |
| `percentage_bp` | `integer \| null` | `null`, если `denominator == 0`; иначе целое `0..10000` (базисные пункты, `10000 == 100.00 %`) по **целочисленной формуле без float** |
| `points` | `integer` | Начисленный балл `0..25` |

### Целочисленная формула `percentage_bp` (ноль операций с float)

```text
if denominator == 0:
    percentage_bp = null
else:
    percentage_bp = floor((numerator * 20000 + denominator) / (2 * denominator))
```

Формула вычисляет `round_half_up(numerator / denominator * 10000)` в чистой 64-битной целой арифметике:
- `4 / 5` → `floor((80000 + 5) / 10) = 8000` (`80.00 %`);
- `5 / 6` → `floor((100000 + 6) / 12) = 8333` (`83.33 %`);
- `1 / 2` → `floor((20000 + 2) / 4) = 5000` (`50.00 %`);
- `0 / 12` → `0` (`0.00 %`, при этом `has_empty_base = false`);
- `0 / 0` → `null` (при этом `has_empty_base = true`).

---

## 3. Порядок сортировки и уникальность строк

1. Массив `rows` сортируется строго по возрастанию кортежа **`(inn, branch_key, ktru_code)`**.
2. Сравнение каждой строки кортежа выполняется **побайтово в UTF-8** (без локалей `LC_COLLATE` и без приведения регистра). Например, головная организация `branch_key = ""` всегда идёт строго раньше филиала `branch_key = "002"` того же `inn`.
3. Кортеж `(inn, branch_key, ktru_code)` обязан быть **уникальным** в пределах `rows`. Обнаружение дубликата до отправки `submitRatingChecksum` считается фатальной ошибкой расчёта.

---

## 4. Каноническая сериализация (RFC 8785 / JCS) и `SHA-256`

1. **Формат JSON — RFC 8785 (JCS, JSON Canonicalization Scheme):**
   - Кодировка: **UTF-8 без BOM** (`EF BB BF` запрещён).
   - Без пробелов, табуляции, отступов и переводов строк (`","` и `":"` без пробелов), **без завершающего `\n`**.
   - Ключи всех JSON-объектов отсортированы строго лексикографически:
     - корень: `calculation_rules_version`, `manifest_operation_id`, `rating_day`, `rows`;
     - строка: `branch_key`, `inn`, `k1`, `k2`, `k3`, `k4`, `ktru_code`, `rating_band`, `total_score`;
     - критерий: `denominator`, `has_empty_base`, `numerator`, `percentage_bp`, `points`.
   - Все числа — целые JSON-числа без дробной части, ведущих нулей, знака `+`, `-0` и экспоненциальной записи.
   - Экранирование строк — минимальное по RFC 8785 (только `\"`, `\\` и управляющие символы `< U+0020`; символы не-ASCII передаются сырым UTF-8, без `\uXXXX`).
2. **Контрольная сумма:**
   - `table_sha256 = hex_lower(SHA-256(canonical_utf8_bytes))` — ровно 64 строчных hex-символа (`^[0-9a-f]{64}$`).
3. **Неизменность при проверке на портале:**
   - При получении `getDailyRatingTable` ([main.tsp](schemas/main.tsp)) специальный портал (или другой оператор при сверке) **обязан пересчитать `SHA-256` по этой же канонической проекции `RatingResultTable`** и убедиться, что он совпадает с заявленным `table_sha256` из `submitRatingChecksum`.

---

## 5. Эталонный тестовый вектор (для проверки 4 реализаций)

Любая из 4 площадок может прогнать этот вектор в своих юнит-тестах: при верной реализации канонический JSON обязан иметь длину ровно **`1110` байт UTF-8** и дать указанный `SHA-256`.

### Входные данные (2 строки с одним ИНН: головная организация и филиал `002`)

1. Головная организация `(inn: "305112233", branch_key: "", ktru_code: "72.20.10.000-00001")`: `K1 = 4/5 (20)`, `K2 = 5/6 (20)`, `K3 = 0/12 (25)`, `K4 = 0/12 (25)` → `total_score = 90`, `score_60_plus`.
2. Филиал `(inn: "305112233", branch_key: "002", ktru_code: "72.20.10.000-00001")`: пустая база `0/0` по всем критериям (иллюстративные баллы `0 + 0 + 25 + 25 = 50`, `score_40_59`; окончательное правило `K3`/`K4` при `0/0` закрепит [Q-004](../../questions/Q-004-rating.md)).

### Каноническая строка UTF-8 (`1110` байт, без пробелов и без `\n` в конце)

```json
{"calculation_rules_version":"canonical-rating-v1","manifest_operation_id":"evt-portal-manifest-2027-02-09","rating_day":"2027-02-09","rows":[{"branch_key":"","inn":"305112233","k1":{"denominator":5,"has_empty_base":false,"numerator":4,"percentage_bp":8000,"points":20},"k2":{"denominator":6,"has_empty_base":false,"numerator":5,"percentage_bp":8333,"points":20},"k3":{"denominator":12,"has_empty_base":false,"numerator":0,"percentage_bp":0,"points":25},"k4":{"denominator":12,"has_empty_base":false,"numerator":0,"percentage_bp":0,"points":25},"ktru_code":"72.20.10.000-00001","rating_band":"score_60_plus","total_score":90},{"branch_key":"002","inn":"305112233","k1":{"denominator":0,"has_empty_base":true,"numerator":0,"percentage_bp":null,"points":0},"k2":{"denominator":0,"has_empty_base":true,"numerator":0,"percentage_bp":null,"points":0},"k3":{"denominator":0,"has_empty_base":true,"numerator":0,"percentage_bp":null,"points":25},"k4":{"denominator":0,"has_empty_base":true,"numerator":0,"percentage_bp":null,"points":25},"ktru_code":"72.20.10.000-00001","rating_band":"score_40_59","total_score":50}]}
```

### Ожидаемый `table_sha256`

```text
f1dba7cecea1c92dbcef383166b0edc70cbcc6b941206ff6094020b5e27dde0d
```

### Негативные проверки (должны давать другой хеш или ошибку сборки)

- Изменение локального `participant.title`, `source_company_id` или `source_operator` → **`table_sha256` НЕ меняется** (защита от [F30](../../research/exchange-model-v1-review.md#F30)).
- Изменение `k2.percentage_bp` на `1` или перестановка местами `has_empty_base` (`false` ↔ `true`) → **`table_sha256` меняется**.
- Появление второй строки с тем же `(inn, branch_key, ktru_code)` → **ошибка сборки до отправки команды**.
