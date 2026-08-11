# Poker 模块深潜 — 扑克中心 / 出码 / 上下数 / 佣金

> 深潜度：⭐⭐（41 WCF 端点全量 + SUNERP 双库依赖 + 5 报表码 + 25+ VM）  
> 程序集：`RollsMary.Poker`（85 .cs + 36 .xaml）  
> 生成时间：2026-08-08

---

## 1. 一句话职责

扑克中心管理——玩家局事务（PokerTran）、代理出码/上下数（PokerAgentRoll）、扑克佣金设定/生成（PokerSettleItemSet）、扑克新闻/Event/Level 主数据管理。**绝大部分数据落在 SUNERP（独立库！），主库仅存签码/佣金和少数辅助表。**

---

## 2. 源码规模

| 维度 | 数量 | 路径 |
|------|------|------|
| C# 源文件 | 85 | `RollsMary/RollsMary.Poker/` |
| XAML 视图 | 36 | 同上 |
| ViewModel 注册 | 25+ VM（含 Popup） | `RollsMary.Poker/ViewModel/ViewModelLocator.cs` |
| WCF 端点 | **41 个唯一 URI**（有效，Insurance 6 个注释掉） | `RollsMary.Wcf/Interfaces/IPokerService.cs`（337行） |
| WCF 实现 | 1,061 行 | `RollsMary.Wcf/Services/PokerService.svc.cs` |
| 数据层 | 1,300 行 | `RollsMary.Data/Infos/Poker/PokerInfo.cs` |
| 客户端仓库 | IPokerRepository + PokerRepository（993行） | `RollsMary.Poker/Service/` |
| 关联 SP | ~173（主库 ~30 + SUNERP ~140） | `DB-Source Control/` 双库 |

---

## 3. 双数据库依赖

**Poker 是唯一明确跨两个独立数据库的模块：**

```text
主库（RollsMaryConnectionString / RollsMaryRptConnectionString）
  ├── 签码/佣金设定（PokerSettleItemSet 族）
  ├── 一条龙转码响应（SetPokerRollingCentreResponse）
  ├── 班次结存（spq.GetRptPokerCounterBal）
  └── 报表模板（ExcelTemplate/RptPoker*.xlsx）

SUNERP（SUNERPConnectionString）★ 主力
  ├── 扑克中心请求/响应（PokerTranCentre）
  ├── 玩家局事务（PokerTran）
  ├── 代理出码上下数（PokerAgentRoll）
  ├── 扑克代理管理（PokerAgent）
  ├── 新闻/Event/Level（PokerNews/PokerEvent/PokerLevel）
  ├── 预约/保险（PokerReserve）
  ├── 佣金费率（PokerCommRate）
  └── 报表查询（GetRptPoker* 系列）
```

- **路径证据**：
  - `RollsMary.Data/Infos/Poker/PokerInfo.cs:16` → `SUNERPConnectionString`
  - `RollsMary.Data/Infos/Poker/PokerInfo.cs:21` → `PokerDataContext(SUNERPConnectionString)`
  - `DB-Source Control/SunERPDB/` → ~140 Poker SP

**这意味着：SUNERP 库不连通时，Poker 模块几乎完全不可用。**

---

## 4. WCF 端点全量分类

IPokerService 共 **41 个有效端点**（+ 6 个 Insurance 已注释），按功能组分类：

