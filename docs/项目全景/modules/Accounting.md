# Accounting — 会计与月结深潜

> 状态：⭐⭐ 深潜完成  
> 主线：WPF 客户端 → WCF 46 端点 → AccountingInfo（806 行）→ RollexAcct.Db（107 .sql）  
> 关键发现：**两条竖井严格分离**——总账凭证（GlVou/BalUpdate/会计库）与业务月结（SetMthEndInfo/主库），不可混判

---

## 1. 模块概览

| 维度 | 详情 |
|------|------|
| **职责** | 总账凭证管理（GlVou CUD + 科目表 + 资产负债表/损益表）+ 业务月结佣金生成（SetMthEndInfo）+ 公司费用/收入/杂项/薪资/分红/奖金/汇率等企业财务设定 |
| **主项目** | `RollsMary/RollsMary.Accounting/`（138 文件：52 .cs + 53 .xaml/.cs View + 33 ViewModel） |
| **数据项目** | `RollsMary/RollsMary.Data/Infos/Accounting/AccountingInfo.cs`（806 行，~40 方法） |
| **会计专用库** | `RollexAcct.Db`（独立 .sqlproj，107 .sql：14 spa CUD + 41 spq 读 + 27 表 + 其他） |
| **月结主库** | `Rollex.Db`（主库，SetMthEndInfo ~11,635 行 + 月结报表 SP 50+） |
| **WCF 接口** | `IAccountingService` — **46 端点**（46 个唯一 URI） |
| **客户端代理** | `AccountingRepository.cs` + `IAccountingRepository.cs`（60 方法，sync/async 双套） |
| **ViewModel** | **30 ViewModel** 注册（ViewModelLocator 含 Lst/Dtl 配对 + Popup） |
| **数据库连接** | 双连接串：`RollsMaryConnectionString`（主库）+ `RollexAcctConnectionString`（会计库） |

---

## 2. 两条竖井：总账 vs 业务月结（关键区分）

```
竖井 A：总账凭证（Accounting 模块）             竖井 B：业务月结（Settlement 模块）
─────────────────────────────────          ────────────────────────────────────
入口：RollsMary.Accounting 客户端            入口：RollsMary.Settlement 客户端
WCF：IAccountingService (46 端点)           WCF：ISettlementService (146 端点)
数据层：AccountingInfo → AccountingDataCtx   数据层：SettlementInfo → SettlementDataCtx
数据库：RollexAcct.Db（会计专用库）            数据库：RollsMary 主库
核心 SP：GlVouCUD / BalUpdate              核心 SP：SetMthEndInfo (~11,635行)
核心表：GlVou / GlVouDtl / GlBalance        核心表：eSettleItemSet / eSettleTran / eRollTran
产出：会计凭证 + 科目余额                      产出：佣金月结数据（出粮）
```

**判决口诀**：先问"凭证还是出粮"→ 凭证看 `RollexAcct.Db` 的 GlVou/GlCoa/BalUpdate → 出粮看主库的 eSettle\* + SetMthEndInfo/Queue

---

## 3. WCF 接口：46 端点全量枚举

**接口文件**：`RollsMary/RollsMary.Wcf/Interfaces/IAccountingService.cs`（241 行）  
**实现类**：`RollsMary/RollsMary.Wcf/Services/AccountingService.svc.cs`  
**端点地址**：`http://localhost/RollsMary.Wcf/Services/AccountingService.svc`

### 3.1 凭证核心（GlVou）— 8 端点

| # | 方法 | URI | 说明 |
|---|------|-----|------|
| 1 | `GetVouList` | `/GetVouList` | 凭证列表查询 |
| 2 | `GetVouDtl` | `/GetVouDtl` | 凭证头+分录明细 |
| 3 | `GetVouDtlList` | `/GetVouDtlList` | 凭证明细多行列表 |
| 4 | `GetVouDtlEventCode` | `/GetVouDtlEventCode` | 分录事件码列表 |
| 5 | `GetVouPrefixList` | `/GetVouPrefixList` | 凭证前缀列表 |
| 6 | `GetGlVou_ByRowID` | `/GetGlVou_ByRowID` | 按 RowID 取凭证头 |
| 7 | `GetGlVouDtl_ByVouID` | `/GetGlVouDtl_ByVouID` | 按 VouID 取分录明细 |
| 8 | `GlVouCUD` | `/GlVouCUD` | **核心写**：凭证 CRUD（含联动 BalUpdate） |
| 9 | `SetVoucherReviewStatus` | `/SetVoucherReviewStatus` | 凭证复核状态设置 |

### 3.2 凭证影像 — 2 端点

| # | 方法 | URI |
|---|------|-----|
| 10 | `GetGlVouImageList` | `/GetGlVouImageList` |
| 11 | `SetGlVouImage` | `/SetGlVouImage` |

### 3.3 科目表（ChartOfAcc / GlCoa）— 3 端点

| # | 方法 | URI |
|---|------|-----|
| 12 | `GetGlCoaLst` | `/GetGlCoaLst` |
| 13 | `SetGlCoa` | `/SetGlCoa` |
| 14 | `GetCOAOptions` | `/GetCOAOptions` |

### 3.4 部门（GlDept）— 3 端点

| # | 方法 | URI |
|---|------|-----|
| 15 | `GetGlDeptList` | `/GetGlDeptList` |
| 16 | `GetGlDept_ByRowID` | `/GetGlDept_ByRowID` |
| 17 | `SetGlDept` | `/SetGlDept` |

