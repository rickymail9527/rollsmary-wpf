# Master · 权限维护地图（纯静态）

> 程序集：`RollsMary.Master`  
> 承接：`RoleFunction-空菜单一页纸` · `技能/RoleFunction菜单空` · `登录最小集与列表最小集对照`  
> 环境：干净库 **mRole / mFunction / mRoleFunction / mUsr 行 = 0 或状态不对** → 菜单空 = **E1 / F***，不是 WCF 坏了。  
> 本册焦点：**配置侧**（谁改权限、改哪张表）；登录读侧见空菜单一页纸。

---

## 0. 总览：权限脊柱 vs 其它主数据

```text
权限脊柱（决定「能看见什么 / 能点什么」）
  mFunction     功能目录（MENU/SEARCH/UPDATE/…）
  mRole         角色
  mRoleFunction 角色×功能×动作 授权（Status=A 才生效）
  mUsr.wRoleCd  用户绑角色

登录读链（只读）
  GetRoleFunctionList(wUsrId) → LoginInfo.RoleFunctionList
  → MenuViewModel 滤 MENU · Check_RoleFunction 滤按钮

配置写链（Master UI）
  ROLELST → ROLEDTL 勾选矩阵 → spa.SetRole + spa.SetRoleFunction_ByList
  USRLST  → USRDTL  改 wRoleCd  → spa.SetUsr
  SYSTABLELST → mSysTable 开关（影响业务，不直接改菜单树）
```

| 层 | FunctionCd | 主 SP | 主事实 |
|----|------------|-------|--------|
| **角色列表** | **ROLELST** | **spq.GetRoleList** | **mRole** |
| **角色详情 / 授权矩阵** | **ROLEDTL** | GetRole_ByRowID · **GetRoleFunctionList_ByRoleCd** · **SetRole** · **SetRoleFunction_ByList** | mRole + **mRoleFunction** |
| 按功能看授权 | ROLEFUNCTIONITEM / ROLEACTIONITEM | GetFunction_ByFunctionCd · GetRoleFunctionList_ByFunctionCd | 同上 |
| **用户列表** | **USRLST** | **spq.GetUsrList** | **mUsr** |
| **用户详情** | **USRDTL** | GetUsr_ByRowID · **spa.SetUsr** | mUsr（含 wRoleCd） |
| 系统参数 | **SYSTABLELST** | GetSysTableLst · SetSysTable* | **mSysTable** |
| 公司 / 部门 / 设备… | COMPANYLST · DEPARTMENTLST · DEVICELST… | 各 Get/Set | mCompany / mDept…（非权限树） |

**鸡生蛋：** 打开 ROLELST 本身需要菜单上已有 `ROLELST`+`MENU`（及 VIEW）授权。干净库若只有「能登录的 mUsr」而无任何 RoleFunction → **连权限维护画面都进不去**，只能 SQL / 恢复包补数据。

---

## 1. 角色列表 ROLELST

### 1.1 链

```text
菜单 ROLELST
  → RoleLstViewModel
  → SearchPanel：名称 Text1
  → GetRoleLst → spq.GetRoleList（LineGrp / 分页）
  → 编辑 → ROLEDTL（EditRoleMessage RowId / I|U）
  → 「用户」→ USRLST（bData = RoleCd 预滤）
```

| 项 | 值 |
|----|-----|
| 空列表 | **E1**：mRole 0 行（结构在、数据无） |
| 过滤 | `pUserLineGrp = LoginInfo.wLineGrp` — 跨线角色看不见 |

### 1.2 与用户跳转

`UsrLstCommand` 打开 USRLST 并带入角色码，便于「这个角色有哪些人」。

---

## 2. 角色详情 ROLEDTL · 授权矩阵

### 2.1 加载

