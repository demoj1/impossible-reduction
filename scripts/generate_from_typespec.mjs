#!/usr/bin/env node
/**
 * Генератор производных артефактов из TypeSpec (через скомпилированный OpenAPI 3.0)
 * и строгий валидатор JSON-примеров в документации.
 *
 * Режимы:
 *   node scripts/generate_from_typespec.mjs                   # сгенерировать файлы в schemas/generated/
 *   node scripts/generate_from_typespec.mjs --check           # проверить, что schemas/generated/ актуален байт-в-байт
 *   node scripts/generate_from_typespec.mjs --validate-examples # провалидировать ```json примеры в doc/ против schemas.json
 */

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { createRequire } from "node:module";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const ROOT = path.resolve(__dirname, "..");
const SCHEMAS_DIR = path.join(ROOT, "doc/integrations/platforms/schemas");
const COMPILED_OPENAPI = path.join(
  SCHEMAS_DIR,
  "tsp-output/@typespec/openapi3/openapi.yaml",
);
const GENERATED_DIR = path.join(SCHEMAS_DIR, "generated");

// Используем пакеты из уже установленного schemas/node_modules без новых зависимостей
const require = createRequire(path.join(SCHEMAS_DIR, "package.json"));
const YAML = require("yaml");
const Ajv = require("ajv");
const addFormats = require("ajv-formats");

const SKIP_DIRS = new Set([
  ".git",
  ".agent-shell",
  ".cache",
  "node_modules",
  "tsp-output",
]);

const HTTP_METHODS = ["get", "post", "put", "patch", "delete"];

// ---------------------------------------------------------------------------
// Утилиты
// ---------------------------------------------------------------------------

function loadCompiledOpenApi() {
  if (!fs.existsSync(COMPILED_OPENAPI)) {
    throw new Error(
      `Не найден скомпилированный OpenAPI: ${path.relative(ROOT, COMPILED_OPENAPI)}. Сначала запусти 'make check-typespec'.`,
    );
  }
  const raw = fs.readFileSync(COMPILED_OPENAPI, "utf8");
  const doc = YAML.parse(raw);
  return { raw, doc };
}

function refName(ref) {
  const prefix = "#/components/schemas/";
  return typeof ref === "string" && ref.startsWith(prefix)
    ? ref.slice(prefix.length)
    : null;
}

function modelAnchor(name) {
  return `model-${name.toLowerCase().replace(/[^a-z0-9]+/g, "-")}`;
}

function opAnchor(shortName) {
  return `op-${shortName.toLowerCase().replace(/[^a-z0-9]+/g, "-")}`;
}

function shortOpName(operationId) {
  const idx = operationId.lastIndexOf("_");
  return idx >= 0 ? operationId.slice(idx + 1) : operationId;
}

function interfaceName(operationId) {
  const idx = operationId.lastIndexOf("_");
  return idx >= 0 ? operationId.slice(0, idx) : "";
}

function mdCell(text) {
  if (!text) return "—";
  return String(text).replace(/\r?\n/g, " ").replace(/\|/g, "\\|").trim();
}

function collectOperations(doc) {
  const ops = [];
  for (const [routePath, pathItem] of Object.entries(doc.paths || {})) {
    for (const method of HTTP_METHODS) {
      const op = pathItem[method];
      if (!op) continue;
      const opId = op.operationId || `${method}_${routePath}`;
      ops.push({
        method: method.toUpperCase(),
        path: routePath,
        operationId: opId,
        shortName: shortOpName(opId),
        iface: interfaceName(opId),
        tag: (op.tags && op.tags[0]) || "Other",
        description: op.description || "",
        parameters: op.parameters || [],
        requestBody: op.requestBody || null,
        responses: op.responses || {},
      });
    }
  }
  return ops;
}

// ---------------------------------------------------------------------------
// 1. OpenAPI YAML (копия с явной шапкой автогенерации)
// ---------------------------------------------------------------------------

function buildOpenApiYaml(rawYaml) {
  const header =
    "# AUTO-GENERATED FROM TypeSpec (doc/integrations/platforms/schemas/main.tsp).\n" +
    "# DO NOT EDIT BY HAND — run 'make generate'.\n\n";
  return header + rawYaml.trimEnd() + "\n";
}

