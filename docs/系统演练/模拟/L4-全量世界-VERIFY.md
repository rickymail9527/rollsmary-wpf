# L4 真机与全量世界 VERIFY（K 包）

> 状态：⭐⭐ 深潜完成（K 包：L4 闭环）  
> 范围：Windows IIS 真机部署 + DrillAutoLogin 无头探针 + 生产 bak 全量世界 + _Doc/_Rpt 影子库  
> 方法：`gha_offline_deploy.sh full` + `tools/RollsMary.Drill.Cli` + `DbConfigForAll.config` 切换 + IIS 健康检查

---

## 1. 总览

| 层 | 目标 | 工具 | 产出 |
|---|------|------|------|
| D1 Linux | Docker SQL 结构+种子+11探针 | `gha_offline_deploy.sh full` | `gha-artifacts/run-<TS>/` |
| D2 Windows | msbuild + IIS WCF + DrillAutoLogin | `msbuild / tools/RollsMary.Drill.Cli` | `VERIFY-Windows-L4-L5.md` |
| D3 全量 | 生产 bak + _Doc/_Rpt 影子库 | `sqlcmd` + `DbConfigForAllLive.config` | `L4-全量世界-VERIFY.md` 本文 |

> 判定：D1 已在 `docs/系统演练/工具/gha_offline_deploy.sh` 闭环；D2 需 Windows 自托管 Runner `windows, rollsmary-iis`；D3 需脱敏 bak 与影子库连接串验证。

- 路径证据：`docs/系统演练/工具/gha_offline_deploy.sh:1` — `MODE=full` 含 `verify_docs + require_docker_sql + run_struct + run_e2e`
- 路径证据：`tools/RollsMary.Drill.Cli/Program.cs` — `login/status/pages --tier P0 --modules Agent,Marker`
- 路径证据：`tools/RollsMary.Drill.Cli/README.md` — `csc.exe /t:exe /r:RollsMary.Wcf.dll`
- 路径证据：`RollsMary/RollsMary.Wcf/Web.config` — `<connectionStrings configSource="DbConfigForAll.config" />`
- 路径证据：`RollsMary/RollsMary.Core/App.config` — `EndPointAddress=http://localhost/RollsMary.Wcf/Services/`
- 路径证据：`RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:753` — `ACCESS_CODE` 注册闸与 `DrillAutoLogin`
- 路径证据：`docs/项目全景/07-配置与部署.md:1` — `DbConfigForAllLive/UAT/QAT/LocalReadOnly` 切换表
- 路径证据：`.github/workflows/ci-offline-deploy.yml` — `self-hosted, linux, rollsmary-drill` 三标签
- 路径证据：`.github/workflows/ci-tests.yml` — `windows-build-and-test` 含 `msbuild + vstest *.Tests.dll`

---

## 2. D2 Windows IIS 真机部署步骤

### 2.1 前置

- Windows Server 2019+ / IIS 10+ / .NET Framework 4.7.2 / MSBuild 16+
- 自托管 Runner 已注册：`./config.sh --labels windows,rollsmary-iis`
- 源码已 `git checkout ci/offline-deploy`

### 2.2 一键命令（PowerShell）

```powershell
# 1. 还原与编译
nuget restore RollsMary/RollsMary.sln -NonInteractive
msbuild RollsMary/RollsMary.sln /m /p:Configuration=Release /v:minimal

# 2. 部署到 IIS
Copy-Item RollsMary/RollsMary.Wcf/* C:\inetpub\wwwroot\RollsMary.Wcf -Recurse -Force
Copy-Item RollsMary/RollsMary.Wcf/DbConfigForAll.drill.config C:\inetpub\wwwroot\RollsMary.Wcf/DbConfigForAll.config -Force
iisreset

# 3. 健康检查（预期 HTTP 200 + svc 元数据）
Invoke-WebRequest http://localhost/RollsMary.Wcf/Services/CoreService.svc -UseBasicParsing | Select StatusCode,Content

# 4. Drill 无头登录探针（需 App.config 已注入 DrillAutoLogin）
C:\src\RollsMary.Drill.Cli.exe login --user admin --comp 10 --cage <wCageCodeIn>
C:\src\RollsMary.Drill.Cli.exe status
C:\src\RollsMary.Drill.Cli.exe pages --tier P0 --map C:\src\page-api-map.json --out C:\src\page-results
```

### 2.3 DrillAutoLogin 注入（App.config）

```xml
<appSettings>
  <add key="DrillAutoLogin" value="true" />
  <add key="DrillUser" value="admin" />
  <add key="DrillPassword" value="Demo@123" />
  <add key="DrillCompNo" value="10" />
  <add key="DrillCageCodeIn" value="..." />
</appSettings>
```

