# DB 项目深潜 — 全部 .sqlproj 与源控对比

> 生成时间：2026-08-07  
> 作者：Reasonix Agent（任务包 C）  
> 证据基础：全部 5 个 `.sqlproj` 递归枚举 + `DB-Source Control/` 全量 + 根目录对比

---

## 1. 总览：三套 DB 工件体系

系统存在 **三套独立的 DB 工件**：

| 层级 | 路径 | 性质 | 完整性 |
|------|------|------|--------|
| **DB-Source Control** | `DB-Source Control/RollsmaryDB/` + `CrmDB/` + 附属库 | RedGate / 手动源控 DDL | ★ 最完整 |
| **`.sqlproj` 项目** | `RollsMary/CRM.Db/`、`Rollex.Db/`、`RollexAcct.Db/`、`RollsMary_Operate.Db/`、`RollsMary_Sync.Db/` | SSDT（SQL Server Data Tools）Database Project | ★ 子集 |
| **根目录裸文件** | `CrmDB/`（4 文件）、`RollsmaryDB/`（1 文件） | 临时/弃用残留 | ○ 几乎为空 |

### 证据

- `ls "DB-Source Control/"` → 5 个子目录（RollsmaryDB, CrmDB, RollsMary_OperateDB, SunERPDB, RollsMary_Rollsmary_ArchiveDB）
- `find RollsMary -name "*.sqlproj"` → 5 个 SSDT 项目
- `find CrmDB -name "*.sql" | wc -l` → 4（根 CrmDB）
- `find RollsmaryDB -name "*.sql" | wc -l` → 1（根 RollsmaryDB）

---

## 2. SSDT 项目详细枚举

### 2.1 CRM.Db（CRM 子系统数据库）

| 属性 | 值 |
|------|-----|
| 路径 | `RollsMary/CRM.Db/` |
| 目标 SQL Server | Sql140（SQL Server 2017） |
| Target Framework | .NET 4.5.2 |
| 文件组织 | BySchemaAndSchemaType |
| `.sql` 总数 | **972** |

#### 对象按 Schema 统计

| Schema | Tables | SP | Views | Functions | 其他 | 小计 |
|--------|--------|-----|-------|-----------|------|------|
| **dbo** | 139 | 0 | 2 | 21 | — | 162 |
| **spa** | — | 205 | — | — | — | 205 |
| **spq** | — | 502 | — | — | — | 502 |
| **util** | 1 | 29 | — | — | — | 30 |
| **test** | 3 | 19 | — | — | — | 22 |
| **vipRpt** | — | — | 22 | — | — | 22 |
| **mdRpt** | — | — | 9 | — | — | 9 |
| **dba** | — | 4 | — | — | — | 4 |
| **sch** | — | 2 | — | — | — | 2 |
| **qa** | — | 2 | — | — | — | 2 |
| **stg** | 1 | — | — | — | — | 1 |
| Security | — | — | — | — | 10 | 10 |
| Database Triggers | — | — | — | — | 1 | 1 |
| **总计** | **144** | **763** | **33** | **21** | **11** | **972** |

#### 关键特征

- **spa/spq CQRS 模式**：spa 负责写入（`Set*`），spq 负责查询（`Get*`），共 707 个 SP
- **vipRpt + mdRpt** 提供报表视图层（31 个视图），覆盖 Booking/Gift/Hotel/AirTicket 等
- **util 含巨型文件**：`CompareResourceWithRollsmary.sql`（940 KB）
- **Database Triggers**：`CaptureCodeChanges.sql` — DDL 变更追踪触发器
- Security 文件定义了各 schema 的 GRANT 授权

#### 证据

- `find RollsMary/CRM.Db -name "*.sql" | wc -l` → 972
- `ls RollsMary/CRM.Db/spa/Stored\ Procedures/ | wc -l` → 205
- `ls RollsMary/CRM.Db/spq/Stored\ Procedures/ | wc -l` → 502

---

### 2.2 Rollex.Db（主数据库 Rollx / RollsMary 核心）

| 属性 | 值 |
|------|-----|
| 路径 | `RollsMary/Rollex.Db/` |
| 目标 SQL Server | Sql110（SQL Server 2012） |
| 排序规则 | Chinese_Taiwan_Stroke_CI_AS |
| `.dacpac` 引用 | `Rollex.dacpac`（1.8 MB） |
| `.sqlproj` 大小 | 240,711 字节 |
| `.sql` 总数 | **3,451** |

