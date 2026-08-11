# Agent 摘要 · 码房(FinancialCentre) · Rolling 中心列表（纯静态）

> 程序集：`RollsMary.Agent` / `RollsMary.Store` / `RollsMary.Rolling`  
> 与 Enquiry / Marker **不同入口**，但共享 **mAgent / eIOU* / eCapitalTran / eChipTran / eRoll\*** 事实族。

---

## 0. 总览

| 界面 / FunctionCd | 程序集 | 主 SP（入口） | 主事实 | 说明 |
|-------------------|--------|---------------|--------|------|
| **AGENT_SUMMARY**（+ DICJ） | Agent | **spq.GetAgentSummary** + 十余子 SP | **mAgent** 脊柱 + 批额/借贷/转码金额聚合 | 「查数易」总面板；按 **pAgentCodeIn** 加载 |
| **FINANCIAL_CENTRE**（+ DICJ） | Store | **GetChipTran** / **GetCapitalTran_ByAgent_*** 族 | **eChipTran** + **eCapitalTran**（+arch） | 码房：存提 / 冻 / 持 / 利息 / 团贷等操作台 |
| **ROLLCENTERLST** | Rolling | **spq.GetRollingCenterLst** | **eRollingCentre** + **eRollingCentreDtl** + **eRollTran** | 「一条龙管理」列表 |
| ROLLCENTERDTL | Rolling | （详情写/读滚动中心） | 同上 | 列表点开详情；可跳码房 |
| PITREQUESTLST | Rolling | Pit 请求列表 SP | 台桌请求 | 常与码房 REQUEST 显示模式联动 |

```text
AGENT_SUMMARY  ≠  FINANCIAL_CENTRE  ≠  ROLLCENTERLST  ≠  Enquiry 转码
但都可能读 mAgent / eChipTran / eCapitalTran / eRollTran / eIOU*
```

---

## 1. Agent 摘要（AGENT_SUMMARY）

### 1.1 链

```text
菜单 AGENT_SUMMARY
  → AgentSummaryViewModel（FunctionCd = AGENT_SUMMARY）
  → 输入/导航 pAgentCodeIn
  → Load_AgentSummary → AgentService.GetAgentSummary
       → spq.GetAgentSummary（主档）
  → 并行/懒加载子块（Credit / IOU 追踪 / 转码额 / 备注…）
  → 可跳：MARKER* / FINANCIAL_CENTRE / 跟进历史等
```

样例（SP 注释）：

```sql
exec spq.GetAgentSummary '','', '','','2700020790',''
exec spq.GetAgentSummary '','aa1', '','','1000010180','', 1000000263
```

### 1.2 主 SP 与子面板

| 块 | WCF / 方法 | SP（主） | 主表/事实 |
|----|------------|----------|-----------|
| 主档 | GetAgentSummary | **spq.GetAgentSummary** | **mAgent** + mAgentExt/Bal/Card/Identity、mCompany、mCage、eCreditTran*、eIOUPenalty… |
| 批额上线 | GetAgentSummaryCredit_UpLvl* | spq.GetAgentSummaryCredit_UpLvl（V2/V3/V4） | eCreditTran 聚合；CREDIT / CREDITCAPITAL / POKER / CASHLOAN / YELLOW / FOREIGN… |
| 借贷追踪 | GetAgentSummary_ALLIOUTrace | spq.GetAgentSummary_AllIOUTrace | **eIOUTran** + **eSpecialIOUTran**（+arch）；类型 \|IOU\|CIOU\|F\|Y\| |
| 转码额 | GetAgentSummary_RollingAmt* | dbo/spq GetAgentSummary_RollingAmt* | eRoll* / 中心相关 |
| 按币金额 | GetAgentSummary_AmountByCurrCode | spq.GetAgentSummary_AmountByCurrCode | 多币汇总 |
| 授权 | GetAgentSummary_AgentAuth | spq.GetAgentSummary_AgentAuth | mAgent type=AUTH 等 |
| 客户 | GetAgentSummary_CustomerByAgentCode | spq.GetAgentSummary_CustomerByAgentCode | 客户挂靠 |
| MD Boss / 跟进 / 合同 / 卡 | 各 Load_* | 各 GetAgent* | 附属 |

### 1.3 UI → 关键参数

| UI / 上下文 | Rt |
|-------------|-----|
| 代理内码 | **pAgentCodeIn**（必填主路径） |
| 代理码/中英文名/厅柜/地区 | pAgentCode, pAgentCName, pAgentEName, pCageCodeIn, pLocation |
| 当前用户 | pUsrId（线组可见性，如 V 线过滤） |
| 批额类型常量 | CREDIT / CREDITCAPITAL / POKER / POKERPROS / CASHLOAN / CREDITAMTFOREIGN / CREDITAMTYELLOW |
| 借贷追踪类型串 | pIncludeTraceType 如 `\|IOU\|\|CIOU\|\|F\|\|Y\|` |

