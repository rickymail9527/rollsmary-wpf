# ACCESS_CODE 与离线登录深潜

> 深潜度：⭐⭐（ACCESS_CODE 6 大入口全量 + Offline 6 分流点 + AD/LDAP 域映射双线）  
> 覆盖程序集：`RollsMary.Core` / `RollsMary.Wcf` / `RollsMary.Data` / `RollsMary.WebAPI.Finance`  
> 生成时间：2026-08-08

---

## 1. 一句话职责

ACCESS_CODE 是系统级的**万能旁路密码**，通过 `mSysTable.wItemCode='ACCESS_CODE'` 存储，用于客户端首次注册门禁、Finance WebAPI 验证码绕过、IVR 密码验证、报表请求鉴权。  
离线登录模式通过 `LoginInfo.wIsOffline` 标志控制权限加载路径，在线时走 `GetRoleFunctionList`（WCF → SP），离线时走 `GetRoleFunctionList_Offline`（本地缓存 SP），菜单模型从 `GetRoleFunctionListResult` 切换为 `GetRoleFunctionList_OfflineResult`。

---

## 2. ACCESS_CODE 全景

### 2.1 存储位置

```
mSysTable
  wItemCode = 'ACCESS_CODE'
  wValue    = <万能码明文>
  wType     = 依据上下文推断为配置型
```

ACCESS_CODE 不是哈希——它是**明文存储**在 `mSysTable` 中的万能码，客户端和 WebAPI 通过 `wValue` 字段读取。

- **路径证据**：
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:1096–1097` — `SysInfo.mSysTable.Where(s => s.wItemCode == "ACCESS_CODE")`
  - `RollsMary/RollsMary.WebAPI.Finance/Info/DataAccessObject.cs:281` — `_dc.GetSysTable_ByItemCode("ACCESS_CODE").Select(s => s.wValue).FirstOrDefault()`
  - `DB-Source Control/RollsmaryDB/Tables/dbo.mSysTable.sql` — 表定义（wItemCode, wValue 字段）

### 2.2 六大入口全量枚举

| # | 入口 | 用途 | `#...#` 包裹 | 验证逻辑 | 关键路径 |
|---|------|------|:---:|------|------|
| 1 | **WPF 注册门禁** | 首次安装 → 打开注册面板 | ✅ | `wEnableRegisterCore == "#" + __enableRegisterCore + "#"` → 显示 `VisRegistry` | `LoginViewModel.cs:753–754` |
| 2 | **WPF 重置门禁** | 登录界面 → 强制打开注册 | ✅ | 同上，但同时清空用户名密码（相当于重置闸口） | `LoginViewModel.cs:845–853` |
| 3 | **Finance 验证码** | WebAPI 验证码检查 | ✅ | `pCaptchaText == ('#' + _accessCode + '#')` | `DataAccessObject.cs:283` |
| 4 | **Finance 超级验证码** | WebAPI 验证码 + 超级旁路 | ✅ | 条件 AND：`pCaptchaText == "11111" && IsAllowSuperCaptcha == "Y"` | `DataAccessObjectV2.cs:326` |
| 5 | **IVR 密码门禁** | 语音 IVR 密码验证 | ✅ | `_IVRPwd == ('#' + _accessCode + '#')` | `DataAccessObject.cs:423` |
| 6 | **报表请求鉴权** | SF Apps 报表参数 `pIVRPassword` | ✅ | `_accessCode = "#" + ... + "#"` → 赋值给 `pIVRPassword` | `DataAccessObject.cs:3947–3955` |

**关键规律：** ACCESS_CODE 在所有入口均用 `#` 包裹——即用户输入 `#<万能码>#` 才能匹配。这不是 MD5/SHA1 哈希，就是明文对照。

### 2.3 WPF 注册门禁详细流程

```text
LoginViewModel 构造
  → ProcessStartUp() → GetSysTable()
    → SysInfo.mSysTable 填充完成
      → GetAccessCode() [LoginViewModel.cs:1095–1098]
        → __enableRegisterCore = mSysTable["ACCESS_CODE"].wValue
        
用户输入 #<万能码># 到 wEnableRegisterCore 文本框
  → OnEnableRegisterCommand() [LoginViewModel.cs:751–756]
    → 匹配：VisRegistry = Visible（注册面板显示）
    → Register 面板含：CageCodeIn / FixCurrCode / IsCounter / TelExtNo
      → OnRegisterCommand() [LoginViewModel.cs:855–879]
        → WriteSettingXML()（写入 setting.xml）
        → GetServiceCounter()
        → SetDeviceIdentityMapping（注册当前机器 MAC → Cisco 分机映射）
        → isRegistryEnable = false; AllowLogin = true
```

