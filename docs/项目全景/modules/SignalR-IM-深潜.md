# SignalR + IM 深潜

> 任务包 D 交付。分析主 SignalR、PitPad SignalR 及 IM.WebAPI 即时通讯的完整架构。
> 生成时间：2026-08-08 · 作者：Reasonix Agent

---

## 第一部分：SignalR 实时推送

### 1. 宿主架构

系统包含 **两个独立 SignalR 服务**，均为 Windows Service + OWIN 自托管（非 IIS）：

```
RollsMary.SignalR (主)          RollsMary.SignalR_PitPad (PitPad)
├── Windows Service              ├── Windows Service
├── OWIN HttpListener            ├── OWIN HttpListener
├── Port: Properties.Settings    ├── Port: Properties.Settings
│     .Default.HostUrl                .Default.HostUrl
└── /signalr                     └── /signalr
```

**证据路径：**
- `RollsMary/RollsMary.SignalR/SignalR.cs` — OWIN 启动：`WebApp.Start(_url)`，`/signalr` 映射
- `RollsMary/RollsMary.SignalR/RollsMarySignalRService.cs` — Windows Service 包装
- `RollsMary/RollsMary.SignalR/Program.cs` — `-service`/`-debug`/`-install`/`-uninstall` 四种运行模式
- `RollsMary/RollsMary.SignalR_PitPad/` — PitPad 独立服务，同构

### 2. Hub 类清单

#### 2.1 RollsMaryHub（主 Hub）

| 属性 | 值 |
|------|-----|
| 位置 | `RollsMary/RollsMary.SignalR/Hubs/RollsMaryHub.cs` |
| HubName | `"rollsmaryhub"` |
| 基类 | `Microsoft.AspNet.SignalR.Hub` |

**服务端公开方法（Hub Server Methods）：**

| 方法 | 签名 | 用途 |
|------|------|------|
| `Send` | `void Send(int pCount)` | 推送在线用户数到全部客户端 |
| `PushUpdateCount` | `void PushUpdateCount(string pCompID, string pType, int pCount, DateTime pShiftDate, char? pShift)` | 向指定公司组推送计数器更新 |
| `JoinGroups` | `void JoinGroups()` | 客户端连接到指定 SignalR Group |

**客户端回调（Server→Client push）：**

| 回调名 | 客户端处理逻辑 |
|--------|-------------|
| `pushUpdateCount` | 业务计数更新（WPF Messenger 广播 `UpdateCountMessage`） |
| `pushUpdateTelebetCount` | 电投计数 → `UpdateTelebetCountMessage` |
| `pushUpdateTelebetTranFundInRequestCount` | 电投资金转入计数 |
| `pushUpdateTelebetPropsChipTranRequestCount` | 电投道具筹码交易计数 |
| `pushUpdateTelebetTranListCount` | 电投交易列表计数 |
| `pushUpdateTelebetV2Count` | 电投 V2 计数 |
| `pushUpdatePitRequestCount` | Pit 请求计数 → `UpdatePitRequestCountMessage` |
| `pushUpdateCFAgentApplicationCount` | CF 代理申请计数 |
| `pushUpdateIRAgentApplicationCount` | IR 代理申请计数 |
| `pushUpdateRemittanceTranExchangeCount` | 汇款兑换计数 |
| `pushUpdateRemittanceShiftCount` | 汇款班次计数 |
| `pushRollsMaryVersion` | 版本号 + 强制更新标识 → `UpdateVersionMessage` |
| `pushIVRActionVerifyRequestData` | IVR 操作验证请求 → `IVRActionVerifyRequestMessage` |
| `pushDeviceData` | **Cisco 设备数据**：`CALLER_DISPLAY`（来电显示）或 `STATUS`（话机状态）→ `CiscoDataMessage`/`CiscoStatusMessage` |
| `pushCompShiftCut` | 公司班次切换通知 → `ShiftCutMessage` |
| `pushPlaceShiftCut` | 场所班次切换 → `PlaceShiftCutMessage` |
| `pushUpdateRowID` | 按 Type 分发：`CurrencyPeriod`/`CustomerTelebetLog`/`CustExtRollRequest`/`CompleteDeptNotification` |
| `pushUpdateRowIDLst` | 批量 RowID（`QuickTranRequest` 类型） |
| `pushUpdateStringKey` | 按 Type 分发：`Function`/`RoleFunction`/`SysTable`/`UserSettings` → 对应 Messenger 通知重载缓存 |
| `pushUpdateCashTransferRefundCount` | 现金转账退款计数 |
| `pushUpdateCageAgentApplicationCount` | CAGE 部门专用代理申请计数 |
| `pushUpdateMemberAgentApplicationCount` | MEMBER 部门专用 |
| `pushUpdateCentralCreditAgentApplicationCount` | CENTRALCREDIT 部门专用 |
| `pushUpdateAccountAgentApplicationCount` | ACCOUNT 部门专用 |

