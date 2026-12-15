SHELL := /usr/bin/env bash
.SHELLFLAGS := -euo pipefail -c
.DEFAULT_GOAL := check

SCHEMAS_DIR := doc/integrations/platforms/schemas
TSP_BIN := $(SCHEMAS_DIR)/node_modules/.bin/tsp
LYCHEE_VERSION := v0.24.2
GITLEAKS_VERSION := 8.24.2
CACHE_BIN_DIR := .cache/tools
CACHED_LYCHEE := $(CACHE_BIN_DIR)/lychee
CACHED_GITLEAKS := $(CACHE_BIN_DIR)/gitleaks

.PHONY: check check-links check-typespec check-generated check-integrity check-security generate fmt clean distclean

check: check-links check-typespec check-generated check-integrity check-security
	@echo "OK: все 5 проверок репозитория (ссылки, TypeSpec, автогенерация + JSON-примеры, целостность реестров, security/gitleaks) пройдены."

check-links:
	@if command -v lychee >/dev/null 2>&1; then \
		LYCHEE_CMD="$$(command -v lychee)"; \
	elif [ -x "$(CACHED_LYCHEE)" ]; then \
		LYCHEE_CMD="./$(CACHED_LYCHEE)"; \
	else \
		mkdir -p "$(CACHE_BIN_DIR)"; \
		ARCH="$$(uname -m)"; \
		case "$$ARCH" in \
			x86_64) TARGET="x86_64-unknown-linux-gnu" ;; \
			aarch64|arm64) TARGET="aarch64-unknown-linux-gnu" ;; \
			*) echo "Неподдерживаемая архитектура для автозагрузки lychee: $$ARCH (установи lychee в PATH)" >&2; exit 1 ;; \
		esac; \
		URL="https://github.com/lycheeverse/lychee/releases/download/lychee-$(LYCHEE_VERSION)/lychee-$${TARGET}.tar.gz"; \
		echo "Загрузка lychee $(LYCHEE_VERSION) в $(CACHED_LYCHEE)..."; \
		TMP_TAR="$$(mktemp -d)"; \
		trap 'rm -rf "$$TMP_TAR"' EXIT; \
		curl -fsSL "$$URL" | tar -xz -C "$$TMP_TAR"; \
		FOUND_BIN="$$(find "$$TMP_TAR" -name lychee -type f | head -n1)"; \
		mv "$$FOUND_BIN" "$(CACHED_LYCHEE)"; \
		chmod +x "$(CACHED_LYCHEE)"; \
		LYCHEE_CMD="./$(CACHED_LYCHEE)"; \
	fi; \
	echo "==> [1/5] Линтинг Markdown-ссылок и #якорей ($$LYCHEE_CMD --config lychee.toml .)"; \
	"$$LYCHEE_CMD" --config lychee.toml .

check-typespec: $(TSP_BIN)
	@echo "==> [2/5] Линтинг форматирования и компиляция TypeSpec ($(SCHEMAS_DIR))"
	@cd "$(SCHEMAS_DIR)" && ./node_modules/.bin/tsp format --check "*.tsp"
	@cd "$(SCHEMAS_DIR)" && ./node_modules/.bin/tsp compile main.tsp --warn-as-error

check-generated: check-typespec
	@echo "==> [3/5] Проверка свежести generated/* и валидация JSON-примеров в doc/ против TypeSpec (scripts/generate_from_typespec.mjs)"
	@node scripts/generate_from_typespec.mjs --check

check-integrity:
	@echo "==> [4/5] Линтинг JSON-примеров, SVG, домов знаний ADR-005 и реестров (scripts/lint_repo.py)"
	@python3 scripts/lint_repo.py

check-security:
	@if command -v gitleaks >/dev/null 2>&1; then \
		GITLEAKS_CMD="$$(command -v gitleaks)"; \
	elif [ -x "$(CACHED_GITLEAKS)" ]; then \
		GITLEAKS_CMD="./$(CACHED_GITLEAKS)"; \
	else \
		mkdir -p "$(CACHE_BIN_DIR)"; \
		OS="$$(uname -s | tr '[:upper:]' '[:lower:]')"; \
		ARCH="$$(uname -m)"; \
		case "$$ARCH" in \
			x86_64|amd64) GARCH="x64" ;; \
			aarch64|arm64) GARCH="arm64" ;; \
			*) echo "Неподдерживаемая архитектура для автозагрузки gitleaks: $$ARCH (установи gitleaks в PATH)" >&2; exit 1 ;; \
		esac; \
		URL="https://github.com/gitleaks/gitleaks/releases/download/v$(GITLEAKS_VERSION)/gitleaks_$(GITLEAKS_VERSION)_$${OS}_$${GARCH}.tar.gz"; \
		echo "Загрузка gitleaks v$(GITLEAKS_VERSION) в $(CACHED_GITLEAKS)..."; \
		TMP_TAR="$$(mktemp -d)"; \
		trap 'rm -rf "$$TMP_TAR"' EXIT; \
		curl -fsSL "$$URL" | tar -xz -C "$$TMP_TAR"; \
		FOUND_BIN="$$(find "$$TMP_TAR" -name gitleaks -type f | head -n1)"; \
		mv "$$FOUND_BIN" "$(CACHED_GITLEAKS)"; \
		chmod +x "$(CACHED_GITLEAKS)"; \
		GITLEAKS_CMD="./$(CACHED_GITLEAKS)"; \
	fi; \
	echo "==> [5/5] Security-скан секретов и внутренних утечек площадок ($$GITLEAKS_CMD --config .gitleaks.toml)"; \
	"$$GITLEAKS_CMD" dir --config .gitleaks.toml --redact --no-banner .; \
	"$$GITLEAKS_CMD" git --config .gitleaks.toml --redact --no-banner .

generate: check-typespec
	@echo "==> Генерация OpenAPI, JSON Schema, TypeScript и справочника API из TypeSpec"
	@node scripts/generate_from_typespec.mjs
	@node scripts/generate_from_typespec.mjs --validate-examples

fmt: $(TSP_BIN)
	@cd "$(SCHEMAS_DIR)" && ./node_modules/.bin/tsp format "*.tsp"

$(TSP_BIN): $(SCHEMAS_DIR)/package.json $(SCHEMAS_DIR)/package-lock.json
	@echo "==> Установка зависимостей TypeSpec в $(SCHEMAS_DIR)/node_modules..."
	@cd "$(SCHEMAS_DIR)" && npm ci --prefer-offline --no-audit --no-fund --silent

clean:
	rm -rf "$(SCHEMAS_DIR)/tsp-output" .cache

distclean: clean
	rm -rf "$(SCHEMAS_DIR)/node_modules"
