# CoreInfo.ProcessLogin — C# 端完整深潜

> **目标：** 追踪 ProcessLogin 从客户端到 SQL 的 C# 全链路实现，确认 SHA1/Salt/域处理的精确代码。  
> **产出：** 所有结论均附带源码路径与行号证据。

---

## 1. 完整调用链（6 层穿透）

```
WPF UI (LoginViewModel.OnLoginCommand)
  │ 明文密码 → UserLoginRt
  ▼
RollsMary.Core/Service/CoreRepository.cs:325
  │ ProcessLogin(UserLoginRt) → _client.UserLoginAsync(pRt)  [WCF]
  ▼
RollsMary.Wcf/Services/CoreService.svc.cs:158
  │ UserLogin(UserLoginRt rt) → CoreInfo.ProcessLogin(rt, ref _msg)
  ▼
RollsMary.Data/Infos/Core/CoreInfo.cs:372
  │ ① 域处理 (suncity-group → LDAP EmployeeID)
  │ ② 密码哈希 (AcsUtils.SHA1(明文))
  │ ③ SP 调用 (_dc.ProcessLogin(user, hash, compNo, domain))
  ▼
RollsMary.Data/DataContext/Core.designer.cs:170
  │ LINQ → [spa].[ProcessLogin] @pUser, @pPassword, @pCompNo, @pDomain
  ▼
DB-Source Control/RollsmaryDB/Stored Procedures/spa.ProcessLogin.sql
  │ 门禁 1–4 → wSuccess=Y/N → 返回 ProcessLoginResult
```

---

## 2. 请求模型：UserLoginRt

**路径：** `RollsMary/RollsMary.Data/RequestModels/Core/UserLoginRt.cs`

```csharp
[DataContract]
public class UserLoginRt : BaseRt {
    [DataMember] public string pUser { get; set; }        // 登录账号
    [DataMember] public string pPassword { get; set; }    // ⚠️ 明文密码（客户端不哈希）
    [DataMember] public int pCompNo { get; set; }         // 公司编号
    [DataMember] public string pDomain { get; set; }      // 域（如 "suncity-group"）
    [DataMember] public string pDomainGuid { get; set; }  // 域 GUID（已注释未用）
    // wSalt / wIsAutologin 字段均已被注释掉
}
```

**关键结论：** 客户端发送 **明文密码** 到 WCF，哈希完全在服务端做。

---

## 3. 服务入口：CoreService.UserLogin

**路径：** `RollsMary/RollsMary.Wcf/Services/CoreService.svc.cs:158–197`

```csharp
public LoginRp UserLogin(UserLoginRt rt) {
    LoginRp _rp = new LoginRp();
    try {
        // 参数校验
        if (string.IsNullOrEmpty(rt.pUser) || 
            (string.IsNullOrEmpty(rt.pPassword) && string.IsNullOrEmpty(rt.pDomain)))
            throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());

        CoreInfo _info = new CoreInfo();
        string _msg = String.Empty;

        // 核心调用
        ProcessLoginResult _r = _info.ProcessLogin(rt, ref _msg);
        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);

        if (_msg.Equals(ResultMsg.OK.ToString())) {
            _rp.ProcessLogin = _r;
        }
        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        return _rp;
    } catch (RequestException _re) {
        _rp.msg = _re.Message;
    } catch (Exception _ex) {
        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
    }
    return _rp;
}
```

**WCF 契约：** `RollsMary/RollsMary.Wcf/Interfaces/ICoreService.cs:31–32`
```csharp
[WebInvoke(Method = "POST", UriTemplate = "/UserLogin")]
LoginRp UserLogin(UserLoginRt rt);
```

---

## 4. 核心方法：CoreInfo.ProcessLogin（逐行）

**路径：** `RollsMary/RollsMary.Data/Infos/Core/CoreInfo.cs:372–396`

```csharp
public ProcessLoginResult ProcessLogin(UserLoginRt pRt, ref string pMsg) {
    List<ProcessLoginResult> _rtnList = null;
    int? _rtn = -1;

    // ═══════ 步骤 ①：域处理 ═══════
    if (pRt.pDomain.ToLower() == "suncity-group") {
        string _scEmployeeID = string.Empty;
        if (GetSuncityGrpEmployeeID(pRt.pUser, ref _scEmployeeID)) {
            pRt.pUser = _scEmployeeID;  // 将 window login ID 替换为 EmployeeID
        }
    }

    try {
        using (CoreDataContext _dc = new CoreDataContext(connectionString)) {
            // ═══════ 步骤 ② + ③：哈希 + SP 调用 ═══════
            _rtnList = _dc.ProcessLogin(
                pRt.pUser,
                AcsUtils.SHA1(pRt.pPassword),   // ← 哈希在此！
                pRt.pCompNo,
                pRt.pDomain,
                /*pRt.pDomainGuid,*/            // ← 域 GUID 已注释，不传
                ref _rtn,
                ref pMsg
            ).ToList();
        }
        if (_rtn == 0) {
            pMsg = "OK";
        }
        return _rtnList.FirstOrDefault();
    } catch (System.Exception _ex) {
        pMsg = _ex.Message;
        AcsUtils.WriteEvtLog("", _ex);
        throw new Exception(_ex.Message);
    }
}
```

