# Rolling（转码/一条龙）深潜

> 程序集：`RollsMary.Rolling/` · 服务端：`RollsMary.Wcf/Services/RollingService.svc`  
> 状态机 SP：`spa.SetRollingV2`(~3.5k 行) · `spa.SetRolling`(~1.9k 行) · `spa.SetCounterRolling`  
> 列表 SP：`spq.GetRollingCenterLst` · `spq.GetRollEnq` · `spq.GetRollingTran`  
> 抽象摘要：Rolling 是贵宾厅系统的**核心业务引擎**——把所有「出码/转码」操作的写入、查询、资金源管理、佣金触发统一在一套画面与 SP 管道里。

---

## 1. 概述与边界

### 1.1 业务语义

| 术语 | 英文 | 含义 |
|------|------|------|
| 转码 | Rolling | 代理给客户「出码」的流水记录——客户拿现金/存卡/借贷换取赌场筹码 |
| 一条龙 | Rolling Centre | 集中管理同一批次的多卡转码与多种资金源（现金+存卡+借贷…），常伴随台桌请求 |
| 账房转码 | Counter Rolling | 柜员在账房面板单独出码——金额拆分、KEY 码、电投/B 数联动 |
| 台桌请求 | Pit Request | 台面通过 SUNERP 发起开数/加彩/存提请求，码房或一条龙面板接单 |
| 佣金设定 | Settle Item Set | 每条转码组合对应的代理佣金规则——转码后可能异步生成 |

### 1.2 模块边界

```text
Rolling 模块 ≠ 只有「出码」
   ├── 一条龙管理（ROLLCENTERLST / ROLLCENTERDTL） — 多卡、多资金源、台桌联动
   ├── 账房转码（COUNTERROLLING）                  — 单卡、KEY 拆分、电投外线
   ├── 台桌请求（PITREQUESTLST）                   — SUNERP 跨库接单
   ├── 柜台结存（Counter Bal）                     — 厅柜级转码核对
   ├── 转码查询（ROLLINGENQUIRY，属 Enquiry 模块） — 只读列表/报表
   └── 转码报表（ROLLING*RPT）                     — 总数/细数/日报/股东/开户地
```

### 1.3 关键事实来源

| 事实 | 位置 | 角色 |
|------|------|------|
| `eRollTran` | RollsmaryDB | 转码头（每次转码一行） |
| `eRollTranDtl` | 同上 | 转码明细（金额/类型分解） |
| `eRollingCentre` | 同上 | 一条龙批次头 |
| `eRollingCentreDtl` | 同上 | 一条龙资金源明细（wType ≠ ROLLING 是源，= ROLLING 是转码行） |
| `mRollCombo` | 同上 | 出码组合主数据（Agent+Play+Chip+Curr+Show） |
| `eQueProcs` | 同上 | 佣金设定入队（SETSETTLEITEMSET） |
| `eSettleItemSet` / `eSettleItemSetV2` | 同上 | 佣金设定结果 |
| `Pit*` (SUNERP) | SunERPDB | 台桌请求跨库 |

---

## 2. 功能全景（画面/FunctionCd）

| FunctionCd | 画面 | ViewModel | 程序集 | 库 |
|------------|------|-----------|--------|-----|
| **ROLLCENTERLST** | 一条龙管理列表 | `RollingCenterListViewModel` | RollsMary.Rolling | RollsmaryDB |
| **ROLLCENTERDTL** | 一条龙详情/开数 | `RollingCenterDtlViewModel`（~195KB） | 同上 | 同上 |
| **COUNTERROLLING** | 账房转码 | `CounterRollingViewModel`（~204KB） | 同上 | 同上 |
| COUNTERROLLING_DICJ | 账房转码 DICJ | `CounterRollingViewModel_DICJ`（~202KB） | 同上 | 同上 |
| **PITREQUESTLST** | 台桌请求列表 | `PitRequestLstViewModel`（~96KB） | 同上 | **SUNERP** |
| COUNTERBAL | 柜台结存 | `CounterBalViewModel` | 同上 | RollsmaryDB |
| ROLLINGENQUIRY | 转码查询 | `RollingEnquiryViewModel` | RollsMary.Enquiry | 同上 |
| *RPT | 转码报表族 | Report 工厂类 | RollsMary.Data | 同上 |

**路径证据：**
- `RollingCenterListViewModel.cs:37` → `FunctionCd = ViewModelCode.ROLLCENTERLST`
- `RollingCenterDtlViewModel.cs` → `FunctionCd = ViewModelCode.ROLLCENTERDTL`
- `CounterRollingViewModel.cs` → `FunctionCd = ViewModelCode.COUNTERROLLING`
- `PitRequestLstViewModel.cs` → `FunctionCd = ViewModelCode.PITREQUESTLST`

---

## 3. WCF 接口总览

### 3.1 契约与实现

```text
接口: RollsMary.Wcf.Interfaces.IRollingService  (114 个端点)
实现: RollsMary.Wcf.Services.RollingService : IRollingService
  路径: RollsMary/RollsMary.Wcf/Services/RollingService.svc.cs
客户端代理: RollsMary.Rolling.Service.RollingRepository (~66KB, ~50 方法)
  路径: RollsMary/RollsMary.Rolling/Service/RollingRepository.cs
  Repository 接口: IRollingRepository (~12KB)
```

### 3.2 端点分类