**连接生命周期：**
- `OnConnected()` → `JoinGroups()`：从 QueryString 读取 `clientId`、`device`、`machineName`、`group`，加入 SignalR Groups
- `OnReconnected()` → `JoinGroups()`：重连后重新加组
- `OnDisconnected()` → 离开 Groups、从静态 `Users` / `ConnectedDeviceID` 列表移除

**QueryString 参数：**
| 参数 | 用途 |
|------|------|
| `clientId` | 客户端标识（优先用应用传入的，否则用 ConnectionId） |
| `device` | 设备标识（如 `IPAD_xxx` 或 `CISCO_xxx`） |
| `machineName` | 机器名（日志用） |
| `group` | 逗号分隔的 Group 列表（如 `group=公司编号,cage=厅柜编号`） |

**证据路径：** `RollsMary/RollsMary.SignalR/Hubs/RollsMaryHub.cs`

#### 2.2 CRMHub

| 属性 | 值 |
|------|-----|
| 位置 | `RollsMary/RollsMary.SignalR/Hubs/CRMHub.cs` |
| HubName | `"crmhub"` |
| 基类 | `Microsoft.AspNet.SignalR.Hub` |

**服务端公开方法：** 无（仅生命周期管理）

**客户端回调：**

| 回调名 | 客户端处理 |
|--------|----------|
| `PushCRMDataChanged` | `(queryName, changedData)` → CRM 数据变更；对 `ReqBookingFilterLog` 解析为 `UpdateReqBookingQtyMessage`，其余按 `(queryName, data)` tuple 广播 |

**连接生命周期：** 与 RollsMaryHub 同构（Groups + Users/ConnectedDeviceID 管理）

**证据路径：** `RollsMary/RollsMary.SignalR/Hubs/CRMHub.cs`

#### 2.3 PitHub（PitPad）

| 属性 | 值 |
|------|-----|
| 位置 | `RollsMary/RollsMary.SignalR_PitPad/Hubs/PitHub.cs` |
| HubName | `"pithub"` |
| 基类 | `Microsoft.AspNet.SignalR.Hub` |

**服务端公开方法：**

| 方法 | 签名 | 用途 |
|------|------|------|
| `Send` | `void Send(int pCount)` | 推送在线用户数 |
| `PushUpdateCount` | `void PushUpdateCount(string pCompID, string pType, int pCount, DateTime pShiftDate, char? pShift)` | 向公司组推送计数 |
| `JoinGroups` | `void JoinGroups()` | 加组 |

**连接生命周期：** 与主 Hub 同构

**证据路径：** `RollsMary/RollsMary.SignalR_PitPad/Hubs/PitHub.cs`

### 3. 数据变更通知链：DB → Hub → Client

核心机制：**QueryNotification 订阅**，串联数据库变化到 SignalR 推送。

```
SQL Server 数据变更
       │
       ▼ (RabbitMQ / SqlDependency)
QueryNotification.Core
  ├── 从 SUNERP.mQueryNotification 表读取观察列表
  ├── 为每项创建 QueryListenerModel
  └── 监听数据变化
       │
       ▼ (OnQueryNotificationDataReceived)
QueryListenerModel.ProcessDataChanged()
       │
       ▼ (调用 Hub Context)
GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>()
  .Clients.Group(compID).pushUpdateCount(type, count)
       │
       ▼ (SignalR Hub → WebSocket/longPolling)
WPF SignalRHubService
  ├── __proxy.On("pushUpdateCount", OnUpdateCount)
  └── Messenger.Default.Send(UpdateCountMessage)
```

