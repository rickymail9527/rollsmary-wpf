# GetRollEnq（转码查询）：表级字典 + 空库必挂（纯静态）

> 源：`spq.GetRollEnq.sql`（~483 行）  
> UI：`RollingEnquiryViewModel.LoadData` → 参数映射见 `技能/转码查询UI到SP对照.md`

---

## 1. 这条链在脊柱的位置

```text
登录成功 + 菜单有 ROLLINGENQUIRY
  → 用户选公司/厅柜/日期/代理/勾选
  → GetRollEnq
  → 结果 wRecType = H（头）/ D（明细）
```

**静态前提：** 登录与菜单已过；本文件只回答「为什么列表仍 0 行」。

---

## 2. 参数（过滤旋钮）

| 参数 | 静态含义 | 空/极端 |
|------|----------|---------|
| `@pCompNo` | 逗号多公司 → `@sCompList` | 空列表 → 后面 INNER 公司必 0 |
| `@pCageCodeIn` | 多厅柜 → `#sCageList` | 空 → INNER 厅柜 0 |
| `@pFromDate/@pToDate` 或 `@pYearMth` | 时间范围 | 与事实表无交集 → 0 |
| `@pAgentCodeIn` | 单代理；空=不限（仍受 level 逻辑） | |
| `@pLineGrp` | UI 来自 **LoginInfo** | 过窄滤光 |
| `@pRollingAmt` | UI 已 ×10000 | 过大 → 0 |
| `@pExcludePropsChipAcct` | Y 排除柴户（读 mSysTable 码） | 仅有柴户时 0 |
| `@pIncludeDownAgent` / Level | 下线/层级 | 走 Grp 另一路径 |
| `@pIncludeProgramRolling` 等 | 段开关 | 改结果集构成 |

---

## 3. 表级数据字典（主路径）

### 3.1 参数与主数据

| 表/对象 | 作用 | 空时 |
|---------|------|------|
| **mCompany** | 校验/填充所选公司 | 选了不存在的 Comp → 无公司维 |
| **mSysTable** | `PROPS_CHIP_ACCT` / `PROPS_CHIP_ACCT_SCMV3` | 柴户排除逻辑弱化/异常 |
| **mAgent** | 代理名、属性 | 事实有、代理维缺则显示差 |
| **mAgentLevel** | 上下线层级 | 层级查询/下线 0 |
| **mAgentExt** | 扩展 | LEFT，可空 |

### 3.2 转码事实（核心，INNER）

| 表 | 作用 |
|----|------|
| **eRollTran** | 转码头 |
| **eRollTranDtl** | 转码明细（代理/公司/厅柜/金额日） |
| **eRollTranDtlRatio** | 比例/份额行 |

路径上对明细是 **inner Join** 三件套 + **inner** 公司临时表 + **inner** 厅柜临时表 + **inner** AgentLevel 临时表。  
任一维无匹配 → **整段 0 行**。

### 3.3 归档路径

| 对象 | 作用 |
|------|------|
| **arch.vwRollTran** / **vwRollTranDtl** / **vwRollTranDtlRatio** | 历史段同样结构 |

查旧期间走 arch；空归档 + 只查旧年月 → 0。

### 3.4 跨库（支线）

| 对象 | 库 | 作用 |
|------|-----|------|
| **TelebetTran** + **TelebetTranPlayTypeInfo** | **SUNERP** | E 城码 BE A/B 等特殊 |
| **eBPlayTran** / **eBPlayTranAgent** | RM | 与 Telebet 关联 |

主转码 INNER 在 RM 的 eRoll*；SUNERP 多为 **LEFT/#临时** 增强，**空 SUNERP 不一定整死主查询**，但部分玩法行会缺。

---

## 4. 静态数据流（简化）

```text
拆 Comp 列表、Cage 列表
  → 读柴户 SysTable
  → 建 #sTmpAgentLevel（mAgentLevel）
  → FROM eRollTranDtl
       INNER eRollTranDtlRatio
       INNER eRollTran
       INNER mAgent
       INNER #AgentLevel
       INNER #Company
       INNER #Cage
       LEFT  mAgentExt / Telebet 增强
  → 按日/月/金额/线组等再滤
  → 汇总 RollSum / 输出 H 与 D
```

---

## 5. 空库 / 仅结构 — 必挂清单

| # | 条件 | 静态后果 |
|---|------|----------|
| R1 | eRollTran / Dtl / Ratio **0 行** | **必 0**（E1 事实） |
| R2 | 有事实但 Comp/Cage **不在** UI 多选 | INNER 掉光 |
| R3 | 日期/年月与 Dtl 无交 | 0（E3） |
| R4 | mAgentLevel 空且路径要求 Level | 0 或层级模式废 |
| R5 | mAgent 空 | INNER agent 掉光 |
| R6 | arch 空 + 只查归档期 | 0 |
| R7 | ExcludePropsChip=Y 且只剩柴户 | 0 |
| R8 | RollingAmt 阈值过大 | 0 |
| R9 | 未选公司（pCompNoLst 空） | 0 |
| R10 | 登录 LineGrp 过窄 | 可能 0 |

**仅结构恢复 RollsMary：** R1 必中 → 转码菜单点了也是空表。  
**与登录无关：** 有 mUsr 不能推出 eRollTran 有数。

---

## 6. 空库推演剧本（三句话）

```text
剧本 A  全空库：登录都难（GetLoginInfo/ProcessLogin）→ 走不到 GetRollEnq
剧本 B  仅有登录+菜单数据，无 eRoll*：能进转码窗，查询必 0（R1）
剧本 C  有 eRoll* 但班次/选公司不对：能进窗，查询 0（R2/R3）
```

---

## 7. 一页判决

```text
转码 0 行
  1) 静态先问：eRollTranDtl 是否可能有数？（无备份 → 停）
  2) UI 是否选出了 Comp+Cage+日期？（对照转码 UI 技能）
  3) 是否误开柴户排除/金额阈值
  4) 才考虑 SUNERP Telebet 支线
```