| 子域 | 数量 | 代表性方法 |
|------|------|-----------|
| **滚动中心** (Rolling Centre) | ~30 | `GetRollingCentreInfo`, `GetRollingCentreInOut`, `SetRollingCentreInOut`, `GetRollingCentreExchangeCurr`, `SetRollingCentreExchange`, `SetRollingCentreExchangeV2`, `GetRollingCentrePreCheckOut`, `SetRollingCentreResume`, `GetRollingCentreAgentIOU`, `GetRollingCentreAgentRelateLog`, `SetRollingCentreChipI`, `SetRollingCentreChipI_Withdraw`, `SetRollingCentrePoker`, `SetRollingCentreRtnCurr` |
| **转码交易** (Rolling Tran) | ~15 | `GetRollingTran`, `GetRollTranDtl_ByGuid`, `GetRollTranDtlByTranNo`, `GetRollTranDtlForCounter`, `GetRollTranDtlForUpdate`, `GetRollTranDtlRatio`, `SetRollingTranDtl`, `SetRollingTranDtlUpd`, `UpdateRollTranDtlOperate`, **`SetRollingV2`** |
| **柜台** (Counter) | ~25 | `GetCounterBal`, `SetCounterBal`, `GetCounterRollInfo`, `GetCounterRollInfoV2`, `GetCounterBalAudit`, `GetCounterBalAuditV2`, `GetCounterBalDtl`, `GetCounterChipTran`, `SetCounterBalV3`, `CounterRollOutSide` |
| **公司汇总** (Comp Summary) | ~5 | `GetCompSummary`, `GetCompSummaryTotal`, `GetCompSummaryTotal_AppsPay` |
| **IOU 交叉** (IOU/Counter) | ~5 | `GetIOUTranForCounter`, `GetIOUTranForRollingRef`, `GetIOUTranForRollingUpdate`, `GetSpecialIOUTranForCounter` |
| **台桌请求** (PitPad) | ~8 | `GetPitRequestList`, `GetPitRequestDtl`, `GetPitRequestListCount`, `SetPitRequestCageAction`, `SetPitRequestCageIVR`, `GetPitRequestTransferAllTran` |
| **电投** (Telebet) | ~5 | `GetTelebetRollingRequest`, `SetTelebetRollingRequest`, `SetTelebetPropsChipTranByRowId` |
| **其他** | ~20 | 外汇、BPlay、远程操作、来源历史等 |

**路径证据：**
- `IRollingService.cs:10` → `public interface IRollingService`
- `IRollingRepository.cs:7` → `public interface IRollingRepository`
- `RollingRepository.cs` → WCF 客户端代理，含所有 REST 调用

---

## 4. 数据表与 SP 地图

### 4.1 核心表（RollsmaryDB）

| 表 | 角色 | 关键列 |
|----|------|--------|
| **eRollTran** | 转码头 | wTranNo, wAgentCodeIn, wCardCode, wStatus, wCurrCode, wDate, wShift, wCageCodeIn |
| **eRollTranDtl** | 转码明细 | wTranNo, wRolling, wSetType, wDate, wShift, wChipCode, wPlayType, wShowType, wRollCombo |
| eRollTranDtlRatio | 资金类型比例 | wReferRID, wType（Cash/IOU/EIOU…） |
| eRollTranDtlOperate | 运营明细 | wOperateRefNo |
| eRollTranDtlForeign | 海外明细 | |
| eRollTranDtlBPlay | B 数明细 | |
| eRollTranDtlIOU | IOU 联明细 | wIOURefNo |
| eRollTranDtlSection | 分段明细 | |
| **eRollingCentre** | 一条龙批次头 | wBatchGuid, wAgentCodeIn, wStatus, wCurrCode, wCrtDt |
| **eRollingCentreDtl** | 一条龙明细 | wBatchGuid, **wType**（CASH/ECHIP_B/EIOU/ROLLING…）, wTranType, wStatus, wAmount, wRefNo |
| eRollingCentreRatio | 比例 | |
| eRollingCentreInOut | 出入场 | |
| **mRollCombo** | 出码组合 | Agent+Comp+Cage+PlayType+ChipCode+CurrCode+ShowType |
| **eChipTran** | 存单存卡 | wType（I=存单/B=存卡）, wCode, wBAmount, wStatus |
| **eCapitalTran** | 资金流水 | wType（H/CS/O）, wTranType, wStatus, wIOURefNo |
| **eIOUTran** | 借贷流水 | wIOURefNo, wAgentCodeIn, wStatus |
| eSpecialIOUTran | 特殊贷 | 同上 |
| **eQueProcs** | 队列 | wProcsType（SETSETTLEITEMSET）, wSpName, wSpParam, wStatus |
| **eSettleItemSet** | V1 佣金设定 | wAgentCodeIn, wChipCode, wType(OD), wPeriodCodeIn |
| eSettleItemSetV2 | V2 佣金设定 | 无 wChipCode/wPlayType 维 |

### 4.2 关键 SP（按链路）

#### 列表/查询

| SP | 路径 | 作用 |
|----|------|------|
| `spq.GetRollingCenterLst` | `DB-Source Control/RollsmaryDB/Stored Procedures/spq.GetRollingCenterLst.sql` | 一条龙管理列表（分页） |
| `spq.GetRollingCenterDetailsLst` | 同目录 | 按 BatchGuid 展开卡/转码明细 |
| `spq.GetRollingCentreInfo` | 同目录 | 一条龙头信息 |
| `spq.GetRollingCenterSourceHistory` | 同目录 | 资金源历史（eRollingCentreDtl 非 ROLLING + eIOU） |
| `spq.GetRollEnq` | 同目录 | 转码查询列表（Enquiry） |
| `spq.GetRollingTran` | 同目录 | 柜台转码列表 |
| `spq.GetPitRequestList` | `DB-Source Control/SunERPDB/...` | 台桌请求列表 |

