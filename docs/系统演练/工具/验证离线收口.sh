#!/usr/bin/env bash
# 验证离线 L0–L3 收口包完整性（只读 docs + 仓库相对路径）
set -euo pipefail
BASE="$(cd "$(dirname "$0")/.." && pwd)"
REPO="$(cd "$BASE/../.." && pwd)"
fail=0

pass() { echo "PASS  $1"; }
failf() { echo "FAIL  $1"; fail=1; }

# 1 STATE L0-L3
if grep -q 'L0–L3 关闭\|L0-L3 关闭\|离线「跑明白」：完成\|\*\*L0 地图\*\*.*✅' "$BASE/循环日志/STATE.md" \
   && grep -q 'L4' "$BASE/循环日志/STATE.md" \
   && grep -qE '移交|⏳' "$BASE/循环日志/STATE.md"; then
  pass "STATE marks L0-L3 done and L4-L5 handoff"
else
  failf "STATE missing L0-L3 complete / L4 handoff language"
fi

# 2 completion report
if grep -q 'L0–L3 完成\|L0-L3 完成' "$BASE/演习完成报告.md" \
   && grep -q '不伪造\|未完成' "$BASE/演习完成报告.md"; then
  pass "演习完成报告 closes L0-L3 without faking L5"
else
  failf "演习完成报告 incomplete"
fi

# 3 VERIFY SQL pack
for f in 登录门禁诊断.sql 菜单与班次诊断.sql 业务列表与开关诊断.sql 恢复后检查清单.sql; do
  if [[ -f "$BASE/模拟/$f" ]]; then pass "VERIFY sql $f"; else failf "missing 模拟/$f"; fi
done

# 4 thin-item skills
for f in SearchPanel通用搜索面板.md UPDATE_ENDPOINT客户端更新.md; do
  if [[ -f "$BASE/技能/$f" ]]; then pass "thin skill $f"; else failf "missing 技能/$f"; fi
done
if [[ -x "$BASE/工具/抽取注释exec清单.sh" ]] || [[ -f "$BASE/工具/抽取注释exec清单.sh" ]]; then
  pass "exec extract tool present"
else
  failf "missing 抽取注释exec清单.sh"
fi

# 5 P0 map: every **P0-N** in 发现问题清单 appears in INDEX
INDEX="$BASE/技能/INDEX.md"
LIST="$BASE/发现问题清单.md"
while read -r id; do
  if grep -q "$id" "$INDEX"; then
    pass "P0 map $id"
  else
    failf "P0 $id not in INDEX"
  fi
done < <(grep -oE '\*\*P0-[0-9]+\*\*' "$LIST" | tr -d '*' | sort -u)

# 6 business tree must not be required-writable: spot that tools only write under docs
if grep -R --include='*.sh' -l 'docs/系统演练' "$BASE/工具" >/dev/null; then
  pass "tools target docs/系统演练"
fi

# 7 cycle 0030 Marker_DICJ deliverable (post-0029 offline drill)
DOC_0030="$BASE/模拟/Marker_DICJ与报表模板对照.md"
LOG_0030="$BASE/循环日志/0030-Marker_DICJ与报表模板.md"
if [[ -f "$DOC_0030" ]] && [[ -f "$LOG_0030" ]]; then
  pass "0030 cycle log + 模拟 doc present"
else
  failf "0030 missing cycle log or Marker_DICJ 模拟 doc"
fi
if grep -q 'MARKERLST_DICJ' "$DOC_0030" \
   && grep -q 'MARKERDTLV2_DICJ' "$DOC_0030" \
   && grep -q 'GetIOUTran_ByCage' "$DOC_0030" \
   && grep -q 'ExRptMarker' "$DOC_0030" \
   && grep -qE 'MD1|MD1–MD8' "$DOC_0030"; then
  pass "0030 doc anchors FunctionCd/SP/report/MD codes"
else
  failf "0030 doc missing required anchors"
fi
# Source-backed paths cited in 0030 must still exist in repo
for rel in \
  "RollsMary/RollsMary.Marker/ViewModel/MarkerLstViewModel_DICJ.cs" \
  "RollsMary/RollsMary.Marker/ViewModel/MarkerDtlV2_DICJViewModel.cs" \
  "RollsMary/RollsMary.Data/Infos/Report/IOUReport/ExRptMarkerReport_DICJ.cs"
