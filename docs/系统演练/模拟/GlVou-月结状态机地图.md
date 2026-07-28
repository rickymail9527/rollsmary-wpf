# GlVou 凭证 · 月结状态机地图（纯静态）

> 承接：[`Accounting-报表FunctionCd地图.md`](./Accounting-报表FunctionCd地图.md) · Settlement 出粮 · CallExeProcs（SETMTHENDINFO）  
> **两套「月结/会计」不要混：**  
> 1) **总账凭证** — `RollexAcct` / GlVou* / GlBalance（会计库）  
> 2) **业务月结佣金** — `spa.SetMthEndInfo` / eSettle*（RollsMary 主库）  
> 环境：干净库 **GlVou=0、eSettle*=0** → 空列表 = **E1 / GV\***，不是模块坏了。

---

## 0. 总览：两条竖井

```text
① 总账凭证（Accounting UI）
   VOULST → VOUDTL
   → spa.GlVouCUD (XML 头+分录+图)
   → GlVou / GlVouDtl / GlVouImage
   → spa.BalUpdate → GlBalance（科目余额）
   → 复核 spa.SetVoucherReviewStatus (wIsReviewed)

② 业务月结（Settlement / 查数易 / Job）
   出粮/月结入口 或 API
   → spa.SetMthEndInfo (可 Preview / TryRun / 落表)
   或 SetQueProcs('SETMTHENDINFO') → Queue → ExecuteQueProcs
   → eSettleTran 族 / 试算影表
   （与 GlVou 无强制同事务）
```

| 域 | 程序集 / 库感 | 主表 | 主 SP |
|----|---------------|------|-------|
| 总账 | `RollsMary.Accounting` · **RollexAcct.Db** | **GlVou** · GlVouDtl · GlCoa · **GlBalance** | **GlVouCUD** · GlCoaCUD · BalUpdate |
| 业务月结 | `RollsMary.Settlement` · RollsMary 主库 | eSettle\* · MthEnd 工作表 | **SetMthEndInfo** · GetMthEnd\* |
| 月结调整报 | MONTHENDADJUST | 汇率/调整检查 | 导出报表 |

源控：`DB-Source Control` 主路径未必含 Gl\* 全量；**完整 DDL/SP 在 `RollsMary/RollexAcct.Db/`**。部署会计 UI 需会计 Catalog 对齐连接串。

---

## 1. 凭证状态机（GlVou）

### 1.1 表头 · 分录 · 图

| 表 | 关键列 |
|----|----------|
| **GlVou** | wVouId · wVouPrefix · **wVouYearMth** · wVouNo · wVouDate · wRemark · **wIsReviewed** · wReviewUpdBy · wLocationGrp |
| **GlVouDtl** | wVouDtlId · wCompNo · wDeptCode · **wAcctCode** · **wBalType** (D/C) · wVouAmt · wCurrCode · wCurrRate · **wVouAmtMain** · wEventCode · wIsAutoGen |
| **GlVouImage** | 附件图 |
| **GlCoa** | 科目树；wAcctGrp · wEffectYearMth/Expire · wNormBal |
| **GlBalance** | 按 YearMth×公司×部门×科目×币 累计 |
| **VouPrefix** | 凭证字前缀 |
| **SysPeriod** | 会计期间起止（结构存在） |

### 1.2 UI 动作 → RecordState

| UI 动作 | 头 `wRecordState` | 分录 |
|---------|-------------------|------|
| 新增保存 INSERT | **0**（Insert） | 新行 0 |
| 编辑保存 EDIT | **1**（Update） | 改 1 / 删行 2 |
| 删除凭证 DELETE/DELETEVOU | **2**（Delete） | 全部拉齐后标 2 |
| 复核 REVIEW | 不走 CUD | **SetVoucherReviewStatus** → wIsReviewed='Y' |

```text
RealSaveData
  校验分录：AcctCode 非空 · CompNo≥0 · CurrCode 非空
  → GlVouCUD(pGlVouLst, pGlVouDtlLst, pGlVouImageList)
  成功 → 关页

REVIEW
  要求 UpdateUser ≠ 原 wUpdBy（不可自复核）
  → SetVoucherReviewStatus(RowID, 'Y')
```

### 1.3 GlVouCUD 内行为（摘要）

