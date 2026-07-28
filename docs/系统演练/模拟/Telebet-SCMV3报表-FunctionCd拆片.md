# Telebet / 好 E 投 / SCMV3 报表 FunctionCd 拆片（纯静态）

> 承接：[`SCMv3-bFlowCd对照.md`](./SCMv3-bFlowCd对照.md) · [`Accounting-报表FunctionCd地图.md`](./Accounting-报表FunctionCd地图.md) · [`Operate报表-FunctionCd拆片.md`](./Operate报表-FunctionCd拆片.md)  
> 实现：`Infos/Report/TelebetReport/` · `SCMV3Report/`  
> 工厂：`ReportInfo.ExcelEntrance` region 电投 / 好E投 / e城  
> 环境：干净库 **无 eTelebet\* / EasyBet / 钱包行** → 报表无记录 = **E1 / TB\***；与码房 bFlowCd 开码无关。

---

## 0. 总览：三代报表

```text
① 电投确认（旧）
   TELBCONFIRMRPT → 客人已确认电投会话

② 好 E 投 / SCM 钱包（V2 感）
   RETELEBT* · TELEBWALLETTRAN_SCM*
   → GetRptEasyBet* · telb.GetRptTelebetAgentWallet*

③ E 城 SCMV3
   *SCMV3* / *_SCMV3_*
   → GetRptTelebet* (多带 pTelbTranVer)
   → SUNERP ReportContext 常见

出码业务链（bFlowCd）见 SCMv3 对照；本册仅只读报表工厂。
```

| 入口 | 说明 |
|------|------|
| 报表中心 | ActionType=REPORT 授权 |
| TeleBet 业务页 | 列表/钱包旁路导出可能同码 |
| 日结 SMS | CallExeProcs `SCMV3_*_DAILY_*` / `DAILYEASYBETSMS` — **不是** Excel 工厂 |

**pTelbTranVer：** SCMv3 报表多数字段过滤会话版本（与审批 TelbTranVer 1/2 同概念；具体取值以 SP/参数为准）。

---

## 1. 电投确认（Telebet 旧）

| FunctionCd | 语义 | Excel 类 | 主数据方法 | 模板感 |
|------------|------|----------|------------|--------|
| **TELBCONFIRMRPT** | 客人电投**确认** | ExRptTelbetConfirm | **GetRptCustomerConfirmedTelebet** | AtRptTelebetConfirmTemp |

事实感：已确认电投请求/会话（非码房 CHIP 表）。

---

## 2. 好 E 投 · SCM 钱包（TelebetReport 夹）

| FunctionCd | 语义 | Excel 类 | 主数据方法 | 模板 |
|------------|------|----------|------------|------|
| **RETELEBTRPT** | 好 E 投主报 | ExRptEasyBet | **GetRptEasyBet** · 可叠 **GetRptEasyBetRolling** / SumByCage | RptRETELEBTRPT |
| **RETELEBTMTHRPT** | 好 E **月结** | ExRptEasyBetMth | **GetRptMthEndEasyBet** | RptRETELEBTMTHRPT |
| **RETELEBTDAILYRPT** | 好 E **日结** | ExRptEasyBetDaily | **GetRptEasyBetDailyInfo**（日/月/全 三任务） | RptReTelebtDailyRpt |
| **TELEBWALLETTRAN_SCMRPT** | 代理钱包**出入**（SCM） | ExRptTelebWalletTran_SCM | **GetRptTelebetAgentWalletTran**（telb） | RptTelebWalletTran_SCMTemp |
| **RTELEBWALLETTRAN_REMAINAMOUNT_RPT** | 钱包**结余点** | ExRtpTelebWalletTranRemainAmount | **GetRptTelebetAgentWalletRemainAmount** | RptTelebetAgentWalletRemainAmount |

```text
RETELEBTRPT 常含：
  会话明细 GetRptEasyBet
  + 可选转码明细/厅汇总 GetRptEasyBetRolling*
日结：同日三切片 IncludeMonth / IncludeAll 并行 Task
```

---

## 3. E 城 SCMV3（SCMV3Report 夹）

