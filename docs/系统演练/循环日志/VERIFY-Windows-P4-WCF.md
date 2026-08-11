# VERIFY Windows P4 — 编译与 IIS 发布

- **日期**: 2026-08-08
- **Windows**: `45.140.90.5`（SSH / `test`）
- **源码**: `C:\src\rollsmary-wpf`

## 编译结果（Release）

| 项目 | 结果 | 产物 |
|------|------|------|
| Acs.Gz.ServiceModel | OK | dll |
| RollsMary.Share | OK | dll ~40MB |
| RollsMary.Data | OK | dll ~25MB |
| RollsMary.Base | OK | dll ~4.7MB |
| RollsMary.Wcf | OK | `bin\RollsMary.Wcf.dll` |
| Tools.MouseKeyHook | OK | dll |
| Tools.XDMessaging | OK（TFM 临时改 v4.6） | dll |
| RollsMary.Core | OK | `bin\Release\RollsMary.Core.exe` |

## 解阻塞项

1. 本地种子 `packages\agsXMPP.1.1.1.0`（自 `Libs\agsXMPP.dll`）
2. .NET Framework 4.6.2/4.8 targeting pack；空 v4.6 引用目录 junction → v4.6.2
3. 大小写分叉树（`rollsmary` vs `RollsMary`）补全缺失 Compile 文件
4. XDMessaging `v2.0` → `v4.6` 以便 Build Tools 编译

## IIS

- 应用：`/RollsMary.Wcf` → `C:\inetpub\wwwroot\RollsMary.Wcf`
- AppPool：`RollsMary.Wcf`，.NET v4.0 Integrated
- `CoreService.svc` / `BaseService.svc` / `HealthCheck.aspx` → **HTTP 200**
- DbConfig：drill 指向 Linux `82.197.68.57,1433`（sa；仅本机 IIS 目录，不进 git）

## 门禁

- [x] MSBuild 最小集 Wcf+Core 成功
- [x] IIS svc URL 非 404
- [x] Windows 可连 Linux SQL
- [ ] L4 客户端登录进主窗（进程已起，GUI 验收待确认）
