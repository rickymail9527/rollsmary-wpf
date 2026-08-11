#!/usr/bin/env python3
"""
权威清单 vs Docker 实例：对象是否存在（结构漂移）。

模式:
  --closure   仅登录闭包 + 枢纽（默认，快）
  --full      权威 winner 全量（~9k）vs 各库 sys.objects / types / sequences
  --both      先 full 再附闭包/枢纽摘要

输出:
  清单/结构漂移-Docker.tsv          （--closure 或缺省）
  清单/结构漂移-Docker-全量.tsv     （--full）
  清单/结构漂移-Docker-全量-缺失.tsv
  清单/结构漂移-Docker.json / 结构漂移-Docker-全量.json
"""
from __future__ import annotations

import argparse
import csv
import json
import re
import subprocess
from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path("/root/rollsmary-wpf")
LIST = ROOT / "docs" / "系统演练" / "清单"
CLOSURE = LIST / "最小登录闭包-部署序建议.tsv"
WINNER = LIST / "权威对象清单-winner.tsv"
OUT_CLOSURE = LIST / "结构漂移-Docker.tsv"
OUT_FULL = LIST / "结构漂移-Docker-全量.tsv"
OUT_MISS = LIST / "结构漂移-Docker-全量-缺失.tsv"
SUM_CLOSURE = LIST / "结构漂移-Docker.json"
SUM_FULL = LIST / "结构漂移-Docker-全量.json"

SQLCMD = [
    "docker", "exec", "-i", "rollsmary-sql",
    "/opt/mssql-tools18/bin/sqlcmd",
    "-S", "localhost", "-U", "sa", "-P", "RollsMary_Str0ng!", "-C",
    "-s", "|", "-W", "-h", "-1",
]

CATALOG_DB = {
    "RollsMary": "RollsMary",
    "SUNERP": "SUNERP",
    "CRM": "CRM",
    "RollsMary_Operate": "RollsMary_Operate",
    "RollsMary_Archive": "RollsMary_Archive",
    "RollexAcct": "RollexAcct",
    "RollsMary_Sync": "RollsMary_Sync",
}

# inventory kind → live kind bucket
KIND_MAP = {
    "table": "table",
    "view": "view",
    "procedure": "procedure",
    "function": "function",
    "type": "type",
    "sequence": "sequence",
    "db_trigger": "db_trigger",
    "security": "security",
}

HUBS = [
    ("RollsMary", "dbo", "mAgent", False),
    ("RollsMary", "dbo", "eRollTran", False),
    ("RollsMary", "dbo", "eIOUTran", False),
    ("RollsMary", "dbo", "eSMS", True),
    ("RollsMary", "dbo", "mParam", True),
    ("RollsMary", "dbo", "mCurrency", True),
    ("RollsMary_Sync", "dbo", "eTableLog", True),
]


def run_q(db: str, q: str, timeout: int = 120) -> str:
    try:
        p = subprocess.run(
            SQLCMD + ["-d", db, "-Q", q],
            capture_output=True,
            text=True,
            timeout=timeout,
        )
        return p.stdout or ""
    except Exception as e:
        return f"ERR:{e}"


def db_exists(db: str) -> bool:
    out = run_q("master", f"SET NOCOUNT ON; SELECT CASE WHEN DB_ID(N'{db}') IS NULL THEN 0 ELSE 1 END AS x;")
    # first data token should be 0 or 1
    for line in out.splitlines():
        line = line.strip()
        if line in ("0", "1"):
            return line == "1"
        if "|" in line:
            tok = line.split("|")[0].strip()
            if tok in ("0", "1"):
                return tok == "1"
    return False


