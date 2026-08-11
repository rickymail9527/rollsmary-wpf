# 循环 0024 — ROLLCENTERDTL / Pit / 码房提交门禁

## 产出

- `模拟/ROLLCENTERDTL-Pit-码房提交门禁.md`
- 更新 INDEX / STATE / README / 空库一页纸

## 要点

1. 一条龙详情资金源 = eRollingCentreDtl（非 ROLLING）分 CR/CHIPI/IOU/FIOU。  
2. Save_Checking：卡合计必须对齐资金源；要出码人+证件+点输入。  
3. 写主路径 spa.SetRollingV2；Pit 可挂 ReferRID。  
4. Pit 列表在 **SUNERP**；CHECKIN→详情，DEPOSIT 等→码房。  
5. 码房 Before_Save 金额对齐 + CashOut/IVR + SetChip/SetCapital。  
