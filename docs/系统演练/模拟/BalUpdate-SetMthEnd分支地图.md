# BalUpdate · SetMthEndInfo 分支地图（纯静态）

> 承接：[`GlVou-月结状态机地图.md`](./GlVou-月结状态机地图.md) · Settlement 出粮 · CallExeProcs（**SETMTHENDINFO**）  
> **两套不要混：**  
> 1) **总账余额** — `spa.BalUpdate` / GlBalance（**RollexAcct** 会计库）  
> 2) **业务月结** — `spa.SetMthEndInfo` / eSettle\*（**RollsMary** 主库）  
> 本册只补 GlVou 地图 **§7 未展开**：借贷符号、BS vs P&L、CreateRec/TryRun/Location 早退。  
> 环境：干净库 **GlBalance=0、eSettle\*=0** → 空 = **E1 / BM\***，不是模块坏了。

---

## 0. 总览：谁调谁

```text
① 凭证 CUD（会计库）
   GlVouCUD 分录 RecordState
     0 INSERT  → BalUpdate('add', …)
     1 UPDATE  → BalUpdate('delete', 旧) + BalUpdate('add', 新)
     2 DELETE  → BalUpdate('delete', …)
   BalUpdate
     → (add 时) BalCreateProcess 补 GlBalance 空行
     → BalUpdateProcess 累加 wCurAmt / wPerAmt
     → 双币：MAIN + 原币

② 业务月结（主库）
   A) SettlementInfo.SetMthEndInfo → spa.SetMthEndInfo
   B) SetQueProcs('SETMTHENDINFO', XML) → eQueProcs → CallExeProcs
      → ExecuteQueProcs → spa.SetMthEndInfo
   C) DailyTryRunMthEnd（SQL Agent 约 09:45）
      → SetMthEndInfo(CreateRec=Y, TryRun=1, Location=All)
   落表：正式 eSettleTran* 或 TryRun 影表 eSettleTran*_TryRun
```

| 域 | Catalog 感 | 主对象 | 主 SP |
|----|------------|--------|-------|
| 余额 | **RollexAcct.Db** | GlBalance · GlCoa | **BalUpdate** · BalUpdateProcess · BalCreateProcess |
| 月结 | Rollex.Db / RollsmaryDB | eSettle\* · eSettle\*_TryRun · eServiceLog | **SetMthEndInfo** · DailyTryRunMthEnd · SetQueProcs |

---

## 1. BalUpdate 符号与 BS / P&L

源：`RollsMary/RollexAcct.Db/spa/Stored Procedures/BalUpdate.sql`  
调用：`GlVouCUD.sql`（add/delete 字面量）。

### 1.1 参数

| 参数 | 含义 |
|------|------|
| **@pAction** | **`add`** 入账 · **`delete`** 回滚（符号再翻一次） |
| @pVouYearMth | 凭证年月 yyyyMM |
| @pCompNo / @pDeptCode / @pAcctCode | 公司·部门·科目 |
| @pBalType | 分录 **D**=借 · **C**=贷 |
| @pVouAmt / @pVouAmtMain | 原币金额 / 本位金额 |
| @pCurrCode | 原币；过程另写 **MAIN** 行 |
| @pLocationGrp | 场别键，进 GlBalance 维度 |

### 1.2 更新符号 @vVouUpdSign

```text
@vVouUpdSign = 1
if @pAction = 'delete'     → *= -1
if @pBalType <> GlCoa.wNormBal → *= -1   -- 与科目正常余额方向不一致则反号
```

| 情形 | 效果 |
|------|------|
| add + BalType=NormBal | +金额 |
| add + BalType≠NormBal | −金额 |
| delete + 与 add 同向 | 抵消 add |
| GlCoa 无行 | @vAcctGrp/@vNormBal 空 → 后续分支不可预期（BM2） |

### 1.3 资产负债表 vs 损益（@vAcctGrp）

| 条件 | 路径 |
|------|------|
| **@vAcctGrp ≤ 4** | **BS**：`BalUpdateProcess(1, VouYearMth, CurYearMth, …, @vVouUpdSign)` — 当月 wCurAmt + 期至当前 wPerAmt |
| **else（P&L）** | 见下 |

