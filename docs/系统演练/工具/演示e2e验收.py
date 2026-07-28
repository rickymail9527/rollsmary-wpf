#!/usr/bin/env python3
"""Full demo e2e: apply seed chain + probe list SPs. Writes log/counts to --out-dir."""
from __future__ import annotations

import argparse
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

from sqlcmd_env import repo_root, sqlcmd_base

ROOT = repo_root()
SIM = ROOT / "docs" / "系统演练" / "模拟"
# -I: QUOTED_IDENTIFIER ON (mAgent / demo seeds)
SQLCMD = sqlcmd_base() + ["-I"]

SEED_CHAIN = [
    ("场馆全量", SIM / "场馆全量种子.sql"),
    ("登录脊柱", SIM / "登录脊柱种子.sql"),
    ("码房班次", SIM / "码房班次最小种子.sql"),
    ("币种", SIM / "币种最小种子.sql"),
    ("mAgent户口", SIM / "mAgent最小种子.sql"),
    ("eRoll一笔", SIM / "eRoll一笔最小种子.sql"),
    ("eIOU一笔", SIM / "eIOU一笔最小种子.sql"),
    ("eChip码房", SIM / "eChip码房一笔最小种子.sql"),
    ("eChipB与一条龙", SIM / "eChipB与RollingCentre一笔最小种子.sql"),
    ("eCredit与Freeze", SIM / "eCredit与Freeze一笔最小种子.sql"),
    ("业务扩量", SIM / "业务扩量演示种子.sql"),
]


def run_sql(sql: str, timeout: int = 180) -> tuple[int, str]:
    p = subprocess.run(
        SQLCMD + ["-W", "-Q", sql],
        input=b"",
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        timeout=timeout,
    )
    return p.returncode, p.stdout.decode("utf-8", errors="replace")


def run_sql_file(path: Path, timeout: int = 600) -> tuple[bool, str]:
    raw = path.read_bytes()
    if raw.startswith(b"\xef\xbb\xbf"):
        raw = raw[3:]
    p = subprocess.run(
        SQLCMD,
        input=raw,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        timeout=timeout,
    )
    out = p.stdout.decode("utf-8", errors="replace")
    hard = re.findall(r"Msg\s+\d+,\s+Level\s+(1[6-9]|[2-9]\d)", out)
    if hard and not re.search(r"duplicate|PRIMARY KEY|already exists|already an object", out, re.I):
        if re.search(r"Invalid object|Incorrect syntax|permission|truncated", out, re.I):
            return False, out
    return True, out


PROBES = {
    "ProcessLogin": """
SET NOCOUNT ON;
BEGIN TRY DISABLE TRIGGER trmUsrLog ON dbo.mUsr; END TRY BEGIN CATCH END CATCH;
UPDATE mUsr SET wFailCnt=0 WHERE wUsrId='admin' AND wCompNo=10;
BEGIN TRY ENABLE TRIGGER trmUsrLog ON dbo.mUsr; END TRY BEGIN CATCH END CATCH;
DECLARE @err int, @msg nvarchar(200);
EXEC spa.ProcessLogin @pUser='admin', @pPassword='jr1IR3PSSWebnxjrgDbzd20wO3Q=',
  @pCompNo=10, @pDomain='', @pErrCode=@err OUTPUT, @pMsg=@msg OUTPUT;
SELECT err=@err, msg=ISNULL(@msg,N'');
""",
    "GetAgentList": """
SET NOCOUNT ON;
EXEC spq.GetAgentList '','0','0','','','','','','0','','',NULL,NULL,NULL,NULL,0,'','','DEFAULT',1,5;
""",
    "GetRollEnq": """
SET NOCOUNT ON;
EXEC spq.GetRollEnq '','10','1000000001',NULL,NULL,'',0,'','HKD','mac01','','','','','','N','N','','N','N','N';
""",
    "GetIOUTran_ByCage": """
SET NOCOUNT ON;
DECLARE @m varchar(100);
EXEC spq.GetIOUTran_ByCage '','O',NULL,'','2026-07-01','2026-12-31',10,'','','mac01','','','','',1,20,@m OUTPUT;
SELECT msg=@m;
""",
    # @pIsSysTran default N only shows Guid containing STC/CTC; seeds use STC
    "GetChipTran_I": """
SET NOCOUNT ON;
EXEC spq.GetChipTran '1000099001','','','','mac01',10,'1000000001','HKD','2026-07-01','2026-12-31','I','','O','','Y','Y','N','A',1,20,'N';
""",
    "GetChipTran_B": """
SET NOCOUNT ON;
EXEC spq.GetChipTran '1000099001','','','','mac01',10,'1000000001','HKD','2026-07-01','2026-12-31','B','','O','','Y','Y','N','A',1,20,'N';
""",
    "GetCapitalTran_Hold": """
SET NOCOUNT ON;
EXEC spq.GetCapitalTran_ByAgent_Hold '1000099001','mac01','HKD';
""",
    "GetCapitalTran_Freeze": """
SET NOCOUNT ON;
EXEC spq.GetCapitalTran_ByAgent_Freeze '1000099001','HKD';
""",
    "GetRollingCenterLst": """
SET NOCOUNT ON;
IF OBJECT_ID('spq.GetRollingCenterLst') IS NULL
BEGIN SELECT 'MISSING_SP' AS err; RETURN; END
EXEC spq.GetRollingCenterLst NULL,'',10,'2026-07-01','2026-12-31','','','N',20,1,'','',NULL,'',NULL;
""",
    "GetRollingCenterDetailsLst": """
SET NOCOUNT ON;
DECLARE @xml xml = N'<DataSet><Record wGuid="DEMO-RC-BATCH-0066" /></DataSet>';
EXEC spq.GetRollingCenterDetailsLst @pBatchGuidXML=@xml;
""",
    "eCredit_count": """
SET NOCOUNT ON;
SELECT n=COUNT(*) FROM eCreditTran WHERE wAgentCodeIn='1000099001' AND wStatus='O' AND wCreditAmt>0;
""",
}

