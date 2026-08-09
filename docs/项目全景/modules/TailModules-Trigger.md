# TailModules-Trigger — 长尾模块与横切能力深潜（J 包）

> 状态：⭐ 深潜完成（J 包：长尾收口）  
> 范围：BPlay / EMI / Expense / pForeign（RollsMary.Foreign）/ SupportTools（RollexSupportTools）/ ToolsBox / ToolsBox.SMS / Trigger（Database DDL Trigger）/ NLog 横切日志 / SMS 网关 / 报表引擎（RollsMary.Report + ReportInfo）  
> 方法：WCF 接口 → DataInfo → ViewModel → SP/表 → rg 文件枚举 + 接口端点计数 + 配置锚点

---

## 1. 总览与定位

长尾模块指主业务链（Agent/Marker/Rolling/Settlement/Accounting/Poker）之外的 10 个低频但必知的模块与横切能力：

| # | 模块/能力 | 主项目 | WCF 接口 | DataInfo | 规模要点 |
|---|-----------|--------|----------|----------|----------|
| 1 | BPlay | `RollsMary/RollsMary.BPlay` | `IBPlayService` 13 接口 / 30 WebInvoke | `BPlayInfo.cs` 604 行 | 换码分桶（BPlayTran*） |
| 2 | EMI | `RollsMary/RollsMary.EMI` | `IEMIService` 14 端点 | `EMIInfo.cs` 259 行 | 员工资金（UsrCapital/UsrChipTran） |
| 3 | Expense | `RollsMary/RollsMary.Expense` | `IExpenseService` 27 端点 | `ExpenseInfo.cs` 805 行 | 费用卡/代理卡/现金流水 |
| 4 | pForeign | `RollsMary/RollsMary.Foreign` | `IForeignService` 30 端点 | `ForeignInfo.cs` 548 行 | 海外团/外线场馆（ForeignTour/GameSite） |
| 5 | SupportTools | `RollsMary/SupportTools` | 无 WCF（MVC Web） | — | RollexSupportTools 运维后台 |
| 6 | ToolsBox | `RollsMary/ToolsBox` | 无 WCF（WinExe） | — | 客户端工具箱 |
| 7 | Trigger | `Rollex.Db/Database Triggers/CaptureCodeChanges.sql` | — | — | DDL 审计触发器 |
| 8 | NLog | `RollsMary.Wcf/NLog.config` 等 14+ 配置 | — | `LogUtil.cs` / `QueueUtil.cs` | 横切日志（JsonLayout/CsvLayout） |
| 9 | SMS 网关 | `RollsMary.SMS` + `RollsMary.WebAPI.SMS` + `ToolsBox.SMS/SMSEngine` | `ISMSService` 13 端点 | `SMSInfo.cs` 7770 行 | 短信三级模板 + 中心转发 |
| 10 | 报表引擎 | `RollsMary.Report` + `RollsMary.Data/Infos/Report/*` | `IReportService` 12 端点 | `ReportInfo*.cs` 10192 行 | 双入口（Active/Excel）+ 30+ 子报表域 |

> 判定：长尾 ≠ 可忽略——BPlay/Expense/EMI 与 Marker/Store 共享资金表；Foreign 与 Operate 跨库；SMS/NLog/Trigger 影响全链可观测性与变更审计。

---

## 2. BPlay（换码/博弈）

- **职责**：BPlay 换码交易（Get/Set BPlayTran*）、资本流水（CapitalTran_BPlay）、IOU 联动、BPlay 佣金（GetBPlayComm）、代理余额（GetAgentBal）、结算与兑换（SetBPlaySettle/Exchange）、确认单报表（RptBPlayConfirmSheet）。
- **主路径**：
  - `RollsMary/RollsMary.BPlay/`（ViewModelLocator 注册 4 VM：BPlayLst/BPlayDtl/BPlaySetting/BPlaySettleItemSetLst）
  - `RollsMary/RollsMary.Wcf/Interfaces/IBPlayService.cs`（162 行，30 WebInvoke，含重复 URI `/GetAgentBal` 的 SetBPlay 复用）
  - `RollsMary/RollsMary.Wcf/Services/BPlayService.svc.cs`
  - `RollsMary/RollsMary.Data/Infos/BPlay/BPlayInfo.cs`（604 行）
