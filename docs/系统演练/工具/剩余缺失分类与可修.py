#!/usr/bin/env python3
"""
对当前「结构漂移-Docker-全量-缺失.tsv」中非 test 项：
  1) 结合最近补部署日志做阻塞分类
  2) 尝试可修复项：
       - 启用 In-Memory OLTP + 重试 mem 表/类型
       - Sync.eUserEnquiryLog 最小表（从 _Old 脚本改名）
       - 确保 schema 后严格重试全部非 test 缺失
  3) --rescan 全量漂移

输出：
  清单/结构漂移-剩余阻塞分类.tsv
  清单/部署日志/剩余可修-*
"""
from __future__ import annotations

import argparse
import csv
import json
import re
import subprocess  # noqa: F401 — used in rescan
import sys
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path("/root/rollsmary-wpf")
LIST = ROOT / "docs" / "系统演练" / "清单"
MISS = LIST / "结构漂移-Docker-全量-缺失.tsv"
OUT_CLASS = LIST / "结构漂移-剩余阻塞分类.tsv"
LOG_DIR = LIST / "部署日志"

# import helpers from sibling tool
sys.path.insert(0, str(ROOT / "docs/系统演练/工具"))
import importlib.util

spec = importlib.util.spec_from_file_location(
    "fill", ROOT / "docs/系统演练/工具/补部署缺失结构.py"
)
fill = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fill)

SQLCMD = fill.SQLCMD_BASE


def run_sql(db: str, sql: str, timeout: int = 120) -> tuple[bool, str]:
    return fill.run_sql(db, sql, timeout=timeout)


def latest_deploy_log() -> Path | None:
    logs = sorted(LOG_DIR.glob("补部署缺失-*.log"), key=lambda p: p.stat().st_mtime, reverse=True)
    return logs[0] if logs else None


def load_log_msgs(log: Path | None) -> dict[str, str]:
    if not log or not log.is_file():
        return {}
    last: dict[str, str] = {}
    for line in log.read_text(encoding="utf-8", errors="replace").splitlines():
        if line.startswith(("FAIL\t", "SOFT_NO_OBJ\t")):
            p = line.split("\t")
            if len(p) >= 4:
                last[p[2]] = p[3][:300]
    return last


def classify_msg(msg: str) -> tuple[str, str]:
    m = msg or ""
    if re.search(r"memory optimized", m, re.I):
        return "memory_optimized", m
    if "sys.servers" in m or "LSLLimo" in m:
        return "linked_server", m
    if "RollsMary_Doc" in m or re.search(r"_Doc\.", m):
        return "missing_external_db", m
    if "Invalid column name" in m:
        col = re.search(r"Invalid column name '([^']+)'", m)
        return "schema_drift_column", col.group(1) if col else "?"
    if "Invalid object name" in m:
        obj = re.search(r"Invalid object name '([^']+)'", m)
        return "missing_object", obj.group(1) if obj else "?"
    if "Ambiguous column" in m:
        return "ambiguous_column", m[:80]
    if "UNION" in m and "equal" in m.lower():
        return "union_mismatch", m[:80]
    if re.search(r"syntax", m, re.I):
        return "syntax", m[:80]
    if re.search(r"permission", m, re.I):
        return "permission", m[:80]
    if re.search(r"already an object", m, re.I):
        return "name_collision", m[:80]
    if not m:
        return "unknown_no_log", ""
    return "other", m[:100]


def enable_memory_oltp(db: str = "RollsMary") -> list[str]:
    notes = []
    # filegroup
    ok, out = run_sql(
        "master",
        f"""
IF NOT EXISTS (SELECT 1 FROM [{db}].sys.filegroups WHERE type = 'FX')
BEGIN
  ALTER DATABASE [{db}] ADD FILEGROUP [{db}_mod] CONTAINS MEMORY_OPTIMIZED_DATA;
END
""",
        timeout=60,
    )
    notes.append(f"add_fg ok={ok}")
    ok2, out2 = run_sql(
        "master",
        f"""
IF NOT EXISTS (
  SELECT 1 FROM [{db}].sys.database_files df
  JOIN [{db}].sys.filegroups fg ON df.data_space_id=fg.data_space_id
  WHERE fg.type='FX'
)
BEGIN TRY
  ALTER DATABASE [{db}] ADD FILE (
    NAME=N'{db}_mod',
    FILENAME=N'/var/opt/mssql/data/{db}_mod'
  ) TO FILEGROUP [{db}_mod];
END TRY BEGIN CATCH
  SELECT ERROR_MESSAGE() AS err;
END CATCH
""",
        timeout=60,
    )
    notes.append(f"add_file ok={ok2} {out2.strip()[:120]}")
    ok3, _ = run_sql(
        "master",
        f"ALTER DATABASE [{db}] SET MEMORY_OPTIMIZED_ELEVATE_TO_SNAPSHOT = ON;",
        timeout=60,
    )
    notes.append(f"elevate ok={ok3}")
    return notes