#### 写入

| SP | 路径 | 规模 | 作用 |
|----|------|------|------|
| **`spa.SetRollingV2`** | `spa.SetRollingV2.sql` | ~3.5k 行 | 一条龙多卡开数（Hdr+Body+Pit+OpList） |
| **`spa.SetRolling`** | `spa.SetRolling.sql` | ~1.9k 行 | 单卡账房转码（由 SetCounterRolling 调用） |
| `spa.SetCounterRolling` | `spa.SetCounterRolling.sql` | | 账房转码总入口（可含 Transfer） |
| `spa.SetRollTran` | 同目录 | | 写 eRollTran 头 |
| `spa.SetRollTranDtl` | 同目录 | | 写 eRollTranDtl（循环调用） |
| `spa.SetProcessRollingCentre` | 同目录 | | 回写 eRollingCentre 头/明细/比例 |
| `spa.SetChipTran` | 同目录 | | 存单存卡写 |
| `spa.SetCapitalTran` | 同目录 | | 资金（Hold/Freeze/Capital…）写 |
| `spa.SetQueProcs` | 同目录 | | 入队（SETSETTLEITEMSET 佣金） |
| `spa.ExecuteQueProcs` | 同目录 | | 消费队列 |
| `spa.SetSettleItemSetGenerate` | 同目录 | | V1 佣金生成 |
| `spa.SetSettleItemSetV2Generate` | 同目录 | | V2 佣金生成 |

#### 报表

| SP | 对应报表 |
|----|----------|
| `spq.GetRptRollingSum` | ROLLING1RPT（总数） |
| `spq.GetRptRollRatioEnq` | ROLLING2RPT（细数） |
| `spq.GetRptRollingSumDaily` | RROLLINGDAILYRPT（日报） |
| `spq.GetRollingListDtl` | RROLLINGLISTDTLRPT（细列表） |
| `spq.GetRptRollingShare` | RROLLINGSHARERPT（股东份额） |
| `spq.GetRptRollingSummaryByShareGrp` | ROLLINGOPENPLACERPT（开户地） |
| `spq.GetRptRolling` | ROLLRPT（日/月/年） |
| `spq.GetRollChkSum` | rRollChkSum（查数易校验） |

---

## 5. 一条龙（Rolling Centre）完整链路

### 5.1 列表：ROLLCENTERLST

```text
菜单 ROLLCENTERLST（「一条龙管理」）
  → RollingCenterListViewModel (FunctionCd = ROLLCENTERLST)
    路径: RollsMary/RollsMary.Rolling/ViewModel/RollingCenterListViewModel.cs
  → SearchPanel(ROLLCENTERLST) + 分页
  → RollingService.GetRollingCenterLst
      路径: IRollingRepository → RollingRepository
  → spq.GetRollingCenterLst
      路径: DB-Source Control/RollsmaryDB/Stored Procedures/spq.GetRollingCenterLst.sql
  → 主表：eRollingCentre + eRollingCentreDtl + eRollTran
```

**搜索参数：** 代理(pAgentCodeIn)、地区(pLocation)、公司(pCompNo)、日期 From–To、单号(pRefNo)、状态(pStatus)、仅未用资金源(pShowOutStanding)、币(pCurrCode)、关联转码号(pRefTranNo)、客户/存款人、分页排序。

**展开：** 列表行点击 → `GetRollingCenterDetailsLst(BatchGuid XML)` → eRollingCentreDtl ⋈ eRollTran → 显示卡/转码明细（暂停状态=R_SUSPEND）。

**跳转：**
- 点行 → `ROLLCENTERDTL`（详情/开数）
- 可跳→ `FINANCIAL_CENTRE`（码房）、`AGENTRELATEDOUTSTANDING`（关联未结）

### 5.2 详情/开数：ROLLCENTERDTL

```text
ROLLCENTERLST 点行 / 新建 / Pit 跳入
  → RollingCenterDtlViewModel (FunctionCd = ROLLCENTERDTL)
    路径: RollsMary/RollsMary.Rolling/ViewModel/RollingCenterDtlViewModel.cs (~195KB)
  → GuidType 默认 CRL（CRL|BRL|TRL|TBR）
  → 编辑：pBatchGuid → GetRollingCentreInfo + GetRollingCenterSourceHistory
  → 新建：GenGuid(CRL) 新 BatchGuid
  → 选代理 / 出码类 RollCombo / 币 / 转码卡 CardList
  → 绑资金源（见 §5.3）
  → Save_Checking (§5.4) → PopupRollingTransferCentre → SaveData → SetRollingV2
```

### 5.3 资金源分桶

从 `GetRollingCenterSourceHistory` 结果按 `wType` 分到四条 UI 列表（`wStatus != 'V'`）：

| UI 桶 | wType 条件 | 含义 |
|-------|-----------|------|
| **CR**（现金/码类） | CASH, CASH_CHIP, **ECHIP_B**, POKER 等 | 现金/存卡/扑克；ECHIP_B+CR+O=未用存卡源 |
| **CHIPI** | ICR 专用卡源 | 存单类进一条龙 |
| **IOU** | **EIOU**, **ESPIOU** | 普通贷/特殊贷 |
| **FIOU** | **FIOU** | 外线/F 类 |
| 归还痕迹 | RTN_EIOU_TMP, RTN_ECHIP_B_L/W | 近 7 日+C 触发 UI 提示 |