| FunctionCd | 语义 | Excel 类 | 主数据方法 | 模板 |
|------------|------|----------|------------|------|
| **RETELEBTDAILYRPTSCMV3** | E 城**日结** | ExRptTelebetDailySCMv3 | **GetRptTelebetDailyInfo**(…, **pTelbTranVer**) | RptReTelebtDailySCMv3 |
| **RETELEBTSCMV3RPT** | E 城主报 | ExRptTelebetSCMv3 | **GetRptTelebet**(…, TelbTranVer, AlreadyExit) | RptRETELEBTSCMV3RPT |
| **RETELEBETROLLINGSUMSCMV3RPT** | E 城**转码月结** | ExRptTelebetRollingSumSCMv3 | **GetRptTelebetRolling** + **SumByCage** | RptRETELEBTROLLINGSCMV3RPT |
| **TELEBWALLETTRAN_SCMV3_RPT** | E 城钱包出入 | ExRptTelebWalletTran_SCMv3 | **GetRptTelebeWalletTran**(…, TelbTranVer) + 可附结余 | RptTelebWalletTran_SCMv3Temp |
| **RTELEBWALLETTRAN_REMAINAMOUNT_SCMV3_RPT** | E 城结余点 | ExRTelebWalletTranRemainAmountSCMv3 | **GetRptTelebetWalletRemainAmount**（SUNERP） | RptTelebetWalletRemainAmountSCMv3 |
| **TELEBETTRANTRANSFERFUND_SCMV3_RPT** | E 城**点转移** | ExRptTelebetTranTransferFundSCMV3 | **GetRptTelebetTranTransferFund** | RptTelebetTranTransferFundSCMV3 |
| **RTELEBETTIPSSCMV3RPT** | E 城**水钱/Tips** | ExRptTelebetTipsSCMv3 | **GetRptTelebetTips** | RptTelebetTipsSCMv3 |

### 3.1 与好 E 旧码对照

| 能力 | 旧/好 E | E 城 SCMv3 |
|------|---------|------------|
| 日结 | RETELEBTDAILYRPT | RETELEBTDAILYRPT**SCMV3** |
| 主会话报 | RETELEBTRPT | RETELEBT**SCMV3**RPT |
| 转码月结 | （EasyBet Rolling 嵌在主报） | RETELEBET**ROLLINGSUM**SCMV3RPT |
| 钱包出入 | TELEBWALLETTRAN_**SCM**RPT | TELEBWALLETTRAN_**SCMV3**_RPT |
| 结余 | RTELEBWALLETTRAN_REMAINAMOUNT_RPT | …_**SCMV3**_RPT |
| 点转移 / 水钱 | — | TRANSFERFUND / TIPS 专码 |

---

## 4. 多库与事实

```text
主库 telb.* / spq.GetRptEasyBet*
  → 好 E / 旧钱包部分

SUNERP ReportContext GetRptTelebet*
  → SCMv3 日结/会话/转码/转移/Tips/结余常见

mSysTable SCMv3_API_URL
  → 只影响出码回呼，不直接填报表行
```

| 事实感 | 报表 |
|--------|------|
| eTelebetTran / Dtl / 会话 | 确认、E 城主报、日结 |
| EasyBet 游戏/余额 | RETELEBT* |
| 代理/会员钱包流水 | TELEBWALLETTRAN_* |
| 电投转码 | ROLLINGSUM SCMv3 · EasyBet Rolling |
| 码房 eChip | **不在本册**（见 IOU-Store） |

---

## 5. 与 bFlowCd / SMS 边界

| 链 | 文档 |
|----|------|
| FundIn → 审批 → 码房 bFlowCd | SCMv3-bFlowCd对照 |
| 报表只读历史会话/钱包 | **本册** |
| 日结 SMS 入队 | CallExeProcs SCMV3_*_DAILY_* · DAILYEASYBETSMS |
| B 数上下数 RBPLAY* | Operate 拆片索引 / BPlayReport |

```text
审批列表空（E1）≠ 报表码未注册
报表无行 ≠ 外线 API 不通（先 COUNT 会话/钱包）
日结 SMS 成功 ≠ Excel 日结有数（通道 vs 查询）
```

---

## 6. B 数相关索引（工厂邻区）