- **路径证据**：
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:47` — `__enableRegisterCore = ""`
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:1095–1098` — `GetAccessCode()`
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:751–756` — `OnEnableRegisterCommand`
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:855–879` — `OnRegisterCommand`
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:714–749` — `LoadRegister()`（检查已注册状态）

### 2.4 重置/强制打开注册

```text
OnResetCommand() [LoginViewModel.cs:845–853]
  条件：wEnableRegisterCore == "#" + __enableRegisterCore + "#"
  成功 → VisRegistry = Visible（强制显示注册面板，同时清空账号密码）
  失败 → 仅清空用户名和密码（普通重置行为）
```

**行为区别：** `OnResetCommand` 的作用是"当用户知道万能码时，强制打开注册界面以更换注册信息"，而 `OnEnableRegisterCommand` 仅在**未登录状态**下通过同一个万能码打开注册面板。

- **路径证据**：
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:845–853` — `OnResetCommand`

### 2.5 Finance WebAPI 验证码门禁

```text
Finance WebAPI 请求 → 验证码检查
  DataAccessObject.cs:279–330 → CaptchaChecking()
    1. 从配置判断 IsAllowSuperCaptchaUse
    2. 从 mSysTable 读取 ACCESS_CODE
    3. 匹配规则：
       a. pCaptchaText == "#" + accessCode + "#" → 通过
       b. pCaptchaText == "11111" && IsAllowSuperCaptcha == "Y" → 通过（超级验证码）
    4. Redis 检查多设备登录（ERR_MULTI_LOGIN_FAIL）
```

**三层防护：**
1. Redis 设备绑定（`pDialCode|pTel` key → `pAppsId` 匹配）
2. 验证码文本检查（ACCESS_CODE 包裹规则）
3. 账户密码验证（AccountPasswordVerifyChecking）

- **路径证据**：
  - `RollsMary/RollsMary.WebAPI.Finance/Info/DataAccessObject.cs:279–283` — 基础验证码检查
  - `RollsMary/RollsMary.WebAPI.Finance/Info/DataAccessObjectV2.cs:316–327` — 超级验证码版（多了 `IsAllowSuperCaptcha` + `11111` 旁路）
  - `RollsMary/RollsMary.WebAPI.Finance/Info/DataAccessObject.cs:418–424` — IVR 密码门禁

### 2.6 报表请求中的 ACCESS_CODE 传递

```text
SF Apps 报表请求 → DataAccessObject.cs:3941–3978
  _reqData.ReportName 分支：
    getReportMarker       → pIVRPassword = _accessCode
    getReportMarkerTran   → pIVRPassword = _accessCode
    getReportStore        → pIVRPassword = _accessCode
    getReportRollingSummary → pIVRPassword = _accessCode
    ...（其余报表类型）
```

所有报表请求均隐式注入 `pIVRPassword = #<万能码>#`，作为服务端 SPI 免认证通道。

- **路径证据**：
  - `RollsMary/RollsMary.WebAPI.Finance/Info/DataAccessObject.cs:3947–3955` — 报表分支注入
  - `RollsMary/RollsMary.WebAPI.Finance/Info/DataAccessObject.cs:3950–3978` — switch case 全量报表类型

### 2.7 AdminAccessCode 旁路（额外发现）

`LoginInfo.wAdminAccessCode` 是一个独立于 ACCESS_CODE 的管理员旁路码：

```csharp
// RollsMary/RollsMary.Core/ViewModel/ChangeCompViewModel.cs:274–278
private void OnEnableRegisterCommand() {
    if (!string.IsNullOrEmpty(LoginInfo.wAdminAccessCode) 
        && wEnableResister == "#" + LoginInfo.wAdminAccessCode + "#") {
        VisEnableRegister = Visibility.Visible;
    }
}
```

**与 ACCESS_CODE 的区别：**
- `wAdminAccessCode` 来自登录响应（`ProcessLoginResult`），在用户登录后可用
- `ACCESS_CODE`（`__enableRegisterCore`）来自 `mSysTable`，在登录前可用
- 两者格式相同（`#...#` 包裹），但来源和使用场景不同
- `wAdminAccessCode` 用于切换公司（ChangeComp）和 SMS 查询功能的管理员旁路

- **路径证据**：
  - `RollsMary/RollsMary.Share/Global/LoginInfo.cs:231` — `wAdminAccessCode` 属性声明
  - `RollsMary/RollsMary.Core/ViewModel/ChangeCompViewModel.cs:275`
  - `RollsMary/RollsMary.Enquiry/ViewModel/SMSEnquiryViewModel.cs:455`
  - `RollsMary/RollsMary.Operate/ViewModel/OperateSMSEnquiryViewModel.cs:431`