> `ROLLING` 类型被 SourceHistory 排除——转码明细在 eRollTran 单独查询。

### 5.4 客户端门禁（Save_Checking）

| # | 条件 | 失败语义 |
|---|------|----------|
| S1 | 代理必填 | 无 AgentCodeIn |
| S2 | 出码类 wRollCombo 必填 | 缺转码组合 |
| S3 | 货币必填 | |
| S4 | 结算货币（可见时） | |
| S5 | 转码卡列表非空 | |
| S6 | 卡转码合计 ≠ 0 | |
| S7 | 出码人 CustCName | OP#40127 |
| S8 | 证件号 wIDNo | |
| S9 | 有资金源金额时：卡合计 = 资金源 | 加彩必须对齐 |
| S10 | 泥码/扑克提额同理对齐 | |
| S11 | 资金源全空且无 Ratio 且无扑克提 | 无效资金组合 |
| S12 | 泥码不可与其它源同时大操作 | |
| S13 | 国籍省市（中国代理+系统开） | |
| S14 | 有 TranType 的卡必须有 OperateRefNo | |
| S15 | 必须点过「输入」按钮 | |
| S16 | 一配一计划警告（可确认继续） | |

**路径证据：** `RollingCenterDtlViewModel.cs` → `Save_Checking` 方法（S1–S16 对应注释编号）

### 5.5 保存写路径

```text
BeforeSave
  → 组装 TransferCentre 预览（卡 + IOU 备注）
  → Popup 确认

SaveData
  → RollingBatchModel { RollingHdr, RollingDtl, 可选 PitRequest, 可选 Nation }
  → RollingService.SetRollingV2(@pMainCompNo, @pAgentCodeIn, @pBatchGuid, XML…)
      路径: IRollingRepository.SetRollingV2 → RollingRepository
  → [内部] spa.SetRollingV2 → 详见 §7
```

---

## 6. 账房转码（Counter Rolling）完整链路

### 6.1 COUNTERROLLING

```text
菜单 COUNTERROLLING
  → CounterRollingViewModel (FunctionCd = COUNTERROLLING)
    路径: RollsMary/RollsMary.Rolling/ViewModel/CounterRollingViewModel.cs (~204KB)
  → SearchPanel + 代理/卡
  → LoadData → GetRollingTran（厅柜转码列表）
  → 录入：出码类、金额 或 KEY 拆分（Cash/U/M/CIOU/月息）
  → Before_SaveCommand（§6.2）
  → 路径 A：ERollTranRecordInsertXML（部分流）
  → 路径 B：SetCounterRolling(pTryRun='Y')
       → 若含资金转移：弹 PopupTransferCentre → pTryRun='N' 确认
  → 成功后 SMS / 跟进 / 小票
```

**内部写链：**
```text
SetCounterRolling
  → [可选] SetTransferCentre
  → spa.SetRolling   ← 真正写 eRollTran/Dtl…
  → 返回 RollTranRID / DtlRID
```

### 6.2 Before_Save 门禁（客户端）

| # | 条件 | 适用 |
|---|------|------|
| C1 | 代理必填 | 全 |
| C2 | 电投 KEY 记录不可加彩 | TelbSession+ShowType=KEY |
| C3 | 出码类 wRollCombo 必填 | 全 |
| C4 | 结算货币（可见时） | |
| C5 | **wNotForRolling=Y** → 整功能禁用 | LoginInfo |
| C6 | 月息转码与本地股本不可同时 Y | |
| C7 | KEY 模式：各资金分项全 0；或普通模式金额 0 | |
| C8 | 可见玩法时 PlayType 必填 | |
| C9 | 有借贷/月息现金等时 IOURefNo 空 → 确认框 | |
| C10 | Telebet 会话占用 / BPlay 单号 / 币种不一致 | 外线 |
| C11 | 转后日/总额变负 → 警告确认 | |
| C12 | 中国代理国籍省市（排除运营/海外/电投） | |
| C13 | 现金进码/个人化「转码前通知」确认框 | |

### 6.3 与一条龙差异

| 维度 | 一条龙 (ROLLCENTERDTL) | 账房 (COUNTERROLLING) |
|------|----------------------|---------------------|
| 写 SP | `spa.SetRollingV2` | `spa.SetRolling`（经 SetCounterRolling） |
| 资金模型 | BatchGuid 中心 + eRollingCentreDtl 资金源 + 多卡 | 单卡为主；金额分 Cash/U/M/月息 |
| 批次 | 支持同批次多卡批处理 | 单卡 |
| 出码人证件 | S7/S8 强制 | 非强制 |
| 总闸 | 无 | C5 wNotForRolling 全禁 |
| 台桌联动 | PITREQUESTLST → 开数/加彩 | 无 |
| 佣金 | SetQueProcs + RecalRollDay | SetQueProcs（无 Recal） |
| 外线 | 较少 | 深度耦合 Telebet/BPlay/EasyBet |

---

## 7. SetRollingV2 状态机

### 7.1 签名（概念）

```sql
spa.SetRollingV2(
  @pMainCompNo,
  @pAgentCodeIn,
  @pBatchGuid,
  @pRollTranXml      OUTPUT,  -- Hdr
  @pRollTranDtlXml   OUTPUT,  -- Body 卡行
  @pPitTranXml,                -- 可选 Pit
  @pOpListXML,                 -- 运营单
  @pErrCode OUTPUT,
  @pErrMsg  OUTPUT
)
```

