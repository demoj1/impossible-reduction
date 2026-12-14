namespace SpecialAuctionExchange;

@doc("Навигационный код оператора площадки; финальные коды протокола согласуются всеми участниками (doc/participants.md).")
enum OperatorCode {
  uzex: "uzex",
  ebirja: "ebirja",
  hayotbirja: "hayotbirja",
  cooperation: "cooperation",
}

@doc("Глобальный идентификатор аукциона между площадками, предварительный формат <master>:<local_id> (Q-007).")
@minLength(3)
scalar AuctionId extends string;

@doc("Постоянный глобально уникальный ключ идемпотентности команды или вебхука события (ADR-008, Q-012).")
@minLength(8)
scalar IdempotencyKey extends string;

@doc("Денежная сумма в сумах (UZS) в десятичной записи до тийина без потери точности float.")
@pattern("^[0-9]+(\\.[0-9]{1,2})?$")
scalar MoneyUzs extends string;

@doc("Код позиции классификатора товаров, работ и услуг ЕНКТ / КТРУ (Q-008, Q-013).")
@minLength(1)
scalar KtruCode extends string;

@doc("Валюта специального аукциона.")
enum CurrencyCode {
  UZS: "UZS",
}

@doc("Срез организации или филиала в межоператорском обмене; одного ИНН недостаточно при филиалах (Q-010).")
model OrganizationRef {
  @doc("ИНН / STIR организации.")
  @pattern("^[0-9]{9}$")
  inn: string;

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

@doc("Состояние обработки идемпотентной команды или вебхука события у получателя (ADR-008, exchange.md).")
enum OperationStatus {
  accepted: "accepted",
  processing: "processing",
  succeeded: "succeeded",
  rejected: "rejected",
}

@doc("Структурированная ошибка отклонения команды или запроса.")
model CommandError {
  code: string;
  message: string;
  details?: Record<unknown>;
}

@doc("Единый конверт межоператорской команды поверх HTTPS POST (ADR-006, ADR-008).")
model CommandEnvelope<TType extends string, TPayload> {
  idempotency_key: IdempotencyKey;
  kind: "command";
  type: TType;
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;
  created_at: utcDateTime;
  causation_id?: IdempotencyKey;
  operator_signature: OperatorSignature;
  payload: TPayload;
}

@doc("Единый конверт межоператорского вебхук-события поверх HTTPS POST (ADR-006, ADR-008).")
model EventEnvelope<TType extends string, TPayload> {
  idempotency_key: IdempotencyKey;
  kind: "event";
  type: TType;
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: "special_auction";
  entity_id: AuctionId;

  @doc("Монотонная версия состояния аукциона у мастера для защиты от устаревших вебхуков относительно снимка (Q-012).")
  @minValue(1)
  state_version: int64;

  created_at: utcDateTime;
  causation_id?: IdempotencyKey;

  @doc("Ссылка на исправляемую запись при исправлении новой записью (PPT-exchange-correction-link).")
  replaces_operation_id?: IdempotencyKey;

  operator_signature: OperatorSignature;
  payload: TPayload;
}

@doc("Сохранённое состояние обработки операции по её Idempotency-Key (GET /v1/operations/{idempotencyKey}).")
model OperationRecord<TResult = unknown> {
  idempotency_key: IdempotencyKey;
  kind: "command" | "event";
  type: string;
  entity_id: AuctionId;
  status: OperationStatus;
  received_at: utcDateTime;
  completed_at?: utcDateTime;
  result?: TResult;
  error?: CommandError;
}

@doc("Подтверждение надёжной приёмки вебхук-события получателем (HTTP 200/202, ADR-006).")
model WebhookAck {
  idempotency_key: IdempotencyKey;
  receiver: OperatorCode;
  status: "accepted" | "duplicate_ignored";
  received_at: utcDateTime;
}