def ensure_sync_user_enquiry_log() -> str:
    """Create RollsMary_Sync.dbo.eUserEnquiryLog shaped like _Old if missing."""
    # check
    ok, out = run_sql(
        "RollsMary_Sync",
        "SET NOCOUNT ON; SELECT CASE WHEN OBJECT_ID(N'dbo.eUserEnquiryLog') IS NULL THEN 0 ELSE 1 END;",
    )
    if "1" in out.split():
        return "already_exists"
    old = ROOT / "DB-Source Control/RollsmaryDB/Tables/dbo.eUserEnquiryLog_Old.sql"
    if not old.is_file():
        # minimal
        sql = """
IF OBJECT_ID(N'dbo.eUserEnquiryLog') IS NULL
CREATE TABLE dbo.eUserEnquiryLog (
  RowID bigint NOT NULL IDENTITY(1,1),
  wRecordType varchar(20) NULL,
  wComputerName nvarchar(100) NULL,
  wAgentCodeIn varchar(20) NULL,
  wPage nvarchar(200) NULL,
  wPageName nvarchar(200) NULL,
  wAction nvarchar(100) NULL,
  wImgType varchar(20) NULL,
  wCompNo int NULL,
  wUserRID bigint NULL,
  wDateTime datetime2 NULL,
  wMacAddress varchar(50) NULL,
  wActionDesc nvarchar(500) NULL,
  CONSTRAINT PK_eUserEnquiryLog PRIMARY KEY CLUSTERED (RowID)
);
"""
        ok, out = run_sql("RollsMary_Sync", sql)
        return f"minimal ok={ok}"
    text = old.read_text(encoding="utf-8", errors="replace")
    text = text.replace("[eUserEnquiryLog_Old]", "[eUserEnquiryLog]")
    text = text.replace("eUserEnquiryLog_Old", "eUserEnquiryLog")
    # strip ON filegroup issues for Sync
    text = re.sub(r"\s+ON\s+\[OLTP_[^\]]+\]", "", text, flags=re.I)
    ok, out = run_sql("RollsMary_Sync", fill.preprocess(text), timeout=60)
    if not ok:
        # fallback minimal
        sql = """
IF OBJECT_ID(N'dbo.eUserEnquiryLog') IS NULL
CREATE TABLE dbo.eUserEnquiryLog (
  RowID bigint NOT NULL IDENTITY(1,1) PRIMARY KEY,
  wRecordType varchar(50) NULL,
  wComputerName nvarchar(100) NULL,
  wAgentCodeIn varchar(30) NULL,
  wPage nvarchar(200) NULL,
  wPageName nvarchar(200) NULL,
  wAction nvarchar(100) NULL,
  wImgType varchar(20) NULL,
  wCompNo int NULL,
  wUserRID bigint NULL,
  wDateTime datetime2 NULL,
  wMacAddress varchar(50) NULL,
  wActionDesc nvarchar(500) NULL
);
"""
        ok2, _ = run_sql("RollsMary_Sync", sql)
        return f"old_script ok={ok} fallback={ok2}"
    return f"from_old ok={ok}"


def load_non_test_missing() -> list[dict]:
    rows = []
    with MISS.open(encoding="utf-8", errors="replace", newline="") as f:
        r = csv.DictReader((line.replace("\r", "") for line in f), delimiter="\t")
        for row in r:
            row = {k: (v or "").strip() for k, v in row.items()}
            if row.get("schema", "").lower() == "test":
                continue
            if row.get("name", "").startswith("Sheet"):
                continue
            rows.append(row)
    return rows