// ---------------------------------------------------------------------------
// 2. JSON Schema Draft-07 бандл (generated/schemas.json)
// ---------------------------------------------------------------------------

function convertOasToJsonSchema(node, { strictObjects = false } = {}) {
  if (Array.isArray(node)) {
    return node.map((item) => convertOasToJsonSchema(item, { strictObjects }));
  }
  if (!node || typeof node !== "object") {
    return node;
  }

  const out = {};
  for (const [key, value] of Object.entries(node)) {
    if (key === "nullable") continue;
    if (key === "$ref" && typeof value === "string") {
      out.$ref = value.replace("#/components/schemas/", "#/definitions/");
      continue;
    }
    if (key === "properties" && value && typeof value === "object") {
      const props = {};
      for (const [propName, propSchema] of Object.entries(value)) {
        props[propName] = convertOasToJsonSchema(propSchema, { strictObjects });
      }
      out.properties = props;
      continue;
    }
    out[key] = convertOasToJsonSchema(value, { strictObjects });
  }

  if (
    strictObjects &&
    out.type === "object" &&
    out.properties &&
    out.additionalProperties === undefined &&
    !out.allOf
  ) {
    out.additionalProperties = false;
  }

  if (node.nullable === true) {
    const meta = {};
    for (const metaKey of ["description", "default", "title"]) {
      if (metaKey in out) {
        meta[metaKey] = out[metaKey];
        delete out[metaKey];
      }
    }
    if (
      typeof out.type === "string" &&
      !out.$ref &&
      !out.allOf &&
      !out.anyOf &&
      !out.oneOf
    ) {
      return { ...meta, ...out, type: [out.type, "null"] };
    }
    return {
      ...meta,
      anyOf: [out, { type: "null" }],
    };
  }

  return out;
}

function buildJsonSchemaBundle(doc, { strictObjects = false } = {}) {
  const schemas = doc.components?.schemas || {};
  const definitions = {};
  for (const name of Object.keys(schemas).sort()) {
    definitions[name] = convertOasToJsonSchema(schemas[name], {
      strictObjects,
    });
  }
  return {
    $schema: "http://json-schema.org/draft-07/schema#",
    $id: "https://github.com/demoj1/impossible-reduction/schemas/v0.4/schemas.json",
    title: doc.info?.title || "SpecialAuctionExchange",
    description:
      "AUTO-GENERATED FROM TypeSpec (doc/integrations/platforms/schemas/main.tsp). DO NOT EDIT BY HAND — run 'make generate'.",
    definitions,
  };
}

// ---------------------------------------------------------------------------
// 3. TypeScript типы и константы операций (generated/types.ts)
// ---------------------------------------------------------------------------

function tsDoc(description, indent = "") {
  if (!description) return "";
  const lines = String(description)
    .trim()
    .split(/\r?\n/)
    .map((l) => `${indent} * ${l.replace(/\*\//g, "*\\/")}`);
  return `${indent}/**\n${lines.join("\n")}\n${indent} */\n`;
}

function formatPropKey(key) {
  return /^[A-Za-z_$][A-Za-z0-9_$]*$/.test(key) ? key : JSON.stringify(key);
}

