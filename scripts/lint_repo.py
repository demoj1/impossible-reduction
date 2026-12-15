#!/usr/bin/env python3
from __future__ import annotations

import hashlib
import json
import pathlib
import re
import sys
import urllib.parse
import xml.etree.ElementTree as ET

SKIP_DIRS = {".git", ".agent-shell", ".cache", "node_modules", "tsp-output"}
ROOT_META_FILES = {"AGENTS.md", "README.md", ".gitignore", "Makefile", "lychee.toml", ".gitleaks.toml"}


def iter_repo_files(root: pathlib.Path, suffix: str | None = None) -> list[pathlib.Path]:
    result = []
    for p in sorted(root.rglob("*" if suffix is None else f"*{suffix}")):
        if not p.is_file() or (SKIP_DIRS & set(p.parts)):
            continue
        result.append(p)
    return result


def check_repo_link_boundaries(root: pathlib.Path, md_files: list[pathlib.Path], errors: list[str]) -> None:
    link_re = re.compile(r"!?\[[^\]]*\]\(([^)]+)\)")
    for md in md_files:
        txt = re.sub(r"```.*?```", "", md.read_text(encoding="utf-8"), flags=re.S)
        txt = re.sub(r"`[^`\n]+`", "", txt)
        for raw in link_re.findall(txt):
            target = raw.strip().split()[0]
            if target.startswith(("http://", "https://", "mailto:", "#")):
                continue
            path_part = urllib.parse.unquote(target.split("#", 1)[0])
            if not path_part or "<" in path_part:
                continue
            resolved = (md.parent / path_part).resolve()
            if not resolved.is_relative_to(root):
                errors.append(f"{md.relative_to(root)}: ссылка выходит за корень репозитория -> {raw}")


def check_json_and_svg(root: pathlib.Path, md_files: list[pathlib.Path], errors: list[str]) -> tuple[int, int, int]:
    json_files = iter_repo_files(root, ".json")
    for jf in json_files:
        try:
            json.loads(jf.read_text(encoding="utf-8"))
        except Exception as exc:
            errors.append(f"{jf.relative_to(root)}: невалидный JSON ({exc})")

    fenced_blocks = 0
    for md in md_files:
        for idx, block in enumerate(re.findall(r"```json\n(.*?)\n```", md.read_text(encoding="utf-8"), flags=re.S), 1):
            fenced_blocks += 1
            try:
                json.loads(block)
            except Exception as exc:
                errors.append(f"{md.relative_to(root)}: невалидный ```json блок #{idx} ({exc})")

    svg_files = iter_repo_files(root, ".svg")
    for svg in svg_files:
        try:
            ET.parse(svg)
        except Exception as exc:
            errors.append(f"{svg.relative_to(root)}: невалидный XML/SVG ({exc})")

    return len(json_files), fenced_blocks, len(svg_files)


def check_adr005_homes(root: pathlib.Path, errors: list[str]) -> None:
    raw_law_addr_re = re.compile(r"(?:стр\.\s*\d+|прил\.\s*\d+,\s*п\.)", flags=re.I)
    for md in sorted((root / "doc").rglob("*.md")):
        if SKIP_DIRS & set(md.parts):
            continue
        rel = str(md.relative_to(root))
        if rel.startswith("doc/requirements/regulator/"):
            continue
        txt = re.sub(r"```.*?```", "", md.read_text(encoding="utf-8"), flags=re.S)
        txt = re.sub(r"`[^`\n]+`", "", txt)
        matches = raw_law_addr_re.findall(txt)
        if matches:
            errors.append(f"{rel}: нарушение ADR-005 (сырой адрес нормы вне concepts/): {matches[:3]}")