| 功能组 | 端点数量 | 代表 URI |
|--------|---------|----------|
| **扑克事务列表** | 5 | `/GetPokerTranLst` `/GetPokerTranAgentLst` `/GetPokerTranAgentLstbyFilter` `/GetPokerTran_ByRowID` `/GetPokerTranLstWithProvisional` |
| **扑克中心** | 5 | `/GetPokerTranCentreRequest` `/GetPokerTranCentreRequestByRowID` `/GetPokerTranCentreResponse_ByRowID` `/SetPokerTranCentreApproval` `/SetPokerRollingCentreResponse` |
| **玩家/桌** | 1 | `/GetTable` |
| **代理出码/上下数** | 8 | `/GetPokerAgentRollLst` `/GetPokerAgentRollDtl_ByRowID` `/GetPokerAgentRollDtl_ByAgentCodeIn` `/GetPokerAgentRollManagementLst` `/SetProcessPokerAgentRoll` `/SetPokerAgentRoll` `/GetPokerAgentRollSMSPreview` `/GetPokerAgentRollSendSMSResult` |
| **写事务** | 3 | `/SetProcessPokerTran` `/SetPokerTran` `/SetProcessPokerAddCapitalRequest` |
| **代理/股本** | 3 | `/GetPokerTranAgentCapitalLst` `/SetProcessPokerTranAgent` `/GetPokerTranAgentLstForPlaceV2` |
| **佣金设定** | 4 | `/GetPokerSettleItemSet` `/SetPokerSettleItemSet` `/SetPokerSettleItemSet_Special` `/SetProcessPokerSettlement` |
| **佣金费率** | 4 | `/GenPokerCommRate` `/SetPokerCommSet` `/GetPokerCommRateByAgentCodeIn` `/GetPokerSettlementTran` |
| **扑克代理主数据** | 3 | `/GetPokerAgent` `/SetPokerAgent` `/GetAgentByCode` |
| **扑克新闻/Event** | 8 | `/GetPokerNews` `/GetPokerNewsByRowID` `/GetPokerNewsContent` `/GetPokerNewsContentByRowID` `/GetPokerNewsGroup` `/SetProcessPokerNews` `/GetPokerLevel` `/GetPokerCompanyLst` |
| **预约/临时代理** | 3 | `/GetPokerReserveLst` `/SetPokerReserveWithPokerNickName` `/SetPokerProvisionalAgent` |
| **杂项** | 5 | `/GetPokerChipAmtAndLeaveAmtType` `/GetPokerBetLimitSetByRowID` `/GetPokerCardCode` `/GetPokerTranAgentLstWithProvisionalbyFilter` `/GetPitTranCustList_Poker` |
| **Insurance（注释）** | (6) | `/GetPokerInsuranceTranDtl` `/GenPokerInsuranceRatioLst` `/GetPokerInsuranceTran_ByInsTranRID` `/SetPokerInsuranceTran` `/SetPokerInsuranceRatio` `/GetPokerInsuranceRatio` |

- **路径证据**：`RollsMary.Wcf/Interfaces/IPokerService.cs`（337行全量枚举 + 注释块）

---

## 5. 五条核心链路

### 5.1 扑克中心（POKERCENTREDTL）— SUNERP 主力

```text
POKERCENTREDTL
  → PokerCentreDtlViewModel
  → IPokerService.GetPokerTranCentreRequest / ByRowID
  → SUNERP 库 spq.GetPokerTranCentreRequest
  → 响应分桶 → 跳码房/借贷（bType 区分）
```

**响应分桶：**

| 桶 bType | 含义 | 跳转目标 |
|-----------|------|----------|
| CHIPB / CHIPI | 码房上下数 | FinancialCentre → 码房画面 |
| IOU / IOUSTORE | 借贷/存码 | Marker → 贷款管理 |
| RESERVE | 预约 | PokerReserve |
| CAPITAL / FREEZE | 股本/冻结 | CapitalTran |
| HOLD | 持码 | Hold 画面 |

- **路径证据**：
  - `RollsMary.Poker/ViewModel/PokerCentreDtlViewModel.cs`
  - `RollsMary.Wcf/Interfaces/IPokerService.cs:74-79`（Centre 请求端点）
  - `DB-Source Control/SunERPDB/Stored Procedures/spa.SetPokerTranCentre.sql`
  - `DB-Source Control/SunERPDB/Stored Procedures/spa.SetPokerTranCentreApproval.sql`

### 5.2 代理出码/上下数（POKERAGENTROLLLST）