### 3.5 汇率（FxRate）— 4 端点

| # | 方法 | URI |
|---|------|-----|
| 18 | `GetFxMasterLst` | `/GetFxMasterLst` |
| 19 | `GetNormalFxMaster` | `/GetNormalFxMaster` |
| 20 | `GetFxRateList` | `/GetFxRateList` |
| 21 | `GetFxRate_ByRowID` | `/GetFxRate_ByRowID` |
| 22 | `SetFxRate` | `/SetFxRate` |

### 3.6 费用分摊（CompExpShare）— 4 端点

| # | 方法 | URI |
|---|------|-----|
| 23 | `GetCompExpGrp` | `/GetCompExpGrp` |
| 24 | `GetCompExpShareList` | `/GetCompExpShareList` |
| 25 | `GetCompExpShare_ByRowID` | `/GetCompExpShare_ByRowID` |
| 26 | `SetCompExpShare` | `/SetCompExpShare` |

### 3.7 杂项收支（AccountingMisc）— 5 端点

| # | 方法 | URI |
|---|------|-----|
| 27 | `GetAccountingMiscItem` | `/GetAccountingMiscItem` |
| 28 | `GetAccountingMiscLst` | `/GetAccountingMiscLst` |
| 29 | `GetAccountingMiscLstByGrp` | `/GetAccountingMiscLstByGrp` |
| 30 | `GetAccountingMisc` | `/GetAccountingMisc` |
| 31 | `SetAccountingMisc` | `/SetAccountingMisc` |

### 3.8 收入（AccountingIncome）— 5 端点

| # | 方法 | URI |
|---|------|-----|
| 32 | `GetAccountingIncomeItem` | `/GetAccountingIncomeItem` |
| 33 | `GetAccountingIncomeLst` | `/GetAccountingIncomeLst` |
| 34 | `GetAccountingIncomeLstByGrp` | `/GetAccountingIncomeLstByGrp` |
| 35 | `GetAccountingIncome` | `/GetAccountingIncome` |
| 36 | `SetAccountingIncome` | `/SetAccountingIncome` |

### 3.9 会计条件（AccountingCondition）— 3 端点

| # | 方法 | URI |
|---|------|-----|
| 37 | `GetAccountingConditionLst` | `/GetAccountingConditionLst` |
| 38 | `GetAccountingCondition` | `/GetAccountingCondition` |
| 39 | `SetAccountingCondition` | `/SetAccountingCondition` |

### 3.10 其他 — 7 端点

| # | 方法 | URI | 说明 |
|---|------|-----|------|
| 40 | `GetUniqueID` | `/GetUniqueID` | 唯一 ID 生成 |
| 41 | `GetLatestCurrent` | `/GetLatestCurrent` | 最新当期汇率/期间 |
| 42 | `GetSysPeriodList` | `/GetSysPeriodList` | 系统会计期间列表 |
| 43 | `GetRoleProgDtlList` | `/GetRoleProgDtlList` | 角色权限明细（报表用） |
| 44 | `GenAccessToken` | `/GenAccessToken` | 报表导出 Token 生成 |
| 45 | `ExcelExport` | `/ExcelExport` | Excel 导出 |
| 46 | `GetAccountingAgentShare` | `/GetAccountingAgentShare` | 代理分成查询 |

---

## 4. 客户端架构

### 4.1 Solution 结构

```
RollsMary.Accounting/                  # WPF 客户端项目（独立 .exe）
├── App.config                         # WCF 端点：localhost/.../AccountingService.svc
├── ViewModel/ViewModelLocator.cs      # 30 VM 注册 + 工厂方法
├── ViewModel/*ViewModel.cs            # 30 个 ViewModel（最大 VouDtlVM 88KB）
├── View/*View.xaml + .xaml.cs         # 26 个 View
├── Service/IAccountingRepository.cs   # 客户端接口（60 方法）
├── Service/AccountingRepository.cs    # WCF 客户端代理封装（25,877 行 Reference.cs）
├── Model/                             # 数据模型（VouValues/Income/Exp/Misc/GrpValues/Level 等）
├── Helper/                            # MaryToReactFunction / MenuHandler / SerializeStatic
└── Service References/AccountingService/  # 自动生成的 WCF 代理（439KB Reference.cs）
```

### 4.2 ViewModel 全量（30 个注册）

