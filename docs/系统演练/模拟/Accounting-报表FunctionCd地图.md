# Accounting · 报表 FunctionCd 地图（纯静态 · 拆片）

> 程序集：`RollsMary.Accounting`（总账/凭证 UI）· `RollsMary.Report`（报表壳）  
> 承接：`Marker_DICJ与报表模板对照` · `Master-权限维护`（REPORT 授权）· Settlement 出粮（业务报表旁路）  
> 环境：干净库 **无凭证/无科目/无 mParam 报表行** → 列表空或报表树空 = **E1 / AR***，不是壳坏了。  
> **本册不做 257 份 ExRpt 全表**；给发现法 + Accounting 全 FunctionCd + 报表目录骨架。

---

## 0. 总览：两套入口

```text
① 会计业务（Accounting 模块）
   CHARTOFACC / VOULST / INCOMELST / EXPLST / …
   → 直接 VM → spq.Get* / spa.Set* / spa.Gl*CUD
   → GL 科目·凭证·收入·杂项·汇率…

② 通用报表壳（Report 模块）
   菜单 REPORTSUMMARY（或菜单直接点某 *RPT）
   → ReportSummaryViewModel
   → GetReportList / GetReportGrpList（mFunction ActionType=REPORT/REPORTGRP）
   → GetParamList(mParam) 动态参数
   → WCF GenAccessToken → ActiveReport PDF / ExcelExport
   → Data/Infos/Report/**/ExRpt* · AtRpt* · spq.GetRpt*
```

| 入口 | FunctionCd | 权限 ActionType | 空 = |
|------|------------|-----------------|------|
| 会计列表/详情 | VOULST 等 | **MENU** (+ VIEW/UPDATE…) | E1 业务表空 |
| 报表中心 | **REPORTSUMMARY** | MENU | 壳在、树可能空 |
| 单份报表 | **\*RPT** / R\* | **REPORT**（+ PRINT/EXPORT） | 无授权或不在树 |
| 报表分组 | **\*_SYSRPT** | **REPORTGRP** | 分组头消失 |

---

## 1. Accounting 模块 · FunctionCd 全表（本仓 VM）

### 1.1 总账核心

| FunctionCd | 版面 | 主 SP（DataContext） | 事实感 |
|------------|------|----------------------|--------|
| **CHARTOFACC** | 科目表树 | **spq.GetGlCoaLst** · **spa.GlCoaCUD** | GL COA（科目） |
| **CHARTOFACCDTL** | 科目弹窗 | 同上 | 同上 |
| **VOULST** | 凭证列表 | **spq.GetVouList** | GL 凭证头 |
| **VOUDTL** | 凭证详情 | **spq.GetVouDtl** / GetGlVou\* · **spa.GlVouCUD** | 凭证头+分录 |
| **VOUDTLLST** / **VOUDTLLSTENQUIRY** | 分录列表/查询 | **spq.GetVouDtlList** | 分录 |
| **ACTIONVOUDTL** | 凭证动作弹窗 | 复核等 | **spa.SetVoucherReviewStatus** |
| **BALANCESHEET** | 资产负债表 | 报表/汇总 SP 族 | 依赖科目+凭证 |
| **PROFITANDLOSS** | 损益 | 同上 | 同上 |
| **PROFITANDLOSSSTANDARD** | 标准损益 | 同上 / ExRpt*Standard | 同上 |

```text
VOULST 链
  SearchPanel：YearMth / VouId / VouNo / LocationGrp
  → GetVouList
  → 新增/编辑 → VOUDTL → GlVouCUD
  干净库 0 凭证 → 「无记录」= E1
```

```text
CHARTOFACC 链
  GetGlCoaLst（常一次拉全量建树 Level 0..n）
  → 选科目 → GlCoaCUD
  科目码校验：AcctCode / Parent / AcctGrp ∈ 1–8
  干净库 0 科目 → 树空；报表 BS/PL 无意义
```

### 1.2 收入 / 支出 / 杂项 / 薪资

| FunctionCd | 主 SP 族 | 表感（源控可见） |
|------------|----------|------------------|
| **INCOMELST** / **INCOMEDTL** | GetAccountingIncome\* · SetAccountingIncome | **eAccountingIncome** · mAccountingIncomeItem |
| **INCOMEDIVIDENDLST** / **DTL** | 分红 Get/Set 族 | 分红收入 |
| **EXPLST** / **EXPDTL** | 费用 Get/Set（与 Expense 报表共用概念） | 费用事实 |
| **MISCLST** / **MISCDTL** | GetAccountingMisc\* · SetAccountingMisc | **eAccountingMisc** · mAccountingMiscItem |
| **COMPSALARYLST** / **DTL** | 公司薪资设定 | 薪资设定 |
| **COMPEXPSHARELST** / **DTL** | GetCompExpShare\* · SetCompExpShare | 费用分摊 |
| **SUNERP_AGENTDIVIDEND** | Cef 壳 | SUNERP 代理分红 |