```text
POKERAGENTROLLLST
  → PokerAgentRollLstViewModel
  → IPokerService.GetPokerAgentRollLst
  → SUNERP 库 spq.GetPokerAgentRollLst
  → PokerAgentRoll 事实

POKERAGENTROLLMANAGEMENT（管理列表）
  → PokerAgentRollManagementViewModel
  → GetPokerAgentRollManagementLst

写操作:
  SetProcessPokerAgentRoll → 处理上下数
  SetPokerAgentRoll → 直接写入
  GetPokerAgentRollSMSPreview / SendSMSResult → SMS 预览/发送
```

- **路径证据**：
  - `RollsMary.Poker/ViewModel/PokerAgentRollLstViewModel.cs`
  - `RollsMary.Poker/ViewModel/PokerAgentRollManagementViewModel.cs`
  - `DB-Source Control/SunERPDB/Stored Procedures/spq.GetPokerAgentRollLst.sql`

### 5.3 扑克佣金设定（POKERSETTLEITEMSET*）

```text
POKERSETTLEITEMSETLST
  → PokerSettleItemSetLstViewModel
  → IPokerService.GetPokerSettleItemSet
  → SUNERP 库 spq.GetPokerSettleItemSet

POKERSETTLEITEMSETDTL
  → PokerSettleItemSetDtlViewModel
  → IPokerService.SetPokerSettleItemSet / SetPokerSettleItemSet_Special

佣金费率:
  POKERCOMMRATESET
    → PokerCommRateSetViewModel
    → GenPokerCommRate / SetPokerCommSet / GetPokerCommRateByAgentCodeIn

佣金结算:
  SetProcessPokerSettlement → 佣金清算
  GetPokerSettlementTran → 结算查询
```

- **与 Settlement 模块关系**：扑克佣金设定是类 Settlement 设定但独立走 SUNERP。主库 `spa.SetSettleTranPokerComm` 负责将扑克佣金写入出粮表（跨库桥接）。
- **路径证据**：
  - `RollsMary.Poker/ViewModel/PokerSettleItemSetLstViewModel.cs`
  - `RollsMary.Poker/ViewModel/PokerSettleItemSetDtlViewModel.cs`
  - `RollsMary.Poker/ViewModel/PokerCommRateSetViewModel.cs`
  - `DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetSettleTranPokerComm.sql`

### 5.4 扑克局事务列表（POKERLST / POKERLSTV2）

```text
POKERLST
  → PokerLstViewModel
  → IPokerService.GetPokerTranLst
  → SUNERP 库 PokerTran 表

POKERLSTV2
  → PokerLstV2ViewModel
  → GetPokerTranAgentLstWithProvisionalbyFilter（含临时代理）

详情:
  POKERDTL → PokerDtlViewModel → GetPokerTran_ByRowID
  POKERDTLV2 → PokerDtlV2ViewModel
```

- **路径证据**：
  - `RollsMary.Poker/ViewModel/PokerLstViewModel.cs`
  - `RollsMary.Poker/ViewModel/PokerLstV2ViewModel.cs`
  - `RollsMary.Poker/ViewModel/PokerDtlViewModel.cs`
  - `RollsMary.Poker/ViewModel/PokerDtlV2ViewModel.cs`

### 5.5 扑克新闻/Event/Level（主数据管理）

```text
POKERNEWSLST  → PokerNewsLstViewModel → GetPokerNews
POKERNEWSDTL  → PokerNewsDtlViewModel → GetPokerNewsByRowID + Content
POKEREVENT*   → PokerEventViewModel / PopupPokerEventDtlViewModel
POKERLEVEL    → PokerLevelViewModel → GetPokerLevel
POKERAGENTLST → PokerAgentLstViewModel → GetPokerAgent
POKERAGENTDTL → PokerAgentDtlViewModel → SetPokerAgent
```

- **路径证据**：
  - `RollsMary.Poker/ViewModel/PokerNewsLstViewModel.cs` / `PokerNewsDtlViewModel.cs`
  - `RollsMary.Poker/ViewModel/PokerEventViewModel.cs`
  - `RollsMary.Poker/ViewModel/PokerLevelViewModel.cs`
  - `RollsMary.Poker/ViewModel/PokerAgentLstViewModel.cs` / `PokerAgentDtlViewModel.cs`

