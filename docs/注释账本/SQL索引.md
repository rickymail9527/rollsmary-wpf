# SQL 注释账本索引（全库采集）

> **只写本目录，未改任何业务源文件。**  
> **2026-07-27：已改为「全 SQL 注释」采集**——含全部 `--`、汉字行、`/* */`、全树（不仅 exec/Remark、不仅 DB-Source Control）。

| 语言 | 入口 |
|------|------|
| **完整总入口** | **[总入口.md](./总入口.md)** |
| **SQL 总览** | 本文 |
| **覆盖缺口** | [覆盖缺口.md](./覆盖缺口.md) |
| SQL 登录精读 | [登录与演示数据.md](./登录与演示数据.md) |
| 场馆/公司 | [场馆与公司.md](./场馆与公司.md) |

## 0. 全 SQL 注释矿（2026-07-27 主入口）

路径：`原始/SQL全注释/` · 统计：`原始/SQL全注释/SQL全注释统计.txt`

| 文件 | 约行数 | 内容 |
|------|--------|------|
| **全部行注释--.txt** | **~28.9 万** | 所有 `^\s*--` |
| **全部汉字行.txt** | **~12.9 万** | SQL 中含汉字的行 |
| **行注释中文.txt** | **~3.7 万** | `--` 且含汉字 |
| **全部块注释相关行.txt** | **~3.7 万** | `/*` `*/` `*` |
| 行注释--Rollex.Db.txt 等 | 分树 | SSDT / OP Tasks / CRM.Db… |
| 按库/行注释--RollsmaryDB.txt 等 | 分 RedGate 库 | |

```bash
cd docs/注释账本
./采集SQL全注释.sh          # 只重采 SQL 全注释
./搜索.sh '越南皇冠|OKADA|中央'
# 或直接
rg -n '越南皇冠' 原始/SQL全注释/行注释中文.txt
```

扫描根（**9 树，~1.39 万 sql**）：  
`DB-Source Control` · `Rollex.Db` · `RollexAcct.Db` · `CRM.Db` · `OP Tasks` · `Doc/table_db` · …

采集时间：见 `原始/SQL全注释/SQL全注释统计.txt`

---

## 1. 仓库里到底有多少「注释同事」

| 指标 | 数量 | 文件 |
|------|------|------|
| SQL 文件 | **8679** | `DB-Source Control/**` |
| 含 `exec`/`EXEC` 的行（全量，含系统 EXEC） | **17160** | [`原始/全部exec样例.txt`](./原始/全部exec样例.txt) |
| 去掉 `sp_addextendedproperty` 等系统噪音 | **~14900** | [`原始/exec-no-system-proc.txt`](./原始/exec-no-system-proc.txt) |
| 更像「头注释样例」的 `exec dbo/spq/spa/api…` | **~3400** | [`原始/exec-comment-style-samples.txt`](./原始/exec-comment-style-samples.txt) |
| `Remark:` / `版面:` / `Task #` | **1520** | [`原始/全部Remark与Task.txt`](./原始/全部Remark与Task.txt) |
| demo / will delete 类 | **23** | [`原始/all-demo-notes.txt`](./原始/all-demo-notes.txt) |
| C# TODO/FIXME/注意 等 | **84** | [`原始/cs-todo-notes.txt`](./原始/cs-todo-notes.txt) |
| Module Spec / Doc / OP Tasks 文件列表 | **1438** | [`原始/module-spec-and-doc-files.txt`](./原始/module-spec-and-doc-files.txt) |

说明：第一次只写了登录精读 markdown（几 KB），那是**导航入口**。  
**完整扫描约 6MB，在 `原始/` + `按库/`。**

### 按库拆分（exec 样例行）

| 库目录 | exec 行数 | 文件 |
|--------|-----------|------|
| RollsmaryDB | **12140** | [`按库/exec-RollsmaryDB.txt`](./按库/exec-RollsmaryDB.txt) |
| SunERPDB | **3458** | [`按库/exec-SunERPDB.txt`](./按库/exec-SunERPDB.txt) |
| RollsMary_OperateDB | **391** | [`按库/exec-RollsMary_OperateDB.txt`](./按库/exec-RollsMary_OperateDB.txt) |

### Remark 按库

| 库目录 | 行数 | 文件 |
|--------|------|------|
| RollsmaryDB | 405 | [`按库/remarks-RollsmaryDB.txt`](./按库/remarks-RollsmaryDB.txt) |
| SunERPDB | 113 | [`按库/remarks-SunERPDB.txt`](./按库/remarks-SunERPDB.txt) |
| OperateDB | 107 | [`按库/remarks-RollsMary_OperateDB.txt`](./按库/remarks-RollsMary_OperateDB.txt) |

---

## 2. 怎么读（不要试图通读 1.7 万行）

