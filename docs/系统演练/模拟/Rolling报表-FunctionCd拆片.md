# Rolling 报表 · FunctionCd 拆片（纯静态）

> 承接：[`Accounting-报表FunctionCd地图.md`](./Accounting-报表FunctionCd地图.md) · [`Marker_DICJ与报表模板对照.md`](./Marker_DICJ与报表模板对照.md) · 转码 Enquiry/SetRolling 地图  
> 实现目录：`RollsMary.Data/Infos/Report/RollingReport/`  
> 工厂：`ReportInfo.ExcelEntrance` · `ReportInfo.ActiveReportEntrance`  
> 环境：干净库 **eRoll\* 0 行** → 报表「无记录」= **E1/RR\***，不是报表壳坏了。

---

## 0. 总览

```text
菜单 / 报表树 FunctionCd (*RPT)
  → REPORTSUMMARY 动态 mParam
  → 打印 PDF (ActiveReport) 和/或 导出 Excel
  → 工厂 case FunctionCd → AtRpt* / ExRpt*
  → spq.GetRptRolling* / GetRollingSum* / GetRptRollRatioEnq …
  → 事实主族：eRollTran / eRollTranDtl（+ 代理/公司维表）
```

| 入口 | 说明 |
|------|------|
| **报表中心** | FunctionCd ActionType=**REPORT**（见 Accounting 地图） |
| **Enquiry 列印** | 转码查询等页调同一工厂码（如 ROLLING1/2） |
| **账房结存列印** | CounterBal 可直接打 **RROLLINGLISTDTLRPT** |
| **外部 API** | Finance/SUN WebAPI 可指定 `pReportType=ROLLING1RPT` |

**本拆片范围：** 主站转码总/细/日/列表/股东/开户地 + 查询日日月年表 + 查数易校验表。  
旁路（电投 SCMV3 转码报、扑克、KPI、业绩 RBUSINESSRPT）见 §4 索引。

---

## 1. 核心 FunctionCd 对照表

| FunctionCd | 语义 | Excel 类 | PDF (Active) 类 | 主 SP / Data 方法 | 模板 |
|------------|------|----------|-----------------|-------------------|------|
| **ROLLING1RPT** | 转码**总**数表 | **ExRptRolling1** | **AtRptRolling1Report** | **GetRptRollingSum** ← `GetRollingSum` | AtRptRolling1Temp.xlsx |
| **ROLLING2RPT** | 转码**细**数表 | **ExRptRolling2** | **AtRptRollingDetailsReport** | **GetRptRollRatioEnq** | AtRptRolling2Temp.xlsx |
| **ROLLING2RPT_DICJ** | 细数 DICJ | （走 PDF 主） | **AtRptRollingDetailsReport_DICJ** | 同上 SP | AtRptRolling2_dicj 模板 |
| **RROLLINGLISTDTLRPT** | 转码细数**列表** | **ExRptRollingListDtl** | — | **GetRollingListDtl** / 结果 GetRptRollingLstDtl | RptRollingListDtl.xlsx |
| （V2 列表） | 细列表 V2 | **ExRptRollingListDtlV2** | — | **GetRollingListDtlV2** | 同上族 |
| **RROLLINGDAILYRPT** | 转码**日**报 | **ExRptRollingDaily** | — | **GetRptRollingSumDaily** ← `GetRollingSumDaily` | RptRollingDaily.xlsx |
| **RROLLINGSHARERPT** | 股东/集团转码份额 | **ExRptRollingShare** | — | **GetRptRollingShare** | AtRptRollingShare*.xlsx |
| **ROLLINGOPENPLACERPT** | 开户地转码 | **ExRptRollingOpenPlace** | — | **GetRptRollingSummaryByShareGrp** | AtRptRollingOpenPlace.xlsx |
| **ROLLRPT** | 转码日/月/年数表（Enquiry） | **ExRptROLLRPT** | **AtRptRollRptReport** | **spq.GetRptRolling** | — |
| **rRollChkSum** | 查数易→转码校验合计 | **ExRptRollChkSum** | — | **spq.GetRollChkSum** | RptRollChkSum.xlsx |

### 1.1 同文件夹其它类（非上表主链）