do
  if [[ -f "$REPO/$rel" ]]; then
    pass "source anchor $rel"
  else
    failf "source missing $rel"
  fi
done
if grep -q '0030' "$BASE/循环日志/STATE.md" \
   && grep -qE 'L4|移交|⏳|不宣称' "$BASE/循环日志/STATE.md"; then
  pass "STATE lists 0030 and keeps L4 handoff"
else
  failf "STATE missing 0030 or L4 handoff"
fi

# 8 P1 clean-env topology + deploy playbook
for f in 干净环境拓扑一页纸.md 源控结构部署剧本.md; do
  if [[ -f "$BASE/模拟/$f" ]]; then pass "P1 sim $f"; else failf "missing 模拟/$f"; fi
done
if grep -q 'D0' "$BASE/模拟/干净环境拓扑一页纸.md" \
   && grep -q 'RollsmaryDB' "$BASE/模拟/源控结构部署剧本.md" \
   && grep -q 'OBJECT_ID' "$BASE/模拟/源控结构部署剧本.md"; then
  pass "P1 docs have D0 / source-control / OBJECT_ID anchors"
else
  failf "P1 docs missing key anchors"
fi
if [[ -d "$REPO/DB-Source Control/RollsmaryDB" ]]; then
  pass "source-control RollsmaryDB dir exists"
else
  failf "DB-Source Control/RollsmaryDB missing"
fi

# 9 P1-3 structure-ready diagnostic SQL
STRUCT_SQL="$BASE/模拟/结构就绪诊断.sql"
if [[ -f "$STRUCT_SQL" ]]; then
  pass "P1-3 结构就绪诊断.sql present"
else
  failf "missing 结构就绪诊断.sql"
fi
if grep -q 'structure_verdict' "$STRUCT_SQL" \
   && grep -q 'OBJECT_ID' "$STRUCT_SQL" \
   && grep -q 'spa.ProcessLogin' "$STRUCT_SQL" \
   && grep -q 'E1' "$STRUCT_SQL"; then
  pass "P1-3 SQL has verdict/OBJECT_ID/login spine/E1 note"
else
  failf "P1-3 SQL missing key markers"
fi

# 10 P1-4 login vs list min sets
MINSET="$BASE/模拟/登录最小集与列表最小集对照.md"
EMPTY1="$BASE/模拟/空库静态推演一页纸.md"
if [[ -f "$MINSET" ]] && [[ -f "$EMPTY1" ]]; then
  pass "P1-4 min-set + empty one-pager present"
else
  failf "P1-4 missing min-set or empty one-pager"
fi
if grep -q 'E0' "$MINSET" && grep -q 'E1' "$MINSET" && grep -q 'E4' "$MINSET" \
   && grep -q '登录最小集' "$MINSET" && grep -q '列表最小集' "$MINSET"; then
  pass "P1-4 doc has E0-E4 and both min sets"
else
  failf "P1-4 doc missing E-codes or min-set headings"
fi

# 11 P2 login path + VERIFY empty expectations
LOGIN_PATH="$BASE/模拟/干净环境-登录路径推演.md"
VERIFY_P="$BASE/模拟/L4-L5-VERIFY一页纸.md"
if [[ -f "$LOGIN_PATH" ]]; then
  pass "P2 login path doc present"
else
  failf "missing 干净环境-登录路径推演.md"
fi
if grep -q 'msgErrLoginFailed' "$LOGIN_PATH" \
   && grep -q 'ProcessLogin' "$LOGIN_PATH" \
   && grep -q 'L1' "$LOGIN_PATH" \
   && grep -q 'ConnectTimeOut' "$LOGIN_PATH"; then
  pass "P2 login path has failure copy + ProcessLogin + L1"
else
  failf "P2 login path missing key markers"
fi
if grep -q '附录 C' "$VERIFY_P" && grep -q '干净库' "$VERIFY_P"; then
  pass "VERIFY has 附录 C clean-env expectations"
else
  failf "VERIFY missing 附录 C"
fi

