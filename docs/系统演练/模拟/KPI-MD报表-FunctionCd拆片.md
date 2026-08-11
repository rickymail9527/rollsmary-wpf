# KPI · MD 业绩/佣金明细报表 FunctionCd 拆片（纯静态）

> 承接：[`MD杀数报表-FunctionCd拆片.md`](./MD杀数报表-FunctionCd拆片.md) · Settlement 佣金 · Master 权限  
> 实现：`Infos/Report/KPIReport/*` · Marketing `ExRptMDMemberKpi` / `ExRptMDManageKpi`  
> 工厂：`ReportInfo.ExcelEntrance` region **KPI報表** · Member/Manage KPI  
> 环境：干净库 **无 KPI 设定 / 无转码与借贷事实 / 无 MD 团队** → 表空 = **E1 / KPI\***。

---

## 0. 总览：三类 KPI 产物

```text
① 设定维护（业务 UI，非报表工厂主链）
   KPICOMMSETLST / KPIROLECOMMSET / KPITEAMTARGET*
   · RETURNMCOMMISSIONSETTING*
   → spa.SetKPICommSet · SetKPITeamTarget · eKPI* 设定表

② 期间汇总报表（报表中心 · 本册核心）
   KPIMD*RPT / RMDKPIRPT / RMDMANAGEKPIRPT
   → 按 pYearMth 汇总 MD 业绩/佣金/Marker/批额转码倍数

③ 导入模板
   ExKPICommSet_Template · ExKPIRoleCommSet_Template · ExKPITeamTargetCommSet_Template
```

| 对比 | MD 杀数 RMDWINLOSS* | KPI MD 报表 |
|------|---------------------|-------------|
| 粒度 | **单户** 画像 | **期间** 团队/全员网格 |
| 主参 | pAgentCodeIn | **pYearMth** |
| 引擎 | GetRptMDWinLoss* 多 Task | **GetRptMDKPI*** 或 **SetProcessMDKPIComm** |
| 用途 | 客户卡 | 考核/佣金核算导出 |

---

## 1. 核心期间报表 FunctionCd

### 1.1 佣金 / Marker / 业绩（KPIReport 夹）

| FunctionCd | 语义 | 类 | 数据引擎 | 模板 |
|------------|------|-----|----------|------|
| **KPIMDACHIEVEMENTDTLRPT** | MD **业绩明细**（转码佣维度） | KPIMDACHIEVEMENTDTLRPT | **GetRptMDKPIRollComm**(0, YearMth, IncludeProgram) | KPIRptAchievementDtl.xlsx |
| **KPIMDCOMMISSIONDTLRPT** | MD **佣金明细** | KPIMDCOMMISSIONDTLRPT(…,"") | **SetProcessMDKPIComm**(…, `"KPIMDCOMMISSIONDTLRPT"`, IncludeProgram) | KPIRptCommissionDtl.xlsx |
| **KPIMDCOMMISSIONDTLRPT_OP** | 佣金明细 **营运** | KPIMDCOMMISSIONDTLRPT(…,"Y") | SetProcess… `"…_OP"`，Program 固定 N | 同上 |
| **KPIMDCOMMISSIONSUMMARYRPT** | MD **佣金总表** | KPIMDCOMMISSIONSUMMARYRPT | SetProcess… `"KPIMDCOMMISSIONSUMMARYRPT"` | KPIRptCommissionSummary.xlsx |
| **KPIMDMARKERDTLRPT** | MD **Marker 明细** | KPIMDMARKERDTLRPT(…,"") | SetProcess… `"KPIMDMARKERDTLRPT"` | KPIRptMarkerDtl.xlsx |
| **KPIMDMARKERDTLRPT_OP** | Marker 明细 **营运** | …(…,"Y") | SetProcess… `"…_OP"` | KPIRptMarkerOpDtl.xlsx |
| **KPIMDAGENTYEARMTHRETURNLOSTRPT** | 周期**回头/流失**户 | ExRptAgentYearMthReturnLostRpt | **SUNKPI_GetAgentInLostLst** | KPIRptAgentReturnLossRpt.xlsx |
| **KPIMDCREDITROLLINGRATIORPT** | **批额转码倍数** | ExRptCreditRollingRatioRpt | **GetRptMDKPICreditRollingRatio** | — |

### 1.2 关键：SetProcessMDKPIComm

```text
spa.SetProcessMDKPIComm
  @pUsrRid
  @pYearMth
  @pTryRun           -- 默认 Y（过程内试算/产出）
  @pOutputType       -- 即报表 FunctionCd：
                       KPIMDCOMMISSIONDTLRPT / _OP
                       KPIMDCOMMISSIONSUMMARYRPT
                       KPIMDMARKERDTLRPT / _OP
  @pIncludeProgramRolling  -- Y 含 Program / N 不含 / O 仅 Program
```

| 点 | 含义 |
|----|------|
| **过程型报表** | 非简单 SELECT；在 SP 内按 KPI 设定 **现算** 佣金/出回 M 等 |
| OutputType | 同一 SP 多形态输出（明细/总表/Marker/营运） |
| 设定依赖 | 需 KPI 费率/职级/目标等主数据，否则结果全 0 或空（KPI3） |
| 事实依赖 | 转码 M 数、现金、借贷出回、活跃率等底层期数据 |

成就明细 **不走** SetProcess，而走 **GetRptMDKPIRollComm**（转码佣只读汇总）。

### 1.3 参数感