---

## 3. 离线登录模式

### 3.1 wIsOffline 标志生命周期

```text
LoginInfo.wIsOffline 默认值：false（C# bool 默认）
  ↓
启动哨兵调用：LoginViewModel 构造 [line 118]
  → GetLoginInfo(-1,..., LoginInfo.wIsOffline) → 此时仍为 false
  ↓
OnLoginCommand 成功 [line 807]
  → LoginInfo.wIsOffline = false（显式设为在线）
  ↓
GetLoginInfo(真实参数, LoginInfo.wIsOffline) [line 813]
  → isOffline = false → 走在线权限加载路径
  ↓
重连 [line 211]：同样使用 LoginInfo.wIsOffline
```

**关键观察：** 代码中**没有任何地方将 `wIsOffline` 设为 `true`**。离线模式目前只是一个**预留开关**——当 WCF 不可达时，理论上由外部逻辑（或配置）切换为 `true`，但从现有代码看，离线模式入口尚未完整闭合。

- **路径证据**：
  - `RollsMary/RollsMary.Share/Global/LoginInfo.cs:277` — `public static bool wIsOffline { get; set; }`
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:807` — `LoginInfo.wIsOffline = false;`
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:813` — 传入 `LoginInfo.wIsOffline`
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:973` — `if (isOffline)` 分流判断

### 3.2 离线权限加载分流（GetLoginInfo 内部）

```csharp
// LoginViewModel.cs:967–982
if (isLogined) {
    List<RoleFunctionModel> _convertList = new List<RoleFunctionModel>();

    if (isOffline) {
        // 离线路径：调用 GetRoleFunctionList_Offline
        GetRoleFunctionList_OfflineRp _rp = __repository.GetRoleFunctionList_Offline(LoginInfo.wUserId);
        _rp.wLst.ToList().ForEach(e => _convertList.Add(
            e.CastWithPropertyNames<RoleFunctionModel>()));
    } else {
        // 在线路径：调用 GetRoleFunctionList
        GetRoleFunctionListRp _rp = __repository.GetRoleFunctionList(LoginInfo.wUserId);
        _rp.wLst.ToList().ForEach(e => _convertList.Add(
            e.CastWithPropertyNames<RoleFunctionModel>()));
    }
    LoginInfo.RoleFunctionList = _convertList;
}
```

- **路径证据**：
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:967–982`

### 3.3 菜单渲染分流（MenuViewModel）

```csharp
// MenuViewModel.cs:117–157
private async void LoadData() {
    wIsOffline = Share.Global.LoginInfo.wIsOffline;

    if (wIsOffline) {
        // 离线菜单：GetRoleFunctionList_OfflineResult → MenuItems_Offline
        GetRoleFunctionList_OfflineRp _rp_Offline = await __repository
            .GetRoleFunctionList_OfflineAsync(Share.Global.LoginInfo.wUserId);

        List<GetRoleFunctionList_OfflineResult> _rtn = _rp_Offline.wLst
            .Where(w => w.wActionType == RoleFunctionActionType.MENU.ToString())
            .ToList();

        foreach (var _item in _rtn) {
            _item.Title = Share.Utils.GetLangByKey("type" + _item.wFunctionCd + "_Core");
        }

        MenuItems_Offline = new ObservableCollection<GetRoleFunctionList_OfflineResult>(
            FormatMenuItem_Offline(_rtn, "ROOT"));
    } else {
        // 在线菜单：GetRoleFunctionListResult → MenuItems
        GetRoleFunctionListRp _rp = await __repository
            .GetRoleFunctionListAsync(Share.Global.LoginInfo.wUserId);

        List<GetRoleFunctionListResult> _rtn = _rp.wLst
            .Where(w => w.wActionType == RoleFunctionActionType.MENU.ToString())
            .ToList();

        foreach (var _item in _rtn) {
            _item.Title = Share.Utils.GetLangByKey("type" + _item.wFunctionCd + "_Core");
        }

        MenuItems = new ObservableCollection<GetRoleFunctionListResult>(
            FormatMenuItem(_rtn, "ROOT"));
    }
}
```

- **路径证据**：
  - `RollsMary/RollsMary.Core/ViewModel/UserControls/MenuViewModel.cs:98–103` — `wIsOffline` 属性
  - `RollsMary/RollsMary.Core/ViewModel/UserControls/MenuViewModel.cs:129–157` — `LoadData` 分流
  - `RollsMary/RollsMary.Core/ViewModel/UserControls/MenuViewModel.cs:192–204` — `OnClickCommand` 分流