# 12 P3 Settlement map
SETTLE_MAP="$BASE/模拟/Settlement出粮与佣金设定地图.md"
if [[ -f "$SETTLE_MAP" ]]; then
  pass "P3 Settlement map present"
else
  failf "missing Settlement出粮与佣金设定地图.md"
fi
if grep -q 'SETTLETRANLST' "$SETTLE_MAP" \
   && grep -q 'eSettleTran' "$SETTLE_MAP" \
   && grep -q 'eSettleItemSet' "$SETTLE_MAP" \
   && grep -q 'GetSettleTran' "$SETTLE_MAP"; then
  pass "P3 Settlement map has FunctionCd/tables/SP"
else
  failf "P3 Settlement map missing anchors"
fi

# 13 P3 SCMv3 bFlowCd map
SCM_MAP="$BASE/模拟/SCMv3-bFlowCd对照.md"
if [[ -f "$SCM_MAP" ]]; then
  pass "P3 SCMv3-bFlowCd map present"
else
  failf "missing SCMv3-bFlowCd对照.md"
fi
if grep -q 'SCMv3_APlay' "$SCM_MAP" \
   && grep -q 'SCMv3_EasyBet' "$SCM_MAP" \
   && grep -q 'telebetFundInRequest' "$SCM_MAP" \
   && grep -q 'SCMv3_API_URL' "$SCM_MAP" \
   && grep -q 'fundInComplete' "$SCM_MAP"; then
  pass "P3 SCMv3-bFlowCd map has API/bFlowCd/outbound anchors"
else
  failf "P3 SCMv3-bFlowCd map missing anchors"
fi

# 14 P3 Master permission map
MASTER_MAP="$BASE/模拟/Master-权限维护地图.md"
if [[ -f "$MASTER_MAP" ]]; then
  pass "P3 Master permission map present"
else
  failf "missing Master-权限维护地图.md"
fi
if grep -q 'ROLELST' "$MASTER_MAP" \
   && grep -q 'ROLEDTL' "$MASTER_MAP" \
   && grep -q 'mRoleFunction' "$MASTER_MAP" \
   && grep -q 'SetRoleFunction_ByList' "$MASTER_MAP" \
   && grep -q 'USRLST' "$MASTER_MAP"; then
  pass "P3 Master map has ROLE/USR/SP anchors"
else
  failf "P3 Master map missing anchors"
fi

# 15 P3 Accounting / Report FunctionCd map
ACCT_MAP="$BASE/模拟/Accounting-报表FunctionCd地图.md"
if [[ -f "$ACCT_MAP" ]]; then
  pass "P3 Accounting/Report map present"
else
  failf "missing Accounting-报表FunctionCd地图.md"
fi
if grep -q 'REPORTSUMMARY' "$ACCT_MAP" \
   && grep -q 'VOULST' "$ACCT_MAP" \
   && grep -q 'CHARTOFACC' "$ACCT_MAP" \
   && grep -q 'GetReportList' "$ACCT_MAP" \
   && grep -q 'mParam' "$ACCT_MAP" \
   && grep -q 'ActionType.*REPORT\|wActionType = .REPORT' "$ACCT_MAP"; then
  pass "P3 Accounting/Report map has shell/GL/param anchors"
else
  failf "P3 Accounting/Report map missing anchors"
fi

# 16 P3 CallExeProcs SMS type table
QE_MAP="$BASE/模拟/CallExeProcs-SMS类型表.md"
if [[ -f "$QE_MAP" ]]; then
  pass "P3 CallExeProcs-SMS type table present"
else
  failf "missing CallExeProcs-SMS类型表.md"
fi
if grep -q 'SETSETTLEITEMSET' "$QE_MAP" \
   && grep -q 'CallExeProcs' "$QE_MAP" \
   && grep -q 'SCMV3_' "$QE_MAP" \
   && grep -q '_runExtFirstProcsType\|Ext1' "$QE_MAP" \
   && grep -q 'IsIncludeQueProcs' "$QE_MAP"; then
  pass "P3 CallExeProcs map has settle/SMS/ext anchors"
else
  failf "P3 CallExeProcs map missing anchors"
fi

