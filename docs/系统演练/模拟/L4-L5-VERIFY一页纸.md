# L4–L5 真库 VERIFY 一页纸（用户执行）

> **离线 L0–L3 已关闭**（见 `循环日志/STATE.md`、`演习完成报告.md`）。  
> 本页：你方 **SSMS + IIS + 客户端** 可贴回数字的验收顺序。  
> **禁止**在无 COUNT/截图时声称 L4/L5 完成。约束仍：只写 docs、不改业务源码。

---

## 0. 成功定义（回顾 GOAL）

| 级 | 证据 |
|----|------|
| **L4 真连** | 能连 SQL；ProcessLogin/GetLoginInfo 有结果；WCF svc 可开；COUNT 非「未知」 |
| **L5 画面数据** | 登录后 **至少一个** 业务列表非空（转码 / Marker / 码房 / 一条龙…）或明确 E1 空库 |

主因代号（登录与列表脊柱）：

| 码 | 含义 |
|----|------|
| **E0** | 连错库 / 配置端点错 |
| **E1** | 空库 / 无业务行 |
| **E2** | 有人无组织/厅柜挂靠 |
| **E3** | 过滤导致 0 行（日期/公司/状态/线组） |
| **E4** | 登录失败（密码/状态/FailCnt） |

---

## 1. 执行顺序（建议 30–60 分钟）

```text
V1  环境身份          → 恢复后检查清单.sql
V2  登录门禁          → 登录门禁诊断.sql
V3  菜单与班次        → 菜单与班次诊断.sql
V4  开关与样例键      → 业务列表与开关诊断.sql
V5a 结构就绪（干净库优先）→ 结构就绪诊断.sql
V5  分层就绪（结构已齐）→ 数据库分层就绪诊断.sql
V6  IIS/WCF           → 浏览器 CoreService.svc
V7  客户端登录        → UI 现象 + logs（见干净环境-登录路径推演）
V8  业务一画面        → 按目标模块 COUNT / UI
V9  佣金（可选）      → eQueProcs + Queue 服务
```

**干净库期望摘要：** 见 **附录 C**。
每步把 **数字/报错原文** 贴回对话，再判 E0–E4 或模块必挂码（AS/FC/RC/Q/H…）。

---

## 2. SQL 包（路径均在 `docs/系统演练/模拟/`）

| 步 | 文件 | 看什么 |
|----|------|--------|
| V1 | [恢复后检查清单.sql](./恢复后检查清单.sql) | @@SERVERNAME、DB_NAME、表/过程数、mUsr 抽样 |
| V2 | [登录门禁诊断.sql](./登录门禁诊断.sql) | 改 `@pUser`；ACTIVE/FailCnt/期效/线组 |
| V3 | [菜单与班次诊断.sql](./菜单与班次诊断.sql) | RoleFunction MENU、eCompShift |
| V4 | [业务列表与开关诊断.sql](./业务列表与开关诊断.sql) | mSysTable 关键项、公司厅柜样例、mAgent 规模 |
| V5a | [**结构就绪诊断.sql**](./结构就绪诊断.sql) | **干净库优先**：structure_verdict / OBJECT_ID（行 0 也 OK） |
| V5 | [数据库分层就绪诊断.sql](./数据库分层就绪诊断.sql) | 结构已齐后的数据层 L-DB（含 SUNERP） |

### 2.1 业务一画面（V8）快速 COUNT

在 **RollsMary** 库执行（表不存在则记「结构缺」= L2 未完）：

```sql
SELECT @@SERVERNAME AS srv, DB_NAME() AS db;

-- 登录脊柱
SELECT COUNT(*) AS mUsr FROM mUsr WHERE wStatus='ACTIVE';
SELECT COUNT(*) AS mRoleFunction FROM mRoleFunction;  -- 以实际表名为准
SELECT COUNT(*) AS eCompShift FROM eCompShift;

-- 演示数据族（有哪个算哪个）
SELECT COUNT(*) AS mAgent FROM mAgent;
SELECT COUNT(*) AS eRollTran FROM eRollTran;
SELECT COUNT(*) AS eIOUTran FROM eIOUTran;
SELECT COUNT(*) AS eChipTran FROM eChipTran;
SELECT COUNT(*) AS eCapitalTran FROM eCapitalTran;
SELECT COUNT(*) AS eRollingCentre FROM eRollingCentre;
SELECT COUNT(*) AS eSettleItemSet FROM eSettleItemSet;

-- 佣金队列
SELECT wStatus, COUNT(*) AS cnt FROM eQueProcs GROUP BY wStatus;
SELECT TOP 10 RowID, wProcsType, wSpName, wStatus, wCrtDt
FROM eQueProcs WHERE wProcsType='SETSETTLEITEMSET' OR wSpName LIKE '%SettleItemSet%'
ORDER BY wCrtDt DESC;
```

