# ExecuteQueProcs 宿主 · SetSettleItemSetGenerate 展开（纯静态）

> 承接 [`eQueProcs佣金队列与SetRolling对照.md`](./eQueProcs佣金队列与SetRolling对照.md)。  
> 本册：**谁消费队列**、**怎样拉单执行**、**Generate 如何按 RollType 铺佣金设定行**。

---

## 0. 总览

```text
转码 SP 末尾
  → spa.SetQueProcs('SETSETTLEITEMSET')
  → eQueProcs (Status=O, SpName=spa.SetSettleItemSetGenerate)

Windows 服务 RollsMary.Queue  (服务名: RollsMary.QueueService)
  → Timer ~10s
  → spq.GetQueProcs(Prev, Curr)   -- 捞 O 行 + 分组
  → 多线程 CallExeProcs
  → spa.ExecuteQueProcs(RowID)
  → EXEC spa.SetSettleItemSetGenerate …

结果：eSettleItemSet 多行 (Type 常 OD/I 等)
  → SETTLECOMMISIONENQUIRY 可查
```

**演示机无 Queue 服务 = eQueProcs 永久 O = 月结佣金空（Q2）。**

---

## 1. 宿主：RollsMary.Queue

### 1.1 工程与安装

| 项 | 值 |
|----|-----|
| 工程 | `RollsMary/RollsMary.Queue/` |
| 入口 | `Program.cs`：`-service` / `-debug` / `-install` / `-uninstall` |
| 服务显示名 | **RollsMary Queue Service** |
| 服务名 | **RollsMary.QueueService** |
| 账户 | LocalSystem（ProjectInstaller） |
| 启动类型 | Automatic |

```text
-install  → 注册 exe -service
-debug    → 控制台 StartServer（开发）
```

### 1.2 配置闸门（App.config）

| Key | 作用 |
|-----|------|
| **IsIncludeQueProcs** | **`Y` 才跑 eQueProcs**；否则完全不捞佣金队列 |
| Inclusive / Exclusive | 其它 QueueType（CALI/SMART…）过滤；与 QueProcs 并行 |
| MaxSubThreads | 子线程上限（默认 10） |
| QueProcsNewThreadTypes | 历史：按类型拆线程；现多由 **mQueProcsGroup** 驱动 |
| 连接串 | DBConfig / connectionStrings → RollsMary 主库 |

```xml
<add key="IsIncludeQueProcs" value="Y"/>
```

### 1.3 运行循环

| 步骤 | 实现 | 参数 |
|------|------|------|
| 定时 | `System.Timers.Timer` | **Interval = 10 秒** |
| 拉单 | `QueueInfo.GetQueProcs` → **spq.GetQueProcs** | 水位线 Prev/Curr DateTime |
| 分组 | LEFT JOIN **mQueProcsGroup** | 有 GroupCode 的 ProcsType 独立线程池 |
| 排序 | Priority ASC, CrtDt ASC | |
| 执行 | `ApiProcess.CallExeProcs` → **ExecuteQueProcs** | CommandTimeout ≈ **DelayTimeQueProcs=1900s** |
| 完成 | SP 内 Status→**C**；超 20 分钟 Warn 日志 | |

```text
GetQueProcs 条件（摘要）：
  eQueProcs.wStatus = 'O'
  + 时间水位 / 卡住重试（UpdDt 过旧）
  + HOLDSMS 特殊时间
  + SCMV3_TELEBET_EXCHANGE：每天 06:00–06:05 跳过（避 mAgentBal 冲突）
```

### 1.4 与 SQL Agent Job 的关系

部分 SP 注释写「**需要用 job 去 call**」向 eQueProcs **入队**（如 EasyBet 日结 SMS）。  
**消费**主路径是 **Queue Windows 服务**，不是客户端 WPF。  
另有 OperateDB 侧 `ExecuteQueProcs` 副本（双库部署时需对齐）。

### 1.5 必挂 H1–H8

