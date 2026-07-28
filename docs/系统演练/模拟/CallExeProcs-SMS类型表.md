# CallExeProcs · ProcsType / SMS 类型表（纯静态）

> 宿主：`RollsMary.Queue` → `ApiProcess.CallExeProcs`  
> 入队：`spa.SetQueProcs` · 各 `spa.SetQueProcs*` · 业务 SP 内嵌  
> 承接：`eQueProcs佣金队列与SetRolling对照` · `ExecuteQueProcs宿主与SettleItemSetGenerate展开` · L4-L5-VERIFY **附录 A/B**  
> 环境：无 Queue 服务 / `IsIncludeQueProcs≠Y` → 全类型堆 **O** = **Q2/H***，不是业务 SP 没写。

---

## 0. 管道一页

```text
业务 / Job / API
  → spa.SetQueProcs(ProcsType, XML) 或 SetQueProcsXxx
  → eQueProcs (Status=O, SpName, SpParam)
       │
       ▼  RollsMary.QueueService 每 10s
  spq.GetQueProcs → ApiProcess.CallExeProcs
       │
       ├─ [多数] 先 AddQueProcsDone（防重）
       ├─ 若不在「扩展优先」列表 → ProcessQueProcs = spa.ExecuteQueProcs
       │      → EXEC wSpName + wSpParam → Status C/F
       └─ switch(wProcsType) → SMS / PDF / API / 截更 等扩展
              （扩展优先类型：先扩展，成功后再 ExecuteQueProcs 或手写 UpdateQueProcs）
```

| 模式 | 条件 | 例子 |
|------|------|------|
| **仅 SP** | 不在 CallExeProcs switch，或 switch 空操作 | **SETSETTLEITEMSET**、多数重算 |
| **先 SP 后扩展** | 默认：先 ExecuteQueProcs，再 switch | CHIPINTGRP（BatchNo 后发 SMS） |
| **先扩展后 SP** | 在 `_runExtFirstProcsType` | 多数 **\*SMS**、ACCAPPFORM、ZONEDAYCUTOFF… |
| **可重试** | `_retryProcsType` 最多 5 次 / 5s | ZONEDAYCUTOFF、RECAL_CHIPTRAN_FOR_INT |
| **延迟 Done** | 不立即 AddQueProcsDone | READYTO_OPSTOTALWINLOSSROLLINGBYDATESMS |

**佣金演示唯一必通：** `SETSETTLEITEMSET` → 仅 SP → `spa.SetSettleItemSetGenerate`（**无** SMS 扩展）。

---

## 1. ExecuteQueProcs 库内特判

`spa.ExecuteQueProcs` 对少数类型改 `sp_executesql` 签名，其余统一 `@pErrCode/@pErrMsg`：

| ProcsType | 特判 |
|-----------|------|
| CHIPINTGRP | 多 OUTPUT `@pRtnBatchNo` |
| MONTHLYINT / MTHENDBPOINTPAY | `@pRtnGuid` → BatchNo |
| IOUWARNSMS | **不 EXEC SP**（ErrCode 强制 0；发信在 C#） |
| SCMV3_TELEBET_EXCHANGE | 带 RtnGuid；宿主 06:00–06:05 跳过捞单 |
| 其它 | 标准 EXEC SpName SpParam |

---

## 2. CallExeProcs switch · 全量类型（源码 case）

> 来源：`RollsMary.Queue/ApiProcess.cs` 唯一 `switch (pData.wProcsType)`。  
> **Ext1** = 在 `_runExtFirstProcsType`（先扩展）。  
> **语义** 为静态注释，非运行验证。

### 2.1 结算 / 佣金 / 月结 / 利息（非 SMS 为主）