```text
有具体问题
  → rg "关键词" docs/注释账本/原始/
  → 或 rg "关键词" docs/注释账本/按库/

登录 / 没数据
  → 登录与演示数据.md（精读）
  → 原始/exec-login-related.txt
  → 样例键.md

某业务（结算/月结/agent…）
  → 优先搜 原始/exec-comment-style-samples.txt（更干净）
  → 或 原始/exec-no-system-proc.txt
  → 打开命中源 SQL 文件头注释

Remark / 任务号
  → 原始/全部Remark与Task.txt（1520 行，含中文版面说明）

只要「哪文件注释最多」
  → 原始/top-files-by-exec-count.txt
```

本地命令示例：

```bash
# 在账本里搜
rg -n "GetLoginInfo|1900000001|SettleInstant" docs/注释账本/原始/

# 某主题 top 源文件
rg -l "SettleInstant" docs/注释账本/原始/全部exec样例.txt
```

---

## 2b. C# 注释（摘要）

| 指标 | 大约 | 文件 |
|------|------|------|
| `.cs` 文件 | 13463 | `RollsMary/` |
| **中文注释行** | **35568** | [`原始/CSharp/全部中文注释.txt`](./原始/CSharp/全部中文注释.txt) |
| XML 文档有价值行 | 18438 | [`原始/CSharp/xml-doc-interesting.txt`](./原始/CSharp/xml-doc-interesting.txt) |
| 关键词 `//` 注释 | 2947 | [`原始/CSharp/keyword-slash-comments.txt`](./原始/CSharp/keyword-slash-comments.txt) |
| 登录相关注释 | 148 | [`原始/CSharp/login-related-comments.txt`](./原始/CSharp/login-related-comments.txt) |

详解与按项目拆分：**[CS-SQL索引.md](./CS-SQL索引.md)**、[`按CSharp项目/`](./按CSharp项目/)

---

## 2c. 其他类型（XAML / JS / XML / ASPX / CSS / TXT）

| 类型 | 约行数 | 文件 |
|------|--------|------|
| XAML 注释 | 7590（中文 2740） | `原始/其它/xaml-*.txt` |
| JS 注释 | ~2.2 万（含库噪音） | `原始/其它/js-*.txt` |
| XML/config | ~900 | `原始/其它/xml-config-*.txt` |
| ASPX/HTML | ~300 | `原始/其它/aspx-html-*.txt` |
| TXT 关键词 | ~1500 | `原始/其它/txt-notes-keyword.txt` |

详解：**[OTHER-SQL索引.md](./OTHER-SQL索引.md)**

未自动解析：`.docx` / `.xlsx` / 图片 / PDF（见 OTHER-INDEX 第 4 节）。

---

## 3. 目录结构

```text
docs/注释账本/
├── SQL索引.md / CS-SQL索引.md / OTHER-SQL索引.md / 说明.md
├── 登录与演示数据.md / 样例键.md / 连接主机.md
├── 全量采集.sh / 采集CSharp.sh / 采集其它.sh / 采集登录向.sh
├── 原始/                 ← SQL
├── 原始/CSharp/              ← C#
├── 原始/其它/           ← XAML JS XML ASPX CSS TXT …
├── 按库/
└── 按CSharp项目/
```

---

## 4. exec 样例最多的源文件（前 15，说明注释密度）

见 [`原始/top-files-by-exec-count.txt`](./原始/top-files-by-exec-count.txt)。摘要：

| 约行数 | 源文件（相对仓库） |
|--------|-------------------|
| 110 | `.../spa.SetQueProcs.sql` |
| 96 | `.../spa.SetSettleInstant.sql` |
| 90 | `.../test.SetSettleInstant.sql` |
| 87 | `.../test.SetSettleInstant_Lego.sql` |
| 77 | `.../test.spqGetSettleInstantInfo.sql` |
| … | 大量 **SettleInstant / MthEnd** 测试过程 |

账本注：注释最密的往往是 **结算/月结 test 过程**，不是登录；登录样例少但关键。

---

## 5. 精读入口（人读短文）

| 文档 | 用途 |
|------|------|
| [登录与演示数据.md](./登录与演示数据.md) | 库→登录→无数据 |
| [样例键.md](./样例键.md) | Comp/Cage 键 |
| [连接主机.md](./连接主机.md) | 连哪台 SQL |
| [原始/all-demo-notes.txt](./原始/all-demo-notes.txt) | 全库 demo 注释（很少） |
| [原始/全部Remark与Task.txt](./原始/全部Remark与Task.txt) | 全库 Remark/Task |

---

## 6. 和源码的关系（再次确认）

```text
业务源码 ──只读扫描──► docs/注释账本/**
业务源码 ◄──禁止写入── 账本与脚本
```

`git status` 应只有 `docs/` 未跟踪/变更，不应出现 `DB-Source Control` 或 `RollsMary` 被改。

---

## 7. 重新全量采集

```bash
/root/rollsmary-wpf/docs/注释账本/全量采集.sh
```