**两种后端模式（`QueryNotification.Core`）：**

| 模式 | 常数 | 说明 |
|------|------|------|
| RabbitMQ | `IS_USE_RABBITMQ_INSTEAD_OF_SQL_DEPENDENCY = true` | **当前启用**：通过 `RabbitClient`/`RabbitConsumer` 消费消息 |
| SQL Dependency | `IS_USE_RABBITMQ_INSTEAD_OF_SQL_DEPENDENCY = false` | 备选：直连 SQL Server `SqlDependency` |

**观察列表来源：**
- 存储过程：`SUNERP.dbo.GetQueryNotificationV3`
- 每行定义：`QueryName`、`TableName`、`RecType`、`ObserveCmd`、`AnalyseCmd`、`DBName`

**数据源（三库）：**
| 库 | Config Key | 用途 |
|----|-----------|------|
| RollsMary 主库 | `RollsMary.Data.Properties.Settings.RollsMaryConnectionString` | 业务通知 |
| CrmDB | `RollsMary.Data.Properties.Settings.CRMConnectionString` | CRM 通知 |
| SUNERP | `RollsMary.Data.Properties.Settings.SUNERPConnectionString` | SUNERP 通知 + **mQueryNotification 元数据表** |

**证据路径：**
- `RollsMary/RollsMary.SignalR/QueryNotification/QueryNotification.cs` — Core 类，RMQ/SQL 双模
- `RollsMary/RollsMary.SignalR/QueryNotification/RabbitClient.cs` — RabbitMQ 客户端
- `RollsMary/RollsMary.SignalR/QueryNotification/RabbitConsumer.cs` — RabbitMQ 消费者
- `RollsMary/RollsMary.SignalR/Constants/QueryName.cs` — 49 个 QueryName 常量全量枚举

### 4. WPF 客户端：SignalRHubService

| 属性 | 值 |
|------|-----|
| 位置 | `RollsMary/RollsMary.Core/Helpers/SignalRHubService.cs` |
| 接口 | `ISignalRHubService`（`RollsMary/RollsMary.Core/Helpers/ISignalRHubService.cs`） |
| URL 来源 | `SysInfo.mSysTable["SIGNAL_R_URL"]`（数据库配置） |

**连接建立流程：**
```
SignalRHubService.RegisterListener()
  → Task.Factory.StartNew(连接重试循环)
    → StartListener(compNo, cageCodeIn)
      → new HubConnection(url, "group=compNo,cage=cageCodeIn&device=CISCO_telExt")
      → __proxy = connection.CreateHubProxy("RollsMaryHub")
      → __proxy.On(...) 注册 20+ 回调
      → _crmHubProxy = connection.CreateHubProxy("CRMHub")
      → _crmHubProxy.On("PushCRMDataChanged", OnCRMDataChanged)
      → connection.Start()
```

**连接监控：**
- `StartConnectionObserver()` 每 60 秒检查连接状态
- 故障时通过 MVVM Light `Messenger` 广播 `QNDataMessage(QNDataType.CONNECTION_FAILED)`
- 自动重连：`StateChanged` 和 `Error` 事件触发 `RegisterListener()`

**部门专用代理申请频道：** 根据 `LoginInfo.wDept` 值动态订阅不同的 Hub 回调：
- `CAGE` → `pushUpdateCageAgentApplicationCount`
- `MEMBER` → `pushUpdateMemberAgentApplicationCount`
- `CENTRALCREDIT` → `pushUpdateCentralCreditAgentApplicationCount`
- `ACCOUNT` → `pushUpdateAccountAgentApplicationCount`

**Cisco IVR 集成：**
- `pushDeviceData(type="CISCO", value)` 回调解析为两种消息：
  - `CALLER_DISPLAY|guid|telNo` → `CiscoDataMessage`（来电弹屏）
  - `STATUS|guid|ext|status|pin|msg|datetime` → `CiscoStatusMessage`（话机状态变更）

