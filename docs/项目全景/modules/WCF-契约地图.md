# WCF-契约地图

> 生成时间：2026-08-07  
> 来源：全量扫描 `RollsMary.Wcf/Interfaces/` + `CRM.Wcf/Intefaces/`  
> 扫描方法：`rg -oP 'UriTemplate\s*=\s*"/(\w+)"'` + 逐接口校验  
> 总计：**39 个接口 · ~2491 个 REST 端点**

---

## 1. 架构总览

```
┌─────────────────────────────────────────────────────────┐
│                  WCF 服务层 (IIS 托管)                      │
│                                                         │
│  ┌─────────────────────┐  ┌──────────────────────────┐  │
│  │ RollsMary.Wcf       │  │ CRM.Wcf                   │  │
│  │  29 个接口           │  │  10 个接口                 │  │
│  │  ~1988 个端点        │  │  ~503 个端点               │  │
│  │  29 个 .svc 实现     │  │  10 个 .svc 实现           │  │
│  │                     │  │                           │  │
│  │ HTTP/REST (webHttp) │  │ HTTP/REST (webHttp)        │  │
│  │ POST + customBind   │  │ POST                       │  │
│  └─────────────────────┘  └──────────────────────────┘  │
│                                                         │
│  底层模式：                                              │
│  [OperationInspectorBehavior]                           │
│  [OperationContract]                                    │
│  [WebInvoke(Method = "POST", UriTemplate = "/Xxx")]     │
│  XxxRp Method(XxxRt pRt);                               │
└─────────────────────────────────────────────────────────┘
```

### 关键发现

| 发现 | 详情 |
|------|------|
| **是 RESTful WCF** | 全部使用 `[WebInvoke(Method="POST")]` + `UriTemplate`，不是传统 SOAP WCF |
| **CRM.Wcf 目录名有误** | `CRM.Wcf/Intefaces/` 应为 `Interfaces`（原仓库拼写错误保留） |
| **空接口** | `CRM.Wcf/Intefaces/IManagementService.cs` 无任何方法——代码已全量注释 |
| **命名约定** | 返回 `*Rp` (Response)，请求 `*Rt` (Request)，Query→Get\*，Command→Set\*/Action\* |
| **客户端代理** | WPF 端各模块有 `Service References/` 自动生成的 `Reference.cs` |
| **鉴权拦截器** | 所有方法标注 `[OperationInspectorBehavior]`，在执行前后注入审计/鉴权 |

---

## 2. RollsMary.Wcf 契约清单（29 个接口）

### 2.1 IAccountingService（46 端点）

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/IAccountingService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/AccountingService.svc.cs` → `AccountingService : IAccountingService`

<details>
<summary>端点列表（点击展开）</summary>

| # | 方法 | 类别 |
|---|------|------|
| 1 | `GetGlDeptList` | 总账部门 |
| 2 | `GetGlDept_ByRowID` | 总账部门 |
| 3 | `SetGlDept` | 总账部门 |
| 4 | `GetGlCoaLst` | 总账科目 |
| 5 | `SetGlCoa` | 总账科目 |
| 6 | `GetCOAOptions` | 总账选项 |
| 7 | `GetVouDtlEventCode` | 凭证明细 |
| 8 | `GetVouDtl` | 凭证明细 |
| 9 | `GetVouDtlList` | 凭证明细 |
| 10 | `GetVouList` | 凭证列表 |
| 11 | `GetGlVou_ByRowID` | 凭证详情 |
| 12 | `GetGlVouDtl_ByVouID` | 凭证明细 |
| 13 | `GetGlVouImageList` | 凭证影像 |
| 14 | `SetGlVouImage` | 凭证影像 |
| 15 | `GlVouCUD` | 凭证 CRUD |
| 16 | `SetVoucherReviewStatus` | 凭证复核 |
| 17 | `GetVouPrefixList` | 凭证前缀 |
| 18 | `GetUniqueID` | 唯一 ID |
| 19 | `GetFxRateList` | 汇率列表 |
| 20 | `GetFxRate_ByRowID` | 汇率详情 |
| 21 | `SetFxRate` | 汇率设置 |
| 22 | `GetFxMasterLst` | 汇率主档 |
| 23 | `GetNormalFxMaster` | 标准汇率 |
| 24 | `GetLatestCurrent` | 最新汇率 |
| 25 | `GetSysPeriodList` | 系统期间 |
| 26 | `GetRoleProgDtlList` | 角色程序 |
| 27 | `GetCompExpShareList` | 公司费用分摊 |
| 28 | `GetCompExpShare_ByRowID` | 费用分摊详情 |
| 29 | `SetCompExpShare` | 费用分摊设置 |
| 30 | `GetCompExpGrp` | 费用分摊组 |
| 31 | `GetAccountingAgentShare` | 客户分摊 |
| 32 | `GetAccountingConditionLst` | 会计条件列表 |
| 33 | `GetAccountingCondition` | 会计条件 |
| 34 | `SetAccountingCondition` | 会计条件设置 |
| 35 | `GetAccountingIncomeLst` | 收入列表 |
| 36 | `GetAccountingIncomeLstByGrp` | 收入按组 |
| 37 | `GetAccountingIncome` | 收入详情 |
| 38 | `GetAccountingIncomeItem` | 收入项目 |
| 39 | `SetAccountingIncome` | 收入设置 |
| 40 | `GetAccountingMiscLst` | 杂项列表 |
| 41 | `GetAccountingMiscLstByGrp` | 杂项按组 |
| 42 | `GetAccountingMisc` | 杂项详情 |
| 43 | `GetAccountingMiscItem` | 杂项项目 |
| 44 | `SetAccountingMisc` | 杂项设置 |
| 45 | `ExcelExport` | 导出 |
| 46 | `GenAccessToken` | 令牌生成 |

</details>

### 2.2 IAgentService（251 端点）

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/IAgentService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/AgentService.svc.cs` → `AgentService : IAgentService`