**P&L 额外步骤：**

1. `BalCreateProcess` 确保 **本年利润** `fns.coaCurYearProfit()`、**留存收益** `fns.coaRetainProfit()` 的 GlBalance 行存在（部门用 `fns.CompDept()`）  
2. 更新 **损益科目本身**（同 BS 的 Process，截止年月：当年凭证→当前年月，往年→该年 12 月）  
3. 利润户符号 **@vUpdSign**：默认 1；**@pBalType='D'（费用）→ \*=−1**；**delete → 再 \*=−1**  
4. 更新 **本年利润** 科目（同 @vUpdSign）  
5. 若 **凭证年 < 当前年**：从 `(凭证年+1)01` 起、**UpdCurMonth=0** 只滚 **wPerAmt** 到当前，更新 **留存收益**

```text
[分录] --BalUpdate-->
  读 GlCoa(AcctGrp, NormBal)
  add? → BalCreateProcess(凭证年…科目…MAIN+原币)
  AcctGrp≤4?
    Y → BalUpdateProcess 当月+YTD(至系统当前月)
    N → 建利润/留存空行
         → 更新 P&L 科目
         → 更新本年利润（费用借方反号）
         → 往年凭证? → 滚留存收益(不改当月 wCurAmt)
```

### 1.4 BalCreateProcess · BalUpdateProcess

| SP | 行为 |
|----|------|
| **BalCreateProcess** | 自 `@pStartYear` 1 月至 **系统当前年 12 月**，对 **MAIN ∪ 原币** 交叉生成 **缺失** 的 GlBalance（wCurAmt/wPerAmt=0） |
| **BalUpdateProcess** | `@pUpdCurMonth=1` 时改 **当月 wCurAmt**；始终按 PeriodNum 从凭证月滚到 `@pEndYearMonth` 改 **wPerAmt**；金额 = (MAIN? MainAmt : VouAmt) × **@pUpdSign** |

### 1.5 干净环境必挂 BM1–BM8（会计侧）

| 码 | 条件 | 现象 |
|----|------|------|
| **BM1** | 无会计库 / 无 spa.BalUpdate | 凭证 CUD 炸 |
| **BM2** | GlCoa 无该科目 | AcctGrp/NormBal 空，余额乱或错 |
| **BM3** | GlBalance 缺行且 Create 失败 | add 路径中断 |
| **BM4** | 只看原币不看 MAIN | 报表「本位」与「原币」不一致 |
| **BM5** | delete 未配对 add | 余额残留（GV6） |
| **BM6** | 费用记贷 / 收入记借未对齐 NormBal | 符号反号属设计，勿当 bug |
| **BM7** | 跨年改 P&L 凭证 | 留存路径；当年改不动留存段 |
| **BM8** | 混查 eSettle 与 GlBalance | **GV7**；两库无关 |

---

## 2. SetMthEndInfo 参数与早退

源：`RollsMary/Rollex.Db/spa/Stored Procedures/SetMthEndInfo.sql`（~11k 行；DB-Source Control 同源更长备份）  
对照：`DailyTryRunMthEnd.sql` · `SetQueProcs.sql`（**SETMTHENDINFO**）。

### 2.1 关键参数（与 GlVou §2.2 一致，本处钉死行为）

| 参数 | 值 | 行为摘要 |
|------|-----|----------|
| **@pCreateRec** | **Y** | 允许写库（正式或 TryRun 影表） |
| | **N** | Preview / 只读展示 |
| **@pTryRunMode** | **0** | 正式月结路径（写 eSettle\* 族，非 TryRun 表） |
| | **1** | TryRun（消费 SMS / 日批试算）；写 **eSettle\*\_TryRun** |
| **@pLocationGrp** | **''** | 查数易 Agent Summary 感：偏 **commListDtl**；强制 @sMthEndCount=0 等 |
| | **场码**（mac01 / aust01 / philip02 / kor01…） | **独立场** 月结 |
| | **All**（大小写源码有 `All`/`all` 分支） | **综合月结**；内部 @sLocationGrp 可置空 |
| **@pTranType** | '' / **H** / **D** | 头汇总 / 明细 |
| **@pIsSummary** | Y/N | 仅 H 时汇总 |
| @pYearMth / @pAgentCodeIn / @pLineGrp | 期·代理·线 | 过滤；空代理=批量 |
| @pCurrFxRateLst | XML | 月结汇率 |