**路径：** `DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetRollingV2.sql`（~3.5k 行）

### 7.2 阶段流水

```text
 P0  OPENXML：Hdr / Body / Pit / OpList → #临时表
 P1  检查 wGuid（操作超时 / 重复）
 P2  检查 Zero Rolling
 P3  修正 ShowType（B 数即出特判）
 P4  检查 RollCombo（mRollCombo 组合计数）
 P5  检查卡已存在（eRollTran Status=O 同 Agent+卡）
 P6  组装资金源 #tmpSourceDtl（eRollingCentreDtl / Ratio / 现金泥码扑克）
 P7  加彩类型校验（必须为加彩等）
 P8  资金组合 / SpecialRatioCheck
 P9  建 #tmpRollTran / Dtl / Ratio / BPlay / Foreign / Operate
P10  BEGIN TRAN
P11  spa.SetRollTran          → eRollTran
P12  （可选）SUNERP ProgramCentreDtl
P13  spa.SetRollTranDtlSection
P14  循环 spa.SetRollTranDtl  → eRollTranDtl
P15  写 eRollTranDtlOperate / DtlIOU / DtlRatio…
P16  spa.SetProcessRollingCentre  → 回写中心头/明细/比例
P17  （有 Pit）SUNERP SetPitTran + 条件完成 SetPitTranRequest
P18  佣金：不足则 spa.SetQueProcs 'SETSETTLEITEMSET'
P19  spa.SetQueProcsRecalRollDay
P20  COMMIT / CATCH→ROLLBACK + WriteErrorLog
```

### 7.3 错误码字典

| Code | 消息（节选） | 阶段 |
|------|-------------|------|
| **1** | 操作超时 | P1 Guid 重复/Token |
| **1** | Zero Rolling not allowed | P2 |
| **3** | 转码组合不存在 (Agent,Play,Chip,Curr,Show) | P4 mRollCombo 缺行 |
| **4** | 转码卡已存在 | P5 同卡已 O 开 |
| **4** | 转码类型不正确, 必须为加彩 | P7 |
| **4** | 资金组合不正确 | P8 |
| **9** | 转码失败 | 早段通用 |
| **子 SP** | SetRollTran/Dtl/ProcessRollingCentre/SUNERP 回传 | P11+ |
| **999** | CATCH 拼接系统错误 | 任意 |

### 7.4 写表跨库

| 对象 | 库 | 角色 |
|------|-----|------|
| eRollTran | Rollsmary | 卡头 |
| eRollTranDtl | 同上 | 本次转码明细 |
| eRollTranDtlRatio | 同上 | 资金类型比例 |
| eRollTranDtlOperate/Foreign/BPlay/IOU/Section | 同上 | 附属 |
| eRollingCentre/Dtl/Ratio（经 SetProcessRollingCentre） | 同上 | 中心回写；ROLLING 行入 Dtl |
| eQueProcs（SETSETTLEITEMSET） | 同上 | **异步**佣金生成 |
| RecalRollDay 队列 | 同上 | 日滚重算 |
| PitTran/PitTranRequest | **SUNERP** | Pit XML 时更新；ShowType=A 可设请求为 C |
| ProgramCentre* | **SUNERP** | 一配一等 Program |

### 7.5 佣金入队机制

```text
若当前 Chip/Play/Curr/Comp/Cage/线组 下 eSettleItemSet(OD) 数量
   与本次 RollType 数不一致
→ spa.SetQueProcs('SETSETTLEITEMSET', XML…)
→ 后台再生成 eSettleItemSet / V2 相关
→ 另 SetQueProcsRecalRollDay(Agent, 日期, Comp, Cage)
```

**关键结论：** 转码成功 ≠ 佣金立刻有行。需要：
1. 队列入队（eQueProcs Status=O）
2. 消费端执行 `spa.ExecuteQueProcs` → `spa.SetSettleItemSetGenerate`
3. `eSettleItemSet` 有 OD 行后，`SETTLECOMMISIONENQUIRY` 才有数

> 注意：源码存在 `spa.SetSettleItemSetV2Generate`（V2，去 Chip/Play 维），但 SetQueProcs 的 SETSETTLEITEMSET 仍指向 V1 Generate。V2 多由专用路径/手工调用。

---

## 8. 台桌请求（Pit Request）链路

### 8.1 PITREQUESTLST

```text
菜单 PITREQUESTLST
  → PitRequestLstViewModel
    路径: RollsMary/RollsMary.Rolling/ViewModel/PitRequestLstViewModel.cs (~96KB)
  → SearchPanel + GetPitRequestList（**SunERP**）
  → UI 拆两栏：
       Normal  = PAYCOMM | DEPOSIT | WITHDRAWAL | TRANSFER | RETURN
       WorkStart = CHECKIN | ADDCAPITAL
  → 接单/确认：SetPitRequestCageAction（Cage 动作）
  → 业务跳转：
       CHECKIN/ADDCAPITAL → Call_RollingCentre → ROLLCENTERDTL
       DEPOSIT/WITHDRAWAL/TRANSFER/RETURN → Call_FinancialCentre
       PAYCOMM → 综合出粮列表
```

### 8.2 分流表

