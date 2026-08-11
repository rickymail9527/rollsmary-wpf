# 循环 0049 — BalUpdate / SetMthEnd 分支地图（离线残留收口）

## 产出

- `模拟/BalUpdate-SetMthEnd分支地图.md`
- STATE / README / INDEX / 总计划 optional-next / 门禁 §25
- 离线深度分析 **残留关闭**（不宣称 L4–L5）

## 要点

1. **BalUpdate**：`add|delete`；BalType vs NormBal 翻号；**AcctGrp≤4 = BS**，否则 P&L + 本年利润/留存。  
2. **BalCreateProcess** 补 GlBalance 空行（MAIN+原币）；**BalUpdateProcess** 滚 wCurAmt/wPerAmt。  
3. **SetMthEndInfo**：CreateRec Y/N · TryRun 0/1 · Location ''/场/All；philip01 早退；Service Already existed；已月结禁重落。  
4. **DailyTryRunMthEnd** + **SETMTHENDINFO** 队列路径；正式表 ≠ TryRun 影表。  
5. 必挂 **BM1–BM16**；与 GlVou **GV\*** / 出粮 E1 交叉判决。

## 验收

- `验证离线收口.sh` → **OVERALL PASS**（含 §25）  
- 仅 `docs/**` 变更  
- L4–L5 仍移交  
