# 技能：域登录 LDAP + NLog 排障

## 1. 域自动登录（客户端）

`LoginViewModel` 构造末尾：

```text
if AllowLogin
   && !IsCloseAndReLogin
   && DomainName in { suncity-group, acs }
→ 直接 OnLoginCommand()
```

外网笔记本域名恰好匹配时 → **未输入就发起登录** → 失败刷屏。  
**建议本地调试：选非上述域名的本地账号域。**

## 2. suncity-group 服务端改工号

`CoreInfo.ProcessLogin`：

```text
if domain == suncity-group:
    LDAP 查 SAMAccountName → EmployeeId
    pUser = EmployeeId   # 再 SHA1 密码查 mUsr
```

| 依赖 | 说明 |
|------|------|
| `LDAP://10.1.100.11` | 内网 LDAP，外网必失败 |
| 域 `SUNCITY-GROUP.COM` | PrincipalContext |
| AD 账号启用 | 禁用则 USER_DISABLED_IN_AD |

源码含历史 LDAP 读写账号常量 → **P3 安全债**；文档不复述口令。外网请避免该域。

## 3. NLog 落点（真机排障第一手）

| 进程 | 配置 | 默认日志位置（相对 basedir） |
|------|------|------------------------------|
| **Core 客户端** | `RollsMary.Core/NLog.config` | `logs/yyyy-MM-dd.log`（CSV） |
| **RollsMary.Wcf** | `RollsMary.Wcf/NLog.config` | `requestLogs/currentLog.json` 等 |

AsyncWrapper `overflowAction=Discard` → **高负载可能丢日志**。  
权限：应用池账号要对日志目录可写。

### 建议看什么

```text
客户端 logs\*.log
  → ConnectTimeOut / Endpoint / Exception
Wcf requestLogs\*.json
  → 哪个 Operation、SQL/超时
```

## 4. 按钮「灰掉」不只是菜单

`ViewModelBase.Check_RoleFunction(action, functionCd)`：

```text
RoleFunctionList 中
  wFunctionCd 匹配
  && wActionType 匹配
  && wActionType != "MENU"
```

→ 有 MENU 仍可能 **无 PRINT/SEARCH/UPDATE** 动作行 → 按钮全灭。  
账房部门对 EXPORT/PRINT 还有二次授权卡标志（`wDept=="CAGE"`）。

## 相关

- `技能/密码哈希可复现.md`（域与哈希顺序）  
- `技能/RoleFunction菜单空.md`  
