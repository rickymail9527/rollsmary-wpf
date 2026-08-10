#!/usr/bin/env python3
"""Extract text from docx/xlsx/pdf under repo into docs/comment-ledger/raw/office.
Read-only on business sources; only writes under comment-ledger.
"""
from __future__ import annotations

import os
import re
import subprocess
import zipfile
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parents[1] / "原始" / "Office"
SKIP_PARTS = {".git", "docs", "bin", "obj", "packages"}

KW_RE = re.compile(
    r"(登录|登錄|Login|数据库|資料庫|配置|Remark|Task\s*#|OP#|注意|厅柜|廳櫃|"
    r"CompNo|密码|密碼|演示|demo|说明|說明)",
    re.I,
)
HAN_RE = re.compile(r"[\u4e00-\u9fff]")


def should_skip(p: Path) -> bool:
    return bool(set(p.parts) & SKIP_PARTS)


def extract_docx(path: Path) -> str:
    try:
        with zipfile.ZipFile(path) as z:
            if "word/document.xml" not in z.namelist():
                return ""
            root = ET.fromstring(z.read("word/document.xml"))
        texts = []
        for t in root.iter(
            "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}t"
        ):
            if t.text:
                texts.append(t.text)
            if t.tail:
                texts.append(t.tail)
        return "\n".join(texts)
    except Exception as e:
        return f"[EXTRACT_ERROR] {e}"


def extract_xlsx(path: Path, max_cells: int = 3000) -> str:
    try:
        with zipfile.ZipFile(path) as z:
            shared: list[str] = []
            if "xl/sharedStrings.xml" in z.namelist():
                sroot = ET.fromstring(z.read("xl/sharedStrings.xml"))
                ns = "{http://schemas.openxmlformats.org/spreadsheetml/2006/main}"
                for si in sroot.iter(f"{ns}si"):
                    parts = []
                    for t in si.iter(f"{ns}t"):
                        if t.text:
                            parts.append(t.text)
                    shared.append("".join(parts))
            lines: list[str] = []
            count = 0
            ns = "{http://schemas.openxmlformats.org/spreadsheetml/2006/main}"
            for name in z.namelist():
                if not name.startswith("xl/worksheets/sheet") or not name.endswith(
                    ".xml"
                ):
                    continue
                sheet = ET.fromstring(z.read(name))
                lines.append(f"## {name}")
                for c in sheet.iter(f"{ns}c"):
                    if count >= max_cells:
                        lines.append(f"[TRUNCATED at {max_cells} cells]")
                        return "\n".join(lines)
                    ref = c.get("r", "")
                    t = c.get("t")
                    v = c.find(f"{ns}v")
                    is_elem = c.find(f"{ns}is")
                    val = ""
                    if t == "s" and v is not None and v.text is not None:
                        try:
                            val = shared[int(v.text)]
                        except Exception:
                            val = v.text
                    elif t == "inlineStr" and is_elem is not None:
                        parts = []
                        for tt in is_elem.iter(f"{ns}t"):
                            if tt.text:
                                parts.append(tt.text)
                        val = "".join(parts)
                    elif v is not None and v.text:
                        val = v.text
                    if val and val.strip():
                        lines.append(f"{ref}\t{val.strip()}")
                        count += 1
            return "\n".join(lines)
    except Exception as e:
        return f"[EXTRACT_ERROR] {e}"


