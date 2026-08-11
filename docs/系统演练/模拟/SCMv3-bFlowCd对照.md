# SCMv3 WebAPI ↔ 码房 bFlowCd 对照（纯静态）

> 程序集：`RollsMary.WebAPI.SCM` · `RollsMary.TeleBet` · `RollsMary.Store`（FinancialCentre）  
> 承接：`DICJ变体-Poker中心-EastBet外线流.md` §3 · `ROLLCENTERDTL-Pit-码房提交门禁.md`  
> 环境：干净库 **无 FundIn 请求行 / 无 SCMv3_API_URL** → 外线开码 = **E1 / EB***，不是码房坏了。

---

## 0. 总览：两条方向

```text
① 外线 → 码房（入站）
   SCM/E城 平台
     → RollsMary.WebAPI.SCM  V2 / V3
     → SUNERP apiSet.SCM_* / spa.*
     → eTelebetTranDtl / Wallet / Props 请求行
     → TeleBet 审批 UI 设 bFlowCd
     → FinancialCentre / Marker / BPlay 出码

② 码房 → 外线（回呼）
   综合理财 Save 成功（IsFlow）
     → 按 bFlowCd 调 SCMv3*Complete / UpdateTelebet*
     → mSysTable.SCMv3_API_URL + /api/v3/common/...
     → 外线关单；SUNERP SetTeleBetApprovalAfterCallApi*
```

| 层 | 位置 | 职责 |
|----|------|------|
| **WebAPI.SCM** | `Controllers/V2/SCMController` · `V3/SCMV3Controller` | 外线 HTTP 入口；写请求/点/离场 |
| **DAO/SP** | `Info/DataAccessObject` · `apiSet.SCM_*`（SUNERP） | 落库；产出 TelebetTranDtlRID |
| **TeleBet VM** | `SCMv3TelbApprovalDtl` 等 | **唯一写 bFlowCd 进 Flow** 的地方 |
| **码房** | `FinancialCentreViewModel` switch | 按 bFlowCd 预填服务类型/币种/会话 |
| **回呼** | `TelebetInfo.CallFundInComplete` 等 | `SCMv3_API_URL` → 外线 Complete |

**本册不覆盖：** WebAPI.SC（服务中心/投诉，与电投出码无关）；Rollex 旧 V1 全量路径细节（见 V2 对照列）。

---

## 1. bFlowCd 字典（码房入口 · 完整）

| bFlowCd | 语义 | 谁设 | 码房 FinancialService 预填 | Save 后回呼 |
|---------|------|------|---------------------------|-------------|
| **Telebet** | 电投 V1 提款 | 旧 Telebet 流 | WITHDRAWAL + Session | SetChipTranDtlTelebet |
| **TelebetB** | 电投 V1 + B 数 | 同上 | WITHDRAWAL 或传入类型 + BPlayRef | Telebet + ChipMapping |
| **Telebet_V2** | 电投 V2 | SCMv3TelbTranLst 等 | 传入 wFinancialServiceType | **UpdateTelebetTranDtl** |
| **TelebetB_V2** | V2 + B 数 | CustomerTelbLst / TelbTranLst | 同上 | 同上 |
| **EasyBet** | 好 E 投（非钱包） | 与 V2 同 case | 同上 | 同上 |
| **EasyBetWallet** | 代理钱包 | TelbAgentWalletTranLst/Dtl | 传入类型 + WalletRowID | **UpdateTelebetAgentWalletTran** |
| **EasyBetWallet_V3** | 会员钱包 V3 | TelebetWalletTranLst | 同上 + UUID | **SetProcessTelebetWalletTranComplete** |
| **SCMv3_EasyBet** | SCM V3 好 E 投确认出码 | SCMv3TelbApproval **TelbTranVer=2** | 钱包 Dtl → 码房 | **SCMv3EasyBetApprovalFundInComplete** |
| **SCMv3_APlay** | SCM V3 A 数出码 | 审批 **TelbTranVer=1** APlay | RollingType **E** | **SCMv3TeleBetApprovalFundInComplete** |
| **SCMv3_BPlay** | SCM V3 B 数出码 | 审批 **TelbTranVer=1** BPlay | RollingType **BE**；禁改部分币 | 同上 |
| **SCMv3_PropsChip** | 道具码 SCM | 审批 Props 确认 | CR→WITHDRAWAL 否则 DEPOSIT | **UpdateTelebetPropsChipTran** |
| **PropsChip** | 道具码本地 | PropsChipTranLst | 同上 | SetPropsChipTran |
| **BPlay** | 本地 B 数 | BPlayLst / TelbTranLst | BTC + BPlayRef | ChipMapping only |
| **IVR_Chip_*** | IVR 提/转/出码 | IVR 入口 | 金额/币预填 | UpdateIVRActionVerifyRequestDtlGuid |