| FunctionCd | 类感 |
|------------|------|
| RBPLAYCUSTWLRPT · rBPlayCompWLReport | B 数客/公司上下数 |
| rBPlayConfirmSheet · rFBPlayConfirmSheet | 确认单 |
| rBPlaySettleItemSet | B 数佣金设定表 |
| RBPLAYDRINKINOUTRPT | 酒水出入 |

非 Telebet 夹，但同「外线/占成」菜单族常相邻。

---

## 7. 干净环境必挂 TB1–TB10

| 码 | 条件 | 现象 |
|----|------|------|
| **TB1** | 无 REPORT 授权 | 树无 RETELEBT/TELB* |
| **TB2** | mParam 空 | 参数面板空 |
| **TB3** | eTelebet/会话 0 | 确认/E 城主报空 |
| **TB4** | EasyBet 表 0 | RETELEBT* 空 |
| **TB5** | 钱包流水 0 | WALLETTRAN* 空 |
| **TB6** | pTelbTranVer 与数据版本错 | SCMv3 像「丢会话」 |
| **TB7** | SUNERP 报表 SP 缺 | SCMv3 导出炸 |
| **TB8** | 只灌主库无 telb 钱包 SP | SCM 钱包报挂 |
| **TB9** | 混用好 E 码与 SCMv3 码 | 列/版本不符 |
| **TB10** | 用 bFlowCd 失败解报表空 | 错域 |

```text
判决序：
  1) 好 E / 旧 SCM 还是 E 城 SCMv3？
  2) 树有码？→ 权限
  3) 无记录？→ COUNT 会话/钱包（TB3–5）+ TelbTranVer（TB6）
  4) 出码链路问题 → SCMv3-bFlowCd；SMS → CallExeProcs
```

---

## 8. VERIFY（有库）

```sql
-- 结构（主库）
SELECT OBJECT_ID('spq.GetRptEasyBet'), OBJECT_ID('spq.GetRptEasyBetDailyInfo'),
       OBJECT_ID('telb.GetRptTelebetAgentWalletTran'),
       OBJECT_ID('telb.GetRptTelebetAgentWalletRemainAmount');

-- SUNERP（名以连接为准）
-- GetRptTelebet / GetRptTelebetDailyInfo / GetRptTelebetRolling / GetRptTelebetTips …

-- 事实规模（表名以库为准）
SELECT COUNT(*) FROM eTelebetTran;
SELECT COUNT(*) FROM eTelebetTranInfo_EasyBet;

-- 报表授权
SELECT mf.wFunctionCd FROM mFunction mf
WHERE mf.wActionType='REPORT' AND mf.wStatus='A'
  AND (mf.wFunctionCd LIKE '%TELEB%' OR mf.wFunctionCd LIKE '%TELB%'
       OR mf.wFunctionCd LIKE '%SCM%' OR mf.wFunctionCd LIKE '%EASYBET%')
ORDER BY 1;
```

---

## 9. 源码锚点

| 项 | 路径 |
|----|------|
| Excel 工厂 | `ReportInfo.ExcelEntrance.cs` 电投 / 好E投 / e城 |
| 好 E / 旧钱包 | `Infos/Report/TelebetReport/*` |
| E 城 SCMv3 | `Infos/Report/SCMV3Report/*` |
| Data 包装 | `ReportInfo.cs` GetRptTelebet* · GetRptEasyBet* |
| SP | `spq.GetRptEasyBet*` · `telb.GetRptTelebetAgentWallet*` · SUNERP GetRptTelebet* |
| 模板 | `ExcelTemplate/RptRETELEBT*` · `RptTeleb*` · `RptReTelebtDaily*` |
| 出码流 | SCMv3-bFlowCd对照.md |
| 日结 SMS | CallExeProcs-SMS类型表.md |

---

## 10. 未展开

- GetRptTelebet 全列与 SysStatus 字典  
- EasyBet 嵌套 Rolling sheet 参数  
- 钱包 TranType 选项全表  
- BPlay 报表全拆  

---

## 11. STOP

- **报表只读历史；不替代 FundIn/码房流程。**  
- **好 E 码与 SCMv3 码成对，勿混。**  
- **pTelbTranVer 错 = 像无数据。**  
- 干净库空 = **E1**。  