#### 对象按 Schema 统计

| Schema | Tables | Views | SP | Functions | 其他 | 小计 |
|--------|--------|-------|-----|-----------|------|------|
| **dbo** | 358 | 122 | 446 | 86 | 5 (Types/Seq) | 1,017 |
| **spa** | — | — | 436 | — | — | 436 |
| **spq** | — | — | 1,230 | — | — | 1,230 |
| **CRMspa** | — | — | **34** | — | — | 34 |
| **CRMspq** | — | — | **56** | — | — | 56 |
| **apiGet** | — | — | 190 | — | — | 190 |
| **apiSet** | — | — | 24 | — | — | 24 |
| **cel** | — | — | 10 | — | — | 10 |
| **eli** | — | 13 | 7 | — | — | 20 |
| **fns** | — | — | — | 1 | — | 1 |
| **util** | 1 | 3 | 120 | — | — | 124 |
| **uoa** | — | — | 37 | — | — | 37 |
| **test** | 43 | 3 | 138 | 2 | — | 186 |
| **temp** | 1 | — | — | — | — | 1 |
| Database Triggers | — | — | — | — | 1 | 1 |
| Security | — | — | — | — | 25 | 25 |
| Storage | — | — | — | — | 3 | 3 |
| zData | — | — | — | — | 44 | 44 |
| InitSQL（根） | — | — | — | — | 12 | 12 |
| **总计** | **403** | **141** | **2,728** | **89** | **90** | **3,451** |

#### 关键特征

- **spa/spq 核**：spa（436）+ spq（1,230）= **1,666 个核心业务 SP**，是整个系统最大的 SP 集合
- **CRMspa/CRMspq**：90 个 CRM 专用 SP（独立于 CRM.Db 项目的 spa/spq），命名格式为 CRM 特有业务（参见 §5 交叉对比）
- **apiGet/apiSet**：214 个 API 层 SP，提供面向外部的读写操作封装
- **zData**：44 个初始化数据脚本（seed data）
- **InitSQL 系列**：12 个初始化脚本（`InitSQL_mParam.sql`、`InitSQL_mRoleFunction.sql` 等）
- **排序规则**：`Chinese_Taiwan_Stroke_CI_AS`（繁体中文笔画排序，不区分大小写）

#### 证据

- `find RollsMary/Rollex.Db -name "*.sql" | wc -l` → 3,451
- `ls RollsMary/Rollex.Db/spa/Stored\ Procedures/ | wc -l` → 436
- `ls RollsMary/Rollex.Db/spq/Stored\ Procedures/ | wc -l` → 1,230
- `ls RollsMary/Rollex.Db/CRMspa/Stored\ Procedures/ | wc -l` → 34
- `ls RollsMary/Rollex.Db/CRMspq/Stored\ Procedures/ | wc -l` → 56

---

### 2.3 RollexAcct.Db（会计辅助数据库）

| 属性 | 值 |
|------|-----|
| 路径 | `RollsMary/RollexAcct.Db/` |
| 目标 SQL Server | Sql120（SQL Server 2014） |
| 排序规则 | Latin1_General_CI |
| SqlCmdVariable | `RollsMary` |
| `.sql` 总数 | **105** |

#### 对象统计

| Schema | Tables | Views | SP | Functions | 其他 | 小计 |
|--------|--------|-------|-----|-----------|------|------|
| dbo | 27 | 6 | 2 | — | — | 35 |
| spa | — | — | 14 | — | — | 14 |
| spq | — | — | 39 | — | — | 39 |
| test | — | — | 2 | — | — | 2 |
| fns | — | — | — | 7 | — | 7 |
| rollex | — | — | — | — | 1 (Synonym) | 1 |
| Security | — | — | — | — | 6 | 6 |
| Database Triggers | — | — | — | — | 1 | 1 |
| **总计** | **27** | **6** | **57** | **7** | **8** | **105** |

#### 关键特征

- **精简**：105 个对象，最小的 SSDT 项目之一
- **spq 为主**：39 个查询 SP（会计查询）、14 个 spa 写入 SP
- **rollex Synonym**：指向 Rollx 主库的同义词，说明跨库查询

#### 证据

- `find RollsMary/RollexAcct.Db -name "*.sql" | wc -l` → 105
- `ls RollsMary/RollexAcct.Db/spa/Stored\ Procedures/ | wc -l` → 14
- `ls RollsMary/RollexAcct.Db/spq/Stored\ Procedures/ | wc -l` → 39