```text
GetRoleList_ByCompNo          → 克隆源角色下拉
pActionType=I：空 RoleResult，wStatus='A'
pActionType=U：GetRole_ByRowID → LoadRoleFunction(RoleRid, RoleCd)
  → GetRoleFunctionList_ByRoleCd
  → RoleUtil.GetFunctionItem：按 mFunction 树从 ROOT 展开
     列 = ActionType 集合（MENU / VIEW / SEARCH / UPDATE / …）
     勾选态 = mRoleFunction.wStatus（无行当 T）
```

**SP 要点（`GetRoleFunctionList_ByRoleCd`）：**

```text
FROM mFunction f  (wStatus='A')
LEFT JOIN (该 RoleRid 的 mRoleFunction 汇总) r
  ON FunctionCd + ActionType
→ 返回每行 wRoleStatus = ISNULL(r.wStatus,'T')
→ UI 矩阵 =「全功能目录 × 该角色已授/未授」
```

因此：**mFunction 无 A 行 → 矩阵空白**（F1），与「角色未授权」外观相同，先数 mFunction。

### 2.2 保存顺序

```text
Before_Save：
  RoleCd / Title 必填
  RoleCd 仅 ASCII
  停用(wStatus='T') 且 wUserCount>0 → 禁止
Before_Del：
  wUserCount>0 → 禁止删除

SaveData：
  1) spa.SetRole (I/U/D)  → mRole；I 可带 wCloneRoleRid
  2) 若有矩阵数据：
       spa.SetRoleFunction_ByList(XML)
         → 按 (RoleRid, FunctionCd, ActionType)  upsert mRoleFunction
         → wRoleStatus 写入 wStatus（A=勾选生效，T=未勾）
```

| 规则 | 含义 |
|------|------|
| 有用户不能停用角色 | UI `msgErrorRoleUserCount` |
| 有用户不能删角色 | `msgErrorRoleUserCountDel` |
| 新增可克隆 | 选 CloneRole → LoadRoleFunction 源矩阵再存 |
| RoleCd + LineGrp 唯一 | SetRole I 时冲突 ErrCode=1 |

### 2.3 子页 ROLEFUNCTIONITEM / ROLEACTIONITEM

- **ROLEFUNCTIONITEM**：某一 FunctionCd 下，跨角色看/改动作列（`GetRoleFunctionList_ByFunctionCd`）。  
- **ROLEACTIONITEM**：某一 FunctionCd + ActionType 的细项。  
二者最终仍写 **mRoleFunction**（`SetRoleFunction_ByList` / Model 变体）。

### 2.4 与登录读链对照

| 配置写 | 登录读 |
|--------|--------|
| mRoleFunction.wStatus=**A** | GetRoleFunctionList WHERE mrf.wStatus=**A** |
| mFunction.wStatus=**A** | 同上 JOIN mf.wStatus=**A** |
| ActionType=**MENU** 勾选 | MenuViewModel 只建菜单树 |
| ActionType=SEARCH/UPDATE… | Check_RoleFunction 按钮灰亮 |
| 用户 mUsr.wRoleCd = 角色 | 登录用 wUsrId → RoleCd → RoleRid |

**改完权限要重新登录**（或重新拉 RoleFunctionList），当前会话内存列表不会自动刷新。

---

## 3. 用户 USRLST / USRDTL

### 3.1 列表

```text
USRLST
  → GetUsrList（工号 / 登录名 / 角色 / 部门 / 状态）
  → 可从 ROLELST 带 RoleCd 预填
  → 详情 USRDTL
```

干净库 **mUsr 仅演示账号或 0 行** → 列表空 = E1（登录最小集另册）。

### 3.2 详情要点

| 字段 | 作用 |
|------|------|
| **wRoleCd** | 绑到 mRole；决定菜单 |
| wStatus | **ACTIVE** 才参与 GetRoleFunctionList |
| 密码 / ActionCode | 登录门禁；见密码哈希技能 |
| 改角色 | 可能要求 USRDTL+UPDATE 的 AuthStaffCard（源码特判） |

`spa.SetUsr`：I/U/D；与 ProcessLogin 用的 mUsr 同一张表。

### 3.3 配置闭环（有权限 UI 时）