function schemaToTsType(schema, indent = "") {
  if (!schema || typeof schema !== "object") return "unknown";

  let base;
  if (schema.$ref) {
    base = refName(schema.$ref) || "unknown";
  } else if (schema.allOf) {
    const parts = schema.allOf.map((s) => schemaToTsType(s, indent));
    // Убираем дубль при обёртке allOf: [{ $ref: T }] + description
    const unique = [...new Set(parts)];
    base = unique.length === 1 ? unique[0] : unique.join(" & ");
  } else if (schema.anyOf || schema.oneOf) {
    const list = schema.anyOf || schema.oneOf;
    base = list.map((s) => schemaToTsType(s, indent)).join(" | ");
  } else if (schema.enum) {
    base = schema.enum.map((v) => JSON.stringify(v)).join(" | ");
  } else if (schema.type === "array") {
    const itemType = schemaToTsType(schema.items, indent);
    base = itemType.includes(" | ") || itemType.includes(" & ")
      ? `Array<${itemType}>`
      : `${itemType}[]`;
  } else if (schema.type === "object") {
    const hasProps = schema.properties && Object.keys(schema.properties).length > 0;
    const hasAddl = schema.additionalProperties && typeof schema.additionalProperties === "object";
    if (!hasProps && hasAddl) {
      base = `Record<string, ${schemaToTsType(schema.additionalProperties, indent)}>`;
    } else if (!hasProps) {
      base = "Record<string, unknown>";
    } else {
      const req = new Set(schema.required || []);
      const nextIndent = indent + "  ";
      const lines = ["{"];
      for (const [propName, propSchema] of Object.entries(schema.properties)) {
        if (propSchema.description) {
          lines.push(tsDoc(propSchema.description, nextIndent).trimEnd());
        }
        const opt = req.has(propName) ? "" : "?";
        const propType = schemaToTsType(propSchema, nextIndent);
        lines.push(`${nextIndent}${formatPropKey(propName)}${opt}: ${propType};`);
      }
      if (hasAddl) {
        lines.push(
          `${nextIndent}[key: string]: ${schemaToTsType(schema.additionalProperties, nextIndent)};`,
        );
      }
      lines.push(`${indent}}`);
      base = lines.join("\n");
    }
  } else if (schema.type === "integer" || schema.type === "number") {
    base = "number";
  } else if (schema.type === "boolean") {
    base = "boolean";
  } else if (schema.type === "string") {
    base = "string";
  } else {
    base = "unknown";
  }

  if (schema.nullable === true) {
    return base.includes("\n") || base.includes(" & ")
      ? `(${base}) | null`
      : `${base} | null`;
  }
  return base;
}

function buildTypeScriptTypes(doc, ops) {
  const schemas = doc.components?.schemas || {};
  const chunks = [
    "// AUTO-GENERATED FROM TypeSpec (doc/integrations/platforms/schemas/main.tsp).",
    "// DO NOT EDIT BY HAND — run 'make generate'.",
    "",
  ];

  for (const name of Object.keys(schemas).sort()) {
    const schema = schemas[name];
    const docComment = tsDoc(schema.description);
    if (
      schema.type === "object" &&
      schema.properties &&
      !schema.allOf &&
      !schema.anyOf &&
      !schema.oneOf &&
      !schema.nullable
    ) {
      const body = schemaToTsType(schema, "");
      chunks.push(`${docComment}export interface ${name} ${body}`);
    } else {
      const typeExpr = schemaToTsType(schema, "");
      chunks.push(`${docComment}export type ${name} = ${typeExpr};`);
    }
    chunks.push("");
  }

  chunks.push("/** Каталог всех HTTP-операций межоператорского API из main.tsp. */");
  chunks.push("export const API_OPERATIONS = {");
  for (const op of ops) {
    chunks.push(
      `  ${op.shortName}: { method: ${JSON.stringify(op.method)}, path: ${JSON.stringify(op.path)}, tag: ${JSON.stringify(op.tag)}, operationId: ${JSON.stringify(op.operationId)} },`,
    );
  }
  chunks.push("} as const;");
  chunks.push("");
  chunks.push("export type ApiOperationName = keyof typeof API_OPERATIONS;");
  chunks.push("");

  return chunks.join("\n");
}

// ---------------------------------------------------------------------------
// 4. Человекочитаемый Markdown-справочник API (generated/api-reference.md)
// ---------------------------------------------------------------------------

