# 技能：班次 eCompShift 与列表空白（E3）

> 证据：`spq.GetLoginInfo` 取业务日/班次 · 表 `eCompShift` · 跨库 `SUNERP.dbo.PitShift`

## 现象（E3）

- 已登录、菜单也有  
- 业务列表 **0 行**、日期控件怪、报表「无期间」  
- 常被误判为「没数据权限」或再去改登录

## GetLoginInfo 如何定「今天/本班」

### A. 未传调整日（默认）

```text
FROM eCompShift
WHERE wCompNo = @comp
  AND wCageCodeIn = @cage
  AND wLineGrp = @mainLineGrp     -- 线组维度
ORDER BY wDate DESC, wShift DESC
取 TOP 1 → wInputDate, wInputShift
再 JOIN mSettlePeriod 得年月/期间
```

### B. 传了 @pAdj_Date / @pAdj_Shift

用调整值 + `mSettlePeriod` 窗口。

### C. 日时间窗

```text
wDateStartTime = eCompShift.wStartDateTime
  WHERE 同公司 + wDate=@rInputDate + wShift=1 + 同 LineGrp
wDateEndTime   = Start + 24h - 1s
```

**坑：算 StartTime 时写死 `wShift = 1`**，与当前 `wInputShift` 可能不是同一班——列表按窗过滤时更容易空或偏一天。

### D. 场面截更日（跨库）

```sql
SELECT TOP 1 PitDate
FROM SUNERP.dbo.PitShift
WHERE CompNo / CageCodeIn 匹配
  AND EndDT = SUNERP.dbo.fnShiftCurrEndDT()
```

→ **仅恢复 RollsMary 库不够**：`GetLoginInfo` 在取 PlaceDate 时会打 **SUNERP**。  
SUNERP 不存在/无链接/无函数 → SP 可能异常或字段空，下游过滤更惨。

## eCompShift 键

唯一索引大致：`(wCompNo, wCageCodeIn, wDate, wShift, wLineGrp)`

| 列 | 意义 |
|----|------|
| wDate | 业务日 |
| wShift | 班次代码（字符） |
| wStart/EndDateTime | 物理时间窗 |
| wLineGrp | 线组；注释称将来按线组分班 |
| wComplete | 是否截更完成 |

## 诊断

```sql
-- 按登录公司厅柜看最近班次
SELECT TOP 20 *
FROM eCompShift
WHERE wCompNo = @c AND wCageCodeIn = @g
ORDER BY wDate DESC, wShift DESC;

SELECT COUNT(*) AS shift_cnt FROM eCompShift;
SELECT COUNT(*) AS period_cnt FROM mSettlePeriod;

-- SUNERP 是否可见（在 RollsMary 库执行）
BEGIN TRY
  SELECT TOP 3 CompNo, CageCodeIn, PitDate, EndDT
  FROM SUNERP.dbo.PitShift ORDER BY PitDate DESC;
END TRY
BEGIN CATCH
  SELECT ERROR_MESSAGE() AS sunerp_pitshift_error;
END CATCH
```

脚本：`模拟/菜单与班次诊断.sql`

## 根因表

| 观察 | 含义 | 动作 |
|------|------|------|
| eCompShift=0 | 无业务日 | 恢复含班次数据；或业务上无法出列表 |
| 有班次但 LineGrp 对不上 | TOP1 取不到 | 对齐登录 LineGrp / 补该线组班次 |
| mSettlePeriod 无覆盖日 | 年月空 | 补结算期间 |
| SUNERP 查询失败 | 跨库依赖 | 同实例建 SUNERP 或 linked server；恢复场面班次 |
| 列表仍空但 COUNT 业务表>0 | 日期窗过滤 | 查 UI 是否用 wDateStart/End 滤；对照窗内数据 |

## 与 E1/E2 边界

| | E1 | E2 | E3 |
|--|----|----|-----|
| 登录 | 可能失败 | 可能过 | **已过** |
| 菜单 | 可能空 | 可能有 | **通常有** |
| 列表 | 全空因无主数据 | 因组织/厅柜 | **因日期/班次/过滤** |

## 相关

- `模拟/ProcessLogin-SQL门禁推演.md`（登录）  
- `技能/多库连接与SUNERP依赖.md`（跨库）  
