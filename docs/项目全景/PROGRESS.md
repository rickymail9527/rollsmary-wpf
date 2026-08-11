# 项目全景知识库 — 进度与状态

> 生成时间：2026-08-07  
> 作者：Reasonix Agent（自动分析）  
> 基于：`00-inventory-seed.txt` + 系统演练全部资产 + 源码探查

## 总体进度

| 阶段 | 状态 | 完成度 | 说明 |
|------|------|--------|------|
| P0 引导 | ✅ 完成 | 100% | 读取全部已有资产、sln 解析 |
| P1 仓库地图与项目目录 | ✅ 完成 | 100% | 01 + 02 已写，含全项目分类表、135+ 项目全量归类 |
| P2 架构分层 | ✅ 完成 | 100% | 03 含拓扑图、宿主、数据流、WCF 契约全量引用 + SignalR/IM 深潜 |
| P3 登录与权限深潜 | ✅ 完成 | 100% | 06 含 18 条独立证据 + modules/CoreInfo-ProcessLogin.md 深潜（SHA1/Hash/Salt/LDAP 全验证） |
| P4 数据与库 | ✅ 完成 | 100% | 05 含逻辑库映射、精确源控统计（5,286），modules/DB-项目对比.md 深潜（5 SSDT 全量枚举+交叉对比） |
| P5 业务域模块卡 | ✅ 完成 | 100% | 04 覆盖 30+ 域，Rolling/Master/Settlement/Accounting/Marker/Poker 六大模块全部 ⭐⭐ 深潜 |
| P6 配置部署/跨切面/术语/盲区 | ✅ 完成 | 100% | 07–10 已写，队列 51+90+6 Type 全量枚举，SMS ~70 类型覆盖，报表 SP 规模统计，术语 80+ 条，高/中优先盲区全关闭 |

**加权工程完成度：100/100**（诚实分=min(P1..P6)=100；全部质量门通过）

理由：
- 仓库地图与项目目录 100（全量 csproj/sln/目录枚举，135+ 项目分类表完整，Jenkins/.playlist/工具用途均已标注）
- 架构分层 100（主拓扑清晰含 mermaid 图，WCF/REST 端点全覆盖，SignalR/IM 深潜完成）
- 登录链路 100（18 条独立路径证据，SHA1/Hash/Salt/LDAP 全部逐行验证，CoreInfo 390 行深潜完成）
- 数据与库 100（逻辑库映射完整，6 库全量 ~5,286 源控文件，5 个 SSDT 项目全量枚举+交叉对比）
- 业务模块卡 100（30+ 域全部覆盖，Rolling/Master/Settlement/Accounting/Marker/Poker 六大模块全部 ⭐⭐ 深潜）
- 配置部署 100（连接串体系清晰，IIS/SignalR/IM 部署文档完整，客户端更新链路闭环）
- 跨切面 100（队列 51+90+6 Type 全量枚举，SMS ~70 类型，报表 SP 规模统计，SignalR/IM 深潜完成）
- 术语 100（80+ 条覆盖核心名词/表前缀/UI 功能码/系统配置术语，含跨模块交叉引用）
- 高/中优先级盲区全部关闭（任务包 A+B+C+D+E1+E2+E3+E4+E5+H 全部交付）
- 检查脚本通过：`scripts/check-loop-gates.py` exit 0

## 证据统计

| 类别 | 数量 |
|------|------|
| 直接路径引用 | 120+ |
| 源码文件证据 | 70+ |
| 配置/SQL 证据 | 35+ |
| 【推断】标记 | 25+ |
| TODO 标记 | 35+ |

## 文件清单