`IS_EASYBET_V2`（mSysTable / GetLoginInfo）：`FinancialCentre` 的 **IsEastBetNewFlow**；影响 TelebetDtl 新字段展示，**不替代 bFlowCd**。

---

## 2. WebAPI.SCM V3 动作 → SP → 后续 bFlowCd

路由：`/api/v3/SCMV3/{actionName}`（`ActionName` 属性；controller 名以部署为准）。

### 2.1 会打开码房 / Marker / BPlay 的「请求类」

| ActionName | DAO → SP（SUNERP） | 落点事实 | 审批后 bFlowCd |
|------------|-------------------|----------|----------------|
| **telebetFundInRequest** | `SCM_ActionTelebetFundInRequest` | eTelebetTranDtl 类 FundIn 请求 | **SCMv3_APlay** 或 **SCMv3_BPlay**（TelbTranVer=1） |
| **easybetFundInRequest** | `SCM_ActionEasybetFundInRequest` | 同上 · EasyBet 路径 | **SCMv3_EasyBet**（TelbTranVer=2） |
| **telebetFundInFromEasyBet** | `SCM_ActionTelebetFundInFromEasyBet` | 好 E→电投划点 | 列表/SMS；不直接设码房 Flow |
| **setTelebetPropsChipTran** | `SCM_ActionPropsChip` | Props 请求 | **SCMv3_PropsChip** |
| **telebetAssignPoint** | `SCM_ActionTelebetAssignPoint` | 赋点 + TranDtl | 钱包/列表；可选后续出码 |
| **telebetPremiumAssignPoint** | `SCM_ActionTelebetPremiumAssignPoint` | 贵宾赋点 | 同上 |
| **gameOperatorFundInOut** | `SCM_TelebetGameOperatorFundInOut` | 操盘出入 | 通常不进 FINANCIAL_CENTRE |

### 2.2 关单 / 离场 / 查询（一般不设 bFlowCd）

| ActionName | SP | 说明 |
|------------|-----|------|
| **telebetFundOut** | `SCM_ActionTelebetFundOut` + `…FundOutProcess` | 提现；可入 Que / SMS |
| **TelebetExit** | `SCM_ActionTelebetExit` | 离场结算 |
| **changeZone** | `SetTelebetChangeZone` | 转区 |
| agentLogin / cageLogin / TelebetCustLogin / upLvlCustLogin | `SCM_Action*Login` | 外线登录 |
| getTelebetWalletBal / Tran / CreditTran | `apiGet.SCM_Get*` | 只读 |
| getCustSummaryBy* | `apiGet.SCM_GetCustSummaryBy*` | 只读 |
| telebetMonitoringSms / op… / startTeleBettingSms | SMS 生成 | 见 Que SMS |
| setPitGamingInfo | `SCM_SetPitGamingInfo` | 海外路纸机；可触 SCMv3_ActionSetPitTran |
| setTelebetRequestAccount | `SCM_SetTelebetRequestAccount` | 开户申请 |
| resendPassword / resetPassword / set*LoginPw | 密码类 | 与码房无关 |

### 2.3 V2 旧入口（对照）

`Controllers/V2/SCMController`：snake_case Action（`telebet_cust_login`、`cust_fundout`、`telebet_agent_assign_point`…）。  
语义对应 V3，但部分仍走 **Rollex `/api/V2/Rollex/*`** 回呼（`TelebetInfo.CallPreFundInComplete`），与 V3 的 `/api/v3/common/fundInComplete` 并存。

干净环境：**V2/V3 任一未部署** → 外线无法入站；码房本地 CHIPB 仍可（无 bFlowCd）。

---

## 3. TeleBet 审批 → bFlowCd 设定链

### 3.1 主路径：`SCMv3TelbApprovalDtlViewModel.px_ProcessAction`

```text
GetTelebetTranFundInRequest 行
  ├─ TelbTranVer == 1
  │    ├─ APlayBuyChip  → bFlowCd = SCMv3_APlay  → SCMv3TelbApprovalInfo → 码房/Marker
  │    ├─ BPlayBuyChip  → bFlowCd = SCMv3_BPlay  → BPlayDtl（Flow）→ 码房
  │    └─ GroupMarker   → SCMv3_ActionExtGrpConfirm（不经 bFlowCd 码房）
  └─ TelbTranVer == 2
       └─ APlayBuyChip  → bFlowCd = SCMv3_EasyBet → TelebetWalletTranDtl → 码房

Props 行 (GetTelebetPropsChipTranList)
  └─ ATELEBETPROPSCHIP → bFlowCd = SCMv3_PropsChip → Props Dtl → 码房
```

确认前可能：`SCMv3_SetTelebetTranDtl` 占座（IsReserved）；拒绝：`CallFundInComplete(..., reject)` 直接回外线。

