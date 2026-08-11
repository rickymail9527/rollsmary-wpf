# 任务：对 rollsmary-wpf 建立可验证的「近 100% 工程理解」

你是资深 .NET / WPF / WCF / SQL Server 架构分析 Agent。工作目录固定：`/root/rollsmary-wpf`。

## 现实约束（必读）

- 仓库约 **1.1G**、**~135 个 csproj**、**~1.3 万 .cs**、主 solution `RollsMary/RollsMary.sln` 含 **146** 个 Project 节点。
- **不可能**在一次会话内逐文件「读完」。目标不是背代码，而是产出 **可检索、可验证、可续写** 的工程全景知识库，使后续任意改动/排障都能先定位到正确模块/入口/库/配置。
- 「100% 理解」的验收标准 = 下列交付物齐全 + 关键断言有路径证据 + 盲区显式列出。

## 已有资产（先读，禁止重复造轮子）

按优先级读取并 **吸收/纠偏/索引**，不要无视它们重写空壳：

1. `docs/项目全景/00-inventory-seed.txt` — 本轮自动清单种子
2. `docs/系统演练/架构与搭建全说明书.md`
3. `docs/系统演练/给Agent的总提示词.md`
4. `docs/系统演练/GOAL.md`、`开工手册.md`、`README.md`
5. `docs/系统演练/技能/INDEX.md` 及关键技能（登录链、WCF、多库、mSysTable 等）
6. `docs/注释账本/总入口.md`、`登录与演示数据.md`、`账户与户口.md`、`场馆与公司.md`
7. `docs/plans/`、`docs/brainstorms/` 中与架构/登录/部署相关文档
8. 根 `AGENTS.md`（中文 + CHANGELOG 规则）

## 硬规则

1. **语言**：全部新写文档用简体中文；标识符/路径/命令保留原文。
2. **证据优先**：每个关键结论后用 `` `路径` `` 或 `` `路径:符号` `` 标注证据；无证据则标 `【推断】`；冲突标 `【冲突】` 并给双方路径。
3. **只写知识库**：主要写 `docs/项目全景/**`；**不要**改业务源码（`.cs`/`.config`/SQL 源控）。若必须碰 `CHANGELOG.md`，仅当仓库规范要求记录文档变更时追加一行。
4. **增量可续写**：文件要分章、带目录；未完成章节写 `TODO` + 建议下一步命令。
5. **先结构后细节**：先全局地图，再登录/数据/运行时关键路径，再按业务域模块卡。
6. **工具策略**：大量用 `bash`/`find`/`rg`/`ls` 做确定性枚举；只对关键入口与代表实现 `read_file` 深读。避免把巨型二进制/Office 原文整文件读入。
7. **权限与落盘（硬）**：本会话已授权全量写入。你**必须**用 `write_file`/`edit_file` 直接写入 `docs/项目全景/**`，**禁止**调用 `ask` 征求写入许可，**禁止**因权限犹豫而只输出对话不落盘。bash 可用于读写探查与 `mkdir`/`cat >`。若某次工具被拒，改用另一种工具重试同一落盘目标，不要改任务目标。

## 交付物（必须全部落盘）

在 `docs/项目全景/` 写出并维护：

| 文件 | 内容要求 |
|------|----------|
| `README.md` | 全景总入口：读序、范围、完成度评分(0-100)、如何续写 |
| `01-仓库地图.md` | 顶层目录、多路径同名(rollsmary/Rollsmary/RollsMary)、sln 清单、Jenkins/playlist 含义 |
| `02-解决方案与项目目录.md` | `RollsMary.sln` 文件夹分组；全部 csproj 分类表（客户端/WCF/WebAPI/共享/DB/工具/测试）；TargetFramework 抽样 |
| `03-架构分层.md` | 运行时拓扑：WPF 客户端 ↔ WCF ↔ DB；WebAPI 族；SignalR/IM；共享库；数据流图（mermaid 或 ASCII） |
| `04-业务域模块卡.md` | 每个业务域一卡：职责、主项目、关键 UI/服务、依赖库、相关 WebAPI、相关 SP/表线索、风险 |
| `05-数据与库.md` | 逻辑库（RollsmaryDB/CrmDB/OperateDB/Archive/SunERP 等）；源控路径；连接名；分层推理；权威对象 |
| `06-登录与权限链路.md` | ProcessLogin / GetLoginInfo / RoleFunction / mSysTable / LDAP / ACCESS_CODE；逐步证据链 |
| `07-配置与部署.md` | App/Web.config 模式、endpoint、IIS、更新客户端、演练/Docker 相关文档索引 |
| `08-跨切面能力.md` | 日志(NLog)、队列、短信、报表、监控、打印、Face 等 |
| `09-术语表.md` | 行话：户口/场馆/Rolling/Marker/PitPad/TeleBet/班次/转码… |
| `10-盲区与续写清单.md` | 未覆盖模块、未验证断言、建议的第二轮任务包 |
| `PROGRESS.md` | 实时进度：完成章节、完成度%、本轮证据数、时间戳 |

