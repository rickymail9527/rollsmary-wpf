# Settlement 出粮 · 佣金设定地图（纯静态）

> 程序集：`RollsMary.Settlement`  
> 承接：`eQueProcs佣金队列` · `SettleCommisionEnquiry-拆解` · `登录最小集与列表最小集对照`  
> 环境：干净库默认 **eSettle\* 行 = 0** → 列表空 = **E1**，不是模块坏了。

---

## 0. 总览：三条主链

```text
① 佣金设定（费率表）
   SETTLEITEMSETLST / V2 / Drink/Other
   → GetSettleItemSet* → eSettleItemSet (+Level)
   ← 转码后 Que：SETSETTLEITEMSET → Generate

② 出粮管理（月结发放清单）
   SETTLETRANLST / SETTLETRANCOMPLEXLST(_DICJ)
   → GetSettleTran / GetSettleTranComplexLst
   → eSettleTran (+Dtl/DtlSum；TryRun 影表)

③ 即出 / 薪资币种等
   SETTLEINSTANT* · SALARYSETTLEMENTLST · MonthEnd…
```

| FunctionCd | 版面（注释/Lang） | 主 SP | 主事实 |
|------------|-------------------|-------|--------|
| **SETTLEITEMSETLST** | 月结→佣金设定表 | **spq.GetSettleItemSet** | **eSettleItemSet** |
| SUNERP_SETTLEITEMSETLSTV2 | 佣金设定 V2（React 壳） | GetSettleItemSetV2 系 | **eSettleItemSetV2** |
| **SETTLECOMMISIONENQUIRY** | 查询佣金设定（Enquiry） | GetSettleItemSetSummary_ByAgentCodeIn | eSettleItemSet |
| **SETTLETRANLST** | 出粮管理 | **spq.GetSettleTran** | **eSettleTran** |
| **SETTLETRANCOMPLEXLST** | 综合出粮管理 | **spq.GetSettleTranComplexLst** | eSettleTran 族 |
| SETTLETRANCOMPLEXLST_DICJ | 综合出粮 DICJ | 同上族 | 同上 + HKD/裁剪 |
| SETTLEINSTANT / V2 / V3 | 即出结佣 | GetSettleInstant* | 即出设定/流水 |
| SETTLEINSTANTMANAGEMENT | 即出管理 | GetSettleInstantCommSetLst | 即出佣金设定 |
| SALARYSETTLEMENTLST | 薪资/结算币相关 | GetSettlementCurrLst | 结算币列表 |
| SETTLELOCATIONPERIODDTL | 地点期 | GetSettleLocationPeriod | mSettlePeriod 相关 |

Pit 出粮跳转：`PITREQUESTLST` 的 **PAYCOMM** → `SettleTranComplexLst`（见 Pit 文档）。

---

## 1. 佣金设定 SETTLEITEMSETLST

### 1.1 链

```text
菜单 SETTLEITEMSETLST
  → SettleItemSetLstViewModel
  → SearchPanel：公司/期/码种/币/类型 I|D/状态/代理…
  → GetSettleItemSet(GetSettleItemSetRt)
  → spq.GetSettleItemSet
  → 默认表 + 个人表两套 DataList
  → 详情 SETTLEITEMSETDTL / 酒水设定等
```

### 1.2 SP 要点（注释）

```text
Caution: mAgent, mSettlePeriod, mChip, mRollType, mCompany, mUsr, eSettleItemSet
pType: I=Individual, D=Default
pStatus: O / C
```

| 依赖 | 作用 |
|------|------|
| **eSettleItemSet** | 费率主事实（Type I/D/OD 等） |
| eSettleItemSetLevel | 层级 |
| mAgent | 代理过滤 |
| mSettlePeriod | 期（YearMth） |
| mChip / mRollType | 码种/转码类型维 |
| mCompany / mUsr | 公司与操作者 |

### 1.3 与队列的关系

```text
转码成功
  → 可能 SetQueProcs('SETSETTLEITEMSET')
  → ExecuteQueProcs → spa.SetSettleItemSetGenerate
  → 写入 eSettleItemSet
  → 本列表 / Enquiry 才可能非空
```

干净环境：无转码 + 无 Queue + 无 Type=D 模板 → **设定表空（E1 / Q\* / G\*)**。

### 1.4 必挂 SI1–SI7

| 码 | 条件 |
|----|------|
| SI1 | eSettleItemSet 空 |
| SI2 | YearMth / Comp / Cage 与数据 Effect 期不符 |
| SI3 | pType I/D 与查询错位 |
| SI4 | 代理/线组滤光 |
| SI5 | 菜单未授权 SETTLEITEMSETLST |
| SI6 | V2 菜单走 React，主库 V1 有数仍可能「另一壳」 |
| SI7 | Generate 未跑（队列 O） |

---

## 2. 出粮 SETTLETRANLST / COMPLEX

### 2.1 链

```text
SETTLETRANLST
  → SettleTranLstViewModel
  → 期列表 GetSettleLocationPeriod(LineGrp, LocationGrp)
  → LoadData → GetSettleTran(YearMth, Line, Agent, Paid…, Status, ShowType, 分页)
  → spq.GetSettleTran  （版面注释：出糧管理、綜合出糧管理）
  → 打印 rSalarySummary 等报表

SETTLETRANCOMPLEXLST
  → GetSettleTranComplexLst（综合；可 TryRun）
  → 事实仍围绕 eSettleTran / Dtl / DtlSum
  → 外线团隐藏逻辑（注释：R/外OW 历史月份）
```

