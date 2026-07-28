# 模拟：启动预加载 + WCF 拓扑（比「有库就能登」复杂）

## 1. 登录窗一打开就会打 WCF（未点登录）

`LoginViewModel` 构造/初始化（约 107–128 行）顺序包括：

```text
GetAddressList
ProcessStartUp（后台 Task）
LoadDomain（Windows 域名/用户）
GetCurrList / GetSysAvailableCurrencyList / GetLookup
GetLoginInfo(-1, "", -1, "", ...)     ← 用哨兵参数预拉公司/厅柜上下文
GetDeviceIdentityMapping
GetCreditDaySet / GetSMSDisplayTypeList
```

失败 catch：

```text
txtErrMsg = Lang.global_msgConnectTimeOut
VisReconnect = true
AllowLogin = false
```

**含义：**  
数据库有数据、但 **WCF 没起来 / endpoint 错 / 超时** → 登录按钮都可能灰掉，提示连接超时。  
这不是 E4 密码错，是 **启动预加载失败**。

重连：`OnReconnectCommand` 再次 GetLookup / GetCompany_UserControl / GetLoginInfo(-1) / GetSysTable / GetDepartment…

## 2. 真正点登录时

```text
UserLoginRt { 明文密码, CompNo, Domain }
  → WCF UserLogin
  → 若 Domain == suncity-group：GetSuncityGrpEmployeeID 换工号
  → SHA1(密码)+Salt → spa.ProcessLogin(user, hash, CompNo, Domain)
  → 成功：GetLoginInfo(真实 Comp/Cage/LineGrp/UsrRid, isLogined=true)
       → 拉 RoleFunctionList（权限菜单）
       → GetCurrList_All / GetChipList / GetLevelSet / GetDepartment / GetRollCombo …
```

**登后还要连打一串 WCF**；任一权限/主数据 SP 空，会出现「登进去菜单怪/列表空」。

## 3. WCF 拓扑（Core 客户端）

`RollsMary.Core/App.config`：

| 键 | 默认值 | 坑 |
|----|--------|-----|
| `EndPointAddress` | `http://localhost/RollsMary.Wcf/Services/` | 要求 **IIS 虚拟目录名** 匹配 |
| `CRM_EndPointAddress` | `http://localhost/CRM.Wcf/Services/` | CRM 另一站点 |
| `IM_EndPointAddress` | `http://localhost/IM.WebAPI/...` | IM 又一个 |
| CoreService endpoint | `http://localhost/RollsMary.Wcf/Services/CoreService.svc` | 多条 customBinding 别名 |

绑定：**customBinding + GZip**（非最简单的 basicHttp）。  
IIS 应用程序池 .NET 4.x、WCF 激活、目录权限都要齐。

**Wcf 侧** `Web.config` 注册大量 service：Core、Place、Marker、Master、Settlement… 登录后业务会碰到更多 svc。

## 4. 域账号特殊逻辑

| 条件 | 行为 |
|------|------|
| `DomainName` 为 `suncity-group` 或 `acs` 且注册表就绪 | **启动自动 OnLoginCommand** |
| `pDomain == suncity-group` | 服务端可能把用户换成 **Suncity 工号** |
| `pDomain` 与 `mUsr.wDomain` | ProcessLogin 比密码时与 Domain 联动（域匹配时密码策略不同） |
| LDAP 相关代码大块注释 | 仍残留 AD 路径；`IsAllowTryDomainLogin=true` |

Solo 外网机：**域自动登录可能踩坑**；应用本地账号 + 空 Domain 更可控。

## 5. 预加载 GetLoginInfo(-1) 要什么数据

哨兵参数与注释样例 `exec ... -1,'',-1,''` 一致，用于拉默认公司列表等。  
空库时：可能超时/空列表 → **AllowLogin 被关** → 你以为是「登录坏了」，其实是 **启动就连不上或主数据空**。

## 6. 故障树（比 E0–E4 更细）

```text
启动即 ConnectTimeOut
  ├─ WCF/IIS 未部署或路径不是 /RollsMary.Wcf/
  ├─ Endpoint 指向错机器
  ├─ WCF 起了但 DBConfig 指旧内网（WCF 连库失败）
  ├─ 防火墙/代理
  └─ 预加载 SP 极慢超时

能出登录框但点登录失败
  ├─ ProcessLogin wSuccess!='Y'（密码/ACTIVE/FailCnt/LineGrp）
  ├─ Domain/suncity 工号映射
  └─ 异常被吃成 msgErrLoginFailed

登录成功进主界面但空白/无菜单
  ├─ RoleFunctionList 空（权限表）
  ├─ GetLoginInfo 班次/公司空
  └─ SysParam 关门
```

## 7. 验证 WCF 的最小动作（你开工时）

```text
1. 浏览器打开：
   http://localhost/RollsMary.Wcf/Services/CoreService.svc
   （或你改过的主机）
2. 应看到服务帮助页/ wsdl，而不是 404
3. 再开 Core 客户端
```