| ProcsType | Ext1 | 扩展行为摘要 |
|-----------|------|----------------|
| *(无 case)* **SETSETTLEITEMSET** | 否 | **仅** ExecuteQueProcs → SetSettleItemSetGenerate |
| SETMTHENDINFO | 否 | 月结信息后处理 |
| MONTHLYINT | 否 | 月息；SP 回 BatchNo |
| MTHENDBPOINTPAY | 否 | 月结 B 点支付 |
| CHIPINTGRP | 否 | 码利息临时批；可发 ChipInt SMS |
| RECAL_CHIPTRAN_FOR_INT | **是** | 冻结存款现金回赠；**可 Retry** |
| FOLLOWTIPS | 否 | 跟进 tips |
| SALARYPDF | **是** | 薪资 PDF 生成 |
| ACCAPPFORM | **是** | 开户申请表 PDF（AtRptAccAppForm） |

> `SETTLEGENUPDATE` / `SETTLEINSTANTSYNCEXP` / `RECALSETTLEIOUPENALTY*` / `RECALROLLTRANDTLFXRATE` / `PROSSCUSTWINLOSSTRANLOG` / `SYOTHGRP` 等：**SetQueProcs 可入队**，CallExeProcs **无专 case** → 默认仅 SP。

### 2.2 借贷 / 会籍 / 代理 SMS

| ProcsType | Ext1 | 摘要 |
|-----------|------|------|
| IOUWARNSMS | 否 | 借贷预警 SMS |
| IOUWARN_ONEDAYTOOVERDUESMS | 否 | 逾期前 1 日 |
| SMSIOUFOROVEROUTSTANDINGHALF | 否 | 过半未清 IOU |
| ACCOUNTTYPE_UPV2SMS | 否 | 会籍升级 |
| ACCOUNTTYPE_NEARLYDOWNV2SMS | 否 | 即将降级 |
| AGENTACCOUNTTYPE_G_SMS | 否 | 尊悦 G 升降 |
| AGENTSPECIALCREATESMS | **是** | 特批开户 |
| AGENTSPECIALCREATEREMINDSMS | **是** | 特批提醒 |
| INTRODUCEFOLLOWSTAFFSMS | 否 | 介绍跟进人 |
| AGENTPROFILECREDITSET_SMS | **是** | 批额设定通知 |
| AGENTPROFILECONDITIONSET_MARKERRETURNDAY_SMS | **是** | 还贷天期设定 |
| AGENT_ACCOUNT_UPDATE | 否 | 账户更新 |
| AGENTTRANLOGSMS | 否 | 代理流水 SMS |
| HOLDSMS | **是** | 押码/Hold 类；捞单时间特判 |
| SMSPITTRAN_10MLOSS | 否 | 台桌 10M 输 |

### 2.3 费用 / EasyBet 日结 SMS

| ProcsType | Ext1 | 摘要 |
|-----------|------|------|
| DAILYEXPSMS | **是** | 日费用 SMS V1 |
| DAILYEXPSMS_V3 | 否* | 日费用 V3（*不在 Ext1 数组，走先 SP） |
| DAILYEASYBETSMS | **是** | 好 E 投代理日结 |
| SUNPEOPLEDAILYEASYBETSMS | 否 | SunPeople 好 E 日结 |
| TELBAGENTDAILYSUMSMS | 否 | 电投代理日汇总（旧） |

### 2.4 营运 / Operate SMS

| ProcsType | Ext1 | 摘要 |
|-----------|------|------|
| OPERATERMSMS | 否 | 营运 RM SMS（后补 ExecuteQueProcs） |
| OPERATETABLEHISSMS | **是** | 台桌历史 |
| OPSTOTALWINLOSSROLLINGBYDATESMS | **是** | 输赢转码日汇总 |
| READYTO_OPSTOTALWINLOSSROLLINGBYDATESMS | **是** | 就绪轮询；**延迟 Done** |
| OPERATE_CUST_WIN_DOUBLE_SMS | **是** | 客双倍赢 |
| OP_TELEBET_MONITORING_SMS | **是** | 营运电投转枱 |

### 2.5 SCMv3 / 电投 / 好 E 投 SMS 与截更