### 1.3 汇率 / 组织 / 奖金 / 支援公司

| FunctionCd | 主 SP | 说明 |
|------------|-------|------|
| **FXRATELST** / **FXRATEDTL** | GetFxRateList · SetFxRate · GetFxMasterLst | 会计汇率（≠ Master 业务汇率页） |
| **ACCOUNTING_DEPARTMENTLST** / **DTL** | GetGlDeptList · SetGlDept | GL 部门 |
| **ACCOUNTINGSUPPORTCOMPLST** / **DTL** | SupportComp Get/Set | 支援公司 |
| **BONUSRATESETLST** / **DTL** | 奖金率 | 设定 |
| **BONUSACHIEVEMENTRATESETLST** / **DTL** | 达成率 | 设定 |

### 1.4 Accounting 与「出粮 Settlement」边界

| 模块 | 典型 FunctionCd | 事实 |
|------|-----------------|------|
| Settlement | SETTLETRAN\* · SETTLEITEMSET\* | eSettleTran / eSettleItemSet |
| Accounting | VOU\* · INCOME\* · CHARTOFACC | GL 凭证 / 会计收入杂项 |
| Report | \*RPT | 只读汇总；常 JOIN 业务+会计 |

不要用「出粮有数」推断「凭证应有数」。

---

## 2. 报表壳 · 统一管道

### 2.1 壳 VM

| FunctionCd | VM | 作用 |
|------------|-----|------|
| **REPORTSUMMARY** | ReportSummaryViewModel | 主站报表中心 |
| **REPORTOPERATION** | ReportOperationViewModel | 营运报表变体壳 |
| **COMPANY_REPORT** | CRMReportSummaryViewModel | CRM/公司报表壳 |

### 2.2 列表如何来（权限 = 数据）

```text
spq.GetReportList(@UsrId)
  mFunction WHERE wActionType = 'REPORT' AND wStatus = 'A'
  JOIN mRoleFunction A  (同登录菜单逻辑：LEFT + WHERE A ≈ INNER)
  → wCanPrint / wCanExport = fnRptCanPrintOrExport(FunctionCd, PRINT|EXPORT, RoleRid)
  → wCheckAgent = 是否存在 ActionType RPT_CHECK_AGENT

spq.GetReportGrpList
  mFunction WHERE wActionType = 'REPORTGRP'
  分组例：ParentCd=REPORT 且 * _SYSRPT
    ACCOUNTING_SYSRPT · OPERATE_SYSRPT · …
```

| 观察 | 含义 |
|------|------|
| REPORTSUMMARY 开得了、树全空 | **无 REPORT 授权** 或 mFunction 无 REPORT 行（E1/RF） |
| 有分组无子项 | REPORTGRP 有、子 REPORT 未授 |
| 能看不能印 | 缺 PRINT/EXPORT 动作或 fnRptCanPrintOrExport=N |
| 代理必填弹授权 | wCheckAgent=Y 且代理空 → **RPT_CHECK_AGENT** |

### 2.3 参数 · 导出

```text
选中报表 wFunctionCd = __crtFunCd
  → spq.GetParamList(FunctionCd) → mParam 行
  → UI 按 wParamType / wSource 动态控件
  → GetUrlParamters() 拼查询串
  → GenAccessToken → GetActiveReport | GetExcelExport
  → 服务端按 FunctionCd 解析 ExRpt*/AtRpt* + GetRpt* SP
```

| 表 | 作用 |
|----|------|
| **mParam** | 每报表参数定义；干净库 0 行 → 无筛选控件 |
| mFunction REPORT | 报表目录项（FunctionCd ≈ 报表码） |
| Excel 模板 | `RollsMary.Wcf/ExcelTemplate/Rpt*.xlsx`（可有 `_DICJ`） |

### 2.4 DICJ / 选项源

`GetOptions(pSource)`：先试 `pSource_DICJ` 类型，失败回退 `pSource`（与 Marker_DICJ 文档一致）。  
`SetDICJ` / `SetTelB`：对特定 \*RPT 裁参数（如 ROLLING\* 去跨公司项）。

---

## 3. 报表实现目录（发现法 · 非全表）