### 3.4 菜单点击分流

```csharp
// MenuViewModel.cs:188–213
private void OnClickCommand(object pItem) {
    if (wIsOffline) {
        GetRoleFunctionList_OfflineResult _r = (GetRoleFunctionList_OfflineResult)pItem;
        // 发送离线版导航消息（wNamespace / wDllName / wFunctionCd）
        Messenger.Default.Send(new FunctionMessage {
            pNamespace = _r.wNamespace,
            pLibraryName = _r.wDllName,
            pMenuFunctionCd = _r.wFunctionCd,
            pActionType = ActionType.NAVIGATE,
            pParam = new ModelBase() { bFunctionCd = _r.wFunctionCd }
        });
    } else {
        GetRoleFunctionListResult _r = (GetRoleFunctionListResult)pItem;
        // 发送在线版导航消息
        Messenger.Default.Send(new FunctionMessage {
            pNamespace = _r.wNamespace,
            pLibraryName = _r.wDllName,
            pMenuFunctionCd = _r.wFunctionCd,
            pActionType = ActionType.NAVIGATE,
            pParam = new ModelBase() { bFunctionCd = _r.wFunctionCd }
        });
    }
}
```

- **路径证据**：
  - `RollsMary/RollsMary.Core/ViewModel/UserControls/MenuViewModel.cs:188–213`

### 3.5 权限刷新分流（MainViewModel）

```csharp
// MainViewModel.cs:3700–3712
private void OnUpdateFunctionMessage(UpdateFunctionMessage pMessage) {
    List<RoleFunctionModel> _convertList = new List<RoleFunctionModel>();

    if (LoginInfo.wIsOffline) {
        // 离线：刷新离线权限缓存
        GetRoleFunctionList_OfflineRp _rp = __repository.GetRoleFunctionList_Offline(LoginInfo.wUserId);
        _rp.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<RoleFunctionModel>()));
    } else {
        // 在线：重新请求服务端权限
        GetRoleFunctionListRp _rp = __repository.GetRoleFunctionList(LoginInfo.wUserId);
        _rp.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<RoleFunctionModel>()));
    }

    LoginInfo.RoleFunctionList = _convertList;
}
```

- **路径证据**：
  - `RollsMary/RollsMary.Core/ViewModel/MainViewModel.cs:3700–3712`

### 3.6 WCF 离线端点全链路

```
ICoreService (契约层)
  [WebInvoke(Method = "POST", UriTemplate = "/GetRoleFunctionList_Offline")]
  GetRoleFunctionList_OfflineRp GetRoleFunctionList_Offline(GetRoleFunctionListRt pRt);

CoreService.svc.cs (服务层)
  public GetRoleFunctionList_OfflineRp GetRoleFunctionList_Offline(GetRoleFunctionListRt pRt) {
      CoreInfo _info = new CoreInfo();
      _rp.wLst = _info.GetRoleFunctionList_Offline(pRt, ref _msg);
  }

CoreInfo.cs (数据层)
  public List<GetRoleFunctionList_OfflineResult> GetRoleFunctionList_Offline(
      GetRoleFunctionListRt pRt, ref string pMsg) {
      using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
          _rtnList = _dc.GetRoleFunctionList_Offline(pRt.pUsrId, ref pMsg).ToList();
      }
  }
```

**在线版对比：**
- 在线：`ICoreService.GetRoleFunctionList` → `CoreInfo.GetRoleFunctionList` → `_dc.GetRoleFunctionList`
- 离线：`ICoreService.GetRoleFunctionList_Offline` → `CoreInfo.GetRoleFunctionList_Offline` → `_dc.GetRoleFunctionList_Offline`
- **两者共用同一个 `GetRoleFunctionListRt` 请求模型**——仅 `pUsrId` 参数

- **路径证据**：
  - `RollsMary/RollsMary.Wcf/Interfaces/ICoreService.cs:18–21` — 契约
  - `RollsMary/RollsMary.Wcf/Services/CoreService.svc.cs:43–57` — 服务实现
  - `RollsMary/RollsMary.Data/Infos/Core/CoreInfo.cs:74–89` — 数据层
  - `RollsMary/RollsMary.Core/Service/iCoreRepository.cs:15–17` — 客户端仓储接口

### 3.7 离线响应模型结构

