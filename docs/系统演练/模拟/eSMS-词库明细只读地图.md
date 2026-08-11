# eSMS 词库 / 明细 · Docker 只读地图（0052）

> 承接：`eSMS-Docker只读地图.md`（GetSMS 列表）  
> 探测：`eSMS-词库明细探测.sql`  
> 环境：Docker `rollsmary-sql` · 2026-07-27  
> **脱敏：** 不记录电话/正文；AgentCode 仅写「有样例号」级。

---

## 1. 结论

| 层 | COUNT / 结果 | 含义 |
|----|-------------:|------|
| 发送主档 eSMS | 4712 | 0051 已证 GetSMS 宽窗非空 |
| 发送明细 eSMSDtl | 5433 | **GetSMSDtl / GetSMSDtlById 可返回行** |
| 词库 L1 / L2 / L3 | **117 / 1459 / 1168** | 模板骨架齐（类型 29 / 31 / 20） |
| mSMSLanguage | **1912** · 类型维约 59 | 多语消息字典 |
| 收件人主档 eUsrSMSTel / mUsrSMSGroup | **0** | 管理端「组/电话本」仍空 |
| mSpecialSMSSet / mSMSManageTel | **0** | 特殊规则空 |
| mParam / mPrintoutAlign | **337 / 394** | 报表参数/打印对齐配置有数（非业务流水） |

**一句话：** 短信 **查历史 + 看明细 + 读模板词库** 在 Docker 可闭合；**发信对象组/电话本** 与 **转码户口** 仍空。

---

## 2. 明细 SP

| SP | 参数 | 本库 |
|----|------|------|
| `spq.GetSMSDtlById` | `@pRowId` = eSMS.RowID | 样例 rid 有 **1** 行明细 · Status=O · SendSMS=Y |
| `spq.GetSMSDtl` | `@pRefRowID` + `@pSource` | Source=`RollsMary` 同样 1 行 |

链：

```text
GetSMS 列表行.RowID
  → GetSMSDtlById(RowID) 或 GetSMSDtl(RefRowID, 'RollsMary')
  → eSMSDtl（Tel 等字段可能空或含历史痕迹 → 勿外发）
```

---

## 3. 词库 / 模板

| 表 | n | 备注 |
|----|--:|------|
| mSMSLexL1 | 117 | L1 类型 **29**；语言 zh-TW 最多 |
| mSMSLexL2 | 1459 | 类型 31 |
| mSMSLexL3 | 1168 | 类型 20 |
| mSMSLanguage | 1912 | Item 级多语文案 |

L1 类型样例（只列码）：`SMS_WELCOME*` · `SMS_OPERATE_*` · `SMS_IOU` · `SMS_TELB_*` · `SMS_STORE` …

| SP | 本库备注 |
|----|----------|
| `util.GetSMSTemplateList` | 可执行；RecipientType 1～8 / Lang 文档在 SP 注释 |
| `spq.GetSMSLexl1` | 可能受快照隔离设置影响（本机曾 3952）→ **直接读表更稳** |
| `spq.GetSMSLvl1Template` | 分页模板查询（UI 维护用） |

**模板有数 ≠ 能发出短信：** 发送仍依赖通道 / 队列 / 电话本（eUsrSMSTel=0）。

---

## 4. 并列有数配置（非 SMS 流水）

| 表 | n | 用途印象 |
|----|--:|----------|
| mParam | 337 | 报表/功能参数（如 RMARKER 户口控件） |
| mPrintoutAlign | 394 | 打印预览字段坐标（历史 Comp 33 等） |
| mLookUp | 244 | 字典 |
| mFunction / mRoleFunction | 824 / ~2610 行量级 | 菜单权限 |

→ 报表壳/打印对齐 **配置层** 比业务流水厚；空列表仍多因 **e\*** 事实 0。

---

## 5. 多 Catalog 有数粗扫

| 库 | 有行表（约） | 备注 |
|----|-------------:|------|
| RollsMary | 24+ | 登录种子 + SMS + 配置 |
| SUNERP | 2 | **PitShift=1** · TelebetCompSet=1 |
| RollsMary_Sync | 1 | eTableLog 类 |
| CRM | 0 | 结构空数据 |
| RollsMary_Operate | 0 | 结构空数据 |

---

## 6. 缺口矩阵增量

| 实体 | 状态 |
|------|------|
| eSMS / GetSMS | 黄→实测有数（0051） |
| eSMSDtl / GetSMSDtl* | **绿（只读）** |
| mSMSLex* / mSMSLanguage | **绿（配置）** |
| eUsrSMSTel / 短信组 | **灰/空** |
| mAgent / eRoll / eIOU | **灰** |

---

## 7. 边界

- 不宣称 L4（无客户端）  
- 不宣称「短信系统可发送」  
- 不宣称转码/借贷 L5  
- 历史 AgentCode/电话 **禁止** 贴入公开文档或外发  

---

## 8. 下一自治（可选）

1. mParam 按 FunctionCd 分组索引（报表壳只读）  
2. 多库空数据「E1 预期」一页纸（CRM/Operate）  
3. **停** 或 **客户端 L4**（用户）  
