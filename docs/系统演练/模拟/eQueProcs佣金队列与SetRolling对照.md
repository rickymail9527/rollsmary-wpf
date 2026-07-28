# eQueProcs 佣金队列 · SetRolling vs SetRollingV2（纯静态）

> 承接 [`SetRollingV2状态机与CounterRolling对照.md`](./SetRollingV2状态机与CounterRolling对照.md)  
> 与 Enquiry [`SettleCommisionEnquiry-拆解.md`](./SettleCommisionEnquiry-拆解.md) 闭环。

---

## 0. 为什么转码成功、月结佣金仍空

```text
转码写 eRollTran/Dtl     ← 同步，UI 立刻可查
     │
     ▼（仅当「设定行数」与 RollType 不一致）
spa.SetQueProcs('SETSETTLEITEMSET')
     │  INSERT eQueProcs Status='O'
     ▼
后台/作业 spa.ExecuteQueProcs(RowID)
     │  EXEC spa.SetSettleItemSetGenerate …
     ▼
eSettleItemSet（+ 可能 V2 表）
     │
     ▼
SETTLECOMMISIONENQUIRY 查询才有行
```

**开新代理不生成佣金设定**（`mAgentInsert` 注释）：等到**第一次转码**才 Gen。  
演示库若**无队列消费者**，eQueProcs 会堆 `O`，Enquiry 永远空。

---

## 1. 队列模型

### 1.1 表

| 表 | 作用 |
|----|------|
| **eQueProcs** | 待办/处理中队列 |
| **eQueProcsDone** | 历史完成副本（部分路径） |
| mQueProcsGroup | 按公司/类型分组（大批量日结等） |

**eQueProcs 关键列：**

| 列 | 含义 |
|----|------|
| wProcsType | 如 **SETSETTLEITEMSET** |
| wSpName | 待执行 SP 名 |
| wSpParam | 参数串（拼进 EXEC） |
| **wStatus** | **O** 打开 · **C** 完成 ·（失败路径写 Response） |
| wPriority | 默认 5；佣金入队多为 **4** |
| wResponse | 错误信息 |

### 1.2 入队：spa.SetQueProcs

```text
SetQueProcs(@pProcsType, @pSpParamXML, @pErrCode, @pErrMsg)
  → 按 ProcsType 分支解析 XML
  → 拼 @vSpName + @vSpParam
  → 部分类型防重：同 wSpName+wSpParam 且 Status=O 则不插
  → INSERT eQueProcs (O, SYSTEM 用户, Priority…)
```

**SETSETTLEITEMSET 分支（转码后）：**

| XML 字段 | 含义 |
|----------|------|
| pCompNo / pCageCodeIn | 公司厅柜 |
| pAgentCodeIn | 代理 |
| pYearMth | 年月 |
| pCurrCode / pFxRate | 币/汇率 |
| pChipCode / pPlayType / pShowType | 出码维（V1 Generate 仍用） |
| pUpdBy / pUpdDt | 操作者 |

映射：

```text
wProcsType = 'SETSETTLEITEMSET'
wSpName    = 'spa.SetSettleItemSetGenerate'   ← 仍是 V1 名
wSpParam   = @pCompNo=…, @pCageCodeIn=…, …
```

> 注意：源码存在 **`spa.SetSettleItemSetV2Generate`**（佣金 V2，去掉 Chip/Play 维），但 **SetQueProcs 的 SETSETTLEITEMSET 仍指向 V1 Generate**。V2 多由专用路径/手工/工具调用。静态排障时两表都要查。

### 1.3 消费：spa.ExecuteQueProcs

```text
ExecuteQueProcs(@pRowId)
  → 锁行读 wSpName / wSpParam / wStatus
  → 若已 C：跳过
  → 否则 EXEC wSpName + wSpParam（sp_executesql，带 Err 输出）
  → 成功：Status → C
  → 失败：ROLLBACK / 写 Response（实现随版本）
```

**谁调用 ExecuteQueProcs？** 通常是 Windows 服务 / SQL Agent / 应用后台（源控内多处短信/日结同类队列）。  
**本机 Linux 演练静态结论：无消费者 = 佣金永远不 Gen。**

### 1.4 生成结果表

| 表 | 说明 |
|----|------|
| **eSettleItemSet** | V1 佣金设定；含 **wChipCode**；Enquiry 主读 |
| eSettleItemSetLevel / Version* | 层级与版本 |
| **eSettleItemSetV2** | V2；**无 Chip/Play 字段**（OP#29498） |
| eSettleItemSetV2Version* | V2 版本 |
| eBPlaySettleItemSet* | B 数专用 |

Generate 样例（V2 注释）：

```sql
EXEC spa.SetSettleItemSetV2Generate
  @pCompNo=10, @pCageCodeIn='1000000001',
  @pAgentCodeIn='1000010180', @pYearMth='201610',
  @pCurrCode='HKD', @pFxRate=1, @pShowType='', @pUpdBy=0, @pUpdDt=…
```

### 1.5 何时入队（转码侧条件）

`SetRollingV2` / 账房写路径在提交末尾：

```text
若 当前线组/分享组 下 eSettleItemSet 中 Type='OD' 且匹配
   Comp+Cage+Chip+Play+Curr+期效 的行数
   ≠ 本次 RollType 数
→ SetQueProcs('SETSETTLEITEMSET')
→ SetQueProcsRecalRollDay(Agent, 日, Comp, Cage)
```

已有完整 OD 设定 → **可不入队**（Enquiry 应已有行）。  
缺设定 → 入队；**还要等人跑 ExecuteQueProcs**。

### 1.6 其它常见 ProcsType（知悉即可）

`SYOTHGRP`、`DAILYEXPSMS`、`MONTHLYINT`、`CHIPINTGRP`、短信/CRM 类… 与佣金无关，但共用 **同一 eQueProcs + ExecuteQueProcs** 管道。

