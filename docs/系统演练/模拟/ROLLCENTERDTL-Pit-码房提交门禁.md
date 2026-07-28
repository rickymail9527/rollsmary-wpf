# ROLLCENTERDTL · PitRequest · 码房提交门禁（纯静态）

> 承接 [`Agent-码房-Rolling三模块地图.md`](./Agent-码房-Rolling三模块地图.md) 的**列表读侧**。  
> 本册：一条龙**详情/开数写路径**、台桌请求分流、码房 **Before_Save + Set\***。

---

## 0. 总览

| 界面 | FunctionCd | 库 | 主写/读 SP | 说明 |
|------|------------|-----|------------|------|
| 一条龙详情/开数 | **ROLLCENTERDTL** | RollsmaryDB | 读 `GetRollingCentreInfo` / `GetRollingCenterSourceHistory*`；写 **`spa.SetRollingV2`**（+ `SetRollingCentre*` 族） | 资金源 + 转码卡 → 保存 |
| 台桌请求 | **PITREQUESTLST** | **SUNERP** | `spq.GetPitRequestList`；`spa.SetPitRequestCageAction` | 分流到码房 / 一条龙 / 出粮 |
| 码房提交 | **FINANCIAL_CENTRE** | RollsmaryDB | `spa.SetChipTran` / `spa.SetCapitalTran`（+ Mapping/Telebet） | UI 门禁后写 eChip / eCapital |

```text
PITREQUESTLST (SUNERP)
  ├─ CHECKIN / ADDCAPITAL  → ROLLCENTERDTL (开数/加彩)
  ├─ DEPOSIT/WITHDRAWAL/TRANSFER/RETURN → FINANCIAL_CENTRE
  └─ PAYCOMM → SettleTranComplexLst

ROLLCENTERDTL
  资金源 = eRollingCentreDtl.wType（非 ROLLING 行）
  保存 = Save_Checking → Popup 确认 → SetRollingV2

FINANCIAL_CENTRE
  Before_Save 金额对齐 → CashOut 限额/IVR → SetChip/SetCapital
```

---

## 1. ROLLCENTERDTL（一条龙详情 / 开数）

### 1.1 链

```text
ROLLCENTERLST 点行 / 新建 / Pit 跳入
  → RollingCenterDtlViewModel (FunctionCd = ROLLCENTERDTL)
  → GuidType 默认 CRL（CRL|BRL|TRL|TBR）
  → 编辑：pBatchGuid → GetRollingCentreInfo + GetRollingCenterSourceHistory
  → 新建：GenGuid(CRL) 新 BatchGuid
  → 选代理 / 出码类 RollCombo / 币 / 转码卡 CardList
  → 绑资金源（现金/存卡/存单/借贷…）
  → Save_Checking → PopupRollingTransferCentre → SaveData
  → RollingService.SetRollingV2(RollingBatch XML)
```

从 **PITREQUESTLST** 进入时，`SaveData` 会附带 `PitRequest` 块（ReferRID / PitTranRequestRID），把台桌请求与中心单关联。

### 1.2 读：头信息 + 资金源历史

| 方法 | SP | 键 |
|------|-----|-----|
| GetRollingCentreInfo | spq.GetRollingCentreInfo | **pBatchGuid** |
| GetRollingCenterSourceHistory | spq.GetRollingCenterSourceHistory | **pBatchGuid** |
| …_RollingCard / ICR | 对应 spq.* | BatchGuid + 可选卡号 |
| GetRollingCentreRatio / InOut | spq.* | 比例 / 出入场 |

**SourceHistory 事实：**

```text
eRollingCentre ⋈ eRollingCentreDtl（wType <> 'ROLLING'）
  + 联 eIOUTran / eSpecialIOUTran（类型 EIOU / ESPIOU）
  + arch 视图
```

### 1.3 资金源类型（UI 分桶）

从 `GetRollingCenterSourceHistory` 结果按 `wType` 分到四条列表（`wStatus != 'V'`）：

| UI 桶 | wType 条件（节选） | 含义 |
|-------|-------------------|------|
| **CR**（现金/码类源） | CASH, CASH_CHIP, **ECHIP_B**, POKER 等 | 现金/存卡/扑克；ECHIP_B+CR+O 为未用存卡源 |
| **CHIPI** | ICR 专用卡源 SP | 存单类进一条龙 |
| **IOU** | **EIOU**, **ESPIOU** | 普通贷 / 特殊贷作资金源 |
| **FIOU** | **FIOU** | 外线/F 类 IOU 源 |

