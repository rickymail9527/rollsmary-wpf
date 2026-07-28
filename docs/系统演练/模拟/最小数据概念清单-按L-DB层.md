# 最小数据概念清单（按 L-DB 层 · 纯静态）

> **不是**可执行种子脚本，**不含**真实密码/客户/生产键。  
> 用途：恢复或造演示环境时知道 **每一层最少要有什么形状的数据**。  
> 密码算法见 `技能/密码哈希可复现.md`（Salt 从 resx 本地读，勿提交）。  
> **总对照（登录 vs 列表）：** [`登录最小集与列表最小集对照.md`](./登录最小集与列表最小集对照.md)  
> **空库时间线：** [`空库静态推演一页纸.md`](./空库静态推演一页纸.md)

---

## 0. 登录最小集 vs 列表最小集（索引）

| 集合 | 覆盖层 | 空行主码 |
|------|--------|----------|
| **登录最小集** | L-DB1 结构 + L-DB2～4（+3 哨兵，+5/6 建议） | E4 / 空菜单 |
| **列表最小集** | 登录集 + **L-DB7 业务事实**（按模块） | **E1** / E3 |

```text
L-DB1 结构就绪     → 结构就绪诊断.sql
L-DB2..4 能登有菜单 → 登录最小集
L-DB7 列表有行     → 列表最小集（eRoll / eIOU / eChip…）
```

---

## 总原则

```text
1) 先结构（表+fnUTC8Now+关键 SP）再数据
2) 键之间要对齐：Comp / Cage / LineGrp / RoleCd / RoleRid
3) 状态列按「有效值」写，不要靠源控 DEFAULT
4) SUNERP 与主库同实例（或可三部分名访问）
5) 演示数据用假工号/假代理，勿抄生产 PII
6) 干净环境默认业务行=0 → 列表空是 E1，不是系统「坏了」
```

---

## L-DB1 结构（非行数据）

| 对象 | 概念要求 |
|------|----------|
| 表 | mUsr, mCompany, mCage, mCompanyLineGrp, mSysTable, mRole, mFunction, mRoleFunction, eCompShift, mSettlePeriod, mChip, mCurrency, mLookUp… |
| 函数 | **dbo.fnUTC8Now** |
| SP | spa.ProcessLogin, spq.GetLoginInfo, spq.GetRoleFunctionList, spq.GetSysTable |
| 可选同实例 | 库 **SUNERP** + PitShift + fnShiftCurrEndDT |

---

## L-DB2 能登录（概念行）

### mCompany / mCage（至少 1 套）

| 字段概念 | 有效示例形状 |
|----------|----------------|
| wCompNo | 整数公司号（历史注释常见 10/19/33，**以你库为准**） |
| mCage.wCageCodeIn | 与公司关联的厅柜内码 |
| 状态 | 未终止 / Active 类 |

### mUsr（至少 1 人）

| 字段 | 概念要求 |
|------|----------|
| wUsrId | 登录工号 |
| wStatus | **ACTIVE** |
| wPass | **哈希**，非明文 |
| wFailCnt | **&lt; 99**，建议 0 |
| wTerminationDate | NULL 或未来（相对 fnUTC8Now） |
| wRoleCd | 非空，且 mRole 有对应 |
| wCompNo / wCageCodeIn | 与公司厅柜一致更佳 |
| wLineGrp | 空=跳过 Line 门禁；非空则必须有 LineGrp 配置 |
| wDomain | 与登录域策略一致；外网避免依赖 suncity-group LDAP |

### mCompanyLineGrp（若用户 wLineGrp 非空）

| 字段 | 概念要求 |
|------|----------|
| wLineGrp + wCompNo | 匹配用户与登录选的公司 |
| wExpireYearMth | **''**（未过期） |
| wHaveCounter | **1 或 -1**（0/-2 会登录被清） |

### mRole

| 字段 | 概念要求 |
|------|----------|
| wRoleCd | = mUsr.wRoleCd |
| RowID | 供 mRoleFunction.wRoleRid |
| wStatus | 有效（常见 A） |

---

## L-DB3 启动哨兵（GetLoginInfo -1）

### mSysTable（最少）

| wType | wItemCode | 概念 |
|-------|-----------|------|
| SYS | **COMPNO** | 默认主公司号（字符串数字） |
| SYS | **CAGECODEIN** | 默认厅柜 |
| SYS | **COUNTER_NEED** | 柜台需要与否 |