仓内 `RollsMary.Data/Infos/Report/` 下 **ExRpt/AtRpt 类约 250+**，按文件夹规模（约）：

| 目录 | ~类数 | 业务域 | 代表 SP / 已有文档 |
|------|------|--------|-------------------|
| AllOtherLittleFolder | 52 | 杂项 | 个案 |
| OtherReport | 34 | 其它 | — |
| **IOUReport** | 22 | 借贷 | GetRptMarker\* · **Marker_DICJ** · [IOU-Store 拆片](./IOU-Store报表-FunctionCd拆片.md) |
| StoreReport | 19 | 码房/存码 | GetRptChip\* · 同上拆片 |
| RollingReport | 15 | 转码 | GetRptRolling\* · ROLLING1RPT |
| VIPReport | 15 | VIP | — |
| ExpenseReport | 14 | 费用 | GetRpt\*Expense\* |
| **AccountingReport** | 14 | 会计报表实现 | ExRptProfitAndLoss\* · BalanceSheet · Income\* |
| MarketingReport / CRMAgentReport | 13/11 | 市务/CRM | — |
| OperateReport | 9 | 营运输赢 | GetRptOperate\* · OPERATE_SYSRPT · [Operate 拆片](./Operate报表-FunctionCd拆片.md) |
| CounterReport | 8 | 账房结存 | GetRptCounterBal\* |
| MonthEndReport | 7 | 月结 | — |
| SCMV3Report | 6 | 电投 V3 | [Telebet-SCMV3 报表拆片](./Telebet-SCMV3报表-FunctionCd拆片.md) · bFlowCd 对照 |
| TelebetReport / BPlayReport | 5/1 | 电投/B 数 | 同上拆片 |
| PokerReport | 4+1 | 扑克 | [Poker报表-FunctionCd拆片](./Poker报表-FunctionCd拆片.md) |
| … | 更小 | — | — |

### 3.1 如何查「某报表码」对应什么（有库或源码）

```text
1) FunctionCd（菜单/报表树，如 ROLLING1RPT）
2) mParam WHERE wFunctionCd = …
3) 源码：rg FunctionCd 于 Infos/Report 与 Wcf 报表工厂
4) SP：rg GetRpt* / 类内 _dc.GetRpt…
5) 模板：ExcelTemplate 下同前缀 / _DICJ
```

干净环境无 mFunction REPORT 行 → **第 1 步在库内不可见**；只能靠源码文件夹 + ViewModel 特判列表。

### 3.2 Accounting 报表实现类（AccountingReport 文件夹）

| 类（例） | 用途感 |
|----------|--------|
| ExRptProfitAndLossReport · \_Standard | 损益 |
| ExRptBalanceSheet_Standard | 资产负债 |
| ExRptIncomeReport · IncomeDividendReport | 收入/分红 |
| ExRptCompSalaryReport | 薪资 |
| ExRptShareholderProfitAndLossReport | 股东损益 |
| ExRptAccountSummary · SupportComp | 汇总/支援公司 |
| ExRptGAccountRateDiff | 账户汇率差 |

对应 UI 可走 **Accounting 专用页**（PROFITANDLOSS）或 **REPORTSUMMARY 下 ACCOUNTING_SYSRPT 子项**。

### 3.3 Report 模块「专用页」VM（非通用壳）

| VM | 用途 |
|----|------|
| MonthEndAdjustReportViewModel | 月结调整报表 |
| Operate\*WinLoss\* / Foreign\*WinLoss\* | 营运/外线输赢 |
| CustWinLossReportViewModel | 客户输赢 |
| BPlayCompWinLossReportViewModel | B 数公司输赢 |
| SalarySettlementLstViewModel | 薪资结算列表（与 Settlement 交叉） |
| InterestRateLstViewModel | 利率列表（报表侧） |

---

## 4. 端到端对照（常见症状）

| 现象 | 先判 |
|------|------|
| 报表中心空白 | GetReportList=0 → REPORT 授权 / mFunction REPORT（AR1） |
| 会计凭证列表空 | GetVouList=0 → E1 无凭证（AR2） |
| 科目树空 | GetGlCoaLst=0 → E1 无 COA（AR3） |
| 能开报表无参数控件 | mParam 0 行（AR4） |
| 打印成功 0 页/无记录 | 业务事实空或日期过滤；**不是**壳失败（AR5） |
| DICJ 借贷报表只有 HKD | 见 Marker_DICJ · 硬滤（非丢数） |
| 有 MENU 无 REPORT 动作 | 菜单有「报表」入口但子树空（F4 变体） |
| 代理空不能导 | RPT_CHECK_AGENT（设计如此） |