| 码 | 条件 |
|----|------|
| H1 | 未安装/未启动 RollsMary.QueueService |
| H2 | IsIncludeQueProcs ≠ Y |
| H3 | 连接串指错库 / 无权限 |
| H4 | GetQueProcs 捞不到（时间窗/状态） |
| H5 | 线程全忙，任务积压 |
| H6 | Execute 超时/死锁 → 行不落 C |
| H7 | 06:00 窗口跳过 TELEBET_EXCHANGE 类 |
| H8 | 只跑了 Inclusive=某 API、误以为含 QueProcs（看 IsIncludeQueProcs） |

---

## 2. spa.SetSettleItemSetGenerate 展开

### 2.1 职责（源码注释）

```text
Agent 做转码时若无佣金设定，Gen 1 set 当前转码相关设定
旧：SetManilaSettleItemSet / SettleItemSetCreate
补缺工具：util.SetSettleItemSetGenerateMissing
```

### 2.2 输入参数

| 参数 | 来源（队列 XML） |
|------|------------------|
| pCompNo / pCageCodeIn | 转码公司厅柜 |
| pAgentCodeIn | 代理 |
| pYearMth | 年月 |
| pCurrCode / pFxRate | 币/汇 |
| pChipCode / pPlayType / pShowType | 出码维（V1 关键） |
| pUpdBy / pUpdDt | 操作者 |
| pAppRID | 可选：特定佣金申请映射（SUNERP） |
| pErrCode / pErrMsg | 输出 |

样例：

```sql
EXEC spa.SetSettleItemSetGenerate
  @pCompNo=10, @pCageCodeIn='100001…', @pAgentCodeIn='1000010180',
  @pYearMth='201610', @pCurrCode='HKD', @pFxRate=1,
  @pChipCode='HKD', @pPlayType='', @pShowType='', @pUpdBy=0, @pUpdDt=…
```

### 2.3 阶段流水（静态）

```text
G0  读 mAgent：LineGrp / ShareGrp；外线组判定
G1  ShowType=BX 时可能再 Gen 一套 A 数 Chip（mRollCombo）
G2  建 #sCompList（公司厅柜范围）
G3  展开代理层级 mAgentLevel → AgentCodeIn01…10 + Level
G4  Introducer / 公司关联码
G5  #sCompRollTypeList =
      mRollType (Status=A)
      ⋈ #sCompList
      ⋈ mSettlePeriod (Year+Month = pYearMth)
      + 本地币标志 LINE_SETTLE_USE_LOCALCURR
G6  缓存已有 eSettleItemSet：
      Type='I' 个人 + Type='D' 默认线组空
G7  对每个 (Comp, Cage, RollTypeCode)：
      若无 Type=I 且匹配 Chip/Play/Curr/Agent 的该 RollType
      → 从默认设定取 Comm/Drink 费率
      → 按层级铺 CommRate01…10 / Intro
      → 写入待插列表（Status 受 Default 规则）
G8  INSERT eSettleItemSet（批量）
G9  可选 SUNERP SetSpecificCommissionApplicationSettleItemSetMap
G10 COMMIT / CATCH 999 + WriteErrorLog
```

### 2.4 关键主数据依赖

| 对象 | 用途 |
|------|------|
| **mAgent** | 线组/分享组 |
| **mAgentLevel** | 上线 1–10 层 |
| **mRollType** | **每个公司激活的转码类型码**（展开维度） |
| **mSettlePeriod** | 期 + YearMth 必须对上 |
| **mRollCombo** | BX 时 A 数 Chip |
| **eSettleItemSet Type=D** | 默认费率模板 |
| **eSettleItemSet Type=I** | 已有个人设定（有则跳过该 RollType） |
| mSysTable LINE_SETTLE_USE_LOCALCURR | 本地结算币 |

**空库必挂：** 无 mRollType / 无 mSettlePeriod 当期 / 无 Type=D 默认费率 → Generate 空转或费率全 0。

### 2.5 与转码入队条件的关系

转码侧比较的是 **Type='OD'** 行数 vs RollType 数（见 0025/0026）。  
Generate 循环 dig 的是 **mRollType × 公司 × 期**，写的是 **个人 I 等**（Enquiry 月结读汇总 SP 再聚合）。  