def check_concepts_ppt_vtr(root: pathlib.Path, errors: list[str]) -> tuple[int, int, int, int]:
    creadme = (root / "concepts/README.md").read_text(encoding="utf-8")
    pdf_path = root / "incoming/regulation/2026-11-10/qaror-loyihasi.pdf"
    pdf_sha = hashlib.sha256(pdf_path.read_bytes()).hexdigest()
    nc_anchors: dict[str, set[str]] = {}

    for nc in sorted((root / "concepts").glob("nc-*.md")):
        txt = nc.read_text(encoding="utf-8")
        cid_m = re.search(r"^concept-id:\s*(NC-\d+)", txt, flags=re.M)
        ver_m = re.search(r"^version:\s*([0-9.]+)", txt, flags=re.M)
        if not cid_m or not ver_m:
            errors.append(f"{nc.relative_to(root)}: отсутствует concept-id или version во frontmatter")
            continue
        cid, ver = cid_m.group(1), ver_m.group(1)
        ids = re.findall(r'<a id="(N\d+)"></a>', txt)
        nums = [int(x[1:]) for x in ids]
        if len(ids) != len(set(ids)) or set(nums) != set(range(1, len(ids) + 1)):
            errors.append(f"{nc.relative_to(root)}: нарушена нумерация якорей N1..N{len(ids)}")
        nc_anchors[cid] = set(ids)

        row_m = re.search(rf"^\|\s*{cid}\s*\|.*?\|\s*N1–N(\d+)\s*\|\s*([0-9.]+)\s*\|", creadme, flags=re.M)
        if not row_m or int(row_m.group(1)) != len(ids) or row_m.group(2) != ver:
            errors.append(f"concepts/README.md: рассинхрон версии или количества пунктов для {cid}")

        for doc_rel in re.findall(r'^\s*-\s*doc:\s*"([^"]+)"', txt, flags=re.M):
            if not (root / doc_rel).exists():
                errors.append(f"{nc.relative_to(root)}: не найден source doc {doc_rel}")
        for rel_path in re.findall(r"^\s*-\s*(doc/\S+|concepts/\S+|references/\S+)", txt, flags=re.M):
            if not (root / rel_path).exists():
                errors.append(f"{nc.relative_to(root)}: не найден related {rel_path}")
        if "pkm-draft-2026-11-10" in txt and pdf_sha not in txt:
            errors.append(f"{nc.relative_to(root)}: SHA-256 PDF не совпадает с {pdf_path.relative_to(root)}")

    ppt_files = sorted((root / "doc/requirements/preproject").glob("PPT-*.md"))
    ppt_readme = (root / "doc/requirements/preproject/README.md").read_text(encoding="utf-8")
    for pf in ppt_files:
        txt = pf.read_text(encoding="utf-8")
        id_m = re.search(r"^id:\s*(PPT-[a-z0-9\-]+)", txt, flags=re.M)
        if not id_m or id_m.group(1) != pf.stem:
            errors.append(f"{pf.relative_to(root)}: id во frontmatter не совпадает с именем файла")
        if pf.name not in ppt_readme:
            errors.append(f"doc/requirements/preproject/README.md: не зарегистрирован {pf.name}")
        basis_m = re.search(r"^basis:\s*\[([^\]]+)\]", txt, flags=re.M)
        if not basis_m:
            errors.append(f"{pf.relative_to(root)}: отсутствует basis")
        else:
            for cid, nid in re.findall(r'"(NC-\d+)#(N\d+)"', basis_m.group(1)):
                if nid not in nc_anchors.get(cid, set()):
                    errors.append(f"{pf.relative_to(root)}: несуществующий пункт основания {cid}#{nid}")

    cov_keys = {(c, n) for c, n, _ in re.findall(r"^\|\s*(NC-\d+)#(N\d+)\s*\|\s*(.+?)\s*\|$", ppt_readme, flags=re.M)}
    all_nc_keys = {(c, n) for c, ns in nc_anchors.items() for n in ns}
    if cov_keys != all_nc_keys:
        errors.append(
            f"doc/requirements/preproject/README.md: неполное покрытие NC->PPT "
            f"(missing={sorted(all_nc_keys - cov_keys)}, extra={sorted(cov_keys - all_nc_keys)})"
        )

    vtr_files = sorted((root / "doc/requirements/regulator").glob("VTR-*.md"))
    vtr_readme = (root / "doc/requirements/regulator/README.md").read_text(encoding="utf-8")
    for vf in vtr_files:
        vtxt = vf.read_text(encoding="utf-8")
        if "status: deprecated" not in vtxt and "Статус: deprecated" not in vtxt:
            errors.append(f"{vf.relative_to(root)}: карточка ВТР должна иметь статус deprecated")
        if vf.name not in vtr_readme:
            errors.append(f"doc/requirements/regulator/README.md: отсутствует {vf.name}")

    return len(nc_anchors), len(all_nc_keys), len(ppt_files), len(vtr_files)