另：GetSysTable 还会拉 SYS / SYS_SMS / COMP_CTRL 一批；完全空则功能半残（P0-17）。

### 与 COMPNO/CAGE 对齐

- mCompany 存在该 CompNo  
- mCage 存在该 CageCodeIn  

### mChip / mCurrency / mLookUp

- 至少少量行，避免码/币下拉全空（非登录硬门禁，影响体验）

---

## L-DB4 有菜单

### mFunction（目录）

| 概念 | 要求 |
|------|------|
| 状态 | **wStatus = 'A'**（默认 N 不够） |
| 菜单节点 | **wActionType = 'MENU'** |
| 树根 | 存在 **wParentCd 指向可从 ROOT 走到的链**  
| 建议 | 至少：ROOT 下 1 个业务 MENU（如转码/某列表） |
| 动作行 | 另需 SEARCH/UPDATE/PRINT 等非 MENU，否则「有菜单按钮死」 |

### mRoleFunction（授权）

| 概念 | 要求 |
|------|------|
| wRoleRid | = mRole.RowID |
| wFunctionCd + wActionType | 与 mFunction 对上 |
| wStatus | **'A'**（默认 T 不够） |
| 范围 | 覆盖要出现的 MENU + 必要动作 |

### Offline

若走离线：镜像维护 **mFunction_Offline**，规则同 A/MENU。

---

## L-DB5 业务日窗（列表不因日期废）

### eCompShift（至少 1 行贴合登录上下文）

| 字段 | 概念 |
|------|------|
| wCompNo / wCageCodeIn | 与登录公司厅柜一致 |
| wLineGrp | 与 GetLoginInfo 使用的主线组策略一致（常空串或用户线组） |
| wDate / wShift | 业务日/班 |
| wStartDateTime | 非空（日窗计算用；注意 SP 取窗时写死 shift=1 的坑） |

### mSettlePeriod

| 字段 | 概念 |
|------|------|
| wCompNo | 匹配 |
| wStartDate–wEndDate | **覆盖** eCompShift.wDate 或「今天」 |
| wYear/wMonth | 组成 YearMth |

---

## L-DB6 SUNERP（GetLoginInfo 完整）

| 对象 | 概念 |
|------|------|
| 库存在 | 与主库同实例可 `SUNERP.dbo.*` |
| PitShift | 至少 1 行匹配 Comp/Cage，EndDT 满足 fnShiftCurrEndDT 条件 |
| fnShiftCurrEndDT | 函数存在且可执行 |

无此层：静态上 **启动/登录后上下文仍可能炸或残**（K5）。

---

## L-DB7 业务列表「非空」最小概念

### 转码（GetRollEnq）

| 需要 | 概念 |
|------|------|
| eRollTran + eRollTranDtl + eRollTranDtlRatio | 互相 FK/业务键对齐（TranNo/RowID） |
| Dtl 上 Comp/Cage/Agent/日期 | 落在 UI 将选的过滤内 |
| mAgent (+ Level 若用层级) | INNER 需要 |

### 借贷 OsList

| 需要 | 概念 |
|------|------|
| eSpecialIOUTran | wType='F'；类型 SO/IO/CIO/TSO；Status 等满足 SP |
| mAgent + Level | INNER |
| mLookup IOUSite Active | **站点码与单据 wSite 对上** |

### 借贷 RptMarker

| 需要 | 概念 |
|------|------|
| eIOUTran 和/或 eSpecialIOUTran | 按报表路径 |
| 同上代理/公司/截点日 | |

---

## L-DB8 附属（非登录脊柱）

| 库 | 何时需要 |
|----|----------|
| CRM | CRM 菜单/模块 |
| CRM_IM | IM |
| Operate / Acct | 对应模块 |

主登录 L4 **可不**先做 L-DB8。

---

## 推荐堆积顺序（概念）

```text
L-DB1 结构
  → L-DB3 哨兵 SYS + 公司厅柜
  → L-DB2 用户+角色+LineGrp
  → L-DB4 功能目录+授权（A/MENU/ROOT）
  → L-DB5 班次+期间
  → L-DB6 SUNERP 最小
  → L-DB7 选一条业务（转码或借贷）造事实
```

---

## 明确不做

- 不提供可提交的带 Salt 的现成哈希字面量  
- 不提供生产 Cage/客户/代理真实数据  
- 不替代 SSMS 上的 COUNT 验收  

有库后：用 `数据库分层就绪诊断.sql` 按层打勾。
