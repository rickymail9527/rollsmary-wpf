# VERIFY Windows P1 — SQL 有数

- 日期：2026-08-08
- 容器：rollsmary-sql（业务库已存在，无需 bak 重灌）
- 库：RollsMary, SUNERP, CRM, RollexAcct, RollsMary_Operate, RollsMary_Archive, RollsMary_Sync
- mUsr ACTIVE：5（admin / adminzu / admin43 / admin51 / admin95）
- mCompany：45
- ProcessLogin admin@Comp10：err=0 Msg=OK（演示密码已重置为可复现哈希，见本机 secret `~/.reasonix/secrets/demo-login.env`，**不入库**）

## 客户端连接提示

```
Data Source=82.197.68.57,1433
Initial Catalog=RollsMary
User ID=sa
Password=<drill sa，见 rollsmary-bak README / 本机 secret>
```

## 门禁

- [x] 业务库存在
- [x] 演示用户 ACTIVE
- [x] spa.ProcessLogin 成功
