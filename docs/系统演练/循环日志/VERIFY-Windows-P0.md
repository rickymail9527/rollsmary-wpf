# VERIFY Windows P0 — 连通

- 日期：2026-08-08
- Windows：`45.140.90.5` (WIN-7KSRM7T8QUM, Windows Server 2022)
- 访问：SSH 22 可用；WinRM 5985 不可用 → **用 SSH**
- 账户：`test`（Administrators / High IL）
- Linux SQL 宿主机：`82.197.68.57:1433`（Docker `rollsmary-sql`）
- Windows → Linux:1433：`Test-NetConnection` **TcpTestSucceeded=True**

## 本机工具探测

| 工具 | 状态 |
|------|------|
| Git | 有 |
| Chocolatey | 有 |
| dotnet CLI | 有 |
| MSBuild / VS | 初探无完整 MSBuild；`vs_installer` 在；已排队 choco 安装 Build Tools |
| IIS W3SVC | Running |
| .NET Framework 4 Full Release | 0x81041（4.8 系） |

## 门禁

- [x] SSH 可执行远程命令
- [x] Windows 可达 Linux SQL 1433
- [ ] VS Build Tools / MSBuild 安装完成（进行中）