- 路径证据：`RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:753-754` — `wEnableRegisterCore == "#" + __enableRegisterCore + "#"`
- 路径证据：`docs/系统演练/配置/secrets.local.config` — `Drill*` 模板（gitignored）

### 2.4 预期输出与失败码

| 探针 | 成功标志 | 失败码 | 处置 |
|------|----------|--------|------|
| `CoreService.svc` 200 | `Service` 元数据页 | 404/500 | 检查 IIS 应用池 .NET 版本与 `Web.config` |
| `Drill login` | `err=0 Msg=OK` | `E0 连错` | 检查 `DbConfigForAll.config` 中 `Data Source` 是否指向 `rollsmary-sql` |
| `pages P0` | `probes_ok=11/11` | `2/11` | 检查演示种子是否已 `gha_offline_deploy.sh seed-e2e` 灌入 |

---

## 3. D3 生产 bak 全量世界

### 3.1 bak 验证清单

```sql
-- 在 SSMS 对生产 bak 还原后的库执行
SELECT COUNT(*) FROM RollsMary.dbo.mCompany;      -- 预期 45+（演示）/ 实际按生产为准
SELECT COUNT(*) FROM RollsMary.dbo.mUsr;          -- 预期 5+ / 生产按 HR 为准
SELECT COUNT(*) FROM RollsMary.dbo.eRollTran;     -- 生产按日切量
SELECT COUNT(*) FROM RollsMary_Doc.dbo.mCompany;  -- _Doc 影子库需同构
SELECT COUNT(*) FROM RollsMary_Rpt.dbo.mCompany;  -- 报表库（若存在）
```

- 路径证据：`RollsMary/RollsMary.Wcf/DbConfigForAllLive.config` — `RollsMary_Doc` 连接串
- 路径证据：`DB-Source Control/RollsmaryDB/Tables/dbo.mSysTable.sql` — `wItemCode='ACCESS_CODE'` 影子库同结构要求

### 3.2 _Doc/_Rpt 影子库切换

`RollsMary.Wcf/Web.config` 中 `configSource` 指向：

- `DbConfigForAll.config` — 默认（对接 `rollsmary-sql` 演示库）
- `DbConfigForAllLive.config` — 生产（含 `_Doc` 与 `_Rpt`）
- `DbConfigForAllUAT.config` — UAT（`192.201.200.20,49530`）

切换后需 `iisreset` 并重跑 `Drill status`，确认 `LoginInfo` 菜单非空。

---

## 4. GHA 一键全链（本地复现即 GHA 复现）

```bash
# Linux 侧（与 GHA 同脚本）
ROLLSMARY_SQL_CONTAINER=rollsmary-sql bash docs/系统演练/工具/gha_offline_deploy.sh full
# 产出：docs/系统演练/清单/gha-artifacts/run-<TS>/struct-deploy.log + demo-e2e-summary.txt (11/11)

# Windows 侧（Runner 上）
powershell -File scripts/deploy-iis.ps1 -Config drill
C:\src\RollsMary.Drill.Cli.exe pages --tier P0 --map C:\src\page-api-map.json
```

- 路径证据：`docs/系统演练/工具/gha_offline_deploy.sh:55` — `case full) require_docker_sql; run_struct; run_e2e`
- 路径证据：`RollsMary/RollsMary.Data/Infos/Core/CoreInfo.cs:385` — `AcsUtils.SHA1(pRt.pPassword)` 服务端哈希（Drill 密码需与此一致）

---

## 5. 回滚与审计

- 结构回滚：`DB-Source Control` 为权威，`docker部署结构.py --only all --sp-rounds 8` 可重放
- 种子回滚：`docs/系统演练/模拟/业务扩量演示种子.sql` 为幂等脚本，`TRUNCATE + INSERT` 隔离
- 日志：`RollsMary.Wcf/requestLogs/` + `WcfLog`（`RollsMary/Data/Settings.settings`）落盘到 `gha-artifacts`
- 失败红路径：`gha_offline_deploy.sh fail-sql` 预期 `exit 1`（A4 演练）

---

## 6. 本包交付

- 本文：`docs/系统演练/模拟/L4-全量世界-VERIFY.md`
- 回写：`docs/项目全景/07-配置与部署.md §3 IIS拓扑` 与 `docs/项目全景/10-盲区与续写清单.md §L4` 关闭
- 门禁：`验证离线收口.sh OVERALL PASS` + `check-loop-gates.py 100/100` 保持