| 类 | 用途感 | 入口感 |
|----|--------|--------|
| AtRptRollingAllReport | 组合 Rolling1 总表 | 旧 Rolling1/Rolling1a（工厂内注释） |
| ExRptRollingCenterListReport | 一条龙/存卡中心列表报 | 工厂另 case（Store 命名空间） |
| ExRptAgentFirstCheckInInfo | 首签/首次入住类 | 工厂 case（非 *RPT 主链） |
| RptProgramCentreSettle | 单场结算 | **PROGRAMCENTRESETTLERPT** |

---

## 2. 主链行为摘要

### 2.1 ROLLING1RPT · 总数

```text
参数（mParam / 类内）：代理层级、下线、公司/厅、日期或 YearMth、
  码种/币/玩法、是否含团/特殊账/EasyBet/电投…（DICJ 会裁）
→ GetRollingSum / GetRptRollingSum
→ 按币种分页/分 sheet 汇总转码万
```

| 点 | 说明 |
|----|------|
| 双通道 | 同码可 PDF **或** Excel |
| 数据空 | eRoll 无符合条件行 → 表头在、数据 0 |
| DICJ | SetDICJ 去掉 Tour/RtnCur/SCM/EasyBet 等参数；GroupByMType 标签加 `_DICJ` |
| TelB | 去掉跨公司信息参数 |

### 2.2 ROLLING2RPT · 细数

```text
→ GetRptRollRatioEnq（按代理/公司/厅/日期/YearMth/码…）
→ 明细行：现金/IOU/公司 IOU/月息/股本等
```

| 点 | 说明 |
|----|------|
| **ROLLING2RPT_DICJ** | 仅 Active 工厂；参数裁 `pShowTour`；模板 dicj |
| 与总数 | 同 Enquiry「存码细/总」Tab 常见配对 |

### 2.3 RROLLINGLISTDTLRPT · 列表

```text
→ GetRollingListDtl（或 V2）
→ 行级：转码时间、入数日、卡号、金额分解
```

账房 **CounterBal** 可直接调此码导出（带公司过滤）。

### 2.4 RROLLINGDAILYRPT · 日报

```text
→ GetRollingSumDaily / GetRptRollingSumDaily
→ 单日 + 公司/厅/代理层级
```

### 2.5 RROLLINGSHARERPT · 股东份额

```text
→ GetRptRollingShare(pTDate, LineGrp, …)
→ 模板双轨：IS_ENABLE_COMPGROUP_ROLLINGSHARE 时用 CompGroup 模板
```

### 2.6 ROLLINGOPENPLACERPT · 开户地

```text
→ GetRptRollingSummaryByShareGrp(YearMth, ShareGrpStr, …)
→ 公司组标签 XX/ZZ/JJ/EO 等硬编码映射感（源码内）
```

空 Share 选择：UI 对空选项有校验（ReportSummary 特判）。

### 2.7 ROLLRPT · 日/月/年（Enquiry 表）

```text
pType + 公司 + 代理区间 + 日期/年月/年
→ spq.GetRptRolling
```

### 2.8 rRollChkSum · 查数易

```text
代理 + YearMth → GetRollChkSum
→ 转码数总计校验（Agent 摘要侧）
```

---

## 3. 与业务 UI / 事实边界

| 业务 FunctionCd | 角色 | 与报表关系 |
|-----------------|------|------------|
| **ROLLINGENQUIRY** | 转码查询列表 | 可列印 → ROLLING1/2/ROLLRPT 等 |
| **COUNTERROLLING** | 账房转码 | 写 eRoll；成功后报表才有数 |
| **ROLLCENTERLST/DTL** | 一条龙 | 中心事实 ≠ 报表汇总 SP，但同源转码 |
| **GetRollEnq** 等 | Enquiry SP | 列表空 ≠ 报表码未注册 |

```text
转码成功（eRoll 有行）
  ≠ 报表立刻有数？ 是（读事实，无 Que）
  ≠ 佣金设定有数？ 否（要 SETSETTLEITEMSET 队列）
```

---

## 4. 旁路 FunctionCd（索引 · 不在 RollingReport 夹）

