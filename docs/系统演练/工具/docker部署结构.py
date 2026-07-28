#!/usr/bin/env python3
"""
Best-effort multi-pass deploy of RedGate-style DB-Source Control into local Docker SQL.
Does NOT invent business data. Target: structure for 结构就绪诊断.sql.
"""
from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
import time
from pathlib import Path

from sqlcmd_env import sqlcmd_base

# no -b: GRANT to missing users must not kill CREATE TABLE; -d added per call
SQLCMD = sqlcmd_base(with_db=False) + ["-r", "1"]

ALREADY_OK = re.compile(
    r"already an object|already exists|There is already|"
    r"duplicate key|Cannot create.*because it already|"
    r"already an entry",
    re.I,
)

# errors that are noise after CREATE succeeded
SOFT_ERR = re.compile(
    r"Cannot find the user|depends on the missing object|"
    r"The module .+ depends on|"
    r"Cannot grant|Cannot deny|Cannot revoke|"
    r"does not exist or you do not have permission",
    re.I,
)

HARD_ERR = re.compile(
    r"^Msg\s+\d+,\s+Level\s+(1[6-9]|[2-9]\d)",
    re.I | re.M,
)

GRANT_LINE = re.compile(
    r"^\s*(GRANT|DENY|REVOKE|ALTER\s+AUTHORIZATION)\b",
    re.I,
)


def preprocess(sql: str) -> str:
    """Drop permission lines that need production logins; keep DDL."""
    lines = []
    for line in sql.splitlines():
        if GRANT_LINE.search(line):
            continue
        lines.append(line)
    return "\n".join(lines)


def run_sql_text(db: str, sql: str, timeout: int = 120) -> tuple[bool, str]:
    cmd = SQLCMD + ["-d", db]
    try:
        p = subprocess.run(
            cmd,
            input=sql.encode("utf-8", errors="replace"),
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=timeout,
        )
        out = p.stdout.decode("utf-8", errors="replace")
        if p.returncode == 0:
            return True, out
        if ALREADY_OK.search(out):
            return True, out
        # hard errors that are only soft noise
        hard = HARD_ERR.findall(out)
        if hard:
            # if every hard-looking block is actually soft, ok
            non_soft = []
            for m in re.finditer(
                r"Msg\s+\d+,\s+Level\s+\d+.*?(?=\nMsg\s+\d+|\Z)",
                out,
                re.S | re.I,
            ):
                block = m.group(0)
                if SOFT_ERR.search(block) or ALREADY_OK.search(block):
                    continue
                non_soft.append(block[:200])
            if not non_soft:
                return True, out
            return False, out
        return True, out  # warnings only
    except subprocess.TimeoutExpired:
        return False, "TIMEOUT"
    except Exception as e:
        return False, str(e)


def run_file(db: str, path: Path, timeout: int = 180) -> tuple[bool, str]:
    try:
        raw = path.read_bytes()
        # strip UTF-8 BOM
        if raw.startswith(b"\xef\xbb\xbf"):
            raw = raw[3:]
        text = raw.decode("utf-8", errors="replace")
        text = preprocess(text)
    except Exception as e:
        return False, f"read error: {e}"
    return run_sql_text(db, text, timeout=timeout)


def ensure_filegroups(db: str) -> None:
    for fg in ("OLTP_DFG", "OLTP_IFG", "telb", "util"):
        run_sql_text(
            "master",
            f"""
IF DB_ID(N'{db}') IS NULL CREATE DATABASE [{db}];
IF NOT EXISTS (SELECT 1 FROM [{db}].sys.filegroups WHERE name=N'{fg}')
  ALTER DATABASE [{db}] ADD FILEGROUP [{fg}];
IF NOT EXISTS (SELECT 1 FROM [{db}].sys.database_files WHERE name=N'{db}_{fg}')
  ALTER DATABASE [{db}] ADD FILE (
    NAME=N'{db}_{fg}',
    FILENAME=N'/var/opt/mssql/data/{db}_{fg}.ndf',
    SIZE=64MB, FILEGROWTH=64MB
  ) TO FILEGROUP [{fg}];
""",
            timeout=60,
        )