<!-- 最大接口，手工不逐条列出，分类聚合 -->

**方法分类统计：**

| 类别 | 数量 | 代表性方法 |
|------|------|-----------|
| Agent 主档 CRUD | ~15 | `CreateAgent`, `SetAgent`, `UpdateAgent`, `DeleteAgent`, `GetAgentByAgentCode`, `GetAgentExists`, `GetAgentList`, `GetAgentLst`, `GetAgent_ByKey` |
| Agent Summary 摘要 | ~30 | `GetAgentSummary`, `GetAgentSummary_Permit`, `GetAgentSummary_Exist`, `GetAgentSummary_RollingLv`, `GetAgentSummary_RollingAmt`, `GetAgentSummary_AmountByCage`, `GetAgentSummary_AmountByCurrCode`, `GetAgentSummary_ChipTran_Dtl`, `GetAgentSummary_IOUStatusDtl2`, `GetAgentSummary_CreditRollRatio` … |
| Agent 信贷 | ~15 | `GetAgentCredit_AgentSummary`, `GetAgentCreditLabel`, `GetAgentCreditTran_MDD`, `GetAgentSummaryCredit_UpLvl`, `GetAgentSummaryCredit_UpLvl_Dtl`, `GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode`, `GetAgentSummaryCredit_UpLvl_V3`, `GetLevelSet`, `GetAgentPointExpCredit` |
| Agent 跟进/联系人 | ~30 | `GetAgentContact`, `GetAgentContactByAgent`, `GetAgentContactLst`, `GetAgentContactMethod`, `GetAgentFollow`, `GetAgentFollowDtl`, `GetAgentFollowGroupDetail`, `GetAgentFollowHistory`, `GetStaffFollowLst`, `SetAgentFollowInfo`, `SetStaffAgentFollow` |
| 黑名单 | ~10 | `GetBlackListList`, `GetBlackList_ByRowID`, `GetBlackListInfoByMatchKeyV2`, `GetBlackListImportDtl`, `GetBlackListImportLst`, `SetBlackList`, `SetBlackListImport` |
| IOU 罚息 | ~5 | `GetIOUPenalty_ByMType`, `GetIOUPenalty_Grp_Agent`, `GetIOUPenalty_Grp_AgentType`, `GetIOUTran_ByGuid` |
| 转码/WinLoss | ~15 | `GetCustWinLossTranList`, `GetCustWinLossTranEditLog`, `GetCustWinLossTranList_MDD`, `GetCustWinLossTranLog`, `GetPokerCustWinLossTranList` |
| CRM 集成 | ~10 | `GetCRMAgentCheckIn`, `GetCRMAgentSMSPreference`, `GetCRMBookingSummaryForAgent`, `SetCRMAgentSMSPreference`, `SUNCRM_GetAgentLastActivity`, `SUNCRM_GetAgentPerformance`, `SUNCRM_GetAgentPerformance_Rolling` |
| 导入/批量 | ~10 | `GetAgentTypeImportDtl`, `GetAgentTypeImportList`, `ProcessAgentTypeImport`, `SetProcessImportManualAgentAccountTypeV4`, `SetProcessAccountInfoApplication` |
| 其他（Rove/文档/SMS/…） | ~110 | 涵盖出差、文档、SMS、BTM 卡、费用等 |