| ProcsType | Ext1 | 摘要 |
|-----------|------|------|
| SCMV3_OP_TELEBET_MONITORING_SMS | **是** | V3 转枱追踪 |
| SCMV3_START_TELEBETTING_SMS | **是** | 第一口电投 |
| SCMV3_TELB_NEWCUSTOMER_SMS | **是** | 新增客人 |
| SCMV3_TELB_RESENDPW_SMS | **是** | 重发密码 |
| SCMV3_TELB_RESETPW_SMS | **是** | 重设密码 |
| SCMV3_TELB_AGENT_WEBPW_SMS | **是** | 代理 Web 密码 |
| SCMV3_TELB_AGENT_RESET_WEBPW_SMS | **是** | 重设代理 Web 密码 |
| SCMV3_TELB_EXIT_SMS | **是** | 离场 |
| SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT_SMS | **是** | 钱包买点 |
| SCMV3_TELB_WALLET_CUST_FUND_OUT_SMS | **是** | 客退点 |
| SCMV3_TELB_FUND_IN_FROM_EASYBET_SMS | **是** | 好 E→电投 |
| SCMV3_TELB_AGENT_DAILY_SUM_SMS | **是** | 电投日结(代理) |
| SCMV3_EASYBET_AGENT_DAILY_SMS | **是** | 好 E 日结(代理) |
| SCMV3_EASYBET_SUNPEOPLE_DAILY_SMS | **是** | 好 E 日结(SunPeople) |
| SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT_SMS | **是** | SP 买点 |
| SCMV3_SUNPEOPLE_EASYBET_FUND_OUT_SMS | **是** | SP 退点 |
| SCMV3_TELEBET_CHANGE_ZONE_SMS | **是** | 转场进出 |
| SCMV3_TELEBET_EXCHANGE | **是** | 兑换数据+SMS |
| SCMV3_TELB_DATA_MONITORING_SMS | **是** | 数据监控 |
| SCMV3_MORE_THAN_EIGHT_MILLION_DAILY_SMS | **是** | 客上>800 万日结 |
| TELEBET_WALLET_AGENT_ASSIGN_POINT_SMS | **是** | 旧钱包买点 |
| TELEBET_WALLET_CUST_FUND_OUT_SMS | **是** | 旧钱包退点 |
| ZONEDAYCUTOFF | **是** | 场面截更 → SCM API；**Retry** |
| POKER_ACTIONSHIFTCUT_PROCESS | **是** | 扑克截更 |

> 入队还有 `SCMV3_ACTIONSHIFTCUT_PROCESS`、`SCM_V3_RECAL_TELEBET_PITTRAN` 等：**SetQueProcs 分支有**，CallExeProcs **无专 case** → 默认 SP（或 API 在 SP/其它进程）。

### 2.6 CRM 预订 / 行程 SMS

| ProcsType | Ext1 | 摘要 |
|-----------|------|------|
| ROOMBOOKINGSMSCRM | 否 | 订房 |
| ROOMBOOKINGAGENCYSMSCRM | 否 | 订房中介 |
| CHECKINBOOKINGSMSCRM | 否 | 入住 |
| AIRTICKETBOOKINGSMSCRM / WAITSMSCRM | 否 | 机票 |
| HELIBOOKINGSMSCRM | 否 | 直升机 |
| SHOWBOOKINGSMSCRM | 否 | 表演 |
| PRIVATEPLANEBOOKINGSMSCRM | 否 | 包机 |
| FERRYBOOKINGSMSCRM | 否 | 船票 |
| LEADINGBOOKINGSMSCRM | 否 | 领队 |
| PICKUPDROPOFFBOOKINGSMSCRM | 否 | 接送 |
| TRAVELPACKAGEBOOKINGSMSCRM | 否 | 旅行套餐 |
| TOURGUIDEBOOKINGSMSCRM | 否 | 导游 |
| PURCHASEREMINDERSMSCRM | 否 | 采购提醒 |
| CUSTWINLOSSOPENSMSCRM | 否 | 客输赢开仓 |
| DEPTRESPROOM_CL2SMS / CL3SMS / CSAHCSMS | 否 | 部门客房响应 |