| TranType | 栏 | 落地画面 |
|----------|-----|---------|
| CHECKIN | WorkStart | 开一条龙（INSERT/EDIT） |
| ADDCAPITAL | WorkStart | 加彩进一条龙 |
| DEPOSIT | Normal | 码房存款 |
| WITHDRAWAL | Normal | 码房提款 |
| TRANSFER | Normal | 码房转账 |
| RETURN | Normal | 码房（映射 WITHDRAWAL + REPAYMENT） |
| PAYCOMM | Normal | 出粮 Settlement |

### 8.3 跨库依赖

```text
SUNERP Pit 请求行
  → GetPitRequestList（SunERPDB）
  → SetPitRequestCageAction / SetPitRequestCageIVR（SunERPDB）
  → 跳一条龙时带 ReferRID/PitTranRequestRID
```

> **P0 提醒：** Pit 列表是**强依赖第二库**的画面——SUNERP 空 ⇒ 整菜单空（非 Rollsmary 缺 eRoll 导致）。

---

## 9. 报表体系

### 9.1 核心 FunctionCd

| FunctionCd | 报表 | Excel 类 | PDF 类 | 主 SP |
|------------|------|----------|--------|-------|
| **ROLLING1RPT** | 转码总数表 | ExRptRolling1 | AtRptRolling1Report | `GetRptRollingSum` |
| **ROLLING2RPT** | 转码细数表 | ExRptRolling2 | AtRptRollingDetailsReport | `GetRptRollRatioEnq` |
| ROLLING2RPT_DICJ | 细数 DICJ | — | AtRptRollingDetailsReport_DICJ | 同上 SP |
| **RROLLINGLISTDTLRPT** | 细数列表 | ExRptRollingListDtl | — | `GetRollingListDtl` |
| **RROLLINGDAILYRPT** | 转码日报 | ExRptRollingDaily | — | `GetRptRollingSumDaily` |
| **RROLLINGSHARERPT** | 股东份额 | ExRptRollingShare | — | `GetRptRollingShare` |
| **ROLLINGOPENPLACERPT** | 开户地 | ExRptRollingOpenPlace | — | `GetRptRollingSummaryByShareGrp` |
| **ROLLRPT** | 日/月/年数表 | ExRptROLLRPT | AtRptRollRptReport | `spq.GetRptRolling` |
| **rRollChkSum** | 查数易校验 | ExRptRollChkSum | — | `spq.GetRollChkSum` |

**路径证据：** `RollsMary.Data/Infos/Report/RollingReport/` 目录含全部 Excel/PDF 工厂类

### 9.2 报表与业务 UI 关系

| 业务 FunctionCd | 报表可调 | 说明 |
|-----------------|----------|------|
| ROLLINGENQUIRY | ROLLING1/2/ROLLRPT | 转码查询页列印 |
| COUNTERBAL | RROLLINGLISTDTLRPT | 账房结存直接导出 |
| 报表中心 | 全部 *RPT | mParam 动态参数 |

> **E1 规则：** 干净库 eRoll 0 行 → 报表「无记录」是预期行为（不是报表壳坏了）。报表是**读 SP 事实**，不入队列，**与佣金队列无关**。

---

## 10. DICJ / Poker / EastBet 变体

### 10.1 DICJ 全局裁剪

```text
登录成功
  → LoginViewModel:
       LoginInfo.wIsDICJ = Check_RoleFunction("VIEW", "AGENT_SUMMARY_DICJ")
  → MainViewModel.SetDICJ()
      路径: RollsMary/RollsMary.Base/ViewModel/MainViewModel.cs
```

**SetDICJ 裁剪效果（客户端内存）：**

| 集合 | 动作 |
|------|------|
| CurrencyList | 只留 HKD |
| Company | 去 CompNo=95 + Location≠macau；AvailableCurr=HKD |
| Country | 只留 macau |
| RollCombo | 只留 CurrCode=HKD |
| MCHIP Lookup | 只留 HKD |

### 10.2 DICJ 平行画面

| 主码 | DICJ 码 | ViewModel |
|------|---------|-----------|
| COUNTERROLLING | COUNTERROLLING_DICJ | `CounterRollingViewModel_DICJ`（~202KB） |
| FINANCIAL_CENTRE | FINANCIAL_CENTRE_DICJ | `FinancialCentreViewModel_DICJ` |
| AGENT_SUMMARY | AGENT_SUMMARY_DICJ | `AgentSummary_DICJViewModel` |

DICJ 码房裁剪：TranType 仅 CHIPB+CHIPI（无月息/Hold/冻/股本），ActionType 无 MTHINTEREST/CAPITAL/FREEZE 等高级操作。

### 10.3 Poker 中心

| FunctionCd | ViewModel | 库依赖 |
|------------|-----------|--------|
| POKERCENTREDTL | `PokerCentreDtlViewModel` | **SUNERP** 请求/响应 |
| POKERAGENTROLLLST | `PokerAgentRollLstViewModel` | **SUNERP** |

响应分桶→跳码房：ECHIP_B（存卡类）、EIOU（借贷）、HOLD（持）。SetRollingV2 资金源可含 POKER 类型。

### 10.4 EastBet/Telebet 外线

**开关：** `mSysTable.IS_EASYBET_V2 = 'Y'` → 走新流/新报文字段。

**bFlowCd 字典（码房入口）：**

