# 技能：多库连接与 SUNERP / CRM 依赖

> 证据：`RollsMary.Wcf/DbConfig*.config` · DataContext 多 ConnectionString · `GetLoginInfo` 内 `SUNERP.dbo.*`

## 核心结论

**「只恢复一个 RollsMary 库」不足以支撑全客户端。**  
登录主路径以 RollsMary 为主，但 **GetLoginInfo 已三部分名引用 SUNERP**；模块更深。

## 配置里出现的 Catalog（抽样）

| Catalog | 典型 connection name 片段 | 用途印象 |
|---------|---------------------------|----------|
| **RollsMary** / Rollsmary | RollsMaryConnectionString | 主库：登录、权限、大量业务 |
| **SUNERP** | SUNERPConnectionString / Rpt / Warehouse | 场面班次、Rolling、部分报表 |
| **CRM** | CRMConnectionString | CRM 模块 / CRM.Wcf |
| **RollexAcct** / Rollex_Acct | RollexAcctConnectionString | 会计 |
| **Rollex_Operate** / RollsMary_Operate | Operate | 营运扩展 |
| **RollsMary_Doc** | Doc | 文档 |
| **cisco_ivr** | cisco_ivr | IVR |
| **SUNERP_Warehouse** | Warehouse | 仓 |

同一 `DbConfigForAll*.config` 里 **Data Source 可指向多台主机**（例如主库一台、CRM 另一台）→ E0 要按**串名**逐个通，不是 ping 一台就算完。

## 登录链上的跨库（硬）

`spq.GetLoginInfo`：

```sql
FROM SUNERP.dbo.PitShift ps
WHERE ... AND ps.EndDT = SUNERP.dbo.fnShiftCurrEndDT()
```

| 失败模式 | 表现 |
|----------|------|
| 无数据库 SUNERP | SP 错 / 登录后上下文缺 PlaceDate |
| 无同名实例访问权 | 同上 |
| 有库无 PitShift / 函数 | 场面日空 → E3 温床 |

## DataContext 侧

| Context 属性 | 库 |
|--------------|-----|
| 多数 `*DataContext` | RollsMaryConnectionString |
| `Poker` / `Report_SUNERP` / `Rolling_SUNERP` | **SUNERP** |
| `CRM` / `CRMWebApi` | **CRMConnectionString** |
| `ReportAccount` | RollexAcct |

## 客户端 endpoint 与库是两层

```text
Core → EndPointAddress → RollsMary.Wcf → DbConfig(多串)
     → CRM_EndPointAddress → CRM.Wcf → 自有 DbConfig
     → IM_EndPointAddress → IM.WebAPI
```

只改 Core 的 Wcf 地址、不改 CRM.Wcf 库串 → **主登录好、CRM 菜单进仍炸**。

## 最小 vs 完整

| 目标 | 库最低集 |
|------|----------|
| L4 登录 + 非空菜单 | RollsMary **有数据**（mUsr+Function+RoleFunction+…） |
| GetLoginInfo 完整无跨库错 | + **SUNERP**（至少 PitShift + fnShiftCurrEndDT） |
| 业务列表有日窗 | + eCompShift + mSettlePeriod（在 RollsMary） |
| CRM 模块 | + CRM 库 + CRM.Wcf |
| 会计/营运 | + RollexAcct / Operate |

## 诊断

```sql
-- 在「当前连上的」库
SELECT DB_NAME(), @@SERVERNAME;

-- 跨库探测
BEGIN TRY SELECT DB_ID('SUNERP') AS sunerp_id, DB_ID('CRM') AS crm_id; END TRY
BEGIN CATCH SELECT ERROR_MESSAGE() err; END CATCH

BEGIN TRY SELECT TOP 1 * FROM SUNERP.dbo.PitShift; END TRY
BEGIN CATCH SELECT ERROR_MESSAGE() AS pitshift_err; END CATCH
```

工具：`工具/抽取多库连接名.sh` → `清单/多库连接名-*.tsv`  
SQL：`模拟/菜单与班次诊断.sql` 含 SUNERP 段。

## 开工建议（solo）

1. 先保证 **RollsMary** 单库登录 + 菜单（见 RoleFunction 技能）  
2. 若 GetLoginInfo 报 SUNERP：同 SQL 实例恢复/附加 **SUNERP** 或修 linked server  
3. 不要把所有 Catalog 指到空库却期望「有一个通就行」  
4. 配置只改本机，**勿把真实密码 commit 回仓库**

## 相关

- `技能/编译与IIS运行时.md`  
- `技能/班次eCompShift与E3.md`  
- 问题清单 P2-1、0007 追加  
