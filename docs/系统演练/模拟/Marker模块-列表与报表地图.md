# Marker 模块 · 列表 / 特殊贷 / 批额 / 报表（纯静态）

> 程序集：`RollsMary.Marker`（业务列表）+ 报表侧 `spq.GetRptMarker*`  
> 与 Enquiry 的 **IOU_IOEnquiry** 不同入口，但共享 **eIOUTran / eSpecialIOUTran** 事实族。

---

## 1. 总览

| 界面 / FunctionCd | SP（主） | 主事实 | 说明 |
|-------------------|----------|--------|------|
| **MARKERLST** / MARKERLST_C | **spq.GetIOUTran_ByCage** | **eIOUTran** (+arch) | 贷款管理列表；C=公司贷变体 |
| 快捷搜索 | spq.GetIOUTran_BySearch | eIOUTran | 按 RefNo/代理名搜 |
| **SPECIALMARKERLST_F / _Y** | **spq.GetSpecialIOUTranByCage** | **eSpecialIOUTran** (+arch) | 特殊贷 F/Y；另有归还列表 |
| **CREDITLST** | **spq.GetAgentCredit** | **eCreditTran** (+preset/arch) | 批额/信贷列表 |
| 借贷现况**报表** | spq.GetRptMarker 等 | eIOU + Special | 见 `Marker借贷-表级字典` |
| 海外 OsList | dbo.spqGetMarkerOsList | eSpecialIOUTran | 同上字典 |

```text
菜单 Marker 列表  ≠  Enquiry IO 查询  ≠  报表 GetRptMarker
但都可能读 eIOUTran / eSpecialIOUTran
```

---

## 2. MarkerLst（贷款管理列表）

### 链

```text
MARKERLST / MARKERLST_C
  → SearchPanel：代理/状态/日期/公司地区厅柜币/RefNo
  → GetIOUTran_ByCage
  → 开详情 MARKERDTL / V2 / 归还…
```

### UI → 参数

| UI | Rt |
|----|-----|
| 代理（可含层级） | pAllLevelAgentCodeIn |
| 状态 List1 | pStatus；O 时 pPendingAmount=0 |
| IOU 类型页 | pIOUType ← 页类型 __pageType |
| 日期期间 | pCurDateFrom/To |
| 公司/厅柜/地区/LocationGrp/币 | pCompNo, Cage, Location… |
| 单号 | pRefNo |
| 线组 | LoginInfo.wLineGrp |
| 分页 | PageNum/Size |

### SP 要点

- 事实：`eIOUTran ∪ arch.vwIOUTran`（UseArch）
- JOIN：mAgent×多、mUsr、mCompany、mCage、mCustomer、**eRollingCentre***、mSettlePeriod
- 含外线团 **mCompanyLineGrp** 特殊排除逻辑（R/外OW/F 等历史搬迁隐藏注释）
- 分页输出

### 必挂 ML1–ML7

| 码 | 条件 |
|----|------|
| ML1 | eIOUTran 空 |
| ML2 | 日期/状态/公司厅柜滤光 |
| ML3 | 线组 / 外线隐藏规则 |
| ML4 | 层级代理码不匹配 |
| ML5 | 快捷搜索路径字段不对 |
| ML6 | MarkerService/端点不通 |
| ML7 | 菜单 MARKERLST 未授权 |

---

## 3. SpecialMarkerLst（特殊贷 F/Y）

### 链

```text
SPECIALMARKERLST_F 或 _Y
  → GetSpecialIOUTranByCage
  → 详情 SPECIALMARKERDTL / 归还 SPECIALMARKERRETURN
  → 归还列表另 GetSpecialIOUTranByCage_Return
```

### UI 要点

| 字段 | 含义 |
|------|------|
| pType | **F 或 Y**（页类型） |
| 状态 O/C | Open / Complete only |
| Site List2 | 站点 |
| 投注地 wText1 | pBetLocation |
| Ref / OperateRef / 团号 | 文本滤 |
| 类型 List3/4 | pTranType（F/Y 用不同 List） |
| 日期 From–To | |
| 地区缺省 | 可回退 LoginInfo.wCompLocation* |

### 事实

**eSpecialIOUTran**（+arch）+ 常联 eCapitalTran / eOperateTran 等。

### 必挂 SM1–SM6

| 码 | 条件 |
|----|------|
| SM1 | eSpecialIOUTran 空 |
| SM2 | pType F/Y 与数据 wType 不符 |
| SM3 | Site/状态/日期 |
| SM4 | 与 OsList 相同：特殊贷站点维 |
| SM5 | 错开 F/Y 菜单 |
| SM6 | 归还列表走另一 SP |

---

## 4. CreditLst（批额列表）

### 链

```text
CREDITLST → GetAgentCredit → eCreditTran (+ eCreditTranPreset)
```

### UI 过滤很碎

公司/厅柜/代理/线组 + 是否单户/历史/直营 + **信贷种类** List2：

| Key | 含义印象 |
|-----|----------|
| A | 全部 |
| C | U 信贷 |
| U | U 信贷-股份 |
| S | 股份信贷 |
| P | 外币资金 |
| M | 月息 |
| L | 现金贷 |
| Y | 黄批 |
| F | 外币信贷 |

### 必挂 CR1–CR5

| 码 | 条件 |
|----|------|
| CR1 | eCreditTran 空 |
| CR2 | 种类开关全关/选错 |
| CR3 | 代理/公司 |
| CR4 | 线组 |
| CR5 | 历史开关 pIsShowHistory |

---

## 5. 报表侧（补充）

| SP | 用途 |
|----|------|
| GetRptMarker / GetRptMarker_Report | 借贷现况报表 |
| GetRptMarkerListTran / Tran | 流水类报表 |
| GetRptMarkerCutPenalty* | 罚息切割 |

静态字典仍以 **`Marker借贷-表级字典与空库必挂.md`** 为主；UI 在 Report 程序集，参数更重（XML 多公司、班次截点）。

---

## 6. 事实表对照（防混）

| 界面 | 主表 |
|------|------|
| MarkerLst | **eIOUTran** |
| SpecialMarker F/Y | **eSpecialIOUTran** |
| IOU_IO Enquiry | **eIOUTran**（查询汇总） |
| Marker OsList 报表 | **eSpecialIOUTran** |
| CreditLst | **eCreditTran** |
| 转码 | eRoll* |

有 eIOU 无 Special → Marker 列表或有、Special 列表空（静态可预见）。

---

## 7. 判决

```text
贷管理列表空 → eIOUTran + GetIOUTran_ByCage 过滤
特殊贷空 → eSpecialIOUTran + F/Y + Site
批额空 → eCreditTran + 种类开关
报表空 → 见 Marker 字典 M 码 + 多公司 XML
```