- **数据**：`eBPlayTran` / `eBPlayTranDtl` / `mBPlaySet`（主库）；`spqGetBPlay*` / `spaSetBPlay*` 族。
- **风险**：`GetAgentBal` URI 重载（两个方法共用 `/GetAgentBal`）易致路由歧义；BPlay 与 Store 的 Chip 余额计算口径需对齐。

---

## 3. EMI（员工资金 / 存取）

- **职责**：员工资金（UsrCapital）、筹码流水（UsrChipTran）、存取申请（UsrDepositWithdrawRequest）、余额查询（UsrChipCapitalBal）。
- **主路径**：
  - `RollsMary/RollsMary.EMI/`（ViewModel 7 个：UsrCapitalTranLst/Dtl、UsrChipTranLst/Dtl、UsrChipCapitalBal、DepositWithdrawRequestLst/Dtl）
  - `RollsMary/RollsMary.Wcf/Interfaces/IEMIService.cs`（82 行，14 WebInvoke）
  - `RollsMary/RollsMary.Data/Infos/EMI/EMIInfo.cs`（259 行）
- **关联**：与 Expense 的 AgentCard 现金流、Marker 的 CapitalTran 共用资金校验；`GenAccessToken` 供报表导出复用。

---

## 4. Expense（费用 / 卡务）

- **职责**：费用卡（ExpTranCard）、代理卡（AgentCard）、代理卡信贷/现金流水（AgentCardCreditTran/AgentCardCashTran）、BTM 签证卡、费用流水（ExpTran/ExpTranOther/ExpTranSunPos）、BFTran 积分。
- **主路径**：
  - `RollsMary/RollsMary.Expense/`（70 文件，ViewModel 16 个，含 BTMVisa* 4 个）
  - `RollsMary/RollsMary.Wcf/Interfaces/IExpenseService.cs`（146 行，27 WebInvoke，含 `GetBFTran`）
  - `RollsMary/RollsMary.Data/Infos/Expense/ExpenseInfo.cs`（805 行）
- **数据**：`eExpTranCard` / `eAgentCard` / `eAgentCardCreditTran` / `eAgentCardCashTran` / `eBFTran`（主库）。
- **风险**：AgentCard 与 EMI 的 UsrChipTran 金额口径易混；BTM 鉴权依赖外部 BTM 接口。

---

## 5. pForeign（海外 / Foreign）

- **职责**：海外团（ForeignTour）、海外场馆/场地（ForeignGameSite）、ForeignTran/IOU 海外变体、ForeignGameSiteDtl。
- **主路径**：
  - `RollsMary/RollsMary.Foreign/`（62 文件，ViewModel 12 个：ForeignTourLst/Dtl、ForeignGameSiteLst/Dtl、ForeignTranLst/DtlV2、ForeignIOU、Main）
  - `RollsMary/RollsMary.Wcf/Interfaces/IForeignService.cs`（164 行，30 WebInvoke，含 `GetForeignGameSiteList` 无参重载）
  - `RollsMary/RollsMary.Data/Infos/Foreign/ForeignInfo.cs`（548 行）
- **数据**：`mForeignTour` / `mForeignTourDtl` / `mForeignGameSite` / `mForeignGameSiteDtl` / `eForeignTran`（主库 + SUNERP 跨库部分）。
- **关联**：与 Operate 的海外上下数（pForeignV2 标志）语义关联但表分离。

---

## 6. SupportTools（RollexSupportTools）

- **职责**：运维支撑后台（MVC Web，TargetFramework v4.5），提供内部工具页、数据查询、系统参数维护入口。
- **主路径**：
  - `RollsMary/SupportTools/RollexSupportTools.csproj`（ProjectGuid `{664A6FF1-7610-4B29-B867-E502095E982E}`，MvcBuildViews=false）
  - `RollsMary/SupportTools/Controllers/` / `Views/` / `Models/` / `Helpers/` / `App_Start/`
  - `RollsMary/SupportTools/Web.config` / `Global.asax.cs` / `Startup.cs`
  - `RollsMary/RollsMary.sln` 中归入 `Support` Solution Folder
- **规模**：`rg --files SupportTools` 计 107 文件（含 Content/fonts/Scripts/App_Data mdf）。
- **风险**：独立 MVC 站点，身份与主 WCF 的 `RollsMaryConnectionString` 共用但无 WCF 契约，需单独部署与鉴权。

