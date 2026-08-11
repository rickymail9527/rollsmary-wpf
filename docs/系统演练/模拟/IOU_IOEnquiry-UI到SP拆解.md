# IOU_IOEnquiry · UI → SP 完整拆解（纯静态）

> FunctionCd：`IOU_IOENQUIRY`  
> VM：`RollsMary.Enquiry/.../IOU_IOEnquiryViewModel.cs`  
> WCF：`EnquiryService.GetIOEnquiry` / `GetIOEnquiryDtl`  
> SP：`spq.GetIOEnquiry` · `spq.GetIOEnquiryDtl`  
> 事实核：**dbo.eIOUTran** + **arch.vwIOUTran**（与 OsList 的 eSpecialIOUTran 不同！）

---

## 1. 调用链

```text
菜单 IOU_IOENQUIRY
  → IOU_IOEnquiryViewModel
  → SearchPanel：Company(地区/公司/厅柜) + Agent + DatePeriod + UcList1(类型 SO/IO/CIO)
  → SEARCH / Preload 自动 Search
  → LoadData
       GetIOEnquiryRt → repository.GetIOEnquiry
         → EnquiryService → spq.GetIOEnquiry
  → 选中行 → GetIOEnquiryDtl（明细）
```

权限：显示中/英文名列走 **SEARCH_SECRET** 动作码。

---

## 2. UI → Rt 对照（列表）

| UI | GetIOEnquiryRt | SP 参数 | 备注 |
|----|----------------|---------|------|
| 公司 | pCompNo | @pCompNo | **单公司 int**（非转码逗号多选） |
| 厅柜 | pCageCodeIn | @pCageCodeIn | |
| 地区 | pLocation | @pLocation | Company 上 Location；可空 |
| 类型列表 | pTranType | @pTranType | SO / IO / CIO / 空 |
| 代理 | pAgentCodeIn | @pAgentCodeIn | 空=不限代理 |
| 日期从 | pFDate | @pFDate | UI 默认约 **UTC+8 今天-20 年** |
| 日期到 | pTDate | @pTDate | UI 默认 **明天** |
| 登录线组 | pLineGrp ← LoginInfo | @pLineGrp | |
| 分页 | bPageNum/Size | @pPageNum/@pPageSize | Size≤0 时 SP 置 0 |
| 排序 | bSort | @pSort | 空则读 **mFunctionSort** |

明细 Dtl 额外：`pType` UI **固定 `""`**（注释：TOP10 有数但旧版一直空）。

---

## 3. SP 逻辑：`spq.GetIOEnquiry`

### 3.1 类型映射

| @pTranType | 匹配 wTranType |
|------------|----------------|
| SO | SR, SO |
| IO | IR, IO |
| CIO | CIR, CIO |
| 空 | 不按类型滤 |

### 3.2 数据源

```text
cteAllIOUTran =
    eIOUTran
    UNION ALL
    arch.vwIOUTran     ← 列表查询**无** UseArch 开关，静态上视为总并归档视图
```

（对比 Dtl：用 `spq.GetUseArch` 决定是否并 arch。）

### 3.3 WHERE（静态关键）

```text
(@pAgentCodeIn='' OR agent 匹配)
AND 线组：
   (@pLineGrp='' AND agent NOT IN fnCounterExcludeLineGrp(Comp,Cage))
   OR mAgent.wLineGrp = @pLineGrp
   OR mAgent.wViewGrp = @pLineGrp
AND wDate < @pTDate          ★ 注意：只有上界，列表主查询**未用** @pFDate
AND 类型映射
AND wCompNo = @pCompNo
AND wCageCodeIn = @pCageCodeIn
AND (@pLocation='' OR mCompany.wLocation = @pLocation)
GROUP BY agent, company
ORDER BY 动态 sort（mFunctionSort 默认键 IOU_IOENQUIRY/GetIOEnquiry）
OFFSET 分页
```

### 3.4 坑 IO1（日期）

