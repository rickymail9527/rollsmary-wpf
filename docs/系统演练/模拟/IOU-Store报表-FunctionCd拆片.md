# IOU 借贷 · Store 存码报表 FunctionCd 拆片（纯静态）

> 承接：[`Accounting-报表FunctionCd地图.md`](./Accounting-报表FunctionCd地图.md) · [`Marker_DICJ与报表模板对照.md`](./Marker_DICJ与报表模板对照.md) · [`Marker模块-列表与报表地图.md`](./Marker模块-列表与报表地图.md) · [`Rolling报表-FunctionCd拆片.md`](./Rolling报表-FunctionCd拆片.md)  
> 实现：`Infos/Report/IOUReport/` · `StoreReport/` · 部分 CutPenalty/Freeze  
> 工厂：`ReportInfo.ExcelEntrance` · `ActiveReportEntrance`  
> 环境：干净库 **eIOU\* / eChip\* / eCapital\* = 0** → 报表无记录 = **E1 / IS\***。

---

## 0. 总览：两事实族

```text
① 借贷 IOU / Marker
   报表 *MARKER* / *IOU*
   → eIOUTran · eSpecialIOUTran · 罚息/冻 M 相关
   ≠ MARKERLST 业务列表（同事实，不同入口）

② 存码 Store / Chip / Capital
   报表 CHIPSTORE* / RCHIPTRAN*
   → eChipTran · eCapitalTran（Hold 等）
   ≠ FINANCIAL_CENTRE 码房 UI
```

| 入口 | 说明 |
|------|------|
| 报表中心 REPORTSUMMARY | ActionType=REPORT 授权 |
| Enquiry / 码房 / 贷款页列印 | 同一工厂 FunctionCd |
| DICJ | `*_DICJ` 类或结果硬滤 **HKD**（见 Marker_DICJ） |

---

## 1. 借贷 Marker / 特殊贷 · 核心 FunctionCd

### 1.1 主站借贷（普通 Marker）

| FunctionCd | 语义 | Excel 类 | 主数据方法 | 事实感 |
|------------|------|----------|------------|--------|
| **RMARKERRPT** | 借贷**现况** | ExRptMarkerReport | **GetMarkerReport** → GetRptMarker* | eIOUTran |
| **RMARKERRPT_DICJ** | 现况 DICJ | ExRptMarkerReport_DICJ | 同上；**仅 HKD** | 同上 |
| **RMARKERTRANRPT** | 借贷**提存** | ExRptMarkerTran | **GetMarkerTran2** | eIOU 流水 |
| **RMARKERTRANRPT_DICJ** | 提存 DICJ | ExRptMarkerTran_DICJ | 同上；**仅 HKD** | 同上 |
| **RMARKERLSTRPT** | 借贷现况**列表** | ExRptMarkerLst | Marker 列表族 SP | eIOU |
| **RMARKERLSTTRANRPT** | 借贷**还款**列表 | ExRptMarkerLstTran | 还款列表族 | eIOU |
| **RCOMMARKERLSTTRANRPT** | 综合还款列表 | 同上类 | 同上 | 综合 |
| **RMARKRETTYLSTRPT** / O / F | 归还**类别** | ExRptMarkerReturnTypeList | 归还类别 | eIOU |

PDF：`ActiveReportEntrance` 亦有 **RMARKERRPT** / **RMARKERTRANRPT**（AtRptMarker*）。

### 1.2 营运特殊贷 · 海外 · 综合

| FunctionCd | 语义 | Excel 类 | 构造参数 | 事实 |
|------------|------|----------|----------|------|
| **RSPECIALMARKERRPT** | 营运特殊贷现况 | ExRptSpecialMarkerReport | **pType="Y"** | eSpecialIOUTran |
| **RSPECMARKTRANRPT** | 营运提存 | ExRptSpecialMarkerTran | "Y" | 同上 |
| **RSPECMARKLSTRPT** | 营运现况列表 | ExRptSpecialMarkerLstReport | "Y" | 同上 |
| **RFORSPECIALMARKERRPT** | **海外**特殊贷现况 | SpecialMarkerReport | **pType="F"** | 同上 |
| **RFORSPECMARKTRANRPT** | 海外提存 | SpecialMarkerTran | "F" | 同上 |
| **RFORSPECMARKLSTRPT** | 海外列表 | SpecialMarkerLst | "F" | 同上 |
| **RCOMMARKERRPT** | **综合**借贷现况 | ExRptComMarkerReport | — | 普通+特殊汇总感 |
| **RCOMMARKERTRANRPT** | 综合提存 | ExRptComMarkerTran | — | 同上 |
| **RCOMMARKERLSTRPT** | 综合列表 | ExRptComMarkerLst | — | 同上 |
| **RCOMMARKRETTYLSTRPT** | 综合归还类别 | ExRptComMarkerReturnTypeList | — | 同上 |