---

## 7. ToolsBox / ToolsBox.SMS / SMSEngine

- **职责**：客户端工具箱（WinExe，v4.5.1）+ 短信工具箱（ToolsBox.SMS）+ 短信引擎（SMSEngine）。
- **主路径**：
  - `RollsMary/ToolsBox/`（50 文件：App.xaml、MainWindow.xaml、ViewModelLocator、Services、Util）
  - `RollsMary/ToolsBox.SMS/`（含 `SMSEngine/SMSEngine.csproj` `{9996BD51-E255-4ABB-890F-DD089252F63B}`）
  - `RollsMary/RollsMary.sln` 中 `Tools` Folder 下 `ToolsBox` + `ToolsBox.SMS` + `SMSEngine` 三项目
  - `RollsMary/ToolsBox.SMS/SMSEngine/`（短信发送引擎实现）
- **关联**：ToolsBox.SMS 与 `RollsMary.SMS` 共用 `SetTransferSMS` 模型（`Share.Models.SMS.SetSMSModel`）。

---

## 8. Trigger（Database DDL Trigger）

- **唯一触发器**：`CaptureCodeChanges`（ON DATABASE，FOR DDL_FUNCTION_EVENTS, DDL_PROCEDURE_EVENTS, DDL_INDEX_EVENTS, DDL_TABLE_EVENTS, DDL_VIEW_EVENTS, DDL_TRIGGER_EVENTS）。
- **主路径**：
  - `RollsMary/Rollex.Db/Database Triggers/CaptureCodeChanges.sql`（主库）
  - `RollsMary/RollexAcct.Db/Database Triggers/CaptureCodeChanges.sql`（会计库）
  - `RollsMary/RollsMary_Operate.Db/Database Triggers/CaptureCodeChanges.sql`（营运库）
  - 对应 `.sqlproj` Build Include：`Rollex.Db.sqlproj:1675` / `RollexAcct.Db.sqlproj:196` / `RollsMary_Operate.Db.sqlproj:154`
  - 基线镜像：`RollsMary/CRM.Version/Database/Base 1.0/CRM_1_0.sql:76807` + `DISABLE TRIGGER [CaptureCodeChanges] ON DATABASE` 于 `CRM_1_0.sql:76849`
- **行为**：`EVENTDATA()` → `UT.dbo.CodeChanges`（EventType / EventDDL / SchemaName / ObjectName / DatabaseName / HostName / IPAddress / ProgramName / LoginName），`sys.dm_exec_connections` 取 IP。
- **风险**：三库各一份，禁用状态需与基线一致；基线默认 DISABLE，启用后全 DDL 被审计，UT 库需存在。

---

## 9. NLog 横切日志

- **覆盖**：WCF 主服务、Queue、WebAPI 族、SignalR、UpdateClient 共 14+ `NLog.config` / `packages.config`。
- **主路径**：
  - `RollsMary/RollsMary.Wcf/NLog.config`（3 Logger：requestLogger/requestApiLogger/SCMCallOutLogger → JsonLayout → `requestLogs/currentLog.json` + `currentApiLog.json` + `SCMCallOut.json`，AsyncWrapper queueLimit 30）
  - `RollsMary/RollsMary.Queue/NLog.config`（4 Logger：trace/debug/info/warn → CsvLayout → `${appName}logs/${shortdate}_*.log`，appName=RollsMaryQueue）
  - `RollsMary/RollsMary.WebAPI.SMS/NLog.config` / `RollsMary.WebAPI.BNU/NLog.config` / `RollsMary.WebAPI.CRM/NLog.config` / `RollsMary.WebAPI.SUN/NLog.config` / `CRM.Wcf/NLog.config` / `RollsMary.SignalR/NLog.config` / `Tools.UpdateRollsClient/NLog.config` 等
  - 配套：`RollsMary.Wcf/packages.config` + `RollsMary.Queue/packages.config`（NLog 4.5.8）/ `RollsMary.SignalR/packages.config`（4.6.8）/ `RollsMary.Share.WebAPI/packages.config`（4.5.11）
  - 代码侧：`RollsMary/RollsMary.Queue/Helper/LogUtil.cs` / `QueueUtil.cs` / `ApiProcess.cs` / `RollsMary.Wcf/Web.config` 日志行为
