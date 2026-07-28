# 循环 0030 — Marker_DICJ 与报表模板对照

## 产出

- `模拟/Marker_DICJ与报表模板对照.md`
- 更新 INDEX / STATE / README / 空库一页纸

## 要点

1. 列表 **MARKERLST_DICJ** / 详情 **MARKERDTLV2_DICJ**；SP 仍 GetIOUTran_ByCage / eIOUTran。  
2. 列表 FunctionCd 固定 DICJ，与主站「== MARKERLST」分支比较易错（MD1）。  
3. 报表 `*_DICJ` 类 + pSource 后缀；Marker 报表 **硬滤 HKD**。  
4. 不宣称 L4/L5；真库仍走 VERIFY 一页纸。  