### 1.4 静态要点

1. **主档空** = mAgent 无此 `wAgentCodeIn`，或线组/用户无权（注释：市场部看不到 V 线）。  
2. **主档有、批额全 0** = eCreditTran（+preset）空或类型开关不符，≠ 登录失败。  
3. **主档有、借贷追踪空** = eIOU / Special 空，或 `pIncludeTraceType` 滤掉类型。  
4. **主档有、转码额空** = eRoll* 空（与 Enquiry ROLLINGENQUIRY 同源事实）。  
5. 摘要是 **聚合驾驶舱**，不是单一列表；演示数据要按子块分别灌。

### 1.5 必挂 AS1–AS8

| 码 | 条件 |
|----|------|
| AS1 | mAgent 无 pAgentCodeIn |
| AS2 | 线组 V / pUsrId 过滤导致「不存在」 |
| AS3 | eCreditTran 空 → 批额块 0 |
| AS4 | eIOUTran/eSpecialIOUTran 空 → 借贷追踪空 |
| AS5 | eRoll* 空 → 转码额空 |
| AS6 | AgentService 端点不通 |
| AS7 | 菜单 AGENT_SUMMARY 未授权 |
| AS8 | arch 开关导致历史借贷/码不进追踪 |

---

## 2. 码房 FinancialCentre（FINANCIAL_CENTRE）

### 2.1 链

```text
菜单 FINANCIAL_CENTRE
  或 从 ROLLCENTERDTL / PITREQUESTLST / AGENTPROFILEHOLDCHIPTRANLST / Poker 中心 跳入
  → FinancialCentreViewModel（FunctionCd = FINANCIAL_CENTRE）
  → 选定代理 UcAgent + 币种/地区
  → 按 DisplayType × ServiceType × TranType 加载面板
       CHIPB/CHIPI → spq.GetChipTran / GetAgentChipsByCage
       HOLD/FREEZE/CAPITAL/MTHINTEREST/GROUPM → GetCapitalTran_ByAgent_*
       IOU 未结 → GetIOUOutstandingByAgent*
  → 提交写路径 spa/Set*（本图只标读侧；写侧另册）
```

### 2.2 DisplayType × 业务维

`FinancialDisplayLst` 控制可见 **ServiceType** 与 **TranType**：

| DisplayType（节选） | ServiceType | TranType |
|---------------------|-------------|----------|
| **ALL** | WITHDRAWAL, DEPOSIT, TRANSFER | CHIPB, CHIPI, MTHINTEREST, CAPITAL, FREEZE, HOLD, IOUSTORE, GROUPM |
| CHIP_B / _DEPOSIT / _WITHDRAWAL | 存或提 | CHIPB（存卡） |
| CHIP_I / … | 存或提 | CHIPI（存单） |
| HOLD_* | 存或提 | HOLD |
| CAPITAL_* | 存或提 | CAPITAL |
| MTHINTEREST_* | 存或提 | 月利息 |
| （REQUEST / ROLLING 等） | 由入口 ParamIn 收窄 | 与台桌请求/一条龙联动 |

运行时还有：

| 字段 | 取值 | 含义 |
|------|------|------|
| FinancialServiceType | WITHDRAWAL / DEPOSIT / TRANSFER | 提 / 存 / 转 |
| FinancialActionType | CASH / FREEZE / REPAYMENT / … | 现金/冻/还… |
| FinancialTranType | CHIPB / CHIPI / HOLD / … | 面板类型 |

### 2.3 读侧 SP 地图

| 面板 | SP | 主事实 | 过滤要点 |
|------|-----|--------|----------|
| 存单/存卡列表 | **spq.GetChipTran** | **eChipTran** ∪ arch.vwChipTran | pType **I**=存单 / **B**=存卡；状态/日期/厅柜/币；外线团隐藏逻辑 |
| 代理厅柜码余额 | GetAgentChipsByCage | eChip / 余额视图 | 常滤 wBAmount≠0 或折扣码 |
| 持（Hold） | **spq.GetCapitalTran_ByAgent_Hold** | **eCapitalTran** ∪ arch | wType=**H**, wTranType=**CS**, wStatus=**O**, 空 IOURefNo |
| 月息 | GetCapitalTran_ByAgent_Mth | eCapitalTran | 月息类 |
| 码房资金 | GetCapitalTran_ByAgent_Store | eCapitalTran | Store 维 |
| 冻结 | GetCapitalTran_ByAgent_Freeze | eCapitalTran | Freeze 维 |
| 团贷 GroupM | GetCapitalTran_ByAgent_GroupM | eCapitalTran | GroupM |
| 持额按币 | GetAgentHoldAmount_ByCurrCode | 聚合 | |
| 存单-IOU 映射 | GetChipTranMapping_ByAgent / GetChipIIOURefNo_ByAgent | eChipTranMapping | |
| 未结 IOU | GetIOUOutstandingByAgent* | eIOUTran | 提款/还贷源 |