---

### 2.4 RollsMary_Operate.Db（营运数据库）

| 属性 | 值 |
|------|-----|
| 路径 | `RollsMary/RollsMary_Operate.Db/` |
| 目标 SQL Server | Sql110（SQL Server 2012） |
| 排序规则 | Chinese_Taiwan_Stroke_CI_AS |
| `.sql` 总数 | **168** |

#### 对象统计

| Schema | Tables | SP | Functions | 其他 | 小计 |
|--------|--------|-----|-----------|------|------|
| dbo | 26 | 1 | 13 | — | 40 |
| spa | — | 34 | — | — | 34 |
| spq | — | 56 | — | — | 56 |
| apiGet | — | 17 | — | — | 17 |
| test | — | 9 | — | — | 9 |
| fns | — | — | 1 | — | 1 |
| Security | — | — | — | 10 | 10 |
| Database Triggers | — | — | — | 1 | 1 |
| **总计** | **26** | **117** | **14** | **11** | **168** |

#### 关键特征

- **营运专用**：spq 56 + spa 34 = 90 个营运 SP
- **apiGet**：17 个 API 查询 SP
- **dbo Functions**：13 个，多于其他 DB 项目（营运计算逻辑重）

#### 证据

- `find RollsMary/RollsMary_Operate.Db -name "*.sql" | wc -l` → 168

---

### 2.5 RollsMary_Sync.Db（同步/队列数据库）

| 属性 | 值 |
|------|-----|
| 路径 | `RollsMary/RollsMary_Sync.Db/` |
| 目标 SQL Server | Sql100（SQL Server 2008） |
| 排序规则 | Chinese_Taiwan_Stroke_CI_AS |
| `.sql` 总数 | **17** |

#### 对象统计

| Schema | Tables | SP | Functions | 小计 |
|--------|--------|-----|-----------|------|
| dbo | 7 | 9 | 1 | **17** |

#### 表清单

`dbo/Tables/`：
- `eAPILog` — API 日志
- `eAPILogDone` — 已处理 API 日志
- `eAPILogDoneVLine` — 已处理日志（VLine 维度）
- `eErrorLog2` — 错误日志
- `ePrcsQ` — 处理队列
- `eSyncLog` — 同步日志
- `eTableLog` — 表变更日志

#### SP 清单

`dbo/Stored Procedures/`：
- `GetApiLogQueue` — 获取 API 日志队列
- `GetApiLog_ByRowID` — 按 RowID 查询 API 日志
- `GetSmsDtl` — 获取 SMS 详情
- `ResendSMS` — 重发 SMS
- `spaUpdateApiLog` — 更新 API 日志（写入）
- `spaUpdateSmsDtl` — 更新 SMS 详情（写入）
- `spqGetApiLogQueue` — 查询 API 日志队列
- `spqGetApiLogQueue_Old` — 旧版查询（历史遗留）
- `spqGetApiLogQueue_Old2` — 旧版查询 v2（历史遗留）

#### 关键特征

- **最精简**：仅 17 个对象，全部在 dbo
- **无 Security / Database Triggers**
- **功能单纯**：API 日志 + SMS + 同步队列
- **历史遗留**：`_Old` / `_Old2` 后缀文件说明经历过迭代

#### 证据

- `find RollsMary/RollsMary_Sync.Db -name "*.sql" | wc -l` → 17
- `ls RollsMary/RollsMary_Sync.Db/dbo/Tables/` → 7 个 `.sql` 文件

---

## 3. DB-Source Control（RedGate / 手动源控）

这是系统最完整的 DDL 存储，按数据库分子目录：

| 数据库 | 路径 | Tables | SP | Views | Functions | Types | Security | **总计** |
|--------|------|--------|-----|-------|-----------|-------|----------|----------|
| **RollsmaryDB** | `DB-Source Control/RollsmaryDB/` | 551 | 4,109 | 463 | 129 | 3 | 31 | **5,286** |
| **CrmDB** | `DB-Source Control/CrmDB/` | 151 | 836 | 40 | 22 | — | 15 | **1,064** |
| **OperateDB** | `DB-Source Control/RollsMary_OperateDB/` | 待查 | 待查 | 待查 | 待查 | — | — | — |
| **SunERP** | `DB-Source Control/SunERPDB/` | 待查 | 待查 | 待查 | 待查 | — | — | — |
| **ArchiveDB** | `DB-Source Control/RollsMary_Rollsmary_ArchiveDB/` | 待查 | 待查 | 待查 | 待查 | — | — | — |