| 参数 | 用途 |
|------|------|
| **pYearMth** | 几乎全部 KPI 期间报必填感 |
| pIncludeProgramRolling | 是否含 Program 转码段 |
| pAgentCodeIn | 部分过滤（佣明细可选） |
| 掩码 | **MDREPORT_MASK_AGENTNAME** 户名 |

---

## 2. Member / Manage KPI 总览报

| FunctionCd | 语义 | 类 | 主方法 |
|------------|------|-----|--------|
| **RMDKPIRPT** | Member KPI | ExRptMDMemberKpi | **GetRptMDKPI**(0, YearMth, …) |
| **RMDMANAGEKPIRPT** | 管理/组长 KPI | ExRptMDManageKpi | GetRptMDKPI_Manage · _ByTarget · _ByTeam |

与 §1 明细报配套：总览看分，明细看构成。

---

## 3. 设定 UI 与导入模板（索引）

| FunctionCd / 模板码 | 作用 |
|---------------------|------|
| KPICOMMSETLST / DTL | 业绩佣金设置 |
| KPIROLECOMMSET | 职级佣金占成 |
| KPITEAMTARGETLST / DTL | 团队目标 |
| KPIRETURNMCOMMISSIONSETTING · RETURNMCOMMISSIONSETTING* | 回 M 设定 |
| ExKPICommSet_Template 等 | Excel **导入模板**（工厂 case 名即模板） |

无设定 → SetProcess 可跑但金额/率无意义（KPI3）。

---

## 4. 与杀数 / 业务边界

| 场景 | 先查 |
|------|------|
| 单户输赢画像 | MD 杀数 RMDWINLOSSRPT* |
| 本期团队佣金导出 | **本册 KPIMDCOMM*** |
| 转码有数佣金总表 0 | KPI 设定 / SetProcess 条件 / Program 开关 |
| Marker 明细有 IOU | eIOU 期发生；营运 _OP 另模板 |
| 主站出粮 eSettle | Settlement 册；KPI 是 MD 考核佣，非出粮单 |

---

## 5. 干净环境必挂 KPI1–KPI10

| 码 | 条件 | 现象 |
|----|------|------|
| **KPI1** | 无 REPORT 授权 | 树无 KPIMD* |
| **KPI2** | 无 pYearMth | 空/失败 |
| **KPI3** | 无 KPI 设定行 | 全 0 或空网格 |
| **KPI4** | 期无转码/借贷事实 | 业绩/Marker 空 |
| **KPI5** | spa.SetProcessMDKPIComm 缺 | 佣/Marker 导出炸 |
| **KPI6** | _OP 与主码混用 | 模板/算法不符 |
| **KPI7** | Program 开关错 | 段缺失像「丢数」 |
| **KPI8** | 团队/角色维空 | Manage KPI 空 |
| **KPI9** | 掩码开 | 户名 *（非数据丢） |
| **KPI10** | 与杀数单户混查 | 错码 |

```text
判决序：
  1) 期间报还是单户杀数？
  2) 有 YearMth + 授权？
  3) 佣/Marker → SetProcess 对象 + KPI 设定（KPI3/5）
  4) 业绩成就 → GetRptMDKPIRollComm + 转码期数据
  5) _OP 是否故意营运版？
```

---

## 6. VERIFY（有库）

```sql
SELECT OBJECT_ID('spa.SetProcessMDKPIComm'),
       OBJECT_ID('spq.GetRptMDKPIRollComm'),
       OBJECT_ID('spq.GetRptMDKPIIOUComm'),
       OBJECT_ID('spq.GetRptMDKPI'),
       OBJECT_ID('spq.GetRptMDKPI_Manage'),
       OBJECT_ID('spq.GetRptMDKPICreditRollingRatio'),
       OBJECT_ID('spq.GetKPICommSet');

SELECT mf.wFunctionCd FROM mFunction mf
WHERE mf.wActionType='REPORT' AND mf.wStatus='A'
  AND (mf.wFunctionCd LIKE 'KPIMD%' OR mf.wFunctionCd LIKE 'RMDKPI%')
ORDER BY 1;

-- 设定规模（表名以库为准）
-- SELECT COUNT(*) FROM …KPICommSet…;
SELECT wItemCode, wValue FROM mSysTable WHERE wItemCode LIKE 'MDREPORT%';
```

---

## 7. 源码锚点

| 项 | 路径 |
|----|------|
| 工厂 | `ReportInfo.ExcelEntrance.cs` KPI報表 · ExKPI* 模板 |
| 实现 | `Infos/Report/KPIReport/*` |
| Member/Manage | `MarketingReport/ExRptMDMemberKpi.cs` · ExRptMDManageKpi |
| 过程 | `spa.SetProcessMDKPIComm.sql` |
| 查询 | `spq.GetRptMDKPI*` · `GetRptMDKPIRollComm` · `GetRptMDKPIIOUComm[_OP]` |
| 设定 | `spa.SetKPICommSet` · `spq.GetKPICommSet` 等 |
| 模板 | `ExcelTemplate/KPIRpt*.xlsx` · `ExKPI*_Template.xlsx` |
| 杀数对照 | MD杀数报表-FunctionCd拆片.md |

---

## 8. 未展开

- SetProcessMDKPIComm 内费率公式与颜色档  
- KPI 设定 UI 字段字典  
- SUNKPI_* API 与报表差异  
- 团队目标导入校验  

---

## 9. STOP

- **KPI 期间报 ≠ 杀数单户报。**  
- **佣金/Marker 明细靠 SetProcess 现算，依赖设定+业务期数据。**  
- **_OP 是营运分支，不是笔误。**  
- 干净库空 = **E1**。  