### 2.4 与其它模块交界

| 入口 bFunctionCd | 行为 |
|------------------|------|
| ROLLCENTERDTL | 从一条龙详情进码房；可带滚动 BatchGuid |
| PITREQUESTLST | 台桌请求 → 码房 REQUEST 显示 |
| POKERCENTREDTL / POKERAGENTROLLLST | 扑克中心变体 |
| AGENTPROFILEHOLDCHIPTRANLST | 代理档案「持码流水」→ 偏 HOLD 提 |

### 2.5 静态要点

1. **码房空** 多数是 **eChipTran / eCapitalTran 空**，不是登录失败。  
2. Hold 面板硬条件：`Type=H + TranType=CS + Status=O + IOURefNo 空` —— 有资金单但类型不对仍空。  
3. GetChipTran 与 Marker 列表一样有 **外线团隐藏** 历史逻辑。  
4. DisplayType 收窄后，ALL 下能见的 MTHINTEREST/CAPITAL/FREEZE 在 DEPOSIT 模式可能被 UI 隐藏。  
5. 写路径依赖班次/厅柜/权限 ActionCode；只灌主数据仍可能无法提交。

### 2.6 必挂 FC1–FC9

| 码 | 条件 |
|----|------|
| FC1 | 未选代理 / pAgentCodeIn 空 |
| FC2 | eChipTran 空 → 存单存卡空 |
| FC3 | eCapitalTran 空或不满足 H/CS/O → Hold 空 |
| FC4 | DisplayType/ServiceType 滤掉当前面板 |
| FC5 | 币种/LocationGrp/厅柜滤光 |
| FC6 | 外线隐藏规则 |
| FC7 | StoreService 端点不通 |
| FC8 | 菜单 FINANCIAL_CENTRE 未授权 |
| FC9 | 从一条龙跳入缺 BatchGuid/请求上下文 |

---

## 3. Rolling 中心列表（ROLLCENTERLST）

### 3.1 链

```text
菜单 ROLLCENTERLST（「一条龙管理」）
  → RollingCenterListViewModel
  → SearchPanel(ROLLCENTERLST) + 分页
  → RollingService.GetRollingCenterLst
       → spq.GetRollingCenterLst
  → 展开行 → GetRollingCenterDetailsLst（BatchGuid XML）
       → eRollingCentreDtl ⋈ eRollTran
  → 开详情 ROLLCENTERDTL
  → 可跳 FINANCIAL_CENTRE / 关联未结 AGENTRELATEDOUTSTANDING
```

注释样例：

```sql
--exec [spq].[GetRollingCenterLst] null,10,'1000000001','20171123','20180417','','',20,1
```

### 3.2 UI → Rt

| UI | GetRollingCenterLstRt |
|----|------------------------|
| 代理 | pAgentCodeIn |
| 地区 | pLocation |
| 公司 | pCompNo |
| 日期 From–To | pStartDate / pEndDate |
| 单号 | pRefNo |
| 状态 | pStatus |
| 仅未用资金源 | pShowOutStanding Y/N |
| 币 | pCurrCode |
| 关联转码号 | pRefTranNo |
| 客户 / 存款人 | pCustomerRID / pDepositor |
| 分页排序 | pPageNum / pPageSize / pSort（mFunctionSort） |

### 3.3 SP 与事实

| SP | 作用 | 主表 |
|----|------|------|
| **spq.GetRollingCenterLst** | 列表分页 | **eRollingCentre** + **eRollingCentreDtl** + eRollTran + mAgent + mCompany |
| **spq.GetRollingCenterDetailsLst** | 按 BatchGuid 展开卡/转码 | eRollingCentreDtl ⋈ **eRollTran**；暂停 R_SUSPEND |
| GetRollingCenterPitLst | 台桌子列表 | Pit 侧 |
| GetRollingCenterSourceHistory* | 资金来源历史 | 中心 + 卡 |

### 3.4 静态要点

1. 列表事实中心是 **eRollingCentre / Dtl**，明细卡靠 **eRollTran**（与 Enquiry 转码同源卡流水）。  
2. **有 eRollTran 无 eRollingCentre\*** → 转码查询或有、一条龙列表仍空。  
3. 日期窗 + 公司/厅柜/状态 + pShowOutStanding 是典型 E3 滤光。  
4. 详情展开依赖 BatchGuid；列表行无 Guid 则无法展开。  
5. 从列表进码房时，缺滚动上下文会出现 FC9。

