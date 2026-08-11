# eSMS · Docker 只读地图（有数 · 非 L5 业务世界）

> 对照静态：`SMSEnquiry-多FunctionCd拆解.md`  
> 探测脚本：`eSMS-GetSMS探测.sql`  
> 环境：Docker `rollsmary-sql` · 2026-07-27  
> **警告：** 2015 残留短信 **未脱敏**（姓名/电话/组名）→ 证据只记 **类型/计数/日期**，不贴 `wMessage` 原文。

---

## 1. 结论（先看）

| 命题 | Docker 证据 | 宣称边界 |
|------|-------------|----------|
| 主库有短信事实 | eSMS **4712** · eSMSDtl **5433** · eSMSMessage **6772** | 有数 |
| arch / SUNERP.SMS | **0 / 0** | 本环境三源并集 ≈ **仅 eSMS** |
| `spq.GetSMS` 宽日期 + normal | **wCnt=1831**（页 15 行） | **列表可非空** |
| UI 默认近 3 天（今天） | **wCnt=0** | **S5 坐实**：旧数据必空 |
| 转码/借贷 L5 | mAgent/eRoll 仍 0 | **不**因 eSMS 宣称 L5 |

一句话：**Enquiry→GetSMS 在 Docker 上可对 2015 残留查出行；客户端若日期仍是近 3 天，画面仍空。**

---

## 2. 调用链（静态 + 本环境）

```text
菜单 SMSENQUIRY / TELB… / OPERATE… / …
  → SMSEnquiryViewModel.LoadData
  → EnquiryInfo.GetSMS
  → spq.GetSMS
       eSMS ∪ arch.vwSMS ∪ SUNERP.dbo.SMS
       + eSMSDtl 联接（无明细的主档会被滤掉）
```

| 菜单 FunctionCd | IsSpecial | pSMSType | 本库 GetSMS wCnt（2015-05～2017-06 · 脚本复跑） |
|-----------------|-----------|----------|-----------------------------------------------:|
| SMSENQUIRY | N | `''`（排除特殊前缀） | **1831** |
| TELBSMSENQUIRY | Y | `%SMS_TELB_%` | **652** |
| OPERATESMSENQUIRY | Y | `SMS_OPERATE_%` | **5** |
| FOREIGNSMSENQUIRY | Y | `SMS_FOREIGN_%` | **8** |
| CRMSMSENQUIRY | Y | `%CRM%` | **0** |
| SCMV3SMSENQUIRY | Y | `%SMS_SCMV3_%` | **0** |
| BPLAYSMSENQUIRY | Y | `SMS_BPLAY_%` | **0** |
| （对照）Y + `%%` | Y | 宽匹配 | **2496** |
| （对照）Comp=10 + N | N | | **850** |
| （对照）UI 近 3 天 + N | N | | **0** |

admin 对 `*SMS*` Function 授权行 ≈ **24**（含 MENU/SEARCH/RESET 等）。

---

## 3. 事实表分布（脱敏）

### 3.1 规模与时间

| 表 | COUNT | min～max `wCurDateTime` |
|----|------:|-------------------------|
| eSMS | 4712 | **2015-01-14** ～ **2015-08-24** |
| eSMSDtl | 5433 | — |
| eSMSMessage | 6772 | — |
| SUNERP.dbo.SMS | 0 | — |
| arch.vwSMS | 0 | — |

### 3.2 类型 TOP（eSMS 全表）

| wType | n |
|-------|--:|
| SMS_ACCOUNTTYPE | 1719 |
| SMS_IOU | 899 |
| SMS_ROLLING_CASH | 319 |
| SMS_SHAREROLLING_MACAU | 226 |
| SMS_STORE | 203 |
| SMS_TELB_BUYCHIP | 181 |
| SMS_WELCOME | 180 |
| SMS_IOURTN | 177 |
| SMS_TELB_NEWCUSTOMER | 169 |
| SMS_TELB_EXIT | 133 |
| … | … |

### 3.3 公司 / 状态

| wCompNo | n | 备注 |
|--------:|--:|------|
| **10** | 2770 | 与演示主司一致 |
| 33 | 1134 | 历史公司号；组织种子未必含 |
| 30 | 407 | 同上 |
| 其它 | 少量 | |

| wStatus | n |
|---------|--:|
| Q | 4687 |
| C | 25 |

---

## 4. S 码在本库的验证

| 码 | 静态含义 | 本库 |
|----|----------|------|
| S1 | 三源皆空 | **否**（eSMS 有） |
| S2 | 无 SUNERP 且主库无 SMS | **否**（主库有；SUNERP 表在行 0） |
| S3 | normal 排除特殊 | **是**：N=1831 vs Y+%%=4077 |
| S4 | special like 不匹配 | CRM/SCMv3/BPLAY → **0** |
| **S5** | 默认近 3 天 | **是**：今日窗 **0**；宽窗 N=1831 |
| S3 补充 | N vs Y+%% | 1831 vs **2496**（Dtl 联接后；非裸表 COUNT） |
| S6 | Comp 过严 | Comp=10 仍 850；历史司 33 需改下拉 |
| S7 | 无菜单权限 | admin 有 SMSENQUIRY 等 |
| S8 | SMS_MANUAL | 未本轮深测 |

---

## 5. 与 L4 / L5 边界

| 级别 | eSMS 能否支撑 |
|------|----------------|
| **L3 逻辑** | 已明白 + **sqlcmd 实测 GetSMS** |
| **L4 客户端** | 仍要 WCF/IIS；且须 **改日期到 2015** 或扩窗 |
| **L5「有画面数据」** | 仅 **短信 Enquiry 类** 在「宽日期」下可勾；**转码/借贷/户口列表仍 0** |

**禁止：** 因 eSMS 有数就写「业务已跑通 / L5 完成」。

---

## 6. 复现（sqlcmd）

```bash
docker exec -i rollsmary-sql /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P '***' -C -d RollsMary \
  -i /path/to/docs/系统演练/模拟/eSMS-GetSMS探测.sql
```

单发（normal 宽窗，**勿把结果贴到公开渠道**）：

```sql
EXEC spq.GetSMS -1,'',0,'','','','','','','',
  '2015-05-01','2017-06-10','N','','','',1,15,'';
```

---

## 7. 材料来源（已索引）

- `Doc/table_db/script_sms_data2015_08_24.rar`（见 `清单/历史残留数据包-再扫.md`）
- **无** 2024+ 新短信世界包；日期天花板 = 2015-08

---

## 8. 下一自治（可选）

1. GetSMSDtlById 抽 1 条（仍脱敏）  
2. SMS 词库 mSMSLex* 与模板只读  
3. 用户授权客户端：日期改 2015-08 再截图 → 才算 L4 旁证  