| FunctionCd | 域 | 备注 |
|------------|-----|------|
| RBUSINESSRPT | 业绩 | ExRptBusinessRolling；参数过滤同 Rolling 族 |
| RCOMPWINLOSSROLLINGRPT | 公司输赢+转码 | 月结汇率类型特判 |
| RLINEGRPROLLINGREPORT | 线组转码 | Accounting 线组 |
| RETELEBETROLLINGSUMSCMV3RPT | 电投 V3 | [Telebet-SCMV3报表-FunctionCd拆片](./Telebet-SCMV3报表-FunctionCd拆片.md) |
| POKERAGENTTOTALROLLING | 扑克 | PokerReport |
| RROLLINGGIFTRATING* | 礼遇评分 | 期间礼遇 |
| RMAXROLLINGKETRPT | Max key | — |
| PROGRAMCENTRESETTLERPT | 单场结算 | RptProgramCentreSettle |
| KPIMDCREDITROLLINGRATIORPT | KPI | 批额转码倍数 |
| RTOPVIPROLLTREERPT | VIP 转码树 | VIP 目录 |

---

## 5. 干净环境必挂 RR1–RR10

| 码 | 条件 | 现象 |
|----|------|------|
| **RR1** | 报表树无 ROLLING* 授权 | 中心看不到码（AR1 子类） |
| **RR2** | mParam 无该 FunctionCd | 参数面板空 |
| **RR3** | eRoll 0 行 | 导出无记录（E1） |
| **RR4** | 日期/期/公司过滤过窄 | 有转码仍无行 |
| **RR5** | DICJ 账号参数被裁后预期不符 | 少条件非 bug |
| **RR6** | 仅 Excel 实现无 PDF case | 打印失败/空 |
| **RR7** | 模板 xlsx 未部署 | 导出炸 |
| **RR8** | 混用佣金空与报表空 | 误查 Que |
| **RR9** | OPENPLACE Share 未选 | UI 拦 |
| **RR10** | V2 列表 vs V1 入口不一致 | 列集不同 |

```text
判决序：
  1) 报表树有 ROLLING1RPT？
  2) 参数有？→ mParam
  3) 导出无记录？→ COUNT eRoll 过滤条件（RR3/4）
  4) 不要先查 eQueProcs（佣金另册）
```

---

## 6. VERIFY（有库）

```sql
-- 结构
SELECT OBJECT_ID('spq.GetRptRollingSum'), OBJECT_ID('spq.GetRptRollRatioEnq'),
       OBJECT_ID('spq.GetRptRollingSumDaily'), OBJECT_ID('spq.GetRptRolling'),
       OBJECT_ID('spq.GetRollingListDtl'), OBJECT_ID('spq.GetRollChkSum');

-- 事实规模（干净库 0）
SELECT COUNT(*) AS roll_tran FROM eRollTran;  -- 表名以库为准
-- 或：SELECT COUNT(*) FROM eRoll; 

-- 报表目录是否授权
SELECT mf.wFunctionCd, mrf.wStatus
FROM mFunction mf
LEFT JOIN mRoleFunction mrf ON mrf.wFunctionCd=mf.wFunctionCd
  AND mrf.wActionType=mf.wActionType
WHERE mf.wActionType='REPORT'
  AND mf.wFunctionCd LIKE '%ROLL%'
ORDER BY 1;

-- 参数
SELECT wFunctionCd, wParamName, wParamType
FROM mParam WHERE wFunctionCd IN
  ('ROLLING1RPT','ROLLING2RPT','RROLLINGLISTDTLRPT','RROLLINGDAILYRPT');
```

---

## 7. 源码锚点

| 项 | 路径 |
|----|------|
| Excel 工厂 | `ReportInfo.ExcelEntrance.cs` region 转码报表 |
| PDF 工厂 | `ReportInfo.ActiveReportEntrance.cs` ROLLING1/2/ROLLRPT |
| 实现 | `Infos/Report/RollingReport/*` |
| Data 包装 | `ReportInfo.Part1/Part2` GetRollingSum* / GetRptRollRatioEnq |
| DICJ/TelB 参数 | `ReportSummaryViewModel.SetDICJ` / `SetTelB` |
| 模板 | `Wcf/ExcelTemplate/AtRptRolling*` · `RptRolling*` |
| 业务转码 | SetRollingV2 · CounterRolling · GetRollEnq 字典 |

---

## 8. 未展开

- GetRptRollingSum 全参数字典  
- ExRptRollingListDtlV2 与 V1 列 diff  
- 股东 Share 模板 CompGroup 开关全路径  
- 电投/扑克转码报拆片  

---

## 9. STOP

- **报表无数据先 COUNT 转码事实，再查权限/参数。**  
- **与佣金队列无关。**  
- 干净库空 = **E1 预期**。  