### 2.2 主事实与旁表

| 表 | 角色 |
|----|------|
| **eSettleTran** | 出粮单头（年月、代理、佣金/酒水分项、支付状态…） |
| eSettleTranDtl / DtlSum | 明细与汇总 |
| eSettleTran*_TryRun | 试算影表（Complex pIsTryRun） |
| mSettlePeriod | 结算期 |
| 联查（SP 内） | eBFTran、eIOUTran 等 BF/贷 侧余额概念 |

ShowType 注释：**BFExp / NoComm / HaveComm** — 过滤「有无佣金/费用」类视图。

### 2.3 空库 / 干净环境

| 现象 | 因 |
|------|-----|
| 列表 0 行 | **无 eSettleTran 行（E1）** — 月结跑批未做 |
| 有转码无出粮 | 出粮是**另流程**生成 eSettleTran，不是自动等于 eRoll |
| 有设定无出粮 | eSettleItemSet ≠ eSettleTran |
| 期下拉空 | GetSettleLocationPeriod / mSettlePeriod 空 |

### 2.4 必挂 ST1–ST8

| 码 | 条件 |
|----|------|
| ST1 | eSettleTran 空 |
| ST2 | YearMth 与数据不符（空串时 SP 取当前班次年月） |
| ST3 | LineGrp / Location / 支付公司滤光 |
| ST4 | Status / ShowType 滤光 |
| ST5 | 外线隐藏规则（Complex） |
| ST6 | 菜单未授权 |
| ST7 | TryRun 与正式表看错 |
| ST8 | 打印链路报表参数缺 Agent/YearMth |

---

## 3. 即出 SETTLEINSTANT 族（简表）

| FunctionCd | 说明 |
|------------|------|
| SETTLEINSTANT / V2 / V3 | 即出结佣 UI（多版本并存） |
| SETTLEINSTANTMANAGEMENT | 即出佣金设定列表 GetSettleInstantCommSetLst |
| SETTLEINSTANTSETLST / CARDSET | 即出相关设定 |
| SETTLETRANINSTANTLST | 即出流水列表 |

与月结出粮 **并行**：即出看即时佣金流；月结看 eSettleTran 月度。干净库两者均可空。

---

## 4. 与其它模块的数据依赖

```text
eRollTran 转码事实
    │ 佣金计算依据（概念）
    ▼
eSettleItemSet 费率（设定 / Generate）
    │
    ▼ 月结批处理（本仓有大量 SetMthEnd* SP，不在此展开）
eSettleTran 出粮单
    │
    ▼ 出粮管理 UI / 薪资 PDF
```

| 只有… | 出粮列表 | 设定列表 | 转码列表 |
|-------|----------|----------|----------|
| eRoll | 空 | 空（除非已 Gen） | 可能有 |
| eSettleItemSet | 空 | 可能有 | 无关 |
| eSettleTran | 可能有 | 无关 | 无关 |
| 全空（干净） | 空 | 空 | 空 |

---

## 5. 统一判决口诀

| 现象 | 先判 |
|------|------|
| 佣金设定空 | SI1 / Q2（队列）/ G*（Generate） |
| 出粮管理空 | ST1；别怪转码有数 |
| 转码有、设定无 | 无 Queue 或未触发 SETTLEITEMSET |
| 设定有、出粮无 | 未跑月结生成 eSettleTran |
| 综合出粮有、普通无 | ShowType/过滤/Complex 专表差异 |
| DICJ 综合出粮 | SETTLETRANCOMPLEXLST_DICJ + 全局 HKD |

---

## 6. VERIFY（有库）

```sql
-- 结构
SELECT OBJECT_ID('dbo.eSettleTran'), OBJECT_ID('dbo.eSettleItemSet'),
       OBJECT_ID('dbo.eSettleTranDtl'), OBJECT_ID('spq.GetSettleTran');

-- 行数（干净库期望 0）
SELECT COUNT(*) AS settle_tran FROM eSettleTran;
SELECT COUNT(*) AS settle_item FROM eSettleItemSet;
SELECT COUNT(*) AS settle_item_od FROM eSettleItemSet WHERE wType = 'OD';

-- 队列
SELECT wStatus, COUNT(*) FROM eQueProcs
WHERE wProcsType = 'SETSETTLEITEMSET' GROUP BY wStatus;
```

---

## 7. 源码锚点

| 项 | 路径 |
|----|------|
| 出粮列表 | `SettleTranLstViewModel.cs` · `SettleTranComplexLstViewModel.cs` |
| 设定列表 | `SettleItemSetLstViewModel.cs` |
| V2 React 壳 | `SettleItemSetLstV2ViewModel.cs` |
| SP | `spq.GetSettleTran.sql` · `spq.GetSettleTranComplexLst.sql` · `spq.GetSettleItemSet.sql` |
| Generate | `spa.SetSettleItemSetGenerate.sql` · Que 宿主文档 |
| Enquiry 查询 | `SettleCommisionEnquiry-拆解.md` |

---

## 8. 未展开

- 月结批 `SetMthEnd*` 全状态机  
- 即出 V2/V3 差异细表  
- 酒水/其它设定 Drink/Other 全图  
- 薪资 PDF 参数字典  

---

## 9. STOP

- 干净库出粮/设定为空 = **E1 预期**。  
- 不要用「转码有数」推断「出粮应有数」。  
