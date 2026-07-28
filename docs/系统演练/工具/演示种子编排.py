#!/usr/bin/env python3
"""
按固定顺序执行 docs/系统演练/模拟 下的演示种子 SQL（非生产）。

顺序：
  0) （可选）部署登录闭包
  1) 场馆全量种子
  2) 登录脊柱种子
  3) 码房班次最小种子
  4) 币种最小种子
  5) Sync库与登录探测

然后 COUNT + ProcessLogin 校验，写清单/部署日志。

用法:
  python3 docs/系统演练/工具/演示种子编排.py
  python3 docs/系统演练/工具/演示种子编排.py --with-closure-deploy
  python3 docs/系统演练/工具/演示种子编排.py --skip-login-probe
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

from sqlcmd_env import repo_root, sqlcmd_base

ROOT = repo_root()
SIM = ROOT / "docs" / "系统演练" / "模拟"
LOG_DIR = ROOT / "docs" / "系统演练" / "清单" / "部署日志"

SQLCMD = sqlcmd_base()

SEED_CHAIN = [
    ("场馆全量", SIM / "场馆全量种子.sql"),
    ("登录脊柱", SIM / "登录脊柱种子.sql"),
    ("码房班次", SIM / "码房班次最小种子.sql"),
    ("币种", SIM / "币种最小种子.sql"),
    ("mAgent户口", SIM / "mAgent最小种子.sql"),  # 0062 · spzCreateSysRec 形态
    ("eRoll一笔", SIM / "eRoll一笔最小种子.sql"),  # 0063 · 转码三件套 + GetRollEnq
    ("eIOU一笔", SIM / "eIOU一笔最小种子.sql"),  # 0064 · MARKERLST GetIOUTran_ByCage
    ("eChip码房", SIM / "eChip码房一笔最小种子.sql"),  # 0065 · GetChipTran I + Hold
    ("eChipB与一条龙", SIM / "eChipB与RollingCentre一笔最小种子.sql"),  # 0066
    ("eCredit与Freeze", SIM / "eCredit与Freeze一笔最小种子.sql"),  # 0067
    ("业务扩量", SIM / "业务扩量演示种子.sql"),  # 0068 · 多户多单
    ("Sync登录探测", SIM / "Sync库与登录探测.sql"),
]


def run_sql_file(path: Path, timeout: int = 600) -> tuple[bool, str]:
    raw = path.read_bytes()
    if raw.startswith(b"\xef\xbb\xbf"):
        raw = raw[3:]
    try:
        p = subprocess.run(
            SQLCMD,
            input=raw,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=timeout,
        )
        out = p.stdout.decode("utf-8", errors="replace")
        # sqlcmd may return non-zero on PRINT-only; treat Level 16+ as fail
        hard = re.findall(r"Msg\s+\d+,\s+Level\s+(1[6-9]|[2-9]\d)", out)
        # filter benign
        if hard and re.search(
            r"Violation of PRIMARY KEY|Cannot insert duplicate|already an object|already exists",
            out,
            re.I,
        ):
            # duplicate seed re-run often OK for demo
            if not re.search(r"Level\s+1[6-9].*(?:Invalid object|syntax|permission)", out, re.I | re.S):
                return True, out
        if hard:
            # if only duplicate key-ish
            if all(
                re.search(r"duplicate|PRIMARY KEY|UNIQUE KEY|already", out, re.I)
                for _ in hard
            ) and not re.search(r"Invalid object name|Incorrect syntax", out, re.I):
                return True, out
            return False, out
        return True, out
    except subprocess.TimeoutExpired:
        return False, "TIMEOUT"
    except Exception as e:
        return False, str(e)


def counts() -> dict:
    q = """