def list_sql(dir_path: Path) -> list[Path]:
    if not dir_path.is_dir():
        return []
    return sorted(dir_path.rglob("*.sql"))


def list_sql_ssdt(src: Path, kind: str) -> list[Path]:
    """SSDT-style tree: **/Tables, **/Functions, **/Stored Procedures, **/Views."""
    out: list[Path] = []
    if not src.is_dir():
        return out
    for p in src.rglob("*.sql"):
        parts = {x.lower() for x in p.parts}
        if kind == "tables" and "tables" in parts:
            out.append(p)
        elif kind == "functions" and "functions" in parts:
            out.append(p)
        elif kind == "procedures" and (
            "stored procedures" in str(p.parent).lower()
            or p.parent.name.lower() in ("stored procedures", "procedures")
        ):
            out.append(p)
        elif kind == "views" and "views" in parts:
            out.append(p)
        elif kind == "security" and "security" in parts:
            out.append(p)
    return sorted(out)


def multipass(
    db: str,
    files: list[Path],
    label: str,
    max_rounds: int,
    log,
    stop_when_no_progress: bool = True,
) -> tuple[int, int, list[str]]:
    pending = list(files)
    ok_n = 0
    last_fail_msgs: dict[str, str] = {}
    for rnd in range(1, max_rounds + 1):
        if not pending:
            break
        still = []
        progressed = 0
        for f in pending:
            ok, out = run_file(db, f)
            if ok:
                ok_n += 1
                progressed += 1
            else:
                still.append(f)
                # keep short error
                line = out.strip().splitlines()
                err = line[-1] if line else out[:200]
                last_fail_msgs[str(f)] = err[:300]
        log.write(
            f"[{label}] round {rnd}: ok_total={ok_n} remaining={len(still)} progressed={progressed}\n"
        )
        log.flush()
        print(
            f"[{label}] round {rnd}: ok_total={ok_n} remaining={len(still)} progressed={progressed}",
            flush=True,
        )
        pending = still
        if stop_when_no_progress and progressed == 0:
            break
    fails = [f"{p} :: {last_fail_msgs.get(str(p), '')}" for p in pending]
    return ok_n, len(pending), fails


def ensure_schemas(db: str, schema_files: list[Path], log) -> None:
    # always create common schemas even if files fail
    for s in (
        "spa",
        "spq",
        "test",
        "audit",
        "apiSet",
        "qaTest",
        "scvvip",
        "scvit",
        "vipRpt",
        "CRMspa",
        "fns",
    ):
        run_sql_text(
            db,
            f"IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name=N'{s}') "
            f"EXEC('CREATE SCHEMA [{s}]');",
        )
    multipass(db, schema_files, f"{db}/schemas", 3, log)