### 3.2 钱包列表（非审批确认入口）

| VM | bFlowCd |
|----|---------|
| `TelebetWalletTranLstViewModel` | **EasyBetWallet_V3** |
| `TelbAgentWalletTranLst/Dtl` | **EasyBetWallet** |
| `SCMv3TelbTranLst` / Props 列表部分跳转 | **Telebet_V2**（读历史） |

### 3.3 PopupFlow 特殊规则（`PopupFlowWindowViewModel`）

- EasyBetWallet / V3 / SCMv3_EasyBet → Marker 页 `pAgentCodeIn` 校验放宽/特判  
- SCMv3_APlay + FINANCIAL_CENTRE + CheckValue **CHIPB_MARKER** → 出 M 后再开一页码房（DEPOSIT）  
- SCMv3_BPlay Seq=2 → B 数续流  

---

## 4. FinancialCentre 行为摘要

### 4.1 进入（IsFlow switch · 预填）

| bFlowCd 组 | 关键预填 |
|-----------|----------|
| Telebet / TelebetB | SessionID、TelebetRid、客户、金额币 |
| Telebet_V2 / B_V2 / EasyBet | TelebetTranDtlRowID、客户、金额币、TRANSFER 时代理 |
| EasyBetWallet* / SCMv3_EasyBet | WalletRowID / UUID；To 币锁定 |
| SCMv3_APlay | Rolling **E**；TranDtlRowID |
| SCMv3_BPlay / BPlay | Rolling **BE**（仅 SCMv3）；BPlayRef；部分禁改币 |
| SCMv3_PropsChip / PropsChip | CR=WITHDRAWAL 否则 DEPOSIT |

### 4.2 保存成功后（IsFlow && 成功）

| bFlowCd | 后处理 |
|---------|--------|
| Telebet / TelebetB | SetChipTranDtlTelebet；B 加 Mapping |
| Telebet_V2 / B_V2 / EasyBet | UpdateTelebetTranDtl(GUID) → 常接 V2 PreFundInComplete |
| EasyBetWallet | UpdateTelebetAgentWalletTran |
| EasyBetWallet_V3 | SetProcessTelebetWalletTranComplete(UUID) |
| **SCMv3_EasyBet** | **SCMv3EasyBetApprovalFundInComplete**(TranDtl, UUID, Agent) |
| **SCMv3_APlay / SCMv3_BPlay** | **SCMv3TeleBetApprovalFundInComplete**(TranDtl) |
| SCMv3_PropsChip | UpdateTelebetPropsChipTran(RowID, GUID) → prop 区 Complete |
| IVR_* | UpdateIVRActionVerifyRequestDtlGuid |
| BPlay | ChipMapping only |

**外线回呼 URL（出站，非 WebAPI.SCM）：**

| 用途 | 端点（相对 `SCMv3_API_URL`） |
|------|------------------------------|
| FundIn 确认/拒绝 | `/api/v3/common/fundInComplete` |
| Props 区 | `/api/v3/common/propZoneWallet/fundInComplete` |
| V2 兼容 | `/api/V2/Rollex/PreFundInComplete` · `RollexFundOutComplete` … |

code **7013**（已完成）在 RM 侧当成功。本地再调 `SetTeleBetApprovalAfterCallApiFundInComplete`（SUNERP）。

### 4.3 币种门禁（Before_Save #13）

外线流：金额币 **必须 =** 请求 `wCurrCode`（Area O 看 To 币）。违例 → EB3，与 WebAPI 无直接关系。

---

## 5. 端到端对照表（最常用）

| 业务 | 入站 API | SP | 审批 bFlowCd | 码房后处理 | 出站 API |
|------|----------|-----|--------------|------------|----------|
| E城 A 数买码 | telebetFundInRequest | ActionTelebetFundInRequest | SCMv3_APlay | SCMv3TeleBet…Complete | fundInComplete |
| E城 B 数买码 | 同上 | 同上 | SCMv3_BPlay | 同上（经 BPlay 页） | fundInComplete |
| 好 E 投 V3 出码 | easybetFundInRequest | ActionEasybetFundInRequest | SCMv3_EasyBet | SCMv3EasyBet…Complete | fundInComplete 系 |
| 会员钱包出码 | （钱包创建/点） | AssignPoint / Wallet* | EasyBetWallet_V3 | SetProcessTelebetWallet… | 视 SP/WCF |
| 代理钱包 | V2 assign_point 等 | SetTelebetAgentAssignPoint | EasyBetWallet | UpdateAgentWallet | 视实现 |
| 道具码 | setTelebetPropsChipTran | ActionPropsChip | SCMv3_PropsChip | UpdateProps + API | propZoneWallet/fundInComplete |
| 提现/离场 | telebetFundOut / Exit | ActionTelebetFundOut/Exit | （通常无码房 Flow） | — | 平台侧关会话 |

