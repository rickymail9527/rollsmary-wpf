# Settlement 模块深潜

> 字面「结算/出粮」——实际是**佣金生命周期中枢**：佣金设定→生成→出粮发放→罚息→积分调账→月结闭环。  
> 焦点：ISettlementService 146 端点全量 / 佣金设定链 / 出粮管理链 / 即出 / 队列消费 / 跨库 SUNERP / DICJ 变体。  
> 深潜度：⭐⭐（全量 WCF 端点枚举 + 佣金三链对照 + 队列机制 + 排障判决序）

---

## 目录

1. [总览](#1-总览)
2. [WCF 端点全量](#2-wcf-端点全量)
3. [佣金设定链 — SettleItemSet](#3-佣金设定链--settleitemset)
4. [出粮管理链 — SettleTran](#4-出粮管理链--settletran)
5. [即出链 — SettleInstant](#5-即出链--settleinstant)
6. [IOU 罚息链 — IOUPenalty](#6-iou-罚息链--ioupenalty)
7. [积分/调账链 — BFTran & BonusPoints](#7-积分调账链--bftran--bonuspoints)
8. [月结链 — MthEnd](#8-月结链--mthend)
9. [酒水/其他设定链](#9-酒水其他设定链)
10. [永利积分 / 特殊佣金 — 跨库 SUNERP](#10-永利积分--特殊佣金--跨库-sunerp)
11. [队列机制 — eQueProcs → Generate](#11-队列机制--equeprocs--generate)
12. [数据表全量](#12-数据表全量)
13. [SP 速查](#13-sp-速查)
14. [排障判决序](#14-排障判决序)
15. [演示数据最小集](#15-演示数据最小集)
16. [VERIFY SQL](#16-verify-sql)
17. [源码锚点](#17-源码锚点)

---

## 1. 总览

### 1.1 模块规模

| 维度 | 数值 |
|------|------|
| 项目路径 | `RollsMary/RollsMary.Settlement/` |
| 文件数 | 192（139 .cs + 53 .xaml） |
| WCF 端点 | **146** 声明（143 唯一 URI） |
| 数据层 | `SettlementInfo.cs` — 2,889 行 |
| WCF 实现 | `SettlementService.svc.cs` — 2,353 行 |
| 客户端仓库 | `SettlementRepository.cs` — 1,911 行（异步 WCF 代理） |
| UI 画面 | 53 xaml → ~29 独立功能画面 |
| ViewModel | 50+ VM 文件 |

> 路径：`RollsMary/RollsMary.Settlement/Service/SettlementRepository.cs`（1,911 行）  
> 路径：`RollsMary/RollsMary.Data/Infos/Settlement/SettlementInfo.cs`（2,889 行）  
> 路径：`RollsMary/RollsMary.Wcf/Services/SettlementService.svc.cs`（2,353 行）

### 1.2 三条主链 + 辅助链

```text
① 佣金设定（费率表）
   SETTLEITEMSETLST / V2 / Drink/Other/Outline/BPlay
   → eSettleItemSet (+Level/Version/V2/LevelVersionDtl)
   ← 转码后 Que：SETSETTLEITEMSET → Generate

② 出粮管理（月结发放清单）
   SETTLETRANLST / SETTLETRANCOMPLEXLST(_DICJ)
   → eSettleTran (+Dtl/DtlSum/TryRun/Instant)
   ← 月结批处理 SetMthEndInfo

③ 即出（即席结佣）
   SETTLEINSTANT / V2 / V3 / CardSet / CommSet
   → eSettleInstant / eSettleTranInstant
   ← 独立于月结流程

辅助链：
④ IOU 罚息：eIOUPenalty（借贷逾期罚）→ SetPenaltyCentre
⑤ 积分调账：eBFTran / eBonusPoints
⑥ 月结汇率：eMthEndFxRate
⑦ 酒水设定：eSettleItemDrinkSet
⑧ 薪资结算：SALARYSETTLEMENTLST
⑨ 永利积分（SUNERP 跨库）：AgentWynnPointSpecialSet
⑩ 特殊佣金（SUNERP 跨库）：SpecificCommissionApplication / ReturnedCommissionApplication
```

### 1.3 核心依赖

| 依赖模块 | 如何交互 |
|----------|----------|
| **Rolling** | 转码成功 → SetQueProcs(SETSETTLEITEMSET) → Generate → eSettleItemSet |
| **Queue** | eQueProcs Type=SETSETTLEITEMSET → ExecuteQueProcs → spa.SetSettleItemSetGenerate |
| **Accounting** | 月结 setMthEndInfo → GlVou 凭证 + 报表 |
| **Agent** | GetAgentByCode / GetAgentByCodeWithStatus（跨模块共用） |
| **Marker** | IOU Penalty 数据源（eIOUTran → Penalty） |
| **Poker** | PokerSettleItemSet / PokerComm（SUNERP 跨库） |
| **Master** | mSettlePeriod / mCompany / mCage（期/公司/厅柜依赖） |
| **SUNERP** | WynnPoint / SpecificCommission / ReturnedCommission（独立 DB） |

---

## 2. WCF 端点全量

> 接口路径：`RollsMary/RollsMary.Wcf/Interfaces/ISettlementService.cs`（146 端点声明）

### 2.1 按功能组分类

| 功能组 | 端点数 | 代表端点 |
|--------|--------|----------|
| 佣金设定 | 8 | GetSettleItemSet / SetSettleItemSet / GetSettleItemSetOther / GetOutLineSettleItemSet / GetSettleItemDrinkSetLst / SetSettleItemSet_Special / CheckSettleItemFinish |
| 出粮管理 | 12 | GetSettleTran / GetSettleTranComplexLst / GetSettleTranComplexLst_HKD / GetSettleTranDtlSum / GetSettleTranMgmDtl / GetSettleTranExpense / SetProcessSettleTran / SetSettleTran / SetSettleTranPaid / SetSettleTranAdminMode / GetSettleTranByGuid / GetSettleTranMthForOpenTranRequest |
| 即出 | 21 | GetSettleInstantSet / SetSettleInstantSet / GetSettleInstantInfo / SetSettleInstant / V2 / V3 / V3_ByTranNo / GetSettleInstantRolling / V2 / V3 / V3_ByTranNo / GetSettleInstantPointExpense / GetSettleInstantPrintOut / SetUpdateInstantConfirmPrintOut / SetUpdateCustomerForSettleTranInstant / GetSettleInstantCardSetLst / SetSettleInstantCardSet / SetSettleInstantCardSetProcess / GetSettleInstantCommSetLst / SetSettleInstantCommSet / SetSettleInstantCommSetProcess / GetSettleInstant_ChipTranGuid |
| IOU 罚息 | 15 | GetIOUPenaltyList / GetIOUPenaltyRtnList / GetIOUPenalty_ByRowID / GetIOUPenaltyRtn / GetIOUPenaltyDailyDtl / GetIOUTran_ByRefNo / GetSpecialIOUTran_ByRefNoType / SetProcessIOUPenalty / SetIOUPenalyteSet / GetIOUPenaltySetList / GetIOUPenaltyOutstanding / GetIOUTran_Remain / UpdIOU_CreditDay_Rate / SetPenaltyCentre |
| BF 积分 | 8 | GetBFTran / GetBFTran_ByRowId / GetBFTranRtn_ByBFRID / GetBFTranOutStanding / SetBFTran / GetBFTranLst / GetBFTranTransfer_ByRowID / GetBFTranTransferLst / SetProcessBFTranTransfer / GetBFTran_ByGuid |
| BonusPoints | 6 | GetBonusPoints / GetBonusPoints_ByRowID / SetBonusPoints / GetBonusPointsLog / SetBonusPointsLog / GenBonusPoints |
| 月结 | 8 | GetMthEndPeriod / GetMthEndServiceLog / GetMthEndInfo / GetMthEndRecCount / spzDelMthEndInfo / GetMthEndFxRate / SetMthEndFxRate / GetEasyBetMthEndInfo / SetEasyBetMthEndSettle |
| 代理/户口 | 5 | GetAgentByCode / GetAgentByCodeWithStatus / GetAgentByCodeIn / GetAgentCommByDrinkGrp / GetAgentSummary_IOUStatus |
| 查询/通用 | 13 | GetCommissionSummary / GetCommissionCard / GetCompRateByLineGrp / GetComplexCommSummary / GetGroupMarkerSettle / GetGroupMarkerSettleDtl / SetGroupMarkerSettle / SetGroupMarkerTrade / GetChip / GetChip_ByLocation / GetChip_ByCompNo / GetRollType / GetRollingAgentForMonthlyAdjust / SetProcessRollingAgentForMonthlyAdjust |
| 客户 | 3 | GetCustomerByAgentCodeIn / GetCustomerForST / UpdateCustomerForSettleTranInstant |
| 报表/导出 | 4 | GenAccessToken / ActiveRpt / ExcelExport / GetServiceLog |
| 其他 | 10 | GetSettleLocationPeriod / GetSettlementCurrList / GetSettlePeriodList / WriteUserEnquiryLog / UpdateMSYSValueByRowID / SetAdditionalFeeExpTran / GeteSettleTranAdditionalFee / SetProcesseSettleTranAdditionalFee / GetShiftAuthHasRight / GetSMSSentSuccessful |
| 存码利息 | 7 | GetCalcChipTranInterest / GetChipIntTmpBatchNo / GetChipIntTmpCount / GetChipTranForInterestCount / GetChipTranForChkDuplicateRunInterestCount / GetChipTranForInterest / GetInterestRate / GetChipTranInterest |
| 永利积分(SUNERP) | 4 | GetAgentWynnPointSpecialSetLst / GetAgentWynnPointSpecialSetByRowID / SetProcessAgentWynnPointSpecialSet / GetWynnPointByAgent |
| 特殊佣金(SUNERP) | 1 | GetSpecificCommissionApplicationAgentAndAgentFollowDetail |
| 即出马尼拉 | 1 | GetSettleInstantSetManila |
| spq 直接 | 1 | spqGetSettleInstantInfo |
| **总计** | **~113** 非重复 + 重复模板 = **146** 声明 |

> 注：存在 3 个 UriTemplate 重复（GetSettlementCurrList / SetPenaltyCentre 各被两个方法声明），故 146 声明 → 143 唯一 URI。

### 2.2 端点全量索引

```
GetChip, GetRollType, GetSettleItemSet, SetSettleItemSet,
GetSpecificCommissionApplicationAgentAndAgentFollowDetail,
GetAgentByCode, GetAgentByCodeWithStatus, GenAccessToken, ActiveRpt, ExcelExport,
GetIOUPenaltyList, GetIOUPenaltyRtnList, GetIOUPenalty_ByRowID, GetIOUPenaltyRtn, GetIOUPenaltyDailyDtl,
GetIOUTran_ByRefNo, GetSpecialIOUTran_ByRefNoType, SetProcessSettleItemDrinkSet, SetProcessIOUPenalty,
GetSettleItemDrinkSetLst, GetSettleItemDrinkSet, SetIOUPenaltyOutstanding,
GetSettleItemSetOther, GetSettleItemSetOther_ByRowID, SetSettleItemSetOther,
GetIOUPenaltySetList, GetBFTran, GetBFTran_ByRowId, GetBFTranRtn_ByBFRID,
GetBFTranOutStanding, SetBFTran, SetAdditionalFeeExpTran, SetIOUPenalyteSet, UpdIOU_CreditDay_Rate,
GetRollingAgentForMonthlyAdjust, SetProcessRollingAgentForMonthlyAdjust,
GetSettleInstantSet, SetSettleInstantSet,
GetSettleInstantPointExpense, GetSettleInstantPointExpense_ByTranNo, GetCompRateByLineGrp,
GetSettleTran, GetCommissionSummary, GetSettleTranDtlSum, GetSettleLocationPeriod,
GetCommissionCard, GetAgentSummary_IOUStatus, UpdateMSYSValueByRowID,
UpdateCustomerForSettleTranInstant, SetProcessSettleTran, SetSettleTran, GetMthEndPeriod,
WriteUserEnquiryLog, GetSettlementCurrList, GetSettlementCurrLst,
CheckSettleItemFinish, GetMthEndServiceLog, GetMthEndInfo, GetMthEndRecCount, spzDelMthEndInfo,
GetSettleInstantInfo, SetSettleInstant, SetSettleInstantV2,
GetSettleInstantRolling, GetSettleInstantRollingDtl, GetSettleInstantRollingV2,
GetSettleInstantPrintOut, SetUpdateInstantConfirmPrintOut, SetUpdateCustomerForSettleTranInstant,
GetSettleTranInstant, GetSettleTranInstantBySettleTranNo, GetSettleTranByGuid,
GetCustomerByAgentCodeIn, GetCustomerForST, GetGroupMarkerSettle, GetGroupMarkerSettleDtl,
SetGenGroupMarkerSettleRt, SetGroupMarkerSettle, GetSettlePeriodList,
GetAgentByCodeIn, GetAgentCommByDrinkGrp,
GetCalcChipTranInterest, GetChipIntTmpBatchNo, GetChipIntTmpCount,
GetChipTranForInterestCount, GetChipTranForChkDuplicateRunInterestCount,
GetChipTranForInterest, GetInterestRate, GetChipTranInterest,
spqGetSettleInstantInfo, GetAgentByCodeIn, GetBonusPoints, GetBonusPoints_ByRowID,
SetBonusPoints, GetBonusPointsLog, SetBonusPointsLog, GenBonusPoints,
GetComplexCommSummary, GeteSettleTranAdditionalFee, SetProcesseSettleTranAdditionalFee,
GetSettleTranComplexLst, GetSettleTranMgmDtl, GetDefaultInstantCardByAgentCodeIn,
SetSettleTranPaid, GetSettleTranByGuid, SetPenaltyCentre, GetMthEndFxRate, SetMthEndFxRate,
SetSettleTranAdminMode, GetOutstandingBFPointListByAgent_Settlement, GetIOUTran_Remain,
GetBFTranLst, GetBFTranTransfer_ByRowID, GetBFTranTransferLst, SetProcessBFTranTransfer, GetBFTran_ByGuid,
GetSettleTranExpense, SetGroupMarkerTrade, GetChip_ByLocation, SetSettleItemSet_Special,
GetEasyBetMthEndInfo, GetServiceLog, SetEasyBetMthEndSettle,
GetSettleInstantCommSetLst, SetSettleInstantCommSet, SetSettleInstantCommSetProcess,
GetSettleInstantCardSetLst, SetSettleInstantCardSet, SetSettleInstantCardSetProcess,
GetSettleInstantCardSetLst_ByAgent, GetSettleInstantRollingV3, GetSettleInstantRollingV3_ByTranNo,
SetSettleInstantV3, SetSettleInstantV3_ByTranNo, GetChip_ByCompNo, GetOutLineSettleItemSet,
GetSettleTranMthForOpenTranRequest, GetSettleTranComplexLst_HKD, GetSettleInstant_ChipTranGuid,
GetAgentWynnPointSpecialSetLst, GetAgentWynnPointSpecialSetByRowID, SetProcessAgentWynnPointSpecialSet, GetWynnPointByAgent,
GetSMSSentSuccessful, GetSettleInstantSetManila, GetIOUPenalty, GetShiftAuthHasRight
```

> 路径：`RollsMary/RollsMary.Wcf/Interfaces/ISettlementService.cs`（742 行，146 端点全量枚举）

---

## 3. 佣金设定链 — SettleItemSet

### 3.1 UI 入口

| FunctionCd | 画面 | ViewModel | 说明 |
|------------|------|-----------|------|
| SETTLEITEMSETLST | 佣金设定表 | SettleItemSetLstViewModel | V1 设定（含 Chip/Play 维度） |
| SETTLEITEMSETDTL | 佣金设定详情 | SettleItemSetDtlViewModel | 单代理设定明细编辑 |
| SUNERP_SETTLEITEMSETLSTV2 | 佣金设定 V2 | SettleItemSetLstV2ViewModel | V2（无 Chip/Play 维度，React 壳） |
| SETTLEITEMSETDRINKLST | 酒水设定表 | SettleItemSetDrinkLstViewModel | 酒水费率 |
| SETTLEITEMSETOTHERLST | 其他设定表 | SettleItemSetOtherLstViewModel | 其他项设定 |
| SETTLEOUTLINEITEMSETLST | 海外佣金设定 | SettleOutlineItemSetLstViewModel | 海外线 |
| SETTLECOMMISIONENQUIRY | 月结佣金查询 | SettleCommisionEnquiryViewModel | Enquiry 模块查询 |

> 路径：`RollsMary/RollsMary.Settlement/ViewModel/SettleItemSetLstViewModel.cs`  
> 路径：`RollsMary/RollsMary.Settlement/ViewModel/SettleItemSetLstV2ViewModel.cs`  
> 路径：`RollsMary/RollsMary.Enquiry/ViewModel/SettleCommisionEnquiryViewModel.cs`

### 3.2 数据链

```text
SETTLEITEMSETLST
  → SettleItemSetLstViewModel
  → SearchPanel：公司/期/码种/币/类型(I/D/OD)/状态/代理…
  → SettlementRepository.GetSettleItemSet(pRt)
  → ISettlementService /GetSettleItemSet (WCF POST)
  → SettlementInfo.GetSettleItemSet → SettlementDataContext
  → spq.GetSettleItemSet
  → eSettleItemSet（+ mAgent/mSettlePeriod/mChip/mRollType/mCompany 联查）
  → 默认表 + 个人表两套 DataList 分开展示
```

### 3.3 核心表

| 表 | 角色 |
|----|------|
| **eSettleItemSet** | V1 佣金设定主事实（含 wChipCode/wPlayTypeCode） |
| **eSettleItemSetV2** | V2 佣金设定（无 Chip/Play 维度，OP#29498 变更） |
| eSettleItemSetLevel | 层级设定 |
| eSettleItemSetVersion / VersionDtl | 版本管理 |
| eSettleItemSetV2Version / V2VersionDtl | V2 版本 |
| eSettleItemSetLevelVersionDtl | 层级版本明细 |
| eBPlaySettleItemSet / Level | B 数专用设定 |
| eSettleItemSetOther | 其他项设定 |
| eSettleItemDrinkSet | 酒水设定 |
| arch.vwSettleItemSet* | 各表归档视图 |

> 路径：`DB-Source Control/RollsmaryDB/Tables/dbo.eSettleItemSet.sql`  
> 路径：`DB-Source Control/RollsmaryDB/Tables/dbo.eSettleItemSetV2.sql`

### 3.4 佣金生成 — 队列机制

```text
转码成功 (SetRollingV2)
  │
  ├─ 检查：当前 eSettleItemSet 中 Type='OD' 的行数
  │       是否等于本次 RollType 数
  │
  ├─ 等于：已有完整设定，不入队
  └─ 不等于：SetQueProcs('SETSETTLEITEMSET')
              │ INSERT eQueProcs Status='O'
              │ wSpName='spa.SetSettleItemSetGenerate'
              ▼
          后台 ExecuteQueProcs(RowID)
              │ EXEC spa.SetSettleItemSetGenerate ...
              ▼
          写入 eSettleItemSet（+ 可能 V2 / eBPlaySettleItemSet）
```

> 路径：`DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetQueProcs.sql`（SETSETTLEITEMSET 段）  
> 路径：`DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetSettleItemSetGenerate.sql`  
> 路径：`DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetSettleItemSetV2Generate.sql`

### 3.5 排障 SI1–SI8

| 码 | 条件 | 判法 |
|----|------|------|
| SI1 | eSettleItemSet 0 行 | 无转码 或 队列未消费 |
| SI2 | YearMth/Comp/Cage 与数据 Effect 期不符 | 确认代理生效年月范围 |
| SI3 | pType I/D 与查询错位 | I=个人设定/D=默认设定 |
| SI4 | 代理/线组滤光 | LoginInfo.wLineGrp 检查 |
| SI5 | 菜单未授权 | FunctionCd 权限 |
| SI6 | V2 React 壳 vs V1 数据 | V2 走独立表 eSettleItemSetV2 |
| SI7 | Generate 未跑（队列 O） | eQueProcs Status='O' |
| SI8 | OD 设定已齐但本次转码是新增 RollType | 不会自动 Gen，需手工 util |

---

## 4. 出粮管理链 — SettleTran

### 4.1 UI 入口

| FunctionCd | 画面 | ViewModel | 说明 |
|------------|------|-----------|------|
| SETTLETRANLST | 出粮管理 | SettleTranLstViewModel | 月结出粮列表 |
| SETTLETRANCOMPLEXLST | 综合出粮 | SettleTranComplexLstViewModel | 综合出粮（含 TryRun） |
| SETTLETRANCOMPLEXLST_DICJ | 综合出粮 DICJ | SettleTranComplexLst_DICJViewModel | DICJ 版本（HKD 裁剪） |
| SETTLETRANCOMPLEXPREVIEW | 综合出粮预览 | SettleTranComplexPreviewViewModel | 预览模式 |
| SETTLETRANINSTANTLST | 即出流水 | SettleTranInstantLstViewModel | 即出交易流水 |
| SETTLETRANADMINMODE | 出粮管理维护 | SettleTranAdminModeViewModel | 管理员模式编辑 |
| SETTLETRANADDITIONALFEESETLST | 附加费设定 | SettleTranAdditionalFeeSetLstViewModel | 出粮附加费 |

> 路径：`RollsMary/RollsMary.Settlement/ViewModel/SettleTranLstViewModel.cs`  
> 路径：`RollsMary/RollsMary.Settlement/ViewModel/SettleTranComplexLstViewModel.cs`  
> 路径：`RollsMary/RollsMary.Settlement/ViewModel/SettleTranComplexLst_DICJViewModel.cs`

### 4.2 数据链

```text
SETTLETRANLST
  → SettleTranLstViewModel
  → GetSettleLocationPeriod(LineGrp, LocationGrp)  ← 加载可用期列表
  → LoadData → GetSettleTran(YearMth, Line, Agent, Paid…, Status, ShowType, 分页)
  → spq.GetSettleTran
  → eSettleTran (+Dtl/DtlSum 联查)
  → 打印 rSalarySummary 等报表

SETTLETRANCOMPLEXLST
  → GetSettleTranComplexLst（含 TryRun 试算 + 外线隐藏逻辑）
  → spq.GetSettleTranComplexLst
  → eSettleTran 族 + eSettleTran*_TryRun（试算影表）
  → DICJ 版：HKD 全局裁剪（非 HKD/macau 数据不可见）
```

### 4.3 核心表

| 表 | 角色 |
|----|------|
| **eSettleTran** | 出粮单头（年月、代理、佣金/酒水分项、支付状态、UpdBy/ActionCode…） |
| **eSettleTranDtl** | 出粮明细 |
| **eSettleTranDtlSum** | 出粮汇总 |
| **eSettleTran_TryRun** | 试算头表（综合出粮 Preview） |
| eSettleTranDtl_TryRun | 试算明细 |
| eSettleTranDtlSum_TryRun | 试算汇总 |
| eSettleTranPointSum_TryRun | 试算积分汇总 |
| eSettleTranBPointPay / _TryRun | 积分支付 |
| eSettleTranPokerComm / _TryRun | 扑克佣金 |
| eSettleTranIOUSpecialComm / _TryRun | 特殊借贷佣金 |
| eSettleTranAdditionalFee | 附加费 |
| arch.vwSettleTran* | 各表归档视图 |
| vwSettleTran* | 实时视图 |

> 路径：`DB-Source Control/RollsmaryDB/Tables/dbo.eSettleTran.sql`  
> 路径：`DB-Source Control/RollsmaryDB/Tables/dbo.eSettleTran_TryRun.sql`

### 4.4 ShowType 过滤

出粮管理 ShowType 注释：**BFExp / NoComm / HaveComm**  
- **BFExp**：仅显示有积分费用的记录
- **NoComm**：仅显示无佣金记录
- **HaveComm**：仅显示有佣金记录

> 此过滤在 SP 层实现，不同 ShowType 走不同 WHERE 分支。

### 4.5 排障 ST1–ST9

| 码 | 条件 | 判法 |
|----|------|------|
| ST1 | eSettleTran 0 行 | 月结未跑（SetMthEndInfo 未执行） |
| ST2 | YearMth 与数据不符 | 空串时 SP 取当前班次年月 |
| ST3 | LineGrp/Location/支付公司滤光 | LoginInfo 检查 |
| ST4 | Status/ShowType 滤光 | 确认查询条件 |
| ST5 | 外线隐藏规则（Complex） | 外线代理特定月份被隐藏 |
| ST6 | 菜单未授权 | FunctionCd 权限 |
| ST7 | TryRun 与正式表看错 | Complex 的 Preview vs 正式模式 |
| ST8 | 打印链路报表参数缺 Agent/YearMth | 打印参数预填 |
| ST9 | DICJ 版无数据 | 全局 HKD 裁剪（非 HKD/macau 全滤） |

---

## 5. 即出链 — SettleInstant

### 5.1 UI 入口（多版本并存）

| FunctionCd | 画面 | 说明 |
|------------|------|------|
| SETTLEINSTANT | 即出 V1 | 原始即出 |
| SETTLEINSTANTV2 | 即出 V2 | 迭代版 |
| SETTLEINSTANTV3 | 即出 V3 | 最新版（含用户/代理/客户控件、FxRate、积分） |
| SETTLEINSTANTV3_BYTRANNO | 即出 V3 按流水号 | 按 TranNo 查询 |
| SETTLEINSTANTMANAGEMENT | 即出管理 | 即出佣金设定管理 |
| SETTLEINSTANTSETLST | 即出设定列表 | mSettleInstantSet |
| SETTLEINSTANTCARDSETLST | 即出卡设定 | mSettleInstantCardSet |

> 路径：`RollsMary/RollsMary.Settlement/ViewModel/SettleInstantV3ViewModel.cs`  
> 路径：`RollsMary/RollsMary.Settlement/ViewModel/SettleInstantV2ViewModel.cs`  
> 路径：`RollsMary/RollsMary.Settlement/ViewModel/SettleInstantViewModel.cs`

### 5.2 核心表

| 表 | 角色 |
|----|------|
| eSettleTranInstant | 即出流水头 |
| eSettleTranInstantDtl | 即出流水明细 |
| eSettleTranInstantDtlSum | 即出流水汇总 |
| eSettleInstant_Lock | 即出锁（防并发） |
| eSettleInstantLog | 即出日志 |
| eSettleInstantCommSet | 即出佣金设定 |
| mSettleInstantCardSet | 即出卡设定 |
| mSettleInstantSet | 即出设定 |
| eProfileAgent_SettleInstant | 代理画像（即出） |
| arch.vwSettleTranInstant* | 归档视图 |

> 路径：`DB-Source Control/RollsmaryDB/Tables/dbo.eSettleTranInstant.sql`  
> 路径：`DB-Source Control/RollsmaryDB/Tables/dbo.eSettleInstantCommSet.sql`

### 5.3 与月结出粮的关系

即出（SettleInstant）与月结出粮（SettleTran）**并行独立**：
- 即出看**即时佣金流**（eSettleTranInstant）
- 月结看**月度出粮单**（eSettleTran）
- 干净库两者均可空

---

## 6. IOU 罚息链 — IOUPenalty

### 6.1 简介

IOU（借贷）逾期产生罚息（Penalty），在 Settlement 模块管理罚息的计算、设定、处理、结算。

### 6.2 UI 入口

| FunctionCd | 画面 | 说明 |
|------------|------|------|
| IOUPENALTYSETLST | 罚息设定列表 | IOUPenaltySetLstViewModel |
| IOUPENALTYSETDTL | 罚息设定详情 | IOUPenaltySetDtlViewModel |
| IOUPENALTYSETUPD | 罚息设定更新 | IOUPenaltySetUpdViewModel |
| IOUPENALTYADJLST | 罚息调整列表 | IOUPenaltyAdjLstViewModel |
| IOUPENALTYADJDTL | 罚息调整详情 | IOUPenaltyAdjDtlViewModel |
| PENALTYCENTRE | 罚息中心 | SetPenaltyCentre 方法 |

### 6.3 核心表

| 表 | 角色 |
|----|------|
| **eIOUPenalty** | 罚息主事实 |
| eIOUPenaltyDtl | 罚息明细 |
| eIOUPenaltyDtlTran | 罚息交易关联 |
| eIOUPenaltyAgentDtlTran | 代理罚息交易 |
| eIOUPenaltySet | 罚息设定 |
| eIOUPenaltySettle | 罚息结算 |
| arch.vwIOUPenalty* | 归档视图 |

> 路径：`DB-Source Control/RollsmaryDB/Tables/dbo.eIOUPenalty.sql`  
> 路径：`DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetProcessIOUPenalty.sql`

---

## 7. 积分/调账链 — BFTran & BonusPoints

### 7.1 BFTran（积分调账）

| 画面 | 说明 |
|------|------|
| BFTranTransferLst | 积分转移列表 |
| BFTranTransferDtl | 积分转移详情 |
| DrinkBFLst / DrinkBFDtl | 酒水积分调账 |

核心表：**eBFTran** / **eBFTranTransfer** / **eBFTranSettle** + arch 视图

### 7.2 BonusPoints（积分）

| 画面 | 说明 |
|------|------|
| BonusPointsLst | 积分列表 |
| BonusPointsDtl | 积分详情 |
| BonusPointsWorkLst | 积分工作台 |
| BonusPointsApprove | 积分审批 |
| BonusPointsLogDtl | 积分日志 |

核心表：**eBonusPoints** / **eBonusPointsLog** / **eBonusPointsSettle** + arch 视图

> 路径：`DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetBonusPoints.sql`  
> 路径：`DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetBFTran.sql`

---

## 8. 月结链 — MthEnd

### 8.1 简介

月结是 Settlement/Accounting 共享流程。Settlement 侧管理月结信息查询、月结汇率、月结删除等操作。

### 8.2 端点

| 端点 | 说明 |
|------|------|
| GetMthEndInfo | 获取月结信息（含多版本：Old/New/New2/SHR/Marco/Thomas/OrgVer/201509Ver） |
| GetMthEndRecCount | 月结记录数 |
| spzDelMthEndInfo | 删除月结信息 |
| GetMthEndServiceLog | 月结服务日志 |
| GetMthEndPeriod | 月结期间 |
| GetMthEndFxRate / SetMthEndFxRate | 月结汇率 |
| GetEasyBetMthEndInfo / SetEasyBetMthEndSettle | EasyBet 月结 |

### 8.3 核心表

| 表 | 角色 |
|----|------|
| eMthEndFxRate | 月结汇率 |
| eProfileAgent_MthEnd | 代理月结画像 |
| mProfileAgent_MthEnd | 代理月结主画像 |
| mem.MthEndLoopExpDtl | 月结循环费用明细 |
| mem.MthEndLoopPointComm | 月结循环积分佣金 |

> 路径：`DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetMthEndInfo.sql`  
> 路径：`DB-Source Control/RollsmaryDB/Stored Procedures/dbo.spqGetMthEndInfo.sql`

---

## 9. 酒水/其他设定链

### 9.1 SettleItemDrinkSet（酒水设定）

| FunctionCd | 画面 | 说明 |
|------------|------|------|
| SETTLEITEMDRINKSETLST | 酒水设定列表 | SettleItemDrinkSetLstViewModel |
| SETTLEITEMDRINKSETDTL | 酒水设定详情 | SettleItemDrinkSetDtlViewModel |

核心表：**eSettleItemDrinkSet** + arch

### 9.2 SettleItemSetOther（其他设定）

| FunctionCd | 画面 | 说明 |
|------------|------|------|
| SETTLEITEMSETOTHERLST | 其他设定列表 | SettleItemSetOtherLstViewModel |
| SETTLEITEMSETOTHERDTL | 其他设定详情 | SettleItemSetOtherDtlViewModel |

核心表：**eSettleItemSetOther** + arch

### 9.3 海外设定

| FunctionCd | 画面 | 说明 |
|------------|------|------|
| SETTLEOUTLINEITEMSETLST | 海外佣金设定 | SettleOutlineItemSetLstViewModel |

核心 SP：GetOutLineSettleItemSet

---

## 10. 永利积分 / 特殊佣金 — 跨库 SUNERP

### 10.1 永利积分 (WynnPoint)

Settlement 通过 **SUNERP** 连接串（`SUNERPConnectionString`）访问永利积分表。

| 表（SUNERP 库） | 说明 |
|-----------------|------|
| AgentWynnPointSpecialSet | 永利积分特殊设定 |
| - | SP: spq.GetAgentWynnPointSpecialSetLst / spq.GetAgentWynnPointSpecialSetByRowID / spa.SetProcessAgentWynnPointSpecialSet / spq.GetWynnPointByAgent |

> 路径：`RollsMary/RollsMary.Data/DataContext/SUNERP/Settlement.designer.cs`（SUNERP SettlementDataContext）

### 10.2 特殊佣金 (SpecificCommissionApplication)

| 表（SUNERP 库） | 说明 |
|-----------------|------|
| SpecificCommissionApplication | 特殊佣金申请（头） |
| SpecificCommissionApplicationDtl | 特殊佣金申请明细 |
| SpecificCommissionApplicationSettleItemSetMap | 特殊佣金 → 佣金设定映射 |
| ReturnedCommissionApplication | 退回佣金申请（头） |
| ReturnedCommissionApplicationDtl | 退回佣金申请明细 |

> SUERP SP: apiGet.SUN_GetSpecificCommissionApplication / spa.SUN_SetSpecificCommissionApplication  
> SUNERP SP: apiGet.SUN_GetReturnedCommissionApplication / spa.SUN_SetReturnedCommissionApplication

### 10.3 PokerSettleItemSet（扑克佣金 — SUNERP）

| 表（SUNERP 库） | 说明 |
|-----------------|------|
| PokerSettleItemSet | 扑克佣金设定 |
| PokerSettleItemSetLevel | 扑克佣金层级 |

> SUNERP SP: spq.GetPokerSettleItemSet / spa.SetPokerSettleItemSet / spa.SetPokerSettleItemSetGenerate

---

## 11. 队列机制 — eQueProcs → Generate

### 11.1 佣金生成闭合链路

```text
┌──────────────────────────────────────────────────────┐
│ 转码侧 (SetRollingV2 / SetCounterRolling)           │
│   │                                                   │
│   ├─ 条件：当前 eSettleItemSet OD 行数 ≠ RollType 数 │
│   │                                                   │
│   ├─ SetQueProcs('SETSETTLEITEMSET')                 │
│   │   wSpName = 'spa.SetSettleItemSetGenerate'       │
│   │   wStatus = 'O'                                  │
│   │                                                   │
│   └─ SetQueProcsRecalRollDay (更新日转码统计)        │
└──────────────────────┬───────────────────────────────┘
                       │
                       ▼
┌──────────────────────────────────────────────────────┐
│ 队列 eQueProcs                                       │
│   RowID / wProcsType='SETSETTLEITEMSET' / wStatus='O'│
└──────────────────────┬───────────────────────────────┘
                       │
                       ▼
┌──────────────────────────────────────────────────────┐
│ 消费侧（Windows Service / SQL Agent / 应用后台）     │
│   ExecuteQueProcs(@pRowId)                           │
│   │ 锁行 → 检查 Status≠C                            │
│   │ EXEC sp_executesql wSpName + wSpParam            │
│   │ 成功 → Status='C'                                │
│   │ 失败 → ROLLBACK / 写 Response                    │
└──────────────────────┬───────────────────────────────┘
                       │
                       ▼
┌──────────────────────────────────────────────────────┐
│ Generate 结果                                       │
│   spa.SetSettleItemSetGenerate                       │
│   spa.SetSettleItemSetV2Generate                     │
│   写入 eSettleItemSet / eSettleItemSetV2             │
│   写入 eBPlaySettleItemSet（B 数通路）               │
└──────────────────────────────────────────────────────┘
```

> 路径：`DB-Source Control/RollsmaryDB/Stored Procedures/spa.ExecuteQueProcs.sql`  
> 路径：`DB-Source Control/RollsmaryDB/Stored Procedures/spa.SetQueProcs.sql`

### 11.2 消费宿主

ExecuteQueProcs 消费者通常是 **Windows 服务** 或 **SQL Agent 作业**（源码中有多处日结/SMS/CRM 同类队列消费）。本机 Linux 演练无法启动 Windows 服务 → 队列堆积 O → 佣金不生成。

### 11.3 队列排障 Q1–Q9

| 码 | 条件 | 判法 |
|----|------|------|
| Q1 | 转码未触发入队 | OD 设定已齐 或 条件未进分支 |
| Q2 | eQueProcs 有 O 无人 Execute | 无消费者运行 |
| Q3 | Execute 失败 Response 非空 | 查 wResponse 字段 |
| Q4 | Generate 跑了但 Agent/年月/币 与查询条件不一致 | 核对参数 |
| Q5 | 只查 V1、数据在 V2（或相反） | 两表都查 |
| Q6 | arch 开关导致 Enquiry 看不到历史设定 | GetUseArch 检查 |
| Q7 | 线组/期效过滤掉 OD 行 | LoginInfo.wLineGrp |
| Q8 | SetQueProcs 防重导致"以为入队了"实际同参已有 O | 查同 wSpName+wSpParam |
| Q9 | 开新代理不生成佣金设定 | mAgentInsert 注释：等第一次转码才 Gen |

---

## 12. 数据表全量

### 12.1 佣金设定族

| 表 | DB | 说明 |
|----|-----|------|
| eSettleItemSet | RollsmaryDB | V1 佣金设定（含 wChipCode） |
| eSettleItemSetV2 | RollsmaryDB | V2 佣金设定（无 Chip 维） |
| eSettleItemSetLevel | RollsmaryDB | 层级设定 |
| eSettleItemSetVersion | RollsmaryDB | V1 版本 |
| eSettleItemSetVersionDtl | RollsmaryDB | V1 版本明细 |
| eSettleItemSetV2Version | RollsmaryDB | V2 版本 |
| eSettleItemSetV2VersionDtl | RollsmaryDB | V2 版本明细 |
| eSettleItemSetLevelVersionDtl | RollsmaryDB | 层级版本明细 |
| eSettleItemSetOther | RollsmaryDB | 其他项设定 |
| eSettleItemDrinkSet | RollsmaryDB | 酒水设定 |
| eBPlaySettleItemSet | RollsmaryDB | B 数佣金设定 |
| eBPlaySettleItemSetLevel | RollsmaryDB | B 数层级设定 |
| mSettleItem | RollsmaryDB | 结算项主数据 |

### 12.2 出粮族

| 表 | DB | 说明 |
|----|-----|------|
| eSettleTran | RollsmaryDB | 出粮单头 |
| eSettleTranDtl | RollsmaryDB | 出粮明细 |
| eSettleTranDtlSum | RollsmaryDB | 出粮汇总 |
| eSettleTran_TryRun | RollsmaryDB | 试算头 |
| eSettleTranDtl_TryRun | RollsmaryDB | 试算明细 |
| eSettleTranDtlSum_TryRun | RollsmaryDB | 试算汇总 |
| eSettleTranPointSum_TryRun | RollsmaryDB | 试算积分汇总 |
| eSettleTranBPointPay | RollsmaryDB | 积分支付 |
| eSettleTranBPointPay_TryRun | RollsmaryDB | 试算积分支付 |
| eSettleTranPokerComm | RollsmaryDB | 扑克佣金 |
| eSettleTranPokerComm_TryRun | RollsmaryDB | 试算扑克佣金 |
| eSettleTranIOUSpecialComm | RollsmaryDB | 特殊借贷佣金 |
| eSettleTranIOUSpecialComm_TryRun | RollsmaryDB | 试算特殊借贷佣金 |
| eSettleTranAdditionalFee | RollsmaryDB | 附加费 |

### 12.3 即出族

| 表 | DB | 说明 |
|----|-----|------|
| eSettleTranInstant | RollsmaryDB | 即出流水头 |
| eSettleTranInstantDtl | RollsmaryDB | 即出流水明细 |
| eSettleTranInstantDtlSum | RollsmaryDB | 即出流水汇总 |
| eSettleInstant_Lock | RollsmaryDB | 即出并发锁 |
| eSettleInstantLog | RollsmaryDB | 即出日志 |
| eSettleInstantCommSet | RollsmaryDB | 即出佣金设定 |
| mSettleInstantCardSet | RollsmaryDB | 即出卡设定 |
| mSettleInstantSet | RollsmaryDB | 即出设定 |

### 12.4 罚息族

| 表 | DB | 说明 |
|----|-----|------|
| eIOUPenalty | RollsmaryDB | 罚息主表 |
| eIOUPenaltyDtl | RollsmaryDB | 罚息明细 |
| eIOUPenaltyDtlTran | RollsmaryDB | 罚息交易 |
| eIOUPenaltyAgentDtlTran | RollsmaryDB | 代理罚息交易 |
| eIOUPenaltySet | RollsmaryDB | 罚息设定 |
| eIOUPenaltySettle | RollsmaryDB | 罚息结算 |

### 12.5 积分族

| 表 | DB | 说明 |
|----|-----|------|
| eBFTran | RollsmaryDB | 积分调账 |
| eBFTranTransfer | RollsmaryDB | 积分转移 |
| eBFTranSettle | RollsmaryDB | 积分结算 |
| eBonusPoints | RollsmaryDB | 积分 |
| eBonusPointsLog | RollsmaryDB | 积分日志 |
| eBonusPointsSettle | RollsmaryDB | 积分结算 |

### 12.6 月结/汇率

| 表 | DB | 说明 |
|----|-----|------|
| eMthEndFxRate | RollsmaryDB | 月结汇率 |
| eProfileAgent_MthEnd | RollsmaryDB | 代理月结画像 |
| mProfileAgent_MthEnd | RollsmaryDB | 代理月结主画像 |

### 12.7 跨库 SUNERP 表

| 表 | DB | 说明 |
|----|-----|------|
| AgentWynnPointSpecialSet | SUNERP | 永利积分特殊设定 |
| SpecificCommissionApplication / Dtl / Map | SUNERP | 特殊佣金申请 |
| ReturnedCommissionApplication / Dtl | SUNERP | 退回佣金申请 |
| PokerSettleItemSet / Level | SUNERP | 扑克佣金设定 |

### 12.8 队列 & 代理画像

| 表 | DB | 说明 |
|----|-----|------|
| eQueProcs / eQueProcsDone | RollsmaryDB | 队列主表 |
| eProfileAgent_SettleInstant | RollsmaryDB | 代理即出画像 |
| eAgentCommissionCondition | RollsmaryDB | 代理佣金条件 |

---

## 13. SP 速查

### 13.1 佣金设定核心 SP

| SP | 类型 | 说明 |
|----|------|------|
| spq.GetSettleItemSet | 查询 | 佣金设定列表（V1） |
| spq.GetSettleItemSet_V2 | 查询 | 佣金设定列表（V2） |
| spa.SetSettleItemSet | 写入 | 保存佣金设定 |
| spa.SetSettleItemSetGenerate | 写入 | V1 佣金生成（队列消费目标） |
| spa.SetSettleItemSetV2Generate | 写入 | V2 佣金生成 |
| spa.SetSettleItemSetLevel | 写入 | 层级设定 |
| spa.SetProcessSettleItemSetVersion | 写入 | 版本处理 |
| spa.SetSettleItemSet_Special | 写入 | 特殊佣金设定 |
| spa.BPlaySettleItemSetCreate | 写入 | B 数佣金创建 |

### 13.2 出粮核心 SP

| SP | 类型 | 说明 |
|----|------|------|
| spq.GetSettleTran | 查询 | 出粮列表 |
| spq.GetSettleTranComplexLst | 查询 | 综合出粮列表 |
| spq.GetSettleTranDtlSum | 查询 | 出粮汇总 |
| spq.GetSettleTranDtlFxRate | 查询 | 出粮汇率明细 |
| spa.SetProcessSettleTran | 写入 | 处理出粮 |
| spa.SetSettleTran | 写入 | 保存出粮 |
| dbo.spaSetSettleTranPaid | 写入 | 标记支付 |
| dbo.spqGetSettleTranMgmDtl | 查询 | 管理层明细 |
| dbo.spqGetSettleTranLstByAgentAndYearMth | 查询 | 按代理/年月查 |

### 13.3 即出核心 SP

| SP | 类型 | 说明 |
|----|------|------|
| dbo.spqGetSettleInstantInfo | 查询 | 即出信息 |
| spa.SetSettleInstant | 写入 | 即出 V1 |
| spa.SetSettleInstantV2 | 写入 | 即出 V2 |
| spa.SetSettleInstantV3 | 写入 | 即出 V3 |
| spa.SetSettleInstantLog | 写入 | 即出日志 |
| spa.SetSettleInstantSet | 写入 | 即出设定 |
| spa.SetSettleInstantCardSet | 写入 | 即出卡设定 |
| spa.SetSettleInstantCardSetProcess | 写入 | 即出卡处理 |
| spa.SetSettleInstantCommSet | 写入 | 即出佣金设定 |
| spa.SetSettleInstantCommSetProcess | 写入 | 即出佣金处理 |
| spa.SetQueProcsSettleInstantSyncExp | 队列 | 即出同步费用队列 |

### 13.4 罚息核心 SP

| SP | 类型 | 说明 |
|----|------|------|
| spa.SetIOUPenalty | 写入 | 罚息主表写入 |
| spa.SetProcessIOUPenalty | 写入 | 处理罚息 |
| spa.SetIOUPenaltyDtl | 写入 | 罚息明细 |
| spa.SetIOUPenaltySet | 写入 | 罚息设定 |
| spa.SetIOUPenaltySettle | 写入 | 罚息结算 |
| spa.SetPenaltyCentre | 写入 | 罚息中心处理 |
| spa.eIOUPenaltyProcess | 写入 | 罚息流程处理 |
| spa.eIOUPenaltyDtlProcess | 写入 | 罚息明细流程 |
| spa.SetIOUPenaltyAgentDtlTran | 写入 | 代理罚息交易 |

### 13.5 月结核心 SP

| SP | 类型 | 说明 |
|----|------|------|
| spa.SetMthEndInfo | 写入 | 月结主处理 |
| dbo.spqGetMthEndInfo | 查询 | 月结信息（约 10 版本） |
| spa.SetMthEndFxRate | 写入 | 月结汇率设定 |
| spa.SetEasyBetMthEndSettleInfo | 写入 | EasyBet 月结 |
| spa.DailyTryRunMthEnd | 写入 | 每日试算月结 |
| dbo.spzDelMthEndInfo | 工具 | 删除月结 |
| dbo.spqCheckMthEndCommBal | 工具 | 检查月结佣金余额 |

### 13.6 队列核心 SP

| SP | 类型 | 说明 |
|----|------|------|
| spa.SetQueProcs | 入队 | 通用入队（50+ 类型分支） |
| spa.ExecuteQueProcs | 消费 | 通用消费 |
| spa.SetQueProcs_RollTran | 入队 | 转码后特别入队 |
| spa.SetQueProcsRecalRollDay | 入队 | 重算日转码量 |

### 13.7 积分核心 SP

| SP | 类型 | 说明 |
|----|------|------|
| spa.SetBFTran | 写入 | 积分调账 |
| spa.SetProcessBFTran | 写入 | 处理积分调账 |
| spa.SetBFTranTransfer | 写入 | 积分转移 |
| spa.SetProcessBFTranTransfer | 写入 | 处理积分转移 |
| spa.SetBFTranSettle | 写入 | 积分结算 |
| spa.SetBonusPoints | 写入 | 积分 |
| spa.SetBonusPointsSettle | 写入 | 积分结算 |
| spa.SetBonusPointsLog | 写入 | 积分日志 |

### 13.8 工具/util SP（20+）

| SP | 说明 |
|----|------|
| util.CreateDefaultSettleItemSet | 创建默认佣金设定 |
| util.CreateDefaultSettleItemSetV2 | 创建默认 V2 佣金设定 |
| util.CreateSettleItemSetMissing | 补全缺失佣金设定 |
| util.SetSettleItemSetGenerateMissing | 补全缺失 Generate |
| util.CreateBPlaySettleItemSetMissing | 补全 B 数佣金设定 |
| util.CreateManilaSettleItemSetMissing | 补全 Manila 佣金设定 |
| util.spzAssignDefSettleItemSet | 分配默认佣金设定 |
| util.spzCopySettleItemSet | 复制佣金设定 |
| util.spzCreateSettleItemSet | 创建佣金设定 |
| util.spzCreateSettleItemSetLevel | 创建层级设定 |
| util.spzDelIOUPenalty | 删除罚息 |
| util.spzDelMthEndInfo_Complex | 删除综合月结 |
| util.spzCheckMthEndProblem | 检查月结问题 |
| util.spzCheckMthEndCommBal | 检查佣金余额（Step01/02） |
| util.spzCheckMthEndDrink | 检查月结酒水 |
| util.spzCheckMthEndBPlay | 检查 B 数月结 |
| util.spzCheckMthEndSettleItemSet | 检查月结佣金设定 |
| util.spzCheckMthEndRollingFxRateAndCheckRato | 检查月结转码汇率 |
| util.spzImportBFTran | 导入积分 |
| util.spzImportIOUPenalty | 导入罚息 |
| util.RecalSettleIOUPenaltyAgentDtlTran | 重算罚息代理交易 |

---

## 14. 排障判决序

### 14.1 统一判决口诀

| 现象 | 先判 | 查 |
|------|------|-----|
| 佣金设定空 | SI1 / Q2（队列 O 未消费）/ G*（Generate 未跑） | eSettleItemSet 行数 |
| 出粮管理空 | ST1 / 月结未跑 | eSettleTran 行数 |
| 转码有、设定无 | 无 Queue 或未触发 SETTLEITEMSET | eQueProcs wProcsType |
| 设定有、出粮无 | 未跑月结生成 eSettleTran | SetMthEndInfo 执行记录 |
| 综合出粮有、普通无 | ShowType/过滤/Complex 专表差异 | TryRun vs 正式 |
| DICJ 综合出粮无 | 全局 HKD 裁剪 | wLineGrp |
| 即出无数据 | 未执行即出操作 | eSettleTranInstant 行数 |
| 罚息无数据 | 无逾期 IOU | eIOU→eIOUPenalty 入链 |
| 积分无数据 | 无积分操作记录 | eBonusPoints 行数 |
| Enquiry 佣金查询空 | 队列 Q2 / arch Q6 / 线组 Q7 | SC1–SC6 |

### 14.2 依赖序（按需填充顺序）

```text
演示数据最小集建议：
1) 能登录 + 菜单
2) Agent 有户口（mAgent）
3) 有转码（eRollTran） → 触发佣金入队
4) 消费队列（eQueProcs → C） → eSettleItemSet
5) 跑月结（SetMthEndInfo） → eSettleTran
6) 才谈出粮/佣金画面非空
```

---

## 15. 演示数据最小集

| # | 目标 | 关键表 | 最低条件 |
|----|------|--------|----------|
| 1 | 佣金设定表可见 | eSettleItemSet | 至少一条 Type='OD' 行 |
| 2 | 出粮列表可见 | eSettleTran | 至少一条 + mSettlePeriod |
| 3 | 即出可见 | eSettleTranInstant | 至少一条即出流水 |
| 4 | Enquiry 月结佣金可查 | eSettleItemSet | Agent 在 AgentCodeIn0x 中有行 |
| 5 | 综合出粮可查 | eSettleTran + eSettleTranDtlSum | 完整出粮单 |
| 6 | 罚息可查 | eIOUPenalty | 至少一条罚息记录 |
| 7 | 积分可查 | eBonusPoints | 至少一条积分记录 |
| 8 | BFTran 可查 | eBFTran | 至少一条积分调账 |
| 9 | 月结汇率可查 | eMthEndFxRate | 至少一条月结汇率 |
| 10 | 酒水设定可见 | eSettleItemDrinkSet | 至少一条酒水设定 |
| 11 | WynnPoint 可查 | AgentWynnPointSpecialSet (SUNERP) | SUNERP 库连通 |
| 12 | 期列表可查 | mSettlePeriod | 至少一条结算期 |

---

## 16. VERIFY SQL

```sql
-- 结构确认
SELECT OBJECT_ID('dbo.eSettleItemSet'), OBJECT_ID('dbo.eSettleTran'),
       OBJECT_ID('dbo.eSettleTranInstant'), OBJECT_ID('dbo.eIOUPenalty'),
       OBJECT_ID('dbo.eBFTran'), OBJECT_ID('dbo.eBonusPoints');

-- 佣金设定
SELECT COUNT(*) AS settle_item FROM eSettleItemSet;
SELECT COUNT(*) AS settle_item_v2 FROM eSettleItemSetV2;
SELECT wType, COUNT(*) FROM eSettleItemSet GROUP BY wType;

-- 出粮
SELECT COUNT(*) AS settle_tran FROM eSettleTran;
SELECT COUNT(*) AS settle_tran_tryrun FROM eSettleTran_TryRun;

-- 即出
SELECT COUNT(*) AS instant FROM eSettleTranInstant;

-- 罚息
SELECT COUNT(*) AS penalty FROM eIOUPenalty;

-- 队列
SELECT wProcsType, wStatus, COUNT(*) AS cnt
FROM eQueProcs
WHERE wProcsType = 'SETSETTLEITEMSET'
GROUP BY wProcsType, wStatus;

-- 期
SELECT COUNT(*) AS period FROM mSettlePeriod;

-- 月结汇率
SELECT COUNT(*) AS fx_rate FROM eMthEndFxRate;

-- 版本
SELECT COUNT(*) AS version FROM eSettleItemSetVersion;
SELECT COUNT(*) AS version_v2 FROM eSettleItemSetV2Version;

-- SUNERP 跨库
SELECT COUNT(*) FROM SUNERP.dbo.AgentWynnPointSpecialSet;
SELECT COUNT(*) FROM SUNERP.dbo.SpecificCommissionApplication;
SELECT COUNT(*) FROM SUNERP.dbo.ReturnedCommissionApplication;
SELECT COUNT(*) FROM SUNERP.dbo.PokerSettleItemSet;
```

---

## 17. 源码锚点

| 项 | 路径 |
|----|------|
| WCF 接口 | `RollsMary/RollsMary.Wcf/Interfaces/ISettlementService.cs`（146 端点） |
| WCF 实现 | `RollsMary/RollsMary.Wcf/Services/SettlementService.svc.cs`（2,353 行） |
| 数据层 | `RollsMary/RollsMary.Data/Infos/Settlement/SettlementInfo.cs`（2,889 行） |
| 客户端代理 | `RollsMary/RollsMary.Settlement/Service/SettlementRepository.cs`（1,911 行） |
| SUNERP DC | `RollsMary/RollsMary.Data/DataContext/SUNERP/Settlement.designer.cs` |
| 主 DC | `RollsMary/RollsMary.Data/DataContext/Settlement.designer.cs` |
| UI - 佣金设定 | `SettleItemSetLstViewModel.cs` / `SettleItemSetDtlViewModel.cs` |
| UI - 佣金设定 V2 | `SettleItemSetLstV2ViewModel.cs` |
| UI - 出粮 | `SettleTranLstViewModel.cs` / `SettleTranComplexLstViewModel.cs` |
| UI - 出粮 DICJ | `SettleTranComplexLst_DICJViewModel.cs` |
| UI - 即出 V3 | `SettleInstantV3ViewModel.cs` |
| UI - 即出管理 | `SettleInstantCardSetLstViewModel.cs` / `SettleInstantCommSetLstViewModel.cs`（注意：VM 在 Agent 项目也有一份 `RollsMary.Agent/ViewModel/SettleInstantViewModel.cs`） |
| UI - 罚息 | `IOUPenaltySetLstViewModel.cs` / `IOUPenaltyAdjLstViewModel.cs` |
| UI - BF/积分 | `BFTranTransferLstViewModel.cs` / `BonusPointsLstViewModel.cs` |
| UI - 月结 | `MonthEndAdjustViewModel.cs` |
| UI - Enquiry 佣金 | `RollsMary/RollsMary.Enquiry/ViewModel/SettleCommisionEnquiryViewModel.cs` |
| SP - 佣金生成 | `spa.SetSettleItemSetGenerate.sql` / `spa.SetSettleItemSetV2Generate.sql` |
| SP - 队列 | `spa.SetQueProcs.sql` / `spa.ExecuteQueProcs.sql` |
| SP - 月结 | `spa.SetMthEndInfo.sql` / `spa.SetMthEndFxRate.sql` |
| SP - 出粮 | `spq.GetSettleTran.sql` / `spq.GetSettleTranComplexLst.sql` |
| SP - 罚息 | `spa.SetProcessIOUPenalty.sql` / `spa.SetPenaltyCentre.sql` |
| SP - 积分 | `spa.SetBonusPoints.sql` / `spa.SetBFTran.sql` |
| SP - 工具 | `util.CreateDefaultSettleItemSet.sql` / `util.spzDelMthEndInfo.sql` |
| 表 - 佣金设定 | `Tables/dbo.eSettleItemSet.sql` / `Tables/dbo.eSettleItemSetV2.sql` |
| 表 - 出粮 | `Tables/dbo.eSettleTran.sql` / `Tables/dbo.eSettleTran_TryRun.sql` |
| 表 - 即出 | `Tables/dbo.eSettleTranInstant.sql` / `Tables/dbo.eSettleInstantCommSet.sql` |
| 表 - 罚息 | `Tables/dbo.eIOUPenalty.sql` |
| 表 - 队列 | `Tables/dbo.eQueProcs.sql` |
| 请求模型 | `RollsMary/RollsMary.Data/RequestModels/Settlement/` |
| 响应模型 | `RollsMary/RollsMary.Wcf/ResponseModels/Settlement/` |
| 已有模拟文档 | `docs/系统演练/模拟/Settlement出粮与佣金设定地图.md`（SI1–SI7/ST1–ST8） |
| 模拟文档 | `docs/系统演练/模拟/SettleCommisionEnquiry-拆解.md`（SC1–SC6） |
| 模拟文档 | `docs/系统演练/模拟/eQueProcs佣金队列与SetRolling对照.md`（Q1–Q8） |

---

## 与 Rolling 关系的核心提示

```text
Rolling（转码）是 Settlement 佣金数据的「上游」：
  - 转码写 eRollTran/Dtl          ← 同步，UI 立刻可查
  - 转码可能触发佣金入队            ← 异步，eQueProcs
  - 入队 ≠ 消费；需要后台执行        ← 可能堆积
  - 生成到 eSettleItemSet           ← 才可被 Enquiry 查询
  - 月结生成 eSettleTran            ← 才可被出粮管理查询
```

**不要用「转码有数」推断「出粮应有数」** — 这是两条独立的时间线。

---

## 未展开

- 月结批 `SetMthEndInfo` 全状态机（属 Accounting/Settlement 交叉，预计 E4 轮详写）
- 即出 V1/V2/V3 完整差异表
- 酒水设定 Drink/Other 全图（目前仅表/SP 级深）
- 薪资 PDF 参数字典
- EasyBet 月结完整流程
- Manila 变体差异
- Poker 佣金在 Settlement 侧的完整闭环
- 客户端更新的结算版本兼容矩阵
