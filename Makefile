SHELL := /usr/bin/env bash
.SHELLFLAGS := -euo pipefail -c
.DEFAULT_GOAL := check

SCHEMAS_DIR := doc/integrations/platforms/schemas
TSP_BIN := $(SCHEMAS_DIR)/node_modules/.bin/tsp
LYCHEE_VERSION := v0.24.2
CACHE_BIN_DIR := .cache/tools
CACHED_LYCHEE := $(CACHE_BIN_DIR)/lychee

.PHONY: check check-links check-typespec check-integrity fmt clean distclean

check: check-links check-typespec check-integrity
	@echo "OK: все проверки репозитория (Markdown-ссылки, TypeSpec format/compile, JSON/SVG и целостность реестров) пройдены."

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
	echo "==> [1/3] Линтинг Markdown-ссылок и #якорей ($$LYCHEE_CMD --config lychee.toml .)"; \
	"$$LYCHEE_CMD" --config lychee.toml .

check-typespec: $(TSP_BIN)
	@echo "==> [2/3] Линтинг форматирования и компиляция TypeSpec ($(SCHEMAS_DIR))"
	@cd "$(SCHEMAS_DIR)" && ./node_modules/.bin/tsp format --check "*.tsp"
	@cd "$(SCHEMAS_DIR)" && ./node_modules/.bin/tsp compile main.tsp --warn-as-error

check-integrity:
	@echo "==> [3/3] Линтинг JSON-примеров, SVG, домов знаний ADR-005 и реестров (scripts/lint_repo.py)"
	@python3 scripts/lint_repo.py

fmt: $(TSP_BIN)
	@cd "$(SCHEMAS_DIR)" && ./node_modules/.bin/tsp format "*.tsp"

$(TSP_BIN): $(SCHEMAS_DIR)/package.json
	@echo "==> Установка зависимостей TypeSpec в $(SCHEMAS_DIR)/node_modules..."
	@cd "$(SCHEMAS_DIR)" && npm install --no-package-lock --prefer-offline --no-audit --no-fund --silent

clean:
	rm -rf "$(SCHEMAS_DIR)/tsp-output" .cache

distclean: clean
	rm -rf "$(SCHEMAS_DIR)/node_modules"