### 2.3 IBaseService（197 端点）

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/IBaseService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/BaseService.svc.cs` → `BaseService`

**方法分类统计：**

| 类别 | 数量 | 说明 |
|------|------|------|
| Agent 基本信息 | ~60 | `GetAgentProfile`, `GetAgentSummaryCredit_*`, `GetAgentTree`, `GetAgentWinLossDtl`, `GetAgentRollRank`, `GetAgent_ByKey`, `GetAgentByAgentCode` 等 |
| Agent 关系/身份 | ~15 | `GetAgentRelation`, `GetAgentRelation_Display`, `GetAgentIdentityLst`, `GetAgentReferrerUC` |
| Agent 标签 | ~5 | `GetAgentLabel`, `GetAgentLabel_MD`, `GetAgentCreditLabel`, `GetSMSAgentCreditLabel` |
| CheckIn/活动 | ~10 | `GetAgentCheckIn`, `GetAgentCheckinActivities`, `GetAgentCheckinActivitiesDtl`, `GetAgentCheckIn_tags` |
| 信贷/IOU | ~15 | `GetAgentCredit`, `GetAgentCredit_SUNCRM`, `GetAgentSummaryCredit_Dtl_V2/V3`, `GetAgentCredit_tags` |
| 文档/附件 | ~10 | `GetDocumentByCategoryType`, `GetDocumentByRowID`, `SetDocument`, `SetDocumentWithAgentContract`, `GetDocumentByGuid` |
| 日历/日程 | ~5 | `GetCalendarInfo`, `GetCalendarInfoByDate`, `GetCalendarInfoList`, `SetCalendarInfo` |
| 团队（MD） | ~15 | `GetTeamList_Base`, `GetTeamMemberList_Base`, `GetTeamMemberList_MDD`, `GetMDAgentList_MDD`, `GetMDAgentTripList_Month_MDD` |
| 人名卡 | ~5 | `GetNameCard`, `GetNameCardLst`, `SetNameCard` |
| SMS | ~10 | `GetSMSHistoryBySMSType`, `GetSMSTemplateByTemplatePrefix`, `GetSMSAgentOutstanding`, `SetProcessSMS` |
| IVR | ~5 | `GetCheckIVR`, `GetIVRAuthPerson`, `GetIVRSuccess`, `SetIVRSuccess` |
| 转码调度 | ~5 | `SetTransferCentre`, `SetTransferCentreRollBack`, `GetTransferAllTran`, `GetTransferAllTran_Print` |
| 其他 | ~30 | 费用、BPlay、出粮、打印、用户等 |

### 2.4 ICoreService（85 端点）⭐ 登录入口

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/ICoreService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/CoreService.svc.cs` → `CoreService`

| 类别 | 方法 |
|------|------|
| **登录** | `UserLogin` ← WPF 登录入口 |
| **用户信息** | `GetUsr`, `GetLoginInfo`, `GetRoleFunctionList`, `GetRoleFunctionList_Offline`, `GetFunctionSort`, `GetUsr_ByRowId`, `SetUsr` |
| **公司/厅柜** | `GetCompanyLst`, `GetCompany_UserControl`, `GetCompCageLst`, `GetCompShift_ByCompNo`, `GetCompShiftList`, `GetPlaceShiftList`, `SetSwitchCompShift` |
| **币种/汇率** | `GetCurrency`, `GetCurrList`, `GetCurrListToCurr` |
| **Lookup/系统表** | `GetLookUp`, `GetCRMLookUp`, `GetCRMDBLookUp`, `GetmLookUpList`, `GetmLookUpCRMList`, `GetSysTable`, `GetSysTableType` |
| **部门** | `GetDepartment` |
| **客户** | `GetCustomerByRowId`, `GetCustomerList`, `GetAddressList`, `CreateUpdCustomer` |
| **客户（外部）** | `GetCustExternalRollDtl` |
| **国家** | `GetCountryCode`, `GetCountryList`, `GetCountryLst` |
| **设备** | `GetDeviceList`, `GetDeviceIdentityMapping`, `SetDeviceIdentityMapping` |
| **通知** | `GetDeptNoticficationList`, `SetDeptNotification`, `GetCreditControlAppointmentNotice` |
| **队列/计数** | `GetPitRequestCount`, `GetPokerTranCentreCount`, `GetTelebetTranListCount`, `GetTelebetV2TranCount`, `GetTelebetTranFundInRequestCount`, `GetIRAgentApplicationCount`, `GetCFAgentApplicationCount`, `GetUnCompletedApprovedAgentApplicationCount`, `GetCashTransferRefundCount` |
| **应用检查** | `CheckBeforeProcess`, `CheckActionCodeExist`, `CheckUpdateAppFile`, `GetUpdateEndPoint` |
| **QR/登录相关** | `GetQRCodeInfo`, `SetQRCodeInfo`, `SetQNData`, `SUNAPPS_GetQRCodeData`, `SetPitRequestAction_QRCode` |
| **其他** | `GetAgentByCodeIn`, `GetAgentByTelNo`, `GetAgentByName_C`, `GetMAgentByCodeIn`, `GetCiscoStatus`, `GetAppSIPTelInfoBySIPNumber`, `GetFinanceAppsLivePitRequestContent`, `GetALLRollCombo`, `GetRollCombo`, `GetManilaCompRollCombo`, `GetChipList`, `GetHoldChipTranCount`, `GetDepositByRefNo`, `GetServiceCounter`, `GetSMSDisplayTypeList`, `GetCustomerCountTelebetTran`, `GetIOURefNo`, `GetTranLogTableList`, `GetCreditDaySet`, `GetLevelSetLst`, `GetRemittanceTranExchangeCount`, `GetBookingByBookingRefNo`, `GetCRMReqBookingQty`, `WriteApiLog_Core`, `WriteErrorLog` |