### 2.7 MD / VIP / 生日 / 欢迎 / 其它

| ProcsType | Ext1 | 摘要 |
|-----------|------|------|
| MDMONITORLSTSMS | **是** | MD 监控列表 |
| BDREMINDERFOLLOWSMS | **是** | 生日提醒跟进 |
| BIRTHDAY_REMIND_BOSSSMS / MANAGESMS / CLIENTSMS | 否 | 代理生日 |
| VIP_BIRTHDAY_BOSSSMS / MANAGESMS / CLIENTSMS | 否 | VIP 生日 |
| ROLLEX_WELCOMESMS | 否 | Rollex 欢迎 |
| INACTIVEAGENTMDFOLLOW | 否 | 非活跃代理 MD |
| MDAGENTMDFOLLOWMOVEMENT | 否 | MD 跟进变动 |
| MDAGENTIDENTITYBATCHUPDATE | 否 | 身份批量更新 |
| CHECK_IF_NEED_CHECKIN_REMIND_COMP | **是** | 入住提醒公司 |
| DOCTHUMBNAIL | 否 | 证件缩略图 |
| PREFERENCE_AGENTPREFERENCEDTL_PROCESS | **是** | 偏好明细 |
| CF_AGENT_UPDATE / CF_AGENT_CHIPINT | **是** | CF 代理更新/码息 |
| SF_LOGOUT | **是** | SF 登出 |
| LDAP_AD_CHECK | **是** | AD 检查 |

---

## 3. SetQueProcs 有、CallExeProcs 无 case（仅 SP 默认）

下列在 `spa.SetQueProcs` 有显式入队分支，消费时走 **ProcessQueProcs only**（除非另有专用消费者）：

| ProcsType | 用途感 |
|-----------|--------|
| **SETSETTLEITEMSET** | 佣金设定生成 **（L5 优先）** |
| SETTLEGENUPDATE | 佣金设定更新 |
| SETTLEINSTANTSYNCEXP | 即出同步消费→CRM |
| RECALSETTLEIOUPENALTYAGENTDTLTRAN | 罚息重算 |
| RECALROLLTRANDTLFXRATE | 转码明细汇率重算 |
| SYOTHGRP | 同步其它组 |
| PROSSCUSTWINLOSSTRANLOG | 客输赢日志 |
| RECALTRIPDTLANDTRIPSMSTRACE | 行程明细/SMS 轨迹 |
| SCMV3_ACTIONSHIFTCUT_PROCESS | SCM V3 截更处理 |
| SCM_V3_RECAL_TELEBET_PITTRAN | 电投台桌重算 |
| （及独立 SetQueProcs\* 入队的类型） | 见源控 `spa.SetQueProcs*.sql` |

**发现新类型：**

```text
1) rg "case \"XXX\"" RollsMary.Queue/ApiProcess.cs
2) rg "ProcsType = 'XXX'" spa.SetQueProcs.sql
3) ls spa.SetQueProcs*.sql
4) SELECT DISTINCT wProcsType FROM eQueProcs / eQueProcsDone
```

---

## 4. SMS 发送共性（扩展侧）

```text
switch case
  → 解析 wSpParam（@pDate / @pAgentCodeIn / @pRowID …）
  → Process*SMS / DBJob_QueProcs_Process.*
  → 读模板 / 收件人（mUsrSMSTel、代理手机、群组…）
  → 调 SMS 通道（WebAPI.SMS / 供应商 URL / mSysTable）
  → 多数成功手写 UpdateQueProcs(Status=C)；失败 F + Response
```

| 依赖 | 干净环境 |
|------|----------|
| Queue 服务 + IsIncludeQueProcs=Y | 无 → 全 O |
| SMS 网关 / URL | 无 → 任务 F 或假成功视实现 |
| 收件人表空 | 发出 0 条（AR/E1 类） |
| SCMv3_API_URL | 截更/部分 SCM 类型失败 |