| VM 类 | 关联 View | 功能域 |
|-------|----------|--------|
| `ChartOfAccViewModel` | ChartOfAccView | 科目表列表 |
| `ChartOfAccDtlViewModel` | ChartOfAccDtlView | 科目表明细 |
| `VouLstViewModel` | VouLstView | 凭证列表 |
| `VouDtlViewModel` | VouDtlView | 凭证录入（**最大 VM：88KB**） |
| `VouDtlLstEnquiryViewModel` | VouDtlLstEnquiryView | 凭证明细查询 |
| `ActionVouDtlViewModel` | Popup/ActionVouDtlView | 凭证分录弹窗 |
| `ActionVouImageViewModel` | Popup/ActionVouImageView | 凭证影像弹窗 |
| `BalanceSheetViewModel` | BalanceSheetView | 资产负债表 |
| `ProfitAndLossViewModel` | ProfitAndLossView | 损益表 |
| `ProfitAndLossStandardViewModel` | ProfitAndLossStandardView | 标准损益表 |
| `DepartmentLstViewModel` | DepartmentLstView | 部门列表 |
| `DepartmentDtlViewModel` | DepartmentDtlView | 部门明细 |
| `FxRateLstViewModel` | FxRateLstView | 汇率列表 |
| `FxRateDtlViewModel` | FxRateDtlView | 汇率明细 |
| `CompExpShareLstViewModel` | CompExpShareLstView | 费用分摊列表 |
| `CompExpShareDtlViewModel` | CompExpShareDtlView | 费用分摊明细 |
| `IncomeLstViewModel` | IncomeLstView | 收入列表 |
| `IncomeDtlViewModel` | IncomeDtlView | 收入明细（**55KB VM**） |
| `IncomeDividendLstViewModel` | IncomeDividendLstView | 分红收入列表 |
| `IncomeDividendDtlViewModel` | IncomeDividendDtlView | 分红收入明细 |
| `ExpLstViewModel` | ExpLstView | 支出列表 |
| `ExpDtlViewModel` | ExpDtlView | 支出明细（**35KB VM**） |
| `MiscLstViewModel` | MiscLstView | 杂项列表 |
| `MiscDtlViewModel` | MiscDtlView | 杂项明细（**32KB VM**） |
| `CompSalaryLstViewModel` | CompSalaryLstView | 公司薪资列表 |
| `CompSalaryDtlViewModel` | CompSalaryDtlView | 公司薪资明细（**53KB VM**） |
| `SupportCompLstViewModel` | SupportCompLstView | 支援公司列表 |
| `SupportCompDtlViewModel` | SupportCompDtlView | 支援公司明细 |
| `BonusRateSetLstViewModel` | BonusRateSetLstView | 奖金比率列表 |
| `BonusRateSetDtlViewModel` | BonusRateSetDtlView | 奖金比率明细（**33KB VM**） |
| `BonusAchievementRateSetLstViewModel` | BonusAchievementRateSetLstView | 奖金达成率列表 |
| `BonusAchievementRateSetDtlViewModel` | BonusAchievementRateSetDtlView | 奖金达成率明细（**24KB VM**） |
| `SUNERPCefAgentDividendViewModel` | SUNERPCefAgentDividendView | 永利 ERP 代理分红（CEF 浏览器嵌入） |

---

## 5. 会计专用库：RollexAcct.Db

**路径**：`RollsMary/RollexAcct.Db/`（独立 .sqlproj）  
**统计**：107 .sql 文件，分 7 类目录

### 5.1 表（dbo/Tables）— 27 张核心表

| 表 | 用途 |
|----|------|
| `GlVou` | 凭证头（wVouId, wVouPrefix, wVouYearMth, wVouNo, wVouDate, wRemark, wLocationGrp） |
| `GlVouDtl` | 凭证明细/分录（wVouId, wVouDtlId, wCompNo, wDeptCode, wAcctCode, wShare, wRefNo, wBalType, wVouAmt, wCurrCode, wCurrRate, wVouAmtMain, wEventCode, wIsAutoGen） |
| `GlVouImage` | 凭证影像附件（wVouId, wVouDtlId, wImageId, wData） |
| `GlCoa` | 科目表（wAcctCode, wAcctGrp, wNormBal, ...） |
| `GlBalance` | 科目余额表（BS/P&L 余额按月滚存） |
| `GlBalTran` | 余额变动事务日志 |
| `GlDept` | 会计部门 |
| `GlMth` / `GlSys` / `GlPost` | 月/系统/过账周期控制 |
| `GlHistd` / `GlHistm` | 历史日/月数据 |
| `FxMaster` / `FxRate` | 外币主档 / 汇率 |
| `CompExpGrp` / `CompExpShare` | 公司费用组 / 费用分摊 |
| `SysPeriod` / `SysSeqNo` | 会计期间 / 序列号 |
| `VouPrefix` / `eUniqueID` | 凭证前缀 / 唯一 ID |
| `SysAccount` | 系统会计科目设定 |

### 5.2 写 SP（spa/Stored Procedures）— 14 个

| SP | 行数 | 用途 |
|----|------|------|
| **`GlVouCUD`** | 576 | 凭证 CRUD：VouHdr + VouDtl + VouImage 三游标；联动 BalUpdate |
| **`BalUpdate`** | 153 | 余额更新核心：BS/P&L 分支 + 符号规则 + BalCreateProcess/BalUpdateProcess |
| `BalUpdateProcess` | 120 | 余额滚存执行（逐月更新 wCurAmt/wPerAmt） |
| `BalCreateProcess` | — | 自动创建缺失 GlBalance 行（自起始年至当前年 12 月） |
| `GlCoaCUD` | — | 科目表 CRUD |
| `SetGlDept` | — | 部门设定 |
| `SetFxRate` | — | 汇率设定 |
| `SetCompExpShare` | — | 费用分摊设定 |
| `SetVoucherReviewStatus` | — | 凭证复核 |
| `SetGlVouImage` | — | 凭证影像设定 |
| `GetUniqueID` | — | 唯一 ID 生成 |
| `ReCalCoa` | — | 科目重算（内部调用 BalUpdate） |
| `GetSeqNo` | — | 序列号获取（凭证号自动编） |
| `WriteErrorLog` | — | 错误日志写入 |

### 5.3 读 SP（spq/Stored Procedures）— 41 个

