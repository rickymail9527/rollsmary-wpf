# SetRollingV2 状态机 · CounterRolling 对照（纯静态）

> 承接 [`ROLLCENTERDTL-Pit-码房提交门禁.md`](./ROLLCENTERDTL-Pit-码房提交门禁.md)。  
> 本册：一条龙写核心 **`spa.SetRollingV2`** 阶段/错误/写表/入队；与账房 **`COUNTERROLLING`** / **`spa.SetCounterRolling`** 对照。

---

## 0. 两套转码入口（先分清）

| 维度 | 一条龙 / 中心开数 | 账房转码 |
|------|-------------------|----------|
| FunctionCd | **ROLLCENTERDTL**（列表 ROLLCENTERLST） | **COUNTERROLLING** |
| 程序集 VM | `RollingCenterDtlViewModel` | `CounterRollingViewModel` |
| 主写 SP | **`spa.SetRollingV2`** | **`spa.SetCounterRolling`** → 内调 `SetTransferCentre?` + **`spa.SetRolling`** |
| 资金模型 | BatchGuid 中心 + **eRollingCentreDtl 资金源** + 多卡 | 单卡为主；现金/U/M/月息分金额；可 Transfer 试跑 |
| 列表读 | GetRollingCenterLst | **GetRollingTran**（厅柜卡流水） |
| Guid 类型 | CRL / BRL / TRL / TBR | 自有 Guid；Confirm 弹层 |
| 典型场景 | 开数、加彩、绑存卡/借贷源、Pit CHECKIN | 账房日常出码、KEY 拆资金、电投/B 数流 |

```text
「转码」≠ 单一画面
  账房 COUNTERROLLING  → eRollTran/Dtl 为主（可顺带资金转移）
  一条龙 ROLLCENTERDTL → eRollingCentre* + eRollTran* + 可选 SUNERP Pit
```

---

## 1. spa.SetRollingV2 总览

### 1.1 签名（概念）

```text
spa.SetRollingV2(
  @pMainCompNo,
  @pAgentCodeIn,
  @pBatchGuid,
  @pRollTranXml      OUTPUT,  -- Hdr
  @pRollTranDtlXml   OUTPUT,  -- Body 卡行
  @pPitTranXml,               -- 可选 Pit
  @pOpListXML,                -- 运营单
  @pErrCode OUTPUT,
  @pErrMsg  OUTPUT
)
```

版面注释：**转码管理 / 即出**；佣金生成已迁到 **eQueProcs**（不再同步 `SetSettleItemSetGenerate`）。

### 1.2 阶段流水（静态顺序）

源码分段注释与执行序：

```text
P0  OPENXML：Hdr / Body / Pit / OpList → #sDataSet_*
P1  检查 wGuid（操作超时 / 重复）
P2  检查 Zero Rolling
P3  修正 ShowType（B 数即出特判）
P4  检查 RollCombo（mRollCombo 组合计数）
P5  检查卡已存在（eRollTran Status=O 同 Agent+卡）
P6  组装资金源 #tmpSourceDtl（eRollingCentreDtl / Ratio / 现金泥码扑克）
P7  加彩类型校验（必须为加彩 等）
P8  资金组合 / SpecialRatioCheck
P9  建 #tmpRollTran / Dtl / Ratio / BPlay / Foreign / Operate
P10 BEGIN TRAN
P11 spa.SetRollTran          → eRollTran
P12 （可选）SUNERP ProgramCentreDtl
P13 spa.SetRollTranDtlSection
P14 循环 spa.SetRollTranDtl  → eRollTranDtl
P15 写 eRollTranDtlOperate / DtlIOU / DtlRatio…
P16 spa.SetProcessRollingCentre  → 回写中心头/明细/比例
P17 （有 Pit）SUNERP SetPitTran + 条件完成 SetPitTranRequest
P18 佣金：不足则 spa.SetQueProcs 'SETSETTLEITEMSET'
P19 spa.SetQueProcsRecalRollDay
P20 COMMIT / CATCH→ROLLBACK + WriteErrorLog
```

### 1.3 错误码字典（本 SP 显式）

| Code | 消息（节选） | 阶段 | 演示含义 |
|------|--------------|------|----------|
| **1** | 操作超时 | P1 Guid | 重复提交 / Token |
| **1** | Zero Rolling not allowed | P2 | 0 转码 |
| **3** | 转码组合不存在 (Agent,Play,Chip,Curr,Show) | P4 | **mRollCombo** 缺行 |
| **4** | 转码卡已存在 | P5 | 同卡已 O 开 |
| **4** | 转码类型不正确, 必须为加彩 | P7 | 资金源场景类型错 |
| **4** | 资金组合不正确 | P8 | Ratio/源不匹配 |
| **9** | 转码失败 | 早段通用 | |
| **子 SP** | SetRollTran / SetRollTranDtl / SetProcessRollingCentre / SUNERP 回传 | P11+ | 透传 |
| **999** | CATCH 拼接系统错误 | 任意 | 需看 error log |