def write_classification(rows: list[dict], msgs: dict[str, str]) -> dict:
    out_rows = []
    ctr = Counter()
    for row in rows:
        lab = f"{row['schema']}.{row['name']}"
        msg = msgs.get(lab, "")
        if not msg:
            for k, v in msgs.items():
                if k.endswith("." + row["name"]) or row["name"] in k:
                    msg = v
                    break
        bucket, detail = classify_msg(msg)
        ctr[bucket] += 1
        out_rows.append({
            "catalog": row.get("catalog", ""),
            "schema": row.get("schema", ""),
            "name": row.get("name", ""),
            "kind": row.get("kind", ""),
            "block_reason": bucket,
            "detail": detail,
            "path": row.get("path", ""),
            "last_error": msg[:200],
        })
    with OUT_CLASS.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(
            f,
            fieldnames=[
                "catalog", "schema", "name", "kind", "block_reason",
                "detail", "path", "last_error",
            ],
            delimiter="\t",
        )
        w.writeheader()
        w.writerows(out_rows)
    return {"n": len(out_rows), "by_reason": dict(ctr), "output": str(OUT_CLASS.relative_to(ROOT))}


def retry_rows(rows: list[dict], rounds: int, log: Path) -> dict:
    # reuse fill.deploy after filtering to these rows shaped as miss tsv
    return fill.deploy(rows, rounds, log)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--skip-fix", action="store_true")
    ap.add_argument("--rounds", type=int, default=8)
    ap.add_argument("--rescan", action="store_true")
    args = ap.parse_args()

    LOG_DIR.mkdir(parents=True, exist_ok=True)
    ts = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    msgs = load_log_msgs(latest_deploy_log())
    rows = load_non_test_missing()
    class_sum = write_classification(rows, msgs)

    result: dict = {"ts": ts, "classification": class_sum, "fixes": {}}

    if not args.skip_fix:
        result["fixes"]["memory_oltp"] = enable_memory_oltp("RollsMary")
        result["fixes"]["sync_eUserEnquiryLog"] = ensure_sync_user_enquiry_log()
        # also main db synonym/view needs table - create empty main table if missing
        ok, out = run_sql(
            "RollsMary",
            """
IF OBJECT_ID(N'dbo.eUserEnquiryLog') IS NULL
CREATE TABLE dbo.eUserEnquiryLog (
  RowID bigint NOT NULL IDENTITY(1,1) PRIMARY KEY,
  wRecordType varchar(50) NULL,
  wComputerName nvarchar(100) NULL,
  wAgentCodeIn varchar(30) NULL,
  wPage nvarchar(200) NULL,
  wPageName nvarchar(200) NULL,
  wAction nvarchar(100) NULL,
  wImgType varchar(20) NULL,
  wCompNo int NULL,
  wUserRID bigint NULL,
  wDateTime datetime2 NULL,
  wMacAddress varchar(50) NULL,
  wActionDesc nvarchar(500) NULL
);
""",
        )
        result["fixes"]["main_eUserEnquiryLog"] = f"ok={ok}"

        # retry all non-test missing with schemas ensured
        log = LOG_DIR / f"剩余可修重试-{ts}.log"
        # sort like fill
        rows_sorted = sorted(
            rows,
            key=lambda r: (
                fill.KIND_ORDER.get(r.get("kind", ""), 9),
                r.get("catalog", ""),
                r.get("name", ""),
            ),
        )
        # only those with path on disk
        rows_sorted = [r for r in rows_sorted if r.get("path") and (ROOT / r["path"]).is_file()]
        result["retry"] = retry_rows(rows_sorted, args.rounds, log)
        result["retry"]["log"] = str(log.relative_to(ROOT))

        # reclassify after using new log
        msgs2 = load_log_msgs(log)
        # merge msgs
        msgs.update(msgs2)
        result["classification_after"] = write_classification(load_non_test_missing(), msgs)

    if args.rescan:
        print("rescanning...", flush=True)
        p = subprocess.run(
            [sys.executable, str(ROOT / "docs/系统演练/工具/结构漂移扫描.py"), "--full"],
            capture_output=True,
            text=True,
            timeout=600,
        )
        result["rescan_exit"] = p.returncode
        sum_path = LIST / "结构漂移-Docker-全量.json"
        if sum_path.is_file():
            result["rescan"] = json.loads(sum_path.read_text(encoding="utf-8"))

    out_json = LOG_DIR / f"剩余可修-{ts}.json"
    out_json.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
