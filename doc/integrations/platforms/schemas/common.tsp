namespace SpecialAuctionExchange;

@doc("Навигационный код оператора площадки; финальные коды протокола согласуются всеми участниками (doc/participants.md).")
enum OperatorCode {
  uzex: "uzex",
  ebirja: "ebirja",
  hayotbirja: "hayotbirja",
  cooperation: "cooperation",
}

@doc("Участник сетевого обмена: четыре оператора площадок и специальный информационный портал (doc/participants.md, Q-006).")
enum ExchangeActorCode {
  uzex: "uzex",
  ebirja: "ebirja",
  hayotbirja: "hayotbirja",
  cooperation: "cooperation",
  special_portal: "special_portal",
}

@doc("Глобальный идентификатор аукциона между площадками, предварительный формат <master>:<local_id> (Q-007).")
@minLength(3)
scalar AuctionId extends string;

@doc("Глобальный идентификатор записи участника в Long list (RFC-008, Q-018).")
@minLength(3)
scalar LongListId extends string;

@doc("Глобальный идентификатор сессии голосования комиссии на специальном портале (RFC-008, NC-007#N16).")
@minLength(3)
scalar CommissionSessionId extends string;

@doc("Глобальный идентификатор записи допуска участника в Short list по коду КТРУ (RFC-008, Q-006, Q-013).")
@minLength(3)
scalar ShortListAdmissionId extends string;

@doc("Глобально уникальный идентификатор договора в межоператорском обмене (PPT-execution-contract-id-unique, RFC-009, Q-007).")
@minLength(3)
scalar ContractId extends string;

@doc("Дата расчётного суточного цикла рейтинга в формате YYYY-MM-DD (NC-006#N2-N6, RFC-009, Q-019).")
@pattern("^[0-9]{4}-[0-9]{2}-[0-9]{2}$")
scalar RatingDayId extends string;

@doc("Глобально уникальный идентификатор суточного пакета сводных счётчиков конкретного оператора в формате <YYYY-MM-DD>:<operator> (например 2027-02-09:hayotbirja); позволяет вести единый ключ потока вебхуков (entity_type, entity_id) без участия sender (NC-006#N2, RFC-011, SRC-025).")
@pattern("^[0-9]{4}-[0-9]{2}-[0-9]{2}:(uzex|ebirja|hayotbirja|cooperation)$")
scalar RatingDailyMetricsId extends string;

@doc("Постоянный глобально уникальный ключ идемпотентности команды, передаваемый в HTTP-заголовке Idempotency-Key (ADR-008, RFC-011).")
@minLength(8)
scalar IdempotencyKey extends string;

@doc("Глобально уникальный идентификатор подписанной записи события в межоператорском обмене, используемый в ссылках replaces_operation_id / target_operation_id / metrics_operation_id (Q-020, PPT-exchange-correction-link).")
@minLength(8)
scalar EventId extends string;

@doc("Целое количество тийинов (int64 >= 0, 1 UZS = 100 тийинов; SRC-017).")
@minValue(0)
scalar Tiyin extends int64;

@doc("Код позиции классификатора товаров, работ и услуг ЕНКТ / КТРУ (Q-008, Q-013).")
@minLength(1)
scalar KtruCode extends string;

@doc("Валюта специального аукциона.")
enum CurrencyCode {
  UZS: "UZS",
}

@doc("Денежная сумма без налоговой разбивки: задатки, доп. задатки, сборы РКП, пороги и шаг (SRC-017).")
model Money {
  amount: Tiyin;
  currency: CurrencyCode = CurrencyCode.UZS;
}

@doc("Ценовая сумма с разбивкой НДС в тийинах; инвариант: with_nds == without_nds + (nds_amount ?? 0). Все ценовые правила спецаукциона (сравнение ставок, скидка >= 20 %, задаток 3 %, сбор 0,5 %, порог покрытия) считаются по with_nds (SRC-017, Q-027).")
model PriceMoney {
  currency: CurrencyCode = CurrencyCode.UZS;

  @doc("Сумма без НДС в тийинах.")
  without_nds: Tiyin;

  @doc("Итоговая сумма с учётом НДС в тийинах (при nds_amount == null равна without_nds).")
  with_nds: Tiyin;

  @doc("Сумма НДС в тийинах; null — если операция или участник без НДС (неплательщик / освобождение).")
  nds_amount: Tiyin | null;

  @doc("Ставка НДС в процентах (например 12 или 0); null — если без НДС.")
  nds_rate: decimal | null;
}

