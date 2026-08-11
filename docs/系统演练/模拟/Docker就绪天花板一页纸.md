# Docker 就绪天花板一页纸（0054 · 自治收口）

> 环境：`rollsmary-sql` · 2026-07-27  
> 约束：只写 `docs/**`；**不**宣称 L4 客户端 / 全业务 L5  
> 探测：`多Catalog-E1探测.sql`

---

## 1. 一句话

**登录脊柱 + 短信只读 + 报表参数壳在 Docker 上已 sqlcmd 闭合；**  
**转码/借贷/户口/CRM/Operate 事实仍是材料天花板；**  
**下一步只剩你侧客户端 L4，或外部有数 bak。**

---

## 2. L0–L5 对照（本机）

| 级 | 状态 | 证据 |
|----|------|------|
| L0 地图 | ✅ | 清单/模拟/技能齐 |
| L1 连接 | ✅ 文档 | Docker 本机 1433 |
| L2 结构 | ✅ | 多 Catalog 表已部署 |
| L3 登录逻辑 | ✅ **+ 实测** | ProcessLogin Y/OK · GetLoginInfo · 菜单 RF |
| L4 真连客户端 | ⏳ **移交** | 无 WCF/IIS/WPF VERIFY |
| L5 业务画面 | ⏳ **部分旁证** | 短信宽窗可非空；转码/借贷 **否** |

---

## 3. 多 Catalog 有数粗表

| 库 | 表数 | 有行表 | 约总行 | 有数要点 | 空时预期 |
|----|-----:|-------:|-------:|----------|----------|
| **RollsMary** | 549 | 24 | ~26k | 组织/登录/SMS/词库/mParam/Chip… | — |
| **RollexAcct** | 27 | 2 | 532 | **GlCoa 512 · GlDept 20**（科目/部门主档） | 凭证 e* 仍空 → 总账列表 E1 |
| **SUNERP** | 295 | 2 | 2 | PitShift=1 · TelebetCompSet=1 | 场面/电投业务 E1 |
| **RollsMary_Sync** | 1 | 1 | 11 | eTableLog（登录审计） | — |
| **CRM** | 151 | **0** | 0 | 仅结构 | CRM 列表/SP **E1** |
| **RollsMary_Operate** | 41 | **0** | 0 | 仅结构 | 营运流水 **E1** |
| **RollsMary_Archive** | 6 | **0** | 0 | 仅结构 | arch 视图并集无增量 |

---

## 4. RollsMary 主库能力条

| 能力 | 状态 | 备注 |
|------|------|------|
| ProcessLogin admin | ✅ | 证据哈希演示用户 |
| GetLoginInfo | ✅ | 哨兵 + 登录后 |
| 菜单 / GetRoleFunctionList | ✅ | MENU 97 · RF~733 |
| GetSMS 宽窗 | ✅ | wCnt≈1831；近 3 天 **0** |
| GetSMSDtl* | ✅ | 有明细 |
| 短信词库 | ✅ | Lex/Lang 有数；电话本 **0** |
| GetParamList 报表壳 | ✅ | 66/67 叶有 mParam |
| mAgent / eRoll / eIOU… | ❌ | **材料天花板** |
| 发短信端到端 | ❌ | 通道+电话本空 |

---

## 5. 唯一 REPORT 缺参叶（AR4 特例）

| 项 | 值 |
|----|-----|
| FunctionCd | **`RCREDITCONTROL_STATUS_LIST_RPT`** |
| 父组 | CREDITCONTROLRPT（REPORTGRP） |
| 壳 | ReportSummaryView / RollsMary.Report.dll |
| admin RF | REPORT + EXPORT = A |
| mParam | **0 行** |
| 仓内材料 | 仅有 mFunction INSERT；**无** 该码 mParam 包 |
| 同组对照 | `RCREDITCONTROLRPT` 有 **26** 参数 |

**判决：** 开此报表 → 参数面板空 = **AR4 真缺**（不是 E1 误判）。  
**不**从兄弟码盲拷参数（无证据映射）；需要生产/补丁包再灌。

其余 66 个 REPORT 叶：参数齐时仍空表 → 优先 **E1 / mAgent=0**。

---

## 6. 空列表判决树（客户端/排障）

```text
列表/报表 0 行
├─ 登录失败？ → ProcessLogin / Sync / 哈希
├─ 菜单进不去？ → mRoleFunction
├─ 短信 Enquiry？
│    ├─ 日期是否近 3 天？ → 扩到 2015-05~08
│    └─ normal 排除特殊类型？ → 换 TELB/OPERATE 菜单
├─ 报表参数面板空？
│    ├─ 是否 RCREDITCONTROL_STATUS_LIST_RPT？ → AR4 已知
│    └─ 其它 → 查 mParam（本库多数已有）
└─ 参数有、体空？
     ├─ UC_AGENT 且 mAgent=0 → 户口天花板
     ├─ 读 e* / Operate / CRM → 对应库 E1
     └─ 会计科目树 → RollexAcct.GlCoa 有数；凭证仍可能 E1
```

---

## 7. 自治轮次索引（本竖井）

| 轮 | 内容 |
|----|------|
| 0050 | GetLoginInfo / 菜单 / 币种 |
| 0051 | eSMS GetSMS |
| 0052 | 词库 / 明细 |
| 0053 | mParam FunctionCd |
| **0054** | **多 Catalog E1 + 天花板 + 缺参特例** |
| 0055–0058 | 权威/依赖/闭包部署/漂移/种子编排 — 见 `操作员一页纸-结构到演示登录.md` |

---

## 8. 停止条件（不是永远无解）

| 已解（材料内） | 未解（需外部） |
|----------------|----------------|
| 组织 45 场馆种子 | 生产 mUsr 包 |
| 演示登录全链 | 客户端 WCF L4 |
| 2015 短信只读 | mAgent/eRoll 世界 bak |
| 报表参数壳 66/67 | STATUS_LIST 参数包 |
| 科目主档 GlCoa | 凭证流水 / CRM 有数 |

**用户只需裁决：** 停 / 上客户端 / 提供 bak。不必再点名场馆或表。