### 1.4 写表 / 跨库（成功路径）

| 对象 | 库 | 角色 |
|------|-----|------|
| **eRollTran** | Rollsmary | 卡头 |
| **eRollTranDtl** | 同上 | 本次转码明细 |
| **eRollTranDtlRatio** | 同上 | 资金类型比例 |
| eRollTranDtlOperate / Foreign / BPlay / IOU / Section | 同上 | 附属 |
| **eRollingCentre / Dtl / Ratio**（经 SetProcessRollingCentre） | 同上 | 中心回写，ROLLING 行入 Dtl |
| **eQueProcs**（SETSETTLEITEMSET） | 同上 | **异步**佣金设定生成 |
| RecalRollDay 队列 | 同上 | 日滚重算 |
| **PitTran / PitTranRequest** | **SUNERP** | 有 Pit XML 时更新；金额对齐且 ShowType=A 可把请求置 **C** |
| ProgramCentre* | **SUNERP** | 一配一等 Program |

### 1.5 佣金入队（关键）

```text
若当前 Chip/Play/Curr/Comp/Cage/线组 下 eSettleItemSet(OD) 数量
   与本次 RollType 数不一致
→ spa.SetQueProcs('SETSETTLEITEMSET', XML…)
→ 后台再生成 eSettleItemSet / V2 相关
→ 另 SetQueProcsRecalRollDay(Agent, 日期, Comp, Cage)
```

**静态含义：** 转码「成功」≠ 佣金表立刻有行；演示月结佣金查询仍可能空，要等队列或手工设定（见 Enquiry 月结拆解）。

### 1.6 必挂 SV1–SV10

| 码 | 条件 |
|----|------|
| SV1 | Guid 冲突 / 超时 |
| SV2 | Rolling=0 |
| SV3 | mRollCombo 无匹配 |
| SV4 | 卡已 O 开 |
| SV5 | 非加彩场景却带加彩源 |
| SV6 | 资金组合 / Ratio 错 |
| SV7 | SetRollTran/Dtl 失败 |
| SV8 | SetProcessRollingCentre 失败 |
| SV9 | SUNERP Pit/Program 失败（有跨库块时） |
| SV10 | QueProcs 入队失败（较少挡主事务，视 ErrCode） |

---

## 2. COUNTERROLLING（账房转码）

### 2.1 链

```text
菜单 COUNTERROLLING
  → CounterRollingViewModel
  → SearchPanel + 代理/卡
  → LoadData → GetRollingTran（厅柜转码列表）
  → 录入：出码类、金额 或 KEY 拆分（Cash/U/M/CIOU/月息）
  → Before_SaveCommand
  → 路径 A：ERollTranRecordInsertXML（部分流）
  → 路径 B：SetCounterRolling(pTryRun='Y')
       → 若含资金转移：弹 PopupTransferCentre → pTryRun='N' 确认
  → 成功后 SMS / 跟进 / 小票
```

注释：`spa.SetCounterRolling` 版面 = **账房转码**；内部：

```text
可选 spa.SetTransferCentre  （pIsTransfer）
→ spa.SetRolling            （非 SetRollingV2）
→ 返回 RollTranRID / DtlRID
```

### 2.2 Before_Save 门禁（客户端）

| # | 条件 |
|---|------|
| C1 | 代理必填 |
| C2 | 电投 KEY 记录不可加彩（TelbSession + ShowType=KEY） |
| C3 | 出码类 wRollCombo 必填 |
| C4 | 结算货币（可见时） |
| C5 | LoginInfo.**wNotForRolling=Y** → 整功能禁用 |
| C6 | 月息转码 与 本地股本 **不可同时 Y** |
| C7 | KEY 模式：各资金分项全 0；或普通模式金额 0 → 无转码 |
| C8 | 可见玩法时 PlayType 必填 |
| C9 | 有借贷/月息现金等时 IOURefNo 空 → 确认框 |
| C10 | Telebet 会话占用 / BPlay 单号 / 币种不一致 |
| C11 | 转后日/总额变负 → 警告确认 |
| C12 | 中国代理国籍省市（排除运营/海外/电投） |
| C13 | 现金进码/个人化「转码前通知」确认框 |

### 2.3 与一条龙差异（判决）

| 问题 | 先看 |
|------|------|
| 账房能转、一条龙不能开 | 缺 **中心资金源 / BatchGuid / 出码人证件**，不是缺 eRoll |
| 一条龙能开、账房灰 | **wNotForRolling** 或 菜单 COUNTERROLLING 权限 |
| 两边都报组合不存在 | **mRollCombo** 主数据 |
| 佣金/月结仍空 | **eQueProcs / eSettleItemSet**，两边转码后都可能延迟 |
| Pit 开数失败 | SetRollingV2 的 **SUNERP** 段，账房路径通常不走 |