function schemaToMdType(schema) {
  if (!schema || typeof schema !== "object") return "`unknown`";

  let base;
  if (schema.$ref) {
    const name = refName(schema.$ref);
    base = name ? `[${name}](#${modelAnchor(name)})` : `\`${schema.$ref}\``;
  } else if (schema.allOf) {
    const parts = schema.allOf.map((s) => schemaToMdType(s));
    const unique = [...new Set(parts)];
    base = unique.join(" & ");
  } else if (schema.anyOf || schema.oneOf) {
    const list = schema.anyOf || schema.oneOf;
    base = list.map((s) => schemaToMdType(s)).join(" \\| ");
  } else if (schema.enum) {
    base = schema.enum.map((v) => `\`${JSON.stringify(v)}\``).join(" \\| ");
  } else if (schema.type === "array") {
    base = `Array\\<${schemaToMdType(schema.items)}\\>`;
  } else if (schema.type === "object" && schema.additionalProperties && typeof schema.additionalProperties === "object") {
    base = `Record\\<string, ${schemaToMdType(schema.additionalProperties)}\\>`;
  } else if (schema.type) {
    const fmt = schema.format ? ` (${schema.format})` : "";
    base = `\`${schema.type}${fmt}\``;
  } else {
    base = "`unknown`";
  }

  if (schema.nullable === true) {
    return `${base} \\| \`null\``;
  }
  return base;
}

function responseSchema(resp) {
  return resp?.content?.["application/json"]?.schema || null;
}

