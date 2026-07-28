# GetLoginInfo / 菜单探测结果（Docker · 2026-07-27）

> 容器：`rollsmary-sql` · 库：`RollsMary`  
> 脚本：`模拟/GetLoginInfo与菜单探测.sql` · `模拟/币种最小种子.sql`  
> **仍不算 L4**（无客户端 WCF VERIFY）· **仍不算 L5**（业务 e* 事实表 0）

---

## 1. COUNT（本轮复测）

| 实体 | n |
|------|--:|
| mCompany | 45 |
| mCage | 46 |
| mUsr | 5 |
| mChip | 119 |
| mSettlePeriod | 45 |
| eCompShift | 45 |
| mCurrency | **3**（本轮补：HKD/CNY/MOP） |
| mCurrencyPeriod | **6** |
| mAgent | **0** |
| mFunction A | 818 |
| mRoleFunction A | 823 |
| RollsMary_Sync | 有 |
| SUNERP | 有 · PitShift=1 |
| eSMS / eSMSDtl | 4712 / 5433（历史残留，非本轮） |

---

## 2. ProcessLogin

| 用例 | 结果 |
|------|------|
| admin + 证据哈希 + Comp=10 | **ErrCode=0 · Msg=OK · wSuccess=Y** |
| Role | Administrator · Cage=1000000001 · UsrRid=1000000001 |

---

## 3. GetLoginInfo

| 模式 | 结果 |
|------|------|
| 哨兵 `CompMain=-1` | **成功单行**；主公司 10 星際；Chip 列表 HKDCNYA/HKDB/CNYB；InputDate=今日；Period `10_202607_001` |
| 登录后 admin UsrRid | **成功**；含 User=admin · Role=Administrator · DisplayName=演示管理員 · 班次窗 08:00–次日 07:59 |

**未炸点：** SUNERP 存在且 `fnShiftCurrEndDT` 可用；无 Sync 时登录会炸，当前 Sync 仍在。

---

## 4. 菜单 / GetRoleFunctionList

| 指标 | n |
|------|--:|
| ROOT MENU | 15 |
| admin MENU 联表 | **97** |
| GetRoleFunctionList 等价全动作 | **733** |
| 按 ActionType | MENU 97 · UPDATE 89 · SEARCH 81 · REPORT 65 · … |

ROOT 样例：AGENT · STORE · MARKER · ROLLING · EXPENSE · FOREIGN · OPERATE · SETTLEMENT · REPORT · ENQUIRY · SYSTEM …

`spq.GetRoleFunctionList('admin')` **可执行**（大结果集）。

---

## 5. mAgent 残留再确认

| 来源 | 结论 |
|------|------|
| 集团 Init / Doc rar / OP Tasks | **无** 可重放全量 `INSERT mAgent` 包 |
| 注释 exec / JSON requestLogs | 仅有 **AgentCode 样例号**（如 1000010180），非主档行 |
| SupportTools_CloneAgentLine | 克隆逻辑，需源户已存在 |

→ **mAgent=0 仍为材料天花板**；不点名、不伪造世界包。

---

## 6. 一句话

**登录后上下文（GetLoginInfo）+ 菜单授权（RoleFunction）在 Docker 上已 sqlcmd 闭合。**  
客户端 L4 与业务列表 L5 仍移交 / 天花板。