### 2.2 早退 / 短路（静态）

| 序 | 条件 | 结果 |
|----|------|------|
| E0 | **@pLocationGrp='philip01'** | **GOTO SPReturn**（须用 philip02 聚合） |
| E1 | **@pCreateRec=Y** 且 eServiceLog 同键 **wEndDateTime IS NULL** | **RtnCode=1** `Service Already existed` |
| E2 | 已有正式月结 **@sMthEndCount>0** 且 CreateRec=Y 且 NeedGen | **GOTO SPReturn**（禁止重复正式落） |
| E3 | 已有月结或 **wNeedGen=''** 且非开发模式 | **只 SELECT 影表/正式镜像** 后 SPReturn（不重算） |
| E4 | TryRun=1 且 **已有正式月结** | **强制 @pCreateRec='N'**（只展示） |
| E5 | 汇率/币种列表失败等 | RtnCode=1 + 文案（源内多处） |

**NeedGen 语义：**  
`eSettleTran_TryRun.wNeedGen`：**Y**/空。指定代理且 NeedGen 非 Y → **不必再 GEN**，直接读已有 TryRun。并发批跑时用 `#sOrgNeedGenAgentList` / `#sNeedGenAgentList` 对齐「他进程已标 NeedGen」的代理。

### 2.3 CreateRec × TryRun 落表矩阵

| CreateRec | TryRun | 已有正式月结 | 预期 |
|-----------|--------|--------------|------|
| N | 0/1 | 任意 | Preview / 只读；尽量不写事实 |
| Y | **0** | 否 | **正式**写 eSettleTran / Dtl / … |
| Y | **0** | 是 | 早退 E2，不覆盖 |
| Y | **1** | 否 | 写 **\*\_TryRun**（先按 RowID 列表删旧再插） |
| Y | **1** | 是 | 强制 CreateRec=N，只展示 |
| — | 1 | — | DailyTryRun 日批默认此模式 |

```text
step 大块（概念，源注释 step 01…13）:
  积分/消费扣减优先级 → 转码佣汇总 → Create Record to DB
  IF CreateRec=Y:
    TryRun≠0 → 清并写 eSettleTran*_TryRun（含 wNeedGen）
    TryRun=0  → 写正式 eSettleTran*
  收尾：eServiceLog 填 wEndDateTime；RtnCode=0
```

### 2.4 调用路径细节

**A) 同步** — `SettlementInfo.SetMthEndInfo` → `spa.SetMthEndInfo`（参数透传）。

**B) 队列** — `spa.SetQueProcs`：

```text
@pProcsType = 'SETMTHENDINFO'
  OPENXML DataSet/Record → pCompNo, pYearMth, pAgentCodeIn, pLineGrp,
    pTranType, pIsSummary, pCreateRec, pTryRunMode, pLocationGrp, …
  @vSpName = 'spa.SetMthEndInfo'
  → eQueProcs 待消费 → CallExeProcs / ExecuteQueProcs
```

干净环境 **无 Queue** → 异步月结堆 **O**（QE1 / GV9）。

**C) DailyTryRunMthEnd**（SQL Agent）：

```text
LocationGrp = 'All', CompNo = 10
YearMth = mSettlePeriod 当前期
SetMthEndInfo(..., CreateRec='Y', TryRunMode=1, Location='All', UpdBy=1000000000)
若上月 eSettleTran 计数=0 → 再对 上月 YearMth 跑同一 TryRun
```

### 2.5 干净环境必挂 BM9–BM16（月结侧）