其它历史类型（归还痕迹等）：

| wType | 含义提示 |
|-------|----------|
| RTN_EIOU_TMP | 临时还贷痕迹 |
| RTN_ECHIP_B_L / RTN_ECHIP_B_W | 存卡归还（L/W）；近 7 日 + Status=C 会触发 UI 提示 |
| ROLLING | **被 SourceHistory 排除**（转码明细另表 eRollTran） |
| STORE_* / WIN_* SourceType | 计入 CR 新金额汇总的资金子类 |

**TypeCR 切换：**

- `CASH`：录金额  
- `ECHIP_B`：录存卡记录行（非纯金额框）

### 1.4 Save_Checking（客户端硬门禁）

| # | 条件 | 失败语义 |
|---|------|----------|
| S1 | 代理必填 | 无 AgentCodeIn |
| S2 | 出码类 wRollCombo 必填 | 缺转码组合 |
| S3 | 货币必填 | |
| S4 | 结算货币（可见时） | |
| S5 | 转码卡列表非空 | |
| S6 | 卡转码合计 **≠ 0** | |
| S7 | 出码人 CustCName | OP#40127 |
| S8 | 证件号 wIDNo | |
| S9 | 有资金源金额时：**卡合计 = 资金源** | 加彩必须对齐 |
| S10 | 泥码/扑克提额同理对齐 | |
| S11 | 资金源全空且无 Ratio 且无扑克提 | 无效资金组合 |
| S12 | 泥码不可与其它源同时大操作 | |
| S13 | 国籍省市（中国代理 + 系统开） | |
| S14 | 有 TranType 的卡必须有 OperateRefNo | |
| S15 | 必须点过「输入」按钮 | |
| S16 | 一配一计划警告（可确认继续） | |

> 演示库**只有 eRollTran、没有 eRollingCentreDtl 资金源行**时：列表可能有历史，**新开数仍卡在 S9/S11**。

### 1.5 保存写路径

```text
BeforeSave
  → 组装 TransferCentre 预览（卡 + IOU 备注）
  → Popup 确认
SaveData
  → RollingBatchModel：
       RollingHdr（班次/厅柜/币/BatchGuid/现金码借贷金额拆分…）
       RollingDtl（每张卡 wRolling）
       可选 PitRequest
       可选 Nation
  → SetRollingV2(@pMainCompNo, @pAgentCodeIn, @pBatchGuid, XML…)
```

**spa.SetRollingV2 已知失败语义（静态摘录）：**

| ErrCode/Msg | 含义 |
|-------------|------|
| 操作超时 | 并发/Token |
| Zero Rolling not allowed | 0 转码 |
| 转码组合不存在 | m 出码组合缺（Agent+PlayType+Chip+Curr+ShowType） |
| 转码卡已存在 | 卡重复 |
| 必须为加彩 | 资金源场景类型不对 |
| 资金组合不正确 | Ratio / 源与转码不匹配 |

旁路写：`spa.SetRollingCentre` / `SetRollingCentreDtl` / `SetRollingCentreRatio` / `SetRollingCentreInOut` / `SetRollingCentreChipI*` / `SetRollingCentreResume` / CheckOut 等（结账、暂停、存单进出）。

### 1.6 必挂 RD1–RD10

| 码 | 条件 |
|----|------|
| RD1 | BatchGuid 无效 → Info/History 空 |
| RD2 | eRollingCentreDtl 无非 ROLLING 源 → 资金源桶空 |
| RD3 | eIOU/Special 未挂到 Dtl.EIOU → IOU 桶空 |
| RD4 | Save_Checking S1–S15 任一失败 |
| RD5 | 转码合计 ≠ 资金源（S9） |
| RD6 | 出码组合主数据缺失（SetRollingV2） |
| RD7 | LoginInfo 班次/厅柜/期空 → 写头失败风险 |
| RD8 | 未点输入按钮（S15） |
| RD9 | Pit 跳入缺 ReferRID |
| RD10 | RollingService / SetRollingV2 端点失败 |

---

## 2. PITREQUESTLST（台桌请求 · SUNERP）

### 2.1 链