function buildApiReferenceMd(doc, ops) {
  const schemas = doc.components?.schemas || {};
  const lines = [];

  lines.push(
    "<!-- AUTO-GENERATED FROM TypeSpec (doc/integrations/platforms/schemas/main.tsp). DO NOT EDIT BY HAND. Run: make generate -->",
  );
  lines.push("");
  lines.push(`# Справочник API: ${doc.info?.title || "SpecialAuctionExchange"}`);
  lines.push("");
  lines.push(
    `> **Автогенерируемый справочник** (версия \`${doc.info?.version || "0.4.0"}\`). Единственный источник истины — TypeSpec в [main.tsp](../main.tsp). Не редактируй вручную: правь \`*.tsp\` и запускай \`make generate\`.`,
  );
  lines.push(">");
  lines.push(
    "> Готовые машинные артефакты рядом: [openapi.yaml](openapi.yaml) · [schemas.json](schemas.json) · [types.ts](types.ts) · [обзор пакета](../README.md).",
  );
  lines.push("");
  if (doc.info?.description) {
    lines.push(doc.info.description);
    lines.push("");
  }

  // Статистика
  const allSchemaNames = Object.keys(schemas).sort();
  const enumNames = allSchemaNames.filter(
    (n) => Array.isArray(schemas[n].enum) && schemas[n].type === "string",
  );
  const webhookUnions = [
    "AnyAuctionEvent",
    "AnyPrequalificationEvent",
    "AnyContractExecutionEvent",
    "AnyRatingEvent",
  ].filter((n) => schemas[n]?.anyOf);

  lines.push("## Оглавление");
  lines.push("");
  lines.push(`- [1. Сводная таблица HTTP-операций (${ops.length})](#1-сводная-таблица-http-операций)`);
  lines.push("- [2. Подробное описание операций по контурам](#2-подробное-описание-операций-по-контурам)");
  lines.push("- [3. Каталог вебхук-событий](#3-каталог-вебхук-событий)");
  lines.push(`- [4. Перечисления — статусы, коды отказов и роли (${enumNames.length})](#4-перечисления-статусы-коды-отказов-и-роли)`);
  lines.push(`- [5. Все модели данных (${allSchemaNames.length})](#5-все-модели-данных)`);
  lines.push("");

  // Раздел 1: Сводная таблица
  lines.push('<a id="1-сводная-таблица-http-операций"></a>');
  lines.push("## 1. Сводная таблица HTTP-операций");
  lines.push("");
  lines.push("| Контур | Операция | Метод и путь | Заголовок | Тело запроса | Коды ответа |");
  lines.push("|---|---|---|---|---|---|");
  for (const op of ops) {
    const headers = op.parameters
      .filter((p) => p.in === "header")
      .map((p) => `\`${p.name}\``)
      .join(", ");
    const reqSchema = op.requestBody?.content?.["application/json"]?.schema;
    const reqType = reqSchema ? schemaToMdType(reqSchema) : "—";
    const codes = Object.keys(op.responses)
      .sort()
      .map((c) => `\`${c}\``)
      .join(", ");
    lines.push(
      `| ${op.tag} | [\`${op.shortName}\`](#${opAnchor(op.shortName)}) | \`${op.method} ${op.path}\` | ${headers || "—"} | ${reqType} | ${codes} |`,
    );
  }
  lines.push("");

  // Раздел 2: Подробно по контурам
  lines.push('<a id="2-подробное-описание-операций-по-контурам"></a>');
  lines.push("## 2. Подробное описание операций по контурам");
  lines.push("");

  const tagOrder = (doc.tags || []).map((t) => t.name);
  for (const op of ops) {
    if (!tagOrder.includes(op.tag)) tagOrder.push(op.tag);
  }

  for (const tag of tagOrder) {
    const group = ops.filter((o) => o.tag === tag);
    if (group.length === 0) continue;
    lines.push(`### ${tag}`);
    lines.push("");
    for (const op of group) {
      lines.push(`<a id="${opAnchor(op.shortName)}"></a>`);
      lines.push(`#### \`${op.shortName}\` — \`${op.method} ${op.path}\``);
      lines.push("");
      if (op.description) {
        lines.push(op.description);
        lines.push("");
      }
      lines.push(`- **Интерфейс:** \`${op.iface}\` (\`operationId: ${op.operationId}\`)`);
      if (op.parameters.length > 0) {
        lines.push("- **Параметры:**");
        for (const p of op.parameters) {
          const reqMark = p.required ? "обязательный" : "опциональный";
          lines.push(
            `  - \`${p.name}\` (*${p.in}*, ${reqMark}): ${schemaToMdType(p.schema)}${p.description ? ` — ${mdCell(p.description)}` : ""}`,
          );
        }
      }
      const reqSchema = op.requestBody?.content?.["application/json"]?.schema;
      if (reqSchema) {
        lines.push(`- **Тело запроса (` + "`application/json`" + `):** ${schemaToMdType(reqSchema)}`);
      }
      lines.push("- **Ответы:**");
      for (const code of Object.keys(op.responses).sort()) {
        const resp = op.responses[code];
        const rSchema = responseSchema(resp);
        const typeStr = rSchema ? schemaToMdType(rSchema) : "без тела";
        lines.push(`  - \`${code}\`: ${typeStr}`);
      }
      lines.push("");
    }
  }

  // Раздел 3: Каталог вебхук-событий
  lines.push('<a id="3-каталог-вебхук-событий"></a>');
  lines.push("## 3. Каталог вебхук-событий");
  lines.push("");
  for (const unionName of webhookUnions) {
    const unionSchema = schemas[unionName];
    lines.push(`### [${unionName}](#${modelAnchor(unionName)})`);
    lines.push("");
    if (unionSchema.description) {
      lines.push(unionSchema.description);
      lines.push("");
    }
    lines.push("| Модель | `type` | `entity_type` | `sender` | Описание |");
    lines.push("|---|---|---|---|---|");
    for (const member of unionSchema.anyOf) {
      const mName = refName(member.$ref);
      const mSchema = mName ? schemas[mName] : null;
      if (!mSchema) continue;
      const evType = mSchema.properties?.type?.enum?.[0] || "—";
      const entityType = mSchema.properties?.entity_type?.enum?.[0] || "—";
      const sender = schemaToMdType(mSchema.properties?.sender);
      lines.push(
        `| [${mName}](#${modelAnchor(mName)}) | \`${evType}\` | \`${entityType}\` | ${sender} | ${mdCell(mSchema.description)} |`,
      );
    }
    lines.push("");
  }

  // Раздел 4: Перечисления
  lines.push('<a id="4-перечисления-статусы-коды-отказов-и-роли"></a>');
  lines.push("## 4. Перечисления — статусы, коды отказов и роли");
  lines.push("");
  lines.push("| Тип | Значения | Описание |");
  lines.push("|---|---|---|");
  for (const name of enumNames) {
    const s = schemas[name];
    const vals = s.enum.map((v) => `\`${v}\``).join(", ");
    lines.push(`| [${name}](#${modelAnchor(name)}) | ${vals} | ${mdCell(s.description)} |`);
  }
  lines.push("");

  // Раздел 5: Все модели данных
  lines.push('<a id="5-все-модели-данных"></a>');
  lines.push("## 5. Все модели данных");
  lines.push("");
  for (const name of allSchemaNames) {
    const s = schemas[name];
    lines.push(`<a id="${modelAnchor(name)}"></a>`);
    lines.push(`### \`${name}\``);
    lines.push("");
    if (s.description) {
      lines.push(s.description);
      lines.push("");
    }
    if (s.enum) {
      lines.push(`**Перечисление (\`${s.type}\`):** ${s.enum.map((v) => `\`${JSON.stringify(v)}\``).join(" · ")}`);
      lines.push("");
    } else if (s.anyOf || s.oneOf) {
      const list = s.anyOf || s.oneOf;
      lines.push(`**Объединение:** ${list.map((m) => schemaToMdType(m)).join(" · ")}`);
      lines.push("");
    } else if (s.type === "object" && s.properties) {
      const req = new Set(s.required || []);
      lines.push("| Поле | Тип | Обяз. | Описание |");
      lines.push("|---|---|---|---|");
      for (const [propName, propSchema] of Object.entries(s.properties)) {
        const reqMark = req.has(propName) ? "да" : "нет";
        const extra = [];
        if (propSchema.minimum !== undefined) extra.push(`>= ${propSchema.minimum}`);
        if (propSchema.maximum !== undefined) extra.push(`<= ${propSchema.maximum}`);
        if (propSchema.minLength !== undefined) extra.push(`len >= ${propSchema.minLength}`);
        if (propSchema.default !== undefined) extra.push(`default: \`${JSON.stringify(propSchema.default)}\``);
        const desc = [propSchema.description, extra.length ? `(${extra.join(", ")})` : ""]
          .filter(Boolean)
          .join(" ");
        lines.push(`| \`${propName}\` | ${schemaToMdType(propSchema)} | ${reqMark} | ${mdCell(desc)} |`);
      }
      lines.push("");
    } else {
      const constraints = [];
      if (s.format) constraints.push(`format: \`${s.format}\``);
      if (s.minimum !== undefined) constraints.push(`minimum: \`${s.minimum}\``);
      if (s.maximum !== undefined) constraints.push(`maximum: \`${s.maximum}\``);
      if (s.minLength !== undefined) constraints.push(`minLength: \`${s.minLength}\``);
      if (s.pattern) constraints.push(`pattern: \`${s.pattern}\``);
      const tail = constraints.length ? ` (${constraints.join(", ")})` : "";
      lines.push(`**Тип:** ${schemaToMdType(s)}${tail}`);
      lines.push("");
    }
  }

  return lines.join("\n").trimEnd() + "\n";
}

