# MD 杀数 · 客户画像报表 FunctionCd 拆片（纯静态）

> 承接：[`Accounting-报表FunctionCd地图.md`](./Accounting-报表FunctionCd地图.md) · [`Operate报表-FunctionCd拆片.md`](./Operate报表-FunctionCd拆片.md) · Agent 摘要地图  
> 实现：`Infos/Report/OtherReport/ExRptMDWinLoss*.cs` · `RptMDWinLossV3–V5`（PDF）  
> 工厂：`ReportInfo.ExcelEntrance` region **MD - 殺數報表** · `ActiveReportEntrance` V3–V5  
> 环境：干净库 **无 mAgent 跟进/信贷/月明细** → 画像空 = **E1 / MD\***；不是报表壳坏了。

---

## 0. 总览

```text
报表中心 / MD 菜单
  → FunctionCd RMDWINLOSSRPT[ V2–V5 ]
  → 必选 pAgentCodeIn（单户画像为主）
  → 并行 Task 拉：基本信息 + 信贷 + 月转码/输赢明细 +（V2+）关系/标签/接触…
  → Excel 多 Sheet / PDF（V3+）
  → 权限细项 GetActionAuthority_ReportPermission（V5 显式）
```

| 定位 | 说明 |
|------|------|
| **杀数报** | 单代理 MD 视图：输赢、转码、回 M、信贷、接触等 **客户卡式** 报表 |
| **非** | 营运场上下数 ROPERATE*、赌场 RCOMPWINLOSS*、转码 ROLLING1RPT |
| 版本 | V1→V5 字段与并行 SP **递增**；生产以菜单挂到的最新码为准 |

---

## 1. 杀数主链 FunctionCd

| FunctionCd | 语义 | Excel 类 | PDF 类 | 模板 |
|------------|------|----------|--------|------|
| **RMDWINLOSSRPT** | 杀数 V1 | ExRptMDWinLoss | — | RptMDWinLossForm.xlsx |
| **RMDWINLOSSRPTV2** | 杀数 V2 | ExRptMDWinLossV2 | — | RptMDWinLossFormV2.xlsx |
| **RMDWINLOSSRPTV3** | 杀数 V3 | ExRptMDWinLossV3(…, "EXCEL") | RptMDWinLossV3 | RptMDWinLossFormV3.xlsx |
| **RMDWINLOSSRPTV4** | 杀数 V4 | ExRptMDWinLossV4(…, "EXCEL") | RptMDWinLossV4 | RptMDWinLossFormV4.xlsx |
| **RMDWINLOSSRPTV5** | 客户报 V2 / 杀数 V5 | ExRptMDWinLossV5(…, "EXCEL") | RptMDWinLossV5 | RptMDWinLossFormV5.xlsx |

```text
Excel 工厂 V3–V5：构造第二参 "EXCEL"
PDF 工厂：RptMDWinLossV3/V4/V5（OtherReport）
V1/V2：以 Excel 为主
```

### 1.1 版本能力递增（静态）

| 版 | 核心数据调用（摘要） |
|----|----------------------|
| **V1** | GetRptMDWinLossInfo · GetAgentCredit_AgentCodeIn(…,"MD") · **GetRptMDWinLossMthDtl** · 证件照 |
| **V2** | Info**V2** · GetAgentRelation · CreditV2 · MthDtl · CreditPreset · **GetRptMDLabel** · ContactCount/Dtl · 照片 |
| **V3** | V2 信息族 + MDAgentRelation · Gift · SuggestCompAmt · MDAsset · LastCheckIn · Point · CreditHistory · 接触加长… |
| **V4** | **GetRptMDV4WinLossInfo** · V4 专：CompInfo · GamingProduct · UnFinishedComplaint · OtherInfo · CheckIn · LastTran · CreditControl* · **GetRptMDV4WinLossMthDtl** · V4Label · SUNERP ExtSummary/Program 等 |
| **V5** | V4 路径演进 + **GetRptMDV5***（贡献/累计表现等）· **GetActionAuthority_ReportPermission("RMDWINLOSSRPTV5")** 控栏/块 |

月明细主轴各版多共享或分支：

- `GetRptMDWinLossMthDtl` / `GetRptMDV4WinLossMthDtl`  
- 源控：`spq.GetRptMDWinLossMthDtl` · `spq.GetMDWinLossMthDtl` · `*_ByYear`  

### 1.2 关键参数感

| 参数 | 作用 |
|------|------|
| **pAgentCodeIn** | 必填级：单户 RID/码 |
| pShowSubLevel | 是否含下线 |
| pLocation / pYear / pMonth | V3+ 资产/建议额/期过滤 |
| pLineGrp | 信贷等过滤 |

无代理 → 导出无意义（MD1）。

---

## 2. 同区 MD 报表（杀数邻码）