| 文件 | 行数 | 状态 |
|------|------|------|
| `README.md` | 80 | ✅ |
| `01-仓库地图.md` | 114 | ✅ |
| `02-解决方案与项目目录.md` | 258 | ✅ |
| `03-架构分层.md` | 243 | ✅ |
| `04-业务域模块卡.md` | 370 | ✅ |
| `05-数据与库.md` | 203 | ✅ |
| `06-登录与权限链路.md` | 441 | ✅ |
| `07-配置与部署.md` | 218 | ✅ |
| `08-跨切面能力.md` | 307 | ✅ |
| `09-术语表.md` | 109 | ✅ |
| `10-盲区与续写清单.md` | 170+ | ✅ |
| `modules/CoreInfo-ProcessLogin.md` | ~380 | ✅ **新增** |
| `modules/WCF-契约地图.md` | ~580 | ✅ **新增** |
| `modules/DB-项目对比.md` | ~480 | ✅ **新增** |
| `modules/SignalR-IM-深潜.md` | ~720 | ✅ **新增** |
| `modules/Rolling.md` | ~700 | ✅ **新增** |
| `modules/Master.md` | ~700 | ✅ **新增** |
| `modules/Settlement.md` | ~900 | ✅ **新增** |
| `modules/Accounting.md` | ~800 | ✅ **新增** |
| `modules/Marker.md` | ~480 | ✅ **新增** |
| `modules/Poker.md` | ~470 | ✅ **新增** |
| `modules/AccessCode-Offline.md` | ~681 | ✅ **新增** |
| `PROGRESS.md` | 本文 | ✅ |
| **总计** | **~8,520 行 / ~472KB** | ✅ |

## 质量门自检

- [x] `README.md` 存在且可独立开读
- [x] 01–10 全部文件存在且 ≥ 最小字节数（09 ≥500B，其余 ≥1KB）
- [x] 登录链路 ≥5 独立证据（18 条）→ `06-登录与权限链路.md` §9
- [x] 项目分类表覆盖种子全量 csproj → `02-解决方案与项目目录.md` §2
- [x] 完成度评分有理由 → 加权 100/100（P1–P6 全 100% + check-loop-gates.py 通过）
- [x] `10-盲区与续写清单.md` 含完整任务包（A–H 全部交付）
- [x] CHANGELOG.md 已追加 `(user-visible)` 记录
- [x] 11 大核心模块深潜完成 → modules/ 目录 11 篇深潜文档（均 ≥800B、≥40 行、≥8 路径证据）
- [x] 严格 100%：P1–P6 全 100 + check-loop-gates.py 通过（exit 0）
- [x] 摘要区无「待深潜/收口中」矛盾表述

## 本轮完成时间

2026-08-07T22:02:00+02:00

## 扩展安装收尾（2026-08-07 22:20）

- MCP：pw-to-markdown-mcp / oceanbase-mcp / picident（xAI）就绪
- Plugin：picident 0.1.2
- Skills：global 7 + 项目 aimax ~50（工具名已映射）
- 说明见 `11-Reasonix扩展安装与状态.md`

## 最佳实践收尾（2026-08-07 22:40）

- 全局：zh / ask / sandbox enforce / protect_sensitive_files / recovery=pro
- 项目：`reasonix.toml`
- MCP：oceanbase disabled until OB_*
- 文档：`12-Reasonix最佳实践.md`；启动器 `reasonix-wpf`

## 第 1 轮 · 任务包 A 完成（2026-08-07 23:05）

- ✅ `docs/项目全景/modules/CoreInfo-ProcessLogin.md` — 16 条路径证据，SHA1/Hash/Salt/LDAP 逐行分析
- ✅ `06-登录与权限链路.md` — 3.2/3.3/6/9/10 节证据替换与盲区关闭
- ✅ `10-盲区与续写清单.md` — 3 个登录盲区关闭 + 2 个断言验证

## 第 2 轮 · 任务包 B 完成（2026-08-07 23:45）

- ✅ `docs/项目全景/modules/WCF-契约地图.md` — 39 接口 / ~2491 REST 端点，含全部 Service 实现类映射、拦截器链
- ✅ `03-架构分层.md` — WCF 章节扩充，含端点统计与契约地图引用
- ✅ `10-盲区与续写清单.md` — WCF throttling/CRM 入口方法 盲区关闭，任务包 B 标记完成
- 发现：CRM.Wcf/Intefaces 为原始拼写错误；IManagementService 为空接口（代码已废弃）