// ---------------------------------------------------------------------------
// 5. Валидация всех ```json примеров в doc/ против TypeSpec-схем
// ---------------------------------------------------------------------------

function walkMarkdownFiles(dir, acc = []) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (SKIP_DIRS.has(entry.name)) continue;
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      walkMarkdownFiles(full, acc);
    } else if (entry.isFile() && entry.name.endsWith(".md")) {
      acc.push(full);
    }
  }
  return acc;
}

function validateJsonExamples(doc) {
  const strictBundle = buildJsonSchemaBundle(doc, { strictObjects: true });
  const ajv = new Ajv({ allErrors: true, strict: false });
  addFormats(ajv);
  // Числовые и строковые форматы TypeSpec, которых нет в базовом наборе ajv-formats
  ajv.addFormat("decimal", true);
  ajv.addFormat("int32", true);
  ajv.addFormat("int64", true);
  ajv.addFormat("float", true);
  ajv.addFormat("double", true);
  ajv.addSchema(strictBundle, "bundle");

  // Автоматический индекс схем конвертов по (kind, type)
  const envelopeIndex = new Map();
  for (const [name, schema] of Object.entries(doc.components?.schemas || {})) {
    const kindVal = schema.properties?.kind?.enum?.[0];
    const typeVal = schema.properties?.type?.enum?.[0];
    if (kindVal && typeVal) {
      envelopeIndex.set(`${kindVal}:${typeVal}`, name);
    }
  }

  const mdFiles = walkMarkdownFiles(path.join(ROOT, "doc")).sort();
  const errors = [];
  let checkedCount = 0;

  for (const mdPath of mdFiles) {
    const rel = path.relative(ROOT, mdPath);
    const text = fs.readFileSync(mdPath, "utf8");
    const regex = /```json\s*\n([\s\S]*?)```/g;
    let match;
    let blockIdx = 0;
    while ((match = regex.exec(text)) !== null) {
      blockIdx += 1;
      let data;
      try {
        data = JSON.parse(match[1]);
      } catch (e) {
        errors.push(`${rel} #${blockIdx}: невалидный JSON (${e.message})`);
        continue;
      }
      if (!data || typeof data !== "object" || !data.kind || !data.type) {
        continue;
      }
      const key = `${data.kind}:${data.type}`;
      const schemaName = envelopeIndex.get(key);
      if (!schemaName) {
        errors.push(
          `${rel} #${blockIdx}: неизвестная пара kind/type «${key}» — нет соответствующей схемы в TypeSpec`,
        );
        continue;
      }
      const validate = ajv.getSchema(`bundle#/definitions/${schemaName}`);
      checkedCount += 1;
      if (!validate(data)) {
        const details = (validate.errors || [])
          .map((e) => `${e.instancePath || "/"} ${e.message}${e.params ? ` ${JSON.stringify(e.params)}` : ""}`)
          .join("; ");
        errors.push(`${rel} #${blockIdx} (${schemaName}): ${details}`);
      }
    }
  }

  if (errors.length > 0) {
    console.error("ОШИБКИ ВАЛИДАЦИИ JSON-ПРИМЕРОВ ПРОТИВ TYPESPEC:");
    for (const err of errors) {
      console.error(`  - ${err}`);
    }
    return false;
  }

  console.log(
    `OK: провалидировано ${checkedCount} JSON-примеров команд и событий в doc/ против строгих схем TypeSpec (0 расхождений).`,
  );
  return true;
}