| FunctionCd | 语义 | 类 | 主方法 |
|------------|------|-----|--------|
| **RMDBUSINESSRPT** | MD 业务/团队业绩 | ExRptMDBusiness | GetRptMDBusinessInfo · GetRptMDBusinessAmt · Team… |
| **RMDASSISTRPT** | MD **助理**业绩 | ExRptMDAssist | **GetRptMDBusinessAssit** |
| **MDCOMMFOLLOWRPT** | 业绩**归属** | ExRptMDCOMMRpt | **GetRptMDCommFollow** |
| **RMDCONTACTNOTESRPT** | 户口**接触**笔记 | ExRptMDContactNotes | GetRptMDContactNotes 族 |
| **RMDCONTACTTRANLSTRPT** | 接触事务列表 | Marketing 实现 | GetRptMDContactTranList |
| **RMDKPIRPT** | Member KPI | ExRptMDMemberKpi | GetRptMDKPI* |
| **RMDMANAGEKPIRPT** | 管理/组长 KPI | ExRptMDManageKpi | GetRptMDKPI_Manage 等 |
| **MDAGENTINFO** | 客户背景资料 | ExRptMDAgentInfo / RptMDAgentInfo | GetRptMDAgentDetailInfo 等 |
| **RAGENTDATARPT** | 客户数据表 | ExRptAgentData | 与杀数同 region |

### 2.1 KPI 明细 → 专册

期间 KPI 佣金/业绩/Marker 全码见 **[KPI-MD报表-FunctionCd拆片.md](./KPI-MD报表-FunctionCd拆片.md)**（`SetProcessMDKPIComm` · `_OP` 支）。

开关：`MDREPORT_MASK_AGENTNAME` 等 mSysTable 可掩码户名（助理/归属报已用）。

---

## 3. 与业务事实边界

| 数据 | 用途 |
|------|------|
| mAgent / 关系 / 标签 | 画像头 |
| eCredit* / Preset | 信贷块 |
| 转码/输赢月汇总 SP | 杀数明细表（**读汇总**，非 ROLLING1 工厂） |
| 接触/礼遇/入住 | V2+ 扩展块 |
| eIOU | KPI Marker 明细另码，非杀数主 Sheet 必显 |

```text
Agent 摘要列表空 ≠ 杀数码未注册
杀数无月明细 ≠ 转码报表 ROLLING1 无授权
V5 栏位缺 ≠ 整表失败（可能权限 ReportPermission）
```

---

## 4. 干净环境必挂 MD1–MD10

| 码 | 条件 | 现象 |
|----|------|------|
| **MD1** | 无 pAgentCodeIn / 代理不存在 | 空表或头信息空 |
| **MD2** | 无 REPORT 授权 | 树无 RMDWINLOSS* |
| **MD3** | mParam 空 | 参数不全 |
| **MD4** | GetRptMDWinLossInfo* 0 | 头档空（E1） |
| **MD5** | MthDtl 0 | 有头无月网格 |
| **MD6** | 信贷表空 | 信贷块空 |
| **MD7** | V4/V5 专 SP 缺 | 新版导出炸、旧版可用 |
| **MD8** | V5 无 ReportPermission | 栏/块被裁 |
| **MD9** | 证件/照片存储空 | 图位空白 |
| **MD10** | 与营运 WL 混查 | 错库/错码 |

```text
判决序：
  1) 菜单是 V几？→ 对应该 ExRpt 与 SP 族
  2) 有代理？→ MD1
  3) 头空 / 月空 / 信贷空 → 分 COUNT（MD4–6）
  4) 仅新版挂 → 查 V4/V5 对象是否部署（MD7）
```

---

## 5. VERIFY（有库）

```sql
-- 结构
SELECT OBJECT_ID('spq.GetRptMDWinLossInfo'), OBJECT_ID('spq.GetRptMDWinLossInfoV2'),
       OBJECT_ID('spq.GetRptMDWinLossMthDtl'), OBJECT_ID('spq.GetRptMDV4WinLossInfo'),
       OBJECT_ID('spq.GetRptMDV4WinLossMthDtl'), OBJECT_ID('spq.GetRptMDV5WinLossInfo');

-- 授权
SELECT mf.wFunctionCd FROM mFunction mf
WHERE mf.wActionType='REPORT' AND mf.wStatus='A'
  AND mf.wFunctionCd LIKE 'RMD%'
ORDER BY 1;

-- 参数
SELECT wFunctionCd, wParamName FROM mParam
WHERE wFunctionCd LIKE 'RMDWINLOSSRPT%';
```

---

## 6. 源码锚点

| 项 | 路径 |
|----|------|
| Excel 工厂 | `ReportInfo.ExcelEntrance.cs` MD 殺數 / Business / Assist / KPI |
| PDF | `ActiveReportEntrance` RMDWINLOSSRPTV3–V5 |
| 实现 | `OtherReport/ExRptMDWinLoss*.cs` · `RptMDWinLossV3–V5.cs` |
| Data | `ReportInfo.cs` GetRptMD* · GetRptMDV4* · GetRptMDV5* |
| SP | `spq.GetRptMDWinLoss*` · `GetRptMDV4*` · `GetRptMDV5*` · `GetRptMDBusiness*` |
| 模板 | `ExcelTemplate/RptMDWinLossForm*.xlsx` |
| KPI | `Infos/Report/KPIReport/*` |
| 掩码 | mSysTable **MDREPORT_MASK_AGENTNAME** |

---

## 7. 未展开

- V3–V5 各 Sheet 字段级 diff 表  
- ReportPermission ActionType 字典  
- KPI 全码与目标设定模板  
- SUNERP MD V4 Ext 表结构  

---

## 8. STOP

- **杀数 = 单户 MD 画像**，不是场次营运上下数。  
- **版本码勿混**；V5 另有权限裁剪。  
- 干净库空 = **E1**。  
