# VERIFY-PAGE-TEST 2026-08-09b — Phase 1 收尾 + P0 全绿

## 本轮改动

1. **CLI**：业务过滤不再默认 `pStatus=A`（曾把 IOU 等列表滤空）  
2. **CAPITALTRAN_***：映射从漂移 SP `GetCapitalTran_Store` → **`Marker.GetCapitalTran`**（按类型 C/F/H/M/…）  
3. **MARKERLST**：`pTranType=IO` + cage `1000000001` → **count=11 P-2**  
4. **MONTHENDADJUST**：改为 `GetSettleTran` 只读探针  
5. **P1**：补 USRLST/ROLELST/SYSTABLELST/DEPARTMENTLST  

## 结果

### P0（`--tier P0`，38 页）

| 指标 | 值 |
|------|-----|
| 契约通过 | **38 / 38（100%）** |
| 硬失败 | **0** |
| P-2 有数据 | **≥7**（见下） |

**P-2 样例**

| FunctionCd | count |
|------------|------:|
| AGENTLST | **14** |
| MARKERLST / MARKERLST_C | **11** |
| NEWAGENTCODELST | 1 |
| COUNTERBAL / COUNTERBAL_B | 1 |
| （及其它 count≥1） | … |

### P1（12 页）

| 指标 | 值 |
|------|-----|
| 通过 | **10–11** |
| 失败 | **ROLLINGENQUIRY** E2（`GetRollEnq` SP 参数漂移） |
| P-2 | COMPANYLST=**3** |

## 复跑

```bat
C:\src\RollsMary.Drill.Cli.exe pages --tier P0 --map C:\src\page-api-map.json --out C:\src\page-results
C:\src\RollsMary.Drill.Cli.exe pages --tier P1 --map C:\src\page-api-map.json --out C:\src\page-results
```

## 对照 GOAL 门槛

| 门槛 | 状态 |
|------|------|
| P0 映射页契约 ≥90% P-1 | ✅ **100%** |
| 失败全部分类 | ✅（剩 P1 E2 已标） |
| P0 域 ≥80% P-2 有数据 | 🟡 约 **18%**（7/38）— Phase 2 种子/过滤 |
| 无 E0 | ✅ |

## 下一轮（Phase 2）

- 为空列表页补演示种子或放宽过滤（CHIPTRAN / ROLLCENTER / Settlement 佣金等）  
- 修 `GetRollEnq` 映射或对齐 SP 签名  
- 可选：UI P-3  