**CoreInfo 连接串：** `RollsMary/RollsMary.Data/Infos/Core/CoreInfo.cs:18–22`
```csharp
public class CoreInfo {
    private string connectionString = Properties.Settings.Default.RollsMaryConnectionString;
    private string __connectionStringCRM = Properties.Settings.Default.CRMConnectionString;
    private string SUNERPConnectionString = Properties.Settings.Default.SUNERPConnectionString;
}
```

---

## 5. 密码哈希：AcsUtils.SHA1 → Hash.Encrypt

### 5.1 AcsUtils.SHA1（Data 项目 — 登录路径使用这个）

**路径：** `RollsMary/RollsMary.Data/Helpers/AcsUtils.cs:733–738`

```csharp
public static string SHA1(string code) {
    string _salt = Lang.wSalt;                    // ← 只用 Lang.wSalt
    Hash _hash = new Hash(Hash.ServiceProviderEnum.SHA1);
    _hash.Salt = _salt;
    return _hash.Encrypt(code);
}
```

### 5.2 Hash.Encrypt 核心加密

**路径：** `RollsMary/RollsMary.Share/Helper/Cryptography.cs:376–381`

```csharp
public virtual string Encrypt(string plainText) {
    byte[] cryptoByte = mCryptoService.ComputeHash(
        UTF8Encoding.UTF8.GetBytes(plainText + mSalt)   // 明文 + Salt 拼接后才哈希
    );
    return Convert.ToBase64String(cryptoByte, 0, cryptoByte.Length);
}
```

Hash 构造时选用 `SHA1Managed`（.NET 内置 SHA1 实现）。

### 5.3 可复现公式

```
wPass = Base64( SHA1( UTF8( 明文密码 + "RollexSamLin" ) ) )
```

示例（演示用户 admin / 密码 Admin123）：
```
输入：UTF8("Admin123RollexSamLin")
SHA1：20 字节
Base64：28 字符
结果示例：jr1IR3PSSWebnxjrgDbzd20wO3Q=
```

### 5.4 多版本 AcsUtils 对比

项目中存在 **多个** `AcsUtils` 实现，Salt 来源不同：

| 类位置 | Salt 来源 | 登录路径使用? |
|--------|-----------|:---:|
| `RollsMary.Data.Helpers.AcsUtils` (line 734) | `Lang.wSalt` | ✅ **是** |
| `RollsMary.Models.Helper.AcsUtils` (line 46) | `DbLang.wSalt`（可覆盖） | ❌ |
| 各 WebAPI 的 Service/AcsUtils.cs | 各自独立 | ❌ |

**证据：**
- 登录路径 `CoreInfo.ProcessLogin` 调 `AcsUtils.SHA1(pRt.pPassword)` — 无 `using` 歧义
- `CoreInfo.cs` 文件顶部 `using RollsMary.Share.Resources;` — 确认是 `RollsMary.Data.Helpers` 版本
- 第 385 行 `AcsUtils.SHA1(pRt.pPassword)` → 此 AcsUtils 是 `RollsMary.Data` 命名空间下的

---

## 6. Salt 常量溯源

### 6.1 Lang.wSalt（资源文件 — 运行时值）

**路径：** `RollsMary/RollsMary.Share/Resources/Lang.resx:19885–19887`
```xml
<data name="wSalt" xml:space="preserve">
    <value>RollexSamLin</value>
</data>
```

### 6.2 DbLang.wSalt（另一资源文件）

**路径：** `RollsMary/RollsMary.Share/Resources/DbLang.resx:1626`
```xml
<data name="wSalt" xml:space="preserve">
    <value>RollexSamLin</value>
</data>
```
与 Lang.wSalt 值一致。

### 6.3 ConstantString 硬编码

**路径：** `RollsMary/RollsMary.Share/Global/Constants/ConstantString.cs:226–227`
```csharp
public const string wSalt = "RollexSamLin";           // 12 字节
public const string wSaltStaffCard = "RollexCardCode"; // 14 字节
```