### 证据

- `find "DB-Source Control/RollsmaryDB" -name "*.sql" | wc -l` → 5,286
- `find "DB-Source Control/CrmDB" -name "*.sql" | wc -l` → 1,064
- `ls "DB-Source Control/RollsmaryDB/Stored Procedures/" | wc -l` → 4,109

---

## 4. 根目录裸文件：几乎为空

| 目录 | .sql 文件数 | 说明 |
|------|-----------|------|
| `CrmDB/` | **4** | Security: 1, SP: 3（SUNERP_ProgrammeCentreDtl、GetCashTransferRefund、SetAllotmentHotelDtl） |
| `RollsmaryDB/` | **1** | SP: `spq.GetRptJ11J12.sql` |

### 结论

根目录的 `CrmDB/` 和 `RollsmaryDB/` **不是活跃的 DB 源控**，仅含 5 个残留文件。**真正的源控在 `DB-Source Control/`**。

### 证据

- `find CrmDB -name "*.sql" | wc -l` → 4
- `find RollsmaryDB -name "*.sql" | wc -l` → 1

---

## 5. 关键交叉对比：Rollex.Db vs DB-Source Control

这是最关键的对比——Rollex.Db 是主数据库的 SSDT 项目，DB-Source Control 是 RedGate 源控。

### 5.1 主 SP 目录（spa/spq）：高度一致

| 对比项 | Rollex.Db | DB-Source Control | 交集 | 重合率 |
|--------|-----------|-------------------|------|--------|
| **spa/** SP | 436 | 724 | **428** | **98.2%** |
| **spq/** SP | 1,230 | 1,880 | **1,207** | **98.1%** |

- Rollex.Db/spa 独有 **8 个**（如 `SetAgentInsert_SyncProc`、`SetCRMHotel` 等）
- DB-Source Control/spa 独有 **296 个**
- Rollex.Db/spq 独有 **23 个**（如 `CheckOperateGameSite`、`GetCRMHotel` 等）
- DB-Source Control/spq 独有 **673 个**

> **结论**：Rollex.Db 是 DB-Source Control 的 **子集**。重合率 98% 说明同一 SP 在两个工件中内容应一致，但 DB-Source Control 包含约 50% 更多的 SP。

### 5.2 CRMspa/CRMspq：低度重合（CRM 专用 SP）

| 对比项 | Rollex.Db CRMspa/CRMspq | DB-Source Control spa.*/spq.* | 同名交集 | 重合率 |
|--------|------------------------|-------------------------------|----------|--------|
| **CRMspa** (34) vs spa.* | 34 | 724 | **4** | **11.8%** |
| **CRMspq** (56) vs spq.* | 56 | 1,880 | **10** | **17.9%** |

#### CRMspa 交集中的 4 个同名 SP

`SetExpense`、`SetGift`、`SetTeam`、`SetTeamMember`

#### CRMspq 交集中的 10 个同名 SP

`GetAgentAuthList_ByAgentCodeIn`、`GetAgentCredit`、`GetAgentCustomerList_ByAgentCodeIn`、`GetAgentSubLevelList_ByAgentCodeIn`、`GetDepartment`、`GetGift`、`GetGiftLst`、`GetNonTeamMemberList`、`GetTeamList`、`GetTeamMemberList`

> **结论**：CRMspa/CRMspq 与主库结合度低（~12-18%），是 CRM 子系统专用的 **独立 SP 集合**。CRMspa 的 30 个独有 SP 涵盖 CRM 业务实体（ActivityLog、AgentFollowUp、CasinoCard、Counter、Diary、Hotel、Pier、Shop、Ticket、Transport、Voucher 等），CRMspq 的 46 个独有 SP 对应查询。

### 5.3 DB-Source Control 更完整的原因

| 工件 | 位置 | 说明 |
|------|------|------|
| DB-Source Control (RedGate) | `DB-Source Control/RollsmaryDB/` | 全量 DDL，包含所有部署/废弃/历史 SP |
| Rollex.Db (SSDT) | `RollsMary/Rollex.Db/` | VS 数据库项目，仅含需要参与 schema compare/deploy 的对象 |

