# Operate 营运 · 海外/赌场上下数报表 FunctionCd 拆片（纯静态）

> 承接：[`Accounting-报表FunctionCd地图.md`](./Accounting-报表FunctionCd地图.md) · [`IOU-Store报表-FunctionCd拆片.md`](./IOU-Store报表-FunctionCd拆片.md) · CallExeProcs（营运 SMS）  
> 实现：`Infos/Report/OperateReport/` · `CompWinLoss/` · Foreign 类（AllOtherLittleFolder）  
> 工厂：`ReportInfo.ExcelEntrance` region GrpReport_Operate / Foreign  
> 环境：干净库 **无营运场数据 / 无 Operate 库** → 公司下拉空或报表无记录 = **E1 / OP\***（AR7）。

---

## 0. 总览

```text
报表中心 REPORTSUMMARY
  分组 OPERATE_SYSRPT（ActionType=REPORTGRP）
  → 公司选项：OPDB_GetReportOperateCompOptLst_REPORT
     （来自 RollsMary_Operate / OPDB，不是主库 mCompany 全表）
  → 子报表 FunctionCd → Excel/PDF 工厂
  → GetRptOperate* / GetRptOperateWinLoss* / GetRptCompWinLoss*
  → 营运场输赢、交货、外部私营等事实（多在 Operate 侧）
```

| 入口 | 说明 |
|------|------|
| **OPERATE_SYSRPT** 分组 | 报表中心专载营运公司列表（见 ReportSummary） |
| 专用 VM 页 | `Report/ViewModel/Operate/*` · `Foreign/*` 亦可直开 |
| 赌场/集团上下数 | RCOMPWINLOSS*（主库转码+输赢汇总感） |
| 营运 SMS | OPSTOTALWINLOSS* 等（CallExeProcs，非本册导出） |

**本拆片：** 营运上下数 + 海外上下数 + 赌场/集团 CompWinLoss + 私营外部 + 交货月报。  
MD 杀数 RMDWINLOSS* → **[MD杀数报表-FunctionCd拆片.md](./MD杀数报表-FunctionCd拆片.md)**；B 数 RBPLAY* 仅索引。

---

## 1. 营运核心 FunctionCd（OperateReport）

| FunctionCd | 语义 | Excel | PDF (Active) | 主数据方法 | 备注 |
|------------|------|-------|--------------|------------|------|
| **ROPERATECUSTWLRPT** | 营运**客人**上下数 | ExRptOperateCustWLReport | AtRptOperateWLCustReport | **GetRptOperateWinLossCust** | 可按本金/结算币分 sheet |
| **ROPERATECOMPWLRPT** | 营运**公司/股东**上下数 | ExRptOperateCompWLReport | AtRptOperateCompWLReport | **GetRptOperateWinLossComp** / Table | 需 **OperateCompRID** |
| **ROPERATERPT** | 营运报表（场面） | ExRptOperateReport | — | **GetRptOperate**（WS_OPDB） | GameSite 名 |
| **ROPERATECAPITALTRANMRPT** | 股东个人**交货月报** | Capital…Monthly 或 **Summary** | AtRpt…Monthly | **GetRptOperateCapitalByMonthlyTable** | pIsSummary=Y→汇总类 |
| **OPERATETRANCUSTENQUIRYRPT** | 营运客人**前 N 场**分析 | ExRptOperateTranCustEnquiryReport | — | **OPDB_GetRptOperateCust_TopAnalysis** | 分析型 |

### 1.1 关键参数感

| 参数 | 作用 |
|------|------|
| **pOperateCompRID** | 营运公司（Operate 库 RID，非主站 CompNo  alone） |
| pCurrCodeType | 按本金币 / 结算币拆 sheet |
| pShowType / pIntroduceMode | 展示与介绍人模式 |
| pFDate / pTDate / pYearMth | 期间（交货月报用期） |
| pIsSummary | 交货月报汇总支 |

### 1.2 专用 ViewModel（直开页）