**证据路径：**
- `RollsMary/RollsMary.Core/Helpers/SignalRHubService.cs`
- `RollsMary/RollsMary.Core/Helpers/ISignalRHubService.cs`
- WPF 端大量 `Messenger.Default.Send(new *Message)` 调用，如 `RollsMary/CRM.Booking/ViewModel/DeptRequestRoom/DeptRequestRoomViewModel.cs`

### 5. WPF 端 SignalR 消费摘要

全仓库 WPF 代码中对 SignalR 状态的引用覆盖以下模块：

| 模块 | 关键用法 | 路径 |
|------|---------|------|
| 订房请求 | `SysInfo.SignalRConnected` 检查，断连时禁用操作 | `CRM.Booking/ViewModel/DeptRequestRoom/RoomRequestViewModel.cs` |
| CISCO 来电 | `CiscoDataMessage`/`CiscoStatusMessage` 处理来电弹屏 | `SignalRHubService.cs:OnPushDeviceData` |
| 版本检查 | `pushRollsMaryVersion` → 强制更新弹窗 | `SignalRHubService.cs:OnPushRollsMaryVersion` |
| 计数通知 | 全业务消息通过 Messenger 广播 | 各 ViewModel `Messenger.Default.Register<*Message>` |

---

## 第二部分：IM 即时通讯

### 1. 体系总览

```
┌──────────────────────────────────────────────────────┐
│  WPF 客户端                                            │
│  ├── CRM.IM (旧)  ──── SOAP ──┐                       │
│  └── RollsMary.Share.IM (新) ─┤                       │
│       ├── Service References     │                     │
│       │   /IMChatService          │                     │
│       ├── XMPPChatService         │                     │
│       └── WeChatWindow (UI)       │                     │
└─────────────────────────────│────┘                     │
                              │ SOAP/HTTP                │
┌─────────────────────────────▼──────────────────────┐  │
│  IM.WebAPI (IIS, .NET 4.x)                          │  │
│  ├── ASMX: IMChatService.asmx                       │  │
│  │   ├── Token 认证: "ACS_IM_SERVICE_UJWS6F9KQZ"    │  │
│  │   ├── 12 个 WebMethod (消息/文件/已读)            │  │
│  │   └── 走 IMInfo 业务层                            │  │
│  ├── WebAPI Controller: ApiSUNVIPController          │  │
│  │   └── POST sendGroupMessage (SUN VIP 群发)       │  │
│  └── XMPP 内核                                       │  │
│      ├── XMPPChatService (Singleton)                 │  │
│      │   └── Login → EnterRoom → SendGroupMessage → │  │
│      │       Logout                                  │  │
│      └── XMPPHelper (静态)                           │  │
│          └── CreateUser / Jid / RoomId               │  │
└─────────────────────┬──────────────────────────────┘  │
                      │ XMPP (TCP 5222)                 │
┌─────────────────────▼──────────────────────────────┐  │
│  Openfire XMPP Server                                │  │
│  ├── 地址: XMPP_Server / XMPP_Server_Port             │  │
│  └── 会议室: roomchat_{requestNo}@conference.{host}   │  │
└─────────────────────┬──────────────────────────────┘  │
                      │                                 │
┌─────────────────────▼──────────────────────────────┐  │
│  SQL Server (IM 专用库)                               │  │
│  ├── CRM_IM (IM_ServerDataContext)                    │  │
│  │   ├── ofMessageArchive (消息归档)                  │  │
│  │   ├── ofUserReadMessage (已读状态)                  │  │
│  │   ├── ofConversation (会话)                        │  │
│  │   └── ofConParticipant (参与者)                    │  │
│  └── CRM_IM_Doc (IM_DocDataContext)                   │  │
│      └── eFile (聊天文件/图片)                         │  │
└──────────────────────────────────────────────────────┘  │
```

**证据路径：**
- `RollsMary/IM.WebAPI/` — IM.WebAPI 项目
- `RollsMary/CRM.IM/` — CRM IM 模块（旧 WPF）
- `RollsMary/RollsMary.Share.IM/` — Share IM 模块（新 WPF）
- `docs/系统演练/技能/IM-WebAPI检查单.md` — 部署检查单

### 2. IM.WebAPI 入口

#### 2.1 ASMX Web Service