def check_registries_and_orphans(root: pathlib.Path, errors: list[str]) -> None:
    preadme = (root / "doc/proposals/README.md").read_text(encoding="utf-8")
    for rf in sorted((root / "doc/proposals").glob("RFC-*.md")):
        txt = rf.read_text(encoding="utf-8")
        st_m = re.search(r"^Статус:\s*([a-z_]+)", txt, flags=re.M)
        ver_m = re.search(r"^Версия:\s*(v[0-9.]+)", txt, flags=re.M)
        row_m = re.search(
            rf"^\|\s*\[[^\]]*\]\({re.escape(rf.name)}\)\s*\|[^|]+\|\s*([^|]+?)\s*\|\s*([^|]+?)\s*\|",
            preadme,
            flags=re.M,
        )
        if not st_m or not ver_m or not row_m or row_m.group(1).strip() != ver_m.group(1) or st_m.group(1) not in row_m.group(2):
            errors.append(f"doc/proposals/README.md: рассинхрон статуса/версии {rf.name}")

    areadme = (root / "doc/adr/README.md").read_text(encoding="utf-8")
    for af in sorted((root / "doc/adr").glob("ADR-*.md")):
        st_m = re.search(r"^Статус:\s*([a-z_]+)", af.read_text(encoding="utf-8"), flags=re.M)
        line_m = re.search(rf"^-\s*\[[^\]]*\]\({re.escape(af.name)}\)\s*—\s*(.+)$", areadme, flags=re.M)
        if not st_m or not line_m or st_m.group(1) not in line_m.group(1):
            errors.append(f"doc/adr/README.md: рассинхрон статуса {af.name}")

    qreadme = (root / "doc/questions/README.md").read_text(encoding="utf-8")
    for qf in sorted((root / "doc/questions").glob("Q-*.md")):
        st_m = re.search(r"^Статус:\s*([a-z_]+)", qf.read_text(encoding="utf-8"), flags=re.M)
        row_m = re.search(rf"^\|\s*\[[^\]]*\]\({re.escape(qf.name)}\)\s*\|\s*(.+?)\s*\|$", qreadme, flags=re.M)
        if not st_m or not row_m or st_m.group(1) not in row_m.group(1):
            errors.append(f"doc/questions/README.md: рассинхрон статуса {qf.name}")

    ireadme = (root / "incoming/README.md").read_text(encoding="utf-8")
    for sf in sorted((root / "incoming/session").glob("*.md")):
        if sf.name != "AGENTS.md" and sf.name not in ireadme:
            errors.append(f"incoming/README.md: не зарегистрирована выжимка {sf.name}")

    searchable_corpus = "\n".join(
        p.read_text(encoding="utf-8")
        for p in iter_repo_files(root)
        if p.suffix in {".md", ".tsp", ".json", ".yml", ".yaml"} or p.name == "Makefile"
    )
    for p in iter_repo_files(root):
        rel = p.relative_to(root)
        if p.name in ROOT_META_FILES or rel.parts[0] in {".github", "scripts"}:
            if p.name not in searchable_corpus and p.name not in ROOT_META_FILES:
                errors.append(f"{rel}: файл не упомянут в Makefile/CI/документации")
            continue
        if p.name not in searchable_corpus:
            errors.append(f"{rel}: файл-сирота (нет ни одной ссылки по репозиторию)")


ROUTE_DUP_RE = re.compile(
    r"\b(?:GET|POST|PUT|DELETE|PATCH)\s+(?:https?://[^\s`)]+|\.{3})?(?:/v1/|/commands/|/webhooks/)[^\s`)\"']*"
)


def check_single_source_routes(
    root: pathlib.Path, md_files: list[pathlib.Path], errors: list[str]
) -> None:
    """Единственный источник истины для HTTP-маршрутов /v1/... — schemas/main.tsp."""
    for md in md_files:
        rel = md.relative_to(root).as_posix()
        # Оригиналы и исторические выжимки бесед неизменяемы (AGENTS.md)
        if rel.startswith(("incoming/", "references/")):
            continue
        text = md.read_text(encoding="utf-8")
        # Автогенерируемый справочник из TypeSpec проверяется байт-в-байт в make check-generated
        if rel == "doc/integrations/platforms/schemas/generated/api-reference.md":
            if not text.startswith("<!-- AUTO-GENERATED FROM TypeSpec"):
                errors.append(
                    f"{rel}: отсутствует маркер автогенерации TypeSpec (запусти make generate)"
                )
            continue
        for line_no, line in enumerate(text.splitlines(), start=1):
            for m in ROUTE_DUP_RE.finditer(line):
                errors.append(
                    f"{rel}:{line_no}: дублирование HTTP-маршрута «{m.group(0)}» — "
                    "единственный источник маршрутов: doc/integrations/platforms/schemas/main.tsp "
                    "(ссылайся на имя операции TypeSpec, не копируй путь /v1/...)"
                )


def main() -> int:
    root = pathlib.Path(__file__).resolve().parent.parent
    md_files = iter_repo_files(root, ".md")
    errors: list[str] = []

    check_repo_link_boundaries(root, md_files, errors)
    json_cnt, json_blocks_cnt, svg_cnt = check_json_and_svg(root, md_files, errors)
    check_adr005_homes(root, errors)
    check_single_source_routes(root, md_files, errors)
    nc_cnt, nc_pts_cnt, ppt_cnt, vtr_cnt = check_concepts_ppt_vtr(root, errors)
    check_registries_and_orphans(root, errors)

    if errors:
        print("ОШИБКИ ЦЕЛОСТНОСТИ РЕПОЗИТОРИЯ:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(
        f"OK: целостность проверена ({len(md_files)} .md, {json_cnt} .json, "
        f"{json_blocks_cnt} json-блоков, {svg_cnt} .svg, {nc_cnt} концептов / {nc_pts_cnt} п., "
        f"{ppt_cnt} ППТ, {vtr_cnt} ВТР, все реестры синхронны, 0 сирот)."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