- **风险**：AsyncWrapper overflowAction Discard + queueLimit 30 在高并发下丢日志；WCF 的 JsonLayout 与 Queue 的 CsvLayout 需分别解析。

---

## 10. SMS 网关

- **职责**：三级短信模板（Lvl1/2/3）、存储过程直查（GetDataWithStoredProcedure / GetLastRowDataWithName）、转账短信（SetTransferSMS / SetTransferCentreSMS / SetTransferSMSCRM）、一次性密码（SetOneTimePassword）、补发（SetSMSRecovery）、SUN ERP 短信结果回传（SendBaseSunERPSMSResult）、月息缺失短信（GetMonthlyInterest_MissingSMS）。
- **主路径**：
  - WCF：`RollsMary/RollsMary.Wcf/Interfaces/ISMSService.cs`（76 行，13 WebInvoke）+ `SMSService.svc.cs` + `ISMSOperateDbService.cs`（营运短信）
  - Data：`RollsMary/RollsMary.Data/Infos/SMS/SMSInfo.cs`（7770 行，最大单文件之一）+ `SMSOperateDb/SMSOperateDbInfo.cs`
  - 客户端：`RollsMary/RollsMary.SMS/`（13 文件，ViewModelLocator 单 VM，SMSProcess 含 SetTransferSMS + SetSMSRecovery 闭环）
  - WebAPI：`RollsMary/RollsMary.WebAPI.SMS/`（NLog.config + DBConfigForAPISMS.config + Controllers/DataContext/Info）
  - 工具箱：`RollsMary/ToolsBox.SMS/` + `ToolsBox.SMS/SMSEngine/SMSEngine.csproj`
  - 队列：`RollsMary/RollsMary.Queue/Process/API_InternalSms_Process.cs` 等 SMS 相关 Process
- **数据**：`mSMSTemplate`（Lvl1/2/3）/ `eSMSQueue` / `eSMSRecovery` / `eOneTimePassword`（主库）；SUN ERP 侧 SMSResult 表。
- **风险**：7770 行单体 Info 维护性差；SetTransferSMS 与 SetTransferCentreSMS 仅一字之差易误调；SMSOperateDb 与主库 SMS 双库需区分。

---

## 11. 报表引擎

- **职责**：报表统一入口（GenAccessToken/ExcelExport/ActiveRpt）+ 30+ 子报表域（Accounting/Agent/BPlay/Counter/CreditControl/EMI/Expense/Freeze/GroupMarker/IOU/IOUPenalty/KPI/Marketing/MemberShip/MonthEnd/Operate/Poker 等）。
- **主路径**：
  - WCF：`RollsMary/RollsMary.Wcf/Interfaces/IReportService.cs`（72 行，12 WebInvoke，含 OPDB_GetReportOperateCompOptLst_REPORT 跨营运库）
  - Data：`RollsMary/RollsMary.Data/Infos/Report/`（10,192 行，6 文件：ReportInfo.cs 3122 + ExcelEntrance 1859 + ActiveReportEntrance 319 + Part1 1493 + Part2 2852 + Function 485 + Part3 62）
  - Data 子域：`Report/AccountingReport` / `AgentReport` / `BPlayReport` / `BFReport` / `BlackListReport` / `CounterReport` / `CreditControlReport` / `EMI` / `ExpenseReport` / `FreezeReport` / `IOUReport` / `PokerReport` / `OperateReport` / `KPIReport` 等 20+ 文件夹
  - 客户端：`RollsMary/RollsMary.Report/`（210 文件，ViewModel 含 Foreign/Operate/BPlay/CRMReportSummary/ReportSummary/ReportOperation，Skins/MainSkin.xaml）
  - 跨库：`ReportInfo.cs` 内 5 连接串（RollsMaryConnectionString / RollsMaryRptConnectionString / SUNERPConnectionString / SUNERPRptConnectionString / SUNERP_WarehouseConnectionString）+ ReportDataContext / ReportOperateDbContext
- **双入口**：`ActiveRpt`（ActiveReport 报表） vs `ExcelExport`（Excel 导出）共用 `GetExcelExportRt`；`GenAccessToken` 为导出鉴权前置。
- **风险**：10192 行 partial class 跨 6 文件，子报表域 20+ 需按 FunctionCd 拆片；5 连接串需与 DBConfigForAll* 一致，否则报表空。

