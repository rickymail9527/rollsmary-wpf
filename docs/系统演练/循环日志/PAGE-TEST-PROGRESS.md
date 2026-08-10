# 全功能页面自动化测试 — 进度

> GOAL：`GOAL-全功能页面自动化测试.md`  
> 最新 VERIFY：`VERIFY-PAGE-TEST-20260809c-SUMMARY.md`  
> map：`清单/page-api-map.json`（`2026-08-09c`，含 viewNamespace/dllHint）  
> 菜单：`清单/menu-inventory-101.json`（101 MENU，映射 47）

## 状态

| 阶段 | 状态 | 备注 |
|------|------|------|
| Phase 0 盘点 | ✅ | 101 MENU + map **52** 页 + UI 字段 47 |
| Phase 1 契约 P-1 | ✅ P0 | **P0 38/38 全绿**（2026-08-09 15:10 Windows） |
| Phase 2 数据 P-2 | 🟡 | **dataOk=7** / 38；目标域 80% 未达 |
| Phase 3 UI P-3 | 🟡 基建 | map 已补 `viewNamespace`/`dllHint`；需 RDP UI runner |
| Phase 4 汇总 | 🟡 | 本文件 + SUMMARY |

## 一键

```bat
C:\src\RollsMary.Drill.Cli.exe pages --tier P0 --map C:\src\page-api-map.json --out C:\src\page-results\run-c
```

## P-2 有数据（本轮）

| 页 | count |
|----|------:|
| AGENTLST | 14 |
| NEWAGENTCODELST | 1 |
| COUNTERBAL | 1 |
| COUNTERBAL_B | 1 |
| OPERATIONCOUNTERBAL | 1 |
| MARKERLST | 11 |
| MARKERLST_C | 11 |

## 菜单覆盖

| 指标 | 值 |
|------|-----|
| mFunction MENU | 101 |
| map 已映射 | 47（+ B0 非 MENU） |
| 未映射 MENU | 54（下一轮扩 map） |

## 下一步

1. 扩 page-api-map 覆盖剩余 54 MENU（至少 P-0 解析 + 主列表 method）  
2. 演示种子：CHIP/CAPITAL/BF/ROVE 等冲 P-2  
3. RDP + AutoLogin 做 P-3 抽样（AGENTLST / MARKERLST / COUNTERBAL）
