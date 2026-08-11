# GetLoginInfo：表级字典 + 空库必挂（纯静态）

> 源：`DB-Source Control/RollsmaryDB/Stored Procedures/spq.GetLoginInfo.sql`（~554 行）  
> 调用方：登录窗构造 `GetLoginInfo(-1,…)`；登录成功后再带真实 Comp/Cage/UsrRid。

---

## 1. 参数

| 参数 | 哨兵启动 | 登录后 |
|------|----------|--------|
| `@pCompMainNo` | **-1** | 主公司 |
| `@pCageMainCodeIn` | `''` | 主厅柜 |
| `@pCompNo` | **-1** | 作业公司 |
| `@pCageCodeIn` | `''` | 作业厅柜 |
| `@pLineGrp` | `''` | 用户线组 |
| `@pAdj_Date` / `@pAdj_Shift` | 常 null | 可调班 |
| `@pUsrRid` | 0 | 用户 RowID |

注释 exec 样例：`docs/注释账本/样例键.md`。

---

## 2. 执行阶段（静态顺序）

```text
S0  入参拷贝到 @s*
S1  若 @pUsrRid<>0：mUsr + mRole + mDepartment；eTeamMembers+mTeam
S2  若 @pCompMainNo = -1：mSysTable 透视 COMPNO/CAGECODEIN/COUNTER_NEED
S3  mCompany + mCage（主公司/主厅柜名、时区）
S4  mChip 拼可用码列表；mCage 计数；mCurrency 计数
S5  mCompany + mCurrency + mCage + mLookUp(COUNTRY) → 作业公司上下文
S6  eCompShift TOP1（或 Adj）+ mSettlePeriod → 业务日/班/年月
S7  eCompShift wShift=1 → DateStart/End 窗
S8  SUNERP.dbo.PitShift + fnShiftCurrEndDT → PlaceDate   ★跨库
S9  mSysTable 再透视：打印行、ROLL_VER、DATA_MODE、NEED_SYNC、ACCESS_CODE…
S10 mCompany 月结相关；mSysTable PRINTER；线组名 mCompanyLineGrp
S11 eRemoteOperation COUNT（写死 wCompNo=10 一段）
S12 SELECT 单行大结果集返回客户端
```

---

## 3. 表级数据字典

| 表/对象 | 库 | 阶段 | 读什么 | 空时静态结果 |
|---------|-----|------|--------|--------------|
| **mSysTable** | RM | S2,S9,S10 | SYS 哨兵；PRINTER；同步/版本/ACCESS | 无默认 Comp/Cage；多数字段默认空/N |
| **mCompany** | RM | S3,S5,S10 | 名、币、Location、CageCount、NotForRolling… | 公司名为空，UI 厅柜/公司怪 |
| **mCage** | RM | S3,S4,S5 | 厅柜名/码 | 厅柜下拉空 |
| **mCurrency** | RM | S5 | 币种中英文 | 币名空 |
| **mLookUp** | RM | S5 | wType=COUNTRY | Location 名回退默认「澳門」等 |
| **mChip** | RM | S4 | 可用 Chip 列表字符串 | 码种列表空 |
| **mUsr** | RM | S1 | 仅 UsrRid≠0 | 哨兵启动可跳过 |
| **mRole** | RM | S1 | 角色标题等 | 同上 |
| **mDepartment** | RM | S1 | 部门 | 同上 |
| **eTeamMembers**+**mTeam** | RM | S1 | 用户所属组 | 无组信息 |
| **eCompShift** | RM | S6,S7 | 业务日/班/StartDateTime | **InputDate 空 → 下游列表日窗废** |
| **mSettlePeriod** | RM | S6 | YearMth/Period | 年月空 |
| **mCompanyLineGrp** | RM | S10 | 线组公司显示名、扩展线组 | 线组显示空 |
| **eRemoteOperation** | RM | S11 | 远程转码计数（Comp=10） | 计数 0 |
| **PitShift** | **SUNERP** | S8 | 场面日 | 查询失败或 PlaceDate 空 |
| **fnShiftCurrEndDT** | **SUNERP** | S8 | 当前截更点 | 函数不存在则炸 |

RM = RollsMary 主库。

---

## 4. 输出字段（客户端最吃的）

静态从最终 `SELECT` 可见（节选）：

| 输出列 | 主要来源 |
|--------|----------|
| wCompMainNo / 名 / CageMain* | S2–S3 |
| wCompNo / Cage* / Location / Curr* | S5 |
| wCurrCodeAvailable / wChipCodeAvailable | mCurrency / mChip 拼接 |
| wUser* / wRoleCd | S1（有 UsrRid 时） |
| **wInputDate / wInputShift** | eCompShift |
| **wDateStartTime / wDateEndTime** | eCompShift shift=1 |
| wPeriodCodeIn / wYearMth | mSettlePeriod |
| **wPlaceDate** | SUNERP PitShift |
| wNeedSync / wDataMode / wRollVer / 打印机* | mSysTable |
| wNeedCounter | SYS COUNTER_NEED 等 |

---

## 5. 空库 / 仅结构 — 必挂清单（推演）

假设：表在、行全 0，SUNERP 不存在。

| # | 条件 | 静态后果 | 客户端更像 |
|---|------|----------|------------|
| K1 | mSysTable 无 COMPNO/CAGECODEIN | S2 无主公司 | 启动上下文烂；厅柜选不了 |
| K2 | mCompany/mCage 0 行 | 名全空 | UI 空白下拉 |
| K3 | eCompShift 0 行 | InputDate/窗空 | 登录后列表按日过滤全空（E3） |
| K4 | mSettlePeriod 0 | YearMth 空 | 报表/按月查询空 |
| K5 | **无库 SUNERP** | S8 异常 | GetLoginInfo 失败 → **ConnectTimeOut / AllowLogin=false** |
| K6 | 有 SUNERP 无 PitShift 行 | PlaceDate 空 | 部分场面逻辑偏，未必整窗死 |
| K7 | mChip 0 | 码列表空 | 转码/码相关 UI 弱 |
| K8 | 仅结构无数据 | 整链「能跑 SP 但上下文无业务意义」 | 假活 |

**注意：** 哨兵 `GetLoginInfo(-1)` **不依赖 mUsr 有行**；  
所以「有用户仍启动失败」常是 **K1/K5/WCF**，不是密码。

---

## 6. 与 ProcessLogin 分工（静态）

| | ProcessLogin | GetLoginInfo |
|--|--------------|--------------|
| 目的 | 验密 + 回用户骨架 | 灌会话上下文 |
| 核心表 | mUsr, LineGrp | 公司/厅柜/班次/Sys/SUNERP |
| 空 mUsr | 登录失败 | 哨兵仍可能执行 |
| 空 eCompShift | 仍可能登成功 | 上下文缺日 → 列表 E3 |

---

## 7. 一页判决

```text
启动即挂 → 先查 WCF，再静态对 K1/K5
能点登录、登后列表空 → K3/K4 + 业务表（见 GetRollEnq 文）
只恢复 RollsMary 结构 → 仍可能死在 K5
```