def deploy_db(
    src: Path, db: str, log, max_sp_rounds: int, layout: str = "redgate"
) -> dict:
    print(f"\n===== deploy {db} from {src} (layout={layout}) =====", flush=True)
    log.write(f"\n===== {db} layout={layout} =====\n")
    t0 = time.time()
    stats = {}

    ensure_filegroups(db)
    if layout == "redgate":
        schema_files = list_sql(src / "Security" / "Schemas")
        types = list_sql(src / "Types")
        funcs = list_sql(src / "Functions")
        tables = list_sql(src / "Tables")
        views = list_sql(src / "Views")
        sps = list_sql(src / "Stored Procedures")
    else:
        # SSDT / sqlproj tree
        schema_files = list_sql_ssdt(src, "security")
        types = []
        funcs = list_sql_ssdt(src, "functions")
        tables = list_sql_ssdt(src, "tables")
        views = list_sql_ssdt(src, "views")
        sps = list_sql_ssdt(src, "procedures")

    ensure_schemas(db, schema_files, log)

    o, f, fails = multipass(db, types, f"{db}/types", 5, log)
    stats["types"] = (o, f)

    o, f, fails = multipass(db, funcs, f"{db}/functions", 15, log)
    stats["functions"] = (o, f)
    if fails:
        log.write(f"function fails sample ({len(fails)}):\n")
        for x in fails[:30]:
            log.write(x + "\n")

    o, f, fails = multipass(db, tables, f"{db}/tables", 25, log)
    stats["tables"] = (o, f)
    if fails:
        log.write(f"table fails sample ({len(fails)}):\n")
        for x in fails[:40]:
            log.write(x + "\n")

    o, f, fails = multipass(db, views, f"{db}/views", 15, log)
    stats["views"] = (o, f)

    def prio(p: Path) -> tuple[int, str]:
        n = p.name.lower()
        if "processlogin" in n:
            return (0, n)
        if "getlogininfo" in n:
            return (1, n)
        if "getrolefunction" in n:
            return (2, n)
        if n.startswith("spa.") or n.startswith("spq."):
            return (3, n)
        return (4, n)

    sps = sorted(sps, key=prio)
    o, f, fails = multipass(db, sps, f"{db}/procedures", max_sp_rounds, log)
    stats["procedures"] = (o, f)
    if fails:
        fail_path = Path(log.name).with_suffix(f".{db}.sp_fail.txt")
        fail_path.write_text("\n".join(fails[:500]), encoding="utf-8")
        log.write(f"procedure fails written: {fail_path} count={len(fails)}\n")

    ok, out = run_sql_text(
        db,
        """
SELECT
  (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0) AS table_cnt,
  (SELECT COUNT(*) FROM sys.procedures WHERE is_ms_shipped=0) AS proc_cnt,
  (SELECT COUNT(*) FROM sys.views WHERE is_ms_shipped=0) AS view_cnt;
""",
    )
    log.write(out + "\n")
    print(out, flush=True)
    stats["elapsed_sec"] = round(time.time() - t0, 1)
    stats["count_query"] = out
    return stats


# catalog name → (source path relative or absolute, layout)
TARGETS = {
    "main": ("RollsmaryDB", "RollsMary", "redgate"),
    "sunerp": ("SunERPDB", "SUNERP", "redgate"),
    "crm": ("CrmDB", "CRM", "redgate"),
    "operate": ("RollsMary_OperateDB", "RollsMary_Operate", "redgate"),
    "archive": ("RollsMary_Rollsmary_ArchiveDB", "RollsMary_Archive", "redgate"),
    "acct": (
        "/root/rollsmary-wpf/RollsMary/RollexAcct.Db",
        "RollexAcct",
        "ssdt",
    ),
}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--root",
        default="/root/rollsmary-wpf/DB-Source Control",
        help="DB-Source Control root",
    )
    ap.add_argument("--log", default="/tmp/rollsmary-struct-deploy.log")
    ap.add_argument("--sp-rounds", type=int, default=8)
    ap.add_argument(
        "--only",
        default="rest",
        help="comma list: all,main,sunerp,crm,operate,archive,acct,rest "
        "(rest=crm+operate+archive+acct)",
    )
    args = ap.parse_args()
    root = Path(args.root)
    log = open(args.log, "a", encoding="utf-8")
    log.write(f"\n==== start {time.strftime('%Y-%m-%d %H:%M:%S')} ====\n")

    only = [x.strip().lower() for x in args.only.split(",") if x.strip()]
    if "all" in only:
        keys = list(TARGETS.keys())
    elif "rest" in only:
        keys = ["crm", "operate", "archive", "acct"]
    else:
        keys = only

    results = {}
    for key in keys:
        if key not in TARGETS:
            print(f"unknown target {key}", flush=True)
            continue
        rel, dbname, layout = TARGETS[key]
        src = Path(rel) if str(rel).startswith("/") else root / rel
        if not src.is_dir():
            print(f"skip missing source {src}", flush=True)
            continue
        results[dbname] = deploy_db(
            src, dbname, log, args.sp_rounds, layout=layout
        )

    log.write(str(results) + "\n")
    log.close()
    print("DONE", results, flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
