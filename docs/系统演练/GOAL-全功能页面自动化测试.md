# GOAL：自动化完成 RollsMary **全部功能页面**测试

> **日期**：2026-08-09  
> **环境**：Windows 客户端 + IIS WCF + Linux Docker SQL（演练库）  
> **前置**：L4/L5 服务层已通（`VERIFY-Windows-L4-L5.md` · `VERIFY-Drill-CLI-AutoLogin.md`）  
> **菜单清单**：`清单/全菜单页-FunctionCd清单.md`（**101** 个 MENU，来自 `mFunction`）  
> **上级总规划（分析/升级/CI）**：`docs/plans/2026-08-09-深度分析与分阶段执行总规划.md`  
> **与总规划对齐**：`docs/plans/2026-08-09-总规划与演练轨对齐.md`（启动链反射装载 ≠ 仅 WCF pages）

---

## 1. 一句话目标

对演示账号 **admin / Comp 10** 可见的 **每一个功能页面（MENU FunctionCd）**，用自动化跑完：

```text
能进 → 能搜/能开列表 → 有数据或可解释为空 → 证据落盘
```

不宣称生产写路径；默认 **只读**（SEARCH/VIEW/列表打开），写操作（INSERT/EDIT/DELETE）仅在白名单演练页且带事务回滚或演示数据隔离时执行。

---

## 2. 硬约束

| 允许 | 禁止 |
|------|------|
| 扩展 `tools/RollsMary.Drill.Cli`、`docs/系统演练/工具/**` | 无证据勾「页面通过」 |
| WCF 契约级探测 + SQL 对照 | 改生产密钥提交 git |
| GUI 自动登录 + UI 自动化（RDP 会话） | 对正式业务表乱写不可逆数据 |
| 结果写入 `docs/系统演练/循环日志/PAGE-TEST-*.md` 与 `清单/page-results/**` | 跳过失败项却抬高总进度 |
| 修复 **演练库** 结构/种子/SP 缺失（有 VERIFY） | 为绿而关掉权限/跳过 Comp 过滤却不记原因 |

**账号（演练）**

| 键 | 值 |
|----|-----|
| 用户 | `admin` |
| 密码 | `Demo@123` |
| Comp | `10` |
| Cage | `1000000001` |
| CLI | `C:\src\RollsMary.Drill.Cli.exe` |
| GUI | `DrillAutoLogin=true` 的 `RollsMary.Core.exe` |
| WCF | `http://localhost/RollsMary.Wcf/Services/` |

---

## 3. 「页面测试通过」定义（四级）

对每个 `FunctionCd`（MENU）记录最高达到级别：

| 级别 | 含义 | 自动化手段 | 证据 |
|------|------|------------|------|
| **P-SKIP** | 本轮不做（无权限/废弃/外线依赖） | 清单标注原因 | 一行说明 |
| **P-0 可解析** | FunctionCd → View/VM/WCF 契约可映射 | 源码扫描 + mFunction.wNamespace | 路径表 |
| **P-1 契约可达** | 对应列表 WCF 调用返回 `msg=OK`（允许 count=0） | Drill.Cli / channel 反射 | JSON/log 行 |
| **P-2 有数据** | 列表 count≥1 **或** SQL 探针证明库内有行且过滤可解释 | WCF + sqlcmd | count + 过滤条件 |
| **P-3 页面可开** | GUI 打开该菜单无未处理异常（可空列表） | UI 自动化 / 自动登录后发菜单命令 | 截图或窗口标题 log |
| **P-4 主路径可点** | 搜索/刷新/打开详情（只读）无崩溃 | UI 自动化 | 步骤 log |

**GOAL 完成门槛（默认）**

```text
全部 MENU：
  · ≥95% 达到 P-0
  · 管理员 RoleFunction 内 MENU：≥90% 达到 P-1
  · P0 业务域（Agent/Rolling/Marker/Store/Settlement）：≥80% 达到 P-2
  · 有 RDP 时：P0 域 ≥50% 达到 P-3
失败项 100% 有分类（见 §6）
```

---

## 4. 测试范围分层

### 4.1 页库来源（权威顺序）

1. **DB**：`mFunction` WHERE `wStatus='A' AND wActionType='MENU'` → 当前 **101**  
2. **权限**：`GetRoleFunctionList(admin)` / `mRoleFunction` 实际可见子集  
3. **UI 注册**：`ViewModelLocator` + `wNamespace` 类型是否存在  
4. **WCF 地图**：`docs/项目全景/modules/WCF-契约地图.md` + 各 `I*Service.cs`

