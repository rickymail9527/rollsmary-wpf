# 循环 0025 — SetRollingV2 状态机 · CounterRolling 对照

## 产出

- `模拟/SetRollingV2状态机与CounterRolling对照.md`
- 更新 INDEX / STATE / README / 空库一页纸

## 要点

1. 一条龙写 = SetRollingV2（P0–P20）：Combo/卡/资金源 → eRoll* → 中心 → 可选 SUNERP Pit → Que 佣金。  
2. 账房写 = SetCounterRolling → SetRolling（非 V2）；pTryRun 双阶段。  
3. 共享 eRollTran + mRollCombo；一条龙独有中心资金源与证件门禁。  
4. 佣金异步 eQueProcs SETSETTLEITEMSET。  