def safe_name(rel: Path) -> str:
    s = str(rel).replace("/", "__")
    return s[:180]


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    docx_files, xlsx_files, pdf_files, doc_files = [], [], [], []
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dirnames[:] = [d for d in dirnames if d not in SKIP_PARTS and not d.startswith(".")]
        p = Path(dirpath)
        if should_skip(p):
            continue
        for fn in filenames:
            fp = p / fn
            low = fn.lower()
            if low.endswith(".docx"):
                docx_files.append(fp)
            elif low.endswith(".xlsx"):
                xlsx_files.append(fp)
            elif low.endswith(".pdf"):
                pdf_files.append(fp)
            elif low.endswith(".doc") and not low.endswith(".docx"):
                doc_files.append(fp)

    docx_files.sort()
    xlsx_files.sort()
    pdf_files.sort()
    doc_files.sort()

    inv = OUT / "清单.txt"
    with inv.open("w", encoding="utf-8") as f:
        f.write(
            f"docx: {len(docx_files)}\nxlsx: {len(xlsx_files)}\n"
            f"pdf: {len(pdf_files)}\ndoc_legacy: {len(doc_files)}\n\n"
        )
        for label, files in [
            ("DOCX", docx_files),
            ("XLSX", xlsx_files),
            ("PDF", pdf_files),
            ("DOC", doc_files),
        ]:
            f.write(f"=== {label} ===\n")
            for fp in files:
                f.write(str(fp.relative_to(ROOT)) + "\n")

    keyword_hits: list[str] = []
    chinese_hits: list[str] = []
    errors: list[str] = []

    def collect_hits(rel: Path, text: str) -> None:
        for li, line in enumerate(text.splitlines(), 1):
            line = line.strip()
            if not line or line.startswith("##"):
                continue
            val = line.split("\t", 1)[-1] if "\t" in line else line
            if KW_RE.search(val):
                keyword_hits.append(f"{rel}:{li}:{val[:500]}")
            if HAN_RE.search(val) and len(val) >= 2:
                chinese_hits.append(f"{rel}:{li}:{val[:300]}")

    docx_dir = OUT / "Word文本"
    docx_dir.mkdir(exist_ok=True)
    docx_ok = 0
    for fp in docx_files:
        rel = fp.relative_to(ROOT)
        text = extract_docx(fp)
        if text.startswith("[EXTRACT_ERROR]"):
            errors.append(f"{rel}: {text}")
            continue
        (docx_dir / f"{safe_name(rel)}.txt").write_text(
            text, encoding="utf-8", errors="replace"
        )
        docx_ok += 1
        collect_hits(rel, text)

    xlsx_dir = OUT / "Excel文本"
    xlsx_dir.mkdir(exist_ok=True)
    xlsx_ok = 0
    for fp in xlsx_files:
        rel = fp.relative_to(ROOT)
        text = extract_xlsx(fp)
        if text.startswith("[EXTRACT_ERROR]"):
            errors.append(f"{rel}: {text}")
            continue
        (xlsx_dir / f"{safe_name(rel)}.txt").write_text(
            text, encoding="utf-8", errors="replace"
        )
        xlsx_ok += 1
        collect_hits(rel, text)

    pdf_dir = OUT / "PDF文本"
    pdf_dir.mkdir(exist_ok=True)
    pdf_ok = 0
    for fp in pdf_files:
        rel = fp.relative_to(ROOT)
        outp = pdf_dir / f"{safe_name(rel)}.txt"
        try:
            subprocess.run(
                ["pdftotext", "-layout", "-enc", "UTF-8", str(fp), str(outp)],
                capture_output=True,
                timeout=60,
                check=False,
            )
            if outp.exists():
                pdf_ok += 1
                collect_hits(rel, outp.read_text(encoding="utf-8", errors="replace"))
        except Exception as e:
            errors.append(f"{rel}: {e}")

    (OUT / "关键词命中.txt").write_text("\n".join(keyword_hits), encoding="utf-8")
    ch = chinese_hits
    if len(ch) > 100000:
        ch = ch[:100000] + ["[TRUNCATED chinese hits at 100000]"]
    (OUT / "中文命中.txt").write_text("\n".join(ch), encoding="utf-8")
    (OUT / "抽取错误.txt").write_text("\n".join(errors), encoding="utf-8")
    (OUT / "旧版doc未抽取清单.txt").write_text(
        "\n".join(str(p.relative_to(ROOT)) for p in doc_files)
        + "\n\n# .doc binary not extracted; convert to .docx if needed\n",
        encoding="utf-8",
    )
    stats = (
        f"docx_files: {len(docx_files)}\n"
        f"docx_extracted: {docx_ok}\n"
        f"xlsx_files: {len(xlsx_files)}\n"
        f"xlsx_extracted: {xlsx_ok}\n"
        f"pdf_files: {len(pdf_files)}\n"
        f"pdf_extracted: {pdf_ok}\n"
        f"doc_legacy_listed_only: {len(doc_files)}\n"
        f"keyword_hit_lines: {len(keyword_hits)}\n"
        f"chinese_hit_lines: {min(len(chinese_hits), 100000)}\n"
        f"errors: {len(errors)}\n"
    )
    (OUT / "Office统计.txt").write_text(stats, encoding="utf-8")
    print(stats)


if __name__ == "__main__":
    main()
