# 0065 · eChip/eCapital 码房一笔 + GetChipTran / Hold 绿

- 日期：2026-07-27  
- 触发：自治（eIOU 后冲 FINANCIAL_CENTRE）  
- 约束：仅 `docs/**`  

## 做了什么

1. 写 `模拟/eChip码房一笔最小种子.sql`  
2. **存单** `eChipTran` Type=**I** · TranType=**CS** · Status=**O** · 经 `treChipTranInsert`  
3. **持** `eCapitalTran` Type=**H** · TranType=**CS** · Status=**O** · 空 IOURefNo  
4. Docker 验收  

## 实测

| 对象 | 结果 |
|------|------|
| eChipTran / I+O | 1 / 1 |
| eCapitalTran / Hold | 1 / 1 |
| mAgentBal (DEMO) | 1（触发器建） |
| **GetChipTran** pType=I Status=O | **有行** · Ref `DCHIP20260727` · 80000 |
| **GetCapitalTran_ByAgent_Hold** | **有行** · Ref `DHOLD20260727` · 30000 |

## 非宣称

- 非正式 spa.SetChip / 提码  
- 存卡 B 面板、Freeze、月息未灌  
- L4 客户端未验  