COUNTS_SQL = """
SET NOCOUNT ON;
SELECT t, n FROM (
  SELECT 'mAgent' t, COUNT(*) n FROM mAgent
  UNION ALL SELECT 'eRollTran', COUNT(*) FROM eRollTran
  UNION ALL SELECT 'eRollTranDtl', COUNT(*) FROM eRollTranDtl
  UNION ALL SELECT 'eRollTranDtlRatio', COUNT(*) FROM eRollTranDtlRatio
  UNION ALL SELECT 'eIOUTran', COUNT(*) FROM eIOUTran
  UNION ALL SELECT 'eChip_I', COUNT(*) FROM eChipTran WHERE wType='I'
  UNION ALL SELECT 'eChip_B', COUNT(*) FROM eChipTran WHERE wType='B'
  UNION ALL SELECT 'eCap_Hold', COUNT(*) FROM eCapitalTran WHERE wType='H' AND wTranType='CS' AND wStatus='O'
  UNION ALL SELECT 'eCap_Freeze', COUNT(*) FROM eCapitalTran WHERE wType='F' AND wTranType='CS' AND wStatus='O'
  UNION ALL SELECT 'eRollingCentre', COUNT(*) FROM eRollingCentre
  UNION ALL SELECT 'eRollingCentreDtl', COUNT(*) FROM eRollingCentreDtl
  UNION ALL SELECT 'eCreditTran_O', COUNT(*) FROM eCreditTran WHERE wStatus='O'
  UNION ALL SELECT 'mCompany', COUNT(*) FROM mCompany
  UNION ALL SELECT 'mUsr', COUNT(*) FROM mUsr
) x ORDER BY t;
"""


# Per-probe required substrings proving a DATA row (not header-only)
PROBE_MARKERS: dict[str, tuple[str, ...]] = {
    "ProcessLogin": (),  # special-cased
    "GetAgentList": ("1000099001", "DEMO001", "演示代理"),
    "GetRollEnq": ("1000099001", "DEMO001", "D20260727"),
    "GetIOUTran_ByCage": ("DIOU", "6000000001", "1000099001"),
    "GetChipTran_I": ("DCHIP20260727", "7000000001", "DEMO-CHIP-STC"),
    "GetChipTran_B": ("DCHIPB20260727", "7000000011", "DEMO-CHIPB-STC"),
    "GetCapitalTran_Hold": ("DHOLD", "30000", "1000099001"),
    "GetCapitalTran_Freeze": ("DFRZ", "DIOU", "1000099001"),
    "GetRollingCenterLst": ("DEMO-RC-BATCH", "DRC20260727", "1000099001"),
    "GetRollingCenterDetailsLst": ("D20260727001", "DEMO-RC-BATCH", "100000"),
    "eCredit_count": (),  # special-cased
}