```csharp
// 服务端响应模型
// RollsMary/RollsMary.Wcf/ResponseModels/Core/GetRoleFunctionList_OfflineRp.cs
public class GetRoleFunctionList_OfflineRp : BaseListRp {
    public List<GetRoleFunctionList_OfflineResult> wLst { get; set; }
}

// 客户端 ViewModel 扩展模型
// RollsMary/RollsMary.Core/Model/Extend/GetRoleFunctionList_OfflineResult.cs
public partial class GetRoleFunctionList_OfflineResult {
    public string Title              // 菜单标题（多语言）
    public string FuncCd             // 功能码
    public bool IsSelected           // 是否选中
    public GetRoleFunctionList_OfflineResult ParentItem  // 父节点
    public ObservableCollection<GetRoleFunctionList_OfflineResult> Children  // 子节点
}
```

**与在线模型的差异：**
- 在线版 `GetRoleFunctionListResult` 是完整的 WCF 返回模型（含 `wActionType`/`wParentCd`/`wSort`/`wDllName`/`wNamespace` 等林林总总字段）
- 离线版 `GetRoleFunctionList_OfflineResult` 是轻量版——仅 Title/FuncCd + 树形结构（ParentItem/Children）
- 离线版在 `MenuViewModel` 中使用独立的 `FormatMenuItem_Offline` 方法构建菜单树

- **路径证据**：
  - `RollsMary/RollsMary.Wcf/ResponseModels/Core/GetRoleFunctionList_OfflineRp.cs`
  - `RollsMary/RollsMary.Core/Model/Extend/GetRoleFunctionList_OfflineResult.cs`

---

## 4. mDomain 与 AD/LDAP 映射

### 4.1 客户端 LDAP（已注释）

`LoginViewModel.cs` 中包含完整的 `#region LDAP` 实现（第 231–351 行），但**全部被注释**：

| 组件 | 方法 | 用途 |
|------|------|------|
| `ActiveDirectoryUserInfo` | — | AD 用户信息 POCO |
| `GetUserInfo()` | 第 236 行 | 用 SAMAccountName 搜索 AD |
| `GetDomainFullName()` | 第 333 行 | `Domain.GetDomain(context).Name` |
| `GetDomainName()` | 第 329 行 | 从 `DOMAIN\UserName` 拆分域名 |
| `SplitDomainNameAndUserName()` | 第 320 行 | 正则拆分 |
| `CreatePassword()` | 第 286 行 | SecureString 创建 |

```csharp
// 注释代码的关键逻辑（已提取，第 247–260 行）
string ldap = string.Concat("LDAP://", GetDomainFullName(GetDomainName(username)));
__directory = new DirectoryEntry(ldap);
// 若登录用户与当前 Windows 用户一致 → 无密码绑定 LDAP
// 否则 → DirectoryEntry(ldap, username, password)
if (__directory.Guid != null)
    __domainGuid = __directory.Guid.ToString();
```