```text
1. 保证 mFunction 目录已 A（通常来自恢复包，极少现场 SetFunction）
2. ROLEDTL 勾 MENU+业务动作 → Save
3. USRDTL 指到该 RoleCd，用户 ACTIVE
4. 重新登录 → 菜单出现
```

无 ROLELST 菜单时：**跳过 UI，直接 SQL/备份灌 mRoleFunction**。

---

## 4. 功能目录 mFunction（配置入口弱）

| 能力 | 说明 |
|------|------|
| **spa.SetFunction** | Data/WCF 有接口；Master **无** 独立 FUNCTIONLST 主屏（维护多靠脚本/恢复） |
| GetFunction_ByFunctionCd | 给角色矩阵列 ActionType 用 |
| GetFunctionByRoot | 按用户角色取 MENU 树（与登录菜单同源条件） |
| mFunction_Offline | Offline 客户端只读此表；在线灌数据不够 |

关键列（与空菜单技能一致）：

| 列 | 菜单需要 |
|----|----------|
| wStatus | **A**（默认常 N） |
| wActionType | **MENU** 进树；其它进按钮 |
| wParentCd | 子挂 **ROOT** 或父 FunctionCd |
| wDllName / wNamespace | 打开模块程序集 |
| wChk* | 刷卡 / ActionCode / IVR 等二次校验 |

---

## 5. 系统参数 SYSTABLELST

```text
SYSTABLELST → GetSysTableLst → mSysTable
  可按 Type / Desc / ItemCode / Value / IsEditByUser 过滤
```

**不替代 RoleFunction**，但开关常叠加「有菜单无行为」：

| ItemCode 例 | 影响 |
|-------------|------|
| IS_EASYBET_V2 | 码房 EastBet 新流 |
| SCMv3_API_URL | 外线回呼 |
| LDAP_* | 域登录 |
| 各类 API_URL | 外系统 |

干净库 0 行 mSysTable → 登录/业务大量默认空（见 GetLoginInfo 技能）。

---

## 6. Master 其它竖井（一览 · 非本册深挖）

| FunctionCd 族 | 用途 | 主表感 |
|---------------|------|--------|
| COMPANYLST / DTL | 公司 | mCompany |
| DEPARTMENTLST | 部门 | 部门主数据 |
| DEVICELST | 设备 | mDevice 类 |
| CURRENCY_RATE_LST | 汇率 | 汇率表 |
| INTEREST* | 利率 | 利率 |
| AGENTCATEGORY* | 代理类别 | 类别 |
| SHIFTAUTH* / SHIFTUSER* | 班次授权/用户 | 班次相关 |
| TEAMMEMBER* | 团队成员 | 团队 |
| EDITABLELOOKUP* | 可编辑字典 | LookUp |
| SYSSMS* / SPECIALSMS* | SMS 模板 | SMS |
| COUNTERROLLING | 账房转码入口（Master 内） | 见 SetRolling 文档 |
| MONITORPHOTO* | 监控照片 | — |
| SYSSUPPORTTOOLS | 运维工具 | — |

权限问题优先查 **ROLE*/USR***，不要先怀疑汇率/设备。

---

## 7. 干净环境必挂（配置侧 RF1–RF10 + 复用 F）

| 码 | 条件 | 现象 |
|----|------|------|
| **F1–F8** | 见空菜单一页纸 | 登后无菜单/按钮死 |
| **RF1** | mRole 0 行 | ROLELST 空；无法绑用户 |
| **RF2** | mFunction 0 或全 N | ROLEDTL 矩阵空；登录也空 |
| **RF3** | mRoleFunction 全 T / 0 | 有角色仍无菜单 |
| **RF4** | 用户 RoleCd 与 mRole 不一致 | 登录 0 授权行 |
| **RF5** | 用户非 ACTIVE | 被 SP 滤掉 |
| **RF6** | 改权限未重登 | 会话仍旧列表 |
| **RF7** | 无 ROLELST 授权 | 无法用 UI 修权限（鸡生蛋） |
| **RF8** | LineGrp 过滤看不到角色 | 跨线「角色丢失」 |
| **RF9** | 角色有用户仍试图停用/删除 | UI 拦截 |
| **RF10** | Offline 表未灌 | 离线客户端菜单空 |