### 2.5 ICreditControlService（97 端点）

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/ICreditControlService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/CreditControlService.svc.cs` → `CreditControlService`

信贷控制专项服务，涵盖：Agent 信贷额度、审批、IOU 跟进、标记器操作、信用报告等。

### 2.6 IExpenseService（27 端点）

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/IExpenseService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/ExpenseService.svc.cs` → `ExpenseService : IExpenseService`

费用报销/支出管理。

### 2.7 IForeignService（30 端点）

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/IForeignService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/ForeignService.svc.cs` → `ForeignService : IForeignService`

海外（Foreign）业务——外币交易、Tour 相关。

### 2.8 IIVRService（19 端点）

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/IIVRService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/IVRService.svc.cs` → `IVRService`

IVR（交互式语音应答）电话验证服务。

### 2.9 IMarkerService（86 端点）

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/IMarkerService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/MarkerService.svc.cs` → `MarkerService : IMarkerService`

标记器（Marker）/筹码管理——IOU、信用、CapitalTran、ChipTran、Telebet 钱包等。

### 2.10 IMarketingService（100 端点）

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/IMarketingService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/MarketingService.svc.cs` → `MarketingService : IMarketingService`

市场（MD）——KPI、佣金、团队分析、EAgent、Trip 等。

### 2.11 IMasterService（114 端点）

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/IMasterService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/MasterService.svc.cs` → `MasterService : IMasterService`

主档维护——公司、部门、币种、汇率、设备、Lookup、文档、GPS、IP、Login 政策等。

### 2.12 IOperateDbService / IOperateService（80 + 39 端点）

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/IOperateDbService.cs` + `IOperateService.cs`  
**实现：** `OperateDbService.svc.cs` + `OperateService.svc.cs`

营运数据库直连与营运业务。

### 2.13 IOthersService（57 端点）

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/IOthersService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/OthersService.svc.cs` → `OthersService : IOthersService`

杂项服务——投诉、建议、积分交易等。

### 2.14 IPlaceService / IPlaceService_NotePad（109 + 63 端点）

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/IPlaceService.cs` + `IPlaceService_NotePad.cs`  
**实现：** `PlaceService.svc.cs : IPlaceService` + `PlaceService_NotePad.svc.cs : IPlaceService`

场地方/Place——转码、WinLoss、CustWinLoss、QuickTranRequest、FloorPlan 等。NotePad 是 iPad 平板端专用接口。

### 2.15 IPokerService（62 端点）

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/IPokerService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/PokerService.svc.cs` → `PokerService : IPokerService`

Poker 扑克业务——Agent Roll、佣金、保险、结算、新闻等。

### 2.16 IRollingService（114 端点）⭐ 核心转码

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/IRollingService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/RollingService.svc.cs` → `RollingService : IRollingService`

