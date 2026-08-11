# Marker_DICJ 与报表模板对照（纯静态）

> 承接 [`Marker模块-列表与报表地图.md`](./Marker模块-列表与报表地图.md) 与 [`DICJ变体-Poker中心-EastBet外线流.md`](./DICJ变体-Poker中心-EastBet外线流.md)。  
> 本册：**贷款列表/详情 DICJ 变体** 与 **借贷/存码报表 `_DICJ` 模板** —— 仍共用主 SP 与 eIOU* 事实，差在 FunctionCd、开页 View、HKD 过滤与报表类名后缀。

---

## 0. 总览

| 维度 | 主路径 | DICJ 路径 |
|------|--------|-----------|
| 列表 FunctionCd | **MARKERLST** / MARKERLST_C | **MARKERLST_DICJ** |
| 详情 FunctionCd | MARKERDTLV2 / _CH / _F / _Y | **MARKERDTLV2_DICJ**（F/Y/CH 仍可切） |
| 列表 VM / View | `MarkerLstViewModel` / `MarkerLstView` | `MarkerLstViewModel_DICJ` / `MarkerLstView_DICJ` |
| 详情 VM / View | `MarkerDtlV2ViewModel` / `MarkerDtlV2View` | `MarkerDtlV2_DICJViewModel` / `MarkerDtlV2_DICJView` |
| 列表主 SP | **spq.GetIOUTran_ByCage** / BySearch | **相同** |
| 主事实 | **eIOUTran** (+arch) | **相同** |
| 全局 | 多币 / 多地 | `LoginInfo.wIsDICJ` → SetDICJ 仅 HKD/macau |

```text
DICJ Marker 列表空
  ≠ 换了 SP
  = 仍 eIOUTran + 滤光 + 菜单 MARKERLST_DICJ 授权
  + 全局非 HKD/非 macau 数据在客户端「看不见」
```

---

## 1. 如何进入 DICJ Marker

### 1.1 模式开关（与 0027 一致）

```text
登录 → LoginInfo.wIsDICJ = Check_RoleFunction("VIEW", "AGENT_SUMMARY_DICJ")
     → MainViewModel.SetDICJ() 裁剪币/公司/RollCombo
```

### 1.2 菜单与搜索跳转

| 入口 | 行为 |
|------|------|
| 菜单挂 **MARKERLST_DICJ** | 开 `MarkerLstViewModel_DICJ`；`SetFunctionCodeAndTitle` **固定** `FunctionCd = MARKERLST_DICJ`（不区分 _C 公司贷变体标题逻辑） |
| 全局搜索 Marker | `SearchMarkerViewModel`：`wIsDICJ` 时 VIEW 校验 **MARKERDTLV2_DICJ**，View 用 **MarkerDtlV2_DICJView** |
| 列表开详情 | `CreatePageMarkerDtl` → **仅** `MarkerDtlV2_DICJView`（主列表开主 View） |

常量（`ViewModelCode`）：

- `MARKERLST_DICJ = "MARKERLST_DICJ"`
- `MARKERDTLV2_DICJ = "MARKERDTLV2_DICJ"`

### 1.3 列表读链（与主相同）

```text
MARKERLST_DICJ
  → SearchPanel(FunctionCd)
  → GetIOUTran_ByCage / GetIOUTran_BySearch
  → ObservableCollection<GetIOUTran_ByCageResult>
  → 归还子表 GetIOUTran_Return (pTranType=R)
```

UI→Rt 与主路径同族（代理/状态/日期/公司厅柜/币/RefNo/线组/分页）——见 Marker 模块地图 §2。

---

## 2. 列表 / 详情行为差

### 2.1 FunctionCd 固定 vs 多变体