| 属性 | 值 |
|------|-----|
| 位置 | `RollsMary/IM.WebAPI/WebServices/IMChatService.asmx.cs` |
| 基类 | `System.Web.Services.WebService` |
| 认证 | 硬编码 Token: `ACS_IM_SERVICE_UJWS6F9KQZ` |
| 响应格式 | JSON (`ResponseFormat.Json`) |

**WebMethod 全量清单：**

| 方法 | 参数类型 | 返回 | 用途 |
|------|---------|------|------|
| `GetLastMessageInChatRoom` | `GetLastMessageInChatRoomRt` | `List<ofMessageArchive>` | 获取房间最后 3 条消息 |
| `GetMessageHistoryInChatRoom` | `GetMessageHistoryInChatRoomRt` | `List<ofMessageArchive>` | 获取房间全部消息历史 |
| `GetUnreadMessageCount` | `GetUnreadMessageCountRt` | `int` | 按部门统计未读消息数 |
| `GetUnreadMessageCount_User` | `GetUnreadMessageCountRt` | `int` | 按用户统计未读消息数 |
| `SetUserReadMessageByRoomId` | `SetUserReadMessageByRoomIdRt` | `void` | 按房间标记已读 |
| `SetUserReadMessage` | `SetUserReadMessageRt` | `void` | 逐条标记已读 |
| `GetUserReadMessage` | `GetUserReadMessageRt` | `List<ofUserReadMessage>` | 获取已读记录 |
| `GetUserRoom` | `GetUserRoomRt` | `List<string>` | 获取用户所在房间列表 |
| `GetChatFiles` | `GetChatFilesRt` | `List<eFile>` | 获取聊天文件/图片 |
| `SetChatFiles` | `SetChatFilesRt` | `void` | 保存聊天文件 |
| `SetXmppLog` | `SetXmppLogRt` | `void` | 记录 XMPP 日志（ElasticSearch） |
| `SetDeptRoomSunPeopleIMMessage` | `SetDeptRoomSunPeopleIMMessageRt` | `SetDeptRoomSunPeopleIMMessageRp` | 向 SUN People 转发 IM 消息 |

> ⚠️ `EditMessage` 和 `DeleteMessage` 方法已注释（代码中标注 `//未使用`）

**业务层：** 所有方法委托给 `IM.Data.Infos.IMInfo`（`RollsMary/IM.WebAPI/Infos/IMInfo.cs`），操作 `IM_ServerDataContext`（消息）和 `IM_DocDataContext`（文件）。

#### 2.2 WebAPI Controller

| 属性 | 值 |
|------|-----|
| 位置 | `RollsMary/IM.WebAPI/Controllers/V1/ApiSUNVIPController.cs` |
| 路由 | 命名空间路由（`NamespaceHttpControllerSelector`）→ `Controllers/V1/` |
| 命名空间 | `IM.WebAPI.Controllers.V1` |

**端点：**

| 方法 | HTTP | 用途 |
|------|------|------|
| `sendGroupMessage` | POST | SUN VIP 群发消息（含 Base64 图片支持，最大 1MB） |

**WebAPI 路由配置：** `RollsMary/IM.WebAPI/App_Start/WebApiConfig.cs`
```csharp
config.Routes.MapHttpRoute(
    name: "ApiIM",
    routeTemplate: "{controller}/{namespace}/{action}/",  // e.g. ApiSUNVIP/v1/sendGroupMessage
    defaults: new { controller = "ApiIM", action = RouteParameter.Optional }
);
// 命名空间路由选择器
config.Services.Replace(typeof(IHttpControllerSelector), new NamespaceHttpControllerSelector(config));
```

### 3. XMPP 通信核心

#### 3.1 协议与库

| 项目 | 说明 |
|------|------|
| 协议 | XMPP (Extensible Messaging and Presence Protocol) |
| 客户端库 | `agsXMPP`（Matrix XMPP SDK，商业授权） |
| 服务器 | **Openfire**（推测，基于表名前缀 `of*` 和会议室域名 `conference.{host}`） |
| 连接方式 | TCP，默认端口 5222 |
| 认证 | SASL PLAIN |
| Resource | `"imapi"`（区分 Mary WPF 客户端，避免互踢） |