def load_live_catalog(db: str) -> dict[tuple[str, str, str], str]:
    """
    key: (schema.lower(), name.lower(), kind_bucket) -> type_desc
    kinds: table|view|procedure|function|type|sequence|db_trigger
    """
    if not db_exists(db):
        return {}

    live: dict[tuple[str, str, str], str] = {}

    # ordinary objects
    q = """
SET NOCOUNT ON;
SELECT s.name, o.name, o.type, o.type_desc
FROM sys.objects o
INNER JOIN sys.schemas s ON s.schema_id = o.schema_id
WHERE o.is_ms_shipped = 0
  AND o.type IN (
    'U','V','P','PC','FN','IF','TF','FS','FT','TR','TA','SO'
  );
"""
    out = run_q(db, q, timeout=180)
    type_to_kind = {
        "U": "table",
        "V": "view",
        "P": "procedure",
        "PC": "procedure",
        "FN": "function",
        "IF": "function",
        "TF": "function",
        "FS": "function",
        "FT": "function",
        "TR": "trigger",  # table trigger — inventory rarely lists these as separate winners
        "TA": "trigger",
        "SO": "sequence",
    }
    def _split_row(line: str) -> list[str]:
        if "|" in line:
            return [p.strip() for p in line.split("|")]
        return line.split()

    for line in out.splitlines():
        line = line.strip()
        if not line or line.startswith("ERR") or set(line) <= set("-| "):
            continue
        parts = _split_row(line)
        if len(parts) < 3:
            continue
        sch, nam, typ = parts[0], parts[1], parts[2].strip()
        if typ not in type_to_kind:
            continue
        kind = type_to_kind[typ]
        if kind == "trigger":
            live[(sch.lower(), nam.lower(), "trigger")] = typ
            continue
        live[(sch.lower(), nam.lower(), kind)] = typ

    # sequences explicit (some versions)
    q2 = """
SET NOCOUNT ON;
SELECT s.name, seq.name
FROM sys.sequences seq
INNER JOIN sys.schemas s ON s.schema_id = seq.schema_id;
"""
    out2 = run_q(db, q2)
    for line in out2.splitlines():
        line = line.strip()
        if not line or set(line) <= set("-| "):
            continue
        parts = _split_row(line)
        if len(parts) >= 2 and re.match(r"^[A-Za-z_]", parts[0]):
            live[(parts[0].lower(), parts[1].lower(), "sequence")] = "SO"

    # user types
    q3 = """
SET NOCOUNT ON;
SELECT s.name, t.name
FROM sys.types t
INNER JOIN sys.schemas s ON s.schema_id = t.schema_id
WHERE t.is_user_defined = 1;
"""
    out3 = run_q(db, q3)
    for line in out3.splitlines():
        line = line.strip()
        if not line or set(line) <= set("-| "):
            continue
        parts = _split_row(line)
        if len(parts) >= 2 and re.match(r"^[A-Za-z_]", parts[0]):
            live[(parts[0].lower(), parts[1].lower(), "type")] = "TYPE"

    # database-level DDL triggers
    q4 = """
SET NOCOUNT ON;
SELECT t.name
FROM sys.triggers t
WHERE t.parent_class_desc = 'DATABASE';
"""
    out4 = run_q(db, q4)
    for line in out4.splitlines():
        line = line.strip()
        if not line or set(line) <= set("-| "):
            continue
        parts = _split_row(line)
        nam = parts[0] if parts else ""
        if nam and re.match(r"^[A-Za-z_]", nam):
            live[("dbo", nam.lower(), "db_trigger")] = "DB_TR"

    return live


def object_id_one(db: str, schema: str, name: str) -> int | None:
    q = f"SET NOCOUNT ON; SELECT ISNULL(OBJECT_ID(N'{schema}.{name}'), -1) AS oid;"
    out = run_q(db, q, timeout=30)
    for line in out.splitlines():
        line = line.strip()
        if not line or set(line) <= set("-| "):
            continue
        tok = line.split("|")[0].strip() if "|" in line else line.split()[0]
        if re.fullmatch(r"-?\d+", tok):
            v = int(tok)
            return None if v < 0 else v
    return None