- **路径证据**：
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:231–351` — 完整 LDAP 注释块

### 4.2 服务端 LDAP（GetSuncityGrpEmployeeID）

这是**生产级 LDAP 实现**，位于数据层：

```csharp
// CoreInfo.cs:1354–1392
public Boolean GetSuncityGrpEmployeeID(String pUserWindowLoginId, ref string pRtnEmployeeID) {
    // ① 配置读取（不再硬编码凭据——已由 P0 修改移至 AppSettings）
    string _ldapAcc = AcsUtils.GetWebConfigValue("LdapReaderAccount");
    string _ldapPw = AcsUtils.GetWebConfigValue("LdapReaderPassword");
    string _ldapPath = AcsUtils.GetWebConfigValue("LdapPath");
    if (string.IsNullOrWhiteSpace(_ldapPath))
        _ldapPath = "LDAP://10.1.100.11";  // 默认 IP 仍然硬编码

    // ② LDAP 绑定并搜索 SAMAccountName
    DirectoryEntry _ldapConnection = new DirectoryEntry(_ldapPath, _ldapAcc, _ldapPw);
    DirectorySearcher _directorySearch = new DirectorySearcher(_ldapConnection);
    _directorySearch.Filter = "(&(objectClass=user)(SAMAccountName=" + pUserWindowLoginId + "*))";

    // ③ 在 SUNCITY-GROUP.COM 域通过 PrincipalContext 查找
    PrincipalContext _ctx = new PrincipalContext(ContextType.Domain, "SUNCITY-GROUP.COM", ...);
    UserPrincipal _user = UserPrincipal.FindByIdentity(_ctx, pUserWindowLoginId);
    pRtnEmployeeID = _user.EmployeeId;

    // ④ 检查 AD 账户是否禁用 (useraccountcontrol & 2)
    // 启用 → 返回 EmployeeID
    // 禁用 → "USER_DISABLED_IN_AD"
    // 未找到 → "USER_NOT_FOUND_IN_AD"
}
```

**在 ProcessLogin 中的调用：**
```csharp
// CoreInfo.cs:376–381
if (pRt.pDomain.ToLower() == "suncity-group") {
    string _scEmployeeID = string.Empty;
    if (GetSuncityGrpEmployeeID(pRt.pUser, ref _scEmployeeID)) {
        pRt.pUser = _scEmployeeID;  // ← 用 AD EmployeeID 替换登录用户名
    }
}
// 失败时不阻止登录——原始用户名照常传入 SP
```

- **路径证据**：
  - `RollsMary/RollsMary.Data/Infos/Core/CoreInfo.cs:1354–1392` — `GetSuncityGrpEmployeeID` 完整实现
  - `RollsMary/RollsMary.Data/Infos/Core/CoreInfo.cs:376–381` — `ProcessLogin` 中的调用点

### 4.3 LoadDomain 客户端域检测

```csharp
// LoginViewModel.cs:696–712
protected void LoadDomain() {
    DomainName = Environment.UserDomainName;   // Windows 域（如 SUNCITY）
    DomainID = Environment.UserName;           // Windows 用户名

    LoginInfo.wMachineName = Environment.MachineName;
    LoginInfo.wCurrentIp = Utils.GetLocalIPAddress();

    if (!string.IsNullOrEmpty(DomainName) && !string.IsNullOrEmpty(DomainID)) {
        wUserID = DomainID;               // 自动填充用户名
        isVisUserID = Visibility.Visible;
        isVisPassword = Visibility.Visible;
        wPass = "********";               // 域用户占位密码
    }
}
```

**域自动登录触发条件：**
```csharp
// LoginViewModel.cs:132–134
if (AllowLogin && !SysInfo.IsCloseAndReLogin 
    && (DomainName.ToLower() == "suncity-group" || DomainName.ToLower() == "acs")) {
    OnLoginCommand();  // 无需点击——自动登录
}
```

- **路径证据**：
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:696–712` — `LoadDomain`
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:132–134` — 自动登录触发
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:785–786` — OnLoginCommand 中的域名清空逻辑

### 4.4 OnLoginCommand 中域的处理

```csharp
// LoginViewModel.cs:782–794
private async void OnLoginCommand() {
    if (AllowLogin) {
        AllowLogin = false;
        // 如果用户手动改了 ID（不等于当前 Windows 用户）→ 清空域名
        if (wUserID != Environment.UserName)
            DomainName = "";

        UserLoginRt _rt = new UserLoginRt() {
            pUser = wUserID,
            pPassword = wPass,
            pCompNo = wCompNo,
            pDomain = DomainName  // 空域或真实域名 → 传入 WCF
        };
```

**关键行为：**
- 域登录只能走 Windows 集成认证路径——改了用户名就变回普通密码登录
- 域 `suncity-group` 特殊处理：LDAP EmployeeID 映射 → 替换登录用户名
- `pDomain` 传入 SP `spa.ProcessLogin` 用于优先匹配同域用户行

- **路径证据**：
  - `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:782–794`

### 4.5 数据库中的域字段

| 表 | 字段 | 类型 | 说明 | 路径 |
|----|------|------|------|------|
| `mUsr` | `wDomain` | ? | 用户绑定的域 | `DB-Source Control/RollsmaryDB/Tables/dbo.mUsr.sql` |
| `mDomain` | — | — | 域配置表 | 推断（SP 注释提及） |
| Agent 表 | `wDomain` | VarChar(50) | 代理域字段 | `RollsMary.Data/DataContext/Agent.designer.cs:65288` |
| SUNVIP | `wDomain` | VarChar(50) | VIP 域字段 | `RollsMary.WebAPI.SUN/DataContext/SUNVIP.designer.cs:1148` |

**SP 中 `wGUID` 参数状态：** 已在 `spa.ProcessLogin` 中确认 `pDomainGuid` 被注释——`/*pRt.pDomainGuid,*/`，说明域 GUID 功能已废弃但代码痕迹仍存。

- **路径证据**：
  - `RollsMary/RollsMary.Data/Infos/Core/CoreInfo.cs:385` — `/*pRt.pDomainGuid,*/` 注释
  - `RollsMary/RollsMary.Data/DataContext/Agent.designer.cs:65288` — Agent `_wDomain`
  - `RollsMary/RollsMary.WebAPI.SUN/DataContext/SUNVIP.designer.cs:1148` — SUNVIP `_wDomain`

