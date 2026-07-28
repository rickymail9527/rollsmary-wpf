# RoleFunction 空菜单 · 一页纸（纯静态）

> 源：`spq.GetRoleFunctionList` / `_Offline` · `MenuViewModel`  
> 详：`技能/RoleFunction菜单空.md` · **配置侧** → [`Master-权限维护地图.md`](./Master-权限维护地图.md)

---

## 调用位置

```text
登录成功
  → GetRoleFunctionList(wUserId)   // 或 Offline
  → LoginInfo.RoleFunctionList
  → MenuViewModel
       只保留 wActionType == "MENU"
       从 parentCd == "ROOT" 递归建树
```

按钮灰掉：另查 **非 MENU** 动作（SEARCH/UPDATE/PRINT…）+ `Check_RoleFunction`。

---

## SP 实质（LEFT 变 INNER）

```text
mUsr (ACTIVE) → wRoleCd
mRole (wRoleCd) → RowID = @dRoleRid
mFunction  wStatus='A'
  JOIN mRoleFunction
    ON FunctionCd + ActionType + RoleRid
 WHERE mRoleFunction.wStatus = 'A'
   AND mUsr 再绑同 Role 且 ACTIVE
```

`LEFT JOIN mRoleFunction` + `WHERE mrf.wStatus='A'` ⇒ **无授权行 = 0 行**。

---

## 默认值陷阱（仅结构恢复）

| 表.列 | 源控默认 | 菜单需要 |
|-------|----------|----------|
| mFunction.wStatus | **N** | **A** |
| mFunction.wActionType | — | 至少有 **MENU** |
| mFunction.wParentCd | `''` | 树从 **ROOT** 长出子节点 |
| mRoleFunction.wStatus | **T** | **A** |
| mRole / mUsr.wRoleCd | — | 能对上 |

---

## 空菜单判决树（静态）

```text
RoleFunctionList 总行数 = 0？
  是 → mUsr.wRoleCd 空/错？ mRole 无行？
       mFunction 无 Status=A？
       mRoleFunction 无 Status=A 给该 RoleRid？
       Offline 模式却用了空的 mFunction_Offline？
  否 → 有行但 MENU 过滤后 = 0？
         （只有 SEARCH/UPDATE…）
       → 有 MENU 但 ROOT 下无子？
         （ParentCd 链断）
       → 有菜单树但点不开？
         → 非 MENU 动作缺失（按钮）或 mSysTable 开关
```

---

## 必挂码 F1–F8

| 码 | 条件 | 结果 |
|----|------|------|
| F1 | mFunction 全 N / 0 行 A | 空菜单 |
| F2 | mRoleFunction 全 T / 0 行 A | 空菜单 |
| F3 | wRoleCd 对不上 mRole | 空菜单 |
| F4 | 有授权无 MENU 类型 | 「有权限无菜单」 |
| F5 | MENU 无 ROOT 子树 | 空白树 |
| F6 | isOffline + Offline 表空 | 空菜单 |
| F7 | 有 MENU 无 SEARCH 等 | 菜单在、查询按钮死 |
| F8 | WCF 未取到列表 | 像 F1（先查环境） |

---

## 与登录边界

```text
ProcessLogin Success 只保证用户骨架
菜单 = 另一套主数据（Function 目录 + 角色授权）
有 mUsr ≠ 有菜单
```
