# OnLoginCommand · 点击登录全链路（纯静态）

> 源：`LoginViewModel.OnLoginCommand` · `CoreRepository.ProcessLogin` · `CoreService.UserLogin` · `CoreInfo.ProcessLogin`  
> 前序：启动预加载须 `AllowLogin==true`（否则按钮逻辑直接不进）

---

## 1. 总览

```text
[预加载成功 AllowLogin=true]
        │
        ▼  点击登录 / 域自动 OnLoginCommand
AllowLogin=false（防连点）
        │
        ▼
组 UserLoginRt { pUser, pPassword明文, pCompNo, pDomain }
        │  若 wUserID != Windows用户名 → DomainName 清空
        ▼
CoreRepository.ProcessLogin
  → WCF UserLoginAsync
    → CoreService.UserLogin
      → CoreInfo.ProcessLogin
           若 domain=suncity-group → LDAP 改工号
           SHA1(明文) → spa.ProcessLogin
        │
        ├─ wSuccess != Y 或 null
        │     AllowLogin=true
        │     msgErrLoginFailed
        │
        └─ wSuccess == Y
              写 LoginInfo 骨架（UsrRid, Comp, Cage…）
              SetUserEnquiryLog(Login)
              GetLoginInfo(真参, isLogined=true)  ★同步大块
                    ├ RoleFunction 菜单
                    ├ 第二波主数据 WCF
                    ├ 可选 Monitor.exe
                    └ new MainWindow + Show + 关登录窗
```

---

## 2. 逐步表

| 步 | 代码位置 | 做什么 | 失败静态像 |
|----|----------|--------|------------|
| 0 | `if (AllowLogin)` | 预加载/注册未过则整段不执行 | 点了没反应/灰 |
| 1 | `AllowLogin=false` | 防重复提交 | |
| 2 | Domain 清空条件 | 工号≠环境用户名则 `DomainName=""` | 影响域逻辑 |
| 3 | `UserLoginRt` | **明文密码**出客户端 | |
| 4 | `UserLoginAsync` | 网络/WCF | catch → 失败框+ex.Message |
| 5 | CoreInfo 域映射 | suncity-group LDAP | 改错工号 → SP 像没用户 |
| 6 | `AcsUtils.SHA1` | 哈希 | |
| 7 | `spa.ProcessLogin` | L1–L6 门禁 | wSuccess≠Y → **msgErrLoginFailed**（不是 ConnectTimeOut） |
| 8 | 成功骨架 | UsrRid/Comp/Cage | |
| 9 | `SetUserEnquiryLog` | 审计登录 | 失败是否吞看实现 |
| 10 | `GetLoginInfo(..., true)` | 宽上下文+菜单+第二波 | 异常可能进 catch 或半初始化 |
| 11 | `MainWindow.Show` | 进主界面 | |

**文案分界（静态重要）：**

| 文案 | 更可能阶段 |
|------|------------|
| **ConnectTimeOut** | 启动预加载（构造 catch） |
| **msgErrLoginFailed** | ProcessLogin 失败或 WCF 异常在 OnLogin |

---

## 3. GetLoginInfo(isLogined=true) 内顺序（成功后）

已在预加载深挖文 §4；此处强调 **阻塞打开主窗之前**：

```text
灌 LoginInfo 字段（日窗、币、打印机、部门组…）
Culture ← wUsrSysLang
GetRoleFunctionList / Offline     → 菜单数据
WriteSettingXML
GetCurrList_All
GetChipList (async 启动)
GetLevelSet
GetCRMDBLookup                    → 可能依赖 CRM
GetDepartment (async)
GetRollCombo / GetAllRollCombo
GetFunctionSort (async)
GetTelSysysPrefixCode
GetRegionLst / PaymentMethod / InTouchIdentity
可选 Start Monitor.exe + 双屏消息
IsBusy=false
new MainWindow → Show → 关登录窗
```

静态：`GetLoginInfo` 或 RoleFunction **抛错** 时，可能进 OnLogin 的 catch → 登录失败框，**主窗未开**。  
部分 async 方法失败不一定挡住 Show（取决于是否 unobserved）。

---

## 4. 与预加载的差异

| | 预加载 GetLoginInfo(-1) | 登录后 GetLoginInfo(真参) |
|--|-------------------------|---------------------------|
| UsrRid | 0 | 有 |
| Comp/Cage | 哨兵 SYS | 界面所选 |
| isLogined | false | **true → 拉菜单+第二波+开主窗** |
| 失败文案 | ConnectTimeOut（构造） | 多在 OnLogin catch / 失败消息 |

---

## 5. 静态剧本

| 剧本 | 条件 | 结果 |
|------|------|------|
| LOG1 | AllowLogin 已 false | 点登录无效 |
| LOG2 | WCF 断 | catch 失败消息 |
| LOG3 | wSuccess=N | msgErrLoginFailed，可再试 |
| LOG4 | Success 后 GetLoginInfo 炸 | 可能失败框/半状态 |
| LOG5 | Success 菜单空 | **能进主窗**但无菜单（F 码） |
| LOG6 | Success 有菜单无事实 | 进窗列表 0（R/M 码） |
| LOG7 | 域自动登录 | 构造末尾直接 OnLogin，叠加 LOG* |

---

## 6. 一页判决

```text
启动超时？ → 预加载文，不是 OnLogin
点登录失败文案？ → ProcessLogin / 哈希 / 用户门禁
能进主窗无菜单？ → RoleFunction
能进菜单列表空？ → 业务字典 R/M + 日窗
```