### 4.2 优先级（P0→P3）

| 批次 | 模块 | 代表 FunctionCd | 目标级别 |
|------|------|-----------------|----------|
| **B0 基建** | Core 登录/公司/菜单 RF | UserLogin · GetCompany · GetRoleFunctionList | P-2 |
| **B1 P0** | Agent · Rolling · Marker · Store · Settlement | AGENTLST · ROLLCENTERLST · MARKERLST · CHIPTRAN_* · 佣金/出粮列表 | P-2～P-3 |
| **B2 P1** | Master · Enquiry · Expense · CreditControl | COMPANYLST · 各类 ENQUIRY · EXPTRANLST | P-1～P-2 |
| **B3 P2** | BPlay · Foreign · Place · Operate · Others | BPLAY_LST · FOREIGN* · … | P-1 |
| **B4 P3** | Report / REPORTGRP | 报表菜单 | P-0～P-1（出 PDF/HTML 可选） |
| **B5 写路径（可选）** | 白名单 INSERT 演示 | 仅演示种子回滚场景 | 单独开关 `ALLOW_WRITE=1` |

### 4.3 明确 Non-goals

- 不做：全量 800+ ActionType（SEARCH/EDIT…）穷举点击  
- 不做：CRM 全线 30+ 子域（除非 MENU 在本库 mFunction 且 RF 可见）  
- 不做：正式 `SetRolling*` / 生产资金状态机完整回归  
- 不做：无 WCF 的纯本地假数据 UI  

---

## 5. 自动化架构

```text
                    ┌─────────────────────────┐
                    │  Orchestrator (本 GOAL)  │
                    │  page-test-runner        │
                    └───────────┬─────────────┘
           ┌────────────────────┼────────────────────┐
           ▼                    ▼                    ▼
   ┌───────────────┐   ┌────────────────┐   ┌─────────────────┐
   │ A. Inventory  │   │ B. Contract    │   │ C. UI (optional) │
   │ mFunction     │   │ WCF GZip CLI   │   │ Core AutoLogin  │
   │ RoleFunction  │   │ Drill.Cli      │   │ FlaUI / 菜单命令 │
   │ Namespace map │   │ 每页→主 List  API│   │ 截图 + 异常 log  │
   └───────────────┘   └────────────────┘   └─────────────────┘
           │                    │                    │
           └────────────────────┼────────────────────┘
                                ▼
                    ┌─────────────────────────┐
                    │  Results + 分类 + 进度   │
                    │  清单/page-results/      │
                    │  VERIFY-PAGE-TEST-*.md  │
                    └─────────────────────────┘
```

### 5.1 工具落点（实现清单）

| 工具 | 路径 | 职责 |
|------|------|------|
| **菜单导出** | `工具/导出菜单FunctionCd.py` | sqlcmd → 清单 markdown/json |
| **页→API 映射表** | `清单/page-api-map.json` | FunctionCd → {service, method, defaultRt} |
| **契约 runner** | 扩展 `RollsMary.Drill.Cli`：`pages` / `page <cd>` | 按映射表批量调 WCF |
| **SQL 探针** | `工具/page-sql-probe.py` | 映射表上的 count SQL |
| **UI runner** | `工具/page-ui-runner.ps1`（Windows） | 自动登录后按菜单打开 |
| **汇总** | `工具/page-test-summary.py` | 生成 VERIFY + 进度条 |

### 5.2 CLI 命令约定（扩展目标）

```bat
:: 导出当前库菜单
RollsMary.Drill.Cli.exe inventory --out C:\src\page-inventory.json

:: 单页
RollsMary.Drill.Cli.exe page AGENTLST
RollsMary.Drill.Cli.exe page MARKERLST --comp 10

:: 全量契约层（P-1）
RollsMary.Drill.Cli.exe pages --tier contract --parallel 4

:: 仅 P0 模块且要求有数据（P-2）
RollsMary.Drill.Cli.exe pages --tier data --modules Agent,Rolling,Marker,Store,Settlement

:: 汇总
RollsMary.Drill.Cli.exe pages --report C:\src\page-report.json
```

---

## 6. 失败分类（必须落库）