---

## 12. 路径证据（≥8 处，绝对路径）

| # | 路径 | 说明 |
|---|------|------|
| 1 | `RollsMary/RollsMary.BPlay/RollsMary.BPlay.csproj` | BPlay 主项目（sln:128） |
| 2 | `RollsMary/RollsMary.Wcf/Interfaces/IBPlayService.cs` | BPlay 30 端点 |
| 3 | `RollsMary/RollsMary.Data/Infos/BPlay/BPlayInfo.cs` | BPlay 数据层 604 行 |
| 4 | `RollsMary/RollsMary.Wcf/Interfaces/IEMIService.cs` | EMI 14 端点 |
| 5 | `RollsMary/RollsMary.Wcf/Interfaces/IExpenseService.cs` | Expense 27 端点 |
| 6 | `RollsMary/RollsMary.Wcf/Interfaces/IForeignService.cs` | Foreign 30 端点 |
| 7 | `RollsMary/SupportTools/RollexSupportTools.csproj` | SupportTools MVC |
| 8 | `RollsMary/ToolsBox/ToolsBox.csproj` | ToolsBox WinExe |
| 9 | `RollsMary/ToolsBox.SMS/SMSEngine/SMSEngine.csproj` | SMSEngine |
| 10 | `RollsMary/Rollex.Db/Database Triggers/CaptureCodeChanges.sql` | DDL 审计触发器 |
| 11 | `RollsMary/RollsMary.Wcf/NLog.config` | WCF NLog（JsonLayout） |
| 12 | `RollsMary/RollsMary.Queue/NLog.config` | Queue NLog（CsvLayout） |
| 13 | `RollsMary/RollsMary.Wcf/Interfaces/ISMSService.cs` | SMS 13 端点 |
| 14 | `RollsMary/RollsMary.Data/Infos/SMS/SMSInfo.cs` | SMS 7770 行 |
| 15 | `RollsMary/RollsMary.Report/RollsMary.Report.csproj` | 报表客户端 210 文件 |
| 16 | `RollsMary/RollsMary.Data/Infos/Report/ReportInfo.cs` | 报表引擎 10192 行（6 文件） |

---

## 13. rg 枚举证据（可复现）

> 执行根：`/root/rollsmary-wpf`，工具：`rg`（ripgrep），`--files` 枚举 + `-n` / `-c` 计数