### 3.5 必挂 RC1–RC7

| 码 | 条件 |
|----|------|
| RC1 | eRollingCentre / Dtl 空 |
| RC2 | eRollTran 空 → 明细卡空 |
| RC3 | 日期/公司/状态/币滤光 |
| RC4 | pShowOutStanding=Y 无未用资金源 |
| RC5 | RollingService 端点不通 |
| RC6 | 菜单 ROLLCENTERLST 未授权 |
| RC7 | 详情 BatchGuid 无效 / 无 Dtl |

---

## 4. 三模块关系（演示数据视角）

```text
                    mAgent (AS1)
                       │
       ┌───────────────┼────────────────┐
       ▼               ▼                ▼
  AGENT_SUMMARY   FINANCIAL_CENTRE   ROLLCENTERLST
   批额 eCredit    eChipTran          eRollingCentre*
   借贷 eIOU*      eCapitalTran       eRollTran
   转码额 eRoll*      │                    │
       │              └────────┬───────────┘
       │                       ▼
       └──────────── 可互相跳转（码房 ↔ 一条龙 ↔ 摘要）
```

| 若要「登录后有画面数据」优先灌 | 对应模块 |
|--------------------------------|----------|
| mAgent + 菜单授权 | 三者菜单可见 |
| eCreditTran | 摘要批额 / Marker 批额 |
| eIOUTran / Special | 摘要借贷追踪 / Marker 列表 |
| eChipTran + eCapitalTran(H/CS/O) | **码房** 有可操作余额 |
| eRollingCentre* + eRollTran | **一条龙列表** + 转码查询 |

---

## 5. 统一判决口诀

| 现象 | 先判 |
|------|------|
| 摘要打不开 / 提示无代理 | AS1 / AS2 / AS7 |
| 摘要有人、数字全 0 | AS3–AS5（分块） |
| 码房代理可选但列表空 | FC2 / FC3 / FC4 |
| 码房 Hold 有资金仍空 | FC3 类型三元组 |
| 一条龙列表空 | RC1 / RC3 |
| 一条龙有行无卡明细 | RC2 / RC7 |
| 转码 Enquiry 有、一条龙无 | 缺 eRollingCentre*（非 eRoll 单独） |
| Marker 有、码房无 | eIOU 有 ≠ eChip/eCapital 有 |

---

## 6. VERIFY（有库时，只读）

```sql
-- 代理主档
SELECT TOP 5 wAgentCodeIn, wAgentCode, wCName, wStatus, wLineGrp
FROM mAgent WHERE wStatus = 'A';

-- 码房读侧
SELECT COUNT(*) AS chip FROM eChipTran;
SELECT COUNT(*) AS capital_hold
FROM eCapitalTran WHERE wType='H' AND wTranType='CS' AND wStatus='O' AND ISNULL(wIOURefNo,'')='';

-- 一条龙
SELECT COUNT(*) AS centre FROM eRollingCentre;
SELECT COUNT(*) AS centre_dtl FROM eRollingCentreDtl;
SELECT COUNT(*) AS roll FROM eRollTran;
```

与已有：`模拟/业务列表与开关诊断.sql`、`Marker借贷-表级字典`、`GetRollEnq-表级字典` 交叉使用。

---

## 7. 源码锚点（只读）

| 模块 | 路径 |
|------|------|
| Agent 摘要 VM | `RollsMary/RollsMary.Agent/ViewModel/AgentSummaryViewModel.cs` |
| 码房 VM | `RollsMary/RollsMary.Store/ViewModel/FinancialCentreViewModel.cs` |
| 显示类型 | `RollsMary/RollsMary.Share/Global/OptionLst/Financial/FinancialDisplayLst.cs` |
| 一条龙列表 VM | `RollsMary/RollsMary.Rolling/ViewModel/RollingCenterListViewModel.cs` |
| FunctionCd | `ViewModelCode.AGENT_SUMMARY` / `FINANCIAL_CENTRE` / `ROLLCENTERLST` |
| SP | `DB-Source Control/RollsmaryDB/Stored Procedures/spq.GetAgentSummary.sql` 等 |

---

## 8. 未展开（可下轮）

- ROLLCENTERDTL / PitRequest 写路径与资金源绑定  
- 码房 spa.Set* 提交门禁（班次、限额、EastBet 新流）  
- AgentSummary_DICJ 与主版差异  
- Poker 中心与 FINANCIAL 的 Display 变体细表  
