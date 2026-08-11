# Marker 模块深潜 — 借贷 / 批额 / 存码

> 深潜度：⭐⭐（72 WCF 端点全量 + 4 事实表链 + DICJ 变体 + 报表 30+ SP）  
> 程序集：`RollsMary.Marker`（74 .cs + 25 .xaml）  
> 生成时间：2026-08-08

---

## 1. 一句话职责

借贷（IOU）管理、批额（Credit）控制、存码（Chip Store）操作、特殊贷（Special IOU F/Y）、IOU 罚息、股本（Capital）交易。**是赌博中介系统的核心借贷生命周期管理模块。**

---

## 2. 源码规模

| 维度 | 数量 | 路径 |
|------|------|------|
| C# 源文件 | 74 | `RollsMary/RollsMary.Marker/` |
| XAML 视图 | 25 | 同上 |
| ViewModel 注册 | 17 个 VM | `RollsMary.Marker/ViewModel/ViewModelLocator.cs` |
| WCF 端点 | **72 个唯一 URI** | `RollsMary.Wcf/Interfaces/IMarkerService.cs`（460行） |
| WCF 实现 | 1,489 行 | `RollsMary.Wcf/Services/MarkerService.svc.cs` |
| 数据层 | 1,703 行 | `RollsMary.Data/Infos/Marker/MarkerInfo.cs` |
| 客户端仓库 | IMarkerRepository + MarkerRepository | `RollsMary.Marker/Service/` |
| 关联 SP | ~40 核心 + 报表 30+ | `DB-Source Control/RollsmaryDB/` |

---

## 3. 四大事实表链

```
Marker 不是单一实体，而是 4 条独立收支链：
  eIOUTran       → 标准借贷（贷款管理）
  eSpecialIOUTran → 特殊贷 F/Y（海外站点分桶）
  eCreditTran     → 批额/信贷（预设+到期+扩展）
  eCapitalTran    → 股本/资金（冻结/解冻/月息）
```

### 3.1 贷款管理（eIOUTran）

```text
MARKERLST / MARKERLST_C
  → MarkerLstViewModel → SearchPanel
  → IMarkerService.GetIOUTran_ByCage
  → spq.GetIOUTran_ByCage（主 SP，~1,200行）
  → eIOUTran (+ arch.vwIOUTran)
  → 详情 MARKERDTLV2 / _CH / _F / _Y
```