### 6.4 其他 Salt（全部与登录无关）

| Salt 名称 | 值 | 用途 |
|-----------|----|------|
| `wSalt` | `RollexSamLin` | **登录验密** |
| `wSaltStaffCard` | `RollexCardCode` | 员工卡/StaffCard |
| `wSaltAgentWebPassword` | `RollexWebPassword` | Agent Web 密码 |
| `wSaltAppPassword` | （Lang.resx 行 34807） | App 密码 |
| `wSalt2` | （DbLang.resx 行 2181） | 转码 Rolling 相关 |

**证据：** `Lang.resx` 行 19885–19893 + `DbLang.resx` 行 1626 + `DbLang.Designer.cs:4638` 含 `wSalt2` 属性

---

## 7. 域处理：GetSuncityGrpEmployeeID（LDAP）

**路径：** `RollsMary/RollsMary.Data/Infos/Core/CoreInfo.cs:1354–1392`

```csharp
public Boolean GetSuncityGrpEmployeeID(String pUserWindowLoginId, ref string pRtnEmployeeID) {
    string _ldapAcc = "ldapreadersvc3";
    string _ldapPw = "P@ssw0rdSCG!d@p";   // ⚠️ LDAP 只读服务账号（暴露于反编译）
    string _errorMessage = string.Empty;
    try {
        // ① 连接 LDAP
        DirectoryEntry _ldapConnection = new DirectoryEntry(
            "LDAP://10.1.100.11", _ldapAcc, _ldapPw);

        // ② 搜索用户
        DirectorySearcher _directorySearch = new DirectorySearcher(_ldapConnection);
        _directorySearch.Filter =
            "(&(objectClass=user)(SAMAccountName=" + pUserWindowLoginId + "*))";
        SearchResult _results = _directorySearch.FindOne();

        if (_results != null) {
            // ③ 域认证 + 获取 EmployeeID
            PrincipalContext _ctx = new PrincipalContext(
                ContextType.Domain, "SUNCITY-GROUP.COM", _ldapAcc, _ldapPw);
            UserPrincipal _user = UserPrincipal.FindByIdentity(_ctx, pUserWindowLoginId);
            pRtnEmployeeID = _user.EmployeeId;

            // ④ 检查账户是否启用
            DirectoryEntry _result = (DirectoryEntry)_user.GetUnderlyingObject();
            int _uac = (int)_result.Properties["useraccountcontrol"].Value;
            bool _isAccountEnabled = !Convert.ToBoolean(_uac & 2);

            if (_isAccountEnabled == true) {
                pRtnEmployeeID = _user.EmployeeId;
            } else {
                _errorMessage = "USER_DISABLED_IN_AD";
            }
        } else {
            _errorMessage = "USER_NOT_FOUND_IN_AD";
        }
    } catch (DirectoryServicesCOMException ex) {
        _errorMessage = ex.Message.ToString();
    }

    return string.IsNullOrEmpty(_errorMessage);  // true = 成功替换
}
```

### 域处理流程图

```
pDomain == "suncity-group"?
  ├─ 否 → 跳过，用户名原样传入 SP
  └─ 是 → GetSuncityGrpEmployeeID(user)
           ├─ LDAP 连接 10.1.100.11
           ├─ 搜索 SAMAccountName = user*
           ├─ FindOne() 有结果？
           │   ├─ 否 → _errorMessage = "USER_NOT_FOUND_IN_AD" → return false
           │   └─ 是 → 在 SUNCITY-GROUP.COM 域查找
           │          ├─ AD 账户已禁用？
           │          │   ├─ 是 → "USER_DISABLED_IN_AD" → return false
           │          │   └─ 否 → 替换 pUser = EmployeeID → return true
           └─ LDAP 异常 → return false
```

**关键结论：** 域处理失败时**不会阻止登录**，只是不替换用户名——原始用户名照常传入 SP。`GetSuncityGrpEmployeeID` 返回 `false` 时，SP 仍以原始 `pUser` 执行。

### 风险提示

| 风险 | 说明 |
|------|------|
| LDAP 10.1.100.11 | 硬编码内网 IP，脱离 suncity 网络必不通 |
| 服务账号 | `ldapreadersvc3` / `P@ssw0rdSCG!d@p` 暴露于源码 |
| 防火墙/NAT | Docker/本地开发 → LDAP 不可达，`suncity-group` 域登录失败但不影响 `wDomain = ''` 的普通登录 |
| AD 依赖 | 依赖 `System.DirectoryServices` 和 `System.DirectoryServices.AccountManagement` 命名空间 |

