SHELL := /usr/bin/env bash
.SHELLFLAGS := -euo pipefail -c
.DEFAULT_GOAL := check

SCHEMAS_DIR := doc/integrations/platforms/schemas
TSP_BIN := $(SCHEMAS_DIR)/node_modules/.bin/tsp
LYCHEE_VERSION := v0.24.2
CACHE_BIN_DIR := .cache/tools
CACHED_LYCHEE := $(CACHE_BIN_DIR)/lychee

.PHONY: check check-links check-typespec clean distclean

check: check-links check-typespec
	@echo "OK: все проверки репозитория (Markdown-ссылки, #якоря и TypeSpec) пройдены."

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
	echo "==> Проверка Markdown-ссылок и #якорей ($$LYCHEE_CMD --config lychee.toml .)"; \
	"$$LYCHEE_CMD" --config lychee.toml .
	@python3 -c 'import pathlib, re, sys, urllib.parse; \
root = pathlib.Path(".").resolve(); \
link_re = re.compile(r"!?\[[^\]]*\]\(([^)]+)\)"); \
bad = []; \
[bad.append(f"{md}: {raw}") \
 for md in sorted(root.rglob("*.md")) \
 if not ({".git", ".agent-shell", ".cache", "node_modules", "tsp-output"} & set(md.parts)) \
 for txt in [re.sub(r"`[^`\n]+`", "", re.sub(r"```.*?```", "", md.read_text(encoding="utf-8"), flags=re.S))] \
 for raw in link_re.findall(txt) \
 for t in [raw.strip().split()[0]] \
 if not t.startswith(("http://", "https://", "mailto:", "#")) \
 for p in [urllib.parse.unquote(t.split("#", 1)[0])] \
 if p and "<" not in p and not (md.parent / p).resolve().is_relative_to(root)]; \
print("\n".join(["ОШИБКА: ссылки выходят за пределы корня репозитория:", *bad]), file=sys.stderr) or sys.exit(1) if bad else None'

check-typespec: $(TSP_BIN)
	@echo "==> Компиляция TypeSpec-схем ($(SCHEMAS_DIR)/main.tsp --warn-as-error)"
	@cd "$(SCHEMAS_DIR)" && ./node_modules/.bin/tsp compile main.tsp --warn-as-error

$(TSP_BIN): $(SCHEMAS_DIR)/package.json
	@echo "==> Установка зависимостей TypeSpec в $(SCHEMAS_DIR)/node_modules..."
	@cd "$(SCHEMAS_DIR)" && npm install --no-package-lock --prefer-offline --no-audit --no-fund --silent

clean:
	rm -rf "$(SCHEMAS_DIR)/tsp-output" .cache

distclean: clean
	rm -rf "$(SCHEMAS_DIR)/node_modules"