---

## 5. 干净环境必挂 AR1–AR10

| 码 | 条件 | 结果 |
|----|------|------|
| **AR1** | 无 mFunction REPORT + RoleFunction A | 报表树空 |
| **AR2** | 无凭证行 | VOULST 空 |
| **AR3** | 无科目 | CHARTOFACC 空；BS/PL 无意义 |
| **AR4** | mParam 无该 FunctionCd | 参数面板空 |
| **AR5** | 业务表空但报表能跑 | PDF/Excel「无记录」 |
| **AR6** | 缺 PRINT/EXPORT 授权 | 按钮灰/fn 否 |
| **AR7** | OPERATE 报表选项需 Operate 库 | OPERATE_SYSRPT 公司列表空/错库 |
| **AR8** | ACCOUNTING 与 Settlement 事实混判 | 误判模块坏 |
| **AR9** | 报表类/模板缺 _DICJ 回退 | 见 MD 文档 |
| **AR10** | WCF 报表服务/Token 失败 | 壳在、导出全挂（环境非 E1） |

```text
判决序：
  1) 登录+菜单有 REPORTSUMMARY？
  2) 报表树有项？→ 否 AR1
  3) 点进参数有控件？→ 否 AR4
  4) 导出无记录？→ 先业务 COUNT（AR5），再 SP
  5) 会计 UI 空？→ AR2/AR3，与报表树无关
```

---

## 6. VERIFY（有库 · 结构/规模）

```sql
-- 会计对象（名以库为准；无表则 structure 失败）
SELECT OBJECT_ID('spq.GetVouList'), OBJECT_ID('spq.GetGlCoaLst'),
       OBJECT_ID('spa.GlVouCUD'), OBJECT_ID('spa.GlCoaCUD'),
       OBJECT_ID('spq.GetReportList'), OBJECT_ID('spq.GetParamList');

-- 报表目录规模
SELECT 'REPORT' k, COUNT(*) n FROM mFunction WHERE wActionType='REPORT' AND wStatus='A'
UNION ALL SELECT 'REPORTGRP', COUNT(*) FROM mFunction WHERE wActionType='REPORTGRP' AND wStatus='A'
UNION ALL SELECT 'mParam', COUNT(*) FROM mParam
UNION ALL SELECT 'REPORT_rf_A', COUNT(*) FROM mRoleFunction mrf
  INNER JOIN mFunction mf ON mf.wFunctionCd=mrf.wFunctionCd AND mf.wActionType=mrf.wActionType
  WHERE mf.wActionType='REPORT' AND mrf.wStatus='A';

-- 模拟报表树（替换 @u）
-- EXEC spq.GetReportList @pUsrId=@u, @pMsg OUTPUT;
```

干净库期望：REPORT 功能行可能来自恢复包；**凭证/科目 COUNT=0 仍算结构就绪**。

---

## 7. 源码锚点

| 项 | 路径 |
|----|------|
| 会计 VM | `RollsMary.Accounting/ViewModel/*` |
| 会计 Data | `RollsMary.Data/Infos/Accounting/AccountingInfo.cs` · `DataContext/AccountingContext/` |
| 会计收入杂项 | `DataContext/AccountingDepartment.*` · eAccounting\* 表 |
| 报表壳 | `RollsMary.Report/ViewModel/ReportSummaryViewModel.cs` |
| 导出 | `RollsMary.Report/Helpers/RepPrintExport.cs` |
| 报表实现 | `RollsMary.Data/Infos/Report/**` |
| 列表/参数 SP | `spq.GetReportList` · `GetReportGrpList` · `GetParamList` |
| 模板 | `RollsMary.Wcf/ExcelTemplate/` |
| DICJ 报表 | `Marker_DICJ与报表模板对照.md` |

---

## 8. 未展开（可下轮拆片）

- ~~单域深挖：RollingReport 全 FunctionCd~~ → **[Rolling报表-FunctionCd拆片.md](./Rolling报表-FunctionCd拆片.md)**
- OperateReport + OperateDB 选项源  
- ~~GlVouCUD 借贷平衡/过账状态机~~ → **[GlVou-月结状态机地图.md](./GlVou-月结状态机地图.md)**
- ActiveReport vs Excel 工厂注册表  
- CRM.Report 全量  

---

## 9. STOP

- **报表树空 ≠ 会计坏**；**凭证空 ≠ 报表壳坏**。  
- 全量 250+ 报表码以 **GetReportList + mParam + Infos/Report 目录** 发现，不在 docs 伪造清单。  
- 干净库空数据 = **E1**；不宣称 L5。  
