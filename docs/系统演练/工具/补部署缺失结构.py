#!/usr/bin/env python3
"""
按「结构漂移-Docker-全量-缺失.tsv」补部署权威脚本到 Docker。

默认排除:
  - schema = test
  - kind = security
  - 明显垃圾名 Sheet1_

部署序: type → table → function → view → sequence → procedure → db_trigger
多轮 sqlcmd，策略同 部署登录闭包.py。

用法:
  python3 docs/系统演练/工具/补部署缺失结构.py
  python3 docs/系统演练/工具/补部署缺失结构.py --include-test
  python3 docs/系统演练/工具/补部署缺失结构.py --dry-run
  python3 docs/系统演练/工具/补部署缺失结构.py --rounds 8 --rescan
"""
from __future__ import annotations

import argparse
import csv
import json
import re
import subprocess
import sys
from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path("/root/rollsmary-wpf")
LIST = ROOT / "docs" / "系统演练" / "清单"
MISS = LIST / "结构漂移-Docker-全量-缺失.tsv"
LOG_DIR = LIST / "部署日志"

SQLCMD_BASE = [
    "docker", "exec", "-i", "rollsmary-sql",
    "/opt/mssql-tools18/bin/sqlcmd",
    "-S", "localhost", "-U", "sa", "-P", "RollsMary_Str0ng!", "-C", "-r", "1",
]

CATALOG_DB = {
    "RollsMary": "RollsMary",
    "SUNERP": "SUNERP",
    "CRM": "CRM",
    "RollsMary_Operate": "RollsMary_Operate",
    "RollsMary_Archive": "RollsMary_Archive",
    "RollexAcct": "RollexAcct",
}

KIND_ORDER = {
    "type": 0,
    "table": 1,
    "function": 2,
    "view": 3,
    "sequence": 4,
    "procedure": 5,
    "db_trigger": 6,
}

ALREADY_OK = re.compile(
    r"already an object|already exists|There is already|duplicate key|"
    r"Cannot create.*because it already|already an entry",
    re.I,
)
# Only permission / already-exists noise is soft. Dependency failures are HARD
# so multipass can retry; final success requires object_present().
SOFT_ERR = re.compile(
    r"Cannot find the user|Cannot grant|Cannot deny|Cannot revoke|"
    r"There is already an object|already an object|already exists",
    re.I,
)
HARD_ERR = re.compile(r"^Msg\s+\d+,\s+Level\s+(1[6-9]|[2-9]\d)", re.I | re.M)
GRANT_LINE = re.compile(r"^\s*(GRANT|DENY|REVOKE|ALTER\s+AUTHORIZATION)\b", re.I)


def preprocess(sql: str) -> str:
    return "\n".join(
        ln for ln in sql.splitlines() if not GRANT_LINE.search(ln)
    )


def run_sql(db: str, sql: str, timeout: int = 180) -> tuple[bool, str]:
    cmd = SQLCMD_BASE + ["-d", db]
    try:
        p = subprocess.run(
            cmd,
            input=sql.encode("utf-8", errors="replace"),
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=timeout,
        )
        out = p.stdout.decode("utf-8", errors="replace")
        if p.returncode == 0 or ALREADY_OK.search(out):
            return True, out
        hard_blocks = list(
            re.finditer(r"Msg\s+\d+,\s+Level\s+\d+.*?(?=\nMsg\s+\d+|\Z)", out, re.S | re.I)
        )
        if hard_blocks:
            non_soft = []
            for m in hard_blocks:
                block = m.group(0)
                if SOFT_ERR.search(block) or ALREADY_OK.search(block):
                    continue
                if HARD_ERR.search(block):
                    non_soft.append(block[:240])
            if not non_soft:
                return True, out
            return False, out
        return True, out
    except subprocess.TimeoutExpired:
        return False, "TIMEOUT"
    except Exception as e:
        return False, str(e)


def run_file(db: str, path: Path, timeout: int = 180) -> tuple[bool, str]:
    try:
        raw = path.read_bytes()
        if raw.startswith(b"\xef\xbb\xbf"):
            raw = raw[3:]
        text = preprocess(raw.decode("utf-8", errors="replace"))
    except Exception as e:
        return False, f"read error: {e}"
    return run_sql(db, text, timeout=timeout)


