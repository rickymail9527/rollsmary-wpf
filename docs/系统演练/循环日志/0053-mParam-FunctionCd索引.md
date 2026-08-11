# 0053 · mParam FunctionCd 只读索引（自治）

- 日期：2026-07-27  
- 约束：仅 `docs/**`；未改业务源码  

## 本轮

1. mParam **337 / 67 FunctionCd** 全量索引 → TSV  
2. 族归桶；控件类型；admin RF 覆盖  
3. `GetParamList(RMARKERRPT)` OK  
4. 明确 **44 码 UC_AGENT vs mAgent=0**  
5. 差集探测 SQL（REPORT 有、mParam 无）  

## 产物

- `模拟/mParam-FunctionCd只读地图.md`  
- `模拟/mParam-FunctionCd探测.sql`  
- `清单/mParam-by-FunctionCd.tsv`  

## 边界

- 参数面板有数 ≠ 报表业务数  
- 未覆盖全仓全部报表码（只覆盖已灌 mParam 的 67）  
