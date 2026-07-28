# 技能：CRM.Wcf 独立部署检查单

> 主路径只起 `RollsMary.Wcf` 时，CRM 菜单进得去仍可能全挂。

## 为何独立

| 层 | RollsMary 主链 | CRM |
|----|----------------|-----|
| 客户端 endpoint | `EndPointAddress` → RollsMary.Wcf | **`CRM_EndPointAddress`** → **CRM.Wcf** |
| IIS 应用 | `/RollsMary.Wcf/` | **`/CRM.Wcf/`**（路径以你环境为准） |
| 配置 | DbConfig → RollsMary+… | **CRM.Wcf/DbConfig\*.config** → 常含 **CRM** catalog |
| 服务 | CoreService 等 | Agent/Booking/IM/Inventory/Management/Marketing/Master/Other/Report/Share… |

## 服务清单（源码 Services/）

```text
AgentService, BookingService, IMService, InventoryService,
ManagementService, MarketingService, MasterService,
OtherService, ReportService, ShareService
```

## 检查单（按序勾）

```text
[ ] 1. IIS 已部署 CRM.Wcf 应用程序（.NET 4.x 池）
[ ] 2. 浏览器打开 CRM.Wcf 下任一 .svc 或 HealthCheck.aspx
[ ] 3. HealthCheck.aspx → BookingInfo.HealthCheck() 不抛错
[ ] 4. CRM.Wcf/Web.config 的 configSource 指向你要用的 DbConfig
[ ] 5. 该 DbConfig 中 CRMConnectionString Data Source 可达
[ ] 6. Initial Catalog=CRM（或环境实际名）库存在且可登录
[ ] 7. Core App.config CRM_EndPointAddress 与 IIS 路径一致
       默认形如 http://localhost/CRM.Wcf/Services/
[ ] 8. mSysTable IS_ENABLE_CRM 若被读到，值符合预期
[ ] 9. 用户 RoleFunction 含 CRM 相关 MENU/动作
[ ] 10. 防火墙/CORS：同机 localhost 优先，跨机改 host
```

## 失败对照

| 现象 | 优先查 |
|------|--------|
| 主系统正常，一点 CRM 超时 | CRM endpoint / IIS 未起 |
| HealthCheck 挂 | CRM 库连接 / Booking 依赖 |
| 服务页开、业务空 | CRM 库空数据 E1 |
| 仅部分 CRM 模块挂 | 对应 svc 未部署或合约不一致 |

## 与主 Wcf 同时改配置时

- **两套** DbConfig 都要指向远程  
- 主库 RollsMary 与 CRM **可以不同主机**（见多库 TSV）  
- 不要假设「改了一处 EndPoint 全家桶好了」

## 相关

- `技能/多库连接与SUNERP依赖.md`  
- `技能/编译与IIS运行时.md`  