def probe_ok(name: str, out: str) -> bool:
    if re.search(r"Msg\s+\d+,\s+Level\s+(1[6-9]|[2-9]\d)", out) and "duplicate" not in out.lower():
        if re.search(r"Invalid object|Could not find stored procedure|Incorrect syntax", out, re.I):
            return False
    if name == "ProcessLogin":
        return bool(re.search(r"\b0\b", out) and re.search(r"OK", out, re.I))
    if name == "GetIOUTran_ByCage":
        # need OK msg AND a demo ref/row in result set
        if "OK" not in out:
            return False
        return any(m in out for m in PROBE_MARKERS["GetIOUTran_ByCage"])
    if name == "eCredit_count":
        # require a count line with positive integer (not just headers)
        for line in out.splitlines():
            parts = line.strip().split()
            if len(parts) == 1 and parts[0].isdigit() and int(parts[0]) >= 1:
                return True
            if len(parts) >= 2 and parts[-1].isdigit() and int(parts[-1]) >= 1 and "n" not in parts[0].lower():
                # e.g. "n 1" or bare
                try:
                    if int(parts[-1]) >= 1 and re.match(r"^\d+$", parts[-1]):
                        # skip header lines like "----"
                        if parts[0].lower() in ("n",) or parts[0].isdigit():
                            return int(parts[-1]) >= 1
                except ValueError:
                    pass
        return bool(re.search(r"(?m)^\s*([1-9]\d*)\s*$", out))
    if name.startswith("Get"):
        markers = PROBE_MARKERS.get(name, ())
        if not markers:
            return False
        # MUST match at least one demo marker — pure headers (-----) do NOT pass
        return any(m in out for m in markers)
    return False


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out-dir", required=True)
    ap.add_argument("--skip-seeds", action="store_true")
    args = ap.parse_args()
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    log = out_dir / "demo-e2e.log"
    counts_path = out_dir / "demo-counts.txt"
    summary_path = out_dir / "demo-e2e-summary.txt"

    lines: list[str] = []
    lines.append(f"# demo e2e {datetime.now(timezone.utc).isoformat()}\n")

    # ensure list SP deployed
    sp = ROOT / "DB-Source Control/RollsmaryDB/Stored Procedures/spq.GetRollingCenterLst.sql"
    if sp.is_file():
        ok, out = run_sql_file(sp)
        lines.append(f"## deploy GetRollingCenterLst ok={ok}\n{out[-1500:]}\n")

    if not args.skip_seeds:
        for name, path in SEED_CHAIN:
            ok, out = run_sql_file(path)
            lines.append(f"## seed {name} ok={ok}\n")
            lines.append(out[-2500:] if len(out) > 2500 else out)
            lines.append("\n")
            if not ok:
                lines.append(f"SEED_FAIL {name}\n")

    probe_results: dict[str, bool] = {}
    for name, sql in PROBES.items():
        code, out = run_sql(sql)
        ok = code == 0 and probe_ok(name, out)
        probe_results[name] = ok
        lines.append(f"## probe {name} ok={ok} rc={code}\n")
        lines.append(out[-3000:] if len(out) > 3000 else out)
        lines.append("\n")

    code, cout = run_sql(COUNTS_SQL)
    counts_path.write_text(cout, encoding="utf-8")
    lines.append("## counts\n" + cout + "\n")

    log.write_text("".join(lines), encoding="utf-8")

    failed = [k for k, v in probe_results.items() if not v]
    summary = [
        f"ts={datetime.now(timezone.utc).isoformat()}",
        f"probes_ok={sum(probe_results.values())}/{len(probe_results)}",
        f"failed={failed}",
        f"log={log}",
        f"counts={counts_path}",
    ]
    for k, v in probe_results.items():
        summary.append(f"  {k}: {'PASS' if v else 'FAIL'}")
    summary_path.write_text("\n".join(summary) + "\n", encoding="utf-8")
    print("\n".join(summary))
    return 0 if not failed else 1


if __name__ == "__main__":
    # fix shebang typo was /usr/out — invoke via python3
    raise SystemExit(main())
