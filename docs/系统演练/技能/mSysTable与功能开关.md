# 技能：mSysTable / COMP_CTRL 功能开关

> 证据：`spq.GetSysTable` · 启动 `InitSysInfo.GetSysTable` / `LoginViewModel.GetSysTable` · 全仓 SP `wItemCode='...'`

## 是什么

`mSysTable` = **运行时开关与参数表**（不是菜单权限）。  
菜单靠 RoleFunction；**按钮显隐、报表算法、同步 URL、公司组 ID** 大量读这张表。

## 启动加载范围

```sql
-- spq.GetSysTable
SELECT wItemCode, wDesc, wValue, wType, wCompNo, wLocationGrp
FROM mSysTable
WHERE wType IN ('SYS','SYS_SMS','COMP_CTRL')
  AND wItemCode NOT LIKE '%FILESERVER%';
```

→ 空库 / 无这三类 Type → 客户端 `StaticSysInfo.mSysTable` 空 → 大量 `Where(...).FirstOrDefault()` 得 null，**功能像「坏了」但登录成功**。

## 客户端读法（模式）

```text
SysInfo.mSysTable.Where(w => w.wItemCode == "XXX").Select(w => w.wValue).FirstOrDefault()
```

| ItemCode 例 | 作用印象 |
|-------------|----------|
| `COMPNO` / `CAGECODEIN` / `COUNTER_NEED` | 启动哨兵（见 GetLoginInfo 技能） |
| `IS_ENABLE_CRM` | 是否启用 CRM 相关 |
| `ACCESS_CODE` | 注册/访问码 |
| `DB_CONNECT` | 显示/记录库连接提示 |
| `SIGNAL_R_URL` | SignalR |
| `UPDATE_ENDPOINT` | 客户端更新地址（可按 LocationGrp） |
| `ALLOW_QR_SCAN` | 扫码（可按 Comp） |
| `COMPANY_GROUP_ID` / `COMPANY_GROUP` | 报表/月结高频 |
| `IS_SHOW_IOU_MARKER_M` | 借贷显示 |
| `SHR_MODE` | 股东模式（COMP_CTRL） |
| `IS_ENABLE_COMPGROUP_ROLLINGSHARE` | 转码分成算法开关 |
| `SYNC_CRM_URL` / `SYNC_CRM_KEY` | CRM 同步 |
| `CISCO_CLICK_TO_CALL_URL` | 电话前缀（带 Comp） |

SP 注释中高频 ItemCode 清单见：`清单/mSysTable-ItemCode频次.txt`（自动摘录）。

## 与 RoleFunction 的分工

| | RoleFunction | mSysTable |
|--|--------------|-----------|
| 控制 | 有没有菜单/动作 | 行为/算法/外部 URL |
| 空时 | 菜单空 | 功能半残、默认分支、空引用 |
| 恢复 | mFunction+mRoleFunction | **参数行数据**，结构不够 |

## 诊断

```sql
SELECT wType, COUNT(*) FROM mSysTable GROUP BY wType;
SELECT wItemCode, wValue, wType, wCompNo
FROM mSysTable
WHERE wType IN ('SYS','SYS_SMS','COMP_CTRL')
ORDER BY wType, wItemCode;

-- 哨兵三项
SELECT * FROM mSysTable
WHERE wItemCode IN ('COMPNO','CAGECODEIN','COUNTER_NEED','IS_ENABLE_CRM','COMPANY_GROUP_ID');
```

## 坑

| ID | 说明 |
|----|------|
| P1-20 | `GetSysTable` **故意排除** `FILESERVER%` — 文件路径类参数要别的 SP |
| P1-21 | 同一 ItemCode 可有 **多 CompNo / LocationGrp** — FirstOrDefault 取错行 |
| P2-16 | SP 内再查 mSysTable，与客户端缓存不一致时「改了库客户端仍旧」需重登 |

## 相关

- `技能/GetLoginInfo哨兵与SysTable.md`  
- `技能/RoleFunction菜单空.md`  