Get\* 系列：`GetVouList`, `GetVouDtl`, `GetVouDtlList`, `GetVouDtlEventCode`, `GetGlVou_ByRowID`, `GetGlVouDtl_ByVouID`, `GetGlCoaLst`, `GetCOAOptions`, `GetGlDeptList`, `GetGlDept_ByRowID`, `GetFxRateList`, `GetFxRate_ByRowID`, `GetFxMasterLst`, `GetNormalFxMaster`, `GetCompExpShareList`, `GetCompExpShare_ByRowID`, `GetCompExpGrp`, `GetLatestCurrent`, `GetSysPeriodList`, `GetRoleProgDtlList`, `GetVouPrefixList`, `GetGlVouImageList`, `GetBalanceSheetReport`, `GetProfitAndLossReport`, `GetVwCompExpShare`, `GetYearMthVouDtlReport`, `GetReportAccountingOptLst_REPORT`

GetRpt\* 报表系列（8 个）：`GetRptVouList`, `GetRptVouDtl`, `GetRptVouDtlEventCode`, `GetRptLatestCurrent`, `GetRptBalanceSheet`, `GetRptProfitAndLoss`, `GetRptCompExpShare`, `GetRptCompExpShareGrpList`, `GetRptCOAOptions`, `GetRptGlDept`, `GetRptRoleProgDtlList`, `GetRptYearMthVouDtlReport`

### 5.4 视图（dbo/Views）— 2 个

| 视图 | 用途 |
|------|------|
| `vwVouBal` | 凭证余额视图 |
| `vwVouDtl` | 凭证明细视图 |

### 5.5 函数（fns/Functions）— 辅助函数

会计库专用标量函数（如 `fns.CurYear()`, `fns.CurMonth()`, `fns.MainCurrency()`, `fns.CompDept()`, `fns.coaCurYearProfit()`, `fns.coaRetainProfit()` 等），供 BalUpdate 等 SP 调用。

`路径`：`RollsMary/RollexAcct.Db/fns/Functions/`

---

## 6. 凭证核心链路：GlVouCUD → BalUpdate

### 6.1 GlVouCUD 全流程（SP 576 行）

```
客户端 VouDtlViewModel.Save()
  → IAccountingRepository.GlVouCUD(GlVouCUDRt)
    → WCF AccountingService.GlVouCUD()
      → AccountingInfo.GlVouCUD()
        → AccountingDataContext.GlVouCUD(@pVou XML, @pVouDtl XML, @pVouImage XML)
          → spa.GlVouCUD (RollexAcct.Db)
```

**SP 内部三步游标**（单事务 `BEGIN TRANSACTION`）：

```
Step 1: VouHdr 游标（OPENXML → 单行 FETCH）
  RecordState=0 (INSERT): GetSeqNo 获取 VouId + VouNo → INSERT GlVou
  RecordState=1 (UPDATE): 检查 wVouYearMth 变化 → UPDATE GlVou
  RecordState=2 (DELETE): DELETE GlVou（CASCADE 分录由 Step 2 处理）

Step 2: VouDtl 游标（OPENXML → WHILE @@fetch_status）
  RECORDSTATE=0 (INSERT):
    INSERT GlVouDtl
    → EXEC spa.BalUpdate 'add', ..., @pRtnCode, @pErrMessage  // 联动余额
  RECORDSTATE=1 (UPDATE):
    先读旧值 → EXEC spa.BalUpdate 'delete', ...  // 撤销旧余额
    → EXEC spa.BalUpdate 'add', ...               // 写入新余额
    → UPDATE GlVouDtl
  RECORDSTATE=2 (DELETE):
    读旧值 → EXEC spa.BalUpdate 'delete', ...  // 撤销余额
    → DELETE GlVouDtl

Step 3: VouImage 游标（INSERT/UPDATE/DELETE GlVouImage）
  COMMIT TRAN
```

`路径`：`RollsMary/RollexAcct.Db/spa/Stored Procedures/GlVouCUD.sql` 行 207–538

### 6.2 BalUpdate 符号与 BS/P&L 分支（SP 153 行）

```
参数：@pAction ('add'/'delete'), @pVouYearMth, @pCompNo, @pDeptCode,
      @pAcctCode, @pVouId, @pBalType (D/C), @pVouAmt, @pCurrCode,
      @pCurrRate, @pVouAmtMain, @pUpdBy, @pLocationGrp

符号计算 @vVouUpdSign：
  add + BalType=NormBal → +金额
  add + BalType≠NormBal → −金额（反向科目）
  delete → 乘以 −1（全部翻号）

BS 分支（AcctGrp ≤ 4）：
  BalCreateProcess 确保余额行存在
  → BalUpdateProcess: 当月更新 wCurAmt，并向前滚动到当前月 wPerAmt

P&L 分支（AcctGrp > 4）：
  额外步骤：
  1. 确保本年利润科目（fns.coaCurYearProfit）余额行存在
  2. 确保留存收益科目（fns.coaRetainProfit）余额行存在
  3. 更新 P&L 科目余额
  4. 费用科目（BalType='D'）反向符号更新本年利润
  5. 往年凭证：从次年起滚动留存收益至当前月
```

`路径`：`RollsMary/RollexAcct.Db/spa/Stored Procedures/BalUpdate.sql` 行 46–107

### 6.3 凭证复核