---

## 6. 报表体系（5 码 + 对应 SP）

| FunctionCd | 语义 | Excel 类 | 主 SP |
|------------|------|----------|------|
| `POKERAGENTROLLANDWINLOSSRPT` | 玩家出码及上下数 | ExRptPokerAgentRollAndWinLoss | `GetRptPokerAgentRollAndWinLoss` |
| `POKERMTHWINLOSSRPT` | 上下数月结总表 | ExRptPokerMthWinLoss | `GetRptPokerMthWinLoss` |
| `POKERAGENTTOTALROLLING` | 出码总数 | ExRptRptPokerTotalRolling | `GetRptPokerAgentTotalRolling` |
| `POKERAGENTANDUPLVLAGENTCOMMAMT` | 签码户 + 上线佣金 | ExRptPokerAgentAndUpLvlAgentCommAmt | `GetRptPokerSettleComm` |
| `POKERCOUNTERBAL` | 柜台班次结存 | ExRptRptPokerCounterBal | `GetRptPokerCounterBal` |

- **报表 Excel 工厂**：`ReportInfo.ExcelEntrance.cs` Poker regions
- **实现路径**：`RollsMary.Data/Infos/Report/PokerReport/*` + `AccountingReport/ExRptPokerAgentRollAndWinLoss.cs`
- **模板**：`RollsMary.Wcf/ExcelTemplate/RptPoker*.xlsx`
- **路径证据**：
  - `DB-Source Control/SunERPDB/Stored Procedures/spq.GetRptPokerAgentRollAndWinLoss.sql` 等

---

## 7. 扑克 Insurance（保险）模块 — 半废弃

IPokerService 中有 6 个 Insurance 端点**全部注释掉**：

```
// 已注释:
// /GetPokerInsuranceTranDtl
// /GenPokerInsuranceRatioLst
// /GetPokerInsuranceTran_ByInsTranRID
// /SetPokerInsuranceTran
// /SetPokerInsuranceRatio
// /GetPokerInsuranceRatio
// /GetPokerInsuranceTranDtl_byInsRID
// /SetProcessPokerInsuranceTranDtl
```

- 但客户端 VM 仍在注册：`PopupPokerInsuranceTranDetailViewModel`、`PopupPokerInsuranceBettingViewModel`、`PopupPokerInsuranceTranEditViewModel`、`PopupPokerInsuranceAddCapitalViewModel`
- **状态**：服务端注释、客户端 VM 保留 → **半废弃**
- **路径证据**：`IPokerService.cs:24-48`（注释块） + ViewModelLocator 注册

---

## 8. 业务 FunctionCd 非报表速查

| FunctionCd | 画面 | 数据库 |
|------------|------|--------|
| `POKERCENTREDTL` | 扑克中心详情/审批 | SUNERP |
| `POKERAGENTROLLLST` | 代理出码列表 | SUNERP |
| `POKERAGENTROLLMANAGEMENT` | 代理出码管理 | SUNERP |
| `POKERLST` | 事务列表 V1 | SUNERP |
| `POKERLSTV2` | 事务列表 V2（含临时） | SUNERP |
| `POKERDTL` / `POKERDTLV2` | 事务详情 | SUNERP |
| `POKERAPPROVELST` | 审批列表 | SUNERP |
| `POKERSETTLEITEMSETLST` | 佣金设定列表 | SUNERP |
| `POKERSETTLEITEMSETDTL` | 佣金设定详情 | SUNERP |
| `POKERCOMMRATESET` | 佣金费率 | SUNERP |
| `POKERNEWSLST` / `POKERNEWSDTL` | 新闻列表/详情 | SUNERP |
| `POKEREVENT*` | Event 管理 | SUNERP |
| `POKERLEVEL` | Level 管理 | SUNERP |
| `POKERAGENTLST` / `POKERAGENTDTL` | 代理主数据 | SUNERP |
| `POKERRESERVE*` | 预约管理 | SUNERP |

---

## 9. 数据表速查