# 17 Rolling report FunctionCd slice
ROLL_MAP="$BASE/模拟/Rolling报表-FunctionCd拆片.md"
if [[ -f "$ROLL_MAP" ]]; then
  pass "Rolling report FunctionCd slice present"
else
  failf "missing Rolling报表-FunctionCd拆片.md"
fi
if grep -q 'ROLLING1RPT' "$ROLL_MAP" \
   && grep -q 'ROLLING2RPT' "$ROLL_MAP" \
   && grep -q 'GetRptRollingSum\|GetRollingSum' "$ROLL_MAP" \
   && grep -q 'RROLLINGLISTDTLRPT' "$ROLL_MAP" \
   && grep -q 'ExcelEntrance\|ActiveReportEntrance\|工厂' "$ROLL_MAP"; then
  pass "Rolling report map has core FunctionCd/SP/factory anchors"
else
  failf "Rolling report map missing anchors"
fi

# 18 GlVou / month-end state machine
GL_MAP="$BASE/模拟/GlVou-月结状态机地图.md"
if [[ -f "$GL_MAP" ]]; then
  pass "GlVou/month-end state map present"
else
  failf "missing GlVou-月结状态机地图.md"
fi
if grep -q 'GlVouCUD' "$GL_MAP" \
   && grep -q 'SetMthEndInfo' "$GL_MAP" \
   && grep -q 'wIsReviewed\|SetVoucherReviewStatus' "$GL_MAP" \
   && grep -q 'RecordState' "$GL_MAP" \
   && grep -q 'SETMTHENDINFO\|BalUpdate' "$GL_MAP"; then
  pass "GlVou map has CUD/review/month-end anchors"
else
  failf "GlVou map missing anchors"
fi

# 19 IOU / Store report FunctionCd slice
IS_MAP="$BASE/模拟/IOU-Store报表-FunctionCd拆片.md"
if [[ -f "$IS_MAP" ]]; then
  pass "IOU/Store report FunctionCd slice present"
else
  failf "missing IOU-Store报表-FunctionCd拆片.md"
fi
if grep -q 'RMARKERRPT' "$IS_MAP" \
   && grep -q 'RCHIPTRANRPT' "$IS_MAP" \
   && grep -q 'CHIPSTORE2RPT' "$IS_MAP" \
   && grep -q 'RSPECIALMARKERRPT\|GetMarkerReport' "$IS_MAP" \
   && grep -q 'eIOU\|eChip' "$IS_MAP"; then
  pass "IOU/Store map has marker/chip/fact anchors"
else
  failf "IOU/Store map missing anchors"
fi

# 20 Operate report FunctionCd slice
OP_MAP="$BASE/模拟/Operate报表-FunctionCd拆片.md"
if [[ -f "$OP_MAP" ]]; then
  pass "Operate report FunctionCd slice present"
else
  failf "missing Operate报表-FunctionCd拆片.md"
fi
if grep -q 'ROPERATECUSTWLRPT' "$OP_MAP" \
   && grep -q 'ROPERATECOMPWLRPT' "$OP_MAP" \
   && grep -q 'OPERATE_SYSRPT\|OPDB' "$OP_MAP" \
   && grep -q 'RFOREIGNCUSTWLRPT\|RFOREIGN' "$OP_MAP" \
   && grep -q 'GetRptOperateWinLoss' "$OP_MAP"; then
  pass "Operate map has WL/OPDB/foreign anchors"
else
  failf "Operate map missing anchors"
fi

# 21 Telebet / SCMV3 report FunctionCd slice
TB_MAP="$BASE/模拟/Telebet-SCMV3报表-FunctionCd拆片.md"
if [[ -f "$TB_MAP" ]]; then
  pass "Telebet/SCMV3 report FunctionCd slice present"
else
  failf "missing Telebet-SCMV3报表-FunctionCd拆片.md"
fi
if grep -q 'RETELEBTRPT' "$TB_MAP" \
   && grep -q 'RETELEBTSCMV3RPT\|RETELEBTDAILYRPTSCMV3' "$TB_MAP" \
   && grep -q 'TELEBWALLETTRAN' "$TB_MAP" \
   && grep -q 'pTelbTranVer\|TelbTranVer' "$TB_MAP" \
   && grep -q 'GetRptEasyBet\|GetRptTelebet' "$TB_MAP"; then
  pass "Telebet/SCMV3 map has EasyBet/SCMv3/wallet anchors"