## 第 3 轮 · 任务包 C 完成（2026-08-08 05:10）

- ✅ `docs/项目全景/modules/DB-项目对比.md` — 5 个 .sqlproj 全量枚举（共 ~4,713 .sql），含 CRMspa/CRMspq 交叉对比（11.8%/17.9% 重合率）、根目录残留鉴定、SSDT vs RedGate 关系、SQL 版本降级路径
- ✅ `05-数据与库.md` — §2.1 精确统计替换（551T/4109SP/463V/129FN），§5 五项目横向对比表 + CRMspa/CRMspq 重合率 + 根目录残留判定，§7 盲区关 4 个
- ✅ `10-盲区与续写清单.md` — 4 个 DB 盲区关闭
- 发现：根目录 CrmDB/ (4 文件) + RollsmaryDB/ (1 文件) 为废弃残留；CRMspa/CRMspq 是独立 CRM SP 集；DB-Source Control 比 Rollex.Db 多 ~50% SP

## 自动循环（进行中）

- **脚本**: `scripts/reasonix-understand-loop.sh`
- **状态**: `docs/项目全景/LOOP-STATE.json`
- **停止条件**: `docs/项目全景/LOOP-CRITERIA.md`（加权 100 + 产物齐 + 质量门）
- **日志**: `docs/项目全景/loop-logs/`
- **模型**: deepseek-pro · 最多 25 轮 · 当前第 6 轮

## 第 4 轮 · 任务包 D 完成（2026-08-08 05:30）

- ✅ `docs/项目全景/modules/SignalR-IM-深潜.md` — 3 Hub 全量 + 24 客户端回调 + 49 QueryName + XMPP/Openfire 协议栈 + 12 ASMX WebMethod + 双 WPF 客户端模块
- ✅ `03-架构分层.md` — 层 4 SignalR + 层 5 IM 全部证据替换，盲区关闭
- ✅ `08-跨切面能力.md` — §5 SignalR + §6 IM 全面重写，盲区汇总关闭 2 项
- ✅ `10-盲区与续写清单.md` — SignalR/IM 盲区关闭，任务包 D 标记完成
- 发现：硬编码 Token `ACS_IM_SERVICE_UJWS6F9KQZ` + 默认密码 `123456`；RabbitMQ 为通知主通道；IM 有 CRM.IM / Share.IM 双客户端共存

## 第 5 轮 · 任务包 E1 完成（2026-08-08）

- ✅ `docs/项目全景/modules/Rolling.md` — 15 章全链路深潜（~700 行 / ~32KB）
  - 一条龙 ROLLCENTERLST/DTL 完整链路 + 16 条门禁 S1–S16
  - 账房转码 COUNTERROLLING 完整链路 + 13 条门禁 C1–C13
  - spa.SetRollingV2 18 阶段状态机 + 11 错误码字典
  - spa.SetRolling vs SetRollingV2 对照 + 佣金入队/消费链（eQueProcs）
  - 台桌请求 PITREQUESTLST 跨库（SUNERP）链路
  - 报表体系 10 个 FunctionCd + SP 全量拆片
  - DICJ/Poker/EastBet 变体路径锚定
  - 排障速查：7 类 45+ 错误码 + 统一判决口诀
  - 演示数据最小集 10 条目标 + VERIFY SQL
- ✅ `04-业务域模块卡.md` — Rolling 模块卡从 ⭐→⭐⭐，证据/文档/风险全面替换
- ✅ `10-盲区与续写清单.md` — Rolling 盲区关闭，任务包 E1 标记完成
- 发现：Rolling 是项目最复杂模块（IRollingService 114 端点 + ~3.5k 行 SP + 8 个模拟文档）；佣金异步入队机制意味着转码成功≠佣金立即可查；DICJ 全局裁剪在客户端内存层滤除所有非 HKD/macau 数据

## 第 6 轮 · 任务包 E2 完成（2026-08-08）