```text
头 RecordState:
  0 → INSERT GlVou
  1 → UPDATE GlVou
  2 → DELETE GlVou

分录 RecordState:
  0 → INSERT GlVouDtl + BalUpdate('add', YearMth, Comp, Acct, …)
  1 → BalUpdate('delete', 旧) + BalUpdate('add', 新) + UPDATE 分录
  2 → BalUpdate('delete') + DELETE 分录
```

| 概念 | 含义 |
|------|------|
| **wBalType** | **D**=借 · **C**=贷 |
| **wVouAmtMain** | 本位金额（常按汇率折） |
| **BalUpdate** | 维护 **GlBalance** 期余额；删改凭证必须回滚余额 |
| 借贷平衡 UI | `ReloadAndCheckSumDataGrid` 算借贷合计；**Before_Save 硬拦代码多已注释** → 依赖业务习惯/其它入口，干净演练勿假设「不平衡必失败」 |

### 1.4 凭证生命周期（逻辑）

```text
[无行] --INSERT CUD--> [草稿/已存 wIsReviewed≠Y]
        |                    |
        | EDIT CUD           | REVIEW（他人）
        v                    v
     [已改]            [已复核 wIsReviewed=Y]
        |
     DELETE CUD
        v
     [删除 + 余额回滚]
```

列表：`VOULST` → `GetVouList`(YearMth / VouId / VouNo / LocationGrp)。  
科目：`CHARTOFACC` → `GetGlCoaLst` / `GlCoaCUD`；凭证行科目选项 `GetCOAOptions(YearMth)`。

---

## 2. 业务月结状态机（SetMthEndInfo）

### 2.1 与总账的关系

| | 总账 GlVou | 业务月结 SetMthEndInfo |
|--|------------|------------------------|
| 目的 | 会计分录/余额 | 代理佣金/消费/转码月结汇总与出粮素材 |
| 库 | 会计 Catalog | **RollsMary 主库** |
| 失败互不影响 | 凭证空仍可有转码 | 月结空 ≠ 凭证坏 |

### 2.2 参数语义（SPA 注释）

| 参数 | 值 | 含义 |
|------|-----|------|
| **pYearMth** | yyyyMM | 结算期 |
| **pTranType** | H / D / '' | H=主路径汇总感；D=消费等 |
| **pIsSummary** | Y/N | H 时是否汇总 |
| **pCreateRec** | **Y**=落表 · **N**=Preview | 预览 vs 写 eSettle\* 等 |
| **pTryRunMode** | **0**=正式 · **1**=TryRun | 1 可写 TryRun 影表（消费 SMS 等） |
| **pLocationGrp** | '' / 场 / **ALL** | 单场 vs 综合月结 |
| **pCurrFxRateLst** | XML | 月结汇率表 |
| pAgentCodeIn / LineGrp | 过滤 | 单代理/线 |

### 2.3 调用路径

```text
A) 同步
   SettlementInfo.SetMthEndInfo → spa.SetMthEndInfo(...)

B) 异步队列
   SetQueProcs('SETMTHENDINFO', XML)
   → eQueProcs O
   → CallExeProcs → ExecuteQueProcs（无 SMS 扩展 case → 仅 SP）
   → SetMthEndInfo 实体逻辑（见 SetQueProcs 分支）

C) 其它
   WebApiInfo / 查数易 / DailyTryRunMthEnd 等入口亦调 SetMthEndInfo
```

### 2.4 逻辑阶段（概念）

```text
[有转码 eRoll / 消费 / 设定]
        │
        ▼ pCreateRec=N
   Preview 结果集（不落或少落）
        │
        ▼ pCreateRec=Y, TryRun=0
   正式写月结/出粮相关事实（eSettleTran 等，视参数）
        │
        ▼ TryRun=1
   试算路径 → *_TryRun 影表 / SMS 试算
        │
        ▼ 出粮 UI SETTLETRAN*
   列表读 eSettleTran（见 Settlement 地图）
```

**MONTHENDADJUST**（`MonthEndAdjustViewModel`）：偏 **汇率/调整检查与导出**，不是 GlVou 录入；FunctionCd=`MONTHENDADJUST`。

**队列类型 `SETMTHENDINFO`**：见 CallExeProcs 类型表 §2.1；干净环境无 Queue → 异步月结堆 **O**。

---

## 3. 交叉判决