**证据路径：**
- `RollsMary/IM.WebAPI/IMService/XMPPChatService.cs` — XMPP 聊天服务
- `RollsMary/IM.WebAPI/IMService/XMPPHelper.cs` — XMPP 工具类
- 注释：`"imapi"` 的 Resource 值由代码注释解释 `"为了区别resouce name，不踢mary的同一账号下线"`

#### 3.2 XMPPChatService（Singleton）

| 属性 | 值 |
|------|-----|
| 位置 | `RollsMary/IM.WebAPI/IMService/XMPPChatService.cs` |
| 生命周期 | Singleton（`GetSingleton()` 模式） |

**公开方法链：**

```
Login(userId, password)
  → XmppClientConnection.Open()
  → TCS 等待 OnLogin/OnAuthError/OnSocketError
  → 返回值: "OK" / "SocketError:..." / "AuthError" / "not-authorized"

EnterRoom(nickname, roomId)
  → MucManager.JoinRoom()
  → 注册 MessageGrabber + PresenceGrabber
  → 等待 PresenceCallback(StatusCode 110) 确认进入

SendGroupChatMessage(msg)
  → Message(type=groupchat, to=roomJid, body=msg)
  → XmppClientConnection.Send()
  → 等待 MessageCallback 回显确认

SendGroupChatMessageWithFile(msg, files)
  → 先 SetChatFiles() 存文件到 CRM_IM_Doc
  → 消息 body 附加文件 GUID (xdata)
  → 发 XMPP 消息

Logout()
  → 清理全部 Grabber + 断连 + 设 instance=null
```

**关键设计决策：**
- Login 前如果失败，会尝试 **动态创建 XMPP 用户**：`XMPPHelper.CreateUser(userId, password)` → 然后重新 Login
- 注释提到 `//workaround, no idea why create user here` — 说明这是一个历史遗留的补救方案
- 默认密码：`123456`（`XMPPHelper.LoginKey`）

**证据路径：**
- `RollsMary/IM.WebAPI/IMService/XMPPChatService.cs`
- `RollsMary/IM.WebAPI/IMService/XMPPHelper.cs`

#### 3.3 XMPPHelper

| 属性 | 值 |
|------|-----|
| 位置 | `RollsMary/IM.WebAPI/IMService/XMPPHelper.cs` |
| 配置来源 | `XMPP_Server` / `XMPP_Server_Port`（Web.config AppSettings） |

**Jid 生成规则：**
| 场景 | 格式 | 示例 |
|------|------|------|
| 用户 Jid | `{userId}@{server}` | `acssupport@acs.xmpp.com` |
| 会议室 Jid | `{roomId}@conference.{server}` | `roomchat_REQ-001@conference.acs.xmpp.com` |

### 4. WPF 端 IM 模块

系统中有 **两个 IM 客户端模块**：

| 模块 | 位置 | 说明 |
|------|------|------|
| `CRM.IM` | `RollsMary/CRM.IM/` | 旧版，含 SOAP `Service References/IMChatService` |
| `RollsMary.Share.IM` | `RollsMary/RollsMary.Share.IM/` | 新版，含 XMPP 直连 + SOAP 双通道，WeChatWindow UI |

**新旧对照：**

| 特征 | CRM.IM (旧) | Share.IM (新) |
|------|-----------|-------------|
| SOAP 引用 | ✅ `IMChatService` | ✅ `IMChatService` |
| XMPP 直连 | ❌ | ✅ `XMPPChatService` |
| UI | `WeChatWindow` | `WeChatWindow` |
| 文件/图片支持 | 基础 | ✅ `BindableRichTextBox`、`FlowDocument`、`PhotoEnlargeWindow` |
| 拖拽/粘贴 | ❌ | ✅ `ScrollViewerDragMoveBehavior`、`TextBoxClipboardBehavior` |

**调用链（WPF 发消息）：**
```
WeChatWindow.xaml (UI)
  → WeChatWindowViewModel
    → IMChatRepository / IMRepository
      → Service Reference → SOAP → IM.WebAPI IMChatService.asmx
      或
      → XMPPChatService (直连 XMPP)
```