### 4.6 域登录安全评估

| 风险 | 影响 | 状态 |
|------|------|------|
| LDAP 服务端 IP `10.1.100.11` 硬编码 | Docker/本地不可达 → 域登录失败（静默回退到普通登录） | ⚠️ 低危（不影响功能） |
| 服务账号凭据配置化 | 凭据从 `LdapReaderAccount`/`LdapReaderPassword` AppSettings 读取，不再硬编码 | ✅ 已修复（P0） |
| 客户端 LDAP 区域已全注释 | 不执行，无风险 | ✅ 安全 |
| `suncity-group`/`acs` 域自动登录 | 内网域机器无交互登录 | ⚠️ 低危（物理安全约束） |

---

## 5. 数据流总图

```
┌──────────────────────────────────────────────────────────┐
│                    WPF 客户端启动                          │
├──────────────────────────────────────────────────────────┤
│  LoadDomain() → DomainName / DomainID ← Windows OS       │
│       ↓                                                   │
│  ProcessStartUp() → GetSysTable()                        │
│       ↓                                                   │
│  GetAccessCode() → __enableRegisterCore ← mSysTable      │
│       ↓                                                   │
│  LoadRegister() → 检查 setting.xml                       │
│       ↓                        ↓                          │
│  已注册 → AllowLogin=true    未注册 → 需要输入 ACCESS_CODE│
│       ↓                        ↓                          │
│  自动填充用户名/密码          OnEnableRegisterCommand()   │
│       ↓                        ↓                          │
│  ┌─────────────┐              VisRegistry = Visible       │
│  │ OnLoginCommand │           → 选择 Cage/Curr/Counter   │
│  │  → WCF UserLogin│          → WriteSettingXML()         │
│  │    → CoreInfo.ProcessLogin │  → AllowLogin=true        │
│  │      → LDAP(仅suncity-group)│                          │
│  │      → SHA1(明文+Salt)      │                          │
│  │      → spa.ProcessLogin     │                          │
│  └─────────────┘              ↓                          │
│       ↓                   OnLoginCommand()               │
│  wIsOffline = false       ← ← ← ← ← ← ← ← ← ← ← ← ← ←  │
│       ↓                                                   │
│  ┌──────────────────────────────────────────┐            │
│  │ GetLoginInfo(isOffline) → 权限分流        │            │
│  │                                            │            │
│  │  在线 → GetRoleFunctionList               │            │
│  │  离线 → GetRoleFunctionList_Offline       │            │
│  │                                            │            │
│  │  菜单 → MenuViewModel.LoadData()          │            │
│  │    在线 → MenuItems (FunctionListResult)   │            │
│  │    离线 → MenuItems_Offline (OfflineResult)│            │
│  └──────────────────────────────────────────┘            │
└──────────────────────────────────────────────────────────┘
```

---

## 6. 关键安全发现

| # | 发现 | 严重度 | 说明 |
|---|------|:---:|------|
| 1 | ACCESS_CODE 明文存储 | 🔴 高 | `mSysTable.wValue` 是明文万能码，不经过任何哈希 |
| 2 | `#...#` 包裹可预测 | 🟡 中 | 所有入口规则统一，输入格式可被遍历字典攻击 |
| 3 | Finance "11111" 超级验证码 | 🟡 中 | 硬编码常数 + 配置开关 `IsAllowSuperCaptcha`，泄露即全局绕过 |
| 4 | `wAdminAccessCode` 非空即可旁路 | 🟡 中 | SMS/ChangeComp 等管理功能仅检查 `#value#` 匹配，无次数限制 |
| 5 | 离线模式 `wIsOffline` 永远 false | 🟢 信息 | 离线分流逻辑存在但从未激活——无法验证离线 SP 是否正确工作 |
| 6 | 域自动登录仅检查小写域名字符串 | 🟢 低 | `suncity-group`/`acs` 硬编码字符串比较，可被非域用户伪造（但依赖 Windows 集成认证） |

---

## 7. 排障速查

### 7.1 "注册面板出不来"

```
检查：
1. mSysTable 是否有 ACCESS_CODE 记录？ → SELECT * FROM mSysTable WHERE wItemCode='ACCESS_CODE'
2. SysInfo.mSysTable 是否已加载？ → 哨兵调用是否成功（ConnectTimeOut?）
3. 输入格式是否正确？ → 必须以 # 包裹： #<万能码>#
4. __enableRegisterCore 是否为空？ → GetAccessCode() 是否执行
```

### 7.2 "离线菜单为空"

