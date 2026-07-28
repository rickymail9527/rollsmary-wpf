# 借贷/Marker 列表：表级字典 + 空库必挂（纯静态）

> 源：  
> - `dbo.spqGetMarkerOsList`（海外借貸現況，~252 行）— 主事实现为 **eSpecialIOUTran**  
> - `spq.GetRptMarker`（借貸現況表，~1228 行）— **eIOUTran** + **eSpecialIOUTran** + arch  
> UI 参数习惯见 `技能/业务列表过滤-转码与借贷样例.md`

---

## 1. 脊柱位置

```text
登录 + 菜单（借贷/Marker 相关 Function）
  → 选公司/代理/截点日/是否过期/线组/层级
  → GetMarkerOsList 或 GetRptMarker
  → 列表 0 行 ≠ 登录失败
```

---

## 2. 两支 SP 对照

| | **spqGetMarkerOsList** | **GetRptMarker** |
|--|------------------------|------------------|
| 定位 | 海外借貸現況列表 | 借貸現況报表（更重） |
| 主事实 | **eSpecialIOUTran**（代码里 iou 别名；eIOUTran 已注释掉） | **eIOUTran** + **eSpecialIOUTran**（+ arch 视图可选） |
| 公司 | 逗号 `@pCompNo`；可空 | XML/列表；空则从逻辑补 |
| 厅柜 | 较弱 | 显式 Cage 列表；空可从 mCage 扩 |
| 层级 | mAgentLevel / fnGetLevelList | fnGetLevelListWithFilter + ShowLevel |
| 期间 | mSettlePeriod（主公司 + GETDATE） | mSettlePeriod + **eCompShift** 未完成班取日 |
| 开关 | — | mSysTable **SHR_MODE** 等 |
| 站点 | mLookup **IOUSite** Active | 多站点/外线过滤（注释 OP#） |

---

## 3. 表级字典（合并）

### 3.1 主数据 / 参数

| 表/对象 | 作用 | 空时 |
|---------|------|------|
| **mCompany** | 公司维；OsList 取 wMain=1 当默认主公司 | 无主公司 → YearMth 算不出 |
| **mCage** | Rpt 补厅柜 | 厅柜维空 |
| **mAgent** | 代理码/线组/ShareLevel/上级 | INNER 掉光 |
| **mAgentLevel** | 上下线展开 | 层级列表空 → 事实 INNER 0 |
| **mSettlePeriod** | 当前 YearMth（按今天或班次日） | 层级函数/期间逻辑偏 |
| **eCompShift** | Rpt：未完成班 max(wDate) 推期间 | 注释称 period 不齐会拿不出数（曾改 LEFT JOIN） |
| **mSysTable** | SHR_MODE 等 | 股东展示模式不对 |
| **mLookup** | OsList：`wType='IOUSite' AND wActive='Y'` | **站点过滤掉全部** |
| **mCustomer** | LEFT 客户名 | 可空 |
| **fnCounterExcludeLineGrp*** | 排除某些代理×公司 | 排除列表过宽 → 0 |

### 3.2 借贷事实

| 表 | 谁用 | 关键过滤（静态） |
|----|------|------------------|
| **eSpecialIOUTran** | OsList 主；Rpt 也用 | TranType∈SO/IO/CIO/TSO；Status O 或结算日；**wType='F'**；截止日 |
| **eIOUTran** | Rpt 主路径 | 未还/已还、过期、类型 IOU… |
| **arch.vwIOUTran** / **vwSpecialIOUTran** | Rpt 可选 | 旧数据开关 @sUseArch* |

OsList 对事实是 **inner join** 公司 + Level 临时表 + mAgent×2 + **mLookup 站点**。

---

## 4. 静态数据流（OsList 简化）

```text
拆公司列表 → 排除线组代理
  → 主公司 + mSettlePeriod(今天) → YearMth
  → 建 #sTmpLevelList（mAgentLevel / fnGetLevelList）
  → 特殊 IOU 归还汇总 #sAfterRtnList
  → FROM eSpecialIOUTran
       INNER mCompany, Level, mAgent, mAgent(层级), mLookup(IOUSite)
       LEFT 上级代理、归还、客户
  → 过滤类型/状态/线组/过期/截点日/wType=F
  → 输出列表
```

---

## 5. 空库必挂（M 码）

| 码 | 条件 | 后果 |
|----|------|------|
| M1 | eSpecialIOUTran / eIOUTran **0 行** | **必 0** |
| M2 | mAgent 0 或 Level 展不开 | INNER 0 |
| M3 | 公司列表与事实 Comp 不交 | 0 |
| M4 | mLookup 无 IOUSite Active | OsList **整表被站点条件滤光** |
| M5 | 只查过期且 CreditDay 使过期集空 | 0 |
| M6 | CutOff 日早于全部单据 | 0 |
| M7 | LineGrp / ShowLineGrp 过窄 | 0 |
| M8 | Rpt 走 arch 但 arch 空 | 对应段 0 |
| M9 | 无 mSettlePeriod / 无主公司 | 层级 YearMth 怪 → 0 或错 |
| M10 | 有登录无借贷事实 | 剧本 B：能进窗查必 0 |

---

## 6. 与转码对比（静态）

| | 转码 GetRollEnq | 借贷 Marker |
|--|-----------------|-------------|
| 事实核 | eRollTran* | eIOUTran / eSpecialIOUTran |
| 额外易挂 | Comp/Cage 多选空 | **IOUSite Lookup**、过期算法 |
| 跨库 | Telebet 支线 | 较少；arch 视图 |

两者都是：**登录成功推不出事实表有数**。

---

## 7. 一页判决

```text
借贷列表 0
  1) 事实表是 eSpecialIOU 还是 eIOU？（OsList vs Rpt）
  2) 静态：无备份 → M1 停
  3) Lookup IOUSite、公司多选、截点日、过期勾选
  4) 层级/线组
```
