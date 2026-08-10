# Master 模块深潜

> 字面「主数据/基础数据」——实际是两大产品线（RollsMary + CRM）各自的配置中枢。  
> 焦点：权限脊柱（Role/Usr/Function）→ 公司部门设备 → 货币汇率代理类别 → 跨模块混合入口（CounterRolling/RollingCapital 等）。  
> 深潜度：⭐⭐（全量 WCF 端点枚举 + 权限写链读链对照 + 双线对比 + 排障判决序）

---

## 目录

1. [双线总览](#1-双线总览)
2. [WCF 端点全量](#2-wcf-端点全量)
3. [权限脊柱 — 写链](#3-权限脊柱--写链)
4. [权限脊柱 — 读链（登录菜单）](#4-权限脊柱--读链登录菜单)
5. [用户管理 USRLST/USRDTL](#5-用户管理-usrlstusrdtl)
6. [系统参数 SYSTABLELST](#6-系统参数-systablelst)
7. [公司/部门/设备/汇率等竖井](#7-公司部门设备汇率等竖井)
8. [CRM.Master — 独立主数据线](#8-crmmaster--独立主数据线)
9. [跨模块混合入口](#9-跨模块混合入口)
10. [SP 速查](#10-sp-速查)
11. [排障判决序](#11-排障判决序)
12. [演示数据最小集](#12-演示数据最小集)
13. [VERIFY SQL](#13-verify-sql)

---

## 1. 双线总览

| 维度 | RollsMary.Master | CRM.Master |
|------|------------------|------------|
| 项目路径 | `RollsMary/RollsMary.Master/` | `RollsMary/CRM.Master/` |
| 核心职责 | 权限脊柱 + 通用主数据 | CRM 侧酒店/餐饮/路线/活动/费用/SPA 等主数据 |
| WCF 接口 | `IMasterService`（114 端点） | `CRM.Wcf/Intefaces/IMasterService`（84 端点） |
| 数据层 | `MasterInfo.cs`（2420 行，107+ 方法） | CRM.Data 下独立 Master.dbml |
| 权限表 | mRole/mFunction/mRoleFunction/mUsr | 共用同一套权限表（mRole 等） |
| 配置 UI | `ViewModelLocator.cs`（27,585 行，注册 60+ VM） | 独立 `ViewModelLocator.cs`（35,529 行） |
| SP 集 | spq.GetRoleList / spa.SetRole 等通用 SP | spq.GetHotel_Master / spq.GetRestaurantSettings_Master 等 CRM 专用 SP |

**双线共用**：权限脊柱表（mRole / mFunction / mRoleFunction / mUsr）和 mSysTable。  
**双线独立**：各自的业务主数据表（RollsMary 的 mCompany/mCage vs CRM 的 Hotel/Restaurant）。

---

## 2. WCF 端点全量

### 2.1 RollsMary.Wcf IMasterService（114 端点）

> 完整接口路径：`RollsMary/RollsMary.Wcf/Interfaces/IMasterService.cs`

| 功能组 | 端点数 | 代表方法 |
|--------|--------|----------|
| 角色权限 | 12 | GetRoleLst / SetRole / GetRoleFunctionList_ByRoleCd / SetRoleFunction_ByList / SetFunction / CloneRoleAndRoleProg |
| 用户管理 | 5 | GetUserLst / GetUsr_ByRowId / SetUsr / GetUsr / GetUsrCheck_ADAccount |
| 系统参数 | 3 | GetSysTableLst / SetSysTable / GetSysTable_ByItemCode |
| 公司管理 | 5 | GetCompany / GetCompany_ByRowId / SetCompany / GetCompanyPublicIP / SetCompanyPublicIP |
| 部门团队 | 8 | GetDepartmentLst / SetDepartment / GetTeamList / SetTeam / GetTeamMembers / GetTeamTargetSet |
| 货币汇率 | 4 | GetCurrencyRate / SetCurrencyRate / GetCurrency / SetCurrencyRateBatch |
| 利息利率 | 3 | GetInterestRateLst / SetInterestRate |
| 代理类别 | 5 | GetAgentCategoryLst / SetAgentCategory / GetAgentCategoryLst_ByAgentCodeIn |
| 设备管理 | 3 | GetDeviceList / SetDevice |
| 班次授权 | 6 | GetShiftAuthLst / SetShiftAuth / GetShiftUserLst / SetShiftUser |
| SMS 模板 | 5 | GetSpecialSMSSetLst / GetSpecialSMSWorkLst / SetSpecialSMS |
| 可编辑字典 | 4 | GetEditableLookUpItemTypes / GetEditableLookUpItem / SetLookUpItem |
| 文档管理 | 3 | GetDocumentLst / SetDocument |
| 公司赢输 | 3 | GetCompWinLossCompLst / SetCompWinLossComp |
| 排除用户 | 2 | GetExcludeUser / SetExcludeUser |
| 一条龙特殊设定 | 2 | GetRollingCentreSpecialSetLst / SetProcessRollingCentreSpecialSet |
| 其他 | 12 | GetGift / SetGift / GetFunctionByRoot / GenAccessToken / ExcelExport / GetLDAP / SetAuthorSource / GetCompanyCoverage / GetSMSRecovery / BTM_Api_* / GetCompanyGPSLst / SetSunpplActionCodeFailLog |

**证据**：`RollsMary/RollsMary.Wcf/Interfaces/IMasterService.cs`（604 行，114 个 `UriTemplate`）

### 2.2 CRM.Wcf IMasterService（84 端点）

> 接口路径：`RollsMary/CRM.Wcf/Intefaces/IMasterService.cs`（原始拼写错误 `Intefaces`）

| 功能组 | 代表性端点 |
|--------|-----------|
| 酒店 | GetHotel_Master / SetHotel / GetHotelRoom / SetHotelRoom / GetHotelRoomPricing |
| 餐厅 | GetRestaurantSettings / GetRestaurantSettingByName |
| 路线 | GetRoute_Master / GetRouteTicket / SetRouteTicket |
| 活动/演出 | GetEvent / SetEvent / GetShow_Master / GetTicketCollectionPoint |
| SPA | GetSpaDetail / SetSpaDetail |
| 机场 | GetAirport / SetAirport |
| 费用类型 | GetExpenseType_Master / GetExpenseSubtype_Master |
| 人员/偏好/证件 | GetPerson_Master / GetPersonAuth / GetPersonTravelDoc / GetPersonPreference |
| 班次/交接 | GetShiftDetails / GetShiftPeriodByDepartment / GetShiftHandover |
| 服务台 | GetServiceCounterLogDt / GetServiceCounterContact |
| 房间分配 | GetAllotmentHotel / ActionRoomAllot / GetRoomAllotment_Master |
| 凭证 | GetVoucher / SetVoucher |
| 旅行社/套票/任务单 | GetTravelAgency / GetTravelPackageType / GetRptTaskSheet |
| 字典 | GetLookup / SetLookUp |

**证据**：`RollsMary/CRM.Wcf/Intefaces/IMasterService.cs`（84 个端点）

---

## 3. 权限脊柱 — 写链

### 3.1 总览

```text
┌─────────────────────────────────────────────────────────────┐
│                       权限配置写链                           │
├───────────────┬─────────────────┬───────────────┬──────────┤
│ mFunction     │ mRole           │ mRoleFunction │ mUsr     │
│ 功能目录      │ 角色            │ 角色×功能授权   │ 用户     │
├───────────────┼─────────────────┼───────────────┼──────────┤
│ ROLEFUNCTION* │ ROLELST→ROLEDTL │ (矩阵勾选)     │ USRLST→  │
│ 按功能看授权   │ 角色列表/详情    │ Matrix保存    │ USRDTL   │
│               │                 │ SetRoleFunc…  │ SetUsr   │
└───────────────┴─────────────────┴───────────────┴──────────┘
```

### 3.2 ROLELST — 角色列表

**链路**：

```text
菜单 ROLELST (ViewModelCode.cs)
  → RoleLstViewModel.cs (RollsMary.Master/ViewModel/)
  → IMasterRepository.GetRoleLst(GetRoleRt)
  → WCF: GetRoleLst → MasterService.svc.cs:26
  → MasterInfo.GetRoleLst → spq.GetRoleList
  → 过滤：pUserLineGrp = LoginInfo.wLineGrp（跨线角色不可见）
  → 选择 → 编辑消息 → ROLEDTL（I/U）
  → 「用户」按钮 → USRLST（bData = RoleCd 预滤）
```

| 项 | 值 |
|----|-----|
| 源码 | `RollsMary.Master/ViewModel/RoleLstViewModel.cs` |
| WCF 端点 | `POST /GetRoleLst` |
| 主 SP | `spq.GetRoleList` |
| 主表 | `mRole` |
| 空列表 = E1 | mRole 0 行（干净库预期） |

### 3.3 ROLEDTL — 角色详情·授权矩阵

**加载链**：

```text
pActionType=I（新增）：空 RoleResult，wStatus='A'
pActionType=U（编辑）：
  GetRole_ByRowID → RoleResult
  → LoadRoleFunction(RoleRid, RoleCd)
    → GetRoleFunctionList_ByRoleCd(pRoleRid, pRoleCd)
      → MasterInfo:299 → SP: GetRoleFunctionList_ByRoleCd
        → FROM mFunction f (wStatus='A')
          LEFT JOIN mRoleFunction 汇总
          → wRoleStatus = ISNULL(r.wStatus, 'T')
    → RoleUtil.GetFunctionItem：按树从 ROOT 展开
       列 = 标准 ActionType {VIEW, MENU, SEARCH, INSERT, UPDATE, DELETE, PRINT, EXPORT}
       勾选态 = wRoleStatus == 'A'
```

**矩阵保存**（`RoleDtlViewModel.cs` SaveData）：

```text
Before_Save：
  RoleCd / Title 必填
  RoleCd 只 ASCII
  停用(wStatus='T') 且 wUserCount>0 → 禁止（msgErrorRoleUserCount）

Before_Del：
  wUserCount>0 → 禁止（msgErrorRoleUserCountDel）

SaveData：
  1) spa.SetRole(I/U/D) → mRole；I 可带 wCloneRoleRid 克隆源角色
  2) 若有矩阵：
     spa.SetRoleFunction_ByList(XML)
       → 按 (RoleRid, FunctionCd, ActionType) upsert mRoleFunction
       → wRoleStatus 写入 wStatus（A=生效，T=未勾）
```

| 规则 | 含义 | 错误码 |
|------|------|--------|
| 有用户不能停用角色 | UI `msgErrorRoleUserCount` | — |
| 有用户不能删角色 | `msgErrorRoleUserCountDel` | — |
| 新增可克隆 | 选 CloneRole → LoadRoleFunction 源矩阵 | — |
| RoleCd + LineGrp 唯一 | SetRole I 时 ErrCode=1 | 1 |

**源码**：`RollsMary.Master/ViewModel/RoleDtlViewModel.cs`（38,852 行，含完整矩阵逻辑）

### 3.4 子页：ROLEFUNCTIONITEM / ROLEACTIONITEM

- **ROLEFUNCTIONITEM**：某一 FunctionCd 下跨角色看/改动作列 → `GetRoleFunctionList_ByFunctionCd`
- **ROLEACTIONITEM**：从 ROLEDTL 传入的当前 Action + FunctionRow + 所有角色，管理「哪个角色有此动作」

最终均写 **mRoleFunction**。

**源码**：
- `RollsMary.Master/ViewModel/RoleFunctionItemViewModel.cs`（11,925 行）
- `RollsMary.Master/ViewModel/RoleActionItemViewModel.cs`（10,260 行）

### 3.5 鸡生蛋问题（RF7）

> 打开 ROLELST 菜单本身需要 mRoleFunction 中有 `ROLELST`+`MENU`（及 VIEW）授权。  
> 干净库若只有「能登录的 mUsr」而无任何 RoleFunction → **连权限维护画面都进不去**，只能 SQL/恢复包补数据。

### 3.6 功能目录 mFunction

| 能力 | 说明 |
|------|------|
| `spa.SetFunction` | Data/WCF 有接口；Master UI **无**独立 FUNCTIONLST 主屏 |
| `GetFunction_ByFunctionCd` | 给角色矩阵列 ActionType 用 |
| `GetFunctionByRoot` | 按用户角色取 MENU 树（`POST /GetFunctionByRoot`） |
| `mFunction_Offline` | Offline 客户端只读此表 |

**8 个标准 ActionType**：`VIEW, MENU, SEARCH, INSERT, UPDATE, DELETE, PRINT, EXPORT`  
源码：`RollsMary.Master/Helpers/RoleUtil.cs:147-148`

---

## 4. 权限脊柱 — 读链（登录菜单）

> 登录读链全量分析在 `modules/CoreInfo-ProcessLogin.md`，此处仅列出与 Master 配置侧的对照。

| 配置写 (Master) | 登录读 (CoreInfo) |
|-----------------|-------------------|
| mRoleFunction.wStatus=**A** | GetRoleFunctionList WHERE mrf.wStatus=**A** |
| mFunction.wStatus=**A** | 同上 JOIN mf.wStatus=**A** |
| ActionType=**MENU** 勾选 | MenuViewModel 只建菜单树 |
| ActionType=SEARCH/UPDATE/… | Check_RoleFunction 按钮灰亮 |
| 用户 mUsr.wRoleCd = 角色 | ProcessLogin 用 wUsrId → RoleCd → RoleRid |

**关键规则**：改完权限必须**重新登录**（或重新拉 RoleFunctionList），当前会话内存不会自动刷新。

---

## 5. 用户管理 USRLST/USRDTL

### 5.1 列表

```text
USRLST (ViewModelCode.cs)
  → UsrLstViewModel.cs
  → GetUserLst（工号/登录名/角色/部门/状态）
  → POST /GetUserLst → spq.GetUsrList
  → 可从 ROLELST 带 RoleCd 预填
  → 详情 USRDTL
```

### 5.2 详情

| 字段 | 作用 |
|------|------|
| **wRoleCd** | 绑到 mRole；决定菜单 |
| wStatus | **ACTIVE** 才参与 GetRoleFunctionList |
| 密码/ActionCode | 登录门禁；见 CoreInfo 深潜 |
| 改角色 | 可能要求 USRDTL+UPDATE 的 AuthStaffCard（`SetChkAuthStaffCard`） |

**源码**：`RollsMary.Master/ViewModel/UsrDtlViewModel.cs`（26,422 行）  
**SP**：`spa.SetUsr`（I/U/D；与 ProcessLogin 用的 mUsr 同一张表）

### 5.3 密码规则

> `UsrDtlViewModel.cs:150` — 最少一个数字、一个大写、一个小写（6-10 位）

### 5.4 配置闭环（有权限 UI 时）

```
1. 保证 mFunction 目录已 A（通常来自恢复包）
2. ROLEDTL 勾 MENU+业务动作 → Save
3. USRDTL 指到该 RoleCd，用户 ACTIVE
4. 重新登录 → 菜单出现
```

无 ROLELST 菜单时：跳过 UI，直接 SQL/备份灌 mRoleFunction。

---

## 6. 系统参数 SYSTABLELST

```text
SYSTABLELST → SysTableLstViewModel
  → GetSysTableLst → mSysTable
  → 可按 Type/Desc/ItemCode/Value/IsEditByUser 过滤
```

**不替代 RoleFunction**，但开关常叠加「有菜单无行为」：

| ItemCode 例 | 影响 |
|-------------|------|
| `IS_EASYBET_V2` | 码房 EasyBet 新流 |
| `SCMv3_API_URL` | 外线回呼 |
| `LDAP_*` | 域登录 |
| 各类 `API_URL` | 外系统连接 |

**源码**：`RollsMary.Master/ViewModel/SysTableLstViewModel.cs`（9,562 行）

---

## 7. 公司/部门/设备/汇率等竖井

RollsMary.Master 除了权限脊柱，还管以下通用主数据：

| FunctionCd 族 | UI 入口 | 主表 | ViewModel |
|---------------|---------|------|-----------|
| **COMPANYLST** | 公司列表 | mCompany | `CompanyLstViewModel.cs` (9,525 行) |
| **COMPANYDTL** | 公司详情 | mCompany | `CompanyDtlViewModel.cs` (44,355 行) |
| **DEPARTMENTLST** | 部门列表 | mDepartment | `DepartmentLstViewModel.cs` (8,793 行) |
| **DEVICELST** | 设备列表 | mDevice | `DeviceLstViewModel.cs` (10,628 行) |
| **CURRENCY_RATE_LST** | 汇率列表 | 汇率表 | `CurrencyRateLstViewModel.cs` (13,759 行) |
| **CURRENCY_RATE_LST_BATCH** | 批量汇率 | 汇率表 | `CurrencyRateLstBatchViewModel.cs` (24,743 行) |
| **INTEREST_RATE_LST** | 利率列表 | 利率表 | `InterestRateLstViewModel.cs` (7,021 行) |
| **AGENTCATEGORYLST** | 代理类别 | AgentCategory | `AgentCategoryLstViewModel.cs` (8,799 行) |
| **SHIFTAUTHLST/DTL** | 班次授权 | ShiftAuth | `ShiftAuthLstViewModel.cs` (8,900 行) |
| **SHIFTUSERLST/DTL** | 当值员工 | ShiftUser | `ShiftUserLstViewModel.cs` (15,001 行) |
| **TEAMMEMBERLST/DTL** | 部门组别 | Team | `TeamMemberLstViewModel.cs` (12,321 行) |
| **EDITABLELOOKUPITEMLST** | 可编辑字典 | LookUp | `EditableLookUpItemLstViewModel.cs` (8,786 行) |
| **SYSSMSLST** | SMS 模板 | SMS | `SysSMSLstViewModel.cs` (9,696 行) |
| **SPECIALSMSLST** | 特殊 SMS | SMS | `SpecialSMSLstViewModel.cs` (7,225 行) |
| **EXCLUDEUSERLST** | 排除用户 | ExcludeUser | `ExcludeUserLstViewModel.cs` (15,483 行) |
| **MONITORPHOTOLST** | 监控照片 | MonitorPhoto | `MonitorPhotoLstViewModel.cs` (8,382 行) |
| **GIFTLST** | 礼品 | Gift | `GiftLstViewModel.cs` (7,509 行) |
| **COMPWINLOSSLST** | 公司赢输 | CompWinLoss | `CompWinLossCompLstViewModel.cs` (8,840 行) |

**全部注册入口**：`RollsMary.Master/ViewModel/ViewModelLocator.cs`（27,585 行，60+ ViewModel 注册）

---

## 8. CRM.Master — 独立主数据线

CRM.Master 管理 CRM 子系统的主数据，独立于 RollsMary 权限体系但共用用户/角色表。

### 8.1 管理域

| 域 | UI 入口 | 关键 SP |
|----|---------|---------|
| 酒店 | HotelSettingLst/Dtl | `spq.GetHotel_Master` / `spa.SetHotel` |
| 酒店房间 | HotelRoomNameSettingLst/Dtl | `spq.GetHotelRoom_Master` |
| 房间定价 | RoomSellingPriceAndCostLst/Dtl | — |
| 餐厅 | RestaurantSettingLst/Dtl | `spq.GetRestaurantSettings_Master` |
| 路线（渡轮） | RouteFerryLst/Dtl | `spq.GetRoute_Master` |
| 路线（直升机） | RouteHeliLst/Dtl | `spq.GetRoute_Master` |
| 路线票据 | RouteTicketLst/Dtl | — |
| 活动/事件 | EventLst/Dtl | — |
| 活动代码 | EventCodeLst/Dtl | — |
| 演出 | ShowTicketLst/Dtl | `spq.GetShow_Master` |
| 取票点 | TicketCollectionPointLst/Dtl | `spq.GetTicketCollectionPoint_Master` |
| SPA | SpaSettingsLst/Dtl | — |
| 机场 | AirportLst/Dtl | `spq.GetAirport_Master` |
| 费用类型 | ExpenseTypeLst/Dtl | `spq.GetExpenseType_Master` |
| 费用子类型 | ExpenseSubTypeLst/Dtl | `spq.GetExpenseSubtype_Master` |
| 人员 | PersonLst/Dtl | `spq.GetPerson_Master` |
| 人员证件 | PersonTravelDocLst/Dtl | `spq.GetPersonTravelDoc_Master` |
| 人员授权 | (内嵌) | `spq.GetPersonAuth_Master` |
| 偏好设置 | PreferenceTypeDtl | — |
| 关系 | RelationShipDtl | — |
| 班次 | ShiftLst/Dtl | `spq.GetShiftDetails_Master` |
| 班次交接 | ShiftHandoverLst/Dtl | — |
| 服务台 | ServiceCounterLst/Dtl | — |
| 凭证 | VoucherLst/Dtl | `spq.GetVoucher_Master` |
| 旅行社 | TravelAgencyLst/Dtl | — |
| 套票类型 | TravelPackageTypeLst/Dtl | — |
| 任务单类型 | TaskSheetTypeLst/Dtl | — |
| 房间分配 | RoomAllotmentQuantityLst/Dtl | `spq.GetRoomAllotment_Master` |
| 工作日志 | WorkLogLst | — |
| 投诉通知 | ComplaintNotificationSetting | — |
| 赌场卡 | CasinoCardDtl | — |
| CRM 字典 | CRMLookUpLst/Dtl | — |

### 8.2 与 RollsMary.Master 的关键差异

| 维度 | RollsMary.Master | CRM.Master |
|------|------------------|------------|
| 角色/用户管理 | ✅ 有完整 UI | ❌ 无——复用 RollsMary 的 |
| 权限矩阵 | ✅ ROLEDTL | ❌ 无 |
| Data 源 | `RollsMary.Data/Infos/Master/MasterInfo.cs` | `CRM.Data/DataContext/Master.dbml` |
| WCF | `RollsMary.Wcf/Services/MasterService.svc` | `CRM.Wcf` 内独立 MasterService |
| SP 命名 | `spq.GetRoleLst` | `spq.GetHotel_Master` 等（后缀 `_Master`） |

**证据**：
- `RollsMary/CRM.Master/Service/IMasterRepository.cs`（12,736 行，独立接口）
- `RollsMary/CRM.Master/Service/MasterRepository.cs`（53,443 行）
- `DB-Source Control/CrmDB/Stored Procedures/spq.*_Master.sql`（~20+ 个专用 SP）

---

## 9. 跨模块混合入口

Master 菜单下包含一些不属于纯「主数据」的跨模块入口：

| 入口 | FunctionCd | 所属模块 | 说明 |
|------|-----------|----------|------|
| **账房转码** | `COUNTERROLLING` | Rolling | 在 Master 菜单下打开，但走 IRollingService |
| **一条龙特殊设定** | (Master 内) | Rolling | `RollingCentreSpecialSetLstViewModel` 在 Master 项目中！ |
| **公司赢输** | `COMPWINLOSSLST` | Operate | CompWinLoss 在 Master 项目内管理 |
| **监控照片** | `MONITORPHOTOLST` | — | 监控相关，在 Master 项目内 |
| **排除用户** | `EXCLUDEUSERLST` | — | 排除用户管理 |
| **RollingCapital** | (Master 内) | Rolling | `RollingCapitalLstViewModel` 在 Master 项目中 |
| **RollingEditRefNo** | (Master 内) | Rolling | `RollingEditRefNoViewModel` 在 Master 项目中 |

**分析**：Rolling 的 CounterRolling、RollingCapital、RollingEditRefNo、RollingCentreSpecialSet 的 **UI 均在 Master 项目内**，但 WCF 调用走的是 `IRollingService`（非 IMasterService）。这说明 Master 是做 UI 容器，真正的业务逻辑仍在 Rolling 模块。

**证据**：
- `RollsMary.Master/ViewModel/CounterRollingViewModel.cs`（13,644 行）
- `RollsMary.Master/ViewModel/RollingCapitalLstViewModel.cs`（3,214 行）
- `RollsMary.Master/ViewModel/RollingCentreSpecialSetLstViewModel.cs`（13,597 行）

---

## 10. SP 速查

### 10.1 RollsMary 权限核心 SP

| SP | 用途 | 位置 |
|----|------|------|
| `spq.GetRoleList` | 角色列表 | Rollex.Db/RollsmaryDB |
| `spq.GetRoleFunctionList` | 登录菜单读 | 同上 |
| `spq.GetRoleFunctionList_ByRoleCd` | 角色授权矩阵 | 同上 |
| `spq.GetRoleFunctionList_ByFunctionCd` | 按功能跨角色查授权 | 同上 |
| `spq.GetFunction_ByFunctionCd` | 功能目录条目 | 同上 |
| `spq.GetFunctionByRoot` | 按用户取菜单树 | 同上 |
| `spq.GetUsrList` | 用户列表 | 同上 |
| `spa.SetRole` | 角色 I/U/D | 同上 |
| `spa.SetRoleFunction_ByList` | 批量写 mRoleFunction | 同上 |
| `spa.SetRoleFunction_ByListModel` | Model 变体 | 同上 |
| `spa.SetUsr` | 用户 I/U/D | 同上 |
| `spa.SetFunction` | 功能 I/U/D | 同上 |

### 10.2 CRM Master SP（抽样）

| SP | 用途 |
|----|------|
| `spq.GetHotel_Master` | 酒店主数据 |
| `spq.GetHotelRoom_Master` | 酒店房间 |
| `spq.GetRestaurantSettings_Master` | 餐厅设置 |
| `spq.GetRestaurantSettingByName_Master` | 按名查餐厅 |
| `spq.GetRoute_Master` | 路线 |
| `spq.GetShow_Master` | 演出 |
| `spq.GetAirport_Master` | 机场 |
| `spq.GetShiftDetails_Master` | 班次详情 |
| `spq.GetPerson_Master` | 人员 |
| `spq.GetPersonAuth_Master` | 人员授权 |
| `spq.GetPersonTravelDoc_Master` | 人员证件 |
| `spq.GetVoucher_Master` | 凭证 |
| `spq.GetRoomAllotment_Master` | 房间分配 |
| `spq.GetTicketCollectionPoint_Master` | 取票点 |
| `spq.GetExpenseType_Master` | 费用类型 |
| `spq.GetExpenseSubtype_Master` | 费用子类型 |

**完整路径**：`DB-Source Control/CrmDB/Stored Procedures/spq.*_Master.sql`（~40+ 个文件）

---

## 11. 排障判决序

```text
1) 能 ProcessLogin？ → 否：走登录链排障（不是 Master 问题）
2) RoleFunctionList=0？ → 查 mFunction/mRoleFunction 状态（F1–F6 / RF1–RF5）
3) 能开 ROLELST？ → 否 RF7：只能 SQL/恢复包补数据
4) 矩阵空？ → RF2 mFunction 优先于「没勾选」
5) 勾了菜单无？ → 是否 A（mFunction.wStatus='A'）、是否 MENU、是否重登（RF6）
```

### 干净库必挂码（RF1–RF10）

| 码 | 条件 | 现象 |
|----|------|------|
| **RF1** | mRole 0 行 | ROLELST 空；无法绑用户 |
| **RF2** | mFunction 0 或全 N | ROLEDTL 矩阵空；登录也空 |
| **RF3** | mRoleFunction 全 T/0 | 有角色仍无菜单 |
| **RF4** | 用户 RoleCd 与 mRole 不一致 | 登录 0 授权行 |
| **RF5** | 用户非 ACTIVE | 被 SP 滤掉 |
| **RF6** | 改权限未重登 | 会话仍旧列表 |
| **RF7** | 无 ROLELST 授权 | 无法用 UI 修权限 |
| **RF8** | LineGrp 过滤看不到角色 | 跨线「角色丢失」 |
| **RF9** | 角色有用户仍试图停用/删除 | UI 拦截 |
| **RF10** | Offline 表未灌 | 离线客户端菜单空 |

> 来自 `docs/系统演练/模拟/Master-权限维护地图.md` §7。

---

## 12. 演示数据最小集

干净库至少需要以下数据才能让权限 UI 可用：

| 表 | 最少行 | 说明 |
|----|--------|------|
| mUsr | 1 行 | ACTIVE，有 wRoleCd |
| mRole | 1 行 | RoleCd = 某值 |
| mFunction | N 行 | 至少含 ROLELST/MENU/A + ROLEDTL/MENU/A + USRLST/MENU/A |
| mRoleFunction | N 行 | 每个需要授权的 (RoleCd, FunctionCd, ActionType) 一条，wStatus='A' |

**最小 SQL 骨架**（仅示意，非完整）：
```sql
-- 1) 角色
INSERT INTO mRole (wRoleCd, wTitle, wStatus, wLineGrp)
VALUES ('ADMIN', 'Administrator', 'A', 'ALL');
-- 2) 功能
INSERT INTO mFunction (wFunctionCd, wParentCd, wActionType, wStatus, wSort)
VALUES ('ROLELST', 'ROOT', 'MENU', 'A', 1);
-- 3) 授权
-- 从 RoleRid + FunctionCd + ActionType 构造 mRoleFunction
-- 4) 用户
UPDATE mUsr SET wRoleCd = 'ADMIN' WHERE wUserId = 'yourid';
```

---

## 13. VERIFY SQL

```sql
-- 结构存在性
SELECT OBJECT_ID('dbo.mRole') AS mRole,
       OBJECT_ID('dbo.mFunction') AS mFunction,
       OBJECT_ID('dbo.mRoleFunction') AS mRoleFunction,
       OBJECT_ID('dbo.mUsr') AS mUsr,
       OBJECT_ID('dbo.mSysTable') AS mSysTable;

-- 规模
SELECT 'mRole' k, COUNT(*) n FROM mRole
UNION ALL SELECT 'mFunction_A', COUNT(*) FROM mFunction WHERE wStatus='A'
UNION ALL SELECT 'mFunction_MENU_A', COUNT(*) FROM mFunction WHERE wStatus='A' AND wActionType='MENU'
UNION ALL SELECT 'mRoleFunction_A', COUNT(*) FROM mRoleFunction WHERE wStatus='A'
UNION ALL SELECT 'mUsr_ACTIVE', COUNT(*) FROM mUsr WHERE wStatus='ACTIVE'
UNION ALL SELECT 'mSysTable', COUNT(*) FROM mSysTable;

-- 某用户菜单模拟（替换 wUserId）
SELECT f.wFunctionCd, f.wActionType, f.wParentCd, f.wDllName, f.wNamespace
FROM mFunction f
JOIN mRoleFunction rf ON f.wFunctionCd = rf.wFunctionCd AND rf.wStatus = 'A'
JOIN mRole r ON rf.wRoleRid = r.wRowID AND r.wStatus = 'A'
JOIN mUsr u ON r.wRoleCd = u.wRoleCd AND u.wStatus = 'ACTIVE'
WHERE f.wStatus = 'A' AND u.wUserId = @pUserId
ORDER BY f.wSort;
```

---

## 附录 A：关键源文件索引

| 项 | 路径 |
|----|------|
| WCF 接口 | `RollsMary/RollsMary.Wcf/Interfaces/IMasterService.cs`（114 端点） |
| WCF 实现 | `RollsMary/RollsMary.Wcf/Services/MasterService.svc.cs` |
| Data 层 | `RollsMary/RollsMary.Data/Infos/Master/MasterInfo.cs`（2,420 行） |
| 客户端 WCF 代理 | `RollsMary/RollsMary.Master/Service/MasterRepository.cs`（1,373 行） |
| 客户端接口 | `RollsMary/RollsMary.Master/Service/IMasterRepository.cs`（196 行） |
| 角色工具 | `RollsMary/RollsMary.Master/Helpers/RoleUtil.cs`（218 行） |
| 角色列表 VM | `RollsMary/RollsMary.Master/ViewModel/RoleLstViewModel.cs` |
| 角色详情 VM | `RollsMary/RollsMary.Master/ViewModel/RoleDtlViewModel.cs` |
| 用户列表 VM | `RollsMary/RollsMary.Master/ViewModel/UsrLstViewModel.cs` |
| 用户详情 VM | `RollsMary/RollsMary.Master/ViewModel/UsrDtlViewModel.cs` |
| 系统参数 VM | `RollsMary/RollsMary.Master/ViewModel/SysTableLstViewModel.cs` |
| VM 注册 | `RollsMary/RollsMary.Master/ViewModel/ViewModelLocator.cs`（27,585 行） |
| FunctionCd 常量 | `RollsMary/RollsMary.Share/Global/Constants/ViewModelCode.cs` |
| CRM WCF 接口 | `RollsMary/CRM.Wcf/Intefaces/IMasterService.cs`（84 端点） |
| CRM 客户端 | `RollsMary/CRM.Master/Service/MasterRepository.cs`（53,443 行） |
| CRM VM 注册 | `RollsMary/CRM.Master/ViewModel/ViewModelLocator.cs`（35,529 行） |
| 已有模拟 | `docs/系统演练/模拟/Master-权限维护地图.md` |
| 已有循环日志 | `docs/系统演练/循环日志/0038-Master权限维护地图P3.md` |

## 附录 B：数据流全图

```text
┌──────────────────────────────────────────────────────────────────────┐
│                         Master 数据流                                 │
├──────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  [WPF UI]                                                            │
│    ├─ RollLstView/RoleDtlView  (权限)  ─────┐                        │
│    ├─ UsrLstView/UsrDtlView     (用户)  ────┤                        │
│    ├─ SysTableLstView           (参数)  ────┤                        │
│    ├─ CompanyLstView            (公司)  ────┤                        │
│    ├─ DepartmentLstView         (部门)  ────┤                        │
│    ├─ CurrencyRateLstView       (汇率)  ────┤                        │
│    ├─ CounterRollingView        (转码)  ────┼─ 跨模块                │
│    └─ CRM Master Views          (CRM)  ─────┤                        │
│        │                                    │                        │
│        ▼                                    ▼                        │
│  [MasterRepository]               [CRM.MasterRepository]             │
│  (WCF 客户端代理)                 (WCF 客户端代理)                    │
│        │                                    │                        │
│        ▼                                    ▼                        │
│  [IMasterService] 114 ep          [CRM.Wcf IMasterService] 84 ep    │
│  (RollsMary.Wcf)                  (CRM.Wcf)                          │
│        │                                    │                        │
│        ▼                                    ▼                        │
│  [MasterInfo.cs] 107+ mtd         [Master.dbml]                      │
│  (RollsMary.Data)                 (CRM.Data)                         │
│        │                                    │                        │
│        ▼                                    ▼                        │
│  [SP: spq.*/spa.*]                [SP: spq.*_Master]                 │
│  (RollsMary 主库)                 (CrmDB)                            │
│        │                                    │                        │
│        ▼                                    ▼                        │
│  ┌─────────────────────────────────────────────────────────┐        │
│  │ 权限: mRole / mFunction / mRoleFunction / mUsr / mSysTable│        │
│  │ 公司: mCompany / mCage / mDepartment / mDevice │        │
│  │ 汇率: FxMaster                                    │        │
│  │ CRM: Hotel / Restaurant / Route / Event / …        │        │
│  └─────────────────────────────────────────────────────────┘        │
└──────────────────────────────────────────────────────────────────────┘
```