| VM | 路径感 |
|----|--------|
| OperateCustWinLossReportViewModel | 客上下数 |
| OperateCompWinLossReportViewModel | 公司上下数 |
| OperateShareCapitalReportViewModel | 股本/交货相关 |
| OperateGameSiteComparisonReportViewModel | 场面比较 |
| CustWinLossReportViewModel | 主站客输赢（可交叉） |

---

## 2. 海外 Foreign 上下数

| FunctionCd | 语义 | Excel 类 | 主 SP 感 | 分流 |
|------------|------|----------|----------|------|
| **RFOREIGNCUSTWLRPT** | 海外客人上下数 | ExRptForeignCustWLReport / **V2** | GetRptForeignWinLossCust(…) | **pForeignV2=Y** → V2 |
| **RFOREIGNCOMPWLRPT** | 海外公司上下数 | ExRptForeignCompWLReport / **V2** | GetRptForeignWinLossComp | 同上 |

```text
ReportSummary 对 RFOREIGN* 日期等有特判（与主站报表参数拼装不同）
模板：RptForeign*WinLossTemp.xlsx / *V2.xlsx
```

专用 VM：`ForeignCustWinLossReportViewModel` · `ForeignCompWinLossReportViewModel`。

---

## 3. 赌场 / 集团上下数（CompWinLoss）

| FunctionCd | 语义 | 类 | 主方法 | 事实感 |
|------------|------|-----|--------|--------|
| **RCOMPWINLOSSRPT** | 赌场上下数 | ExRptCompWinLoss | **GetRptCompWinLossTran** + **…_Rolling** | 日×公司×币×码种输赢 |
| **RCOMPWINLOSSROLLINGRPT** | 集团上下数（含转码） | ExRptCompWinLossRolling | **GetRptCompWinLossRollingTran** | 与转码月结汇率相关 |

ReportSummary：`RCOMPWINLOSSROLLINGRPT` 用 **MTH_END_SETTLE** 汇率类型（其它有 ACCT_WL）。

模板：`RptCompWinLoss.xlsx` · `RptCompWinLossRolling.xlsx`。

---

## 4. 私营外部 · 主站上下数（旁路索引）

| FunctionCd | 语义 | 类感 |
|------------|------|------|
| **ROPERATEEXTERNALRPT** | 私营报表 | ExRptOperateExternal |
| **ROPERATEEXTERNALV2RPT** | 私营 V2 | ExRptOperateExternalV2 |
| **RCUSTWINLOSSRPT** | 主站上下数（Enquiry 列印） | ExRptCustWinLoss · AtRptCustWinLoss |
| rLatestWinLoss | 查数易最近输赢 | ExRptLatestWinLoss |
| RRANKTWINLOSSRPT | 输赢排名 | — |
| RMDWINLOSSRPT / V2–V5 | MD 杀数 | [MD杀数报表-FunctionCd拆片](./MD杀数报表-FunctionCd拆片.md) |
| RBPLAYCUSTWLRPT · rBPlayCompWLReport | B 数上下数 | BPlayReport |
| rFBPlayCompWLReport | 海外占成 B 数 | — |

---

## 5. 多库依赖（干净环境关键）

```text
主库 RollsMary          ：报表壳、部分 CompWinLoss/主站 WL
Operate / OPDB          ：营运公司列表、GetRptOperate*、WinLoss 多数
（连接串 / WCF 代理）    ：OPDB_GetReportOperateCompOptLst_REPORT
```

| 现象 | 先判 |
|------|------|
| OPERATE_SYSRPT 下公司空 | **Operate 库未连 / OPDB 无公司行**（AR7/OP1） |
| 公司有、导出无记录 | 期间内无营运输赢事实（OP2） |
| 主站 RCUSTWINLOSS 有、ROPERATE* 无 | 事实源不同库，正常 |
| 异步 SMS 日汇总无 | Que OPSTOTAL*（见 CallExeProcs），非导出工厂 |

---

## 6. 与业务 / SMS 边界

| 模块 | 关系 |
|------|------|
| 营运台桌/结算 UI | 写 Operate 流水 → 报表可读 |
| OPSTOTALWINLOSSROLLINGBYDATESMS 等 | **队列 SMS**，不是 ROPERATE* Excel |
| 转码 ROLLING* | eRoll；集团 RCOMPWINLOSSROLLING 可叠转码维 |
| 借贷 RMARKER* | eIOU；勿与营运 WL 混 |