def ensure_db(db: str) -> None:
    run_sql("master", f"IF DB_ID(N'{db}') IS NULL CREATE DATABASE [{db}];", timeout=60)
    for fg in ("OLTP_DFG", "OLTP_IFG", "telb", "util"):
        run_sql(
            "master",
            f"""
IF NOT EXISTS (SELECT 1 FROM [{db}].sys.filegroups WHERE name=N'{fg}')
  ALTER DATABASE [{db}] ADD FILEGROUP [{fg}];
IF NOT EXISTS (SELECT 1 FROM [{db}].sys.database_files WHERE name=N'{db}_{fg}')
BEGIN TRY
  ALTER DATABASE [{db}] ADD FILE (
    NAME=N'{db}_{fg}',
    FILENAME=N'/var/opt/mssql/data/{db}_{fg}.ndf',
    SIZE=32MB, FILEGROWTH=32MB
  ) TO FILEGROUP [{fg}];
END TRY BEGIN CATCH END CATCH
""",
            timeout=60,
        )


def ensure_schema(db: str, schema: str) -> None:
    if not schema or schema.lower() in ("dbo", "sys", "guest", "INFORMATION_SCHEMA".lower()):
        return
    # bracket-safe simple identifiers
    if not re.match(r"^[A-Za-z_][\w]*$", schema):
        return
    run_sql(
        db,
        f"""
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'{schema}')
  EXEC(N'CREATE SCHEMA [{schema}] AUTHORIZATION [dbo]');
""",
        timeout=30,
    )


def object_present(db: str, schema: str, name: str, kind: str) -> bool:
    """Verify object exists after deploy (strict)."""
    if kind == "type":
        q = f"""
SET NOCOUNT ON;
SELECT CASE WHEN EXISTS (
  SELECT 1 FROM sys.types t
  JOIN sys.schemas s ON s.schema_id=t.schema_id
  WHERE t.is_user_defined=1 AND s.name=N'{schema}' AND t.name=N'{name}'
) THEN 1 ELSE 0 END;
"""
    elif kind == "sequence":
        q = f"""
SET NOCOUNT ON;
SELECT CASE WHEN OBJECT_ID(N'{schema}.{name}', 'SO') IS NOT NULL THEN 1 ELSE 0 END;
"""
    elif kind == "db_trigger":
        q = f"""
SET NOCOUNT ON;
SELECT CASE WHEN EXISTS (
  SELECT 1 FROM sys.triggers WHERE name=N'{name}' AND parent_class_desc='DATABASE'
) THEN 1 ELSE 0 END;
"""
    else:
        # table/view/proc/function
        q = f"""
SET NOCOUNT ON;
SELECT CASE WHEN OBJECT_ID(N'{schema}.{name}') IS NOT NULL THEN 1 ELSE 0 END;
"""
    ok, out = run_sql(db, q, timeout=30)
    if not ok:
        return False
    for line in out.splitlines():
        tok = line.strip().split()[0] if line.strip() else ""
        if tok == "1":
            return True
        if tok == "0":
            return False
    return False


def should_skip(row: dict, include_test: bool) -> str | None:
    sch = (row.get("schema") or "").lower()
    nam = row.get("name") or ""
    kind = (row.get("kind") or "").lower()
    if kind == "security":
        return "security"
    if not include_test and sch == "test":
        return "test_schema"
    if nam.startswith("Sheet") or re.match(r"^Sheet\d", nam, re.I):
        return "junk_sheet"
    path = row.get("path") or ""
    if not path:
        return "no_path"
    if not (ROOT / path).is_file():
        return "file_missing"
    return None


def load_candidates(include_test: bool) -> tuple[list[dict], dict]:
    if not MISS.is_file():
        raise SystemExit(f"missing {MISS}; run 结构漂移扫描.py --full first")
    rows = []
    skipped = defaultdict(int)
    with MISS.open(encoding="utf-8", errors="replace", newline="") as f:
        r = csv.DictReader((line.replace("\r", "") for line in f), delimiter="\t")
        for row in r:
            row = {k: (v or "").strip() for k, v in row.items()}
            why = should_skip(row, include_test)
            if why:
                skipped[why] += 1
                continue
            rows.append(row)
    rows.sort(
        key=lambda r: (
            KIND_ORDER.get(r.get("kind", ""), 9),
            r.get("catalog", ""),
            r.get("schema", ""),
            r.get("name", ""),
        )
    )
    return rows, dict(skipped)


