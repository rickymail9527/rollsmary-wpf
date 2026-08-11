# C# 注释账本索引

> 只读采集自 `RollsMary/**/*.cs`，**未修改任何源文件**。  
> 生成统计：`原始/CSharp/CSharp统计.txt`

---

## 1. 规模

| 指标 | 大约数量 | 文件 |
|------|----------|------|
| `.cs` 文件 | **13463** | `RollsMary/` |
| **含中文的注释行** | **35568** | [`原始/CSharp/全部中文注释.txt`](./原始/CSharp/全部中文注释.txt) |
| XML `///` 标签行 | **26897** | [`原始/CSharp/xml-doc-tags.txt`](./原始/CSharp/xml-doc-tags.txt) |
| 有意思的 XML 文档行（中文/关键词） | **18438** | [`原始/CSharp/xml-doc-interesting.txt`](./原始/CSharp/xml-doc-interesting.txt) |
| `//` + 关键词（登录/库/注意/TODO…） | **2947** | [`原始/CSharp/keyword-slash-comments.txt`](./原始/CSharp/keyword-slash-comments.txt) |
| 登录相关注释行 | **148** | [`原始/CSharp/login-related-comments.txt`](./原始/CSharp/login-related-comments.txt) |
| 含 Login/登录 的任意行（含代码） | **8532** | [`原始/CSharp/login-related-any-lines.txt`](./原始/CSharp/login-related-any-lines.txt) |
| 块注释中有价值行 | **609** | [`原始/CSharp/block-comments-interesting.txt`](./原始/CSharp/block-comments-interesting.txt) |

整仓注释账本（SQL+C#）合计约 **十余 MB**（见 `du`）。

---

## 2. 中文注释最多的项目（按含中文注释的 .cs 文件数）

见 [`原始/CSharp/projects-by-chinese-cs-files.txt`](./原始/CSharp/projects-by-chinese-cs-files.txt)

| 约文件数 | 项目 |
|----------|------|
| 675 | RollsMary.Data |
| 197 | RollsMary.Share |
| 104 | RollsMary.Base |
| 97 | RollsMary.WebAPI.SUN |
| 94 | CRM.Booking |
| 69 | CRM.Master |
| … | 其余见文件 |

### 按项目拆出的中文注释摘录

目录：[`按CSharp项目/`](./按CSharp项目/)

| 文件 | 行数（约） |
|------|------------|
| `chinese-RollsMary.Share.txt` | 13731 |
| `chinese-RollsMary.Data.txt` | 6236 |
| `chinese-CRM.Booking.txt` | 1767 |
| `chinese-RollsMary.Base.txt` | 571 |
| 其他 | 见目录内 `chinese-*.txt` |

---

## 3. 怎么用

```bash
# 全库中文注释里搜
rg -n "登录|厅柜|班次|连接|密码|不要" docs/注释账本/原始/CSharp/全部中文注释.txt

# 只搜 Share / Data（最密）
rg -n "LoginInfo|GetLogin" docs/注释账本/按CSharp项目/

# 关键词 // 注释
less docs/注释账本/原始/CSharp/keyword-slash-comments.txt

# 登录精读
less docs/注释账本/原始/CSharp/login-related-comments.txt
```

C# 侧常见「同事话」形态：

- `/// 中文说明`（接口/属性）
- `// 不要…` / `// 判斷如果…`（业务坑）
- 注释掉的旧逻辑 `////if (LoginInfo.wCompGroupID != "SUNCITY")`
- 调用旁注释：`ProcessLogin` + `SHA1(password)`（见 Data/CoreInfo）

---

## 4. 与 SQL 账本配合

| 层 | 看 |
|----|-----|
| 库过程怎么 exec | `原始/全部exec样例.txt` / `登录与演示数据.md` |
| 客户端怎么调、UI 坑 | **`原始/CSharp/`** |
| 全局会话字段 | `RollsMary.Share` + SQL `GetLoginInfo` |

---

## 5. 重新采集 C#

```bash
/root/rollsmary-wpf/docs/注释账本/全量采集.sh
# 或只刷 C#：
/root/rollsmary-wpf/docs/注释账本/采集CSharp.sh
```