**证据：**
- `CoreInfo.cs:1354` — 方法签名与实现
- `CoreInfo.cs:4–5` — `using System.DirectoryServices;` / `using System.DirectoryServices.AccountManagement;`

---

## 8. LINQ → SQL 映射

**路径：** `RollsMary/RollsMary.Data/DataContext/Core.designer.cs:169–176`

```csharp
[Function(Name="spa.ProcessLogin")]
public ISingleResult<ProcessLoginResult> ProcessLogin(
    [Parameter(DbType="VarChar(15)")] string pUser,
    [Parameter(DbType="VarChar(64)")] string pPassword,     // ← 已是哈希串
    [Parameter(DbType="Int")] System.Nullable<int> pCompNo,
    [Parameter(DbType="VarChar(50)")] string pDomain,
    [Parameter(DbType="Int")] ref System.Nullable<int> pErrCode,
    [Parameter(DbType="NVarChar(200)")] ref string pMsg
)
```

**注意：** `pPassword` DbType 为 `VarChar(64)` — 与 Base64 编码的 SHA1 输出 （28 字符） 兼容。`pDomainGuid` 参数已被注释掉，不传递。

---

## 9. 返回模型：ProcessLoginResult

**路径：** `RollsMary/RollsMary.Data/DataContext/Core.designer.cs:2429–2530+`

| 字段 | 类型 | 含义 |
|------|------|------|
| `wUsrRid` | `long?` | 用户 RowID |
| `wRoleCd` | `string` | 角色代码 |
| `wDisplayName` | `string` | 显示名 (wCName) |
| `wTitle` | `string` | 职位 |
| `wCompNo` | `int?` | 公司编号 |
| `wLineGrp` | `string` | 线路组 |
| `wCageCodeIn` | `string` | 厅柜代码 |
| `wCurrCode` | `string` | 币种代码 |
| `wDept` | `string` | 部门 |
| `wSysLang` | `string` | 系统语言 |
| `wStaffSMS` | `string` | 员工短信号 |
| `wSuccess` | `char?` | **Y = 成功，N = 失败** |

### WCF 响应包装：LoginRp

**路径：** `RollsMary/RollsMary.Wcf/ResponseModels/Core/LoginRp.cs`
```csharp
[DataContract]
public class LoginRp : BaseRp {
    [DataMember]
    public ProcessLoginResult ProcessLogin { get; set; }
}
```

---

## 10. 客户端回归：CoreRepository.ProcessLogin

**路径：** `RollsMary/RollsMary.Core/Service/CoreRepository.cs:325–335`

```csharp
public async Task<LoginRp> ProcessLogin(UserLoginRt pRt) {
    LoginRp _rtn = new LoginRp();
    using (var _client = CreateClient()) {          // WCF CoreServiceClient
        try {
            _rtn = await _client.UserLoginAsync(pRt); // → WCF → CoreService.UserLogin
        } catch (Exception ex) {
            throw ex;
        }
    }
    return _rtn;
}
```

**WCF 客户端创建：** `CoreRepository.cs:18–23`
```csharp
private CoreServiceClient CreateClient() {
    CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
    CoreServiceClient _client = new CoreServiceClient(
        _certBaseBinding, ConnectionSet.CoreEndpointAddress);
    Share.Utils.ConfigureCustomBinding<ICoreService>(_client);
    return _client;
}
```

客户端使用 **WCF + 证书绑定** （`CustomHttpBinding` + `CertEncodeValue`），非直连 SQL。

---

## 11. SQL 侧门禁摘要

**路径：** `DB-Source Control/RollsmaryDB/Stored Procedures/spa.ProcessLogin.sql`

| 门禁 | SQL 条件 | 失败表现 |
|------|----------|----------|
| G1 用户资格 | `wStatus='ACTIVE'` AND `wFailCnt<99` AND `Termination>=fnUTC8Now()` | 无返回行 — 如无此用户 |
| G2 LineGrp | `wLineGrp!=''` → `mCompanyLineGrp` 有 `HaveCounter IN (1,-1)` 且未过期 | TRUNCATE #tmpLoginUser |
| G3 密码+域 | `wPass != @pPassword` 且域判定失败 | wSuccess='N' + FailCnt+1 |
| G4 副作用 | ReadOnly 用户 (`RollsMaryUserReadOnly`/`RollexUserReadOnly`) 跳过写库 | 计数不更新 |

---

## 12. 验密判定伪代码

