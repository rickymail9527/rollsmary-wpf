# Doc / TXT 数据扫描（2026-07-26）

> 用户记忆：「在 DOC 或 TXT 里见过」。  
> 范围：`RollsMary/Doc/**`、`OP Tasks/**` 下 doc/docx/txt 及同目录数据向附件。

---

## 1. `Doc/` 里到底有什么

### 1.1 真·可灌 SQL / 数据脚本（优先）

| 路径 | 类型 | 说明 |
|------|------|------|
| **`Doc/table_db/*.sql` + `*.rar`** | **主数据仓** | mFunction gz/v2db、mParam、**SMS 全量 rar**、mPrintoutAlign — **已在 Docker 灌过大部分** |
| `Doc/OP_TasksDoc/OP#16079/Related SP_Data.txt` | UPDATE 脚本 | 把 **Comp 90** 等改名为「新濠天地」等（**改名，不是全量建公司**） |
| `Doc/SMS(Task#10839)/*.sql` | SP/清单 | IOU 预警短信相关，非主数据种子 |

### 1.2 看起来像数据、实为 API/需求文档（docx）

| 路径 | 实际内容 |
|------|----------|
| **`Doc/SUN/SUN API MD Agent Data.docx`** | API 说明 + **JSON 返回样例**（代理输赢/信用字段，如 `wAgentCode` AA1、金额字段）— **文档里的样例 JSON，不是 INSERT 包** |
| `Doc/SUN/*API*.docx`、`Suncity Apps IVR*.docx` | 接口规格、UI 说明 |
| `Doc/**/OP#*_Result.docx` / `*_Result.doc` | 任务验收/截图类结果文档（大量图片），**不是库导出** |
| `Doc/即出_月結/InstantSettle_Test_Flow.doc` | 流程图（二进制/图），**strings 抽不出 SQL** |
| `Doc/MARKETING/*FlowExample.docx` | 业务流程示例 |
| `Doc/OPERATE/*Example.docx` | 功能说明示例 |

### 1.3 其它 Doc 附件

| 路径 | 说明 |
|------|------|
| `Doc/PostMan/*.json` | API 样例（另见 JSON 扫描） |
| `Doc/table_db` | **与「数据」最相关的子目录**（sql/rar） |
| xlsx（结算/佣金） | 模板或流程表，非全库种子 |

---

## 2. TXT（OP Tasks / SCM）— 残留运维脚本

| 路径 | 内容 |
|------|------|
| **`OP Tasks/SCM_Separate/2019-07-26EasywinComp97.txt`** | **有价值**：Comp **97** 好运来 — `INSERT mCage`、`eCompShift`、`mCompanyLineGrp`、`mSettlePeriod`、`SUNERP.PitShift`、`TelebetCompSet` |
| `OP Tasks/SCM_Separate/NEW_UAT_DB_Insert_Data.txt` | 名不副实：只有 **SELECT** 清单（mSysTable/eCompShift/mLookup），**无 INSERT** |
| `OP Tasks/**/Related SP*.txt` | 大量任务补丁：mFunction/mParam/mSMSLex/mUsrSMSGroup 等 **小 INSERT** |
| `OP Tasks/OP#35776/[data].ToLive_Data_*.txt` | **SUNERP_Log** 上 `data.ToLive_Data_*` **存储过程定义**，不是业务行导出 |
| `OP Tasks/OP#23490/**` 等 | 短信组/词库增量 |
| `Rollex.Db/InitSQL_*.txt` / `zData/*AcctName*.txt` | 会计科目名/功能排序等补丁 |

**未在 txt 中发现：** 全量 `INSERT mUsr` / 全量 `mAgent` / 全量 `eRoll` 演示包。

---

## 3. 和记忆的对齐

你说的「Doc 或 txt 里见过」，最可能是：

1. **`Doc/table_db`**（sql/rar，含短信与菜单数据）— 数据最实  
2. **`Doc/SUN/SUN API MD Agent Data.docx`** — 文档内嵌 **Agent JSON 样例**（看起来像数据）  
3. **`OP Tasks/.../Related SP*.txt` / `EasywinComp97.txt`** — 运维残留 SQL  
4. 大量 **`*_Result.docx`** — 验收文档，容易当成「数据包」但主要是说明/截图  

---

## 4. 建议

| 要做 | 动作 |
|------|------|
| 继续灌库 | 优先 **`EasywinComp97.txt`**（需先有 mCompany=97 或补公司行） |
| 对照 API 样例键 | 读 `SUN API MD Agent Data.docx` 内 JSON 字段 |
| 不要指望 | `*_Result.doc(x)` 解出全库；`NEW_UAT_DB_Insert_Data.txt` 只有查询清单 |

---

## 5. 变更

| 日期 | 说明 |
|------|------|
| 2026-07-26 | Doc/TXT 专扫；区分 table_db / API docx / Result 文档 / OP txt |
