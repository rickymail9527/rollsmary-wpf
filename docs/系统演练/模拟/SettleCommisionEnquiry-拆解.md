# SettleCommisionEnquiry · 月结佣金设定查询拆解（纯静态）

> FunctionCd：`SETTLECOMMISIONENQUIRY`  
> 版面注释：账房查户口月结佣金  
> SP：`spq.GetSettleItemSetSummary_ByAgentCodeIn`  
> 事实核：**eSettleItemSet** + 条件 **arch.vwSettleItemSet**

---

## 1. 链

```text
菜单 SETTLECOMMISIONENQUIRY
  → SearchPanel：代理 + 文本年月 wText1
  → LoadData
  → GetSettleItemSetSummary_ByAgentCodeIn(pAgentCodeIn, pYearMth, pCompNo?, pLineGrp)
  → 客户端按 wCurrCode 分组展示
```

注意：UI Rt **只显式设** `pYearMth`、`pAgentCodeIn`、`pLineGrp`；  
Linq SP 还有 `pCompNo` — 若 Rt 默认 0，SP `@pCompNo = 0` 需看 SP 是否当「不限」（头注释 EXEC 仅 Agent+YearMth）。

---

## 2. UI 参数

| UI | 字段 | 默认 |
|----|------|------|
| 年月文本 | pYearMth | **yyyyMM**（UTC 当前月） |
| 代理 | pAgentCodeIn | 必填业务上（空则难有汇总） |
| 线组 | LoginInfo.wLineGrp | 登录带入 |

无公司多选、无日期期间（只有生效年月维）。

---

## 3. SP 逻辑摘要

```text
GetUseArch('eSettleItemSet', YearMth+'01')
cte =
  eSettleItemSet
  UNION ALL arch.vwSettleItemSet (若 UseArch=Y)
按代理码落在 AgentCodeIn01..10 等列展开佣金/消费率
  → 按公司/币/码/玩法透视
  → C/S/I/CI/MI 等 roll 类型佣金与消费率列
JOIN mCompany 取名
```

宽表：`wAgentCodeIn01`…`10` 与多档 `wCommRate`/`wDrinkRate` — **设定型主数据**，不是流水。

---

## 4. 表字典

| 表 | 作用 |
|----|------|
| **eSettleItemSet** | 月结佣金设定（生效/失效年月、代理档、费率） |
| **arch.vwSettleItemSet** | 归档 |
| **mCompany** | 公司名/排序 |
| GetUseArch | 是否读 arch |

---

## 5. 空库必挂（SC 码）

| 码 | 条件 | 后果 |
|----|------|------|
| SC1 | eSettleItemSet 0 行 | 必 0 |
| SC2 | 代理码未出现在任何 AgentCodeIn0x | 0 |
| SC3 | YearMth 不在 Effect–Expire | 0 |
| SC4 | LineGrp 过滤掉 | 0 |
| SC5 | 客户端 CurrencyList 缺币种 | 展示异常（有数时） |
| SC6 | 未选/空代理 | 通常无记录提示 |

与「当月有转码」无关：这是 **设定表**，不是 eRoll 流水。

---

## 6. 判决

```text
月结佣金查询 0
  1) eSettleItemSet 有没有该代理+年月
  2) 不是查 eRoll / eIOU
  3) 线组
```
