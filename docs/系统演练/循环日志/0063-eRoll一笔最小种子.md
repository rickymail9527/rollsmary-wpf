# 0063 · eRoll 一笔最小种子 + GetRollEnq 绿

- 日期：2026-07-27  
- 触发：自治（mAgent 已有 → 冲流水天花板）  
- 约束：仅 `docs/**`  

## 做了什么

1. 按 `GetRollEnq` INNER 三件套 + `mAgentLevel` 自指，写 `模拟/eRoll一笔最小种子.sql`  
2. 补 `mRollType` C/I、`mRollCombo` 一行（mac01 / HKDB / HKD）  
3. Docker 灌入并 **`spq.GetRollEnq` 返回 H+D 行**  

## 实测

| 对象 | COUNT / 结果 |
|------|----------------|
| mRollType (comp10) | 2 |
| mRollCombo (mac01) | 1 |
| mAgentLevel (DEMO) | 1 |
| eRollTran / Dtl / Ratio | **1 / 1 / 1** |
| GetRollEnq | **D + H** · Agent DEMO001 · 金额侧展示约 100（库内 `wRolling=100000`；单位/折算以 SP 为准） |
| TranNo | `D20260727001` · Guid `DEMO-ROLL-0063` |

## 非宣称

- 非 `spa.eRollTranRecordInsertXML` / `SetRollingV2` 正式写路径  
- 非 eIOU / 码房 eChip 余额世界  
- 非 L4 客户端画面  
- 佣金 `SetSettleItemSetGenerate` 未跑（无完整转码状态机）  

## 产物

- `模拟/eRoll一笔最小种子.sql`  
- 编排链已挂  