**SUNERP**（Pit / Poker / 班次依赖时）：

```sql
-- 在 SUNERP 库
SELECT @@SERVERNAME, DB_NAME();
-- SELECT COUNT(*) FROM …Pit… / PokerTranCentre…  （表名以现场为准）
```

### 2.2 现象 → 文档

| 你看到 | 打开 |
|--------|------|
| 登录失败 | 技能 ProcessLogin · 模拟 ProcessLogin 一页纸 · **E4** |
| 登上无菜单 | RoleFunction 空菜单一页纸 · **F*** |
| 启动即超时 | 启动预加载 / WCF · GetLoginInfo 哨兵 |
| 转码列表空 | GetRollEnq 字典 · Enquiry 地图 · **R*** / **E3** |
| Marker 空 | Marker 模块地图 · **ML/SM** |
| 码房空 | Agent-码房-Rolling · **FC*** |
| 一条龙空/不能保存 | ROLLCENTERDTL-Pit · **RC/RD*** |
| 佣金查询空 | eQueProcs 对照 · Que 宿主 · **Q/H/G*** |
| 只剩 HKD/无 Hold | DICJ 变体 · **DJ*** |
| 扑克/电投 | DICJ-Poker-EastBet · **PK/EB*** |

---

## 3. IIS / 客户端（V6–V7）

| 检查 | 期望 |
|------|------|
| 浏览器 `http(s)://…/RollsMary.Wcf/Services/CoreService.svc` | 服务页或 wsdl，非 404/500 |
| Web.config configSource / DbConfig | Data Source、Catalog 与 SSMS 同一实例 |
| 客户端 App.config Endpoint | 指向上述 WCF，非死域名 |
| 登录 | 成功进主窗 **或** 明确文案（贴日志） |
| 失败目录 | 客户端 `logs\`、`requestLogs\`；IIS 日志 |

配置细节：`配置双轨-深挖.md` · `架构与搭建全说明书.md` · `开工手册.md`。

---

## 4. L5 最小验收矩阵（勾一个即可）

| 目标画面 | 非空证据 | 主事实 |
|----------|----------|--------|
| 转码 Enquiry | 列表 ≥1 行 | eRollTran* |
| Marker 列表 | 列表 ≥1 行 | eIOUTran / Special |
| 码房 | 可提余额/列表 | eChipTran / eCapitalTran |
| 一条龙列表 | 列表 ≥1 行 | eRollingCentre* |
| 代理摘要 | 主档有人 | mAgent |
| 月结佣金 | 设定有行 | eSettleItemSet + Queue 已消费 |

---

## 5. 环境旁路（常忘）

| 组件 | 何时必须 |
|------|----------|
| **RollsMary.QueueService** | 要佣金自动 Gen（`IsIncludeQueProcs=Y`） |
| **SUNERP 库** | Pit、Poker、部分班次/截更 |
| **DICJ 角色** | 会裁 HKD/macau；不要用主站预期测 DICJ 账号 |

---

## 6. 贴回格式（给 Agent）

```text
### VERIFY
- 步：V2 / V8 …
- 库：@@SERVERNAME=  DB= 
- 关键 COUNT：…
- UI 现象：…
- 日志摘录：（脱敏）
```

Agent 只根据数字判 **E0–E4** 与模块码，并写 docs 检查结果（不改业务源码）。

---

## 7. 附录 A · CallExeProcs 行为

宿主：`RollsMary.Queue` → `ApiProcess.CallExeProcs(GetQueProcsResult)`。

```text
1. 防重：QueProcsDoneList 已含 RowID 则跳过
2. 多数类型先 AddQueProcsDone（防重复消费）
3. 若不在「扩展优先」列表 → ProcessQueProcs = spa.ExecuteQueProcs(RowID)
   （DB 内 EXEC wSpName + wSpParam，成功 Status→C）
