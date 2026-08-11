# 技能：WCF 与启动预加载排障

> 深挖全文：`模拟/启动预加载调用序-深挖.md` · `模拟/配置双轨-深挖.md`

## 核心事实

1. 登录窗构造里 **同步** 调一串 WCF（公司、SysTable、Lookup、**GetLoginInfo(-1)**…）。  
2. **任一异常** → 文案一律 **ConnectTimeOut** + `AllowLogin=false`。  
3. `ProcessStartUp` 后台只做 **更新**，与上述 catch 分离。  
4. 硬依赖：**IIS 上 RollsMary.Wcf + CoreService.svc** + 服务端 DbConfig 可达 SQL（及 GetLoginInfo 的 SUNERP）。

## 快速检查

```text
[ ] 浏览器 http://{host}/RollsMary.Wcf/Services/CoreService.svc
[ ] Core App.config EndPointAddress 与上式一致
[ ] Wcf Web.config 只激活一套 configSource
[ ] SSMS 与 DbConfig 中 RollsMary 串同一 Source/Catalog
[ ] 本地 LoadRegister 已有 Cage（否则非超时不能登）
```

## 相关

- 配置：`配置双轨-深挖.md`  
- 数据：`GetLoginInfo-表级字典与空库必挂.md`  
- 日志：`域登录LDAP与日志NLog.md`  