def scan_closure() -> dict:
    rows = []
    if CLOSURE.is_file():
        with CLOSURE.open(encoding="utf-8", errors="replace", newline="") as f:
            r = csv.DictReader((line.replace("\r", "") for line in f), delimiter="\t")
            for row in r:
                cat = (row.get("catalog") or "").strip()
                sch = (row.get("schema") or "dbo").strip()
                nam = (row.get("name") or "").strip()
                db = CATALOG_DB.get(cat, cat)
                oid = object_id_one(db, sch, nam) if db_exists(db) else None
                rows.append({
                    "scope": "login_closure",
                    "catalog": cat,
                    "db": db,
                    "schema": sch,
                    "name": nam,
                    "kind": (row.get("kind") or "").strip(),
                    "expect_present": 1,
                    "present": 1 if oid else 0,
                    "object_id": oid or "",
                    "path": (row.get("path") or "").strip(),
                })

    for cat, sch, nam, exp in HUBS:
        db = CATALOG_DB.get(cat, cat)
        oid = object_id_one(db, sch, nam) if db_exists(db) else None
        rows.append({
            "scope": "hub",
            "catalog": cat,
            "db": db,
            "schema": sch,
            "name": nam,
            "kind": "hub",
            "expect_present": 1 if exp else 0,
            "present": 1 if oid else 0,
            "object_id": oid or "",
            "path": "",
        })

    with OUT_CLOSURE.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(
            f,
            fieldnames=[
                "scope", "catalog", "db", "schema", "name", "kind",
                "expect_present", "present", "object_id", "path",
            ],
            delimiter="\t",
        )
        w.writeheader()
        w.writerows(rows)

    missing = [r for r in rows if r["expect_present"] and not r["present"]]
    summary = {
        "mode": "closure",
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "total_checked": len(rows),
        "missing_expected_n": len(missing),
        "missing_expected": [f"{r['db']}.{r['schema']}.{r['name']}" for r in missing],
        "closure_present": sum(1 for r in rows if r["scope"] == "login_closure" and r["present"]),
        "closure_total": sum(1 for r in rows if r["scope"] == "login_closure"),
        "output": str(OUT_CLOSURE.relative_to(ROOT)),
    }
    SUM_CLOSURE.write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
    return summary