| 子域 | 数量 | 代表性方法 |
|------|------|-----------|
| Counter 柜台 | ~25 | `GetCounterBal`, `SetCounterBal`, `GetCounterRollInfo`, `GetCounterRollInfoV2`, `GetCounterBalAudit`, `GetCounterBalAuditV2`, `GetCounterBalDtl`, `GetCounterChipTran`, `SetCounterBalV3`, `CounterRollOutSide` |
| Rolling Centre 转码中心 | ~30 | `GetRollingCentreInfo`, `GetRollingCentreInOut`, `SetRollingCentreInOut`, `GetRollingCentreExchangeCurr`, `SetRollingCentreExchange`, `SetRollingCentreExchangeV2`, `GetRollingCentrePreCheckOut`, `SetRollingCentreResume`, `GetRollingCentreAgentIOU`, `GetRollingCentreAgentRelateLog`, `SetRollingCentreChipI`, `SetRollingCentreChipI_Withdraw`, `SetRollingCentrePoker`, `SetRollingCentreRtnCurr` |
| Rolling Tran 转码记录 | ~15 | `GetRollingTran`, `GetRollTranDtl_ByGuid`, `GetRollTranDtlByTranNo`, `GetRollTranDtlForCounter`, `GetRollTranDtlForUpdate`, `GetRollTranDtlRatio`, `SetRollingTranDtl`, `SetRollingTranDtlUpd`, `UpdateRollTranDtlOperate`, `SetRollingV2` |
| Comp Summary 公司汇总 | ~5 | `GetCompSummary`, `GetCompSummaryTotal`, `GetCompSummaryTotal_AppsPay` |
| IOU/IOU Counter | ~5 | `GetIOUTranForCounter`, `GetIOUTranForRollingRef`, `GetIOUTranForRollingUpdate`, `GetSpecialIOUTranForCounter` |
| PitPad 请求 | ~8 | `GetPitRequestList`, `GetPitRequestDtl`, `GetPitRequestListCount`, `SetPitRequestCageAction`, `SetPitRequestCageIVR`, `GetPitRequestTransferAllTran` |
| Telebet | ~5 | `GetTelebetRollingRequest`, `SetTelebetRollingRequest`, `SetTelebetPropsChipTranByRowId` |
| 其他 | ~20 | 外汇、BPlay、远程操作、来源历史等 |

### 2.17 ISettlementService（143 端点）⭐ 出粮/结算

**路径：** `RollsMary/RollsMary.Wcf/Interfaces/ISettlementService.cs`  
**实现：** `RollsMary/RollsMary.Wcf/Services/SettlementService.svc.cs` → `SettlementService : ISettlementService`

| 子域 | 数量 | 代表性方法 |
|------|------|-----------|
| MthEnd 月结 | ~10 | `GetMthEndInfo`, `GetMthEndPeriod`, `GetMthEndRecCount`, `GetMthEndFxRate`, `GetMthEndServiceLog`, `SetEasyBetMthEndSettle`, `spzDelMthEndInfo` |
| IOU Penalty 罚息 | ~15 | `GetIOUPenalty`, `GetIOUPenaltyList`, `GetIOUPenaltyOutstanding`, `GetIOUPenaltyRtn`, `GetIOUPenaltyDailyDtl`, `SetIOUPenalyteSet`, `SetProcessIOUPenalty`, `SetPenaltyCentre` |
| SettleTran 结算交易 | ~15 | `GetSettleTran`, `GetSettleTranDtlSum`, `SetSettleTran`, `SetSettleTranAdminMode`, `SetSettleTranPaid`, `SetProcessSettleTran`, `GetSettleTranComplexLst` |
| SettleInstant 即时结算 | ~25 | `GetSettleInstantInfo`, `GetSettleInstantSet`, `GetSettleInstantRolling`, `GetSettleInstantRollingDtl`, `SetSettleInstant`, `SetSettleInstantV2`, `SetSettleInstantV3`, `SetSettleInstantCommSet`, `SetSettleInstantCardSet`, `GetSettleInstantPrintOut` |
| BFTran BF 交易 | ~10 | `GetBFTran`, `GetBFTranLst`, `GetBFTranOutStanding`, `SetBFTran`, `SetProcessBFTranTransfer` |
| Commission 佣金 | ~10 | `GetCommissionSummary`, `GetComplexCommSummary`, `GetCompRateByLineGrp`, `GetCommissionCard`, `GetSettleInstantCommSetLst` |
| GroupMarker 组标记器 | ~8 | `GetGroupMarkerSettle`, `GetGroupMarkerSettleDtl`, `SetGroupMarkerSettle`, `SetGroupMarkerTrade`, `SetGenGroupMarkerSettleRt` |
| Settle Item Set | ~10 | `GetSettleItemSet`, `SetSettleItemSet`, `GetSettleItemDrinkSet`, `SetProcessSettleItemDrinkSet`, `GetOutLineSettleItemSet` |
| Bonus Points | ~5 | `GenBonusPoints`, `GetBonusPoints`, `SetBonusPoints`, `SetBonusPointsLog` |
| 其他 | ~30 | 利息、WynnPoint、SMS、费用等 |

### 2.18 其余接口一览

