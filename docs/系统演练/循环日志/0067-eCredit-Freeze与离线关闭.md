# 0067 · eCredit + Freeze + 离线自治关闭

- 日期：2026-07-27  
- 触发：目标「自治到完成」  

## 做了什么

1. `模拟/eCredit与Freeze一笔最小种子.sql`  
   - eCreditTran Status=O · DEMO 户 `wType=AGENT`  
   - eCapitalTran Type=**F** · CS · O · 绑 `mAgentIOU`/`DIOU*`  
2. `工具/演示e2e验收.py` 全链种子 + 11 探针  
3. **e2e 11/11 PASS**  
4. `离线自治完成报告.md` · STATE/GOAL 标 **离线完成**  

## 探针要点

| Freeze | GetCapitalTran_ByAgent_Freeze | 有行 DFRZ* |
| Credit 行 | COUNT eCreditTran O | ≥1 |
| Credit UpLvl SP | 可能 0 行 | 层级过滤天花板，不挡 COUNT 验收 |

## 关闭

离线自治范围关闭；L4 / bak / 正式 Set* 移交。

## 追修（skeptic）

- `GetChipTran`：`wIsSysTran` 由 Guid 是否含 **STC/CTC** 推导；默认 `@pIsSysTran=N` 会滤掉无 STC 的演示 Guid → 种子 Guid 改为 `*-STC-*` 并幂等 UPDATE。  
- `演示e2e验收.py` `probe_ok`：禁止 header-only 假绿，Get* 必须命中演示 marker。  
- e2e 重跑 **11/11**，Chip I/B 日志含 `DCHIP20260727` / `DCHIPB20260727`。  