**复核规则**（从模拟文档提取）：
- `wIsReviewed='Y'` 标记已复核
- **不可自复核**——同一个用户做了凭证不能同一用户复核
- `SetVoucherReviewStatus` 独立端点，不经过 GlVouCUD

`路径`：`RollsMary/RollexAcct.Db/spa/Stored Procedures/SetVoucherReviewStatus.sql`

---

## 7. 业务月结链路：SetMthEndInfo

### 7.1 核心 SP — ~11,635 行

**路径**：`RollsMary/Rollex.Db/spa/Stored Procedures/SetMthEndInfo.sql`  
**作者**：多人维护（LMF/Marco/Mark/Nick 均在 test 目录留有个人版本）  
**职责**：从转码数据（eRollTran）聚合生成代理佣金月结（eSettleTran/SettleItemSet 族）

### 7.2 关键参数

| 参数 | 类型 | 含义 |
|------|------|------|
| `@pCompNo` | int | 公司号（10=澳门） |
| `@pYearMth` | varchar(6) | 月结年月（如 '201507'） |
| `@pAgentCodeIn` | varchar(14) | 代理代码（空=全部） |
| `@pLineGrp` | nvarchar(10) | 线组过滤 |
| `@pTranType` | varchar(1) | ''=全部 / H=转码 / D=消费 |
| `@pIsSummary` | varchar(1) | Y/N（仅 pTranType='H' 时有效） |
| `@pCreateRec` | varchar(1) | **Y**=落表保存 / **N**=仅预览（不写库） |
| `@pTryRunMode` | varchar(2) | **0**=正式模式 / **1**=TryRun 影表模式 |
| `@pLocationGrp` | varchar(15) | ''=返回 commListDtl / 'mac01'等场/ **'ALL'**=综合月结 |
| `@pCurrFxRateLst` | xml | 币种汇率列表 |

### 7.3 早退矩阵（模拟文档提取）

| 条件 | 行为 |
|------|------|
| philip01 | 直接 GOTO SPReturn（philip01 强制走 philip02） |
| Service Already existed | eServiceLog 并发保护 ← E1 |
| 已有正式月结 + 非开发模式 | 禁止重落 ← E2/E3 |
| TryRun=1 且已有正式 | 强制 CreateRec=N ← E4 |
| 汇率或币种校验失败 | 返回错误 ← E5 |

### 7.4 CreateRec × TryRun 落表矩阵

| CreateRec | TryRun | 落表目标 | 用途 |
|-----------|--------|----------|------|
| `Y` | `0` | eSettleTran + Dtl | 正式月结数据 |
| `Y` | `1` | eSettleTran_TryRun 族 | TryRun 影表（不污染正式表） |
| `N` | `0` | 不落表，仅返结果集 | 前端预览 |
| `N` | `1` | 不落表，仅返结果集 | TryRun 预览 |
| — | — | 已有正式时 CreateRec 强制 N | 防重落 |

### 7.5 队列异步处理

**队列类型**：`SETMTHENDINFO`  
**队列宿主**：`RollsMary.Queue` 项目（`ApiProcess.cs`）

```
UI/Settlement 触发入队：eQueProcs (Type=SETMTHENDINFO, wSpParam=@pYearMth=...)
  → ExecuteQueProcs（Windows Service / 持续进程）
    → ApiProcess.cs:652 case "SETMTHENDINFO":
      → 解析 @pYearMth 参数
      → QueueInfo.SetQueProcsSalaryPDF(_yearMth, "")
```

`路径`：`RollsMary/RollsMary.Queue/ApiProcess.cs` 行 652–663

**SQL Agent 定时任务**：`DailyTryRunMthEnd` — 每日约 09:45，Location=ALL，CreateRec=Y TryRun=1  
`路径`：`RollsMary/Rollex.Db/spa/Stored Procedures/DailyTryRunMthEnd.sql`

---

## 8. FunctionCd 与 UI 菜单树

### 8.1 Accounting 父菜单（Parent=ACCOUNTING）

从 `RollsMary/Rollex.Db/InitSQL_mFunction_Chk.sql` 排序定义：

| Sort | FunctionCd | 中文 | View | ActionType |
|------|------------|------|------|------------|
| 1 | `CHARTOFACC` | 科目表 | ChartOfAccView | MENU |
| 5 | `ACCOUNTING_DEPARTMENTLST` | 部门设定 | DepartmentLstView | MENU/INSERT/SEARCH/RESET/EDIT/DELETE |
| 10 | `VOULST` | 凭证列表 | VouLstView | MENU |
| 15 | `BALANCESHEET` | 资产负债表 | BalanceSheetView | MENU |
| 20 | `PROFITANDLOSS` | 损益表 | ProfitAndLossView | MENU |
| 25 | `PROFITANDLOSSSTANDARD` | 标准损益表 | ProfitAndLossStandardView | MENU |
| 30 | `COMPEXPSHARELST` | 费用分摊 | CompExpShareLstView | MENU |
| 35 | `FXRATELST` | 汇率 | FxRateLstView | MENU |
| 40 | `VOUDTLLSTENQUIRY` | 凭证明细查询 | VouDtlLstEnquiryView | MENU |

### 8.2 报表壳（Parent=ACCOUNTING_SYSRPT）

