# JSON / C# 编译产物 · 数据扫描（2026-07-26）

> 用户要求：在 **json** 与 **C# 编译产物** 里找残留业务数据。  
> 结论：**有可用痕迹，但不是完整库；业务程序集几乎无 bin 产出，只有第三方 Libs。**

---

## 1. C# 编译产物（dll / exe / bin）

| 项 | 结果 |
|----|------|
| `*.dll` | **~270**，几乎全在 `RollsMary/Libs/**`（DevExpress、MVC、SignalR 等第三方） |
| `RollsMary.*.dll`（业务自编译） | **未找到** |
| `*.exe` | **0** |
| `bin/` / `obj/` 工程输出 | **基本没有** 可灌库的业务输出目录 |
| `.pdb` | 无有意义业务 PDB 数据包 |

**含义：** 本仓**不是**带「已编译客户端 + 内嵌演示库」的发布包；不能从 dll 反解出 mUsr/eRoll 全量。

配置残留（连接串样例，非业务行）：

- 各模块 `App.config` / `Web.config` / `DBConfigForAll*.config`
- `Properties/Settings.settings`、部分 `Resources.resx`（UI 资源，非库数据）

---

## 2. JSON（有价值）

### 2.1 请求日志（最像「历史真数据切片」）

| 文件 | 大小 | 格式 |
|------|------|------|
| `RollsMary/RollsMary.Wcf/requestLogs/currentLog.json` | **~1.3MB** | **NDJSON**（一行一条 JSON） |
| `RollsMary/RollsMary.WebAPI.SUN/requestLogs/currentLog.json` | **~1.2MB** | 同上 |

**WCF 日志：**

- 约 **1334** 行  
- 含 **REQUEST / RESPONSE**  
- 高频 RESPONSE 操作示例：`GetLoginInfo`、`GetRoleFunctionList`、`GetCompany_UserControl`、`GetSysTable`、`GetAgentByAgentCodeUC`、`GetIOUCreditSummary`、`GetmLookUpList` 等  

**硬限制：** `queryParms` 字段多被截断到约 **2000 字符**；`length` 字段显示真实响应更大（如 RoleFunction `length≈1.6MB` 但正文只留 2KB）。  
→ **只能恢复片段，不能完整回灌菜单/公司全表。**

截断后仍能看到的真实痕迹（未脱敏风格）：

| 来源 | 可见内容 |
|------|----------|
| GetCompany_UserControl | 公司/厅：星際 CompNo=10、Cage 1000000001/2、扑克王 62… |
| GetLoginInfo | 登录上下文：mac01、HKD、CageMain…（UserId 在片段中为空） |
| GetAgentByAgentCodeUC | **完整单户代理** 1000031235（姓名/电话等字段在片段内） |
| GetSysTable | COMPNO/CAGECODEIN 等（与 SQL 种子一致） |
| GetCurrList / GetCurrency | 币种与部分汇率 |
| SUN API 日志 | agentCodeIn 样例、GetEAgentMDTelList 请求体 |

### 2.2 Postman 集合（API 样例请求体）

目录：`RollsMary/Doc/PostMan/` · `Doc/OP_TasksDoc/` · `OP Tasks/OP#*`

| 文件 | 约大小 | 用途 |
|------|--------|------|
| Finance V2.postman_collection.json | 328K | 大量 body（手机号、agentCodeIn、appsId…） |
| Finance.postman_collection.json | 134K | 同上 |
| CreditControl.postman_collection.json | **1.2M** | 批额/信控 API 样例 |
| OP#37429 #OP37429_SUN.postman_collection.json | 564K | SUN API |
| 其它 SUN/VIP/SC/CRM 等 | 小～中 | 接口联调样例 |

性质：**调用样例 + 测试账号痕迹**，不是 INSERT 脚本；可抽 agentCodeIn/电话做对照，**不能**替代 bak。

### 2.3 无业务价值 / 非数据

| 路径 | 说明 |
|------|------|
| `**/package-lock.json` | npm 锁 |
| `.agents/**/evals/*.json` | 本仓库 AI 技能评测，与 RollsMary 业务无关 |
| schema json | 审计/技能 schema |

---

## 3. 和「初始化数据」的关系

| 来源 | 能否灌库 | 说明 |
|------|----------|------|
| SQL zData / SMS rar | ✅ 已灌部分 | 见集团初始化/历史残留清单 |
| requestLogs JSON | ⚠️ 片段 | 截断；可手补少量公司/单代理对照 |
| Postman JSON | ⚠️ 键值 | 测试用 agent/tel |
| Libs DLL | ❌ | 第三方库 |
| 业务编译 dll/exe | ❌ 不存在 | 无从提取 |

---

## 4. 建议用法

1. **主数据源仍以 SQL 脚本 + 已灌 SMS 为准。**  
2. requestLogs：需要时写小脚本只抽 **未截断** 的条目（`len(queryParms) < 1990` 且 `length` 接近）生成对照表。  
3. Postman：抽 agentCodeIn 列表做「历史键」附录，**不要**当密码库。  
4. **不要**指望从 C# 编译文件恢复演示库——本仓没有业务 bin。

---

## 5. 变更

| 日期 | 说明 |
|------|------|
| 2026-07-26 | 首扫：requestLogs NDJSON、Postman、Libs-only dll |