> **推断**：部署时使用 Rollex.Db 做 schema 比对发布，但全量 DDL 以 DB-Source Control 为权威源。两者并非竞争关系，而是**互补**（SSDT 用于 VS 内开发和部署校验，RedGate 用于全量版本管理）。

### 证据

- `ls RollsMary/Rollex.Db/CRMspa/Stored\ Procedures/` → 34 个 SP 列表
- `ls RollsMary/Rollex.Db/CRMspq/Stored\ Procedures/` → 56 个 SP 列表
- 交集通过 `comm -12 <(ls .../CRMspa | sort) <(ls "DB-Source Control/RollsmaryDB/Stored Procedures/" | grep "^spa\." | sort)` 计算

---

## 6. 五个 SSDT 项目横向对比

| 维度 | CRM.Db | Rollex.Db | RollexAcct.Db | RollsMary_Operate.Db | RollsMary_Sync.Db |
|------|--------|-----------|---------------|----------------------|-------------------|
| SQL 版本 | 2017 | 2012 | 2014 | 2012 | **2008** |
| 排序规则 | — | TW_Stroke_CI_AS | Latin1_CI | TW_Stroke_CI_AS | TW_Stroke_CI_AS |
| `.sql` 总数 | 972 | 3,451 | 105 | 168 | 17 |
| Tables | 144 | 403 | 27 | 26 | 7 |
| SP 合计 | 763 | 2,728 | 57 | 117 | 9 |
| Views | 33 | 141 | 6 | 0 | 0 |
| Functions | 21 | 89 | 7 | 14 | 1 |
| Schemas | 13 | 16 | 5 | 6 | 1 (dbo) |
| Security | 10 | 25 | 6 | 10 | 0 |
| DB Triggers | 1 | 1 | 1 | 1 | 0 |
| **体量比例** | 28% | **100%** | 3% | 5% | 0.5% |

### 排序规则差异的含义

- **Chinese_Taiwan_Stroke_CI_AS**（Rollex.Db、Operate.Db、Sync.Db）：繁体中文笔画排序，CI = 不区分大小写 — 多语言环境
- **Latin1_General_CI**（RollexAcct.Db）：拉丁字符排序 — 会计数据可能主要使用英文/数字

### SQL 版本降级路径的含义

```
CRM.Db:            SQL 2017 (Sql140)  ← 最新
RollexAcct.Db:     SQL 2014 (Sql120)
Rollex.Db:         SQL 2012 (Sql110)
Operate.Db:        SQL 2012 (Sql110)
Sync.Db:           SQL 2008 (Sql100)  ← 最旧
```

> CRM.Db 使用最新 SQL Server 版本可能因为使用了 JSON 函数（`FOR JSON`、`OPENJSON`）或内存优化表等新特性。Sync.Db 降级到 2008 说明其功能简单、无需新特性。

---

## 7. 统一 Database Trigger

三个项目共享同一个 DDL 触发器：

| 项目 | 文件 | 大小 |
|------|------|------|
| CRM.Db | `Database Triggers/CaptureCodeChanges.sql` | — |
| Rollex.Db | `Database Triggers/CaptureCodeChanges.sql` | — |
| RollexAcct.Db | `Database Triggers/CaptureCodeChanges.sql` | 1,022 B |
| RollsMary_Operate.Db | `Database Triggers/CaptureCodeChanges.sql` | 1,022 B |

> **用途推测**：当 DDL 变更（CREATE/ALTER/DROP）发生时，记录变更到审计日志表。每个数据库独立部署此触发器。

---

## 8. 部署流水线推理

```
┌─────────────────────────────────────────────────┐
│              开发流程                             │
│                                                  │
│  DB-Source Control/  (RedGate, 全量 DDL)         │
│  ├── RollsmaryDB/  5,286 .sql                    │
│  ├── CrmDB/        1,064 .sql                    │
│  └── ...                                         │
│       │                                          │
│       │  部分 SP 纳入 SSDT 项目                   │
│       ▼                                          │
│  RollsMary/*.Db/   (SSDT .sqlproj)               │
│  ├── Rollex.Db/    3,451 .sql (子集)              │
│  ├── CRM.Db/      972 .sql                       │
│  └── ...                                         │
│       │                                          │
│       │  VS Schema Compare / dacpac publish       │
│       ▼                                          │
│  目标 SQL Server 实例                             │
│  ├── RollsMary  (spa/spq/CRMspa/CRMspq/api*)     │
│  ├── CrmDB      (spa/spq/CRM 专用)               │
│  ├── OperateDB                                   │
│  ├── RollexAcct                                   │
│  ├── SyncDB                                      │
│  └── SunERP                                      │
└─────────────────────────────────────────────────┘
```