与 **SMSEnquiry** 查询模块：Enquiry 读历史 SMS 事实；**本表是入队发送**，不是查询 UI。

---

## 5. 干净环境必挂 QE1–QE10

| 码 | 条件 | 现象 |
|----|------|------|
| **QE1** | 无 Queue 服务 | eQueProcs 长期 **O** |
| **QE2** | IsIncludeQueProcs≠Y | 同上（H2） |
| **QE3** | SETSETTLEITEMSET 堆 O | 月结佣金设定空 |
| **QE4** | SMS 类型 C 但无手机 | 「成功」无短信 |
| **QE5** | Ext1 类型扩展抛错 | Status **F**，SP 可能未跑 |
| **QE6** | Retry 耗尽（截更） | F；SCM 未通知 |
| **QE7** | mQueProcsGroup 未配 | 大批量日结挤同一线程慢 |
| **QE8** | HOLDSMS 时间窗外 | 看似不消费 |
| **QE9** | SCMV3_TELEBET_EXCHANGE 06:00 窗 | 短暂不捞 |
| **QE10** | 只清了 SMS 未清佣金队列 | 佣金仍空 |

```text
演示优先级：
  1) SETSETTLEITEMSET → C + eSettleItemSet 有行
  2) 可选：一条 DAILY*SMS 或 SCMV3_* 看通道
  3) 不必清空全部历史 O 行
```

---

## 6. VERIFY（有库）

```sql
-- 结构
SELECT OBJECT_ID('dbo.eQueProcs'), OBJECT_ID('dbo.eQueProcsDone'),
       OBJECT_ID('dbo.mQueProcsGroup'),
       OBJECT_ID('spa.ExecuteQueProcs'), OBJECT_ID('spa.SetQueProcs');

-- 积压
SELECT wProcsType, wStatus, COUNT(*) n
FROM eQueProcs
GROUP BY wProcsType, wStatus
ORDER BY n DESC;

-- 佣金优先
SELECT TOP 30 RowID, wProcsType, wSpName, wStatus, wCrtDt, wResponse
FROM eQueProcs
WHERE wProcsType = 'SETSETTLEITEMSET' OR wSpName LIKE '%SettleItemSet%'
ORDER BY RowID DESC;

-- 手工消费（慎用）
-- EXEC spa.ExecuteQueProcs @pRowId = <O的RowID>;
```

宿主：Windows 服务 `RollsMary.Queue`；配置见 Que 宿主文档。

---

## 7. 源码锚点

| 项 | 路径 |
|----|------|
| CallExeProcs | `RollsMary.Queue/ApiProcess.cs` |
| 定时捞单 | `RollsMary.Queue/Queue.cs` |
| SMS 进程 | `RollsMary.Queue/Process/DBJob_QueProcs_Process.cs` |
| ExecuteQueProcs | `spa.ExecuteQueProcs.sql` |
| 入队主干 | `spa.SetQueProcs.sql` + `spa.SetQueProcs*.sql` |
| 表 | `eQueProcs` · `eQueProcsDone` · `mQueProcsGroup` |
| 附录 | L4-L5-VERIFY **附录 A/B** |
| 佣金专册 | eQueProcs佣金队列… · ExecuteQueProcs宿主… |

---

## 8. 未展开

- 每类 Process*SMS 收件人 SQL 全表  
- SMS 供应商协议与 WebAPI.SMS 路由  
- OperateDB 双库 ExecuteQueProcs  diff  
- 优先级 / mQueProcsGroup 生产配置样例  

---

## 9. STOP

- **队列 O ≠ 转码失败**；先看 Queue 与 IsIncludeQueProcs。  
- **SMS C ≠ 用户收到**（通道/手机）。  
- L5 只要求佣金链可证；本表是目录，不伪造发送成功。  