```bash
# 文件规模枚举
rg --files RollsMary/RollsMary.BPlay | wc -l          # 38
rg --files RollsMary/RollsMary.EMI | wc -l             # 38
rg --files RollsMary/RollsMary.Expense | wc -l         # 70
rg --files RollsMary/RollsMary.Foreign | wc -l         # 62
rg --files RollsMary/SupportTools | wc -l              # 107
rg --files RollsMary/ToolsBox | wc -l                  # 50
rg --files RollsMary/RollsMary.SMS | wc -l             # 13
rg --files RollsMary/RollsMary.Report | wc -l          # 210
rg --files RollsMary/RollsMary.Report --glob "*.cs" | wc -l  # 187
rg --files RollsMary/RollsMary.Data/Infos/Report --glob "*.cs" | wc -l  # 需结合 wc -l ReportInfo*.cs 计 10192

# Trigger 审计
rg -n "CaptureCodeChanges" RollsMary
# → Rollex.Db/Database Triggers/CaptureCodeChanges.sql:3:CREATE TRIGGER [CaptureCodeChanges] ON DATABASE
# → RollexAcct.Db/Database Triggers/CaptureCodeChanges.sql:2:CREATE TRIGGER [CaptureCodeChanges] ON DATABASE
# → RollsMary_Operate.Db/Database Triggers/CaptureCodeChanges.sql:2:CREATE TRIGGER [CaptureCodeChanges] ON DATABASE
# → Rollex.Db.sqlproj:1675:    <Build Include="Database Triggers\CaptureCodeChanges.sql" />
# → RollexAcct.Db.sqlproj:196:    <Build Include="Database Triggers\CaptureCodeChanges.sql" />

# NLog 横切
rg -n "NLog" RollsMary --glob "*.config"
# → RollsMary.Wcf/NLog.config:2:<nlog ...
# → RollsMary.Queue/NLog.config:2:<nlog ...
# → RollsMary.WebAPI.SMS/NLog.config:2:<nlog ...
# → RollsMary.WebAPI.BNU/NLog.config:2:<nlog ...  （共 14+ 命中，含 packages.config 4.5.8/4.6.8）

# WCF 端点计数（WebInvoke）
rg -c "WebInvoke" RollsMary/RollsMary.Wcf/Interfaces/IBPlayService.cs    # 30
rg -c "WebInvoke" RollsMary/RollsMary.Wcf/Interfaces/IEMIService.cs      # 14
rg -c "WebInvoke" RollsMary/RollsMary.Wcf/Interfaces/IExpenseService.cs  # 27
rg -c "WebInvoke" RollsMary/RollsMary.Wcf/Interfaces/IForeignService.cs  # 30
rg -c "WebInvoke" RollsMary/RollsMary.Wcf/Interfaces/IReportService.cs   # 12
rg -c "WebInvoke" RollsMary/RollsMary.Wcf/Interfaces/ISMSService.cs      # 13

# ToolsBox / SMSEngine 在 sln 中的注册
rg -n "ToolsBox" RollsMary/RollsMary.sln
# → 150:Project(...) = "ToolsBox", "ToolsBox\ToolsBox.csproj", "{7CCD893C-...}"
# → 155:Project(...) = "ToolsBox.SMS", "ToolsBox.SMS\ToolsBox.SMS.csproj", "{FB9B00E1-...}"
# → 157:Project(...) = "SMSEngine", "ToolsBox.SMS\SMSEngine\SMSEngine.csproj", "{9996BD51-...}"

# 报表引擎规模
wc -l RollsMary/RollsMary.Data/Infos/Report/ReportInfo*.cs
# → ReportInfo.cs 3122 / ExcelEntrance 1859 / ActiveReportEntrance 319 / Part1 1493 / Part2 2852 / Function 485 / Part3 62 = 10192
rg -n "class ReportInfo" RollsMary/RollsMary.Data/Infos/Report
# → ReportInfo.cs:18:    public partial class ReportInfo {
# → ReportInfo.Part1.cs:16:    public partial class ReportInfo {
# → ReportInfo.Part2.cs:12:    public partial class ReportInfo {
```

---

## 14. 关联与盲区

- **BPlay ↔ Store/Capital**：BPlayTran 的资金校验与 `eChip` / `eCapitalTran` 共用冻结逻辑（RecalCapitalTranFreezeDtl）。
- **EMI/Expense ↔ Marker**：员工资金与借贷的 CapitalTran 区分仅 pType，跨模块查询需显式过滤。
- **Foreign ↔ Operate**：Foreign 的团/场馆与 Operate 的上下数无 FK，仅业务语义关联。
- **SMS ↔ Queue**：SMS 入队走 `eQueProcs`（Type=短信相关），消费由 `RollsMary.Queue/Process/API_InternalSms_Process.cs` 承接。
- **Report ↔ 全模块**：报表引擎是唯一跨 5 连接串的横切模块，任何子域表变更均需回归报表。
- **盲区**：
  - [ ] BPlay 的 `GetAgentBal` 重复 URI 在 WCF 运行时是否以方法名二次分发待抓包验证
  - [ ] SupportTools 的鉴权与主站 SSO 是否打通待查 `Startup.cs` + `Web.config`
  - [ ] ToolsBox 的 50 文件中 `Services/` 具体能力待展开
  - [ ] SMS 的 7770 行 Info 中 `SetTransferSMSCentre` 与 `SetTransferSMS` 的 SP 分支差异待逐行对照

---

## 15. 变更建议（收口）

1. 为 `CaptureCodeChanges` 在三库的启用状态建立 `docs/项目全景/08-跨切面能力.md` 统一登记，避免基线 DISABLE 与现网 ENABLE 不一致。
2. 将 BPlay 的重复 `/GetAgentBal` 改为 `/SetBPlay` 独立 URI，消除路由歧义。
3. NLog 的 AsyncWrapper `queueLimit 30 + Discard` 建议压测后调优或改为 `Block`，避免高负载丢日志。
4. 报表引擎的 10192 行 partial class 建议按子域拆分为独立 Info（已部分拆但入口仍集中）。