```text
判决序：
  1) 能 ProcessLogin？ → 否：登录链（非本册）
  2) RoleFunctionList=0？ → F1–F6 / RF1–RF5；SQL 菜单诊断
  3) 能开 ROLELST？ → 否 RF7：只能 SQL/恢复包
  4) 矩阵空？ → RF2 mFunction 优先于「没勾选」
  5) 勾了仍无菜单？ → 是否 A、是否 MENU、是否重登 RF6
```

---

## 8. VERIFY（有库 · 结构/规模，非 L5）

```sql
-- 结构
SELECT OBJECT_ID('dbo.mRole'), OBJECT_ID('dbo.mFunction'),
       OBJECT_ID('dbo.mRoleFunction'), OBJECT_ID('dbo.mUsr'),
       OBJECT_ID('spq.GetRoleList'), OBJECT_ID('spa.SetRole'),
       OBJECT_ID('spa.SetRoleFunction_ByList'),
       OBJECT_ID('spq.GetRoleFunctionList');

-- 规模（干净库：角色/功能可 0；有恢复包则 Function 应很多）
SELECT 'mRole' k, COUNT(*) n FROM mRole
UNION ALL SELECT 'mFunction_A', COUNT(*) FROM mFunction WHERE wStatus='A'
UNION ALL SELECT 'mFunction_MENU_A', COUNT(*) FROM mFunction WHERE wStatus='A' AND wActionType='MENU'
UNION ALL SELECT 'mRoleFunction_A', COUNT(*) FROM mRoleFunction WHERE wStatus='A'
UNION ALL SELECT 'mUsr_ACTIVE', COUNT(*) FROM mUsr WHERE wStatus='ACTIVE';

-- 某用户菜单模拟：见 菜单与班次诊断.sql M1–M3
```

完整脚本：`模拟/菜单与班次诊断.sql`。

---

## 9. 源码锚点

| 项 | 路径 |
|----|------|
| 角色列表/详情 | `RollsMary.Master/ViewModel/RoleLstViewModel.cs` · `RoleDtlViewModel.cs` |
| 矩阵工具 | `…/Helpers/RoleUtil.cs` |
| 功能项/动作项 | `RoleFunctionItemViewModel` · `RoleActionItemViewModel` |
| 用户 | `UsrLstViewModel` · `UsrDtlViewModel` |
| 系统参数 | `SysTableLstViewModel` |
| Data 层 | `RollsMary.Data/Infos/Master/MasterInfo.cs` |
| SP | `spa.SetRole` · `spa.SetRoleFunction_ByList` · `spa.SetUsr` · `spa.SetFunction` · `spq.GetRoleList` · `spq.GetRoleFunctionList*` · `spq.GetFunctionByRoot` |
| 登录读 | `技能/RoleFunction菜单空.md` · `模拟/RoleFunction-空菜单一页纸.md` |
| FunctionCd 常量 | `ViewModelCode.ROLELST/ROLEDTL/USRLST/USRDTL/SYSTABLELST` |

---

## 10. 未展开

- SetRole 克隆 `wCloneRoleRid` 库内展开细节  
- RoleProg / RoleTarget 目标设定族  
- CRM.Master 权限（另一产品线）  
- mFunction 全量与 DLL 注册表对照  
- ~~Accounting 报表 FunctionCd 全表~~ → **[Accounting-报表FunctionCd地图.md](./Accounting-报表FunctionCd地图.md)**

---

## 11. STOP

- **菜单空先查 mFunction/mRoleFunction 状态，不要先重装客户端。**  
- **配置 UI 自己也要授权（RF7）。**  
- 干净库无主数据 = **E1 预期**；本册不宣称 L5。  
