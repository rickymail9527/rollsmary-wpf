# TranLogEnquiry · 资料日志查询拆解（纯静态）

> FunctionCd：`TRANLOGENQUIRY`  
> VM：`TranLogEnquiryViewModel`  
> SP：`spq.GetEnquiryTranLog` · 明细 `spq.GetTranLogDetail`  
> 事实核：**eTranLog** + 条件并 **arch.vwTranLog**

---

## 1. 链

```text
菜单 TRANLOGENQUIRY
  → SearchPanel + LoadData
  → GetEnquiryTranLogRt → EnquiryService
  → spq.GetEnquiryTranLog
  → 选中 → GetTranLogDetail(pTranLogRowID)
```

初始日期：`SetInitSearchPanel` 用 **LoginInfo.wDateStartTime / wDateEndTime**（班次窗！）  
→ 登录后 GetLoginInfo 班次空时，日志查询默认日期窗也废。

---

## 2. 参数概念（SP）

| 参数 | 含义 |
|------|------|
| @pCompNo / @pCageCodeIn | 公司厅柜 |
| @pLineGrp | 线组 |
| @pDataCode | 资料代码（表/实体码）；`mAgent_A` 时扩下级代理 |
| @pOperation | 操作类型 smallint，-1=不限 |
| @pLogDesc | 描述模糊 |
| @pAgentCodeIn | 代理；配合 DataCode |
| @pUpdBy | 工号/姓名 → 查 mUsr.RowID |
| @pFromDate / @pToDate | **wCurDateTime** 区间（可 NULL） |
| @pIsForeignGrp | 外线组过滤 Y/N |
| 分页排序 | PageNum/Size/Sort |

导出：PageSize=**9999999**。

---

## 3. 数据源

```text
cteAllTranLog =
  eTranLog  WHERE CurDateTime 在 [From,To]（NULL 则开）
  UNION ALL
  arch.vwTranLog  WHEN GetUseArch('eTranLog', FromDate)=Y
```

再 JOIN：mAgent、mCompany、mCage、mUsr（更新人/授权人）、资料代码名表等。

---

## 4. 空库必挂（T 码）

| 码 | 条件 | 后果 |
|----|------|------|
| T1 | eTranLog 0 且 arch 不启/空 | 必 0 |
| T2 | 默认日期=登录日窗为空/错 | 0 或极窄 |
| T3 | Comp/Cage 不匹配 | 0 |
| T4 | DataCode/Agent/UpdBy 过严 | 0 |
| T5 | ForeignGrp 过滤 | 0 |
| T6 | 无写库操作从未打日志 | 空库演示无日志 |

---

## 5. 判决

```text
日志查询 0
  1) eTranLog 有没有行（审计是否开启/有操作）
  2) 日期是否仍是登录班次窗
  3) 公司厅柜
  4) 再收紧条件
```