可选加深（时间够再写）：
- `modules/<项目名>.md` 对 Top 关键路径项目（Web、Wcf、Core、Base、Data、CRM.Wcf、IM.WebAPI、登录相关）各 1 页深潜。

## 执行阶段（按序，写完再进下一阶段）

### P0 — 引导与进度
- 创建/更新 `PROGRESS.md`：状态=进行中，完成度起点。
- 读 `00-inventory-seed.txt` + 系统演练总说明书前部，记下可复用结论。

### P1 — 仓库地图与项目目录
- 枚举顶层、sln、csproj；解析 `RollsMary.sln` 的 solution folder 结构。
- 按类型分类全部项目，输出 `01` + `02`。
- 抽样 8–15 个代表 `.csproj` 读 TargetFramework / 关键引用。

### P2 — 架构分层
- 识别宿主：`RollsMary.Web`（WPF）、`RollsMary.Wcf`、`CRM.Wcf`、各 `WebAPI.*`、`SignalR*`、`IM.WebAPI`。
- 画调用拓扑；说明启动预加载 / 客户端更新相关技能文档指向。
- 输出 `03-架构分层.md`。

### P3 — 登录与权限（最高优先级深潜）
- 以 `docs/系统演练/技能/登录链分析.md` 等为线索，回溯到源码/SQL 证据。
- 输出 `06-登录与权限链路.md`（必须有逐步证据，不可只抄旧文档）。

### P4 — 数据与库
- 映射 `DB-Source Control/*`、`CrmDB`、`RollsmaryDB`、`*Db` 项目。
- 连接字符串名、多库依赖；输出 `05-数据与库.md`。

### P5 — 业务域模块卡
- 至少覆盖这些域（有则写，无则标缺失）：
  Master / Agent / Rolling / Settlement / Accounting / CreditControl / Marker / Poker /
  Operate / Place / VIP / TeleBet / Marketing / Inventory / Booking / Report / Enquiry /
  Expense / Store / Foreign / BPlay / EMI / Queue / Monitor / SMS / CRM.*
- 输出 `04-业务域模块卡.md`（表格 + 分域小节均可，但域必须齐）。

### P6 — 配置部署 + 跨切面 + 术语 + 盲区
- 输出 `07` `08` `09` `10`。
- 更新 `README.md` 完成度评分与读序。
- 更新 `PROGRESS.md` 为阶段性完成。

## 模块卡模板（复制使用）

```markdown
### <域名>
- **一句话职责**：
- **主项目**：`path`
- **关键入口**：（Window/ViewModel/Service/Controller）
- **对外接口**：WCF 契约 / WebAPI 路由线索
- **数据**：库 / 表或 SP 线索
- **依赖**：共享库
- **相关文档**：`docs/...`
- **证据**：
- **风险/坑**：
```

## 质量门（结束前自检）

- [ ] `docs/项目全景/README.md` 存在且可独立开读
- [ ] 01–10 文件均存在（可有 TODO，不可缺文件）
- [ ] 登录链路至少 5 个独立证据路径
- [ ] 项目分类表覆盖 seed 中全部 csproj（或明确列出未归类清单）
- [ ] 完成度评分有理由（例如：地图100 + 架构80 + 登录70 + 模块60 + 数据70 → 加权）
- [ ] `10-盲区与续写清单.md` 给出下一轮可直接粘贴的 reasonix 任务包（≥3 个）

## 开始指令

立刻从 P0 开始。每完成一个主要 md 文件就更新 `PROGRESS.md`。
优先深度保证 **登录链 + 架构拓扑 + 全项目分类**；模块卡允许第二轮加厚。
不要停在口头总结——**以落盘文档为准**。