### 9.1 SUNERP 库（主力）

| 表 | 用途 |
|----|------|
| PokerTran | 玩家局事务主表 |
| PokerTranAgent | 代理关联事务 |
| PokerTranCentre | 扑克中心请求主表 |
| PokerTranCentreResponse | 中心响应分桶 |
| PokerAgentRoll | 代理出码/上下数 |
| PokerAgent | 扑克代理主数据 |
| PokerSettleItemSet | 扑克佣金设定 |
| PokerSettleComm | 扑克结算佣金 |
| PokerCommRate | 佣金费率 |
| PokerNews / PokerNewsContent | 扑克新闻 |
| PokerEvent | 扑克 Event |
| PokerLevel | 代理 Level |
| PokerReserve | 预约 |
| PokerBetLimitSet | 下注限额设定 |
| PokerProvisionalAgent | 临时代理 |
| PokerGuestSession | 宾客会话 |
| PokerCustWinLoss | 客户输赢 |
| PokerInsurance* | 保险（半废弃） |

### 9.2 主库 Rollex.Db（桥接/报表）

| 表/对象 | 用途 |
|----------|------|
| PokerSettleItemSet（主库版） | 佣金设定跨库镜像/桥接 |
| eSettleTranPokerComm | 扑克佣金出粮写表 |
| eRollingCentrePoker | 扑克一条龙响应 |
| spq.GetRptPokerCounterBal | 班次结存报表 SP |

---

## 10. 跨模块依赖

```
Poker
  ├── SUNERP ★ 强制依赖（绝大多数业务数据）
  ├── Rolling（Pit→Poker 中心请求交叉，SetRollingCentrePoker 响应）
  ├── Settlement（SetSettleTranPokerComm 佣金出粮桥接）
  ├── Marker（Poker 中心响应可跳借贷）
  ├── Place（GetPokerTranAgentLstForPlaceV2 场馆视角）
  ├── Queue（POKER_ACTIONSHIFTCUT 截更，CallExeProcs Ext1）
  ├── SMS（PokerAgentRoll SMSPreview/SendSMSResult）
  └── DICJ（全局 HKD/macau 裁剪影响 Poker 列表）
```

---

## 11. 排障速查

### 11.1 报表层：PKR1–PKR10

| 码 | 条件 | 现象 |
|----|------|------|
| PKR1 | 无 REPORT 授权 | 树无 POKER* 报表 |
| PKR2 | mParam 空 | 参数不全 |
| PKR3 | 无 PokerAgentRoll / 输赢行 | 出码/月结/总数空 |
| PKR4 | 无结佣事实 | 上线佣金报空 |
| PKR5 | 班次/日无结存 | COUNTERBAL 空 |
| PKR6 | SUNERP CounterBal SP 缺 | 结存导出炸 |
| PKR7 | 业务列表空（中心） | 先确认 SUNERP，再查报表 |
| PKR8 | 期/厅/币过滤过窄 | 有数仍 0 行 |
| PKR9 | 混查普通 ROLLING1 | 漏扑克专表 |
| PKR10 | 佣金设定未 Generate | 设定列表空 ≠ 报表码坏 |

### 11.2 核心判决序

```text
扑克列表/中心空
  1) SUNERP 连接串可用？→ 不通则全模块不可用
  2) SUNERP PokerTranCentre 有请求？→ 查 spq.GetPokerTranCentreRequest
  3) 菜单授权 → POKERCENTREDTL / POKERAGENTROLLLST 等
  4) DICJ 裁剪 → 全局 HKD/macau 过滤

扑克报表空
  1) REPORT 授权 → FunctionCd LIKE 'POKER%'
  2) 事实表有数？→ PokerAgentRoll / 输赢 / 佣金
  3) SP 存在？→ GetRptPoker* 系列

佣金设定空
  1) SUNERP PokerSettleItemSet 有数据？
  2) 主库 spa.SetSettleTranPokerComm 桥接是否执行？
```

---

## 12. 演示数据最小集

