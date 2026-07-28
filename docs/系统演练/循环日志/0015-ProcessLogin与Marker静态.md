# 循环 0015 — ProcessLogin 一页纸 + Marker 借贷字典

## 产出

- `模拟/ProcessLogin-状态机一页纸.md`（L1–L8）
- `模拟/Marker借贷-表级字典与空库必挂.md`（M1–M10）
- 更新 `空库静态推演一页纸.md`

## 静态要点

1. ProcessLogin：窄表、TRUNCATE LineGrp、ReadOnly 不写 FailCnt。  
2. OsList 主事实是 **eSpecialIOUTran**（非注释掉的 eIOUTran）+ **IOUSite** Lookup 可滤光全表。  
3. GetRptMarker 更重：eIOUTran+Special+arch+SHR_MODE+eCompShift 推期间。  
4. 转码/借贷同属「登录成功推不出列表有数」。  