### 1.7 必挂 Q1–Q8

| 码 | 条件 |
|----|------|
| Q1 | 转码未触发入队（设定已齐或条件未进分支） |
| Q2 | eQueProcs 有 O 无人 Execute |
| Q3 | Execute 失败 Response 非空 / 未变 C |
| Q4 | Generate 跑了但 Agent/年月/币 与查询条件不一致 |
| Q5 | 只查 V1、数据在 V2（或相反） |
| Q6 | arch 开关导致 Enquiry 看不到历史设定 |
| Q7 | 线组/期效过滤掉 OD 行 |
| Q8 | SetQueProcs 防重导致「以为入队了」实际同参已有 O |

---

## 2. spa.SetRolling vs spa.SetRollingV2

| 维度 | **SetRolling** | **SetRollingV2** |
|------|----------------|------------------|
| 调用方 | **SetCounterRolling**（账房）、部分旧流 | **RollingCenterDtl** 一条龙 |
| 输入 | **单条** XML（注释 ONLY 1 RECORD） | Hdr + Body 多卡 + Pit + OpList |
| BatchGuid / 中心 | 不维护 eRollingCentre 主路径 | **SetProcessRollingCentre** |
| 规模 | ~1.9k 行 | ~3.5k 行 |
| 卡存在/组合 | 有（文案略不同） | Err 3/4 字典更集中 |
| 运营/海外/B 数 | **强校验 Ref#**（不存在/已离场/已绑定/地区） | OpList + 子表；Pit 跨 SUNERP |
| 首次加彩 | First Rolling 必须 **SetType=KEY**；Last 加彩 Ratio≠0 (114) | 资金源/加彩类型/资金组合 |
| 佣金 | 同样可 **SetQueProcs SETSETTLEITEMSET** | 同左 + RecalRollDay |
| 典型错误文案 | 记录已新增请刷新；Invalid Operate/Foreign/BPlay Ref#；此卡号已使用；海外厅不能同时 B 数及营运 | 操作超时；Zero Rolling；组合不存在；卡已存在；必须为加彩；资金组合不正确 |

### 2.1 账房路径叠一层

```text
CounterRolling
  → SetCounterRolling
       → [可选] SetTransferCentre
       → spa.SetRolling   ← 真正写 eRoll*
```

一条龙：

```text
ROLLCENTERDTL
  → spa.SetRollingV2
       → SetRollTran/Dtl… + SetProcessRollingCentre + Pit?
```

### 2.2 共享与分叉（判决）

| 现象 | 更可能 |
|------|--------|
| 账房报 Invalid BPlay/Operate Ref | **SetRolling** 专有校验 |
| 一条龙报资金组合不正确 | **SetRollingV2** 中心源 |
| 两边都报组合/卡 | mRollCombo / eRollTran O 卡 |
| 两边转码成功、佣金空 | **队列 Q2–Q5**，不是 SetRolling 失败 |

---

## 3. 与 Enquiry 闭环

| 模块 | 文档 | 依赖 |
|------|------|------|
| 月结佣金查询 | SettleCommisionEnquiry-拆解 | **eSettleItemSet** 有数 |
| 转码查询 | GetRollEnq 字典 | eRollTran*（与佣金独立） |
| 一条龙列表 | 三模块地图 | eRollingCentre* |

```text
演示优先级建议：
  1) 能登录 + 菜单
  2) 账房或一条龙写出码 → eRoll 可查
  3) 确认 eQueProcs 有 SETTLE 且被消费 → eSettleItemSet
  4) 才谈月结佣金画面非空
```

---

## 4. VERIFY（有库）

```sql
-- 队列积压
SELECT TOP 50 RowID, wProcsType, wSpName, wStatus, wCrtDt, LEFT(wSpParam,200) AS param
FROM eQueProcs
WHERE wProcsType = 'SETSETTLEITEMSET' OR wSpName LIKE '%SettleItemSet%'
ORDER BY wCrtDt DESC;

SELECT wStatus, COUNT(*) FROM eQueProcs GROUP BY wStatus;

-- 佣金设定
SELECT COUNT(*) AS v1 FROM eSettleItemSet WHERE wType = 'OD';
SELECT COUNT(*) AS v2 FROM eSettleItemSetV2 WHERE wType = 'OD'; -- 若库有表
SELECT TOP 20 wAgentCodeIn, wCurrCode, wChipCode, wType, wPeriodCodeIn
FROM eSettleItemSet WHERE wAgentCodeIn = @agent ORDER BY RowID DESC;

-- 手工消费（仅测试环境！）
-- EXEC spa.ExecuteQueProcs @pRowId = <积压 RowID>;
```

---

## 5. 源码锚点

| 项 | 路径 |
|----|------|
| 入队 | `spa.SetQueProcs.sql`（SETSETTLEITEMSET 段） |
| 消费 | `spa.ExecuteQueProcs.sql` |
| 生成 V1 | `spa.SetSettleItemSetGenerate`（及 test/util 变体） |
| 生成 V2 | `spa.SetSettleItemSetV2Generate.sql` |
| 账房写 | `spa.SetRolling.sql` / `spa.SetCounterRolling.sql` |
| 一条龙写 | `spa.SetRollingV2.sql` |
| 表 | `Tables/dbo.eQueProcs.sql` · `eSettleItemSet.sql` · `eSettleItemSetV2.sql` |

---

## 6. 未展开（可下轮）

- ExecuteQueProcs 宿主（Windows 服务名 / 调度频率）  
- SetSettleItemSetGenerate 内部 RollType 展开算法  
- AgentSummary_DICJ / Poker / EastBet  
- CounterRolling_DICJ / OutSide  