**证据路径：**
- `RollsMary/CRM.IM/` — 旧版 CRM IM
- `RollsMary/RollsMary.Share.IM/` — 新版 Share IM
- `RollsMary/CRM.IM/Service/IMChatRepository.cs` — SOAP 调用封装
- `RollsMary/RollsMary.Share.IM/Service/XMPPChatService.cs` — XMPP 直连

### 5. IM 数据存储

**两个专用数据库：**

| 逻辑库 | DataContext | 关键表 | 用途 |
|--------|-----------|--------|------|
| `CRM_IM` | `IM_ServerDataContext` | `ofMessageArchive` | 消息归档（Openfire 原生表） |
| | | `ofUserReadMessage` | 用户已读标记 |
| | | `ofConversation` | 会话记录 |
| | | `ofConParticipant` | 会话参与者 |
| `CRM_IM_Doc` | `IM_DocDataContext` | `eFile` | 聊天文件/图片存储 |

**证据路径：**
- `RollsMary/IM.WebAPI/DataContext/IM_Server.designer.cs` — LINQ to SQL CRM_IM
- `RollsMary/IM.WebAPI/DataContext/IM_Doc.designer.cs` — LINQ to SQL CRM_IM_Doc
- `docs/注释账本/连接主机.md` — 连接配置：`GZ-PWA\SQL2016` / `CRM_IM` / `crmSA`

### 6. SUN VIP 集成

IM 与 SUN ERP 系统的连接点：

```
SUN ERP
  └── WebAPI (SunApiAddress)
       └── POST /ApiSUNVIP/v1/SendSunPeopleIMMessage
            {requestNo, sender}
```

IM.WebAPI 的 `WebAPI.SendSunPeopleIMMessage()` 在上述上下文调用：
- `ApiSUNVIPController.sendGroupMessage` → 发完 XMPP 消息后通知 SUN
- `IMChatService.SetDeptRoomSunPeopleIMMessage` → SOAP 入口转发

**证据路径：**
- `RollsMary/IM.WebAPI/Utils/WebAPI.cs`
- `RollsMary/IM.WebAPI/Controllers/V1/ApiSUNVIPController.cs`

### 7. IM 日志

IM.WebAPI 使用 ElasticSearch 进行 API 调用日志记录：

```
IMInfo.Logging(apiName, requestTimeUtc, requestBody, responseBody, status, userRid, additionalKey)
  → ElasticSearch: {elasticEndpoint}/rollsmary-webapi-im-{yyyyMMdd}/_doc
```

配置项：`ElasticSearchEndPoint`（Web.config AppSettings，可选）

**证据路径：**
- `RollsMary/IM.WebAPI/Infos/IMInfo.cs:298-318`（`Logging` 方法）
- `RollsMary/IM.WebAPI/SystemClass/WebApiLogHandler.cs`

---

## 第三部分：SignalR 与 IM 的交叉关系

### 关系图

```
                          SignalR                             IM
                          ────────                           ──
WPF Client  ──────────► SignalRHubService ──WebSocket──► RollsMaryHub
             ◄────────── pushUpdate*/pushDevice* ◄─────────┘
             
             ──────────► IMChatRepository ──SOAP──► IMChatService.asmx
             或 XMPPChatService ──XMPP──► Openfire Server
```

**两个系统是正交的：**
- SignalR 负责 **业务通知推送**（计数器、版本、班次切换、Cisco 设备）
- IM 负责 **即时通讯**（聊天室、消息、文件）
- 两者唯一的交叉点是 WPF 客户端同时持有两个连接

---

## 第四部分：关键发现与注意事项

1. **默认密码硬编码**：`XMPPHelper.LoginKey = "123456"` — 所有 XMPP 用户使用同一密码，安全风险高。
   - 路径：`RollsMary/IM.WebAPI/IMService/XMPPHelper.cs:21`

2. **Token 认证硬编码**：IMChatService 的 Token `ACS_IM_SERVICE_UJWS6F9KQZ` 为硬编码常量。
   - 路径：`RollsMary/IM.WebAPI/WebServices/IMChatService.asmx.cs:19`

3. **SQL Dependency 已切换到 RabbitMQ**：SignalR 的 DB 变更通知主用 RabbitMQ，SQL Dependency 作为备选。
   - 路径：`RollsMary/RollsMary.SignalR/QueryNotification/QueryNotification.cs:12`