### 2.4 必挂 CRW1–CRW7

| 码 | 条件 |
|----|------|
| CRW1 | 代理/出码类/金额门禁 |
| CRW2 | wNotForRolling |
| CRW3 | 月息+本地股本双开 |
| CRW4 | Telebet/BPlay 上下文错 |
| CRW5 | SetCounterRolling / SetRolling 失败 |
| CRW6 | Transfer 试跑取消（pTryRun 未确认） |
| CRW7 | 菜单或 Action 未授权 |

---

## 3. 写路径对照图

```text
                    ┌─ COUNTERROLLING
                    │    Before_Save (C*)
                    │    SetCounterRolling ──► SetTransferCentre?
                    │                      └► spa.SetRolling
                    │                           └► eRollTran/Dtl…
用户「做出码」─────┤
                    │
                    └─ ROLLCENTERDTL
                         Save_Checking (S*)
                         SetRollingV2 ──► SetRollTran / Dtl / …
                                      ├► SetProcessRollingCentre
                                      ├► SUNERP Pit? Program?
                                      └► SetQueProcs 佣金/日滚
```

### 3.1 共享事实

- 最终转码流水都落在 **eRollTran + eRollTranDtl**（Enquiry 转码查询同源）。  
- 出码组合都依赖 **mRollCombo**（及 Login 预载的 SysInfo.RollCombo）。  
- 班次/厅柜/期：一条龙在 Hdr 用 LoginInfo；账房同样吃 LoginInfo。

### 3.2 仅一条龙

- BatchGuid、资金源类型桶、SetProcessRollingCentre  
- 出码人+证件强制（OP#40127）  
- 多卡 CardList 一次批  
- Pit 请求闭环  

### 3.3 仅账房

- wNotForRolling 总闸  
- KEY 金额拆分 UI  
- SetCounterRolling **pTryRun 双阶段**（先试跑出 Transfer 预览）  
- 与电投/BPlay/外部客转码流深度耦合  

---

## 4. 演示数据最小集（按目标）

| 目标 | 最小数据 |
|------|----------|
| 账房转一笔普通码 | mAgent + mRollCombo + 卡号规则 + 班次；写 eRollTran* |
| 账房 KEY 拆资金 | 同上 + 可引用的 IOU/月息上下文 |
| 一条龙列表有行 | eRollingCentre 头 |
| 一条龙开数保存 | 头 + **Dtl 资金源** 或 Ratio + 卡转码合计对齐 + 出码人证件 + Combo |
| 转码 Enquiry 有数 | eRollTran/Dtl 有行即可（账房或一条龙成功后） |
| 月结佣金有设定 | Que 跑完或 eSettleItemSet 有 OD 行 |
| Pit 请求完成 | SUNERP 请求 + 转码金额对齐 ShowType=A |

---

## 5. VERIFY（有库）

```sql
-- 组合
SELECT TOP 20 * FROM mRollCombo;  -- 按 Comp/Location/Play/Chip/Curr/Show

-- 转码结果
SELECT TOP 20 wTranNo, wAgentCodeIn, wCardCode, wStatus, wCurrCode
FROM eRollTran ORDER BY wUpdDt DESC;
SELECT TOP 20 wTranNo, wRolling, wSetType, wDate, wShift
FROM eRollTranDtl ORDER BY wUpdDt DESC;

-- 一条龙中心
SELECT wBatchGuid, wType, wAmount, wStatus FROM eRollingCentreDtl
WHERE wType IN ('ROLLING','CASH','ECHIP_B','EIOU') ORDER BY wCurDateTime DESC;

-- 佣金队列/设定（表名以环境为准）
SELECT TOP 20 * FROM eQueProcs WHERE /* Type 含 SETTLE 或类似 */ 1=1 ORDER BY 1 DESC;
SELECT COUNT(*) FROM eSettleItemSet WHERE wType = 'OD';
```

---

## 6. 源码锚点

| 项 | 路径 |
|----|------|
| SetRollingV2 | `DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetRollingV2.sql`（~3.5k 行） |
| SetCounterRolling | `spa.SetCounterRolling.sql` |
| SetRolling / SetRollTran* | 同目录 spa.* |
| 详情保存 | `RollingCenterDtlViewModel.SaveData` → SetRollingV2 |
| 账房保存 | `CounterRollingViewModel` → SetCounterRollingAsync / ERollTranRecordInsertXML |
| FunctionCd | COUNTERROLLING / ROLLCENTERDTL |

---

## 7. 未展开（可下轮）

- **spa.SetRolling** 与 SetRollingV2 逐段 diff  
- eQueProcs 消费端与 eSettleItemSetV2 字段  
- CounterRolling_DICJ / CounterRollOutSide  
- AgentSummary_DICJ / Poker 中心  
- EastBet 报文字典  
