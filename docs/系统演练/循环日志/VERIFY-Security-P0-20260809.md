# VERIFY：安全 P0（登录日志 + 硬编码凭据）

> 日期：2026-08-09  
> 对应总规划 §6 P0  
> 工作树：`/root/rollsmary-wpf` 分支 `ci/offline-deploy`（未提交）  
> Windows：`45.140.90.5` · IIS `RollsMary.Wcf` 已重编发布

## 1. 目标

| 项 | 验收 |
|----|------|
| 登录异常日志 | 不得出现 `pPassword` / 域材料 / 整包 `UserLoginRt` JSON |
| LDAP 读账号 | 源码无明文凭据；从 AppSettings 读取 |
| IM Token / XMPP LoginKey | 源码无常量秘密；从 AppSettings 读取 |
| 扫描 | `scripts/scan-secrets.sh` 对 C# 高危字面量 PASS |

## 2. 代码变更

| 文件 | 变更 |
|------|------|
| `RollsMary.Wcf/Services/CoreService.svc.cs` | `FormatSafeUserLoginLogParam` |
| `RollsMary.Data/Infos/Core/CoreInfo.cs` 等 3 处 LDAP | AppSettings 外置 |
| IM / Share.IM / CRM.IM / SUN XMPP | Token / LoginKey 外置 |
| `scripts/scan-secrets.sh` | 回归扫描 |
| `docs/系统演练/配置/secrets.example.config` | 部署示例 |

## 3. 静态验证

```bash
bash scripts/scan-secrets.sh   # RESULT: PASS
```

## 4. Windows 运行时验证（2026-08-09）

1. 同步源码 → MSBuild `RollsMary.Data` + `RollsMary.Wcf` Release → 复制到 `C:\inetpub\wwwroot\RollsMary.Wcf\bin` → 回收池。
2. 创建缺失表 `RollsMary_Sync.dbo.eErrorLog2`（`spa.WriteErrorLog` 目标）。
3. 调用：

```bat
RollsMary.Drill.Cli.exe login --user "" --pass SECRETX_SHOULD_NOT_LOG --comp 10
```

→ 客户端：`err_PARAMETER_ERROR`。

4. SQL：

```sql
SELECT TOP 1 wFormID, wError FROM RollsMary_Sync.dbo.eErrorLog2 ORDER BY RowID DESC;
```

**结果（摘要）**：

```text
wFormID = RollsMaryService_UserLogin
wError  含：
  ERROR
  err_PARAMETER_ERROR
  @pUser=,@pCompNo=10,@hasPassword=True,@hasDomain=False
```

| 检查 | 结果 |
|------|------|
| 无字面量 `SECRETX_SHOULD_NOT_LOG` | ✅ |
| 无 `pPassword` JSON 字段 | ✅ |
| 无整包 `@rt={...}` Serialize | ✅ |
| 仅安全相关参数 | ✅ |
| 正确密码 `LoginProbe` 仍 `wSuccess=Y` | ✅ |

## 5. 仍须人工处理

| 项 | 说明 |
|----|------|
| 密钥轮换 | git 历史仍有旧 LDAP/IM/连接串 |
| DB `Password=` 配置债 | 见 `CONFIG-DEBT-password-files.md`（约 249 文件） |
| DrillAutoLogin | Core `App.config` 本地口令，提交前关闭 |
| 生产注入 | `LdapReader*` / `ImServiceToken` / `XmppDefaultLoginKey` |

## 6. 结论

| 门禁 | 状态 |
|------|------|
| 源码登录脱敏 | ✅ |
| 源码 LDAP/IM/XMPP 常量 | ✅ |
| 扫描 PASS | ✅ |
| Windows 日志实跑 | ✅ **已通过** |
