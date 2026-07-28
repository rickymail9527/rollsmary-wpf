# 0066 · 存卡 B + 一条龙 eRollingCentre

- 日期：2026-07-27  
- 触发：自治  
- 约束：仅 `docs/**`；Docker 可 ALTER 补列  

## 做了什么

1. **存卡 B**：`eChipTran` Type=B · CS · O · GetChipTran 绿  
2. **一条龙**：`eRollingCentre` PlayType=**A** + Dtl `ECHIP_B` O + `ROLLING` 绑 `D20260727001`  
3. **结构漂移**：权威 SP 引用 `wCustomerRid`/`wDepositor`，表文件无 → Docker 幂等 ALTER；并部署缺失的 `spq.GetRollingCenterLst`  
4. 脚本：`模拟/eChipB与RollingCentre一笔最小种子.sql`  

## 实测

| 项 | 结果 |
|----|------|
| chipB_cnt | 1 · Ref `DCHIPB20260727` |
| eRollingCentre / Dtl | 1 / 2 |
| **GetChipTran B** | 有行 |
| **GetRollingCenterLst** | DEMO001 · `DRC20260727` · Batch `DEMO-RC-BATCH-0066` |
| **GetRollingCenterDetailsLst** | 卡 `D20260727001` · Rolling 100000 |

## 口径注意

- 列表默认 ShowOutStanding=Y 时 **必须** 有 `ECHIP_B` 或 `EIOU` 且 Status=O 的 Dtl  
- PlayType 必须 **A**（非空）  
- DetailsLst：`Dtl.wRefNo = eRollTran.wTranNo`  

## 非宣称

- 非正式 SetRollingCentre / 开数全状态机  
- 未 L4  
- 补列未回写权威表文件（仅 Docker 演示）  
