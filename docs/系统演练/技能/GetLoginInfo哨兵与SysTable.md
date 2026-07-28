# 技能：GetLoginInfo(-1) 哨兵与 mSysTable

> 证据：`spq.GetLoginInfo` + `LoginViewModel` 构造函数预加载。

## 为何这是「登录框都出不齐」的根

构造 `LoginViewModel` 时（**未点登录**）会调用：

```text
GetLoginInfo(-1, "", -1, "", "", DateTime.MinValue, "", 0, false, offline)
```

任一步抛错 → `AllowLogin=false` + **ConnectTimeOut** 文案 + 重连按钮。

## SP 在 `@pCompMainNo = -1` 时做什么

```sql
-- 伪代码：从 mSysTable 透视默认公司/厅柜
SELECT COMPNO, CAGECODEIN, COUNTER_NEED
FROM mSysTable
WHERE wType = 'SYS'
PIVOT (MAX(wValue) FOR wItemCode IN (COMPNO, CAGECODEIN, COUNTER_NEED))
```

然后用该 **COMPNO / CAGECODEIN** 去联：

- `mCompany`
- `mCage`
- 后续还涉及 `eCompShift`、币种、打印机参数、`mSysTable` 其它项等

## 空库时的连锁

| 缺什么 | 现象 |
|--------|------|
| `mSysTable` 无 `wType='SYS'` 的 COMPNO/CAGECODEIN | 哨兵无默认公司厅柜 |
| `mCompany` / `mCage` 无对应行 | 名称/时区空，后续 UI 怪 |
| `eCompShift` 空 | 业务日/班次空 → 列表过滤 E3 |
| 预加载其它：`GetSysTable` / `GetLookup` / `GetCompany_UserControl` | 任一 WCF 失败即整窗死 |

## VERIFY SQL（有库后跑）

```sql
-- 默认公司厅柜哨兵
SELECT wItemCode, wValue
FROM mSysTable
WHERE wType = 'SYS'
  AND wItemCode IN ('COMPNO','CAGECODEIN','COUNTER_NEED');

-- 公司 / 厅柜是否存在
DECLARE @c INT = (SELECT TRY_CAST(wValue AS INT) FROM mSysTable WHERE wType='SYS' AND wItemCode='COMPNO');
DECLARE @g VARCHAR(14) = (SELECT wValue FROM mSysTable WHERE wType='SYS' AND wItemCode='CAGECODEIN');
SELECT * FROM mCompany WHERE wCompNo = @c;
SELECT * FROM mCage WHERE wCompNo = @c AND wCageCodeIn = @g;

-- 班次（E3 温床）
SELECT TOP 20 * FROM eCompShift ORDER BY 1 DESC;
```

## 与「点登录」后的 GetLoginInfo 区别

| 调用 | 参数特征 | 目的 |
|------|----------|------|
| 启动哨兵 | CompMain=-1 | 灌默认上下文 |
| 登录成功后 | 真实 Comp/Cage + `wUsrRid` | 用户上下文、班次、权限前置 |

登录成功后还会拉 **RoleFunction**（在线或 Offline 两套 SP）— 菜单空见 `发现问题清单` P0-8。

## Agent 动作边界

- 只读分析 / 写 docs 诊断 SQL  
- 不要编造 COMPNO；以 `mSysTable` 与注释 exec（19/10/33…）对照  
- 空库连续两轮缺 SYS 哨兵 → 按 GOAL 停改代码，要数据恢复  
