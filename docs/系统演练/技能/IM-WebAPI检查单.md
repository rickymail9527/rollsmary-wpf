# 技能：IM.WebAPI 检查单

## 位置

- 项目：`RollsMary/IM.WebAPI/`  
- 客户端：`App.config` → `IM_EndPointAddress`  
  默认：`http://localhost/IM.WebAPI/WebServices/`  
- 库：配置中见 **CRM_IM** / **CRM_IM_Doc**（与主 RollsMary 不同 catalog）

## 检查单

```text
[ ] 1. IIS 部署 IM.WebAPI（.NET 4.x）
[ ] 2. IM_EndPointAddress 与站点路径一致
[ ] 3. DbConfig：CRM_IM 主机可达（勿沿用仓库历史内网/密码提交）
[ ] 4. CRM_IM 库存在；IM 功能需要时 CRM_IM_Doc
[ ] 5. 登录后 IM/聊天相关功能再测（主登录不依赖 IM）
[ ] 6. 配置中历史账号仅本机覆盖，禁止 push 密钥
```

## 边界

- **L4 主登录不要求 IM**  
- 配置文件可能含明文口令 → **P3 卫生**；演练只改本机副本  

## 相关

- `技能/多库连接与SUNERP依赖.md`  
- `技能/CRM-Wcf部署检查单.md`  