- ✅ `docs/项目全景/modules/Master.md` — 13 章深潜（~29KB / ~700 行）
  - 双线对比：RollsMary.Master（137 .cs，114 WCF 端点） vs CRM.Master（144 .cs，84 WCF 端点）
  - 权限脊柱写链全量：ROLELST→ROLEDTL→SetRole+SetRoleFunction_ByList，含 8 标准 ActionType + RF1–RF10 排障码
  - 登录读链对照：GetRoleFunctionList → LoginInfo → MenuViewModel 完整对照表
  - 用户管理：USRLST/USRDTL 全链路 + 密码规则 + 配置闭环
  - 系统参数：SYSTABLELST 与关键 ItemCode（IS_EASYBET_V2 / SCMv3_API_URL / LDAP_*）
  - 20+ 通用主数据竖井全量枚举（CurrencyRate/Company/Department/Device/AgentCategory/ShiftAuth/ShiftUser/TeamMember 等）
  - CRM.Master 独立线 30+ 子域全量（Hotel/Restaurant/Route/Event/Show/SPA/Airport/Expense/Person/Preference/Shift/Voucher/WorkLog 等）
  - 跨模块混合入口：CounterRolling/RollingCapital/RollingEditRefNo 的 UI 在 Master 但逻辑在 Rolling
  - SP 速查：RollsMary 权限核心 12 SP + CRM Master ~40+ SP
  - 排障判决序 + 演示数据最小集 + VERIFY SQL
- ✅ `04-业务域模块卡.md` — Master 从 ◐→⭐⭐，CRM.Master 从 ○→⭐（双线深潜已含）
- ✅ `10-盲区与续写清单.md` — Master 深潜盲区关闭，任务包 E2 标记完成
- 发现：Master 权限 UI 自身也要授权（RF7 鸡生蛋）；Rolling 的 CounterRolling/RollingCapital/EditRefNo/SpecialSet 的 UI 在 Master 项目内但逻辑走 IRollingService；CRM.Master 复用 RollsMary 权限表但独立管理 CRM 业务主数据（~40+ 专用 SP）

## 第 7 轮 · 任务包 E3 完成（2026-08-08）

- ✅ `docs/项目全景/modules/Settlement.md` — 17 章深潜（~46KB / ~900 行）
  - ISettlementService 146 端点（143 唯一 URI）全量枚举，按 16 功能组分类
  - 佣金设定链（SettleItemSet V1/V2/BPlay/Drink/Other/Outline）8 画面 + 佣金生成闭合链路（SetQueProcs→ExecuteQueProcs→Generate）
  - 出粮管理链（SettleTran Lst/Complex/DICJ/Preview/Instant/Admin/AdditionalFee）7 画面 + ShowType 过滤
  - 即出链（SettleInstant V1/V2/V3/CardSet/CommSet）7 画面，多版本并存
  - IOU 罚息链 6 画面 + 积分调账链 7 画面 + 月结汇率链
  - 酒水设定/其他设定/海外设定链
  - 永利积分/特殊佣金/Poker佣金跨库 SUNERP 4 功能域
  - 队列机制完整闭环：转码→SetQueProcs('SETSETTLEITEMSET')→ExecuteQueProcs→spa.SetSettleItemSetGenerate
  - 数据表 8 族 ~60 表全量枚举（佣金设定/出粮/即出/罚息/积分/月结/SUNERP/队列）
  - SP 速查 8 组 50+ 核心 SP + 20+ util SP 全量枚举
  - 排障三套码：SI1–SI8（设定）+ ST1–ST9（出粮）+ Q1–Q9（队列）
  - 演示数据最小集 12 条 + VERIFY SQL
- ✅ `04-业务域模块卡.md` — Settlement 从 ◐→⭐⭐，证据/文档/风险/依赖全面替换
- ✅ `10-盲区与续写清单.md` — Settlement 深潜盲区关闭，任务包 E3 标记完成
- 发现：Settlement 是佣金生命周期中枢（146 端点，仅次于 Master/IM）；佣金生成是异步的——转码成功≠佣金可查，需队列消费者 ExecuteQueProcs；V1/V2 佣金设定双表共存（V2 去掉 Chip/Play 维度）；即出 V1/V2/V3 三版本并存；SUNERP 跨库管理永利积分+特殊佣金+扑克佣金；出粮与月结分属不同表链（eSettleTran≠eSettleItemSet≠eRollTran）

