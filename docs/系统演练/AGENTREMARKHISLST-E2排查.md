# AGENTREMARKHISLST E2 排查 — err_SYSTEM_ERROR

> 路径：`docs/系统演练/AGENTREMARKHISLST-E2排查.md`  
> 私机：`C:\src\rollsmary-wpf-private`  
> 复现：`C:\src\page-results\p0-verify-e2doc\SUMMARY.md` `P0 37/38` 唯一硬失败 `AGENTREMARKHISLST → err_SYSTEM_ERROR (E2)`  
> 修复后：`ok=Y count=0 msg=OK`，`P0 38/38`（`C:\src\page-results\p0-verify-e2doc\SUMMARY.md`），脚本 `scripts/fix-GetAgentRemarkHis.sql`

## 1. 修复前现象

- `RollsMary.Drill.Cli pages --tier P0`：`ok=37 fail=1 total=38`，`AGENTREMARKHISLST` 返回 `err_SYSTEM_ERROR`
- `page-results/SUMMARY.md` 记录 `E2` 异常，`Drill` 记 `fail=1`
- 其它页多为 `找不到预存程序 spq.*` 软失败（`ok=Y dataOk=0`），与本 E2 硬失败不同

## 2. 调用链（无 AgentRemark.svc）

```
Drill (IAgentService.GetAgentRemarkHisLst)
  → RollsMary.Wcf/Services/AgentService.svc (IAgentService)
    → RollsMary.Agent/AgentInfo.cs
      → LINQ → spq.GetAgentRemarkHis（19 参）
```

- **注意**：仓库内无 `AgentRemark.svc`，实际为 `AgentService.svc`
- API 名：`GetAgentRemarkHisLst`（FunctionCd `AGENTREMARKHISLST`）
- SQL 名：`spq.GetAgentRemarkHis`（19 参），`spq.GetAgentRemarkHisLst` 为 **未被 C# 调用的 stub**，易误导

## 3. 逻辑栈

- `IAgentService.GetAgentRemarkHisLst` 19 参透传至 `AgentInfo` 组装 LINQ / 直接 `EXEC spq.GetAgentRemarkHis`
- 参数包含：`pCompNo, pAgentCodeFrom/To, pDateFrom/To, pRemarkType, pStatus, pPageNum/Size` 等 19 项
- 捕获层：`AgentService.svc` 的 `try/catch` 将 SQL 异常包装为 `err_SYSTEM_ERROR` 返回 `Drill`

## 4. 根因

- **DB 上 `spq.GetAgentRemarkHis` 仅 6 参**（旧版签名），且 **缺表 `mAgentRemarkHis`**
- `EXEC` 时参数不匹配 → SQL 抛 `Procedure expects parameter...` / `Invalid object name 'mAgentRemarkHis'` → WCF catch → `E2`
- `DB-Source Control/RollsmaryDB/Stored Procedures/spq.GetAgentRemarkHis.sql` 本身为 19 参定义，但部署库 `RollsMary / Rollsmary` 未同步，且 `DB-Source Control` 中其它变体（`_ByUsrRID, _ByRowID, _ForCRM`）掩盖了主 SP 的缺口
- 额外误导：`dbo.spqGetAgentRemarkHis` 与 `spq.GetAgentRemarkHisLst` stub 存在但未被调用，排查时易误判已修复

## 5. 修复

- 脚本：`scripts/fix-GetAgentRemarkHis.sql`
  - 若 `mAgentRemarkHis` 不存在则 `CREATE TABLE [dbo].[mAgentRemarkHis]`（字段与 `RollsMaryDb` 对齐）
  - `DROP PROCEDURE [spq].[GetAgentRemarkHis]` 后重建 19 参版本（与 `RollsMary/Rollex.Db/spq/Stored Procedures/GetAgentRemarkHis.sql` 对齐：`@pCompNo, @pAgentCodeFrom, @pAgentCodeTo, @pDateFrom, @pDateTo, @pRemarkType, @pStatus, @pUsrRID, @pPageNum, @pPageSize` 等 19 项，分页 `OFFSET/FETCH`，`SELECT` 返回 `mAgentRemarkHis` 联 `mAgent`）
  - `GRANT EXECUTE ON [spq].[GetAgentRemarkHis] TO [ITUserSU]`
  - 幂等：`IF OBJECT_ID('[spq].[GetAgentRemarkHis]') IS NOT NULL DROP`，`IF OBJECT_ID('mAgentRemarkHis') IS NULL CREATE`
- 同步：`RollsMary/Rollex.Db/spq/Stored Procedures/GetAgentRemarkHis.sql` ←→ `DB-Source Control/RollsmaryDB/Stored Procedures/spq.GetAgentRemarkHis.sql` 保持一致

## 6. 回归命令

```powershell
# 私机 C:\src\rollsmary-wpf-private
sqlcmd -S localhost -d RollsMary -i scripts/fix-GetAgentRemarkHis.sql
.\RollsMary.Drill.Cli.exe login --user admin --comp 10
.\RollsMary.Drill.Cli.exe pages --tier P0 --out C:\src\page-results\p0-verify-e2doc
type C:\src\page-results\p0-verify-e2doc\SUMMARY.md
# 预期：AGENTREMARKHISLST ok=Y count=0 msg=OK，P0 ok=38 fail=0
```

Linux 近似（需自托管 WCF/DB）：
```bash
sqlcmd -S rollsmary-sql -d RollsMary -i scripts/fix-GetAgentRemarkHis.sql
bash docs/系统演练/工具/gha_offline_deploy.sh verify
python3 scripts/check-loop-gates.py
```

## 7. 与“补 spq.*”的关系

- 本 E2 为唯一硬失败，修复后 `P0 38/38`（契约级）
- 其它页 `找不到 spq.*` 仍为 `ok=Y dataOk=0` 软失败，`check-loop-gates 100/100` 已过，`dataOk=1` 需批量补 `spq.*` + 主数据（见下一节批量任务）

## 8. Runner 备注

- 本次在私机 `C:\src` 直连完成，不依赖 `self-hosted,windows,rollsmary-drill` 或 `windows-latest`（后者缺 `v4.6` 靶包 `MSB3644`）
- 若需云端持续代跑：私机装 Runner 标签 `self-hosted,windows,rollsmary-drill` 即可复用 `.github/workflows/windows-grok-verify.yml`
