#!/usr/bin/env python3
"""
按「最小登录闭包-部署序建议.tsv」多轮 sqlcmd 部署权威结构（只结构，不灌业务数）。

默认目标：Docker rollsmary-sql（与 docker部署结构.py 同凭据）。
额外：确保 RollsMary_Sync.dbo.eTableLog 最小表。

用法:
  python3 docs/系统演练/工具/部署登录闭包.py              # 部署+校验
  python3 docs/系统演练/工具/部署登录闭包.py --verify-only
  python3 docs/系统演练/工具/部署登录闭包.py --rounds 5
"""
from __future__ import annotations

import argparse
import csv
import re
import subprocess
import sys
from collections import defaultdict
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path("/root/rollsmary-wpf")
LIST = ROOT / "docs" / "系统演练" / "清单"
CLOSURE_TSV = LIST / "最小登录闭包-部署序建议.tsv"
LOG_DIR = LIST / "部署日志"

SQLCMD_BASE = [
    "docker", "exec", "-i", "rollsmary-sql",
    "/opt/mssql-tools18/bin/sqlcmd",
    "-S", "localhost", "-U", "sa", "-P", "RollsMary_Str0ng!", "-C", "-r", "1",
]

ALREADY_OK = re.compile(
    r"already an object|already exists|There is already|duplicate key|"
    r"Cannot create.*because it already|already an entry",
    re.I,
)
SOFT_ERR = re.compile(
    r"Cannot find the user|depends on the missing object|"
    r"The module .+ depends on|Cannot grant|Cannot deny|Cannot revoke|"
    r"does not exist or you do not have permission|"
    r"Invalid object name|Cannot find the object|"
    r"Foreign key.*references invalid|Could not create constraint",
    re.I,
)
HARD_ERR = re.compile(r"^Msg\s+\d+,\s+Level\s+(1[6-9]|[2-9]\d)", re.I | re.M)
GRANT_LINE = re.compile(r"^\s*(GRANT|DENY|REVOKE|ALTER\s+AUTHORIZATION)\b", re.I)

# catalog_key in TSV → live DB name
CATALOG_DB = {
    "RollsMary": "RollsMary",
    "SUNERP": "SUNERP",
    "CRM": "CRM",
    "RollsMary_Operate": "RollsMary_Operate",
    "RollsMary_Archive": "RollsMary_Archive",
    "RollexAcct": "RollexAcct",
}


def preprocess(sql: str) -> str:
    lines = []
    for line in sql.splitlines():
        if GRANT_LINE.search(line):
            continue
        lines.append(line)
    return "\n".join(lines)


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
        if p.returncode == 0:
            return True, out
        if ALREADY_OK.search(out):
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
    run_sql(
        "master",
        f"IF DB_ID(N'{db}') IS NULL CREATE DATABASE [{db}];",
        timeout=60,
    )
    # common filegroups used by RedGate scripts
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


def ensure_sync_etablelog() -> tuple[bool, str]:
    sql = """
IF DB_ID(N'RollsMary_Sync') IS NULL CREATE DATABASE RollsMary_Sync;
"""
    ok, out = run_sql("master", sql, timeout=60)
    if not ok:
        return False, out
    sql2 = """
IF OBJECT_ID(N'dbo.eTableLog') IS NULL
CREATE TABLE dbo.eTableLog (
  RowID bigint IDENTITY(1,1) NOT NULL,
  wCompNo int NULL,
  wCageCodeIn nvarchar(10) NULL,
  wAgentCodeIn nvarchar(18) NULL,
  wTableRowNo bigint NULL,
  wTableName nvarchar(50) NOT NULL,
  wContentOld nvarchar(max) NULL,
  wContentNew nvarchar(max) NULL,
  wOperation varchar(5) NOT NULL,
  wUpdBy bigint NULL,
  wUpdDt datetime NULL,
  CONSTRAINT PK_eTableLog PRIMARY KEY CLUSTERED (RowID)
);
"""
    return run_sql("RollsMary_Sync", sql2, timeout=60)


def load_closure() -> list[dict]:
    rows = []
    with CLOSURE_TSV.open(encoding="utf-8", errors="replace", newline="") as f:
        # strip CR from dialect
        r = csv.DictReader((line.replace("\r", "") for line in f), delimiter="\t")
        for row in r:
            rows.append({k: (v or "").strip() for k, v in row.items()})
    return rows


