# 全开 API：域名 / 主机 / 账号密码改点清单

> 目标：把 **所有对外 API + 主 WCF + CRM/IM** 指到你的 SQL 与站点。  
> **勿把真实密码提交 git**；本文件只列路径与改什么。  
> 生成依据：仓库内 `Web.config` / `DBConfig*` 扫描（2026-07-27）。

---

## 0. 你要先准备的「统一值」

| 占位符 | 含义 | 示例（勿照抄） |
|--------|------|----------------|
| `{SQL_HOST}` | 数据库主机 | `localhost,1433` 或 `sql.your.domain` |
| `{SQL_USER}` | SQL 登录名 | 专用账号，勿用 sa 上生产 |
| `{SQL_PASS}` | SQL 密码 | 本机保管 |
| `{API_HOST}` | IIS/站点主机 | `api.your.domain` 或 `10.x.x.x` |
| `{WCF_ROOT}` | 主 WCF 根 | `http://{API_HOST}/RollsMary.Wcf/Services/` |
| `{CRM_ROOT}` | CRM WCF 根 | `http://{API_HOST}/CRM.Wcf/Services/` |
| `{IM_ROOT}` | IM 根 | `http://{API_HOST}/IM.WebAPI/...` |

**每个 DbConfig 文件内**：凡 `Data Source=` / `User ID=` / `Password=` / 需要的 `Initial Catalog=` 都改成你的值。  
一套文件里常有 **多条** 连接（主库、报表、SUNERP、CRM…），要 **整文件统一主机策略**，避免半套 Live 半套 UAT。

---

## 1. 数量总览

| 类别 | 约数量 | 说明 |
|------|------:|------|
| 生产向 **API 站点**（非 Tests） | **~30+** | 见 §3 表 |
| 主 **WCF** 环境 DbConfig 套数 | **~10** | 只启用 **1 套** |
| 带 `Password=` 的 config 全仓 | **100+** | 全开 API **不必**全改，只改「要部署的站点」 |
| 单 API 典型 DbConfig 条目 | **2–15 条** | 主机+账号密码每条都要一致 |
| 客户端 Core 端点 | **~20 URL + 4 appSettings** | 全开业务模块时也要改 |

---

## 2. 必做底座（所有 API 的依赖）

全开 API 前，先把「主干」指对，否则各 API 各自为政仍会连旧库。

### 2.1 主 WCF（Core / 业务模块共用）

| # | 文件 | 改什么 |
|---|------|--------|
| 1 | `RollsMary/RollsMary.Wcf/Web.config` | `connectionStrings configSource="…"` **只保留一套未注释** |
| 2 | 被引用的那份，例如 `…/DBConfigForAll.config` | 全部 `Data Source` / `User ID` / `Password` / Catalog（约 **15–26 条**） |
| 3 | （建议）同目录其它 `DBConfigForAllUAT/Live/QAT…` | **可不改**，除非你会切换 configSource |
| 4 | `RollsMary/RollsMary.Data/DBConfigForAll.config`（及 UAT 副本） | 与 Wcf 同一套 SQL（约 **14 条**） |
| 5 | `RollsMary/RollsMary.Data/Properties/Settings.settings` | 设计时默认串；**运行时以 Wcf 加载为准**，建议仍改避免踩坑 |

**Catalog 通常包括：**  
`RollsMary`、`RollexAcct` / `Rollex_Acct`、`RollsMary_Operate` / `Rollex_Operate`、`CRM`、`SUNERP`、`SUNERP_Warehouse`、`RollsMary_Doc`、（可选）`cisco_ivr`、Sync 相关。

### 2.2 CRM WCF + IM（多数「全开」会碰到）

| # | 文件 | 改什么 |
|---|------|--------|
| 6 | `RollsMary/CRM.Wcf/Web.config` | configSource 指向哪套 |
| 7 | `RollsMary/CRM.Wcf/DBConfigForAll.config`（或 UAT/Live） | 主机/账号；Catalog：`CRM`、`RollsMary`、`IM`、`CRM_Doc`… |
| 8 | `RollsMary/IM.WebAPI/Web.config` | 当前为 `DBConfigForAllUAT.config` 等，改指向 |
| 9 | `RollsMary/IM.WebAPI/DBConfigForAll.config` + `DBConfigForAllUAT.config` | `CRM_IM` / `CRM_IM_Doc` 等 |

### 2.3 客户端（全开业务 UI 时）

| # | 文件 | 改什么 |
|---|------|--------|
| 10 | `RollsMary/RollsMary.Core/App.config` | `EndPointAddress` / `CRM_` / `OP_` / `IM_` → `{WCF_ROOT}` 等 |
| 11 | 同上 | 全部 `<endpoint address="http://localhost/...">`（约 **19** 条）→ 你的 `{API_HOST}` |
| 12 | 同上 | `IsAllowTryDomainLogin`：无 LDAP 时建议 `false` |

---