静态判决：

| 现象 | 可能 |
|------|------|
| 队列 C 但 Enquiry 仍空 | 年月/代理/币/线组过滤；或只写了 I 查的是别的 Type |
| Generate 很快成功但无新行 | 每个 RollType 已有 I 设定（G7 跳过） |
| 部分 RollType 有、部分无 | mRollType 不全或某 Type 有 I |
| V2 表有、V1 无 | 走了 V2Generate 另路，队列仍指 V1 |

### 2.6 V2 对照（简述）

`spa.SetSettleItemSetV2Generate`：同样 #sCompList / RollType 思路，但 **eSettleItemSetV2 去掉 Chip/Play 维**（OP#29498）。  
**SetQueProcs SETSETTLEITEMSET 仍指向 V1 Generate**，除非别处改 SpName。

### 2.7 必挂 G1–G9

| 码 | 条件 |
|----|------|
| G1 | mAgent 无线组/层级 |
| G2 | mRollType 无 A 行 |
| G3 | mSettlePeriod 无该 YearMth |
| G4 | 无 Type=D 默认费率 |
| G5 | 已有 I 全覆盖 → 看似「没 Gen」 |
| G6 | Chip/Play/Curr 与查询不一致 |
| G7 | 外线组路径不写/少写 |
| G8 | SUNERP AppRID 映射失败 |
| G9 | 事务回滚 999 |

---

## 3. 端到端 VERIFY

```text
1. 服务
   sc query RollsMary.QueueService
   或任务管理器 / services.msc
   确认 App.config IsIncludeQueProcs=Y 且连正确库

2. 队列
   SELECT TOP 50 RowID, wProcsType, wSpName, wStatus, wCrtDt, wUpdDt, wResponse
   FROM eQueProcs
   WHERE wSpName LIKE '%SettleItemSet%' OR wProcsType='SETSETTLEITEMSET'
   ORDER BY wCrtDt DESC;
   -- O 积压 → H1/H2；C 仍无设定 → G*

3. 主数据
   SELECT COUNT(*) FROM mRollType WHERE wStatus='A';
   SELECT TOP 5 * FROM mSettlePeriod WHERE wYear+wMonth=@ym;
   SELECT COUNT(*) FROM eSettleItemSet WHERE wType='D';

4. 结果
   SELECT wRollTypeCode, wType, wCurrCode, wChipCode, wEffectYearMth
   FROM eSettleItemSet
   WHERE wAgentCodeIn=@agent AND wType IN ('I','OD')
   ORDER BY wRollTypeCode;

5. 手工（仅测试库）
   EXEC spa.ExecuteQueProcs @pRowId=<O的RowID>;
   -- 或直接 EXEC spa.SetSettleItemSetGenerate …
```

---

## 4. 源码锚点

| 项 | 路径 |
|----|------|
| Windows 服务 | `RollsMary.Queue/Program.cs` · `QueueService.cs` · `Queue.cs` |
| 配置 | `RollsMary.Queue/App.config`（IsIncludeQueProcs） |
| 拉单 | `spq.GetQueProcs.sql` |
| 执行 | `spa.ExecuteQueProcs.sql` · `QueueInfo.ExecuteQueProcs` |
| 超时 | `Share.Global.Param.DelayTimeQueProcs` = 1900 |
| 分组 | `Tables/dbo.mQueProcsGroup.sql` |
| 生成 | `spa.SetSettleItemSetGenerate.sql`（~1.4k 行） |
| V2 | `spa.SetSettleItemSetV2Generate.sql` |
| 补缺 | `util.SetSettleItemSetGenerateMissing` |

---

## 5. 未展开（可下轮）

- CallExeProcs 全 ProcsType 分支表  
- Marker_DICJ / 报表 DICJ 模板字段  
- ~~CallExeProcs 全 SMS 类型~~ → **[CallExeProcs-SMS类型表.md](./CallExeProcs-SMS类型表.md)**
- mQueProcsGroup 生产配置样例导出  