```text
菜单 PITREQUESTLST
  → PitRequestLstViewModel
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

### 2.2 读 SP

| SP | 库 | 参数要点 |
|----|-----|----------|
| **spq.GetPitRequestList** | **SunERPDB** | CompNo, Cage, Agent, Ticket, 日期, RecStatus, ReferNo, SourceType |
| GetPitRequestListCount | SunERP | 角标计数 |
| GetPitRequestDtl | SunERP | 跳一条龙时带明细 |
| GetPitRequestTransferAllTran | SunERP | 一票多转弹层 |

样例注释：`exec GetPitRequestList 0, '', '', '', NULL, NULL, 'W', ''`

### 2.3 TranType 分流（静态）

| TranType | 栏 | 落地 |
|----------|-----|------|
| CHECKIN | WorkStart | 开一条龙（INSERT/EDIT） |
| ADDCAPITAL | WorkStart | 加彩进一条龙 |
| DEPOSIT | Normal | 码房存款 |
| WITHDRAWAL | Normal | 码房提款 |
| TRANSFER | Normal | 码房转账 |
| RETURN | Normal | 码房（映射 WITHDRAWAL + REPAYMENT） |
| PAYCOMM | Normal | 出粮 Settlement |

### 2.4 写 / 状态

- `spa.SetPitRequestCageAction` / `SetPitRequestCageIVR`（**SUNERP**）  
- 可能连带 BPlay 明细、IVR 密码、FollowUp 同 UUID 批量  
- **P0 提醒：** 登录脊柱要 SUNERP；Pit 列表是**强依赖第二库**的画面，空 SUNERP ⇒ 整菜单空（非 Rollsmary 缺 eRoll）

### 2.5 必挂 PR1–PR7

| 码 | 条件 |
|----|------|
| PR1 | SUNERP 连不上 / 库空 |
| PR2 | GetPitRequestList 日期/Cage/Status 滤光 |
| PR3 | RecStatus 不含当前票状态 |
| PR4 | 菜单未授权 |
| PR5 | 跳码房/一条龙时缺 Agent/Curr/金额上下文 |
| PR6 | SetPitRequestCageAction 失败（状态机） |
| PR7 | UUID 同组未全部 Transfer 完被拦截 |

---

## 3. 码房提交门禁（FINANCIAL_CENTRE 写侧）

### 3.1 链（写）

```text
选 ServiceType + AreaType + 代理 + 金额 + 面板勾选
  → Before_Save（客户端对齐门禁）
  → 可选：日提现限额 GetAgentDailyCashOut → PopupMessageConfirmCashOut
  → 大额 / ByPassIVR 规则
  → TransferCentre / SetChipTran / SetCapitalTran / Mapping / TelebetDtl
  → EastBet 新流：SetTelebetTranDtl + pIsEastBetNewFlow