| 码 | 含义 | 处理策略 |
|----|------|----------|
| **E0** | WCF/网络/绑定失败 | 修 IIS/DbConfig，阻塞全库 |
| **E1** | 登录/权限 RF 无此 MENU | P-SKIP 或补 mRoleFunction |
| **E2** | 映射缺失（无 API/无 View） | 补 page-api-map 或标废弃 |
| **E3** | SP/列/对象不存在（schema 漂移） | 演练库补结构或记天花板 |
| **E4** | Snapshot/隔离/超时 | 开 RCSI；调超时 |
| **E5** | 过滤致空（Comp/Cage/班次/状态） | 调种子或接受 P-1 |
| **E6** | 依赖外系统（CRM.Wcf/IM/LDAP/打印机） | P-SKIP + 依赖说明 |
| **E7** | UI 打开崩溃/Dispatcher 异常 | 修自动登录上下文或标缺陷 |
| **E8** | 写路径被保护/未授权 | 默认跳过写 |

每条失败结果 JSON 形状：

```json
{
  "functionCd": "MARKERLST",
  "level": "P-1",
  "ok": false,
  "errorClass": "E5",
  "msg": "count=0 after filter Comp=10",
  "wcfMethod": "GetIOUTran_ByCage",
  "sqlCount": 11,
  "evidence": "清单/page-results/MARKERLST.json"
}
```

---

## 7. 执行阶段（DAG）

### Phase 0 — 盘点与映射（1 轮）

**动作**

1. 导出 MENU 101 → 已有 `清单/全菜单页-FunctionCd清单.md`  
2. 导出 admin 的 RoleFunction 可见集  
3. 建立 `page-api-map.json` 初版（P0 模块先 100% 覆盖）  

**门禁**

- [ ] 101 MENU 全在清单  
- [ ] P0 模块每页至少 1 个候选 WCF 方法  

### Phase 1 — 契约冒烟 P-1（批量）

**动作**

1. `pages --tier contract` 跑全部已映射页  
2. 未映射页进 E2 队列  
3. 修 E0/E3/E4 直到无阻塞基建错误  

**门禁**

- [ ] 已映射页 ≥90% `msg=OK` 或可归类  
- [ ] 无未分类异常  

### Phase 2 — 数据层 P-2（P0 域优先）

**动作**

1. 对 P0 页：WCF count + SQL count 对照  
2. count=0 时跑过滤诊断（Comp/Cage/Shift/Status）  
3. 必要时补 **演示种子**（只增 docs/sql 或演练库，VERIFY）  

**门禁**

- [ ] Agent/Rolling/Marker/Store/Settlement：**≥80% P-2**  
- [ ] 每个未达 P-2 的有 E5/E3 说明  

### Phase 3 — UI 页开 P-3（可选，需 RDP）

**动作**

1. Core `DrillAutoLogin=true` 进主窗  
2. 按 FunctionCd 发菜单打开（或 FlaUI 点菜单树）  
3. 捕获：打开成功 / 绑定错误 / 空列表 / 超时  

**门禁**

- [ ] P0 域 ≥50% P-3  
- [ ] 崩溃类 E7 有堆栈附件  

### Phase 4 — 汇总与守门

**动作**

1. 生成 `VERIFY-PAGE-TEST-YYYYMMDD.md`  
2. 更新清单状态列 ⬜→✅/❌/⏭  
3. 未完成项进入下一迭代 backlog  

**门禁（GOAL 关闭）**

- [ ] §3 完成门槛全勾  
- [ ] 报告可复跑：同一命令再跑偏差可解释  

---

## 8. 模块→主列表 API 种子映射（P0 起步）

> 完整表维护在 `清单/page-api-map.json`；此处为 **编排器启动种子**。

| FunctionCd | 模块 | 主 WCF（只读） | SQL 探针（演练） |
|------------|------|----------------|------------------|
| AGENTLST / AGENT* | Agent | `GetAgentList` | `mAgent WHERE wCompNo=10` |
| CUSTOMERLST | Agent | 对应 Customer 列表 API | 客户表/视图 |
| ROLLCENTERLST | Rolling | RollingCentre 列表 API | `eRollingCentre` |
| COUNTERROLLING | Rolling | 查询类 API / 预加载 | `eRollTran` |
| COUNTERBAL | Rolling | 余额查询 API | 相关 bal 表 |
| MARKERLST / MARKERLST_C | Marker | `GetIOUTran_ByCage` 等 | `eIOUTran` |
| CREDITLST | Marker | Credit 列表 API | `eCredit*` |
| IOUPENALTYSTATUS / IOUBONUSLST | Marker | 对应 Get* | `eIOUPenalty*` / Bonus |
| CHIPTRAN_I_LST / CHIPTRAN_B_LST | Store | Chip 列表 API | `eChipTran` |
| CAPITALTRAN_*_LST | Store | Capital 列表 API | `eCapitalTran` 等 |
| 佣金/出粮/即出相关 MENU | Settlement | Settlement Get* 列表 | `eSettle*` |
| COMPANYLST / DEVICELST / CURRENCY_RATE_LST | Master | Master Get*Lst | `mCompany`/`mDevice`/Fx |
| *ENQUIRY* | Enquiry | Enquiry Get* | 按页 |
| EXPTRAN* | Expense | Expense Get* | 费用表 |
| CREDITCONTROLLST | CreditControl | CC 列表 API | CC 相关 |