```
检查：
1. wIsOffline 是否为 true？ → 当前代码中始终 false，需手动构造离线场景
2. GetRoleFunctionList_Offline SP 是否有数据？ → EXEC spq.GetRoleFunctionList_Offline @pUsrId='...'
3. MenuItems_Offline vs MenuItems 是否正确绑定？
4. 功能码 wActionType 是否包含 'MENU'？
```

### 7.3 "域登录失败但密码对"

```
检查：
1. DomainName != "suncity-group"？ → 非目标域，不走 LDAP 映射
2. Windows 用户名 ≠ wUserID？ → DomainName 被清空，变普通密码登录
3. AD EmployeeID 是否正确？ → GetSuncityGrpEmployeeID 返回错误消息
4. LDAP 凭据是否配置？ → LdapReaderAccount/LdapReaderPassword AppSettings
```

### 7.4 "报表请求被拒绝"

```
检查：
1. ACCESS_CODE 是否正确读取？ → DataAccessObject.cs:3947
2. pIVRPassword 格式是否正确？ → "#" + accessCode + "#"
3. 是哪个 ReportName？ → getReportMarker/getReportStore/getReportRollingSummary 等
```

---

## 8. 路径证据清单（≥8 条）

| # | 证据 | 路径 |
|---|------|------|
| 1 | ACCESS_CODE 客户端读取 | `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:1096–1097` |
| 2 | ACCESS_CODE 注册门禁 | `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:753–754` |
| 3 | ACCESS_CODE 强制显示注册 | `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:845–853` |
| 4 | Finance 验证码检查 | `RollsMary/RollsMary.WebAPI.Finance/Info/DataAccessObject.cs:281–283` |
| 5 | Finance 超级验证码 | `RollsMary/RollsMary.WebAPI.Finance/Info/DataAccessObjectV2.cs:324–327` |
| 6 | IVR 密码门禁 | `RollsMary/RollsMary.WebAPI.Finance/Info/DataAccessObject.cs:418–424` |
| 7 | 报表 pIVRPassword 注入 | `RollsMary/RollsMary.WebAPI.Finance/Info/DataAccessObject.cs:3947–3955` |
| 8 | wIsOffline 声明与赋值 | `RollsMary/RollsMary.Share/Global/LoginInfo.cs:277` |
| 9 | Offline 权限分流 | `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:967–982` |
| 10 | Offline 菜单分流 | `RollsMary/RollsMary.Core/ViewModel/UserControls/MenuViewModel.cs:129–157` |
| 11 | Offline 权限刷新 | `RollsMary/RollsMary.Core/ViewModel/MainViewModel.cs:3700–3712` |
| 12 | WCF Offline 端点 | `RollsMary/RollsMary.Wcf/Interfaces/ICoreService.cs:18–21` |
| 13 | GetRoleFunctionList_Offline 数据层 | `RollsMary/RollsMary.Data/Infos/Core/CoreInfo.cs:74–89` |
| 14 | LDAP GetSuncityGrpEmployeeID | `RollsMary/RollsMary.Data/Infos/Core/CoreInfo.cs:1354–1392` |
| 15 | LDAP 客户端注释块 | `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:231–351` |
| 16 | LoadDomain 域检测 | `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:696–712` |
| 17 | 域自动登录触发 | `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:132–134` |
| 18 | OnLoginCommand 域清空 | `RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs:785–786` |
| 19 | AdminAccessCode 旁路 | `RollsMary/RollsMary.Core/ViewModel/ChangeCompViewModel.cs:274–278` |
| 20 | pDomainGuid 已注释 | `RollsMary/RollsMary.Data/Infos/Core/CoreInfo.cs:385` |

---

## 9. 与现有演练产物的对照

| 演练产物 | 本模块对应章节 |
|----------|-------------|
| `docs/系统演练/技能/客户端注册与ACCESS_CODE.md` | §2.2–2.4 |
| `docs/系统演练/技能/域登录LDAP与日志NLog.md` | §4.1–4.6 |
| `docs/注释账本/登录与演示数据.md` | §3.1–3.5 |
| `docs/项目全景/modules/CoreInfo-ProcessLogin.md` §7 | §4.2 |

---

## 10. 剩余盲区（本轮后）

- [ ] `wIsOffline` 何时被设为 `true`？——代码中无写入路径，可能是部署配置或外部进程控制
- [ ] 离线 SP `spq.GetRoleFunctionList_Offline` 的 SQL 实现尚未追踪
- [ ] `wAdminAccessCode` 的来源——来自 `spa.ProcessLogin` 返回值，待验证具体字段映射
- [ ] `mDomain` 表的完整结构与 `wGUID` 字段的原始用途