---

## 7. 干净环境必挂 OP1–OP10

| 码 | 条件 | 现象 |
|----|------|------|
| **OP1** | Operate/OPDB 不可达 | 公司选项空、SP 炸 |
| **OP2** | 营运输赢事实 0 | 导出无记录 |
| **OP3** | 无 REPORT 授权 ROPERATE* | 树无项 |
| **OP4** | mParam 缺 | 参数面板空 |
| **OP5** | pOperateCompRID 未选 | 公司报空/错 |
| **OP6** | pForeignV2 与库版本不一致 | V1/V2 列 diff |
| **OP7** | pIsSummary 误设 | 交货详/汇错支 |
| **OP8** | 仅主库无 Operate | 主站报可有、营运报全挂 |
| **OP9** | 汇率类型错（集团报） | 金额像「丢数」 |
| **OP10** | 模板未部署 | 导出异常 |

```text
判决序：
  1) 是否 OPERATE_SYSRPT / ROPERATE*？（要 Operate 库）
  2) 公司列表有？→ 否 OP1
  3) 无记录？→ 营运事实 COUNT（OP2）再过滤
  4) 勿用主库 eRoll 有数推断营运报应有数
```

---

## 8. VERIFY（有库 · 分 Catalog）

```sql
-- 主库
SELECT OBJECT_ID('spq.GetRptCompWinLossTran'),
       OBJECT_ID('spq.GetRptCompWinLossRollingTran');

-- Operate / OPDB（名以部署为准）
SELECT OBJECT_ID('spq.GetRptOperateWinLossCust'),
       OBJECT_ID('spq.GetRptOperateWinLossComp'),
       OBJECT_ID('spq.GetRptOperate'),
       OBJECT_ID('spq.GetRptOperateCapitalByMonthly'),
       OBJECT_ID('apiGet.OPDB_GetReportOperateCompOptLst_REPORT');

-- 报表树
SELECT mf.wFunctionCd FROM mFunction mf
WHERE mf.wActionType IN ('REPORT','REPORTGRP') AND mf.wStatus='A'
  AND (mf.wFunctionCd LIKE '%OPERATE%' OR mf.wFunctionCd LIKE '%FOREIGN%'
       OR mf.wFunctionCd LIKE '%COMPWINLOSS%')
ORDER BY 1;
```

WCF：`OPDB_GetReportOperateCompOptLst_REPORT` 有响应（公司数可 0）。

---

## 9. 源码锚点

| 项 | 路径 |
|----|------|
| Excel 工厂 | `ReportInfo.ExcelEntrance.cs` GrpReport_Operate / Foreign · RCOMPWINLOSS* |
| PDF | `ActiveReportEntrance` ROPERATECOMP/CUST/CAPITAL |
| 实现 | `Infos/Report/OperateReport/*` · `CompWinLoss/*` · Foreign ExRpt* |
| 公司选项 | ReportSummary `OPERATE_SYSRPT` · `OPDB_GetReportOperateCompOptLst_REPORT` |
| 专用 VM | `RollsMary.Report/ViewModel/Operate/*` · `Foreign/*` |
| SP 源控 | `RollsMary_OperateDB`… GetRptOperate* · 主库 GetRptCompWinLoss* |
| 模板 | `ExcelTemplate/RptOperate*` · `RptForeign*` · `RptCompWinLoss*` |
| 营运 SMS | CallExeProcs-SMS类型表 §2.4 |

---

## 10. 未展开

- GetRptOperateWinLoss* 全参数与 wRptType 字典  
- 私营 External 与场内 Operate 数据源 diff  
- 场面比较 / 股本专用 VM 全链  
- MD 杀数 V3–V5 字段  

---

## 11. STOP

- **营运报表强依赖 Operate/OPDB 公司维**，干净主库 alone 不够。  
- **ROPERATE* ≠ RCUSTWINLOSS ≠ ROLLING***。  
- 干净库空 = **E1/OP\***；不宣称 L5。  