| 码 | 条件 | 现象 |
|----|------|------|
| **BM9** | 无转码/消费/设定输入 | 月结结果空（GV8） |
| **BM10** | CreateRec=N 当正式 | Preview 有、eSettle 仍 0 |
| **BM11** | TryRun=1 当正式查 | 只见 \*_TryRun，出粮 UI 仍空（GV10） |
| **BM12** | SETMTHENDINFO 未消费 | 异步不落（GV9） |
| **BM13** | Service Already existed | 卡并发；脏 eServiceLog 未关 EndTime |
| **BM14** | 已月结再 CreateRec=Y | 早退；误以为 SP 坏 |
| **BM15** | Location=philip01 | 直接空返回 |
| **BM16** | Location='' 当综合场 | 查数易路径，非全场 All |

```text
判决序：
  1) 问的是 GlBalance 还是 eSettle*？
  2) 余额 → 会计库 BalUpdate / GlCoa / 凭证 CUD
  3) 出粮/佣金月结 → CreateRec·TryRun·Location·Que
  4) 双空在干净库 = 双 E1 预期
```

---

## 3. 与出粮 / 凭证交叉

| 现象 | 先判 |
|------|------|
| VOULST 有、出粮空 | **正常分离**；跑 SetMthEnd 正式路径 |
| 出粮有、BS 全 0 | 未录凭证或未 BalUpdate；非月结问题 |
| DailyTryRun 有、SETTLETRAN 空 | TryRun 影表；正式需 CreateRec=Y TryRun=0 |
| 队列 O 堆积 | Queue 服务 / CallExeProcs |
| 凭证保存后余额不动 | BM1–BM3；查 GlVouCUD 是否调用 BalUpdate |

---

## 4. VERIFY（有库 · 分 Catalog）

```sql
-- === 会计库 ===
SELECT OBJECT_ID('spa.BalUpdate'), OBJECT_ID('spa.BalUpdateProcess'),
       OBJECT_ID('spa.BalCreateProcess'), OBJECT_ID('spa.GlVouCUD');
SELECT TOP 5 wAcctCode, wAcctGrp, wNormBal FROM GlCoa;
SELECT COUNT(*) AS gl_bal FROM GlBalance;

-- === 主库月结 ===
SELECT OBJECT_ID('spa.SetMthEndInfo'), OBJECT_ID('spa.DailyTryRunMthEnd'),
       OBJECT_ID('spa.SetQueProcs');
SELECT wProcsType, wStatus, COUNT(*)
FROM eQueProcs WHERE wProcsType='SETMTHENDINFO' GROUP BY wProcsType, wStatus;
SELECT COUNT(*) AS settle_n FROM eSettleTran;
SELECT COUNT(*) AS tryrun_n FROM eSettleTran_TryRun;
SELECT TOP 20 * FROM eServiceLog
WHERE wProcessName='spa.SetMthEndInfo' ORDER BY wStartDateTime DESC;
```

---

## 5. 源码锚点

| 项 | 路径 |
|----|------|
| 余额入口 | `RollexAcct.Db/spa/…/BalUpdate.sql` |
| 余额滚存 | `BalUpdateProcess.sql` · `BalCreateProcess.sql` |
| 凭证触发 | `RollexAcct.Db/spa/…/GlVouCUD.sql`（add/delete） |
| 业务月结 | `Rollex.Db/spa/…/SetMthEndInfo.sql` |
| 日批 TryRun | `Rollex.Db/spa/…/DailyTryRunMthEnd.sql` |
| 入队 | `Rollex.Db/spa/…/SetQueProcs.sql` · **SETMTHENDINFO** |
| 总图 | `模拟/GlVou-月结状态机地图.md` |
| 出粮 UI | `模拟/Settlement出粮与佣金设定地图.md` |
| 队列类型 | `模拟/CallExeProcs-SMS类型表.md` |

---

## 6. 未展开（明确非本册）

- 积分/消费 **step 01–12** 全扣减公式与场别 0.8 规则全文  
- GlHistm / 会计过账 GlPost 批  
- 全部 Location 场别特殊规则表（仅钉 All / 空 / philip01→02）  
- 自动分录 EventCode 字典  

以上不阻塞干净环境离线收口；有库时按 VERIFY + 业务点名单测。