---

## 6. 干净环境必挂（EB + API）

| 码 | 条件 | 现象 |
|----|------|------|
| **EB1** | 无 bFlowCd 当外线开 | 走本地逻辑；会话/外线不关 |
| **EB2** | IS_EASYBET_V2 与真实版本不一致 | 字段/分支错位 |
| **EB3** | 币种 ≠ 请求币 | Before_Save 失败 |
| **EB4** | eTelebet* / EasyBet 会话空 | 审批列表空 = **E1** |
| **EB5** | BPlay 单无效 | SetRolling Invalid BPlay |
| **EB6** | IVR 授权失败 | IVR 流中断 |
| **EB7** | **SCMv3_API_URL** 空或不可达 | 码房本地可能成功，**外线不关单** |
| **EB8** | DICJ 仅 HKD vs 外线多币 | 与 EB3 叠加 |
| **API1** | WebAPI.SCM 未部署 | 外线 FundIn 进不来；审批永远空 |
| **API2** | SUNERP 无 apiSet.SCM_* | 入站 999 |
| **API3** | 仅部署 V2 用 V3 客户端（或相反） | 路由 404 |

```text
干净环境判决序：
  1) 本地码房 CHIPB 能否开？→ 与 SCM 无关
  2) 电投审批列表是否有行？→ 无 = E1/API1（不要报码房 bug）
  3) 有行但 Save 失败？→ EB3/EB5/会话
  4) Save 成功外线仍挂？→ EB7（SCMv3_API_URL / 网络）
```

---

## 7. VERIFY（有库 · 结构/开关，非 L5）

```sql
-- 开关与端点
SELECT wItemCode, wValue FROM mSysTable
WHERE wItemCode IN ('SCMv3_API_URL','IS_EASYBET_V2','IS_EASYBET');

-- 结构（库名以部署为准）
SELECT OBJECT_ID('apiSet.SCM_ActionTelebetFundInRequest'),
       OBJECT_ID('apiSet.SCM_ActionEasybetFundInRequest'),
       OBJECT_ID('apiSet.SCM_ActionTelebetFundOut'),
       OBJECT_ID('apiSet.SCM_ActionTelebetExit');

-- 请求行（干净库期望 0）
-- SELECT COUNT(*) FROM …TelebetTranDtl… WHERE SysStatus IN ('I','S');  -- 表名以库为准
SELECT COUNT(*) FROM eTelebetTranInfo_EasyBet;  -- RollsMary 侧常见表
```

IIS：`RollsMary.WebAPI.SCM` 站点能打开；`GetVersion` / `getVersion` 有响应（不证明业务有数）。

---

## 8. 源码锚点

| 项 | 路径 |
|----|------|
| V3 控制器 | `RollsMary.WebAPI.SCM/Controllers/V3/SCMV3Controller.cs` |
| V2 控制器 | `…/Controllers/V2/SCMController.cs` |
| DAO→SP | `…/Info/DataAccessObject.cs` |
| 审批设 Flow | `RollsMary.TeleBet/…/SCMv3TelbApprovalDtlViewModel.cs` |
| 码房进/出 | `RollsMary.Store/…/FinancialCentreViewModel.cs`（~321 预填 · ~5238 回呼） |
| 出站 FundIn | `RollsMary.Data/Infos/Telebet/TelebetInfo.cs` · `CallFundInComplete` |
| 端点配置 | mSysTable **`SCMv3_API_URL`**；`BaseInfo`/`TelebetInfo` 读取 |
| SP 源控 | `DB-Source Control/SunERPDB/…/apiSet.SCM_*` · `apiGet.SCM_*` |
| 队列 SMS | `telb.SCMv3_GetSMS*` · Queue `API_SUNERP_SCMv3_Process` |
| 东线字典（简） | `DICJ变体-Poker中心-EastBet外线流.md` §3 |

---

## 9. 未展开

- MarkerDtlV2 内 SCMv3_APlay/BPlay 与 CHIPB_MARKER 双页全状态机  
- `spa.SetProcessTeleBetApprovalFundInComplete_*` Begin/End 事务细节  
- V2 Rollex 全路径与 V3 字段 diff  
- EasyBet 日结 SMS / Que 类型全表 → CallExeProcs-SMS类型表 · L4-L5-VERIFY 附录  
- ~~Telebet/SCMv3 只读报表 FunctionCd~~ → **[Telebet-SCMV3报表-FunctionCd拆片.md](./Telebet-SCMV3报表-FunctionCd拆片.md)**

---

## 10. STOP

- **无请求行 = E1**，不是 FINANCIAL_CENTRE 坏。  
- **本地出码成功 ≠ 外线关单**（看 EB7）。  
- 不要伪造 L5「SCMv3 已通」；本册仅静态对照。  