def deploy(rows: list[dict], rounds: int, log: Path) -> dict:
    by_db: dict[str, list[tuple[str, Path, dict]]] = defaultdict(list)
    for row in rows:
        db = CATALOG_DB.get(row["catalog"], row["catalog"])
        label = f"{row['schema']}.{row['name']}"
        by_db[db].append((label, ROOT / row["path"], row))

    verified_ok = 0
    soft_no_object = 0
    remaining_global = []

    with log.open("w", encoding="utf-8") as lf:
        lf.write(f"# fill missing structure {datetime.now(timezone.utc).isoformat()}\n")
        lf.write(f"candidates={len(rows)}\n")
        lf.write("strict=object_present_required\n")

        for db, files in by_db.items():
            ensure_db(db)
            schemas = sorted({row["schema"] for _, _, row in files})
            for sch in schemas:
                ensure_schema(db, sch)
                lf.write(f"ENSURE_SCHEMA\t{db}\t{sch}\n")
            lf.write(f"ENSURE_DB\t{db}\tn={len(files)}\n")

        for db, files in by_db.items():
            pending = list(files)
            lf.write(f"\n## {db}\n")
            for rnd in range(1, rounds + 1):
                if not pending:
                    break
                still = []
                prog = 0
                for label, path, row in pending:
                    # already there?
                    if object_present(db, row["schema"], row["name"], row["kind"]):
                        verified_ok += 1
                        prog += 1
                        lf.write(f"OK\tr{rnd}\t{label}\talready\n")
                        continue
                    ok, out = run_file(db, path)
                    present = object_present(db, row["schema"], row["name"], row["kind"])
                    if present:
                        verified_ok += 1
                        prog += 1
                        lf.write(f"OK\tr{rnd}\t{label}\t{row['kind']}\n")
                    else:
                        still.append((label, path, row))
                        err = out.strip().splitlines()
                        msg = (err[-1] if err else out)[:220]
                        tag = "SOFT_NO_OBJ" if ok else "FAIL"
                        if ok:
                            soft_no_object += 1
                        lf.write(f"{tag}\tr{rnd}\t{label}\t{msg}\n")
                lf.write(f"ROUND\t{db}\t{rnd}\tremaining={len(still)}\tprogress={prog}\n")
                if len(still) == len(pending):
                    pending = still
                    break
                pending = still
            for label, path, row in pending:
                remaining_global.append({
                    "db": db,
                    "label": label,
                    "kind": row["kind"],
                    "schema": row["schema"],
                    "path": row["path"],
                })

        lf.write(
            f"\n# summary verified_ok={verified_ok} "
            f"soft_no_object_events={soft_no_object} remaining={len(remaining_global)}\n"
        )
        for r in remaining_global:
            lf.write(f"REMAIN\t{r['db']}\t{r['label']}\t{r['kind']}\t{r['path']}\n")

    return {
        "verified_ok": verified_ok,
        "soft_no_object_events": soft_no_object,
        "remaining_n": len(remaining_global),
        "remaining_by_schema": {
            f"{db}.{sch}": n
            for (db, sch), n in Counter(
                (r["db"], r.get("schema", "?")) for r in remaining_global
            ).items()
        },
        "remaining_sample": remaining_global[:40],
        "log": str(log.relative_to(ROOT)),
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--include-test", action="store_true")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--rounds", type=int, default=8)
    ap.add_argument("--rescan", action="store_true", help="run full drift scan after deploy")
    args = ap.parse_args()

    cands, skipped = load_candidates(args.include_test)
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    ts = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")

    result = {
        "ts": ts,
        "candidates": len(cands),
        "skipped": skipped,
        "by_kind": dict(Counter(r["kind"] for r in cands)),
        "by_catalog": dict(Counter(r["catalog"] for r in cands)),
    }


    if args.dry_run:
        result["dry_run"] = True
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return 0

    log = LOG_DIR / f"补部署缺失-{ts}.log"
    result["deploy"] = deploy(cands, args.rounds, log)

    if args.rescan:
        print("rescanning full drift...", flush=True)
        p = subprocess.run(
            [sys.executable, str(ROOT / "docs/系统演练/工具/结构漂移扫描.py"), "--full"],
            capture_output=True,
            text=True,
            timeout=600,
        )
        result["rescan_exit"] = p.returncode
        # parse last json-ish from stdout - load summary file
        sum_path = LIST / "结构漂移-Docker-全量.json"
        if sum_path.is_file():
            result["rescan"] = json.loads(sum_path.read_text(encoding="utf-8"))

    out_json = LOG_DIR / f"补部署缺失-{ts}.json"
    out_json.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0 if result.get("deploy", {}).get("remaining_n", 1) == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