| | 主 `MarkerLstViewModel` | `MarkerLstViewModel_DICJ` |
|--|-------------------------|---------------------------|
| SetFunctionCodeAndTitle | MARKERLST **或** MARKERLST_C（标题/页类型） | **始终 MARKERLST_DICJ**，PageType=IOU |
| 新建详情 | 按 FunctionCd 选 MARKERDTLV2 vs MARKERDTLV2_CH | 代码仍写「FunctionCd==MARKERLST 则 V2 else CH」——在 DICJ 上 **FunctionCd 是 MARKERLST_DICJ**，比较 **不等于 MARKERLST** → 易走 **MARKERDTLV2_CH** 分支（静态坑） |
| 开页 View | MarkerDtlV2View | **强制** MarkerDtlV2_DICJView |

**必挂 MD1：** DICJ 列表新建/编辑若落到 CH 类型或权限查 CH，而菜单只授 MARKERDTLV2_DICJ → 灰钮/失败。

### 2.2 详情 DICJ

```text
MarkerDtlV2_DICJViewModel
  默认 FunctionCd = MARKERDTLV2_DICJ
  可按入参切 MARKERDTLV2_Y / _F / _CH
  写路径仍 TransferCentre + MarkerService Set*（与主同族 SP）
  开关：IS_ENABLE_MARKERV2、IS_ENABLE_MARKERV2_IOUSOURCE、IS_ENABLE_MARKERV2_AUTO
```

与主差异（产品向）：XAML/字段展示更收；**无**主站部分外线/自动贷开关交叉（`IsEnabled_Auto` 不排除 POKERCENTREDTL 等主站特判时需对照主文件）。

### 2.3 主列表 XAML 提示

- 主列表代理名列可绑 **ShowNameColumn** 保密点击。  
- DICJ 列表仍显示 `wAgentCName` / `wBorrower` 等列（以 XAML 为准）；**敏感列授权**仍走 RoleFunction SEARCH_SECRET（主站对 MARKERLST 有 ShowNameColumn 检查；DICJ 需菜单 FunctionCd 对齐）。

---

## 3. 报表 `_DICJ` 模板

### 3.1 解析规则（ReportSummary）

```text
LoginInfo.wIsDICJ == true
  → 选项类名 pSource 尝试 pSource + "_DICJ"
  → 类型不存在则回退主类
  → Excel 报表实现类同理：ExRptXxx_DICJ
```

锚点：`ReportSummaryViewModel` 中 `pSource += "_DICJ"`；`SetDICJ(pFunctionCd, paramList)` 裁参数。

### 3.2 借贷 / 存码 DICJ 实现类（仓库内）

| 类 | 路径 | 数据 SP / 方法（与主同族） | DICJ 特化 |
|----|------|---------------------------|-----------|
| **ExRptMarkerReport_DICJ** | `RollsMary.Data/Infos/Report/IOUReport/` | GetMarkerReport → **spq.GetRptMarker*** | 结果 **只保留 wCurrCode==HKD**（全码见 [IOU-Store报表-FunctionCd拆片](./IOU-Store报表-FunctionCd拆片.md)） |
| **ExRptMarkerTran_DICJ** | 同上 | GetMarkerTran2 | **仅 HKD** 入字典 |
| ExRptChipTranReport_DICJ | StoreReport | Chip 报表族 | 模板/列 DICJ |
| ExRptChipTranBReport_DICJ | StoreReport | 存卡 | |
| ExRptChipStore2_DICJ | StoreReport | 码房 | |
| AtRptRollingDetailsReport_DICJ | RollingReport | 转码明细 | |
| Excel 模板 | `RollsMary.Wcf/ExcelTemplate/RptChipTranTemp_DICJ.xlsx` 等 | 文件后缀 _DICJ | |

### 3.3 报表参数裁剪（SetDICJ）

| FunctionCd | DICJ 行为 |
|------------|-----------|
| **ROLLING1RPT** | 去掉 pShowTour、pRtnCur、pIsCompAcc、pIsSCMTelB、特殊账、EasyBet 等参数；GroupByMType 标签加 `_DICJ` |
| **ROLLING2RPT** / **ROLLING2RPT_DICJ** | 去掉 pShowTour |
| 多报表 UI | `IsShowChipType` / PlayType / DoubleIdentity → **DICJ 时 false** |

