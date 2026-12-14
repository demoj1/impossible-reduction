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

@doc("Постоянный глобально уникальный ключ идемпотентности команды или вебхука события (ADR-008, Q-012).")
@minLength(8)
scalar IdempotencyKey extends string;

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

@doc("Ценовая сумма с разбивкой НДС в тийинах; инвариант: with_nds == without_nds + (nds_amount ?? 0) (SRC-017).")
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

@doc("Единый конверт межоператорской команды поверх HTTPS POST; ключ идемпотентности передаётся только в HTTP-заголовке Idempotency-Key и в теле не дублируется (ADR-006, ADR-008).")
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

@doc("Единый конверт исходящего вебхук-события оператора поверх HTTPS POST; ключ идемпотентности передаётся только в HTTP-заголовке Idempotency-Key и в теле не дублируется (ADR-006, ADR-008).")
model EventEnvelope<
  TType extends string,
  TPayload,
  TEntityType = "special_auction",
  TEntityId = AuctionId
> {
  kind: "event";
  type: TType;
  schema_version: "1.0";
  sender: OperatorCode;
  entity_type: TEntityType;
  entity_id: TEntityId;

  @doc("Монотонная версия состояния сущности у владельца оригинала для защиты от устаревших вебхуков (Q-012).")
  @minValue(1)
  state_version: int64;

  created_at: utcDateTime;
  causation_id?: IdempotencyKey;

  @doc("Ссылка на исправляемую запись при исправлении новой записью (PPT-exchange-correction-link).")
  replaces_operation_id?: IdempotencyKey;

  operator_signature: OperatorSignature;
  payload: TPayload;
}

@doc("Конверт исходящего вебхук-события специального информационного портала поверх HTTPS POST; ключ идемпотентности передаётся только в HTTP-заголовке Idempotency-Key и в теле не дублируется (ADR-006, ADR-008, Q-006).")
model PortalEventEnvelope<
  TType extends string,
  TPayload,
  TEntityType = "short_list_admission",
  TEntityId = ShortListAdmissionId
> {
  kind: "event";
  type: TType;
  schema_version: "1.0";
  sender: ExchangeActorCode.special_portal;
  entity_type: TEntityType;
  entity_id: TEntityId;

  @doc("Монотонная версия состояния сессии комиссии или записи Short list на специальном портале (Q-012).")
  @minValue(1)
  state_version: int64;

  created_at: utcDateTime;
  causation_id?: IdempotencyKey;

  @doc("Ссылка на исправляемую запись при исправлении новой записью (PPT-exchange-correction-link).")
  replaces_operation_id?: IdempotencyKey;

  portal_signature: PortalSignature;
  payload: TPayload;
}

@doc("Сохранённое состояние обработки операции по её Idempotency-Key (GET /v1/operations/{idempotencyKey}).")
model OperationRecord<TResult = unknown> {
  idempotency_key: IdempotencyKey;
  kind: "command" | "event";
  type: string;
  entity_id: string;
  status: OperationStatus;
  received_at: utcDateTime;
  completed_at?: utcDateTime;
  result?: TResult;
  error?: CommandError;
}

@doc("Подтверждение надёжной приёмки вебхук-события получателем (HTTP 200/202, ADR-006).")
model WebhookAck {
  idempotency_key: IdempotencyKey;
  receiver: ExchangeActorCode;
  status: "accepted" | "duplicate_ignored";
  received_at: utcDateTime;
}