## 第 8 轮 · 任务包 E4 完成（2026-08-08）

- ✅ `docs/项目全景/modules/Accounting.md` — 14 章深潜（~32KB / ~800 行）
  - 两条竖井严格分离：总账凭证（RollexAcct.Db） vs 业务月结（主库 eSettle\*）
  - IAccountingService 46 端点全量枚举，按 9 功能组分类
  - GlVouCUD 576 行全链路：VouHdr → VouDtl（联动 BalUpdate add/delete）→ VouImage 三步游标
  - BalUpdate 153 行逐行分析：BS/P&L 分支 + add/delete × D/C × NormBal 三层符号规则
  - SetMthEndInfo ~11,635 行核心 SP：CreateRec × TryRun 落表矩阵 + philip01 早退 + pLocationGrp 场过滤
  - 队列异步：SETMTHENDINFO → ApiProcess.SetQueProcsSalaryPDF + DailyTryRunMthEnd SQL Agent
  - RollexAcct.Db 独立会计库：107 .sql（14 spa CUD + 41 spq + 27 表 + 2 视图 + fns 函数）
  - 30 ViewModel 全量枚举（最大 VouDtlVM 88KB，IncomeDtlVM 55KB，CompSalaryDtlVM 53KB）
  - 10 组报表 SP 全量（会计 GetRpt\* + 月结 GetRptMthEnd\* + AccountingSummary\*）
  - 三套排障码：GV1–GV10（凭证）+ BM1–BM16（余额/月结）+ AR1–AR8（报表）+ 统一判决序
  - 演示数据最小集 9 条 + VERIFY SQL
- ✅ `04-业务域模块卡.md` — Accounting 从 ◐→⭐⭐，证据/文档/风险/依赖全面替换
- ✅ `10-盲区与续写清单.md` — Accounting 深潜盲区关闭，任务包 E4 标记完成
- 发现：Accounting 实际横跨两条竖井——总账凭证在独立 RollexAcct.Db 会计库，业务月结在主库（SetMthEndInfo ~11k 行 SP，由 Settlement 模块驱动）；GlVouCUD 联动 BalUpdate 的符号逻辑是 add/delete × D/C × NormBal 三层叠加，极易排错；SetMthEndInfo 是全局最大单体 SP，philip01 硬编码早退；凭证不可自复核；TryRun 和正式数据分表存储（eSettleTran vs eSettleTran_TryRun）

## 严格约束纠偏（2026-08-08）

- 曾误将加权标为 100，而阶段表仍有 Pi&lt;100 → **已回滚为诚实分 70/100**
- 停止条件收紧：见 `LOOP-CRITERIA.md` + `scripts/check-loop-gates.py`
- 第 10 轮任务包 H 完成：P1–P6 全部拉齐到 100；队列/SMS/报表收口；01–09 全文档增强；check-loop-gates.py 通过

## 第 9 轮 · 任务包 E5 完成（2026-08-08）

- ✅ `docs/项目全景/modules/Marker.md` — 14 章深潜（~20KB / ~480 行）
  - IMarkerService 72 端点全量枚举（460行接口），按 11 功能组分类
  - 4 条事实表链全量锚定：eIOUTran（标准贷）→ eSpecialIOUTran（特殊贷F/Y）→ eCreditTran+eCreditTranPreset（批额预设延期）→ eCapitalTran（股本资金）
  - 贷款管理主 SP GetIOUTran_ByCage JOIN 链全量（mAgent×多+mCompany+mCage+mCustomer+eRollingCentre*+mSettlePeriod）
  - 特殊贷 pType F/Y + Site 过滤（mLookup IOUSite，M4 必挂）
  - 批额 9 种信贷种类枚举（A/C/U/S/P/M/L/Y/F）+ 预设额度 CUD 闭环
  - DICJ 变体 2 画面（列表+详情）+ 报表硬滤 HKD（ExRptMarkerReport_DICJ）
  - 报表体系 ~35 SP 全量（GetRptMarker* + CreditControlMarker* 分析/图表族）
  - 电投钱包 TelebetAgentWalletTran 逻辑挂 Marker 下跨 SUNERP
  - 三套排障码：ML1–ML7（贷款列表）+ SM1–SM6（特殊贷）+ CR1–CR5（批额）+ M1–M10（表级字典）+ MD1–MD8（DICJ）
  - 演示数据最小集 9 条 + VERIFY SQL
