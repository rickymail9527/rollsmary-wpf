# 循环 0026 — eQueProcs 佣金队列 · SetRolling 对照

## 产出

- `模拟/eQueProcs佣金队列与SetRolling对照.md`
- 更新 INDEX / STATE / README / 空库一页纸

## 要点

1. 转码成功 ≠ 佣金设定有行；差在 eQueProcs + ExecuteQueProcs。  
2. SETSETTLEITEMSET → spa.SetSettleItemSetGenerate（V1）；V2 Generate 另路。  
3. SetRolling = 账房单条 + 强 Ref 校验；SetRollingV2 = 多卡+中心+Pit。  
4. 开户不 Gen 佣金，首次转码才入队。  