```python
# 预处理（C# 侧）
if domain == "suncity-group":
    user = LDAP_lookup(user).EmployeeID or user  # 失败保留原值
hash_input = plaintext_password + "RollexSamLin"
hashed = Base64(SHA1(UTF8(hash_input)))

# SQL 侧
candidates = SELECT * FROM mUsr WHERE wUsrId=user AND ACTIVE AND NotExpired AND FailCnt<99
if not candidates: return FAIL("无合格用户")
top = ORDER BY (wDomain == domain) DESC LIMIT 1

if top.wLineGrp != '':
    check mCompanyLineGrp(wLineGrp, compNo, HaveCounter ∈ {1,-1}, NotExpired)
    if no match: return FAIL  # TRUNCATE → 无结果

if top.wPass == hashed:          # C# 哈希 vs 库中 wPass
    if domain matches: SUCCESS
    else: FAIL
else:
    FAIL

# 副作用
on SUCCESS: UPDATE wFailCnt=0, wLstLogin=GETDATE()  # ReadOnly 跳过
on FAIL:    UPDATE wFailCnt+=1, wLstFailed=GETDATE() # ReadOnly 跳过
```

---

## 13. 证据清单

| # | 证据 | 路径 |
|---|------|------|
| 1 | UserLoginRt 请求模型（含 pPassword 明文注释） | `RollsMary/RollsMary.Data/RequestModels/Core/UserLoginRt.cs` |
| 2 | CoreRepository.ProcessLogin (WPF→WCF) | `RollsMary/RollsMary.Core/Service/CoreRepository.cs:325–335` |
| 3 | CoreService.UserLogin (WCF 入口) | `RollsMary/RollsMary.Wcf/Services/CoreService.svc.cs:158–197` |
| 4 | ICoreService WCF 契约 | `RollsMary/RollsMary.Wcf/Interfaces/ICoreService.cs:31–32` |
| 5 | CoreInfo.ProcessLogin 完整方法体 | `RollsMary/RollsMary.Data/Infos/Core/CoreInfo.cs:372–396` |
| 6 | AcsUtils.SHA1（Data 项目版本） | `RollsMary/RollsMary.Data/Helpers/AcsUtils.cs:733–738` |
| 7 | Hash.Encrypt 核心加密算法 | `RollsMary/RollsMary.Share/Helper/Cryptography.cs:376–381` |
| 8 | Lang.wSalt = "RollexSamLin"（12 字节） | `RollsMary/RollsMary.Share/Resources/Lang.resx:19885–19887` |
| 9 | ConstantString 硬编码 Salt | `RollsMary/RollsMary.Share/Global/Constants/ConstantString.cs:226` |
| 10 | DbLang.wSalt 对照 | `RollsMary/RollsMary.Share/Resources/DbLang.resx:1626` |
| 11 | GetSuncityGrpEmployeeID 完整 LDAP 实现 | `RollsMary/RollsMary.Data/Infos/Core/CoreInfo.cs:1354–1392` |
| 12 | LINQ → spa.ProcessLogin 映射 | `RollsMary/RollsMary.Data/DataContext/Core.designer.cs:169–176` |
| 13 | ProcessLoginResult 字段定义 | `RollsMary/RollsMary.Data/DataContext/Core.designer.cs:2429–2530+` |
| 14 | LoginRp WCF 响应模型 | `RollsMary/RollsMary.Wcf/ResponseModels/Core/LoginRp.cs` |
| 15 | spa.ProcessLogin SP 完整 SQL | `DB-Source Control/RollsmaryDB/Stored Procedures/spa.ProcessLogin.sql` |
| 16 | CoreInfo 连接串来源 | `RollsMary/RollsMary.Data/Infos/Core/CoreInfo.cs:18–22` |

---

## 14. 本模块解决的关键盲区

| 原盲区 | 原文件 | 状态 |
|--------|--------|:--:|
| "密码哈希在服务端做" | `06-登录与权限链路.md` 断言 | ✅ 已验证 |
| "Lang.wSalt 长度为 12" | `06-登录与权限链路.md` 断言 | ✅ 已验证（字符串值 "RollexSamLin"，12 字符） |
| `GetSuncityGrpEmployeeID` 实现 | `10-盲区` §1.3 | ✅ 已深潜 |
| `AcsUtils.SHA1` 实现 | `10-盲区` 任务包 A | ✅ 已深潜 |
| SHA1/Lang.wSalt 调用方式 | `10-盲区` 任务包 A | ✅ 已深潜 |
| 多 Salt 共存确认 | `发现问题清单` P1-11 | ✅ 已枚举 |
| ProcessLogin C# 端完整代码 | `06` §3.2 原为【推断】 | ✅ 已替换为逐行证据 |
