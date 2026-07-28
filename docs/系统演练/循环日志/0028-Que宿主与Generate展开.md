# 循环 0028 — ExecuteQueProcs 宿主 · SettleItemSetGenerate 展开

## 产出

- `模拟/ExecuteQueProcs宿主与SettleItemSetGenerate展开.md`
- 更新 INDEX / STATE / README / 空库一页纸

## 要点

1. 消费者 = Windows 服务 **RollsMary.QueueService**；IsIncludeQueProcs=Y；Timer 10s。  
2. GetQueProcs 捞 O → ExecuteQueProcs → SetSettleItemSetGenerate。  
3. Generate = mRollType × 期 × 层级费率；依赖 Type=D 默认；已有 I 则跳过。  