4. switch(wProcsType) 再跑 SMS/API/截更等扩展（部分类型先扩展后 SP）
5. ZONEDAYCUTOFF 等可 Retry 5 次
```

**佣金关键：** `SETSETTLEITEMSET` **不在**扩展优先列表 → 直接 `ExecuteQueProcs` → `spa.SetSettleItemSetGenerate`。

详见：`ExecuteQueProcs宿主与SettleItemSetGenerate展开.md` · **全类型表：** [`CallExeProcs-SMS类型表.md`](./CallExeProcs-SMS类型表.md)。

---

## 8. 附录 B · SetQueProcs 入队类型（节选）

`spa.SetQueProcs` 显式分支（不完全等于生产 mQueProcsGroup 配置）：

| 类别 | ProcsType 示例 |
|------|----------------|
| **佣金/结算** | **SETSETTLEITEMSET**, SETTLEGENUPDATE, SETTLEINSTANTSYNCEXP, RECALSETTLEIOUPENALTY… |
| **转码日滚** | RECALROLLTRANDTLFXRATE（及转码 SP 内 RecalRollDay） |
| **同步** | SYOTHGRP |
| **月结** | SETMTHENDINFO |
| **电投/EasyBet SMS** | SCMV3_TELB_* , SCMV3_EASYBET_* , DAILYEASYBETSMS, TELBAGENTDAILYSUMSMS… |
| **截更/API** | ZONEDAYCUTOFF, SCMV3_ACTIONSHIFTCUT_PROCESS, POKER_ACTIONSHIFTCUT_PROCESS |
| **其它 SMS** | HOLDSMS, DAILYEXPSMS, IOUWARN_*, ACCOUNTTYPE_*, INTRODUCEFOLLOWSTAFFSMS… |
| **杂项** | DOCTHUMBNAIL, FOLLOWTIPS, ACCAPPFORM, PROSSCUSTWINLOSSTRANLOG… |

演示 L5 **不必**清全部队列；优先：

1. `SETSETTLEITEMSET` 能变 **C**  
2. `eSettleItemSet` 有代理年月行  

---

## 9. 相关入口

| 文档 |
|------|
| `GOAL.md` · `循环日志/STATE.md` · `演习完成报告.md` |
| `技能/INDEX.md`（症状） |
| `开工手册.md` · `架构与搭建全说明书.md` |
| 模块地图 0021–0028 模拟文档 |

---

## 10. 附录 C · 干净库 / 空行期望（P2）

> 无有数源时：**下列「期望」表示正常，不是脚本坏了。**  
> 推演：`干净环境-登录路径推演.md` · 最小集：`登录最小集与列表最小集对照.md`

| 步 | 干净库期望 | 异常才深入 |
|----|------------|------------|
| V1 | 能连；table_cnt 视是否已部署结构 | 连不上 → E0 |
| V5a | `STRUCT_OK` 或 `STRUCT_OK_SUNERP_WARN`；row_cnt 多为 **0** | FAIL_* → 部署 |
| V2 | mUsr 门禁查询 **0 行** 或无 ACTIVE | 有 ACTIVE 则非纯净 |
| V3–V4 | 菜单/班次 COUNT 多为 **0** | — |
| V7 点登录 | **msgErrLoginFailed**（无用户时） | 若成功 → 意外有数据 |
| V7 预加载 | 可能 **ConnectTimeOut**（无 SYS/SUNERP） | 与点登录文案区分 |
| V8 列表 | **0 行 = E1 预期** | 有行仍 0 → E3 |
| V9 佣金 | eQueProcs 可能空；无 Queue 不 Gen | — |

---

## 11. STOP

- 连续确认 **E1 空库** 且无 bak/有数环境 → **停止改代码**；干净环境以结构 + 推演为准，**不伪造 L5**。  
- 无 VERIFY 数字 → 不宣称 L4/L5。  
