# 技能：编译栈 + IIS/WCF 运行时（环境坑）

> 只动 docs 时也能「跑明白」；真机按本清单自检。

## 0. 编译循环演习（可复跑）

```bash
# 任意机（Linux 做静态链；Windows 另加真编）
python3 docs/系统演练/工具/编译循环演习.py
# 产物：清单/编译循环演习报告.md · 循环日志/0012-编译循环.md
```

| 门禁 | 含义 |
|------|------|
| G1–G3 | sln/csproj 图完整（本仓库已 PASS） |
| G4 | `RollsMary/packages/` 已 nuget restore |
| G5 | 本机有 msbuild（Windows） |

## 1. 编译侧

| 项 | 证据 | 要求 |
|----|------|------|
| 目标框架 | `RollsMary.Core.csproj` → **v4.6**（仓内另有 4.7.x 等） | 安装 .NET Framework 4.6+ 开发包 |
| 解决方案 | `RollsMary/RollsMary.sln`（~121 工程）、`RollsMary-wcf-Jenkins.sln`（~76） | 分清 **客户端** 与 **WCF** 构建 |
| NuGet | ~94 个 `packages.config` | 先 **Restore**，再编 |
| 工程海量 | 135 csproj；**ProjectReference 断裂 0** | 最小链见演习报告 §5 |
| 平台 | 历史 VS + ToolsVersion 12 | 新 VS 可能要 retarget |

**常见误判：** 只编了 Core，Wcf 是旧的 → 契约/行为不一致。

**Linux 现实：** 无法编 net46 WPF；只能跑上述静态演习。

## 2. IIS / 宿主

| 项 | 要求 |
|----|------|
| 应用路径 | 与客户端一致：默认 `http://localhost/RollsMary.Wcf/Services/` |
| 应用程序池 | 集成模式；.NET 4.x；权限能读站点目录与连 SQL |
| 浏览器烟测 | 打开 `.../CoreService.svc` 有服务页/ wsdl 线索 |
| 绑定 | **customBinding + GZip**（`customBindingGZip`），不是 basicHttp |
| 传输 | 配置里同时有 **httpTransport / httpsTransport** 痕迹 — 协议要与 URL 一致 |

## 3. 客户端 endpoint 矩阵

`RollsMary.Core/App.config` 不仅一处：

```text
EndPointAddress        → RollsMary.Wcf
CRM_EndPointAddress    → CRM.Wcf
OP_EndPointAddress     → 常同 RollsMary.Wcf
IM_EndPointAddress     → IM.WebAPI
UPDATE_ENDPOINT_*      → 多站点覆盖
```

只改主 `EndPointAddress`：**主登录可能过，CRM/IM 模块仍挂**（P1-9）。

## 4. WCF 连库

`RollsMary.Wcf/Web.config`：

```xml
<connectionStrings configSource="DbConfigForAll.config" />
<!-- 多套 Live/UAT/QAT/LocalReadOnly 注释切换 -->
```

| 坑 | 处理 |
|----|------|
| 激活错 configSource | E0 |
| DbConfig 主机不可达 | 预加载全挂 |
| Catalog `RollsMary`/`Rollsmary` 混写 | 部分服务器大小写敏感 |

## 5. 超时

- `AcsUtils.DefaultTimeOut = 300`（秒级量级相关逻辑）  
- 预加载并发多个 WCF：任一慢/挂 → 用户只看到 **ConnectTimeOut**  
- 重连：`OnReconnectCommand` 再拉 Lookup/Company/GetLoginInfo/SysTable…

## 6. 最小验收顺序

```text
[ ] nuget restore + 编 Wcf + 编 Core
[ ] IIS 站点路径 = App.config 前缀
[ ] 浏览器 CoreService.svc OK
[ ] SSMS 与 DbConfig 同一 Data Source + Catalog
[ ] 启动客户端：AllowLogin=true（未点登录）
[ ] 本地域账号登录（慎用 suncity-group/acs 自动登录）
```

## 7. 与 Agent 技能搭配

| 现象 | 用 |
|------|-----|
| 编译错误 | 本技能 + 构建日志 |
| 启动即超时 | `WCF与启动预加载排障.md` + 本技能 §2–5 |
| 能开窗不能登 | `ProcessLogin门禁SQL.md` |
| 能登菜单空 | RoleFunction / mSysTable（问题清单 P0-8, P2-3） |