| Sort | FunctionCd | View | ActionType |
|------|------------|------|------------|
| 38 | `ACCOUNTINGRPT` | ReportSummaryView | REPORTGRP（分组节点） |
| 1 | `RBALANCESHEETSTANDARDREPORT` | ReportSummaryView | EXPORT/REPORT |
| 2 | `RPROFITANDLOSSREPORT` | ReportSummaryView | EXPORT/REPORT |

### 8.3 未在基础 InitSQL 但 ViewModel 已注册的功能

以下 ViewModel 和 View 在 `ViewModelLocator` 中已注册且有完整实现，但可能由 LineGrp 特定的 FunctionCd 数据脚本启用：

- `INCOMELST` / `INCOMEDTL` — 收入设定（IncomeDtlView: **65KB XAML**）
- `EXPLST` / `EXPDTL` — 支出设定
- `MISCLST` / `MISCDTL` — 杂项设定
- `COMPSALARYLST` / `COMPSALARYDTL` — 公司薪资（CompSalaryDtlView: **31KB XAML**）
- `BONUSRATESETLST` / `BONUSRATESETDTL` — 奖金比率设定（BonusRateSetDtlView: **10KB XAML**）
- `BONUSACHIEVEMENTRATESETLST` / `BONUSACHIEVEMENTRATESETDTL` — 奖金达成率设定
- `SUPPORTCOMPLST` / `SUPPORTCOMPDTL` — 支援公司
- `INCOMEDIVIDENDLST` / `INCOMEDIVIDENDDTL` — 分红收入
- `SUNERPCefAgentDividend` — 永利 ERP 分红（CEF 浏览器嵌入）

`路径`：`RollsMary/RollsMary.Accounting/ViewModel/ViewModelLocator.cs` 行 30–63

---

## 9. 报表体系

### 9.1 会计报表（RollexAcct.Db spq）

| 报表 SP | 用途 |
|---------|------|
| `GetRptVouList` / `GetRptVouDtl` | 凭证列表/明细报表 |
| `GetRptBalanceSheet` | 资产负债表报表 |
| `GetRptProfitAndLoss` | 损益表报表 |
| `GetRptCompExpShare` / `GetRptCompExpShareGrpList` | 费用分摊报表 |
| `GetRptCOAOptions` | 科目选项报表 |
| `GetRptGlDept` | 部门报表 |
| `GetRptRoleProgDtlList` | 角色权限明细报表 |
| `GetRptYearMthVouDtlReport` | 年月凭证明细报表 |

### 9.2 月结报表（Rollex.Db 主库 spq）

| 族 | 报表 SP | 说明 |
|----|---------|------|
| `GetRptMthEnd*` | `GetRptMthEnd`, `_V2`, `Expense`, `Expense2`, `ExpenseDtl`, `ExpenseSum`, `AdjustForAct` | 月结核心报表 |
| `GetRptAccountingSummary*` | `Summary`, `SummaryValues`, `SummaryMonthAmt`, `SummaryDailyAmt` | 会计汇总报表 |
| dbo 旧版 | `spqGetMthEndInfo*`（_New/_New2/_Old/_OrgVer/_SHR/_Thomas/_Marco） | 多版本月结查询（开发人各有分支） |

### 9.3 报表导出机制

通用报表 Shell（`mFunction.ActorType=REPORT` → `ReportSummaryView` → `GenAccessToken` → `ExcelExport`）：
- `GenAccessToken` — WCF `IAccountingService` 生成一次性导出 Token
- `ExcelExport` — 凭 Token 下载 Excel

`路径`：`RollsMary/RollsMary.Wcf/Interfaces/IAccountingService.cs` 行 101–109

---

## 10. 跨模块依赖

| 依赖方向 | 说明 |
|----------|------|
| Accounting → `RollsMary.Data` | 数据层（AccountingInfo → AccountingDataContext + RollsMaryDataContext 双上下文） |
| Accounting → `RollsMary.Share` | 共享组件（ViewModelCode 常量、Func.Get_RealKey、Lang 资源） |
| Accounting → `RollsMary.Wcf` | WCF 服务端（AccountingService.svc） |
| Settlement → Accounting | 月结交集：Settlement 的 `SetMthEndInfo` 在主库运行，Accounting UI 中 `SUNERPCefAgentDividend` 引用 SUNERP |
| Rolling → Settlement → Accounting | 转码触发佣金入队（eQueProcs）→ 月结生成（SetMthEndInfo）→ 凭证引用（月结金额可能回写会计凭证） |
| Queue → Accounting | `SETMTHENDINFO` 队列类型由 Queue 项目消费 |
| RollexAcct.Db ↔ Rollex.Db | 会计库通过 `rollex/Synonyms` 引用主库对象（跨库访问） |

---

## 11. 排障速查

### 11.1 凭证排障码（GV1–GV10）

从 `docs/系统演练/模拟/GlVou-月结状态机地图.md` 提取：

