# Poker 报表 FunctionCd 拆片（纯静态）

> 承接：[`DICJ变体-Poker中心-EastBet外线流.md`](./DICJ变体-Poker中心-EastBet外线流.md) · [`Accounting-报表FunctionCd地图.md`](./Accounting-报表FunctionCd地图.md) · Settlement 扑克佣金  
> 实现：`Infos/Report/PokerReport/*` · `AccountingReport/ExRptPokerAgentRollAndWinLoss.cs`  
> 工厂：`ReportInfo.ExcelEntrance` region Poker*  
> 环境：干净库 **无扑克代理转码/会话** 或 **SUNERP 扑克中心空** → 报表无记录 = **E1 / PKR\***（业务 PK1 另见 DICJ 册）。

---

## 0. 总览

```text
报表中心 FunctionCd（POKER* RPT）
  → Excel 工厂 → ExRptPoker*
  → spq.GetRptPoker*（主库 ReportContext；CounterBal 等可走 SUNERP）
  → 事实：PokerAgentRoll / 扑克输赢 / 结佣 / 班次结存

业务 UI（非报表）
  POKERCENTREDTL / POKERAGENTROLLLST / POKERLST* …
  → SUNERP 请求 + 主库签码/一条龙
  → 写路径见 DICJ-Poker 册
```

| 入口 | 说明 |
|------|------|
| 报表中心 | REPORT 授权 POKER* 码 |
| 业务列表 | 写数据；列表空 ≠ 报表码未注册 |
| 截更 | CallExeProcs **POKER_ACTIONSHIFTCUT_PROCESS**（非 Excel） |

**本拆片：** 5 个工厂报表码 + 与业务/结佣边界。  
设定类 `POKERSETTLEITEMSET*`、佣金 Generate 仅索引。

---

## 1. 报表 FunctionCd 对照

| FunctionCd | 语义 | Excel 类 | 主数据方法 | 模板 |
|------------|------|----------|------------|------|
| **POKERAGENTROLLANDWINLOSSRPT** | 玩家**出码及上下数** | ExRptPokerAgentRollAndWinLoss（AccountingReport 夹） | **GetRptPokerAgentRollAndWinLoss** | RptPokerAgentRollAndWinLoss.xlsx |
| **POKERMTHWINLOSSRPT** | 上下数**月结总表** | ExRptPokerMthWinLoss | **GetRptPokerMthWinLoss** | RptPokerMthWinLoss.xlsx |
| **POKERAGENTTOTALROLLING** | **出码总数** | ExRptRptPokerTotalRolling | **GetRptPokerAgentTotalRolling** | RptPokerTotalRolling.xlsx |
| **POKERAGENTANDUPLVLAGENTCOMMAMT** | 签码户 + **上线佣金** | ExRptPokerAgentAndUpLvlAgentCommAmt | **GetRptPokerSettleComm** | RptPokerAgentAndUpLvlAgentCommAmt.xlsx |
| **POKERCOUNTERBAL** | 扑克**柜台/班次结存** | ExRptRptPokerCounterBal | **GetRptPokerCounterBal** + **GetRptPokerAgentRollInfo**（SUNERP 结果类型） | RptPokerCounterBarInfo.xlsx |

### 1.1 参数感

| 参数 | 常用报表 |
|------|----------|
| pAgentCodeIn / pShowSubLevel | 出码、月结、总数、佣金 |
| pYearMth | 月结、总数、佣金 |
| pFDate / pTDate | 出码及上下数、佣金 |
| pCompNo / pCageCodeIn / pCurrCode / pLocation | 多数 |
| pShiftDate / pShift | **POKERCOUNTERBAL** 班次结存 |

金额展示多按 **万**（/10000）格式化。码种标签常写死 **POKER**（非泥码 NNCHIP 文案）。

### 1.2 源控 SP（主库 / SUNERP）

| SP（源控可见） | 用途 |
|----------------|------|
| spq.GetRptPokerAgentRollAndWinLoss | 出码+输赢 |
| spq.GetRptPokerMthWinLoss | 月结上下数 |
| spq.GetRptPokerAgentTotalRolling | 出码总数 |
| spq.GetRptPokerSettleComm | 签码+上线佣 |
| spq.GetRptPokerCounterBal · GetRptPokerAgentRollInfo | 班次结存/明细 |
| spa.SetPokerAgentRoll* · SetPokerRolling* | **业务写入**（非报表） |
| spa.SetSettleTranPokerComm* · SetPokerSettleItemSetGenerate | 扑克结佣/设定（Settlement 旁路） |

---

## 2. 业务 FunctionCd（非报表 · 写路径索引）