@doc("Канонический ключ участника в расчёте рейтинга и проверке уникальности на торгах (Q-010, Q-011, SRC-025): пара (inn, branch_key), где branch_key == \"\" для головной организации. Не содержит локальных полей площадки-отправителя.")
model CanonicalParticipantKey {
  @doc("ИНН / STIR организации.")
  @pattern("^[0-9]{9}$")
  inn: string;

  @doc("Канонический ключ филиала в межоператорском обмене (пустая строка \"\" для головной организации). По решению проекта два филиала с одним ИНН считаются разными участниками (Q-010, SRC-025).")
  branch_key: string;
}

@doc("Срез организации или филиала в межоператорском обмене; одного ИНН недостаточно — два филиала с одним ИНН считаются разными участниками (Q-010, SRC-025).")
model OrganizationRef {
  @doc("ИНН / STIR организации.")
  @pattern("^[0-9]{9}$")
  inn: string;

  @doc("Канонический ключ филиала в межоператорском обмене (\"\" для головной организации; таблица сопоставления локальных кодов площадок согласуется в Q-010, SRC-025).")
  branch_key?: string;

  @doc("Оператор, передавший запись организации.")
  source_operator: OperatorCode;

  @doc("Локальный идентификатор записи у оператора-источника.")
  source_company_id: string;

  @doc("Карта филиальных кодов записи в пространствах кодов, например xt-code, gnk-code, isugf-code.")
  branches: Record<string>;

  @doc("Наименование организации или филиала для отображения.")
  title: string;

  @doc("Признак резидента Республики Узбекистан по данным источника.")
  is_resident?: boolean;
}

@doc("Метаданные и контрольная сумма документа объявления или проекта договора.")
model DocumentRef {
  document_id: string;
  filename: string;
  content_type: string;
  size_bytes: int64;

  @doc("SHA-256 содержимого файла в hex-представлении.")
  @pattern("^[0-9a-f]{64}$")
  sha256: string;

  @doc("HTTPS-ссылка для чтения файла у владельца объекта.")
  download_url?: url;
}

@doc("ЭЦП оператора, создавшего и подписавшего запись межоператорского обмена (PPT-exchange-creator-signature).")
model OperatorSignature {
  signer_operator: OperatorCode;
  pkcs7_b64: string;
  signed_at: utcDateTime;
}

@doc("ЭЦП специального информационного портала на исходящем событии комиссии или Short list (Q-006, NC-007#N15).")
model PortalSignature {
  signer: ExchangeActorCode.special_portal;
  pkcs7_b64: string;
  signed_at: utcDateTime;
}

@doc("ЭЦП должностного лица на публикуемом документе, например председателя комиссии на решении (NC-007#N29).")
model OfficialSignature {
  role: string;
  signer_title?: string;
  pkcs7_b64: string;
  signed_at: utcDateTime;
}

@doc("ЭЦП уполномоченного представителя участника или заказчика.")
model ParticipantSignature {
  @pattern("^[0-9]{9}$")
  signer_inn: string;

  signer_pinfl?: string;
  pkcs7_b64: string;
  signed_at: utcDateTime;
}

@doc("Информация об отмене аукциона до подведения итогов (Q-014).")
model AuctionCancellationInfo {
  cancelled_at: utcDateTime;
  reason_code: string;
  reason_text: string;
  authority_document?: DocumentRef;
}

@doc("Структурированная ошибка HTTP-уровня (400/401/403/404/409/422/429/5xx). Ожидаемые доменные исходы команд с явным флагом (accepted: false, released: false, received_before_deadline: false) возвращаются с HTTP 200 OK в CommandResponse<TResult>, а не через CommandError (RFC-011, SRC-025).")
model CommandError {
  code: string;
  message: string;
  details?: Record<unknown>;
}