| 码 | 症状 | 根因 | 排查路径 |
|----|------|------|----------|
| GV1 | 凭证画面全空 | RollexAcct 连接串未配或库不存在 | 检查 `RollexAcctConnectionString` |
| GV2 | 凭证列表无记录 | GlVou 表为空 | `SELECT COUNT(*) FROM RollexAcct.Db.dbo.GlVou` |
| GV3 | 科目下拉空 | GlCoa 表为空 | `SELECT COUNT(*) FROM RollexAcct.Db.dbo.GlCoa` |
| GV4 | 保存失败无提示 | GlVouCUD 事务回滚（分录借贷不平/BalUpdate 失败） | 查 `mErrorLog` 表 |
| GV5 | 复核失败 | 自复核（制单人与复核人相同） | 换人复核或检查 `wIsReviewed` 状态 |
| GV6 | 删除凭证失败 | RecordState 未正确传递 | 检查客户端提交的 XML 中 RecordState=2 |
| GV7 | 凭证有但报表空 | 混查两库：报表壳用 Report 模块而非 Accounting | 确认报表入口是 ROLLINGRPT 还是 ACCOUNTINGRPT |
| GV8 | 余额不对 | BalUpdate 符号逻辑未理解（D/C + NormBal + add/delete） | 参照本文 §6.2 符号规则 |
| GV9 | 月结队列不消费 | 队列 Windows Service 未运行 | 检查 eQueProcs 表 Type=SETMTHENDINFO 的 wStatus |
| GV10 | TryRun 和正式数据混淆 | pTryRunMode 参数错误或未检查表名 | 正式=eSettleTran，TryRun=eSettleTran_TryRun |

### 11.2 余额排障码（BM1–BM16）

从 `docs/系统演练/模拟/BalUpdate-SetMthEnd分支地图.md` 提取：

| 码 | 症状 | 根因 |
|----|------|------|
| BM1 | 新增凭证后 GlBalance 无变化 | BalCreateProcess 未创建余额行（AcctGrp/CurrCode 无匹配） |
| BM2 | BS 科目余额月份不对 | BalUpdateProcess 滚动区间错误 |
| BM3 | P&L 科目余额不对 | 本年利润/留存收益符号反向 |
| BM4 | 往年凭证余额未滚留存收益 | `@vVouYearNum < @vCurYear` 分支未触发 |
| BM5 | 费用科目余额符号反了 | BalType='D' 且 pAction='add' 时的符号规则混淆 |
| BM6 | 删除凭证后余额未恢复 | BalUpdate 'delete' 未执行或外键约束 |
| BM7 | 多个币种余额混乱 | GlBalance key=(YearMth, CompNo, DeptCode, AcctCode, CurrCode)，遗漏 CurrCode 维度 |
| BM8 | BalUpdate 报错但 GlVouDtl 已写入 | 事务在 GlVouCUD 层统一 COMMIT/ROLLBACK |
| BM9 | 月结无输入数据 | Clean 库 eRollTran/eRollTranDtl 为空 |
| BM10 | Preview 有数据但正式无 | CreateRec='N' 不落表 |
| BM11 | TryRun 有数据但正式无 | TryRunMode=1 写入 _TryRun 影表 |
| BM12 | 队列触发了但月结未生成 | eServiceLog 报 "Service Already existed" 并发锁 |
| BM13 | DailyTryRunMthEnd 无输出 | SQL Agent 未配置或 Job 未启用 |
| BM14 | philip01 无月结数据 | philip01 直接早退（须 philip02） |
| BM15 | 海外场月结汇率不对 | pLocationGrp 选择错误 |
| BM16 | 月结报表空但 eSettleTran 有数据 | 报表 FunctionCd 授权不足 |

### 11.3 报表排障码（AR1–AR10）

从 `docs/系统演练/模拟/Accounting-报表FunctionCd地图.md` 提取：

| 码 | 症状 | 根因 |
|----|------|------|
| AR1 | 报表中心无 ACCOUNTING 入口 | REPORT/ACCOUNTING_SYSRPT 未授权 |
| AR2 | 凭证报表无数据 | GlVou 表为空或期间筛选无匹配 |
| AR3 | 科目报表无数据 | GlCoa 表为空 |
| AR4 | 报表参数无控件 | mParam 表对应 FunctionCd 无记录 |
| AR5 | 会计汇总报表 0 | 业务表（eSettleTran）数据为空 |
| AR6 | Excel 导出失败 | GenAccessToken Token 过期或格式错误 |
| AR7 | 资产负债表不平 | GlBalance 某科目余额缺失或符号错 |
| AR8 | Accounting 与 Settlement 报表混判 | 两条竖井分离，凭证报表走 AccountingService，出粮报表走 SettlementService |

### 11.4 判决序（统一排障流程）

```
1. 先问：凭证问题还是月结/出粮问题？
   凭证 → 2a          月结/出粮 → 2b

2a. 凭证链路：
    RollexAcct 连接串 OK？→ GlVou 表非空？→ GlCoa 表非空？
    → GlVouCUD 报错？（查 mErrorLog）→ BalUpdate 符号规则？
    → 复核状态（wIsReviewed）？

2b. 月结/出粮链路：
    主库连接串 OK？→ eRollTran 非空？（有转码才有佣金）
    → CreateRec 参数？→ TryRun 参数？
    → eQueProcs Type=SETMTHENDINFO？→ 队列消费者运行？
    → eServiceLog 有无 "Service Already existed"？
```

---

## 12. 演示数据最小集

在干净库中验证 Accounting 模块需要以下最小数据：

1. **会计库连接**：`RollexAcctConnectionString` 指向有效的 RollexAcct 库
2. **科目表**：`GlCoa` 至少 1 条科目（含 wAcctGrp 设定 BS/P&L 分类 + wNormBal）
3. **会计期间**：`SysPeriod` 至少有当前年月
4. **序列号**：`SysSeqNo` 中 Item='VouId' 和 'vouYYYYMM' 存在
5. **会计部门**：`GlDept` 至少有默认部门
6. **凭证前缀**：`VouPrefix` 至少 1 条
7. **凭证**：`GlVou` + `GlVouDtl` 至少 1 笔完整凭证（生成 GlBalance）
8. **月结数据**（如需验证报表）：`eRollTran` + `eSettleTran` 有当月数据
9. **汇率**：`FxMaster` + `FxRate` 至少有 HKD 基准