else
  failf "Telebet/SCMV3 map missing anchors"
fi

# 22 MD WinLoss / 杀数 report FunctionCd slice
MD_MAP="$BASE/模拟/MD杀数报表-FunctionCd拆片.md"
if [[ -f "$MD_MAP" ]]; then
  pass "MD WinLoss report FunctionCd slice present"
else
  failf "missing MD杀数报表-FunctionCd拆片.md"
fi
if grep -q 'RMDWINLOSSRPT' "$MD_MAP" \
   && grep -q 'RMDWINLOSSRPTV5\|ExRptMDWinLossV5' "$MD_MAP" \
   && grep -q 'GetRptMDWinLossMthDtl\|GetRptMDWinLossInfo' "$MD_MAP" \
   && grep -q 'pAgentCodeIn' "$MD_MAP" \
   && grep -q 'ReportPermission\|GetActionAuthority' "$MD_MAP"; then
  pass "MD map has V1-V5/agent/permission anchors"
else
  failf "MD map missing anchors"
fi

# 23 Poker report FunctionCd slice
PK_MAP="$BASE/模拟/Poker报表-FunctionCd拆片.md"
if [[ -f "$PK_MAP" ]]; then
  pass "Poker report FunctionCd slice present"
else
  failf "missing Poker报表-FunctionCd拆片.md"
fi
if grep -q 'POKERAGENTROLLANDWINLOSSRPT' "$PK_MAP" \
   && grep -q 'POKERMTHWINLOSSRPT' "$PK_MAP" \
   && grep -q 'POKERAGENTTOTALROLLING\|GetRptPokerAgentTotalRolling' "$PK_MAP" \
   && grep -q 'POKERCOUNTERBAL\|GetRptPokerCounterBal' "$PK_MAP" \
   && grep -q 'POKERCENTREDTL\|GetRptPokerSettleComm' "$PK_MAP"; then
  pass "Poker map has five-report/business anchors"
else
  failf "Poker map missing anchors"
fi

# 24 KPI MD report FunctionCd slice
KPI_MAP="$BASE/模拟/KPI-MD报表-FunctionCd拆片.md"
if [[ -f "$KPI_MAP" ]]; then
  pass "KPI-MD report FunctionCd slice present"
else
  failf "missing KPI-MD报表-FunctionCd拆片.md"
fi
if grep -q 'KPIMDCOMMISSIONDTLRPT' "$KPI_MAP" \
   && grep -q 'SetProcessMDKPIComm' "$KPI_MAP" \
   && grep -q 'KPIMDACHIEVEMENTDTLRPT\|GetRptMDKPIRollComm' "$KPI_MAP" \
   && grep -q 'pYearMth' "$KPI_MAP" \
   && grep -q 'KPIMDMARKERDTLRPT\|_OP' "$KPI_MAP"; then
  pass "KPI-MD map has process/period/OP anchors"
else
  failf "KPI-MD map missing anchors"
fi

# 25 BalUpdate / SetMthEndInfo branch map (offline residual close-out)
BM_MAP="$BASE/模拟/BalUpdate-SetMthEnd分支地图.md"
if [[ -f "$BM_MAP" ]]; then
  pass "BalUpdate/SetMthEnd branch map present"
else
  failf "missing BalUpdate-SetMthEnd分支地图.md"
fi
if grep -q 'BalUpdate' "$BM_MAP" \
   && grep -q 'SetMthEndInfo' "$BM_MAP" \
   && grep -q 'BalCreateProcess\|BalUpdateProcess' "$BM_MAP" \
   && grep -q 'pCreateRec\|CreateRec' "$BM_MAP" \
   && grep -q 'SETMTHENDINFO\|DailyTryRunMthEnd' "$BM_MAP"; then
  pass "BalUpdate/SetMthEnd map has sign/TryRun/queue anchors"
else
  failf "BalUpdate/SetMthEnd map missing anchors"
fi

if [[ "$fail" -ne 0 ]]; then
  echo "OVERALL FAIL"
  exit 1
fi
echo "OVERALL PASS"
exit 0