@doc("Единый конверт межоператорской команды поверх синхронного HTTPS POST; ключ идемпотентности передаётся только в HTTP-заголовке Idempotency-Key (ADR-006, ADR-008, RFC-011).")
model CommandEnvelope<
  TType extends string,
  TPayload,
  TEntityType = "special_auction",
  TEntityId = AuctionId
> {
  kind: "command";
  type: TType;
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: TEntityType;
  entity_id: TEntityId;
  created_at: utcDateTime;
  causation_id?: IdempotencyKey;
  operator_signature: OperatorSignature;
  payload: TPayload;
}

@doc("Единый конверт исходящего вебхук-события оператора поверх HTTPS POST; дубли, порядок и пропуски определяются единым ключом потока (entity_type, entity_id) + state_version без HTTP-заголовка Idempotency-Key (ADR-006, RFC-011, Q-020, SRC-025).")
model EventEnvelope<
  TType extends string,
  TPayload,
  TEntityType = "special_auction",
  TEntityId = AuctionId
> {
  @doc("Глобально уникальный идентификатор этой подписанной записи события для ссылок и 5-летнего аудита (Q-020, PPT-exchange-correction-link).")
  event_id: EventId;

  kind: "event";
  type: TType;
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: TEntityType;
  entity_id: TEntityId;

  @doc("Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... — сохраняется непрерывно и при смене ведущего оператора Long list (RFC-011, Q-020, SRC-025).")
  @minValue(1)
  state_version: int64;

  created_at: utcDateTime;
  causation_id?: IdempotencyKey;

  @doc("Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).")
  replaces_operation_id?: EventId;

  operator_signature: OperatorSignature;
  payload: TPayload;
}

@doc("Конверт исходящего вебхук-события специального информационного портала поверх HTTPS POST; дубли, порядок и пропуски определяются единым ключом потока (entity_type, entity_id) + state_version без Idempotency-Key (ADR-006, RFC-011, Q-006, Q-020, SRC-025).")
model PortalEventEnvelope<
  TType extends string,
  TPayload,
  TEntityType = "short_list_admission",
  TEntityId = ShortListAdmissionId
> {
  @doc("Глобально уникальный идентификатор этой подписанной записи события спецпортала (Q-020).")
  event_id: EventId;

  kind: "event";
  type: TType;
  schema_version: "1.0";
  sender: ExchangeActorCode.special_portal;
  entity_type: TEntityType;
  entity_id: TEntityId;

  @doc("Монотонная версия состояния внутри потока (entity_type, entity_id): 1, 2, 3... (RFC-011, Q-020, SRC-025).")
  @minValue(1)
  state_version: int64;

  created_at: utcDateTime;
  causation_id?: IdempotencyKey;

  @doc("Ссылка на event_id исправляемой записи при исправлении новой записью (PPT-exchange-correction-link, Q-020).")
  replaces_operation_id?: EventId;

  portal_signature: PortalSignature;
  payload: TPayload;
}

@doc("Страница подписанных записей событий потока для дозапроса пропущенных версий через HTTPS GET ?since_version=N (Q-020, RFC-011).")
model EventLogPage<TEvent> {
  entity_type: string;
  entity_id: string;

  @minValue(0)
  latest_state_version: int64;

  items: TEvent[];
}

@doc("Синхронный ответ обработчика команды (HTTP 200 OK), сохраняемый по Idempotency-Key на 30 дней для возврата на повторах POST (RFC-011).")
model CommandResponse<TResult = unknown> {
  idempotency_key: IdempotencyKey;
  processed_at: utcDateTime;
  result: TResult;
}

@doc("Подтверждение приёмки вебхук-события получателем по потоку (entity_type, entity_id) и state_version (HTTP 200 OK, ADR-006, RFC-011, Q-020, SRC-025).")
model WebhookAck {
  receiver: ExchangeActorCode;
  event_id: EventId;
  sender: ExchangeActorCode;
  entity_type: string;
  entity_id: string;

  @minValue(1)
  state_version: int64;

  @doc("applied — версия == local+1 применена; stale_ignored — версия <= local (дубль или опоздавший вебхук); resync_triggered — версия > local+1, запущен дозапрос пропущенных записей since_version (Q-020).")
  status: "applied" | "stale_ignored" | "resync_triggered";

  received_at: utcDateTime;
}