def scan_full() -> dict:
    if not WINNER.is_file():
        raise SystemExit(f"missing {WINNER}; run 权威源仲裁与依赖解析.py first")

    winners = []
    with WINNER.open(encoding="utf-8", errors="replace", newline="") as f:
        r = csv.DictReader((line.replace("\r", "") for line in f), delimiter="\t")
        for row in r:
            winners.append({
                "catalog": (row.get("catalog") or "").strip(),
                "schema": (row.get("schema") or "dbo").strip(),
                "name": (row.get("name") or "").strip(),
                "kind": (row.get("kind") or "").strip(),
                "tier": (row.get("tier") or "").strip(),
                "path": (row.get("path") or "").strip(),
            })

    # load live once per db
    live_by_db: dict[str, dict] = {}
    db_status = {}
    for cat, db in CATALOG_DB.items():
        if any(w["catalog"] == cat for w in winners) or db == "RollsMary_Sync":
            exists = db_exists(db)
            db_status[db] = "exists" if exists else "missing_db"
            if exists:
                print(f"loading live catalog {db}...", flush=True)
                live_by_db[db] = load_live_catalog(db)
                print(f"  live keys={len(live_by_db[db])}", flush=True)
            else:
                live_by_db[db] = {}

    rows = []
    by_kind = Counter()
    by_cat = Counter()
    miss_by_kind = Counter()
    miss_by_cat = Counter()
    skip_security = 0
    present_n = 0
    missing_n = 0

    for w in winners:
        cat = w["catalog"]
        db = CATALOG_DB.get(cat, cat)
        sch, nam, kind = w["schema"], w["name"], w["kind"]
        kind_b = KIND_MAP.get(kind, kind)
        by_kind[kind] += 1
        by_cat[cat] += 1

        # security: not in sys.objects as ordinary; mark skipped/check soft
        if kind_b == "security":
            skip_security += 1
            # soft check: try OBJECT_ID rarely works for users
            status = "skipped_security"
            present = ""
            note = "security scripts not compared via OBJECT_ID"
            rows.append({
                "catalog": cat,
                "db": db,
                "schema": sch,
                "name": nam,
                "kind": kind,
                "status": status,
                "present": present,
                "db_status": db_status.get(db, "unknown"),
                "path": w["path"],
                "note": note,
            })
            continue

        if db_status.get(db) == "missing_db":
            missing_n += 1
            miss_by_kind[kind] += 1
            miss_by_cat[cat] += 1
            rows.append({
                "catalog": cat,
                "db": db,
                "schema": sch,
                "name": nam,
                "kind": kind,
                "status": "missing_db",
                "present": 0,
                "db_status": "missing_db",
                "path": w["path"],
                "note": "",
            })
            continue

        live = live_by_db.get(db, {})
        key = (sch.lower(), nam.lower(), kind_b)
        # fallbacks: procedure sometimes under dbo when inventory has spa
        found = key in live
        note = ""
        if not found and kind_b in ("procedure", "function", "table", "view"):
            # try any schema same name+kind
            alts = [k for k in live if k[1] == nam.lower() and k[2] == kind_b]
            if alts:
                found = True
                note = f"name_match_schema={alts[0][0]}"
            elif kind_b == "procedure":
                # CLR/ext
                alts2 = [k for k in live if k[1] == nam.lower() and k[2] == "procedure"]
                if alts2:
                    found = True
                    note = f"proc_any_schema={alts2[0][0]}"

        if found:
            present_n += 1
            status = "present"
            pr = 1
        else:
            missing_n += 1
            miss_by_kind[kind] += 1
            miss_by_cat[cat] += 1
            status = "missing"
            pr = 0

        rows.append({
            "catalog": cat,
            "db": db,
            "schema": sch,
            "name": nam,
            "kind": kind,
            "status": status,
            "present": pr,
            "db_status": db_status.get(db, ""),
            "path": w["path"],
            "note": note,
        })

    # write full + missing only
    fields = [
        "catalog", "db", "schema", "name", "kind", "status",
        "present", "db_status", "path", "note",
    ]
    with OUT_FULL.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields, delimiter="\t")
        w.writeheader()
        w.writerows(rows)

    miss_rows = [r for r in rows if r["status"] in ("missing", "missing_db")]
    with OUT_MISS.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields, delimiter="\t")
        w.writeheader()
        w.writerows(miss_rows)

    comparable = present_n + missing_n  # excludes security skip
    summary = {
        "mode": "full",
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "winner_total": len(winners),
        "comparable_n": comparable,
        "present_n": present_n,
        "missing_n": missing_n,
        "skipped_security_n": skip_security,
        "coverage_pct": round(100.0 * present_n / comparable, 2) if comparable else 0,
        "db_status": db_status,
        "live_object_counts": {db: len(v) for db, v in live_by_db.items()},
        "by_catalog_winner": dict(by_cat),
        "by_kind_winner": dict(by_kind),
        "missing_by_catalog": dict(miss_by_cat),
        "missing_by_kind": dict(miss_by_kind),
        "missing_sample": [
            f"{r['db']}.{r['schema']}.{r['name']}[{r['kind']}]"
            for r in miss_rows[:40]
        ],
        "outputs": {
            "full": str(OUT_FULL.relative_to(ROOT)),
            "missing_only": str(OUT_MISS.relative_to(ROOT)),
            "summary": str(SUM_FULL.relative_to(ROOT)),
        },
    }
    SUM_FULL.write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
    return summary


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--closure", action="store_true", help="login closure only")
    ap.add_argument("--full", action="store_true", help="all winner objects")
    ap.add_argument("--both", action="store_true", help="full + closure")
    args = ap.parse_args()

    if not args.closure and not args.full and not args.both:
        args.full = True  # user asked for full scan as default when expanding

    results = {}
    rc = 0
    if args.both or args.full:
        print("=== FULL winner vs Docker ===", flush=True)
        results["full"] = scan_full()
        print(json.dumps(results["full"], ensure_ascii=False, indent=2))
        if results["full"].get("missing_n", 0) > 0:
            rc = 1
    if args.both or args.closure:
        print("=== CLOSURE + hubs ===", flush=True)
        results["closure"] = scan_closure()
        print(json.dumps(results["closure"], ensure_ascii=False, indent=2))
        if results["closure"].get("missing_expected_n", 0) > 0:
            rc = 1

    # combined pointer
    if results:
        (LIST / "结构漂移-最近一次.json").write_text(
            json.dumps(results, ensure_ascii=False, indent=2), encoding="utf-8"
        )
    return rc


if __name__ == "__main__":
    raise SystemExit(main())