| 接口 | 端点数 | 实现类 | 职责简述 |
|------|--------|--------|----------|
| `IBPlayService` | 29 | `BPlayService` | BPlay 业务——转码、结算、佣金 |
| `IEMIService` | 14 | `EMIService` | EMI 设备集成 |
| `IEnquiryService` | 20 | `EnquiryService` | 查询/审计日志 |
| `IReportService` | 12 | `ReportService` | 报表服务（参数、Excel 导出） |
| `ISMSOperateDbService` | 2 | `SMSOperateDbService` | SMS 转送 |
| `ISMSService` | 13 | `SMSService` | SMS 发送/模板/OTP |
| `IStoreService` | 63 | `StoreService` | 货仓——筹码、IOU、月度利息 |
| `ITelebetService` | 96 | `TelebetService` | Telebet 电话投注——资金进出、Props Chip、CustChip、Exchange |
| `IUpdateClientService` | 2 | `UpdateClientService` | 客户端更新检查 |
| `IVIPService` | 37 | `VIPService` | VIP 服务——生日、InTouch、VIP Person |

---

## 3. CRM.Wcf 契约清单（10 个接口）

> ⚠️ 注意：目录名 `CRM.Wcf/Intefaces/` 是仓库原始拼写错误（应为 `Interfaces`）。

### 3.1 IBookingService（185 端点）⭐ CRM 最大接口

**路径：** `RollsMary/CRM.Wcf/Intefaces/IBookingService.cs`  
**实现：** `RollsMary/CRM.Wcf/Services/BookingService.svc.cs` → `BookingService : IBookingService`

| 子域 | 数量 | 代表性方法 |
|------|------|-----------|
| Action 写操作 | ~20 | `ActionBookingHotel`, `ActionBookingAirTicket`, `ActionBookingFerry`, `ActionBookingHeli`, `ActionBookingPickUp`, `ActionBookingRestaurant`, `ActionBookingShowTicket`, `ActionBookingTour`, `ActionBookingVisa`, `ActionBookingTravelPackage`, `ActionBookingPrivatePlane`, `ActionBookingLeading`, `ActionBookingAdditionalExpenses`, `ActionCashTransfer`, `ActionCheckInService`, `ActionHotelBookingRequest`, `ActionHotelChangeCheckIn`, `ActionPassengerDetails`, `ActionRoomBookingDetails` |
| GetBooking* 查询 | ~15 | `GetBooking`, `GetBookingAirTicketByBookingRid`, `GetBookingFerryByBookingRid`, `GetBookingHeliByBookingRid`, `GetBookingHotelByBookingRid`, `GetBookingRoomByBookingRid`, `GetBookingPickUpByBookingRid`, `GetBookingRestaurantByBookingRid`, `GetBookingShowByBookingRid`, `GetBookingTourGuideByBookingRid`, `GetBookingTravelPackageByBookingRid`, `GetBookingVisaByBookingRid` |
| GetBooking*Lst | ~20 | `GetBookingAirTicketLst`, `GetBookingFerryLst`, `GetBookingHeliLst`, `GetBookingHotelLst`, `GetBookingRoomLst`, `GetBookingPickUpLst` … |
| CashTransfer | ~15 | `GetCashTransfer`, `GetCashTransferLst`, `GetCashTransferDtl`, `GetCashTransferInAgentLst`, `GetCashTransferRefundLst`, `GetCashTransferByBooking`, `SetCashTransfer`, `SetCashTransferRefund`, `SetProcessCashTransferRefund` |
| DeptRoom 部门房间 | ~15 | `GetDeptRequestRoomLst`, `GetDeptResponseRoomLst`, `GetDeptRoomSummary`, `GetDeptRoomOptions`, `GetDeptRoomFollowQuery`, `SetDeptRequsetRoom`, `SetDeptResponseRoom` |
| Hotel 酒店 | ~15 | `GetHotelList`, `GetHotelRoom`, `GetHotelBookingRequest`, `GetHotelRequestDtl`, `GetHotelChangeCheckInList`, `GetHotelDailyCheckInLst`, `SetHotelRequest`, `SetHotelDailyCheckIn` |
| Passenger 旅客 | ~10 | `GetPassengerByBookingRid`, `GetPassengerDetailListByType`, `GetPassengerTravelDocs`, `SetPassengerDetails`, `GetPerson`, `GetPersonAuth` |
| 机票/路线/节目 | ~15 | `GetAirportListForBooking`, `GetRoute`, `GetProgramAgentLst`, `GetProgramLst`, `GetTicketPricing`, `SetTicketPricing`, `GetAirTicketRouteLst`, `GetAirTicketPassengerLst` |
| Voucher 凭单 | ~5 | `GetVoucherByBookingRid`, `GetTicketCollectionByBookingRid`, `GetTicketCollectionPoint` |
| 其他 | ~30 | Allotment、Show、Restaurant、Spa、Document、Expense 等 |