映射规则：

1. 优先 `wNamespace` → ViewModel → Repository 方法名  
2. 其次 `I*Service` 上与实体同名的 `Get*Lst` / `Get*List`  
3. 再不行：标 E2，人工补一行 map  

---

## 9. 循环规则（Agent / 双智能体）

```text
每轮：
1. 读本 GOAL + 清单状态列 + 上一轮 VERIFY
2. 只啃一个批次（B0→B1→…）或只修一类错误码（E3/E5…）
3. 跑 runner → 写 page-results/*.json
4. 更新清单状态 + VERIFY 进度表
5. 未达门禁不得宣称「全功能页面测试完成」
```

**编排器任务模板**

```text
目标：Phase {N} / 模块 {M} / 级别 {P-k}
输入：page-api-map.json 切片、admin 凭据、WCF URL
输出：page-results/{FunctionCd}.json + 本轮 VERIFY 段落
禁止：无 map 瞎调写接口；跳过失败不记 E*
```

---

## 10. 进度仪表（填空）

| 指标 | 当前 | 目标 |
|------|------|------|
| MENU 总数 | **101** | 101 |
| 已达 P-0 | 0 | ≥96 |
| 已达 P-1 | （登录/公司/AgentList 等已有） | RF 可见集 ≥90% |
| 已达 P-2（P0 域） | AgentList/公司/部分 Rolling·Marker 探针 | ≥80% P0 |
| 已达 P-3 | 0（需 RDP） | ≥50% P0 |
| 未分类失败 | 0 | 0 |

**基线已具备（可算进 B0）**

| 能力 | 证据 |
|------|------|
| 登录 | `Drill.Cli login` wSuccess=Y |
| 公司列表 | GetCompany_UserControl **46** |
| 代理列表 | GetAgentList Comp10 **14** |
| 部分业务读 | QuickL5 多接口非空 |
| GUI 自动登录 | `DrillAutoLogin` 已编入 Core |

---

## 11. 交付物清单

```text
docs/系统演练/
  GOAL-全功能页面自动化测试.md          ← 本文件
  清单/
    全菜单页-FunctionCd清单.md          ← 101 MENU
    page-api-map.json                   ← 待生成/迭代
    page-results/{FunctionCd}.json      ← 每页结果
  工具/
    导出菜单FunctionCd.py
    page-test-summary.py
    page-ui-runner.ps1                  ← 可选
  循环日志/
    VERIFY-PAGE-TEST-YYYYMMDD.md
    PAGE-TEST-PROGRESS.md

tools/RollsMary.Drill.Cli/
  Program.cs  (+ pages/page/inventory 子命令)
```

Windows 快捷方式：

- `RollsMary-CLI.bat` → 契约层  
- `RollsMary-AutoLogin.bat` → UI 层  

---

## 12. 成功判据（验收一句话）

> **在演练环境，对 admin 菜单内全部功能页：映射清楚、契约可调、P0 业务列表有数可解释，失败全部分类；命令一键复跑，报告自动生成。**

---

## 13. 立即下一步（给执行 Agent）

1. 实现 `导出菜单FunctionCd.py`（可从本清单反查 SQL）  
2. 手填/半自动生成 **P0** 的 `page-api-map.json`（≥25 页）  
3. 扩展 `RollsMary.Drill.Cli`：`page` / `pages` 子命令  
4. 跑 Phase 1，产出首份 `VERIFY-PAGE-TEST-*.md`  
5. 再开 Phase 2 补种子与 E5 诊断  

**启动命令（人工或 bridge）**

```text
goal = 按 docs/系统演练/GOAL-全功能页面自动化测试.md 执行 Phase 0→1，
       只做 P0 模块 page-api-map + Drill.Cli pages 契约冒烟，
       证据写入 清单/page-results 与 循环日志/VERIFY-PAGE-TEST-今日.md
```