| bFlowCd | 语义 | 门禁要点 |
|---------|------|----------|
| Telebet/TelebetB | 电投 V1 | 币种=请求币；B 数要 BPlayRef |
| Telebet_V2/TelebetB_V2 | 电投 V2 | 同上 + 新会话 |
| EasyBet | EasyBet 出码 | 币种对齐 |
| EasyBetWallet | 钱包 | 专用提交分支 |
| SCMv3_APlay/SCMv3_BPlay | A/B 数 | Marker/存卡组合 |
| BPlay | B 数 | |
| IVR_Chip_WithDrawal | IVR 提/转/出码 | |

---

## 11. 排障速查

### 11.1 一条龙列表 (ROLLCENTERLST)

| 码 | 条件 | 现象 |
|----|------|------|
| RC1 | eRollingCentre/Dtl 空 | 列表空 |
| RC2 | eRollTran 空 | 明细卡空 |
| RC3 | 日期/公司/状态/币滤光 | 有数据仍空 |
| RC4 | pShowOutStanding=Y 无未用资金源 | |
| RC5 | RollingService 端点不通 | |
| RC6 | 菜单未授权 | |
| RC7 | BatchGuid 无效/无 Dtl | 详情展开失败 |

### 11.2 一条龙详情/开数 (ROLLCENTERDTL)

| 码 | 条件 |
|----|------|
| RD1 | BatchGuid 无效 → Info/History 空 |
| RD2 | eRollingCentreDtl 无非 ROLLING 源 → 资金源桶空 |
| RD3 | eIOU/Special 未挂到 Dtl.EIOU → IOU 桶空 |
| RD4 | Save_Checking S1–S15 任一失败 |
| RD5 | 转码合计 ≠ 资金源（S9） |
| RD6 | 出码组合缺失（SV3） |
| RD7 | LoginInfo 班次/厅柜/期空 |
| RD8 | 未点输入按钮（S15） |
| RD9 | Pit 跳入缺 ReferRID |
| RD10 | SetRollingV2 端点失败 |

### 11.3 SetRollingV2 特有

| 码 | 条件 |
|----|------|
| SV1 | Guid 冲突/超时 |
| SV2 | Rolling=0 |
| SV3 | mRollCombo 无匹配 |
| SV4 | 卡已 O 开 |
| SV5 | 非加彩场景带加彩源 |
| SV6 | 资金组合/Ratio 错 |
| SV7 | SetRollTran/Dtl 失败 |
| SV8 | SetProcessRollingCentre 失败 |
| SV9 | SUNERP Pit/Program 失败（有跨库块时） |
| SV10 | QueProcs 入队失败 |

### 11.4 账房转码

| 码 | 条件 |
|----|------|
| CRW1 | 代理/出码类/金额门禁 |
| CRW2 | wNotForRolling=Y |
| CRW3 | 月息+本地股本双开 |
| CRW4 | Telebet/BPlay 上下文错 |
| CRW5 | SetCounterRolling/SetRolling 失败 |
| CRW6 | Transfer 试跑取消 |
| CRW7 | 菜单或 Action 未授权 |

### 11.5 台桌请求

| 码 | 条件 |
|----|------|
| PR1 | SUNERP 连不上 / 库空 |
| PR2 | 日期/Cage/Status 滤光 |
| PR3 | RecStatus 不含当前票状态 |
| PR4 | 菜单未授权 |
| PR5 | 跳码房/一条龙时缺上下文 |
| PR6 | SetPitRequestCageAction 失败 |
| PR7 | UUID 同组未全部 Transfer 完 |

### 11.6 佣金为空

| 码 | 条件 |
|----|------|
| Q1 | 转码未触发入队（设定已齐或条件未进分支） |
| Q2 | eQueProcs 有 O 无人 Execute |
| Q3 | Execute 失败 Response 非空 |
| Q4 | Agent/年月/币与查询条件不一致 |
| Q5 | 只查 V1、数据在 V2（或相反） |
| Q6 | arch 开关导致历史设定不可见 |
| Q7 | 线组/期效过滤掉 OD 行 |
| Q8 | 防重导致同参已有 O |

### 11.7 统一判决口诀

| 现象 | 先判 |
|------|------|
| 一条龙列表空 | RC1/RC3 |
| 一条龙有行无卡明细 | RC2/RC7 |
| 转码 Enquiry 有、一条龙无 | 缺 eRollingCentre*（非 eRoll 单独） |
| 账房能转、一条龙不能开 | 缺中心资金源/BatchGuid/出码人证件 |
| 一条龙能开、账房灰 | wNotForRolling 或菜单权限 |
| 两边都报组合不存在 | mRollCombo 主数据 |
| 两边转码成功、佣金空 | 队列 Q2–Q5，不是 SetRolling 失败 |
| 报表无数据 | 先 COUNT eRoll 过滤条件（E1=预期），不查 eQueProcs |

---

## 12. 源码锚点索引

