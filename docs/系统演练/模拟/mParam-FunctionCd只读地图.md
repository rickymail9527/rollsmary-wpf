# mParam · FunctionCd 只读索引（0053 · 报表壳）

> 环境：Docker `rollsmary-sql` · 2026-07-27  
> 清单全表：`清单/mParam-by-FunctionCd.tsv`  
> 探测：`模拟/mParam-FunctionCd探测.sql`  
> 对照：各 `*报表-FunctionCd拆片.md` 中的 AR4 / RR2 / mParam 空 码

---

## 1. 结论

| 命题 | Docker 证据 |
|------|-------------|
| 报表参数配置有数 | mParam **337** 行 · **67** 个 FunctionCd |
| 壳可出参数面板 | `spq.GetParamList('RMARKERRPT')` → **msg=OK** · 11 参数行 |
| admin 多数可开 | **64/67** FunctionCd 有 admin RF；**66/67** 在 mFunction 有 REPORT |
| 仍会「跑出空表」 | **44** 个报表带 **UC_AGENT**，而 **mAgent=0** → 选户后/按户过滤仍 E1 |
| 不宣称 L5 | 参数齐 ≠ 凭证/转码/借贷事实有数 |

**一句话：** 干净库上「报表参数面板空」类问题 **对本批 67 码已不成立**；空结果主因仍是 **事实表/户口天花板**，不是 mParam 缺失。

---

## 2. 调用链

```text
报表菜单 FunctionCd (REPORT)
  → 报表壳 Load
  → spq.GetParamList(@pFunctionCd)
  → mParam WHERE wFunctionCd = …
  → 动态控件（UC_AGENT / UC_DATE_* / COMBOBOX APP 源 …）
  → 查询 SP / RDLC（读 e* / mAgent …）→ 空库 E1
```

| 控件族 | 行数（全表） | 空数据时 |
|--------|-------------:|----------|
| UC_AGENT | 44 | 户口下拉空 / 必填卡死 |
| UC_DATE* / DATEPICKER | ~58 | 可选日，结果仍空 |
| UC_COMP* / UC_DISTIC | ~28 | 公司有 45 家可选 |
| TEXTBOX / COMBOBOX / CHECKBOX / LISTBOX | 多 | APP 源 `RptOptionLst.*` 内存枚举 |
| SourceType=APP | 85 | 不靠库表 |
| SourceType NULL | 252 | 纯占位/手输 |

---

## 3. 族分布（FunctionCd 归桶 · 参数行合计）

| 族 | FunctionCd 数 | 参数行 |
|----|--------------:|-------:|
| MARKER_IOU | 9 | 68 |
| ROLLING | 7 | 46 |
| CREDIT | 4 | 45 |
| FOREIGN | 4 | 21 |
| EXPENSE | 4 | 17 |
| CHIP_STORE | 3 | 17 |
| VIP_CUST | 4 | 15 |
| SETTLE | 3 | 12 |
| OPERATE | 3 | 10 |
| AGENT | 3 | 9 |
| USER_LOG | 1 | 4 |
| SMS | 1 | 1 |
| MD_WL | 1 | 1 |
| OTHER | 20 | 71 |

参数最多单码：`RCREDITCONTROLRPT` **26** · `RPTCREDITTRANRPT` **15** · 特殊/普通 Marker 与 Rolling 各 10～12。

---

## 4. 样例：RMARKERRPT（GetParamList 实测）

| 控件印象 | Param 片段 |
|----------|------------|
| UC_AGENT | pAgentCodeIn…（可空 Y） |
| 线组 TEXTBOX | pShowLineGrp |
| UC_LVLSET | 层级 |
| UC_COMP_L | 公司区位 |
| DATEPICKER | 截数日 |
| APP 列表 | IOU 类型 / 搜索类型 / 是否逾期 |

→ **面板可渲染**；底层 eIOU/mAgent 无行 → 报表体 E1（与静态拆片一致）。

---

## 5. 与历史「mParam 空」码的关系

| 静态码 | 原含义 | 本库 |
|--------|--------|------|
| AR4 / RR2 / IS2 / OP4 / … | 该 FunctionCd 无 mParam | **本 67 码有行**；未进 mParam 的报表码仍可能 AR4 |
| E1 | 事实空 | **仍成立**（mAgent/e*） |
| UC_AGENT 依赖 | 要户口 | **44 码** 踩 mAgent=0 |

### 5.1 菜单 REPORT 叶节点 vs mParam（本库）

| 集合 | n |
|------|--:|
| mFunction REPORT 叶（Status=A） | **67** |
| 其中有 mParam | **66** |
| REPORT 叶无 mParam | **1**：`RCREDITCONTROL_STATUS_LIST_RPT` |
| REPORTGRP 无 mParam | **37**（组节点，**预期**不配参数） |

→ 对「开得了报表但参数面板空」：本库几乎只剩 **1 个叶码** 真缺参；其余空表优先查 **E1 / mAgent**。

全仓若另有未部署 Function 包，发现法仍见 Accounting 地图。

---

## 6. 清单列说明

`清单/mParam-by-FunctionCd.tsv`：

| 列 | 含义 |
|----|------|
| wFunctionCd | 报表/功能码 |
| param_n | 参数行数 |
| uc_agent_n | UC_AGENT 个数 |
| date_n | 日期类控件数 |
| comp_n | 公司/区位类 |
| fn_report | mFunction 是否有 REPORT |
| admin_rf | 演示 admin 是否有任一 RF |

---

## 7. 边界

- 不宣称报表「能出业务数」  
- 不宣称 250+ 报表全覆盖  
- 打印对齐另见 mPrintoutAlign（0052）  

## 8. 下一自治（可选）

1. mParam **未覆盖** 的 REPORT FunctionCd 差集（菜单有、参数无）  
2. 停 / 客户端 L4  