## 3. 各 API 站点：启用文件 + DbConfig（生产向）

**规则：** 打开该项目的 `Web.config` → 看 `connectionStrings configSource` → **只改那一份 DbConfig**（不要改 Web.Debug/Release 里的占位 `ReleaseSQLServer`，除非你真用 transform）。

| API 项目目录 | 当前/典型 configSource | 主要 Catalog（历史） | 优先改的文件 |
|--------------|------------------------|----------------------|--------------|
| **RollsMary.WebAPI.BTM** | `DbConfigForAPIBTM.config` | RollsMary | 该 DbConfig |
| **RollsMary.WebAPI.CER** | `DbConfigForAPICER.config` | RollsMary | 同上 |
| **RollsMary.WebAPI.CISCO** | `DBConfigForAPICISCO.config` | RollsMary, SUNERP | + 可选 `_UAT` |
| **RollsMary.WebAPI.CRM** | `DbConfigForAPICRM.config` | RollsMary, RollsMary_Doc | 同上 |
| **RollsMary.WebAPI.CRMDB** | `DbConfigForAPICRMDB.config` | RollsMary, SUNERP | 同上 |
| **RollsMary.WebAPI.EMI** | `DbConfigForAPIEMI.config` | RollsMary | 同上 |
| **RollsMary.WebAPI.Finance** | `DBConfigForApiFinance.config` | RollsMary, Doc, SUNERP | + Local/QAT/UAT 副本若切换 |
| **RollsMary.WebAPI.IPAD** | `DBConfigForAPIIPAD.config` | RollsMary, Doc | 同上 |
| **RollsMary.WebAPI.LIMO** | `DbConfigForAPILIMO.config` | RollsMary | 同上 |
| **RollsMary.WebAPI.OP** | `DbConfigForAPIOP.config` | RollsMary, CRM, SUNERP | 同上 |
| **RollsMary.WebAPI.OpAPI** | `DBConfigForAPIOpAPI.config` | RollsMary, Doc | 同上 |
| **RollsMary.WebAPI.POKER** | `DBConfigForAPIPOKER.config` | RollsMary, SUNERP | 同上 |
| **RollsMary.WebAPI.RoliPad** | `DbConfigForApiRoliPad.config` | RollsMary | 同上 |
| **RollsMary.WebAPI.SC** | `DbConfigForAPISC.config` | RollsMary, CRM, SUNERP, Sync, Doc | 同上 |
| **RollsMary.WebAPI.SMS** | `DBConfigForAPISMS.config` | RollsMary | 同上 |
| **RollsMary.WebAPI.SUN** | `DbConfigForApiSUN.config` | RollsMary, SUNERP, IM, Doc | + Copy 文件可忽略 |
| **RollsMary.WebAPI.SUNKitchen** | `DBConfigForApiSUNKitchen.config` | RollsMary | 同上 |
| **RollsMary.WebAPI.TG** | `DbConfigForAPITG.config` | RollsMary, Doc | 同上 |
| **RollsMary.WebAPI.UE** | `DBConfigForAPIUE.config` | RollsMary | 同上 |
| **RollsMary.WebAPI.UO** | `DbConfigForAPIUO.config` | RollsMary, Doc | 同上 |
| **RollsMary.WebAPI.YEALINK** | `DBConfigForAPIYEALINK.config` | RollsMary | 同上 |
| **Rollsmary.WebAPI.Route** | `DBConfigForApiRoute.config` | SUNERP | 同上 |
| **RollsMary.WebAPI.BNU** | （多写在 Web.config） | RollsMary | `Web.config` 内连接串 |
| **RollsMary.WebAPI.SCM** | （多写在 Web.config） | RollsMary, SUNERP | `Web.config` |
| **Rollsmary.WebAPI.Lyncson** | （多写在 Web.config） | RollsMary | `Web.config` |
| **RollsMary.WebAPI.OPDB** | 指向 `DbConfigForAll.config`（需自备/对齐） | 视文件 | 对齐主库策略 |
| **RollsMary.WebAPI.OpWS / OpCentralBid** | 多为占位 | — | 部署时再填 |
| **RollsMary.SignalR** | `DbConfigForAll.config` | RollsMary, SUNERP, Operate | SignalR 用则改 |
| **QueryBuilder** | Web.config 内联 | SunCRM 等 | 可选工具站 |
| **SupportTools** | Web.config 内联 | 多库 | 运维工具，可选 |
| **FaceProcess.WebAPI** | 占位 ReleaseSQLServer | — | 独立子系统 |

**测试项目** `RollsMary.Tests/RollsMary.WebAPI.*.Tests`：各有一套 `DBConfigForAll*.config`，**跑单测时再改**；生产全开 API **可跳过**。

### 粗算「全开生产 API」要改的文件数