SET NOCOUNT ON;
SELECT 'mCompany' t, COUNT(*) n FROM mCompany UNION ALL
SELECT 'mCage', COUNT(*) FROM mCage UNION ALL
SELECT 'mUsr', COUNT(*) FROM mUsr UNION ALL
SELECT 'mRole', COUNT(*) FROM mRole UNION ALL
SELECT 'mChip', COUNT(*) FROM mChip UNION ALL
SELECT 'mSettlePeriod', COUNT(*) FROM mSettlePeriod UNION ALL
SELECT 'eCompShift', COUNT(*) FROM eCompShift UNION ALL
SELECT 'mCurrency', COUNT(*) FROM mCurrency UNION ALL
SELECT 'mAgent', COUNT(*) FROM mAgent UNION ALL
SELECT 'eSMS', COUNT(*) FROM eSMS;
"""
    p = subprocess.run(
        SQLCMD + ["-W", "-h", "-1", "-Q", q],
        capture_output=True, text=True, timeout=60,
    )
    out = {}
    for line in (p.stdout or "").splitlines():
        parts = line.split()
        if len(parts) >= 2 and parts[0].startswith("m") or (len(parts) >= 2 and parts[0].startswith("e")):
            try:
                out[parts[0]] = int(parts[-1])
            except ValueError:
                pass
    return out


def process_login_ok() -> tuple[bool, str]:
    q = """
SET NOCOUNT ON;
BEGIN TRY DISABLE TRIGGER trmUsrLog ON dbo.mUsr; END TRY BEGIN CATCH END CATCH
UPDATE mUsr SET wFailCnt=0 WHERE wUsrId='admin' AND wCompNo=10;
BEGIN TRY ENABLE TRIGGER trmUsrLog ON dbo.mUsr; END TRY BEGIN CATCH END CATCH
DECLARE @err int, @msg nvarchar(200);
EXEC spa.ProcessLogin
  @pUser='admin', @pPassword='jr1IR3PSSWebnxjrgDbzd20wO3Q=',
  @pCompNo=10, @pDomain='', @pErrCode=@err OUTPUT, @pMsg=@msg OUTPUT;
SELECT @err AS err, ISNULL(@msg,N'') AS msg;
"""
    p = subprocess.run(
        SQLCMD + ["-W", "-h", "-1", "-Q", q],
        capture_output=True, text=True, timeout=60,
    )
    out = (p.stdout or "").strip()
    ok = bool(re.search(r"\b0\b", out) and re.search(r"OK", out, re.I))
    return ok, out.replace("\n", " | ")[:240]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--with-closure-deploy", action="store_true")
    ap.add_argument("--skip-login-probe", action="store_true",
                    help="skip Sync库与登录探测.sql (last step)")
    args = ap.parse_args()

    LOG_DIR.mkdir(parents=True, exist_ok=True)
    ts = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    log_path = LOG_DIR / f"演示种子编排-{ts}.log"
    result: dict = {"steps": [], "ts": ts}

    if args.with_closure_deploy:
        dep = subprocess.run(
            [sys.executable, str(ROOT / "docs/系统演练/工具/部署登录闭包.py"), "--rounds", "4"],
            capture_output=True, text=True, timeout=600,
        )
        result["closure_deploy_exit"] = dep.returncode
        result["steps"].append({"name": "closure_deploy", "ok": dep.returncode == 0})

    chain = list(SEED_CHAIN)
    if args.skip_login_probe:
        chain = [c for c in chain if c[0] != "Sync登录探测"]

    with log_path.open("w", encoding="utf-8") as lf:
        lf.write(f"# demo seed chain {ts}\n")
        for name, path in chain:
            if not path.is_file():
                lf.write(f"MISSING\t{name}\t{path}\n")
                result["steps"].append({"name": name, "ok": False, "error": "missing"})
                continue
            ok, out = run_sql_file(path)
            lf.write(f"\n## {name} ok={ok} file={path.name}\n")
            lf.write(out[-4000:] if len(out) > 4000 else out)
            lf.write("\n")
            result["steps"].append({"name": name, "ok": ok, "file": str(path.relative_to(ROOT))})

    result["counts"] = counts()
    login_ok, login_detail = process_login_ok()
    result["process_login_ok"] = login_ok
    result["process_login_detail"] = login_detail
    result["log"] = str(log_path.relative_to(ROOT))

    # success criteria for demo spine
    c = result["counts"]
    spine_ok = (
        c.get("mCompany", 0) >= 40
        and c.get("mUsr", 0) >= 3
        and c.get("mChip", 0) >= 50
        and login_ok
    )
    result["demo_spine_ok"] = spine_ok

    sum_path = LOG_DIR / f"演示种子编排-{ts}.json"
    sum_path.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0 if spine_ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