// ---------------------------------------------------------------------------
// Точка входа
// ---------------------------------------------------------------------------

function main() {
  const args = new Set(process.argv.slice(2));
  const checkMode = args.has("--check");
  const validateExamplesMode = args.has("--validate-examples");

  const { raw, doc } = loadCompiledOpenApi();
  const ops = collectOperations(doc);

  const outputs = new Map([
    ["openapi.yaml", buildOpenApiYaml(raw)],
    [
      "schemas.json",
      JSON.stringify(buildJsonSchemaBundle(doc), null, 2) + "\n",
    ],
    ["types.ts", buildTypeScriptTypes(doc, ops)],
    ["api-reference.md", buildApiReferenceMd(doc, ops)],
  ]);

  let ok = true;

  if (checkMode) {
    const stale = [];
    for (const [filename, expected] of outputs.entries()) {
      const target = path.join(GENERATED_DIR, filename);
      if (!fs.existsSync(target)) {
        stale.push(`${path.relative(ROOT, target)}: файл отсутствует`);
        continue;
      }
      const actual = fs.readFileSync(target, "utf8");
      if (actual !== expected) {
        stale.push(`${path.relative(ROOT, target)}: не совпадает со свежей компиляцией TypeSpec`);
      }
    }
    if (stale.length > 0) {
      console.error("ОШИБКА: автогенерированные файлы TypeSpec устарели (запусти 'make generate'):");
      for (const s of stale) console.error(`  - ${s}`);
      ok = false;
    } else {
      console.log(
        `OK: все ${outputs.size} автогенерированных файла в ${path.relative(ROOT, GENERATED_DIR)}/ актуальны (${ops.length} операций, ${Object.keys(doc.components?.schemas || {}).length} схем).`,
      );
    }
  } else if (!validateExamplesMode) {
    fs.mkdirSync(GENERATED_DIR, { recursive: true });
    for (const [filename, content] of outputs.entries()) {
      fs.writeFileSync(path.join(GENERATED_DIR, filename), content, "utf8");
    }
    console.log(
      `OK: сгенерировано ${outputs.size} файла в ${path.relative(ROOT, GENERATED_DIR)}/ (${ops.length} операций, ${Object.keys(doc.components?.schemas || {}).length} схем).`,
    );
  }

  if (validateExamplesMode || checkMode) {
    if (!validateJsonExamples(doc)) {
      ok = false;
    }
  }

  if (!ok) process.exit(1);
}

main();
