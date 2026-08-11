#!/usr/bin/env python3
"""
对「权威源冲突-多树同名.tsv」做 A/B 内容摘要：
  - 文件大小
  - 全文 MD5 / 去空白 MD5
  - 分类：identical | whitespace_only | divergent | missing_side

输出：清单/权威冲突-AB内容摘要.tsv · 摘要 json
默认处理全部冲突（可用 --limit）。
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path("/root/rollsmary-wpf")
LIST = ROOT / "docs" / "系统演练" / "清单"
CONF = LIST / "权威源冲突-多树同名.tsv"
OUT = LIST / "权威冲突-AB内容摘要.tsv"
SUM = LIST / "权威冲突-AB内容摘要.json"


def norm_ws(b: bytes) -> bytes:
    try:
        t = b.decode("utf-8", errors="replace")
    except Exception:
        t = b.decode("latin-1", errors="replace")
    t = t.replace("\r\n", "\n").replace("\r", "\n")
    t = re.sub(r"[ \t]+", " ", t)
    t = re.sub(r"\n{3,}", "\n\n", t)
    return t.strip().encode("utf-8", errors="replace")


def md5(b: bytes) -> str:
    return hashlib.md5(b).hexdigest()


def classify(paths: list[Path]) -> dict:
    blobs = []
    for p in paths:
        if p.is_file():
            data = p.read_bytes()
            if data.startswith(b"\xef\xbb\xbf"):
                data = data[3:]
            blobs.append((p, data))
        else:
            blobs.append((p, None))

    existing = [(p, d) for p, d in blobs if d is not None]
    if len(existing) < 2:
        return {
            "class": "missing_side",
            "n_files": len(existing),
            "sizes": [len(d) if d is not None else -1 for _, d in blobs],
            "md5": [],
            "md5_norm": [],
        }

    raw_h = [md5(d) for _, d in existing]
    norm_h = [md5(norm_ws(d)) for _, d in existing]
    sizes = [len(d) for _, d in existing]

    if len(set(raw_h)) == 1:
        cls = "identical"
    elif len(set(norm_h)) == 1:
        cls = "whitespace_only"
    else:
        cls = "divergent"

    return {
        "class": cls,
        "n_files": len(existing),
        "sizes": sizes,
        "md5": raw_h,
        "md5_norm": norm_h,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=0, help="0=all")
    args = ap.parse_args()

    rows_out = []
    ctr = Counter()
    with CONF.open(encoding="utf-8", errors="replace", newline="") as f:
        r = csv.DictReader((line.replace("\r", "") for line in f), delimiter="\t")
        for i, row in enumerate(r):
            if args.limit and i >= args.limit:
                break
            cands = [c.strip() for c in (row.get("candidates") or "").split(";") if c.strip()]
            # prefer first two: usually A then B
            paths = [ROOT / c for c in cands[:4]]
            info = classify(paths)
            ctr[info["class"]] += 1
            rows_out.append({
                "object_key": row.get("object_key", ""),
                "n_candidates": row.get("n_candidates", ""),
                "winner": row.get("winner", ""),
                "class": info["class"],
                "n_files": info["n_files"],
                "sizes": ",".join(map(str, info["sizes"])),
                "md5": ",".join(info["md5"]),
                "md5_norm": ",".join(info["md5_norm"]),
                "candidates": ";".join(cands[:4]),
            })

    with OUT.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(
            f,
            fieldnames=[
                "object_key", "n_candidates", "winner", "class", "n_files",
                "sizes", "md5", "md5_norm", "candidates",
            ],
            delimiter="\t",
        )
        w.writeheader()
        w.writerows(rows_out)

    summary = {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "total": len(rows_out),
        "by_class": dict(ctr),
        "output": str(OUT.relative_to(ROOT)),
    }
    SUM.write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(summary, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
