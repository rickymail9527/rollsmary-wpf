# 技能：登入成功但菜单空（RoleFunction）

> 证据：`spq.GetRoleFunctionList` / `_Offline` · `MenuViewModel` · 表 `mUsr`/`mRole`/`mFunction`/`mRoleFunction`

## 现象

- 密码过了、主窗开了  
- **左侧/顶栏菜单无项**，或点功能 `Check_RoleFunction` 全 false  
- 不要当成 E4；属 **登后权限数据** 问题（常叠 E1）

## 调用链

```text
登录成功
  → LoginViewModel 填 LoginInfo.RoleFunctionList
       online : GetRoleFunctionList(wUserId)
       offline: GetRoleFunctionList_Offline(wUserId)
  → MenuViewModel
       过滤 wActionType == "MENU"
       从 parentCd == "ROOT" 递归建树
```

## SP 逻辑（在线 = 离线结构同，表不同）

```text
mUsr(wUsrId, ACTIVE) → wRoleCd
mRole(wRoleCd)       → RowID = @dRoleRid
mFunction (或 mFunction_Offline)  wStatus='A'
  JOIN mRoleFunction ON FunctionCd+ActionType+RoleRid
 WHERE mRoleFunction.wStatus = 'A'
   AND mUsr 再绑同一 RoleCd 且 ACTIVE
```

**关键陷阱：** SQL 写的是 `LEFT JOIN mRoleFunction`，但 `WHERE mrf.wStatus = 'A'`  
→ **实际等价 INNER JOIN**。角色无授权行 = **结果 0 行 = 空菜单**。

## 表与默认值陷阱

| 表 | 关键列 | 源控默认/注意 |
|----|--------|----------------|
| `mFunction` | `wStatus` | 默认常 **`N`**，菜单要 **`A`** |
| `mFunction` | `wActionType` | 菜单只要 **`MENU`**（还有 SEARCH/UPDATE/…） |
| `mFunction` | `wParentCd` | 树根为 **`ROOT`** |
| `mRoleFunction` | `wStatus` | 默认常 **`T`**，生效要 **`A`** |
| `mRoleFunction` | PK | `(wRoleRid, wFunctionCd, wActionType)` |
| `mFunction_Offline` | | Offline 模式只读这张，**有数在线表不够** |

## 诊断顺序

```sql
-- 1) 用户角色
SELECT wUsrId, wRoleCd, wStatus FROM mUsr WHERE wUsrId = @u;

-- 2) 角色主数据
SELECT RowID, wRoleCd, * FROM mRole WHERE wRoleCd = @role;

-- 3) 功能定义是否激活
SELECT COUNT(*) AS fn_A FROM mFunction WHERE wStatus = 'A';
SELECT COUNT(*) AS menu_A FROM mFunction WHERE wStatus = 'A' AND wActionType = 'MENU';
SELECT COUNT(*) AS root_children FROM mFunction
 WHERE wStatus='A' AND wActionType='MENU' AND wParentCd='ROOT';

-- 4) 角色授权
SELECT COUNT(*) AS rf_A FROM mRoleFunction
 WHERE wRoleRid = @roleRid AND wStatus = 'A';

-- 5) 等价于 SP 结果（在线）
EXEC spq.GetRoleFunctionList @pUsrId=@u, @pMsg OUTPUT;
-- 看返回行数；再数 ActionType=MENU
```

完整脚本：`模拟/菜单与班次诊断.sql`

## 根因 → 动作

| 观察 | 主因 | 动作 |
|------|------|------|
| mFunction 全 0 / 全 N | E1 权限主数据 | 恢复**含功能目录**的数据 |
| mFunction 有 MENU，mRoleFunction 0 | E1 未赋权 | 恢复角色授权或从有数库抄 mRoleFunction |
| mRoleFunction 有但 Status=T | 授权未激活 | 需 Status=A 的数据 |
| wRoleCd 在 mRole 无行 | 角色悬空 | 补 mRole |
| isOffline=true 但 offline 表空 | 走错模式 | 关 Offline 或恢复 offline 表 |
| SP 有 MENU，UI 仍空 | 客户端/缓存 | 查 MenuViewModel 是否用对列表；dll 名 |

## 不要做的事

- 不要为「空菜单」去改 ProcessLogin 密码逻辑  
- 不要只插一个 mUsr 就指望菜单出现  
- 结构源控里的表定义 **≠** 已填充的 MENU 树  

## 相关

- 一页纸：`模拟/RoleFunction-空菜单一页纸.md`  
- 概念数据：`模拟/最小数据概念清单-按L-DB层.md`（L-DB4）  
- 问题清单 P0-8、P2-11、0007 追加  
- Offline：`技能/GetLoginInfo哨兵与SysTable.md` 末节  