### 证据

- `.sqlproj` 内含 `<Build Include="..."/>` 逐文件声明
- `Rollex.Db.sqlproj` 引用 `Rollex.dacpac`（编译产物依赖）
- `CRM.Db/ACSCompare.scmp` — Schema Compare 配置文件（VS 内置工具）

---

## 9. CRMspa/CRMspq 完整清单

### CRMspa（34 个写入 SP）

```
SetActivityLog           SetAgentFollowUp           SetAgentFollowUpDtl
SetAgentMembershipInfo   SetAgentRequestSet         SetAgentSMS
SetAuthCustHabit         SetAuthCustRelationship    SetCasinoCard
SetCounter               SetCounterDtl              SetCounterShift
SetCRMLookUp             SetDeptShift               SetDiary
SetDiarySchJob           SetExpense                 SetExpenseDtl
SetGift                  SetGiftDtl                 SetHotel
SetParentChild           SetPassportIssuedCountry   SetPickUpPlace
SetPier                  SetShop                    SetTeam
SetTeamMember            SetTicket                  SetTicket_Generate
SetTransport             SetTravelAgency            SetVoucher
SetWorkDiary
```

路径：`RollsMary/Rollex.Db/CRMspa/Stored Procedures/`

### CRMspq（56 个查询 SP）

```
GetAgentAuthList_ByAgentCodeIn         GetAgentCredit
GetAgentCustomerList_ByAgentCodeIn     GetAgentCustWLSettleInstant
GetAgentFollowUp                       GetAgentFollowUpDtl
GetAgentFollowUpTeamMemberList         GetAgentInfo_Auth
GetAgentInfo_Cust                      GetAgentIOU
GetAgentMembershipInfo                 GetAgentRequestSet
GetAgentRollingFlow                    GetAgentRollRank
GetAgentSMS                            GetAgentSubLevelList_ByAgentCodeIn
GetAgentTypeCRMDash                    GetAuthCust
GetAuthCustHabit                       GetAuthCustRelationship
GetCasinoCard                          GetChild_ByParentRID
GetCounter                             GetCounterByDept
GetCounterDtl                          GetCounterShift
GetCRMLookUp                           GetDepartment
GetDeptShift                           GetDiary
GetExpense                             GetExpenseDtl
GetExpenseLst                          GetGift
GetGiftDtl                             GetGiftDtlLst
GetGiftLst                             GetHotel
GetIsExistAgent_ByAgentCodeIn_LineGrp  GetIsExistsByRowID
GetNonTeamMemberList                   GetParent
GetPassportIssuedCountry               GetPickUpPlace
GetPier                                 GetProvince
GetProvince_ByCountryCode              GetShop
GetTeamList                            GetTeamMemberList
GetTicket                               GetTransport_ByShipRoute
GetTransport_ByShipTickPrice           GetTravelAgency
GetVoucher                             GetWorkDiary
```

路径：`RollsMary/Rollex.Db/CRMspq/Stored Procedures/`

---

## 10. 盲区汇总（任务包 C 发现的）

| # | 盲区 | 优先级 | 说明 |
|---|------|--------|------|
| C1 | DB-Source Control OperateDB/SunERP/ArchiveDB 精确统计 | 中 | 仅统计了 RollsmaryDB + CrmDB |
| C2 | `CaptureCodeChanges.sql` 触发器内部逻辑 | 中 | 4 个项目共享相同触发器，需读内容确认 |
| C3 | `zData/` 初始化数据的业务含义 | 低 | 44 个 seed data 脚本 |
| C4 | `util/CompareResourceWithRollsmary.sql` 的用途 | 低 | 940KB 巨型比较脚本 |
| C5 | Rollex.Db 中 CRMspa/CRMspq 与 CRM.Db 中 spa/spq 的关系 | 中 | CRM SP 分布在两个 SSDT 项目中 |
| C6 | `Rollex.dacpac` 与 `RollsmaryDB` 的实际部署关系 | 低 | dacpac 引用链 |
| C7 | `apiGet/apiSet` SP 的调用来源 | 低 | 是否有对应的 WebAPI 层 |
| C8 | 5 个 SSDT 项目是否共用同一个 SQL 实例 | 中 | 连接串指向独立库还是同一实例 |