| # | 目标 | 条件 |
|---|------|------|
| 1 | POKERCENTREDTL 可开 | SUNERP PokerTranCentre ≥ 1 条请求 |
| 2 | POKERAGENTROLLLST 有行 | SUNERP PokerAgentRoll ≥ 1 条 |
| 3 | POKERLST 有行 | SUNERP PokerTran ≥ 1 条 |
| 4 | POKERSETTLEITEMSETLST 可开 | SUNERP PokerSettleItemSet ≥ 1 条 |
| 5 | 佣金费率可设 | mFunction 挂 POKERCOMMRATESET |
| 6 | 报表 POKERAGENTROLLANDWINLOSSRPT 可导出 | SUNERP PokerAgentRoll 有数 + REPORT 授权 |
| 7 | 报表 POKERCOUNTERBAL 可导出 | SUNERP 班次结存 SP 存在且有数据 |
| 8 | 扑克新闻可维护 | SUNERP PokerNews ≥ 1 条 |
| 9 | POKERLEVEL 可维护 | mFunction 挂 POKERLEVEL |
| 10 | Poker 中心响应可跳码房 | PokerTranCentreResponse 有 CHIPB/IOU 等类型 + 对应菜单授权 |

### VERIFY SQL

```sql
-- SUNERP 库（连接串不同）
SELECT COUNT(*) AS centre_req FROM PokerTranCentre;
SELECT COUNT(*) AS agent_roll FROM PokerAgentRoll;
SELECT COUNT(*) AS poker_tran FROM PokerTran;
SELECT COUNT(*) AS settle_item FROM PokerSettleItemSet;
SELECT COUNT(*) AS poker_news FROM PokerNews;

-- 主库
SELECT COUNT(*) AS poker_comm FROM eSettleTranPokerComm;

-- SP 存在性（主库）
SELECT OBJECT_ID('spq.GetRptPokerAgentRollAndWinLoss') AS sp_exists;

-- 报表授权
SELECT mf.wFunctionCd FROM mFunction mf
WHERE mf.wActionType = 'REPORT' AND mf.wStatus = 'A'
  AND mf.wFunctionCd LIKE 'POKER%'
ORDER BY 1;
```

---

## 13. 源码锚点全量