4. **IM 有两个客户端实现**：`CRM.IM`（旧）和 `RollsMary.Share.IM`（新），可能同时存在以兼容过渡。
   - 路径：`RollsMary/CRM.IM/` 和 `RollsMary/RollsMary.Share.IM/`

5. **XMPP 用户动态创建**：Login 失败时会触发 `XMPPHelper.CreateUser()`，注释表明这是一个 workaround。
   - 路径：`RollsMary/IM.WebAPI/Controllers/V1/ApiSUNVIPController.cs:85-87`

6. **SignalR 的 49 个 QueryName** 完整枚举在 `QueryName.cs` 中，覆盖业务、CRM、SUNERP 三大领域。
   - 路径：`RollsMary/RollsMary.SignalR/Constants/QueryName.cs`

---

## 第五部分：文件索引

### SignalR 主服务
| 文件 | 用途 |
|------|------|
| `RollsMary/RollsMary.SignalR/SignalR.cs` | OWIN 启动配置 |
| `RollsMary/RollsMary.SignalR/Program.cs` | 入口（-service/-debug/-install） |
| `RollsMary/RollsMary.SignalR/RollsMarySignalRService.cs` | Windows Service 包装 |
| `RollsMary/RollsMary.SignalR/Hubs/RollsMaryHub.cs` | 主 Hub（24 回调） |
| `RollsMary/RollsMary.SignalR/Hubs/CRMHub.cs` | CRM Hub |
| `RollsMary/RollsMary.SignalR/QueryNotification/QueryNotification.cs` | DB 变更监听核心 |
| `RollsMary/RollsMary.SignalR/QueryNotification/RabbitClient.cs` | RabbitMQ 客户端 |
| `RollsMary/RollsMary.SignalR/QueryNotification/RabbitConsumer.cs` | RabbitMQ 消费者 |
| `RollsMary/RollsMary.SignalR/Constants/QueryName.cs` | 49 个 QueryName 常量 |
| `RollsMary/RollsMary.SignalR/Infos/SignalRInfo.cs` | 数据访问层 |

### SignalR PitPad
| 文件 | 用途 |
|------|------|
| `RollsMary/RollsMary.SignalR_PitPad/SignalR_PitPad.cs` | PitPad OWIN 启动 |
| `RollsMary/RollsMary.SignalR_PitPad/Hubs/PitHub.cs` | PitPad Hub |

### WPF 客户端 SignalR
| 文件 | 用途 |
|------|------|
| `RollsMary/RollsMary.Core/Helpers/SignalRHubService.cs` | WPF SignalR 客户端（20+ 回调） |
| `RollsMary/RollsMary.Core/Helpers/ISignalRHubService.cs` | 接口 |
| `RollsMary/RollsMary.Core/Helpers/DesignSignalRHubService.cs` | 设计时实现 |

### IM.WebAPI
| 文件 | 用途 |
|------|------|
| `RollsMary/IM.WebAPI/WebServices/IMChatService.asmx.cs` | ASMX 12 WebMethod |
| `RollsMary/IM.WebAPI/Controllers/V1/ApiSUNVIPController.cs` | WebAPI sendGroupMessage |
| `RollsMary/IM.WebAPI/IMService/XMPPChatService.cs` | XMPP 聊天核心（Singleton） |
| `RollsMary/IM.WebAPI/IMService/XMPPHelper.cs` | XMPP 工具（User/Room/Jid） |
| `RollsMary/IM.WebAPI/Infos/IMInfo.cs` | 业务层（DB 操作 + ES 日志） |
| `RollsMary/IM.WebAPI/App_Start/WebApiConfig.cs` | WebAPI 路由（命名空间选择器） |
| `RollsMary/IM.WebAPI/Utils/WebAPI.cs` | SUN VIP 转发 |

### IM WPF 客户端
| 文件 | 用途 |
|------|------|
| `RollsMary/CRM.IM/Service/IMChatRepository.cs` | 旧版 SOAP 封装 |
| `RollsMary/RollsMary.Share.IM/Service/XMPPChatService.cs` | 新版 XMPP 封装 |
| `RollsMary/RollsMary.Share.IM/View/WeChatWindow.xaml.cs` | 聊天 UI |