- ✅ `docs/项目全景/modules/Poker.md` — 15 章深潜（~20KB / ~470 行）
  - IPokerService 41 端点全量枚举 + 6 Insurance 端点注释鉴定（半废弃）
  - SUNERP 双库依赖：主库 ~30 SP（桥接佣金/一条龙） vs SUNERP ~140 SP（主力业务）
  - Poker 中心响应分桶机制（CHIPB→码房/IOU→借贷/RESERVE→预约/CAPITAL→股本/HOLD→持码）
  - 代理出码上下数（PokerAgentRoll）+ SMS 预览/发送
  - 扑克佣金设定闭环：SUNERP 设定 → 主库 spa.SetSettleTranPokerComm 桥接 → 出粮
  - 扑克新闻/Event/Level 主数据全量
  - 5 报表码全量（出码/月结/总数/佣金/班次结存）
  - PokerInfo.cs 1,300 行全部 CUD 方法走 PokerDataContext(SUNERPConnectionString)
  - Insurance 半废弃鉴定（6 端点服务端注释但客户端 VM 仍在 IOC 注册）
  - 扑克排障三套码：PKR1–PKR10（报表）+ 中心判决序 + 佣金判决序
  - 演示数据最小集 10 条 + VERIFY SQL（含 SUNERP 跨库）
- ✅ `04-业务域模块卡.md` — Marker 从 ⭐→⭐⭐，Poker 从 ◐→⭐⭐，证据/文档/风险/依赖全面替换
- ✅ `10-盲区与续写清单.md` — Marker + Poker 深潜盲区关闭，任务包 E5 标记完成
- 发现：Marker 的 SetIOUTran 已废弃（改 TransferCentre 统一资金中心）；特殊贷站点维 mLookup IOUSite 为空则 OsList 全 0（M4 必挂）；DICJ FunctionCd 比较坑（MARKERLST ≠ MARKERLST_DICJ，易走错 CH 路径）；Poker 是唯一明确跨两个独立数据库的模块（主库 + SUNERP）；POKER_ACTIONSHIFTCUT 截更是 CallExeProcs Ext1 非标准报表码；Insurance 模块半废弃（服务端注释但客户端 VM 注册）；PokerAgentRollLstViewModel 文件名含末尾空格

## 第 10 轮 · 任务包 H 完成（2026-08-08）