UI 传了 pFDate，但 **列表 SP 条件是 `wDate < @pTDate`，没有 `wDate >= @pFDate`**。  
静态：改「开始日期」**可能完全不影响列表行集**（只影响你以为在滤的区间）；真正卡上界的是 **TDate**。  
明细 Dtl 默认分支用 `BETWEEN @pFDate AND @pTDate`。

### 3.5 坑 IO2（分页 Size=0）

`@pPageSize <= 0` → 设为 0；`OFFSET 0 * (n-1)` 仍返回排序后结果（无 FETCH 限制时行为依赖 SQL 版本/是否缺 FETCH——本 SP 仅 OFFSET 无 FETCH NEXT）。静态记：**分页参数怪异时结果集可能过大或异常**。

---

## 4. SP 逻辑：`spq.GetIOEnquiryDtl`

| @pType | 行为 |
|--------|------|
| **SHIFT** | 日界 DATEADD(DAY,-1,FDate)…TDate；UseArch |
| **TOP10** | 无日期条件（注释称有数）；并 arch |
| **''（UI 默认）** | BETWEEN FDate AND TDate；类型映射；UseArch |

UI 注释：

```text
//_rt.pType = "TOP10";//這個類型有數據，不過舊版本一直是設置為空，所以沒數據
```

→ 静态：**明细空不一定是无 eIOUTran**，可能是日期窗 + 类型 + 空 pType 路径与预期不符；历史有人用 TOP10 才看到数。

---

## 5. 表级字典

| 表/对象 | 用途 |
|---------|------|
| **eIOUTran** | 主事实（借贷流水） |
| **arch.vwIOUTran** | 归档并集 |
| **mAgent** | 名、LineGrp、ViewGrp；LEFT 但线组条件用 b.* |
| **mCompany** | Location 过滤 |
| **mCage** | 仅 Dtl 显示名 |
| **mFunctionSort** | 默认排序串 |
| **fnCounterExcludeLineGrp** | 空线组时排除代理 |
| **spq.GetUseArch** | Dtl 是否读 arch |

与 **Marker OsList** 对比：OsList 主 **eSpecialIOUTran** + IOUSite；本查询主 **eIOUTran**。

---

## 6. 空库 / 过滤必挂（I 码）

| 码 | 条件 | 后果 |
|----|------|------|
| I1 | eIOUTran（+arch）0 行 | 必 0 |
| I2 | Comp/Cage 与单据不一致 | 0 |
| I3 | TDate 早于全部 wDate | 0（上界） |
| I4 | LineGrp / ViewGrp / 排除函数滤光 | 0 |
| I5 | Location 与 mCompany 不匹配 | 0 |
| I6 | TranType 选错 | 0 |
| I7 | 明细 pType='' + 日期无交 | 明细 0（列表或有） |
| I8 | 期望 TOP10 行为但 UI 传空 | 明细「没数据」错觉 |
| I9 | 无 mFunctionSort 时 sort 空 | 排序分支全跳过，仍有结果 |
| I10 | EnquiryService 端点不通 | 整页失败（环境） |

---

## 7. 与 Marker / 转码对照

| | IOU_IOEnquiry | Marker OsList | 转码 |
|--|---------------|---------------|------|
| 事实 | eIOUTran | eSpecialIOUTran | eRoll* |
| 公司 | 单选 | 多选逗号 | 多选 |
| 日期 | 列表几乎只认 TDate | CutOff/过期算法 | From-To 或年月 |
| WCF | EnquiryService | MarkerService | Rolling/Enquiry |

---

## 8. 一页判决

```text
IO 查询 0 行
  1) 有无 eIOUTran（不是 Special）
  2) 单公司+厅柜是否选对
  3) TDate 是否盖住单据日（别只纠结 FDate）
  4) 线组/地区
明细 0 列表有
  5) pType 空路径 + BETWEEN；试理解 TOP10 历史注释
```