| FunctionCd | 作用 | 与报表 |
|------------|------|--------|
| **POKERCENTREDTL** | 扑克中心详情/审批 | 请求 **SUNERP**；跳码房 Flow（DICJ 册 PK*） |
| **POKERAGENTROLLLST** / MANAGEMENT | 代理扑克转码列表 | 写 PokerAgentRoll → 报表可读 |
| **POKERLST** / **POKERLSTV2** · DTL | 局/玩家事务 | 运营主界面 |
| **POKERAPPROVELST** | 审批列表 | — |
| **POKERSETTLEITEMSETLST/DTL** | 扑克佣金设定 | 类 Settlement 设定，非 POKER* 报表码 |
| **POKERCOMMRATESET** | 费率 | 佣金输入 |
| POKERNEWS* · LEVEL · AGENT* | 主数据/新闻 | — |

```text
演示：
  1) SUNERP 有扑克中心请求 → 业务列表非空（PK1）
  2) 主库有 AgentRoll / 输赢事实 → 报表非空
  3) 仅 REPORT 授权无事实 → 导出「无记录」
```

---

## 3. 边界对照

| 模块 | 勿混 |
|------|------|
| 主站转码 ROLLING* | eRoll 普通转码；扑克有独立总数/月结码 |
| 营运 ROPERATE* | 场面上下数；扑克有 **POKERMTHWINLOSS** |
| MD 杀数 | 单户画像；非扑克签码佣金 |
| 结佣出粮 SETTLE* | 可含扑克佣；设定 Generate 异步 Que |
| 截更 POKER_ACTIONSHIFTCUT | CallExeProcs Ext1，非报表 |

---

## 4. 干净环境必挂 PKR1–PKR10

| 码 | 条件 | 现象 |
|----|------|------|
| **PKR1** | 无 REPORT 授权 | 树无 POKER* 报表 |
| **PKR2** | mParam 空 | 参数不全 |
| **PKR3** | 无 PokerAgentRoll / 输赢行 | 出码/月结/总数空 |
| **PKR4** | 无结佣事实 | 上线佣金报空 |
| **PKR5** | 班次/日无结存 | COUNTERBAL 空 |
| **PKR6** | SUNERP CounterBal SP 缺 | 结存导出炸 |
| **PKR7** | 业务列表空（中心） | 先 PK1（DICJ 册），再报表 |
| **PKR8** | 期/厅/币过滤过窄 | 有数仍 0 行 |
| **PKR9** | 混查普通 ROLLING1 | 漏扑克专表 |
| **PKR10** | 佣金设定未 Generate | 设定列表空 ≠ 报表码坏 |

```text
判决序：
  1) 业务中心/列表有请求？→ SUNERP / PK*
  2) 报表树有 POKER*？→ 权限
  3) 导出无记录？→ COUNT 签码/输赢/佣（PKR3–5）
  4) 结存类 → 班次参数 + SUNERP 对象（PKR5/6）
```

---

## 5. VERIFY（有库）

```sql
-- 结构
SELECT OBJECT_ID('spq.GetRptPokerAgentRollAndWinLoss'),
       OBJECT_ID('spq.GetRptPokerMthWinLoss'),
       OBJECT_ID('spq.GetRptPokerAgentTotalRolling'),
       OBJECT_ID('spq.GetRptPokerSettleComm'),
       OBJECT_ID('spq.GetRptPokerCounterBal');

-- 授权
SELECT mf.wFunctionCd FROM mFunction mf
WHERE mf.wActionType='REPORT' AND mf.wStatus='A'
  AND mf.wFunctionCd LIKE 'POKER%'
ORDER BY 1;

-- 业务（表名以库为准）
-- SELECT COUNT(*) FROM …PokerAgentRoll…;
-- SUNERP 扑克中心请求 COUNT（见 DICJ 册 VERIFY）
```

---

## 6. 源码锚点

| 项 | 路径 |
|----|------|
| Excel 工厂 | `ReportInfo.ExcelEntrance.cs` Poker regions |
| 实现 | `PokerReport/*` · `AccountingReport/ExRptPokerAgentRollAndWinLoss.cs` |
| Data | `ReportInfo.Part1` GetRptPoker* |
| SP | `SunERPDB`… `spq.GetRptPoker*` · 主库 SettleTranPokerComm |
| 模板 | `ExcelTemplate/RptPoker*.xlsx` |
| 业务 UI | `RollsMary.Poker` ViewModels |
| 中心/Flow | DICJ变体-Poker中心-EastBet外线流.md §2 |
| 截更 | CallExeProcs-SMS类型表 POKER_ACTIONSHIFTCUT |

---

## 7. 未展开

- 扑克佣金 SetPokerSettleItemSetGenerate 全状态  
- Insurance / 保险注明细报  
- 队列管理 POKERQUEUE* UI  

---

## 8. STOP

- **5 个 POKER* 报表码 ≠ POKERCENTREDTL 业务页。**  
- **中心空先查 SUNERP；报表空先查签码/输赢事实。**  
- 干净库空 = **E1**。  