```text
底座：  Wcf 1 套 + Data 1 套 + CRM 1 套 + IM 1 套     ≈ 4–6 文件
API：   上表约 22–28 个 DbConfig（每 API 启用 1 份）   ≈ 25 文件
客户端：Core App.config                                  ≈ 1 文件
────────────────────────────────────────────────
合计：约 30–35 个「启用中」配置文件
（不是 100+ 全仓文件；历史 UAT/Live 副本可不碰）
```

每个 DbConfig 内再 × **2～15 条** 连接串上的主机/密码 → **约 100–200 处键值** 要替换（可用脚本批量，见 §5）。

---

## 4. IIS / 站点「域名」（HTTP）

每个 API 站点发布后，对外 URL 主机 = `{API_HOST}`：

| 站点示例 | 典型路径 |
|----------|----------|
| 主 WCF | `/RollsMary.Wcf/Services/*.svc` |
| CRM WCF | `/CRM.Wcf/Services/` |
| IM | `/IM.WebAPI/` |
| 各 WebAPI | `/RollsMary.WebAPI.XXX/`（以你 IIS 应用程序名为准） |

调用方（App、第三方、Core）里的 **base URL** 都要改到 `{API_HOST}`，不仅是 SQL。

**AD 登录域**（`IsAllowTryDomainLogin` / LDAP）与 SQL 主机无关，全开 API 时建议单独决策。

---

## 5. 批量改法（推荐）

在 **已备份** 且 **不会提交 git** 的本机副本上：

```bash
# 示例：只处理「要部署」的目录列表（请改成你的列表）
# 替换 SQL 主机 / 用户 / 密码 —— 先 dry-run 再写回

cd /path/to/rollsmary-wpf

# 1) 列出将动到的启用 DbConfig
ls RollsMary/RollsMary.Wcf/DBConfigForAll.config \
   RollsMary/CRM.Wcf/DBConfigForAll.config \
   RollsMary/IM.WebAPI/DBConfigForAll*.config \
   RollsMary/RollsMary.WebAPI.*/DBConfig*.config \
   RollsMary/RollsMary.WebAPI.*/DbConfig*.config \
   2>/dev/null

# 2) 用编辑器或 sed 统一替换（示例占位）
# OLD_HOST → {SQL_HOST}
# 旧 User ID → {SQL_USER}
# 旧 Password=*** → Password={SQL_PASS}
```

改完自检：

```bash
# 不应再出现旧生产主机（按你环境改关键字）
rg -n "ACS-SQL17|v2-db01|192\.168\.1\.22|gz-sql08" \
  RollsMary/RollsMary.Wcf/DBConfigForAll.config \
  RollsMary/RollsMary.WebAPI.*/DBConfig*.config \
  RollsMary/RollsMary.WebAPI.*/DbConfig*.config \
  2>/dev/null | head

# 刷新连接矩阵（密码打码）
docs/系统演练/工具/扫描连接配置.sh
```

---

## 6. 部署与验收顺序（全开）

```text
1. SQL：主库 + 附属库（SUNERP/CRM/Operate/Acct/Sync…）可连
2. 改底座 Wcf + Data + CRM + IM 的 DbConfig
3. 改每一个要上线的 WebAPI 的「启用」DbConfig
4. IIS 建立应用程序池 / 站点（net46）
5. 改 Core 端点（若还要桌面全开）
6. 健康检查：
   - 浏览器打开各 *.svc / API 根
   - 任意 API 打一枪读接口（视项目）
   - 主库：docs/系统演练/模拟/数据库缺口检查.sql
```

---

## 7. 按优先级分期（务实）

| 阶段 | 打开什么 | 约改配置文件 |
|------|----------|-------------|
| **P0 能登录桌面** | Wcf + Data + Core | 3–5 |
| **P1 核心 API** | SUN, SC, SMS, Finance, OP, CRM | +6–8 |
| **P2 移动/渠道** | IPAD, RoliPad, BTM, LIMO, TG… | +10 |
| **P3 边缘** | YEALINK, CER, UE, Route, CISCO, Poker… | +其余 |
| **测试** | `*.Tests` | 可最后或永不 |

「全开」= P0+P1+P2+P3；不必一次改 Tests。

---

## 8. 相关文档

| 文档 | 用途 |
|------|------|
| `清单/连接配置矩阵-完整.tsv` | 全仓连接串清单（打码） |
| `模拟/配置双轨-深挖.md` | Endpoint vs DbConfig vs Settings |
| `架构与搭建全说明书.md` §4–5 | IIS/连接 |
| `技能/编译与IIS运行时.md` | Windows 发布 |

---

## 一句话

- **全开 API ≈ 改约 30 个「启用中」配置文件**（底座 4–6 + 各 API 一份 DbConfig + Core）。  
- **不是**改仓库里全部 100+ 带密码文件。  
- 每文件内 **所有连接串** 的主机/账号/密码都要对齐你的 SQL。  

需要的话可以再出一份「仅文件路径列表」（一行一个路径）方便脚本 `xargs` 批量替换。