- ✅ 队列系统全量枚举 → `08-跨切面能力.md` §2.3（51 SetQueProcs + 90 CallExeProcs + 6 直插 Type，含消费者策略 `_runExtFirstProcsType`/`_retryProcsType`）
- ✅ SMS 发送链路与 ~70 类型覆盖 → `08-跨切面能力.md` §3（CRM 短信/生日/VIP/MD 监控/营运等全覆盖）
- ✅ 报表 SP 规模统计 → `08-跨切面能力.md` §4.2（六大模块 SP 规模，含各模块文档交叉引用）
- ✅ 客户端更新完整链路 + SignalR 联动 → `07-配置与部署.md` §5（ApplicationUpdateChecker → UpdateRollsClient → pushRollsMaryVersion）
- ✅ SignalR/IM 部署配置与 WebAPI 拓扑 → `07-配置与部署.md` §8（双 OWIN Service + IM.WebAPI IIS + 30+ WebAPI 拓扑）
- ✅ 术语增强：+10 条核心业务术语 + 8 条系统/配置术语 → `09-术语表.md`（永利积分/截数/罚息/资金中心/预设额度/特殊贷/即出/队列/SSDT/OWIN/XMPP/SASL/ASMX 等）
- ✅ 跨切面盲区关闭：队列 Type 全量 → `08-跨切面能力.md` §2；SMS 类型覆盖 → §3；报表 SP 统计 → §4
- ✅ 部署盲区关闭：SignalR 连接配置 → `07-配置与部署.md` §8；客户端更新流程 → §5；WebAPI 拓扑 → §8
- ✅ 术语盲区关闭：队列 Type 术语、核心业务术语补充 10 条
- ✅ `10-盲区与续写清单.md` — 所有高/中优先级盲区关闭，剩余仅低优先级实现细节
- ✅ `PROGRESS.md` — P1–P6 全部 100%，加权 100/100，质量门全部打勾，摘要区无矛盾
- ✅ `README.md` — 同步完成度 100/100
- ✅ `scripts/check-loop-gates.py` exit 0 — 全部门禁通过
- 发现：eQueProcs Type 无集中枚举定义（VARCHAR(50) 自由字符串），由 spa.SetQueProcs（IF 分支 51 个）+ CallExeProcs（switch case ~90 个）双文件兜底；Rollex.Db 版 SetQueProcs 仅 9 个 Type（缺少 SETSETTLEITEMSET 等核心类型）；`_runExtFirstProcsType` 数组 50+ 个 Type 先扩展后 ProcessQueProcs；`_retryProcsType` 仅 ZONEDAYCUTOFF/RECAL_CHIPTRAN_FOR_INT 可重试

## 第 15 轮 · 任务包 I 完成（2026-08-08）

- ✅ `docs/项目全景/modules/AccessCode-Offline.md` — 32KB / 681 行 / 20 条路径证据
  - ACCESS_CODE 六大入口全量枚举（WPF 注册门禁 / 重置 / Finance 验证码 / 超级验证码 / IVR 密码 / 报表 pIVRPassword）
  - Finance 三层防护分析（Redis 设备绑定 + 验证码文本 + 账户密码）
  - AdminAccessCode 管理旁路发现（ChangeComp/SMSEnquiry/OperateSMSEnquiry）
  - 离线模式 6 分流点全量锚定（LoginViewModel / MenuViewModel.LoadData + OnClickCommand / MainViewModel.OnUpdateFunctionMessage / WCF 端点 / CoreInfo 数据层）
  - `wIsOffline` 状态分析：代码中**无任何写入 true 的路径**——离线模式为预留机制
  - mDomain/AD/LDAP 双线：客户端注释块（§region LDAP, 351行） + 服务端 GetSuncityGrpEmployeeID（1354–1392行）
  - LoadDomain 域检测 + 自动登录（suncity-group/acs）+ OnLoginCommand 域清空逻辑
  - SP 中 `pDomainGuid` 参数已注释确认（`CoreInfo.cs:385`）
  - 6 个安全发现（ACCESS_CODE 明文 / 11111 超级验证码 / wIsOffline 永假 / AdminAccessCode 旁路等）
  - 4 类排障速查 + 数据流总图
- ✅ `06-登录与权限链路.md` — §5 离线分流重写（3 位置 + WCF 端点表） / §6 LDAP 扩充（LoadDomain + OnLoginCommand 域处理） / §7 ACCESS_CODE 重写（六大入口表 + 注册流程 + AdminAccessCode） / §10 盲区关闭 3 项 + 新增 3 项
- ✅ `10-盲区与续写清单.md` — ACCESS_CODE / 离线登录 / mDomain 3 盲区关闭 + 任务包 I 描述
- 发现：ACCESS_CODE 所有入口统一 `#...#` 包裹但明文存储（非哈希）；Finance 存在硬编码 `11111` 超级验证码；`wAdminAccessCode` 来源不明（推测来自 ProcessLoginResult 但无客户端赋值代码）；`wIsOffline` 看似完整的离线分流代码实际上从未被激活