```text
Special 构造第二参：
  "Y" = 营运特殊贷
  "F" = 海外特殊贷
  普通 Marker 报表不用该参（走 GetMarkerReport / "N" 路径）
```

### 1.3 截息 · 罚息 · 冻 M（索引）

| FunctionCd | 类感 | 备注 |
|------------|------|------|
| RMARKERCUTPENALTYLSTRPT | ExRptMarkerCutPenaltyLstReport | 普通截息列表 |
| ROPSPECMARKERCUTPENALTYLSTRPT | Special…CutPenalty (Y) | 营运截息 |
| RFORSPECMARKERCUTPENALTYLSTRPT | Special…CutPenalty (F) | 海外截息 |
| RCOMMARKERCUTPENALTYLSTRPT | Com…CutPenalty | 综合截息 |
| RSPLITIOUPENALTYSTATUS | ExRptSplitIOUPenaltyStatus | 拆息明细 |
| **RIOUPENALTYSTARPT** | ExRptIOUPenaltyStatus / AtRptIOU2 | M 息现况 |
| RIOUPENASETTLERPT | ExRptIOUPenaltySettle | M 息归还 |
| RFREEZESTATUSRPT / RFREEZESETTLERPT | Freeze* | 冻 M 现况/归还 |

### 1.4 Enquiry 风格 IOU1/2

| FunctionCd / 名 | 类 | SP |
|-----------------|-----|-----|
| ExRptIOU1 / AtRptIOU1Report | 借贷细 | **GetRptIOUTran** |
| ExRptIOU2 / AtRptIOU2Report | 借贷总 SUM | GetRptIOUTran("SUM",…) |

常与 **IOU 查询** Tab 列印绑定，不一定挂报表树同名码。

---

## 2. 存码 Store · 核心 FunctionCd

### 2.1 现况 / 细数 / 出入

| FunctionCd | 语义 | Excel 类 | 主数据方法 | 事实感 |
|------------|------|----------|------------|--------|
| **CHIPSTORE2RPT** | 存码现况**总**数 | ExRptChipStore2 或 **2F**（SearchType FI/FY/FF） | **GetRptChipTranSum** | eChip 汇总 |
| **CHIPSTORE2RPT_DICJ** | 总表 DICJ | ExRptChipStore2_DICJ | 同上 | HKD/模板 |
| **CHIPSTORE1RPT** | 存码**细** | ExRptChipStore1 | **GetRptChipTranDtl** | eChip 明细 |
| **CHIPSTORE1RPT_NOLINEGRP** | 细表无线组 | AtRptChipStore1…NoLineGrp | 同族 | PDF |
| **RCHIPTRANRPT** | 存码**出入**（多形态） | 见下表 pType 分流 | **GetChipCapitalTranByType** | Chip/Capital |
| **RCHIPTRANRPT_DICJ** | 出入 DICJ | ChipTran*_DICJ（I/B） | 同上 | HKD 模板 |
| **RRPTMTHINTERESTRPT** | 已派月息 | ExRptMthInterest | 月息 SP 族 | 利息 |
| **STORETYPETRANLSTRPT** | 存卡类转换 | ExRptStoreTypeTranLstReport | 类型转换 | 转换流水 |

### 2.2 RCHIPTRANRPT · pType 分流（关键）

```text
pType = DepCondSearchType：
  I  → ExRptChipTranReport        存码出入
  B  → ExRptChipTranBReport       存卡 B
  M  → ExRptCapitalTranReport     本金/Capital
  TB → ExRptCustChipTranTBReport  客 TB
  其它 → ExRptCapitalTranBReport  本金 B
```

DICJ：`RCHIPTRANRPT_DICJ` 仅显式 **I / B** 两支。

### 2.3 CHIPSTORE2 · pSearchType 分流

```text
pSearchType ∈ { FI, FY, FF } → ExRptChipStore2F（模板 RptChipStore2_F 等）
其它 → ExRptChipStore2（_M / _TB / 默认 xlsx）
```

---

## 3. 与业务 UI 边界

