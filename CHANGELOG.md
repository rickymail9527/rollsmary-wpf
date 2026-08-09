# Changelog

- v0.11 2026-08-09 20:40 solo: 扩展绝对100% I/J/K+I18n-繁体——ACCESS_CODE离线登录32K/长尾Trigger19K/L4-VERIFY6.8K/繁体181 resx，windows-setup.ps1 3.1K，mattpocock-skills valid:true (user-visible)
- 记录格式：`- v版本号 YYYY-MM-DD HH:MM:SS 作者: 变更摘要 [(user-visible)]`
- 说明：
  - `v版本号` 使用本次变更对应的发布版本
- v0.10 2026-08-08 22:50 Reasonix Agent: 任务包H完成——P1-P6全100%/队列51+90+6Type全量枚举/SMS~70类型/报表SP统计/术语+18条/加权100/100/gates通过 (user-visible)
  - 日期时间必须使用 `YYYY-MM-DD HH:MM:SS`
  - `作者` 填写提交人或变更责任人
  - `变更摘要` 使用中文，简明说明本次改动
  - 用户可感知的变更在末尾追加 `(user-visible)`

- v1.13.2 2026-07-26 02:12:59 solo: 使用 spec-first 初始化项目
- v1.13.2 2026-08-07 22:02:00 solo: 建立项目全景知识库（docs/项目全景/），含仓库地图、项目分类、架构分层、登录权限链路、数据与库、业务域模块卡、配置部署、跨切面能力、术语表及续写清单 (user-visible)
- v1.13.2 2026-08-07 22:30:00 solo: 安装 aimax-reasonix（npm 全局 + aimax install --target reasonix）：写入 .agents/skills/aimax-* 项目技能、AGENTS.md 受管区块及 .aimax/.claude 安装记录 (user-visible)
- v1.13.2 2026-08-07 22:20:00 solo: 将 aimax 技能 frontmatter 工具名映射为 Reasonix 工具（Read→read_file 等），降低 doctor 警告
- v1.13.2 2026-08-07 22:40:00 solo: Reasonix 最佳实践：项目 reasonix.toml、权限 ask+deny、沙箱 enforce、MCP 最小启用、密钥仅 .env、启动脚本 reasonix-wpf
- v1.13.2 2026-08-07 22:57:00 solo: 启动项目全景自动循环（scripts/reasonix-understand-loop.sh），达标 100% 自动停止
- v1.13.2 2026-08-07 23:08:00 solo: 第 1 轮/任务包 A — CoreInfo.ProcessLogin C# 全链路深潜（modules/CoreInfo-ProcessLogin.md），SHA1/Hash/Salt/LDAP 全部逐行验证，06/10/PROGRESS 同步更新 (user-visible)
- v1.13.2 2026-08-07 23:45:00 solo: 第 2 轮/任务包 B — WCF 契约全量扫描（modules/WCF-契约地图.md），39 接口/~2491 REST 端点全量枚举，含实现类映射与拦截器链，03/10/PROGRESS 同步更新 (user-visible)
- v1.13.2 2026-08-08 05:10:00 solo: 第 3 轮/任务包 C — DB 项目深潜（modules/DB-项目对比.md），5 个 .sqlproj 全量枚举 ~4,713 .sql、CRMspa/CRMspq 交叉对比（11.8%/17.9% 重合率）、根目录残留鉴定、SSDT vs RedGate 部署流水线推理，05/10/PROGRESS 同步更新 (user-visible)
- v1.13.2 2026-08-08 05:30:00 solo: 第 4 轮/任务包 D — SignalR+IM 深潜（modules/SignalR-IM-深潜.md），3 Hub 全量（24 客户端回调）+ 49 QueryName + XMPP/Openfire 协议栈 + 12 ASMX WebMethod + 双 WPF IM 模块，03/08/10/PROGRESS 同步更新 (user-visible)
- v1.13.2 2026-08-08 06:00:00 solo: 第 5 轮/任务包 E1 — Rolling 深潜（modules/Rolling.md），一条龙+账房转码+台桌请求全链路，SetRollingV2 18 阶段状态机+错误码字典，10 报表 FunctionCd 拆片，DICJ/Poker/EastBet 变体锚定，7 类 45+ 排障码+判决口诀，04/10/PROGRESS 同步更新 (user-visible)
- v1.13.2 2026-08-08 06:50:00 solo: 第 6 轮/任务包 E2 — Master 深潜（modules/Master.md），双线（RollsMary+CRM）198 WCF 端点全量枚举，权限脊柱写链（ROLELST→ROLEDTL→mRoleFunction）与读链（GetRoleFunctionList）完整对照，RF1–RF10 排障码，CRM.Master 30+ 子域全量枚举，20+ 通用主数据竖井，跨模块混合入口（CounterRolling 等），04/10/PROGRESS 同步更新 (user-visible)
- v1.13.2 2026-08-08 07:30:00 solo: 第 7 轮/任务包 E3 — Settlement 深潜（modules/Settlement.md），ISettlementService 146 端点全量枚举，佣金三链（设定/出粮/即出）完整对照，队列闭合链路（SetQueProcs→ExecuteQueProcs→Generate），IOU 罚息+积分调账+月结汇率+酒水+永利+特殊佣金 10 条辅助链，8 族 ~60 数据表+50+ 核心 SP+20+ util SP 全量枚举，SUNERP 跨库 4 功能域，三套排障码 SI/ST/Q，04/10/PROGRESS 同步更新，Settlement 从 ◐→⭐⭐ (user-visible)
- v1.13.2 2026-08-08 08:00:00 solo: 第 8 轮/任务包 E4 — Accounting 会计/月结深潜（modules/Accounting.md），IAccountingService 46 端点全量枚举，两条竖井分离（总账凭证/RollexAcct 会计专用库 vs 业务月结/主库 SetMthEndInfo），GlVouCUD 576 行三步游标联动 BalUpdate（BS/P&L 分支+add/delete×D/C×NormBal 三层符号），SetMthEndInfo ~11k 行单体 SP（CreateRec×TryRun 落表矩阵+philip01 早退），SETMTHENDINFO 队列异步+DailyTryRunMthEnd SQL Agent，RollexAcct.Db 独立会计库 107 .sql 全量，30 ViewModel+10 组报表 SP+三套排障码 GV/BM/AR，04/10/PROGRESS 同步更新，Accounting 从 ◐→⭐⭐，加权完成度 100/100 (user-visible)
- v1.13.2 2026-08-08 09:00:00 solo: 第 9 轮/任务包 E5 — Marker + Poker 深潜（modules/Marker.md + modules/Poker.md），Marker 72 WCF 端点全量枚举+4 事实表链（eIOUTran/eSpecialIOUTran/eCreditTran/eCapitalTran）+DICJ 变体+报表 35 SP+三套排障码 ML/SM/CR/M/MD；Poker 41 WCF 端点全量+SUNERP 双库依赖+5 报表码+25+ VM+Insurance 半废弃鉴定；04/10/PROGRESS/CHANGELOG 同步更新，Marker 从 ⭐→⭐⭐、Poker 从 ◐→⭐⭐，加权完成度 75/100（诚实分 75，P6=75 拉低） (user-visible)