| 项 | 路径 |
|----|------|
| WCF 接口 | `RollsMary.Wcf/Interfaces/IPokerService.cs`（41端点+6注释） |
| WCF 实现 | `RollsMary.Wcf/Services/PokerService.svc.cs`（1,061行） |
| 数据层 | `RollsMary.Data/Infos/Poker/PokerInfo.cs`（1,300行，SUNERP 为主） |
| 客户端仓库 | `RollsMary.Poker/Service/PokerRepository.cs`（993行） |
| 客户端仓库接口 | `RollsMary.Poker/Service/IPokerRepository.cs` |
| VM 注册 | `RollsMary.Poker/ViewModel/ViewModelLocator.cs`（25+ VM） |
| 事务列表 VM | `RollsMary.Poker/ViewModel/PokerLstViewModel.cs` |
| 事务列表 V2 VM | `RollsMary.Poker/ViewModel/PokerLstV2ViewModel.cs` |
| 事务详情 VM | `RollsMary.Poker/ViewModel/PokerDtlViewModel.cs` |
| 事务详情 V2 VM | `RollsMary.Poker/ViewModel/PokerDtlV2ViewModel.cs` |
| 中心详情 VM | `RollsMary.Poker/ViewModel/PokerCentreDtlViewModel.cs`（无空格） |
| 代理出码列表 VM | `RollsMary.Poker/ViewModel/PokerAgentRollLstViewModel .cs`（文件名含空格） |
| 代理出码管理 VM | `RollsMary.Poker/ViewModel/PokerAgentRollManagementViewModel.cs` |
| 佣金设定列表 VM | `RollsMary.Poker/ViewModel/PokerSettleItemSetLstViewModel.cs` |
| 佣金设定详情 VM | `RollsMary.Poker/ViewModel/PokerSettleItemSetDtlViewModel.cs` |
| 佣金费率 VM | `RollsMary.Poker/ViewModel/PokerCommRateSetViewModel.cs` |
| 审批列表 VM | `RollsMary.Poker/ViewModel/PokerApproveLstViewModel.cs` |
| 新闻列表 VM | `RollsMary.Poker/ViewModel/PokerNewsLstViewModel.cs` |
| 新闻详情 VM | `RollsMary.Poker/ViewModel/PokerNewsDtlViewModel.cs` |
| Event VM | `RollsMary.Poker/ViewModel/PokerEventViewModel.cs` |
| Level VM | `RollsMary.Poker/ViewModel/PokerLevelViewModel.cs` |
| 代理管理 VM | `RollsMary.Poker/ViewModel/PokerAgentLstViewModel.cs` / `PokerAgentDtlViewModel.cs` |
| 队列管理 VM | `RollsMary.Poker/ViewModel/PokerQueueLstManagementViewModel.cs` |
| DataContext | `RollsMary.Data/DataContext/PokerDataContext`（SUNERP 连接串） |
| 报表工厂 | `RollsMary.Data/Infos/Report/ReportInfo.ExcelEntrance.cs`（Poker regions） |
| 报表实现 | `RollsMary.Data/Infos/Report/PokerReport/*` |
| 扑克佣金报表 | `RollsMary.Data/Infos/Report/AccountingReport/ExRptPokerAgentRollAndWinLoss.cs` |
| SP SUNERP 主 | `DB-Source Control/SunERPDB/Stored Procedures/spa.SetPokerTranCentre.sql` |
| SP SUNERP 代理出码 | `DB-Source Control/SunERPDB/Stored Procedures/spq.GetPokerAgentRollLst.sql` |
| SP 主库扑克佣金 | `DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetSettleTranPokerComm.sql` |
| SP 主库一条龙 | `DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetRollingCentrePoker.sql` |
| SP 主库报表 | `DB-Source Control/RollsmaryDB/Stored Procedures/dbo.spqGetPoker.sql` |
| 报表模板 | `RollsMary.Wcf/ExcelTemplate/RptPoker*.xlsx` |

---

## 14. 已发现的风险/坑

| # | 风险 | 说明 |
|----|------|------|
| R1 | **SUNERP 是硬依赖** | 绝大部分业务数据在 SUNERP；该库不连通则 Poker 全模块不可用 |
| R2 | Insurance 半废弃 | 6 个 Insurance WCF 端点已注释，但客户端 VM 仍在 IOC 注册 |
| R3 | 文件名空格 | `PokerAgentRollLstViewModel .cs` 文件名含末尾空格 |
| R4 | 中心响应跨模块跳转 | Poker 中心的一个响应可能触发 Marker/Rolling/Store 等多个模块的画面跳转 |
| R5 | 佣金跨库桥接 | 佣金设 SET 在 SUNERP，但出粮写 eSettleTranPokerComm 在主库 |
| R6 | 与 Rolling/Pit 交叉 | PitShift 请求来源可能是 Poker 中心，走 SUNERP 的 PitTranCustList_Poker |
| R7 | 截更独立 | POKER_ACTIONSHIFTCUT 是 CallExeProcs Ext1，非标准报表码 |
| R8 | DICJ 裁剪影响 | 全局 SetDICJ() 裁 HKD/macau，Poker 列表/报表也受影响 |

---

## 15. 与其他模块深潜文档的关系

| 文档 | 关系 |
|------|------|
| `Rolling.md` | Pit→Poker 中心请求交叉，RollingCentrePoker 响应 |
| `Settlement.md` | 扑克佣金（SetSettleTranPokerComm）出粮桥接 |
| `Marker.md` | Poker 中心响应可跳贷款管理 |
| `Master.md` | PokerAgent/PokerLevel 是代理主数据的扑克特化 |
| `DB-项目对比.md` | SUNERP 是独立 .sqlproj（SunERPDB） |
| `DICJ变体-Poker中心-EastBet外线流.md` | DICJ 裁剪 + Poker 中心完整链路 |