| 现象 | 先判 |
|------|------|
| VOULST 空 | **E1** GlVou 0；或连错会计库 |
| 科目树空 | GlCoa 0 → 凭证无法录 |
| 保存失败无科目/公司/币 | UI 校验 GV3 |
| 复核按钮灰/失败 | 已复核 或 **自复核**（UpdBy 相同） |
| BS/PL 全 0 | 无凭证或无余额期；非转码 |
| 出粮空但凭证有 | **正常分离**；出粮看 eSettle\* + 月结 |
| 月结 Preview 有、正式无 | pCreateRec=N 或未跑正式 |
| 异步月结不落 | SETMTHENDINFO 堆 O（QE1） |

---

## 4. 干净环境必挂 GV1–GV10

| 码 | 条件 | 现象 |
|----|------|------|
| **GV1** | 无会计库 / 连接错 | Gl\* 对象不存在 |
| **GV2** | GlVou=0 | VOULST 空 E1 |
| **GV3** | GlCoa=0 | 无法选科目 |
| **GV4** | 分录缺 Acct/Comp/Curr | 保存 Caution |
| **GV5** | 自复核 | msgReviewDifUpdby |
| **GV6** | BalUpdate 失败 | 凭证与余额不一致 |
| **GV7** | 混查主库 eSettle 与 GlVou | 误判模块 |
| **GV8** | SetMthEndInfo 无转码/设定输入 | 月结结果空 |
| **GV9** | SETMTHENDINFO 队列未消费 | 异步不落 |
| **GV10** | TryRun 与正式表混淆 | 出粮仍空 |

```text
判决序：
  1) 问的是「凭证」还是「出粮/佣金月结」？
  2) 凭证 → 会计库 GlVou / GlCoa / 连接
  3) 出粮 → eSettle* + SetMthEnd / Que
  4) 两者皆空在干净库 = 双 E1 预期
```

---

## 5. VERIFY（有库 · 分 Catalog）

```sql
-- === 会计库（名以连接为准）===
SELECT OBJECT_ID('dbo.GlVou'), OBJECT_ID('dbo.GlVouDtl'),
       OBJECT_ID('dbo.GlCoa'), OBJECT_ID('dbo.GlBalance'),
       OBJECT_ID('spa.GlVouCUD'), OBJECT_ID('spa.BalUpdate'),
       OBJECT_ID('spa.SetVoucherReviewStatus');

SELECT COUNT(*) AS gl_vou FROM GlVou;
SELECT COUNT(*) AS gl_coa FROM GlCoa;
SELECT COUNT(*) AS gl_bal FROM GlBalance;

-- === 主库业务月结 ===
SELECT OBJECT_ID('spa.SetMthEndInfo'), OBJECT_ID('spq.GetMthEndInfo');
SELECT wProcsType, wStatus, COUNT(*) 
FROM eQueProcs WHERE wProcsType='SETMTHENDINFO' GROUP BY wProcsType, wStatus;
SELECT COUNT(*) AS settle_tran FROM eSettleTran;  -- 见 Settlement 地图
```

---

## 6. 源码锚点

| 项 | 路径 |
|----|------|
| 凭证列表/详情 | `RollsMary.Accounting/…/VouLstViewModel` · `VouDtlViewModel` |
| CUD / 复核 | `RollexAcct.Db/spa/GlVouCUD.sql` · `SetVoucherReviewStatus.sql` |
| 表 | `RollexAcct.Db/dbo/GlVou.sql` · GlVouDtl · GlCoa · GlBalance |
| 余额 | `spa.BalUpdate` / BalUpdateProcess |
| 业务月结 | `spa.SetMthEndInfo.sql` · `SettlementInfo.SetMthEndInfo` |
| 月结入队 | SetQueProcs **SETMTHENDINFO** · CallExeProcs 类型表 |
| 月结调整 UI | `Settlement/…/MonthEndAdjustViewModel` |
| 出粮 | Settlement出粮与佣金设定地图 |

---

## 7. 未展开 / 已另册

- ✅ **BalUpdate 借贷方向 · BS/P&L · CreateRec/TryRun/Location 早退** → [`BalUpdate-SetMthEnd分支地图.md`](./BalUpdate-SetMthEnd分支地图.md)  
- SetMthEndInfo 内积分/消费 step 01–12 全公式（非离线阻塞）  
- 自动分录 EventCode 字典  
- 会计过账 GlPost 批处理 · GlHistm 全公式  

---

## 8. STOP

- **GlVou ≠ 出粮 eSettle；空可以同时为真。**  
- **RecordState 0/1/2 = I/U/D**，不是业务审批流状态机。  
- 复核是 **wIsReviewed**，与借贷平衡分开。  
- 干净库空 = **E1**；不宣称 L5。  