### 3.2 其余 CRM 接口一览

| 接口 | 端点数 | 实现类 | 职责简述 |
|------|--------|--------|----------|
| `IAgentService` | 10 | `AgentService` | CRM 端 Agent——账户关系分析、Downline、AlterationOfShare |
| `IIMService` | 11 | `IMService` | 即时通讯——聊天室、消息、读取状态 |
| `IInventoryService` | 68 | `InventoryService` | 库存——Item、Purchase、StockAdjustment/Movement/Sales、Warehouse |
| `IManagementService` | **0** | `ManagementService` | **空接口**——`//using` 全部注释，代码已废弃 |
| `IMarketingService` | 35 | `MarketingService` | CRM 市场——CorpEvent、Gift、ContactTran、Preference、PromotionSMS |
| `IMasterService` | 83 | `MasterService` | CRM 主档——Person、Hotel、Show、Restaurant、ServiceCounter、Shift、Lookup |
| `IOtherService` | 30 | `OtherService` | CRM 杂项——Advice、Complaint、PointsTrading |
| `IReportService` | 11 | `ReportService` | CRM 报表——CRMReport、ExcelReport、FilterParam |
| `IShareService` | 70 | `ShareService` | CRM 共享——跨模块的 Booking/CustomQuery/SMS/TaskSheet 查询 |

---

## 4. 实现类映射总表

### 4.1 RollsMary.Wcf Services

| 接口 | 实现类 | .svc 文件 |
|------|--------|-----------|
| `IAccountingService` | `AccountingService` | `Services/AccountingService.svc.cs` |
| `IAgentService` | `AgentService` | `Services/AgentService.svc.cs` |
| `IBaseService` | `BaseService` | `Services/BaseService.svc.cs` |
| `IBPlayService` | `BPlayService` | `Services/BPlayService.svc.cs` |
| `ICoreService` | `CoreService` | `Services/CoreService.svc.cs` |
| `ICreditControlService` | `CreditControlService` | `Services/CreditControlService.svc.cs` |
| `IEMIService` | `EMIService` | `Services/EMIService.svc.cs` |
| `IEnquiryService` | `EnquiryService` | `Services/EnquiryService.svc.cs` |
| `IExpenseService` | `ExpenseService` | `Services/ExpenseService.svc.cs` |
| `IForeignService` | `ForeignService` | `Services/ForeignService.svc.cs` |
| `IIVRService` | `IVRService` | `Services/IVRService.svc.cs` |
| `IMarkerService` | `MarkerService` | `Services/MarkerService.svc.cs` |
| `IMarketingService` | `MarketingService` | `Services/MarketingService.svc.cs` |
| `IMasterService` | `MasterService` | `Services/MasterService.svc.cs` |
| `IOperateDbService` | `OperateDbService` | `Services/OperateDbService.svc.cs` |
| `IOperateService` | `OperateService` | `Services/OperateService.svc.cs` |
| `IOthersService` | `OthersService` | `Services/OthersService.svc.cs` |
| `IPlaceService` | `PlaceService` | `Services/PlaceService.svc.cs` |
| `IPlaceService_NotePad` | `PlaceService_NotePad` | `Services/PlaceService_NotePad.svc.cs` |
| `IPokerService` | `PokerService` | `Services/PokerService.svc.cs` |
| `IReportService` | `ReportService` | `Services/ReportService.svc.cs` |
| `IRollingService` | `RollingService` | `Services/RollingService.svc.cs` |
| `ISettlementService` | `SettlementService` | `Services/SettlementService.svc.cs` |
| `ISMSOperateDbService` | `SMSOperateDbService` | `Services/SMSOperateDbService.svc.cs` |
| `ISMSService` | `SMSService` | `Services/SMSService.svc.cs` |
| `IStoreService` | `StoreService` | `Services/StoreService.svc.cs` |
| `ITelebetService` | `TelebetService` | `Services/TelebetService.svc.cs` |
| `IUpdateClientService` | `UpdateClientService` | `Services/UpdateClientService.svc.cs` |
| `IVIPService` | `VIPService` | `Services/VIPService.svc.cs` |

### 4.2 CRM.Wcf Services