| 业务 | FunctionCd | 与报表 |
|------|------------|--------|
| 贷款列表 | MARKERLST / _DICJ | 同 eIOU；报表 RMARKER* 另入口 |
| 特殊贷列表 | SPECIALMARKERLST_F/Y | 对应 RFOR* / RSPEC* |
| 码房 | FINANCIAL_CENTRE | 写出 eChip/eCapital → 报表才有数 |
| 存码状况 Enquiry | 多 Tab | 列印 CHIPSTORE* / RCHIPTRAN* |
| 转码报表 | ROLLING* | **另一事实 eRoll**（Rolling 拆片） |

```text
贷款列表有行 ≠ 报表授权有 RMARKERRPT
码房提交成功 ≠ 立刻有 CHIPSTORE 行（看日期/类型过滤）
DICJ 报表只有 HKD ≠ eIOU 丢了非 HKD（硬滤）
```

---

## 4. DICJ 速查（借贷/存码）

| 码 | 行为 |
|----|------|
| RMARKERRPT_DICJ / RMARKERTRANRPT_DICJ | 独立类；结果 **Curr==HKD** |
| CHIPSTORE2RPT_DICJ / RCHIPTRANRPT_DICJ | 独立类/模板 `_DICJ` |
| 选项 pSource | 尝试 `*_DICJ` 类型回退 |

详：`Marker_DICJ与报表模板对照.md` §3。

---

## 5. 干净环境必挂 IS1–IS10

| 码 | 条件 | 现象 |
|----|------|------|
| **IS1** | 无 REPORT 授权 | 树无 RMARKER/CHIP* |
| **IS2** | mParam 空 | 参数面板空 |
| **IS3** | eIOU=0 | 借贷报无记录 |
| **IS4** | eChip/eCapital=0 | 存码报无记录 |
| **IS5** | pType/SearchType 错 | 错模板/空支 |
| **IS6** | DICJ 非 HKD 期望 | 「丢数」实为硬滤 |
| **IS7** | 混用普通/特殊/海外码 | 开错 Special pType |
| **IS8** | 列表有数报表空 | 过滤日期/状态/厅 |
| **IS9** | 模板未部署 | 导出异常 |
| **IS10** | 与转码/佣金混判 | 错查 eRoll/Que |

```text
判决序：
  1) 借贷还是存码？
  2) 树有码？→ 权限
  3) 无记录？→ COUNT eIOU 或 eChip（IS3/4）再查过滤
  4) DICJ 只有 HKD？→ IS6 先于「SP 坏」
```

---

## 6. VERIFY（有库）

```sql
-- 事实规模
SELECT COUNT(*) AS iou FROM eIOUTran;           -- 表名以库为准
SELECT COUNT(*) AS special_iou FROM eSpecialIOUTran;
SELECT COUNT(*) AS chip FROM eChipTran;
SELECT COUNT(*) AS capital FROM eCapitalTran;

-- 报表授权
SELECT mf.wFunctionCd
FROM mFunction mf
WHERE mf.wActionType='REPORT' AND mf.wStatus='A'
  AND (mf.wFunctionCd LIKE '%MARKER%' OR mf.wFunctionCd LIKE '%CHIP%'
       OR mf.wFunctionCd LIKE '%IOU%' OR mf.wFunctionCd LIKE 'STORE%')
ORDER BY 1;

-- 参数样例
SELECT wFunctionCd, wParamName FROM mParam
WHERE wFunctionCd IN ('RMARKERRPT','RCHIPTRANRPT','CHIPSTORE2RPT');
```

---

## 7. 源码锚点

| 项 | 路径 |
|----|------|
| Excel 工厂 | `ReportInfo.ExcelEntrance.cs` region 借贷 / 存码 |
| PDF 工厂 | `ReportInfo.ActiveReportEntrance.cs` RMARKER* · CHIPSTORE1 · RCHIPTRAN |
| IOU 实现 | `Infos/Report/IOUReport/*` |
| Store 实现 | `Infos/Report/StoreReport/*` |
| 截息 | `Infos/Report/CutPenaltyReport/*` |
| 模板 | `Wcf/ExcelTemplate/Rpt*Marker*` · `RptChip*` · `AtRptIOU*` |
| 业务列表 | Marker模块-列表与报表地图 · Agent-码房-Rolling |
| DICJ | Marker_DICJ与报表模板对照 |

---

## 8. 未展开

- 综合 ComMarker 与普通 Marker SP 字段 diff  
- 截息 AA77770 特殊账户逻辑  
- 月息 / 存卡类型转换全参数  
- Operate 库特殊贷选项源  

---

## 9. STOP

- **RMARKER* 读 eIOU；CHIP* 读 eChip/eCapital；与 eRoll/eSettle 分离。**  
- **DICJ 硬滤 HKD 不是丢单。**  
- 干净库空 = **E1**。  