def verify() -> dict:
    checks = []
    pairs = [
        ("RollsMary", "spa.ProcessLogin"),
        ("RollsMary", "spq.GetLoginInfo"),
        ("RollsMary", "spq.GetRoleFunctionList"),
        ("RollsMary", "spa.WriteTableLog"),
        ("RollsMary", "dbo.mUsr"),
        ("RollsMary", "dbo.mCompany"),
        ("RollsMary", "dbo.mRoleFunction"),
        ("SUNERP", "dbo.PitShift"),
        ("SUNERP", "dbo.fnShiftCurrEndDT"),
        ("RollsMary_Sync", "dbo.eTableLog"),
    ]
    ok_n = 0
    for db, obj in pairs:
        q = f"SET NOCOUNT ON; SELECT CASE WHEN OBJECT_ID(N'{obj}') IS NULL THEN 0 ELSE 1 END;"
        ok, out = run_sql(db, q, timeout=30)
        present = ok and re.search(r"\b1\b", out) is not None
        if present:
            ok_n += 1
        checks.append({"db": db, "object": obj, "present": present})

    # ProcessLogin smoke (demo hash — non-production)
    login_ok = False
    login_msg = ""
    q = """
SET NOCOUNT ON;
BEGIN TRY
  DISABLE TRIGGER trmUsrLog ON dbo.mUsr;
END TRY BEGIN CATCH END CATCH
UPDATE mUsr SET wFailCnt=0 WHERE wUsrId='admin' AND wCompNo=10;
BEGIN TRY
  ENABLE TRIGGER trmUsrLog ON dbo.mUsr;
END TRY BEGIN CATCH END CATCH
DECLARE @err int, @msg nvarchar(200);
EXEC spa.ProcessLogin
  @pUser='admin',
  @pPassword='jr1IR3PSSWebnxjrgDbzd20wO3Q=',
  @pCompNo=10,
  @pDomain='',
  @pErrCode=@err OUTPUT,
  @pMsg=@msg OUTPUT;
SELECT @err AS err, @msg AS msg;
"""
    ok, out = run_sql("RollsMary", q, timeout=60)
    login_msg = out.strip().replace("\n", " | ")[:300]
    if ok and re.search(r"\b0\b", out) and re.search(r"OK", out, re.I):
        login_ok = True

    return {
        "object_checks": checks,
        "objects_ok": ok_n,
        "objects_total": len(pairs),
        "process_login_ok": login_ok,
        "process_login_detail": login_msg,
    }


def deploy(rounds: int, log: Path) -> dict:
    rows = load_closure()
    # group by db preserving order
    by_db: dict[str, list[tuple[str, Path]]] = defaultdict(list)
    missing_files = []
    for row in rows:
        cat = row.get("catalog", "")
        db = CATALOG_DB.get(cat, cat)
        rel = row.get("path", "")
        p = ROOT / rel
        if not p.is_file():
            missing_files.append(rel)
            continue
        label = f"{row.get('schema')}.{row.get('name')}"
        by_db[db].append((label, p))

    with log.open("w", encoding="utf-8") as lf:
        lf.write(f"# login closure deploy {datetime.now(timezone.utc).isoformat()}\n")
        lf.write(f"items={len(rows)} missing_files={len(missing_files)}\n")
        for m in missing_files:
            lf.write(f"MISSING\t{m}\n")

        for db in by_db:
            ensure_db(db)
            lf.write(f"ENSURE_DB\t{db}\n")

        ok_s, out_s = ensure_sync_etablelog()
        lf.write(f"SYNC_eTableLog\tok={ok_s}\n")

        total_ok = 0
        total_fail = 0
        remaining_global = []

        for db, files in by_db.items():
            pending = list(files)
            lf.write(f"\n## {db} n={len(pending)}\n")
            for rnd in range(1, rounds + 1):
                if not pending:
                    break
                still = []
                prog = 0
                for label, path in pending:
                    ok, out = run_file(db, path)
                    if ok:
                        total_ok += 1
                        prog += 1
                        lf.write(f"OK\tr{rnd}\t{label}\t{path.relative_to(ROOT)}\n")
                    else:
                        still.append((label, path))
                        err = out.strip().splitlines()
                        msg = (err[-1] if err else out)[:200]
                        lf.write(f"FAIL\tr{rnd}\t{label}\t{msg}\n")
                lf.write(f"ROUND\t{db}\t{rnd}\tremaining={len(still)}\tprogressed={prog}\n")
                if len(still) == len(pending):
                    pending = still
                    break
                pending = still
            remaining_global.extend([(db, lab, str(p.relative_to(ROOT))) for lab, p in pending])
            total_fail += len(pending)

        lf.write(f"\n# summary ok_events={total_ok} remaining={total_fail}\n")
        for db, lab, path in remaining_global:
            lf.write(f"REMAIN\t{db}\t{lab}\t{path}\n")

    return {
        "missing_files": missing_files,
        "ok_events": total_ok,
        "remaining": total_fail,
        "remaining_items": remaining_global[:50],
        "log": str(log.relative_to(ROOT)),
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verify-only", action="store_true")
    ap.add_argument("--rounds", type=int, default=6)
    args = ap.parse_args()

    LOG_DIR.mkdir(parents=True, exist_ok=True)
    ts = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    log = LOG_DIR / f"登录闭包部署-{ts}.log"

    result: dict = {}
    if not args.verify_only:
        if not CLOSURE_TSV.is_file():
            print("missing closure tsv; run 登录闭包与模块子图.py first", file=sys.stderr)
            return 2
        result["deploy"] = deploy(args.rounds, log)
    else:
        result["deploy"] = {"skipped": True}

    result["verify"] = verify()
    # write json summary next to log
    import json
    sum_path = LOG_DIR / f"登录闭包部署-{ts}.json"
    if args.verify_only:
        sum_path = LOG_DIR / f"登录闭包校验-{ts}.json"
    sum_path.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(result, ensure_ascii=False, indent=2))
    v = result["verify"]
    if v["objects_ok"] < v["objects_total"] or not v["process_login_ok"]:
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