### 3.4 选项列表后缀

- `RollSourceLst_DICJ` / `PenaltyTypeLst_DICJ` / `DepCondSearchTypeLst_DICJ`  
- 解析失败回退无后缀类。

---

## 4. 与全局 DICJ 叠加（演示数据）

```text
SetDICJ：
  Currency / RollCombo / MCHIP → 仅 HKD
  UcCompany → macau 且非 Comp 95
报表 DICJ：
  再滤结果集 CurrCode == HKD
Marker 列表 SP：
  仍可返回多币，但 UI/全局已难选非 HKD
```

| 现象 | 判 |
|------|-----|
| 主站有非 HKD 贷、DICJ 报表空 | 报表 HKD 硬滤（非 eIOU 空） |
| DICJ 列表空、主站同库有数 | 公司/厅柜被 SetDICJ 裁掉 → 滤光 **E3** 或菜单未挂 MARKERLST_DICJ |
| 有 eIOU 无菜单 | **MARKERLST_DICJ** 未授权（DJ2 族） |
| 新建详情权限失败 | MD1 FunctionCd 比较坑 |

---

## 5. 必挂码 MD1–MD8

| 码 | 条件 |
|----|------|
| MD1 | DICJ 列表 FunctionCd≠MARKERLST 导致详情/CH 分支错 |
| MD2 | 菜单无 MARKERLST_DICJ / MARKERDTLV2_DICJ |
| MD3 | eIOUTran 空（与主站 ML1 同） |
| MD4 | SetDICJ 后公司/币滤光 0 行 |
| MD5 | 报表类无 `_DICJ` 回退主类但仍 HKD 预期不符 |
| MD6 | GetRptMarker* 有多币、DICJ 报表只出 HKD 以为「丢数」 |
| MD7 | IS_ENABLE_MARKERV2 关 → 旧 Dtl 路径与 DICJ View 不一致 |
| MD8 | 搜索跳转 VIEW 校验 FunctionCd 与角色不一致 |

---

## 6. VERIFY（有库时）

```sql
-- 事实与主路径相同
SELECT COUNT(*) AS iou FROM eIOUTran;
SELECT COUNT(*) AS iou_hkd FROM eIOUTran WHERE wCurrCode = 'HKD';

-- 角色是否 DICJ + Marker DICJ 菜单（表名以现场 RoleFunction 为准）
-- FunctionCd IN ('AGENT_SUMMARY_DICJ','MARKERLST_DICJ','MARKERDTLV2_DICJ')
```

UI：DICJ 账号登录后币种仅 HKD；开贷款管理是否进 `MarkerLstView_DICJ`；导出借贷报表是否仅 HKD 分页。

---

## 7. 源码锚点

| 项 | 路径 |
|----|------|
| 列表 DICJ | `RollsMary.Marker/ViewModel/MarkerLstViewModel_DICJ.cs` |
| 详情 DICJ | `RollsMary.Marker/ViewModel/MarkerDtlV2_DICJViewModel.cs` |
| View | `View/MarkerLstView_DICJ.xaml` · `MarkerDtlV2_DICJView.xaml` |
| 搜索路由 | `RollsMary.Core/.../SearchMarkerViewModel.cs` |
| wIsDICJ | `LoginViewModel` · `MainViewModel.SetDICJ` |
| 报表 DICJ | `ExRptMarkerReport_DICJ.cs` · `ExRptMarkerTran_DICJ.cs` |
| 报表装配 | `ReportSummaryViewModel`（pSource `_DICJ` / SetDICJ） |
| 模板 xlsx | `RollsMary.Wcf/ExcelTemplate/*_DICJ.xlsx` |
| SP | `spq.GetIOUTran_ByCage` · `spq.GetRptMarker*`（与主共享） |

---

## 8. 未展开

- MarkerLst XAML 列级逐列 diff  
- 每张报表 SP 参数全表  
- SCMv3 WebAPI 与 bFlowCd 细报文（另册）  
