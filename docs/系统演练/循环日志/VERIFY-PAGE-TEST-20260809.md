# VERIFY-PAGE-TEST 2026-08-09 — Phase 0→1（P0 契约冒烟）

## 范围

- GOAL：`GOAL-全功能页面自动化测试.md`
- 映射：`清单/page-api-map.json`（48 页，含 B0/P0/P1）
- 本轮执行：`--tier P0` → **38** 页
- 工具：`C:\src\RollsMary.Drill.Cli.exe pages`
- 环境：WCF localhost · admin/Demo@123 · Comp 10

## 结果总览

| 指标 | 值 |
|------|-----|
| 运行页数 | **38** |
| 契约 OK（无硬错误） | **28** |
| 硬失败 E2 | **10** |
| 达 P-2（count≥1） | **4**（AGENTLST=14, NEWAGENTCODELST=1, COUNTERBAL×2=1） |
| 达 P-1（msg 软 OK / 空列表） | **24** |
| 达 P-0 失败 | **10** |

**Phase 1 门禁**：已映射 P0 页 **100% 有分类结果**；硬失败均 **E2**（参数/签名漂移），无 E0 基建中断。

## P-2 已有数据

| FunctionCd | Method | count |
|------------|--------|------:|
| AGENTLST | GetAgentList | 14 |
| NEWAGENTCODELST | GetNewAgentCodeList | 1 |
| COUNTERBAL | GetCounterBal | 1 |
| COUNTERBAL_B | GetCounterBal | 1 |

## 硬失败（E2）— 映射/参数需下一轮修

| FunctionCd | 现象 |
|------------|------|
| CAPITALTRAN_*_LST（9 项） | `GetCapitalTran_Store has too many arguments` — Rt 与 SP 签名漂移 |
| MONTHENDADJUST | `GetMthEndInfo` null source — 请求体字段不足 |

## 代表空列表（P-1 / 可后续 E5）

MARKERLST / CHIPTRAN_* / ROLLCENTERLST / 多数 Settlement 列表：`msg=OK` 且 count=0（过滤或演示数据未覆盖该查询形状）。

## 复跑命令

```bat
C:\src\RollsMary.Drill.Cli.exe inventory --map C:\src\page-api-map.json
C:\src\RollsMary.Drill.Cli.exe page AGENTLST --map C:\src\page-api-map.json
C:\src\RollsMary.Drill.Cli.exe pages --tier P0 --map C:\src\page-api-map.json --out C:\src\page-results
```

## 产物

- Windows：`C:\src\page-results\*.json` + `SUMMARY.md`
- 仓库：`清单/page-api-map.json` · `清单/page-results/SUMMARY-P0-20260809.md`
- CLI 源码：`tools/RollsMary.Drill.Cli/Program.cs`

## 下一轮（Phase 1 收尾 + Phase 2）

1. CAPITALTRAN 改映射到正确 Get* 或精简 Rt 字段  
2. MARKERLST 对照 SQL eIOUTran 与 cage 过滤（曾有 11 行）  
3. `--require-data` 仅对已知有种子的页跑 P-2 门禁  
4. 扩展 map 覆盖 P1 Master/Enquiry  