- **路径证据**：
  - `RollsMary.Marker/ViewModel/MarkerLstViewModel.cs`
  - `RollsMary.Wcf/Interfaces/IMarkerService.cs` §Marker 貸款管理 (#region)
  - `RollsMary.Data/Infos/Marker/MarkerInfo.cs` → `GetIOUTran_ByCage` 方法
  - `DB-Source Control/RollsmaryDB/Stored Procedures/spq.GetIOUTran_ByCage.sql`
- **UI 过滤参数**：代理（含层级）、状态（O/C）、IOU 类型、日期期间、公司/厅柜/地区/币、单号、线组、分页
- **JOIN 链**：mAgent×多 + mUsr + mCompany + mCage + mCustomer + eRollingCentre* + mSettlePeriod
- **归还子表**：`GetIOUTran_Return`（pTranType=R）、`GetIOUTran_Return_MarkerDtl`（详情内嵌归还）

### 3.2 特殊贷 F/Y（eSpecialIOUTran）

```text
SPECIALMARKERLST_F / _Y
  → SpecialMarkerLstViewModel
  → IMarkerService.GetSpecialIOUTranByCage
  → spq.GetSpecialIOUTranByCage
  → eSpecialIOUTran（+ arch.vwSpecialIOUTran）
  → 详情 SPECIALMARKERDTL / 归还 SPECIALMARKERRETURN
```

- **pType = F 或 Y**（页类型区分，不同 TranType List）
- **额外过滤**：Site（mLookup IOUSite Active）、pBetLocation（投注地）、TranType
- **归还链独立**：`GetSpecialIOUTranReturn` + `GetSpecialIOUTranByCage_Return`
- **与 eIOUTran 关系**：`GetSPOrIOUTranForRelation` → 可通过特殊贷关联标准贷
- **路径证据**：
  - `RollsMary.Marker/ViewModel/SpecialMarkerLstViewModel.cs`
  - `RollsMary.Wcf/Interfaces/IMarkerService.cs:75-83`（GetSpecialIOUTranByCage 等）
  - `DB-Source Control/RollsmaryDB/Stored Procedures/spq.GetSpecialIOUTranByCage.sql`

### 3.3 批额/信贷（eCreditTran）

```text
CREDITLST
  → CreditLstViewModel
  → IMarkerService.GetAgentCredit
  → spq.GetAgentCredit
  → eCreditTran（+ eCreditTranPreset 预设额度）
```

- **信贷种类**：A（全部）/ C（U信贷）/ U（股份U信贷）/ S（股份信贷）/ P（外币资金）/ M（月息）/ L（现金贷）/ Y（黄批）/ F（外币信贷）
- **预设额度链路**：
  - `GetCreditTranPresetByAgentCodeIn` → 列表
  - `GetCreditTranPresetByRowID` → 详情
  - `SetCreditTranPreset` → 创建/修改
  - `SetCreditTranPresetAmtDateExtend` → 额度延期
- **额度操作**：
  - `SetCreditTran` → 新增/修改批额
  - `CreditCheckExists` → 查重
  - `CheckAgentIsCanCancelCredit` → 是否可以取消
- **信贷审批列表**：`GetCreditApplicationList` → 审批流程列表
- **路径证据**：
  - `RollsMary.Marker/ViewModel/CreditLstViewModel.cs`
  - `RollsMary.Marker/ViewModel/CreditDtlViewModel.cs`
  - `RollsMary.Marker/ViewModel/CreditDtlPresetViewModel.cs`
  - `RollsMary.Wcf/Interfaces/IMarkerService.cs:17-48`（Credit/SetCreditTran）

### 3.4 股本/资金（eCapitalTran）

```text
股本交易列表
  → CapitalDtlViewModel（注释掉但代码保留）
  → IMarkerService.GetCapitalTran
  → spq.GetCapitalTran
  → eCapitalTran
```

- **操作**：`SetCapitalTran`、`GetCapitalTran_ByRowID`、`GetCapitalTranWithSameRefNo`
- **与借贷关联**：`GetCapitalTranFreezeDtl_Amount_ByRefNoIOUType` → 冻结金额查询
- **路径证据**：
  - `RollsMary.Marker/ViewModel/CapitalDtlViewModel.cs`（注释但代码保留）
  - `RollsMary.Wcf/Interfaces/IMarkerService.cs:27-38`（CapitalTran 系列）

---

## 4. WCF 端点全量分类

IMarkerService 共 **72 个唯一 URI**，按功能组分类：

| 功能组 | 端点数量 | 代表 URI |
|--------|---------|----------|
| **贷款管理 (Marker)** | 12 | `/GetIOUTran_ByCage` `/GetIOUTran_ByRowID` `/GetIOUTran_Return` `/GetIOUTran_Return_MarkerDtl` `/GetIOUTran_BySearch` `/SetIOUTranRoveRefNo` `/GetIOUTranForRoveRefNo` `/GetIOUTran_ByGuid` `/GetIOUTranSource_ByGuid` `/GetIOUTran_Count_WithSameRefNo` `/GetPrintData_IOUTran` `/GetIOUTran_RptAust` |
| **特殊贷** | 5 | `/GetSpecialIOUTranByCage` `/GetSpecialIOUTranReturn` `/GetSpecialIOUTranByCage_Return` `/GetSpecialIOUTran_SameRefNo` `/GetSpecialIOUTran_ByRowId` |
| **批额/信贷** | 10 | `/GetAgentCredit` `/GetAgentCredit_ByFilter` `/GetCreditTran_ByKey` `/SetCreditTran` `/GetCreditTranPresetByAgentCodeIn` `/GetCreditTranPresetByRowID` `/SetCreditTranPreset` `/SetCreditTranPresetAmtDateExtend` `/GetCreditApplicationList` `/CheckAgentIsCanCancelCredit` |
| **股本/资金** | 4 | `/GetCapitalTran` `/GetCapitalTran_ByRowID` `/GetCapitalTranWithSameRefNo` `/SetCapitalTran` |
| **IOU 罚息** | 5 | `/GetIOUPenalty_Grp_FirstRow` `/GetIOUPenaltyGenInfo` `/GetRptIOUPenalty_Dtl` `/GetSpecialIOUPenalty_Dtl` `/GetIOUPenaltyStatus` |
| **跨实体绑定** | 4 | `/CheckBindingBPlayRefNo` `/CheckBindingFBPlayRefNo` `/CheckBindingForeignTourNo` `/CheckBindingOperateRefNo` |
| **IOU 汇总/摘要** | 4 | `/GetIOUCreditSummary` `/GetIOUCreditSummaryV2` `/GetAgentSummary_UpLvInfo` `/GetAgentSelfTotalAmtByAgentCodeIn` |
| **月结贷款配置** | 3 | `/GetIOUBonusWorkList` `/SetIOUBonusWorkList` `/GetIOUBonusWorkListDtl` |
| **电投钱包** | 4 | `/GetTelebetTranDtl` `/SetTelebetTranDtl` `/SetProcessTelebetAgentWalletTran` `/GetTelebetAgentWalletTranByRowID` |
| **SUNERP 跨库** | 4 | `/GetTelebetWalletTranByRowID` `/SetProcessTelebetWalletTran` `/GetAgentOverdueMarkerSummaryByAgentCodeIn` `/GetInstantRebateApplication_ByAgentCodeIn` |
| **杂项** | 17 | `/GenAccessToken` `/ExcelExport` `/GetAgentAuthByCodeIn` `/GetIOUBonusStatus` `/GetAgentIOUContractNoList` `/GetCustWinLossTranOnBoard` `/GetAgentChipSummary_AmountByCurrCode` `/GetAgentSummary_BAmountByCurrCode` `/GetAgentSummary_HoldChipAmtByCurrCode` `/GetChipTran` `/GetAgentCapital` `/GetAgentCredit_AgentSummary` `/GetSpIOUTran_BySearch` `/GetCheckAgentCreditExpireDay` `/GetIOUContractNo` `/GetVwIOUTran_ByRowIDOutStanding` `/GetAgentByCodeIn` `/GetIVRActionVerifyRequestDtlByRid` `/SetIVRActionVerifyRequestDtl` `/GetBPlayTranDtl_Marker` `/GetBlackListInfoByMatchKeyV2` |

- **路径证据**：`RollsMary.Wcf/Interfaces/IMarkerService.cs`（460行全量枚举）

---

## 5. DICJ 变体

### 5.1 进入条件

```text
登录 → Check_RoleFunction("VIEW", "AGENT_SUMMARY_DICJ")
     → LoginInfo.wIsDICJ = true
     → MainViewModel.SetDICJ() 全局裁剪
```

### 5.2 Marker 专用 DICJ 画面

| 主路径 | DICJ 路径 | 差异 |
|--------|----------|------|
| `MARKERLST` / `MARKERLST_C` | `MARKERLST_DICJ` | 列表 SP 相同（GetIOUTran_ByCage），FunctionCd 固定为 MARKERLST_DICJ |
| `MARKERDTLV2` / `_CH` / `_F` / `_Y` | `MARKERDTLV2_DICJ` | 详情 SP 相同，View 用 MarkerDtlV2_DICJView |
| `MarkerLstViewModel` | `MarkerLstViewModel_DICJ` | SetFunctionCodeAndTitle 始终 MARKERLST_DICJ |
| `MarkerDtlV2ViewModel` | `MarkerDtlV2_DICJViewModel` | 强制 MarkerDtlV2_DICJView |

### 5.3 DICJ 报表硬滤 HKD

- `ExRptMarkerReport_DICJ` / `ExRptMarkerTran_DICJ` 结果只保留 `wCurrCode == HKD`
- 报表参数裁剪：`SetDICJ(pFunctionCd, paramList)` 去除非 HKD 参数
- **路径证据**：
  - `RollsMary.Marker/ViewModel/MarkerLstViewModel_DICJ.cs`
  - `RollsMary.Marker/ViewModel/MarkerDtlV2_DICJViewModel.cs`
  - `RollsMary.Data/Infos/Report/IOUReport/ExRptMarkerReport_DICJ.cs`

### 5.4 DICJ 必挂码 MD1–MD8

| 码 | 条件 |
|----|------|
| MD1 | DICJ 列表 FunctionCd≠MARKERLST 导致详情/CH 分支错 |
| MD2 | 菜单无 MARKERLST_DICJ / MARKERDTLV2_DICJ |
| MD3 | eIOUTran 空（与主站 ML1 同） |
| MD4 | SetDICJ 后公司/币滤光 0 行 |
| MD5 | 报表类无 `_DICJ` 回退主类但仍 HKD 预期不符 |
| MD6 | GetRptMarker* 有多币、DICJ 报表只出 HKD 以为「丢数」 |
| MD7 | IS_ENABLE_MARKERV2 关 → 旧 Dtl 路径与 DICJ View 不一致 |
| MD8 | 搜索跳转 VIEW 校验 FunctionCd 与角色不一致 |

---

## 6. Money Center 页签（TransferCentre）

Marker 的写操作不直接叫 SetIOUTran（旧版已注释），而是通过 **TransferCentre（资金中心）** 统一处理：

```text
MARKERDTLV2 → TransferCentre（ViewModel 内部调用）
  → 借/还/股本/月息/冻结 等 ActionType
  → 实际写库走 IRollingService 或 IMarkerService SetCapitalTran/SetCreditTran
```

- `SetIOUTran` 已注释废弃（"沒有用到，改為Set_TransferCentre"）
- 路径证据：`IMarkerService.cs:117-122`（注释段）

---

## 7. 报表体系（~35 SP）

| 报表 SP | 用途 | 事实源 |
|----------|------|--------|
| `spq.GetRptMarker` | 借贷现况报表 | eIOUTran + eSpecialIOUTran + arch |
| `spq.GetRptMarker_Report` | 借贷报表（子模板） |同上 |
| `spq.GetRptMarkerList` | 借贷列表报表 | eIOUTran |
| `spq.GetRptMarkerListTran` | 流水报表 | eIOUTran |
| `spq.GetRptMarkerTran` | 借贷交易报表 | eIOUTran |
| `spq.GetRptMarkerCutPenaltyList` | 罚息切割列表 | eIOUPenalty |
| `spq.GetRptMarkerCutPenalty_AA77770_ChipTranSum` | 罚息切割汇总 | 同上 |
| `spq.GetRptMarkerReturnTypeLst` | 归还类型报表 | eIOUTran 归还 |
| `spq.GetRptSpecialMarker` | 特殊贷报表 | eSpecialIOUTran |
| `spq.GetRptSpecialMarkerCutPenaltyLst` | 特殊贷罚息切割 | eSpecialIOUTran + Penalty |
| `spq.GetMarkerOsList` | 海外借贷现况 | eSpecialIOUTran |
| `spq.GetCreditControlReport` | 信贷控制报表 | eCreditTran |
| `spq.GetCreditControlMarkerAnalysis` | 信贷分析 | eCreditTran |
| `spq.GetCreditControlMarkerAnalysisChart` | 信贷分析图 | eCreditTran |
| `spq.GetCreditControlMarkerDtl` | 信贷明细 | eCreditTran |
| `spq.GetCreditControlMarkerReturnChart` | 归还分析图 | eIOUTran 归还 |
| `spq.GetCreditControlMarkerReturnProportionChart` | 归还比例图 | 同上 |
| `spq.GetCreditControlMarkerSummaryDtl` | 信贷汇总明细 | eCreditTran |
| `spq.GetMD_AgentDataAnalysis_V2_Marker` | MD 代理分析借贷 | eIOUTran |
| `spq.GetMD_AgentDataAnalysis_V2_MarkerComm` | MD 代理分析佣金 | eIOUTran + 佣金 |
| `spq.GetCRMMarkerHistory` | CRM 借贷历史 | eIOUTran |

- **路径证据**：`DB-Source Control/RollsmaryDB/Stored Procedures/spq.GetRptMarker*.sql` ~40 个文件

---

## 8. 数据表速查

| 表/视图 | 用途 | 所属库 |
|----------|------|--------|
| `eIOUTran` | 标准借贷主表 | Rollex（主库） |
| `arch.vwIOUTran` | 归档借贷只读视图 | Rollex |
| `eSpecialIOUTran` | 特殊贷 F/Y 主表 | Rollex |
| `arch.vwSpecialIOUTran` | 归档特殊贷视图 | Rollex |
| `eCreditTran` | 批额主表 | Rollex |
| `eCreditTranPreset` | 预设额度（到期日/金额预配） | Rollex |
| `eCapitalTran` | 股本/资金交易 | Rollex |
| `eChip` | 筹码库存/存码 | Rollex |
| `eIOUPenalty` | 罚息主表 | Rollex |
| `eIOUPenaltyDtl` | 罚息明细 | Rollex |
| `eIOUBonusWorkList` | 月结贷款花红 | Rollex |
| `mAgentIOU` | 代理借贷合同 | Rollex |
| `mLookup`（wType='IOUSite'） | 特殊贷站点维 | Rollex |
| `mCustomer` | 客户信息（LEFT JOIN） | Rollex |
| `eIVRActionVerifyRequestDtl` | IVR 电话验证请求 | Rollex |

---

## 9. 跨模块依赖

```
Marker
  ├── Rolling（转码触发借贷交叉，TransferCentre 实际写库走 IRollingService）
  ├── Settlement（IOU 罚息 → 出粮扣减）
  ├── Agent（代理户口是借贷主体）
  ├── Store（存码 Chip Store 互补）
  ├── CreditControl（信贷审批外部模块）
  ├── SUNERP（电投钱包、即时代理摘要）
  ├── TeleBet / SCMv3（电投钱包交易）
  └── Enquiry（IOU_IOEnquiry 共享 eIOUTran 事实）
```

- **与 Store 交接**：`GetGroupMarkerInfo_ByAgent` / `GetRollTranForGroupMarkerInfo` 在 StoreInfo 中而非 MarkerInfo → 路径：`RollsMary.Data/Infos/Store/StoreInfo.cs:617-651`
- **与 Rolling 交接**：`GetIOUByRollTranNo_PLACE` → 按转码号查借贷

---

## 10. 排障速查

### 10.1 列表层：ML1–ML7 + SM1–SM6 + CR1–CR5

| 码 | 条件 | 判决 |
|----|------|------|
| ML1 | eIOUTran 空 | 事实表无数据 |
| ML2 | 日期/状态/公司厅柜滤光 | 松过滤/扩日期 |
| ML3 | 线组 / 外线隐藏规则 | 切换线组 |
| ML4 | 层级代理码不匹配 | 检查代理层级 |
| ML5 | 快捷搜索路径字段不对 | 换 ByCage 查 |
| ML6 | MarkerService 端点不通 | 检 WCF 连通性 |
| ML7 | 菜单 MARKERLST 未授权 | 授 RoleFunction |
| SM1 | eSpecialIOUTran 空 | 无特殊贷事实 |
| SM2 | pType F/Y 与数据 wType 不符 | 换菜单页签 |
| SM3 | Site/状态/日期 | 扩过滤 |
| SM4 | 与 OsList 相同：站点维 | 检 mLookup IOUSite |
| SM5 | 错开 F/Y 菜单 | 确认页签 |
| SM6 | 归还列表走另一 SP | `GetSpecialIOUTranByCage_Return` |
| CR1 | eCreditTran 空 | 无批额数据 |
| CR2 | 种类开关全关/选错 | 检 List2 选择 |
| CR3 | 代理/公司 | 扩展范围 |
| CR4 | 线组 | 切换 |
| CR5 | 历史开关 pIsShowHistory | 开历史 |

### 10.2 表级字典：M1–M10

| 码 | 条件 | 后果 |
|----|------|------|
| M1 | eSpecialIOUTran / eIOUTran 0 行 | **必 0** |
| M2 | mAgent 0 或 Level 展不开 | INNER 0 |
| M3 | 公司列表与事实 Comp 不交 | 0 |
| M4 | mLookup 无 IOUSite Active | OsList 整表滤光 |
| M5 | 只查过期且 CreditDay 使过期集空 | 0 |
| M6 | CutOff 日早于全部单据 | 0 |
| M7 | LineGrp / ShowLineGrp 过窄 | 0 |
| M8 | Rpt 走 arch 但 arch 空 | 对应段 0 |
| M9 | 无 mSettlePeriod / 无主公司 | 层级 YearMth 错 |
| M10 | 有登录无借贷事实 | 剧本 B：能进窗查必 0 |

### 10.3 统一判决序

```text
借贷列表 0
  1) 事实表是 eSpecialIOU 还是 eIOU？（OsList vs MarkerLst）
  2) 静态：无备份 → M1 停
  3) Lookup IOUSite（特殊贷）、公司多选、截点日、过期勾选
  4) 层级/线组

批额列表 0
  1) eCreditTran 有数？
  2) 信贷种类开关选对？
  3) eCreditTranPreset 预设额度是否已配？

DICJ 下借贷 0
  1) 主站有数？→ E3（SetDICJ 裁非 HKD/非 macau）
  2) 主站也无？→ ML1/M1
  3) 主站有、DICJ 无 → MD4
  4) 菜单 MARKERLST_DICJ 未授权 → MD2
```

---

## 11. 演示数据最小集

| # | 目标 | 条件 |
|---|------|------|
| 1 | MARKERLST 有行 | eIOUTran ≥ 1 条 |
| 2 | MARKERDTLV2 可开 | IS_ENABLE_MARKERV2 = Y |
| 3 | SPECIALMARKERLST_F 有行 | eSpecialIOUTran 有 pType=F |
| 4 | CREDITLST 有行 | eCreditTran ≥ 1 条 |
| 5 | 批额预设可见 | eCreditTranPreset ≥ 1 条 |
| 6 | 借贷详情归还子表有行 | GetIOUTran_Return 返回 ≥ 1 行 |
| 7 | 快速搜索可用 | GetIOUTran_BySearch 可命中 |
| 8 | DICJ 列表可进 | 角色挂 MARKERLST_DICJ + eIOUTran 有 HKD 数据 |
| 9 | 借贷报表可导出 | GetRptMarker 返回 ≥ 1 行 |

### VERIFY SQL

```sql
SELECT COUNT(*) AS iou_cnt FROM eIOUTran;
SELECT COUNT(*) AS special_cnt FROM eSpecialIOUTran;
SELECT COUNT(*) AS credit_cnt FROM eCreditTran;
SELECT COUNT(*) AS preset_cnt FROM eCreditTranPreset;
SELECT COUNT(*) AS capital_cnt FROM eCapitalTran;
SELECT COUNT(*) AS iou_hkd FROM eIOUTran WHERE wCurrCode = 'HKD';

-- DICJ 菜单授权
SELECT mf.wFunctionCd FROM mFunction mf
WHERE mf.wFunctionCd IN ('MARKERLST_DICJ','MARKERDTLV2_DICJ')
  AND mf.wStatus = 'A';
```

---

## 12. 源码锚点全量

| 项 | 路径 |
|----|------|
| WCF 接口 | `RollsMary.Wcf/Interfaces/IMarkerService.cs`（72端点） |
| WCF 实现 | `RollsMary.Wcf/Services/MarkerService.svc.cs`（1,489行） |
| 数据层 | `RollsMary.Data/Infos/Marker/MarkerInfo.cs`（1,703行） |
| 客户端仓库 | `RollsMary.Marker/Service/MarkerRepository.cs` |
| 客户端仓库接口 | `RollsMary.Marker/Service/IMarkerRepository.cs` |
| VM 注册 | `RollsMary.Marker/ViewModel/ViewModelLocator.cs`（17 VM） |
| 贷款列表 VM | `RollsMary.Marker/ViewModel/MarkerLstViewModel.cs` |
| 贷款详情 VM | `RollsMary.Marker/ViewModel/MarkerDtlV2ViewModel.cs` |
| DICJ 列表 VM | `RollsMary.Marker/ViewModel/MarkerLstViewModel_DICJ.cs` |
| DICJ 详情 VM | `RollsMary.Marker/ViewModel/MarkerDtlV2_DICJViewModel.cs` |
| 特殊贷列表 VM | `RollsMary.Marker/ViewModel/SpecialMarkerLstViewModel.cs` |
| 特殊贷详情 VM | `RollsMary.Marker/ViewModel/SpecialMarkerDtlViewModel.cs` |
| 批额列表 VM | `RollsMary.Marker/ViewModel/CreditLstViewModel.cs` |
| 批额详情 VM | `RollsMary.Marker/ViewModel/CreditDtlViewModel.cs` |
| 批额预设 VM | `RollsMary.Marker/ViewModel/CreditDtlPresetViewModel.cs` |
| 股本详情 VM | `RollsMary.Marker/ViewModel/CapitalDtlViewModel.cs` |
| 罚息状态 VM | `RollsMary.Marker/ViewModel/IOUPenaltyStatusViewModel.cs` |
| 花红列表 VM | `RollsMary.Marker/ViewModel/IOUBonusLstViewModel.cs` |
| 单号迁移 VM | `RollsMary.Marker/ViewModel/MarkerRoveRefNoLstViewModel.cs` |
| 归还详情 VM | `RollsMary.Marker/ViewModel/MarkerReturnDtlViewModel.cs` |
| 特殊贷归还 VM | `RollsMary.Marker/ViewModel/SpecialMarkerReturnViewModel.cs` |
| DataContext | `RollsMary.Data/DataContext/MarkerContext/MarkerDataContext` |
| 报表 DICJ | `RollsMary.Data/Infos/Report/IOUReport/ExRptMarker*_DICJ.cs` |
| 全局 DICJ | `RollsMary.Core/.../LoginViewModel.cs`（wIsDICJ）+ `MainViewModel.SetDICJ` |
| SP 核心 | `DB-Source Control/RollsmaryDB/Stored Procedures/spq.GetIOUTran_ByCage.sql` |
| SP 特殊贷 | `DB-Source Control/RollsmaryDB/Stored Procedures/spq.GetSpecialIOUTranByCage.sql` |
| SP 报表主 | `DB-Source Control/RollsmaryDB/Stored Procedures/spq.GetRptMarker.sql` |

---

## 13. 已发现的风险/坑

| # | 风险 | 说明 |
|----|------|------|
| R1 | SetIOUTran 已废弃 | 被 TransferCentre 模式替代，所有写操作走资金中心 |
| R2 | 特殊贷站点依赖 mLookup | IOUSite 为空则 OsList 整表 0 行（M4） |
| R3 | DICJ FunctionCd 比较坑 | MARKERLST_DICJ ≠ MARKERLST，详情分支可能走错 CH 路径（MD1） |
| R4 | 报表 DICJ 硬滤 HKD | 有非 HKD 数据 + DICJ 报表 = 「丢数」错觉（MD6） |
| R5 | 批发额种类开关多 | 信贷种类有 9 种，全关则 0（CR2） |
| R6 | CapitalTran VM 已注释 | CapitalDtlViewModel 和 CapitalTranWithdrawViewModel 在 VM 注册中已注释 |
| R7 | arch 视图开关 | 历史数据可切换 UseArch 标志，但干净库 arch 空导致对应段 0（M8） |
| R8 | 电投钱包在 Marker 内 | TelebetAgentWalletTran 逻辑挂在 Marker 下，跨 SUNERP 库 |

---

## 14. 与其他模块深潜文档的关系

| 文档 | 关系 |
|------|------|
| `Rolling.md` | 转码触发借贷交叉（Pit→Marker）、TransferCentre |
| `Settlement.md` | IOU 罚息 → 出粮扣减 |
| `Master.md` | 代理户口（mAgent）是借贷主体 |
| `DB-项目对比.md` | IOU/Credit SP 在主库 Rollex.Db |
| `SignalR-IM-深潜.md` | 电投钱包 IVR 验证请求关联 |