### VERIFY SQL

```sql
-- 会计库连接检查
SELECT DB_NAME();
-- 科目数
SELECT COUNT(*) FROM RollexAcct.Db.dbo.GlCoa;
-- 凭证数
SELECT COUNT(*) FROM RollexAcct.Db.dbo.GlVou;
-- 分录数
SELECT COUNT(*) FROM RollexAcct.Db.dbo.GlVouDtl;
-- 余额数
SELECT COUNT(*) FROM RollexAcct.Db.dbo.GlBalance;
-- 会计期间
SELECT * FROM RollexAcct.Db.dbo.SysPeriod ORDER BY wYearMth DESC;
```

---

## 13. 证据索引

| 证据 | 路径 | 类型 |
|------|------|------|
| WCF 接口 46 端点 | `RollsMary/RollsMary.Wcf/Interfaces/IAccountingService.cs` | 源码 |
| WCF 实现 | `RollsMary/RollsMary.Wcf/Services/AccountingService.svc.cs` | 源码 |
| 数据层 40 方法 | `RollsMary/RollsMary.Data/Infos/Accounting/AccountingInfo.cs`（806 行） | 源码 |
| 客户端代理 | `RollsMary/RollsMary.Accounting/Service/AccountingRepository.cs`（25,877 行 WCF 代理） | 源码 |
| 30 VM 注册 | `RollsMary/RollsMary.Accounting/ViewModel/ViewModelLocator.cs` | 源码 |
| 凭证 CUD SP | `RollsMary/RollexAcct.Db/spa/Stored Procedures/GlVouCUD.sql`（576 行） | SQL |
| 余额更新 SP | `RollsMary/RollexAcct.Db/spa/Stored Procedures/BalUpdate.sql`（153 行） | SQL |
| 月结 SP | `RollsMary/Rollex.Db/spa/Stored Procedures/SetMthEndInfo.sql`（~11,635 行） | SQL |
| 月结队列 | `RollsMary/RollsMary.Queue/ApiProcess.cs` 行 652–663 | 源码 |
| Accounting FunctionCd 排序 | `RollsMary/Rollex.Db/InitSQL_mFunction_Chk.sql` 行 14–22 | SQL |
| 报表 FunctionCd | `RollsMary/Rollex.Db/InitSQL_mFunction.sql` 行 11,64–70 | SQL |
| 客户端 WCF 配置 | `RollsMary/RollsMary.Accounting/App.config` | 配置 |
| 服务端 WCF 配置 | `RollsMary/RollsMary.Wcf/Web.config` 行 67–69 | 配置 |
| 会计库表清单 | `RollsMary/RollexAcct.Db/dbo/Tables/`（27 表） | 文件系统 |
| 会计库 SP 清单 | `RollsMary/RollexAcct.Db/spa/`（14）+ `spq/`（41） | 文件系统 |
| 模拟：月结状态机 | `docs/系统演练/模拟/GlVou-月结状态机地图.md` | 文档 |
| 模拟：BalUpdate 分支 | `docs/系统演练/模拟/BalUpdate-SetMthEnd分支地图.md` | 文档 |
| 模拟：报表 FunctionCd | `docs/系统演练/模拟/Accounting-报表FunctionCd地图.md` | 文档 |
| 循环日志：P3 报表 | `docs/系统演练/循环日志/0039-Accounting报表FunctionCd地图P3.md` | 文档 |
| 循环日志：月结状态机 | `docs/系统演练/循环日志/0042-GlVou月结状态机.md` | 文档 |
| 循环日志：BalUpdate | `docs/系统演练/循环日志/0049-BalUpdate-SetMthEnd分支地图.md` | 文档 |

---

## 14. 风险

| 风险 | 严重度 | 说明 |
|------|--------|------|
| 两条竖井混判 | **高** | 会计凭证（RollexAcct.Db）与业务月结（主库 eSettle\*）分属不同库不同表，新人在排障时极易混淆 |
| BalUpdate 符号逻辑隐晦 | **高** | add/delete × D/C × NormBal 三层符号叠加，GlVouCUD 错误时很难定位是哪个符号错 |
| SetMthEndInfo 过度庞大 | **高** | ~11,635 行单体 SP，多人维护（LMF/Marco/Mark/Nick 各有 test 版本），维护性差 |
| TryRun 混淆 | 中 | pTryRunMode=1 写入 _TryRun 影表，用户可能误认为正式数据 |
| 队列异步性 | 中 | SETMTHENDINFO 入队后需队列消费者运行，干净环境无消费者则永久不落 |
| philip01 硬编码早退 | 中 | SP 内硬编码 philip01 Location 直接返回，必须通过 philip02 间接月结 |
| BalUpdate 残留 OP | 低 | 模拟文档标记 BalUpdate 部分逻辑残留在 OP（Operate）路径，可能造成重复更新 |
| RollexAcct 库独立 | 低 | 独立连接串意味着如果 `RollexAcctConnectionString` 未配置，所有凭证功能不可用 |