| 层 | 路径 |
|----|------|
| **IRollingService** | `RollsMary/RollsMary.Wcf/Interfaces/IRollingService.cs`（114 端点） |
| **RollingService 实现** | `RollsMary/RollsMary.Wcf/Services/RollingService.svc.cs` |
| **IRollingRepository** | `RollsMary/RollsMary.Rolling/Service/IRollingRepository.cs`（~12KB） |
| **RollingRepository** | `RollsMary/RollsMary.Rolling/Service/RollingRepository.cs`（~66KB） |
| **RollingCenterListVM** | `RollsMary/RollsMary.Rolling/ViewModel/RollingCenterListViewModel.cs`（~22KB） |
| **RollingCenterDtlVM** | `RollsMary/RollsMary.Rolling/ViewModel/RollingCenterDtlViewModel.cs`（~195KB） |
| **CounterRollingVM** | `RollsMary/RollsMary.Rolling/ViewModel/CounterRollingViewModel.cs`（~204KB） |
| **CounterRollingVM_DICJ** | `RollsMary/RollsMary.Rolling/ViewModel/CounterRollingViewModel_DICJ.cs`（~202KB） |
| **PitRequestLstVM** | `RollsMary/RollsMary.Rolling/ViewModel/PitRequestLstViewModel.cs`（~96KB） |
| **RollTranMgmLstVM** | `RollsMary/RollsMary.Rolling/ViewModel/RollTranMgmLstViewModel.cs`（~45KB） |
| **CounterBalVM** | `RollsMary/RollsMary.Rolling/ViewModel/CounterBalViewModel.cs` |
| **RollingEnquiryVM** | `RollsMary/RollsMary.Enquiry/ViewModel/RollingEnquiryViewModel.cs` |
| **SetRollingV2** | `DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetRollingV2.sql`（~3.5k 行） |
| **SetRolling** | `DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetRolling.sql`（~1.9k 行） |
| **SetCounterRolling** | `DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetCounterRolling.sql` |
| **SetQueProcs** | `DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetQueProcs.sql` |
| **ExecuteQueProcs** | `DB-Source Control/RollsmaryDB/Stored Procedures/spa.ExecuteQueProcs.sql` |
| **报表工厂** | `RollsMary.Data/Infos/Report/RollingReport/` |
| **Pit SP** | `DB-Source Control/SunERPDB/Stored Procedures/spq.GetPitRequestList.sql` |
| **RollingModel** | `RollsMary/RollsMary.Rolling/Model/RollingModel.cs` |
| **WCF 参考** | `RollsMary/RollsMary.Rolling/Service References/RollingService/Reference.cs`（~2MB） |

---

## 13. 跨模块依赖

| 依赖方 | 模块 | 作用 |
|--------|------|------|
| 登录 | `RollsMary.Data/CoreInfo.cs` | ProcessLogin 提供 LoginInfo（班次/厅柜/wNotForRolling/wIsDICJ） |
| 代理 | `RollsMary.Agent` | AGENT_SUMMARY 转码额块（eRoll* 聚合） |
| 码房 | `RollsMary.Store` | FINANCIAL_CENTRE 提交后也可写 eChipTran/eCapitalTran（转码间接影响可用余额） |
| 查询 | `RollsMary.Enquiry` | ROLLINGENQUIRY 读 eRollTran（同源事实） |
| 结算 | `RollsMary.Settlement` | eQueProcs → eSettleItemSet → 月结佣金 |
| 客户 | `RollsMary.Place` | PlaceCustDtl 展示 wRollingAmt/pRolling |
| 系统 | `RollsMary.SysRetryProcess` | API_RollsMary_to_OP_Process → SetRollingTranDtl() 重试 |
| 外线 | BPlay/Telebet | 账房转码与电投/B 数流交叉校验 |

---

## 14. 演示数据最小集

| 目标 | 最小数据 |
|------|----------|
| 一条龙列表有行 | eRollingCentre 头 |
| 一条龙详情有资金源 | eRollingCentreDtl 非 ROLLING 行 + 联 eChip/eIOU |
| 一条龙开数保存 | 头 + Dtl 资金源或 Ratio + 卡转码合计对齐 + 出码人证件 + mRollCombo + 班次 |
| 账房转一笔普通码 | mAgent + mRollCombo + 卡号规则 + 班次 |
| 账房 KEY 拆资金 | 同上 + 可引用的 IOU/月息上下文 |
| 转码 Enquiry 有数 | eRollTran/Dtl 有行（账房或一条龙成功后） |
| 月结佣金有设定 | eQueProcs 被消费 + eSettleItemSet 有 OD 行 |
| Pit 列表有票 | SUNERP Pit 请求行 + 菜单 |
| Pit→开一条龙能保存 | mAgent + 出码组合 + 转码卡 + 资金源 + 出码人证件 + 班次 |
| 报表有数据 | eRollTran 有符合过滤条件的行（报表不入队列） |

---

## 15. VERIFY（有库）

```sql
-- 一条龙
SELECT COUNT(*) AS centre FROM eRollingCentre;
SELECT wBatchGuid, wType, wTranType, wStatus, wAmount
FROM eRollingCentreDtl WHERE wType <> 'ROLLING' ORDER BY wCurDateTime DESC;

-- 转码
SELECT TOP 20 wTranNo, wAgentCodeIn, wCardCode, wStatus, wCurrCode
FROM eRollTran ORDER BY wUpdDt DESC;

-- 组合
SELECT TOP 20 * FROM mRollCombo;

-- 队列积压
SELECT TOP 20 RowID, wProcsType, wStatus, LEFT(wSpParam,200)
FROM eQueProcs WHERE wProcsType = 'SETSETTLEITEMSET' ORDER BY wCrtDt DESC;

-- 佣金设定
SELECT COUNT(*) AS v1 FROM eSettleItemSet WHERE wType = 'OD';
SELECT COUNT(*) AS v2 FROM eSettleItemSetV2 WHERE wType = 'OD';  -- 若库有

-- 码房库存
SELECT COUNT(*) chip_o FROM eChipTran WHERE wStatus = 'O';
SELECT COUNT(*) hold_o FROM eCapitalTran
WHERE wType='H' AND wTranType='CS' AND wStatus='O' AND ISNULL(wIOURefNo,'')='';
```
