# VERIFY Drill CLI + 客户端自动登录

- **日期**: 2026-08-09

## A. CLI（无 GUI）

路径：`C:\src\RollsMary.Drill.Cli.exe`  
源码：`tools/RollsMary.Drill.Cli/`

```bat
C:\src\RollsMary.Drill.Cli.exe login
C:\src\RollsMary.Drill.Cli.exe companies
C:\src\RollsMary.Drill.Cli.exe agents --comp 10
C:\src\RollsMary.Drill.Cli.exe status
```

验收结果：

| 命令 | 结果 |
|------|------|
| login | wSuccess=Y rid=1000000001 |
| companies | 46 |
| agents | 14 |
| status | **STATUS OK** |

桌面：`RollsMary-CLI.bat`

## B. GUI 自动登录（去掉手输）

改动：

- `RollsMary.Core/ViewModel/LoginViewModel.cs` → `TryDrillAutoLogin()`
- `App.config` / `RollsMary.Core.exe.config` keys：

```xml
<add key="DrillAutoLogin" value="true" />
<add key="DrillUser" value="admin" />
<add key="DrillPassword" value="Demo@123" />
<add key="DrillCompNo" value="10" />
<add key="DrillCageCodeIn" value="1000000001" />
```

关闭自动登录：把 `DrillAutoLogin` 设为 `false`。

启动：

- 桌面 `RollsMary-AutoLogin.bat`
- 或 `...\bin\Release\RollsMary.Core.exe`

## 说明

- CLI 不依赖交互桌面，可在 SSH 会话验收 L4/L5。
- GUI 自动登录需 RDP 可见窗口；无桌面时进程仍可能 hwnd=0。