| 接口 | 实现类 | .svc 文件 |
|------|--------|-----------|
| `IAgentService` | `AgentService` | `Services/AgentService.svc.cs` |
| `IBookingService` | `BookingService` | `Services/BookingService.svc.cs` |
| `IIMService` | `IMService` | `Services/IMService.svc.cs` |
| `IInventoryService` | `InventoryService` | `Services/InventoryService.svc.cs` |
| `IManagementService` | `ManagementService` | `Services/ManagementService.svc.cs` |
| `IMarketingService` | `MarketingService` | `Services/MarketingService.svc.cs` |
| `IMasterService` | `MasterService` | `Services/MasterService.svc.cs` |
| `IOtherService` | `OtherService` | `Services/OtherService.svc.cs` |
| `IReportService` | `ReportService` | `Services/ReportService.svc.cs` |
| `IShareService` | `ShareService` | `Services/ShareService.svc.cs` |

---

## 5. 通信协议与模式

### 5.1 方法签名模板

所有方法遵循统一模式：

```csharp
[OperationInspectorBehavior]          // 审计/鉴权拦截器
[OperationContract]                   // WCF 契约标记
[WebInvoke(Method = "POST",           // REST POST
           UriTemplate = "/MethodName")]
ResponseTypeRp MethodName(RequestTypeRt pRt);
```

### 5.2 命名约定

| 前缀 | 语义 | 示例 |
|------|------|------|
| `Get*` | 查询 | `GetAgentSummary`, `GetBookingList` |
| `Set*` | 创建/更新 | `SetAgent`, `SetBooking` |
| `Action*` | 复杂业务操作 | `ActionBookingHotel`, `ActionCashTransfer` |
| `SetProcess*` | 带审批/工作流的操作 | `SetProcessAgentAccountType` |

### 5.3 拦截器链

每个方法调用经过：
1. `OperationInspectorBehavior`（行为拦截器）→ 调用前注入审计/鉴权
2. 方法执行
3. `OperationInspector`（消息拦截器）→ 调用后日志

**证据：**
- `RollsMary/RollsMary.Wcf/Behaviors/OperationInspectorBehavior.cs`
- `RollsMary/RollsMary.Wcf/Inspectors/OperationInspector.cs`
- `RollsMary/CRM.Wcf/Behaviors/OperationInspectorBehavior.cs`
- `RollsMary/CRM.Wcf/Inspectors/OperationInspector.cs`

### 5.4 客户端消费

WPF 端通过 WCF 代理调用：
- `RollsMary/RollsMary.Core/Service/CoreRepository.cs` — 主 WCF 代理封装
- 各模块 `Service References/*/Reference.cs` — 自动生成的客户端代理（如 `PokerService/Reference.cs`、`ForeignService/Reference.cs` 等，总计 60K+ 行）

---

## 6. 客户端 Service References（自动生成代理）

以下 WPF 项目的 `Service References/` 目录存放自动生成的 WCF 客户端代理：

| WPF 模块 | Service Reference | 引用接口 |
|----------|-------------------|----------|
| `RollsMary.Core` | `CoreService` | `ICoreService` |
| `RollsMary.Poker` | `PokerService` | `IPokerService` |
| `RollsMary.Foreign` | `ForeignService` | `IForeignService` |
| `RollsMary.Marker` | `MarkerService` | `IMarkerService` |
| 其余模块 | *(需进一步确认)* | *(需进一步确认)* |

**证据：**
- `RollsMary/RollsMary.Poker/Service References/PokerService/Reference.cs`
- `RollsMary/RollsMary.Foreign/Service References/ForeignService/Reference.cs`
- `RollsMary/RollsMary.Marker/Service References/MarkerService/Reference.cs`

---

## 7. 端点统计汇总

| 维度 | 数量 |
|------|------|
| **RollsMary.Wcf 接口数** | 29 |
| **RollsMary.Wcf 端点总数** | ~1988 |
| **CRM.Wcf 接口数** | 10（含 1 个空接口） |
| **CRM.Wcf 端点总数** | ~503 |
| **总计接口** | **39** |
| **总计端点** | **~2491** |
| **端点最多（RollsMary）** | `IAgentService`（251） |
| **端点最多（CRM）** | `IBookingService`（185） |
| **端点最少（非空）** | `ISMSOperateDbService` / `IUpdateClientService`（各 2） |
| **空接口** | `CRM.Wcf/IManagementService`（0 端点） |

---

## 8. 盲区与待确认

- [ ] `CRM.Wcf/Intefaces/` 目录名拼写错误——建议排查 IIS 部署是否受影响
- [ ] `IManagementService` 为空接口，确认是否有历史部署依赖
- [ ] 各 Service 实现类的方法体实现详情待深潜
- [ ] CRM.Wcf 的 `IMarketingService` 原始计数为 42，但 UriTemplate 提取仅 35——需确认是否有多态重载或隐藏方法
- [ ] `RollsMary.Wcf/Interfaces/IBaseService.cs` 中部分方法缺少 SwaggerWcf 注解（如 `GetAgentSummary`），可能是历史遗留