```

读侧见三模块地图 §2；**本节省提交前检查与写表**。

### 3.2 Before_Save 检查表（与源码注释编号对齐）

| # | 检查 | 适用 |
|---|------|------|
| 1 | ServiceType / AreaType / 代理非空 | 全 |
| 2 | 金额合计 ≥ 1 | 全 |
| 3 | 存卡提款合计 = 金额 | CHIPB 提 |
| 4 | 月息提款合计 = 金额 | MTHINTEREST |
| 5 | 股本提款 = 金额 | CAPITAL |
| 6 | 冻 M 提款 = 金额 | FREEZE |
| 7 | Hold 提款 = 金额 | HOLD |
| 8 | 团 M 提款 = 金额 | GROUPM |
| 9 | 转账分拆合计 = 金额 | TRANSFER |
| 10 | 存单 CHIPI 提款 = 金额 | CHIPI |
| 11 | 还款 ≤ 金额且 > 0 | REPAYMENT |
| 12 | IOU 暂存未取 = 金额 | IOUSTORE |
| 13 | Telebet/EasyBet/SCM 货币必须与请求币一致 | 外线流 |
| 14 | ONETIME_ROLLING 金额 = 申请额（一配一 ≤ 半） | 滚动申请 |
| 66 | ZZS1 代理禁综合月息 | mSysTable AGENTFORUSR |
| 77 | 还款勾选 ≤ 15 张 | REPAYMENT |
| 88 | 自转自限制 | TRANSFER |
| 99 | 无存款人 → 填代理名 | 默认 |

### 3.3 提交后写 SP

| SP | 表 | 场景 |
|----|-----|------|
| **spa.SetChipTran** | **eChipTran** | 存单/存卡 I/U/D；XML 多字段含 Shift/Counter/IOURef/Guid |
| spa.SetChipTranMapping | eChipTranMapping | 存单↔IOU 映射 |
| spa.SetChipTranDtlTelebet | Telebet 明细 | 电投 |
| **spa.SetCapitalTran** | **eCapitalTran** | Hold/Freeze/Capital/月息…；可触发 Agent 升降级 |
| spa.SetCapitalTranFreezeDtl/Source | 冻结明细 | |
| SetTelebetTranDtl / EastBet | 外线 | `IS_EASYBET_V2` SysParam |

### 3.4 CashOut / 授权

- 提/转可走 **GetAgentDailyCashOut**；超阈值弹 **PopupMessageConfirmCashOut**（需 AuthRid）  
- ≥ 20 万 HKD 等与 **IVR / ByPassIVR** 交叉  
- 失败 ≠ 没数据：可能是**限额/授权**，VERIFY 时要分「余额 0」vs「政策拦」

### 3.5 必挂 FS1–FS9

| 码 | 条件 |
|----|------|
| FS1 | Before_Save 金额未对齐（最常见操作失败） |
| FS2 | 面板可见余额 0 却提交（读侧 FC2/FC3） |
| FS3 | 日提现限额未授权 |
| FS4 | EasyBet 币种不一致 |
| FS5 | 还款超 15 张 |
| FS6 | ZZS1 月息禁 |
| FS7 | SetChipTran/SetCapital 业务 ErrMsg |
| FS8 | NonceToken / 并发 |
| FS9 | 班次/厅柜/LoginInfo 不齐 |

---

## 4. 三路径对照（演示数据）

| 目标现象 | 需要 |
|----------|------|
| Pit 列表有票 | **SUNERP** Pit 请求行 + 菜单 |
| Pit→开一条龙能保存 | mAgent + 出码组合 + 转码卡 + **资金源**（或 Ratio）+ 出码人证件 + 班次 |
| 一条龙详情有资金源 | eRollingCentreDtl 非 ROLLING 行 + 联 eChip/eIOU |
| 码房能提交一笔提 | eChip/eCapital 有可选行 + 金额勾选对齐 + 权限 |
| 码房能存 | 写 eChipTran；不依赖 eRollingCentre |

```text
有 eRollTran          → 转码查询/部分明细可能有
有 eRollingCentre 头  → 列表有行
有 Dtl 资金源类型     → 详情 CR/IOU 桶有货
过 Save_Checking      → 才能 SetRollingV2
过 Before_Save        → 才能 SetChip/SetCapital
SUNERP Pit 行         → 台桌请求菜单有货
```

---

## 5. VERIFY（有库时）

```sql
-- Rollsmary：中心与资金源
SELECT TOP 20 wBatchGuid, wAgentCodeIn, wStatus, wCurrCode FROM eRollingCentre ORDER BY wUpdDt DESC;
SELECT wBatchGuid, wType, wTranType, wStatus, wAmount, wRefNo
FROM eRollingCentreDtl WHERE wType <> 'ROLLING' ORDER BY wCurDateTime DESC;

-- 码房可提交库存
SELECT COUNT(*) chip_o FROM eChipTran WHERE wStatus = 'O';
SELECT COUNT(*) hold_o FROM eCapitalTran
WHERE wType='H' AND wTranType='CS' AND wStatus='O' AND ISNULL(wIOURefNo,'')='';

-- SUNERP（在正确库执行）
-- SELECT TOP 20 * FROM …Pit… ORDER BY UpdDT DESC;  -- 表名以 GetPitRequestList 正文为准
```

---

## 6. 源码锚点

| 模块 | 路径 |
|------|------|
| 详情 VM | `RollsMary.Rolling/ViewModel/RollingCenterDtlViewModel.cs`（Save_Checking / SaveData） |
| Pit VM | `RollsMary.Rolling/ViewModel/PitRequestLstViewModel.cs` |
| 码房 VM | `RollsMary.Store/ViewModel/FinancialCentreViewModel.cs`（Before_Save ~2996） |
| SetRollingV2 | `DB-Source Control/.../spa.SetRollingV2.sql` |
| SetChip/Capital | `spa.SetChipTran.sql` / `spa.SetCapitalTran.sql` |
| Pit 列表 | `DB-Source Control/SunERPDB/.../spq.GetPitRequestList.sql` |
| 资金源历史 | `spq.GetRollingCenterSourceHistory.sql` |

---

## 7. 未展开（可下轮）

- SetRollingV2 全文状态机与 eQueProcs 佣金入队  
- CounterRolling（厅柜转码）与 ROLLCENTERDTL 差异  
- AgentSummary_DICJ / Poker 中心 Display 细表  
- 码房 EastBet V2/V3 报文字段字典  
