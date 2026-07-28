# 技能：ProcessLogin SQL 门禁（逐步判死）

> 证据：`DB-Source Control/RollsmaryDB/Stored Procedures/spa.ProcessLogin.sql`  
> C# 侧：`CoreInfo.ProcessLogin` 先把明文密码变成 `AcsUtils.SHA1(pPassword)` 再进 SP。

## 何时用

- 库已连通、WCF 已通，但 **登录失败 / 永远 ConnectTimeOut 以外的业务失败**  
- 手插用户登不上  
- 怀疑 **锁死、过期、LineGrp、域、哈希**

## 门禁顺序（严格按代码）

```text
1) mUsr 行能否进 #tmpLoginUser
2) LineGrp 是否被清空（HaveCounter）
3) 密码哈希是否等于 wPass（且域逻辑）
4) 成功清 FailCnt / 失败 +1
```

### 门禁 1 — 用户行过滤

```sql
-- 与 SP 等价的资格查询
SELECT wUsrId, wStatus, wFailCnt, wTerminationDate, wDomain, wLineGrp, wCompNo, wCageCodeIn,
       CASE WHEN wStatus = 'ACTIVE' THEN 1 ELSE 0 END AS ok_status,
       CASE WHEN ISNULL(wTerminationDate, '2099-12-31') >= dbo.fnUTC8Now() THEN 1 ELSE 0 END AS ok_term,
       CASE WHEN wFailCnt < 99 THEN 1 ELSE 0 END AS ok_fail
FROM dbo.mUsr
WHERE wUsrId = @pUser;   -- 你的工号
```

| 条件 | 失败现象 | 处理 |
|------|----------|------|
| `wStatus <> 'ACTIVE'` | 像没这人 | 改状态或换账号 |
| `wFailCnt >= 99` | 永远进不了 #tmp | 清 `wFailCnt`（有写权限时） |
| `wTerminationDate < fnUTC8Now()` | 同「无用户」 | 改日期或 NULL |
| 无行 | 同 | 恢复数据 / 插用户 |

**注意：** 时间比较用 **`dbo.fnUTC8Now()`**，不是随便 `GETDATE()` 心算；服务器时区与函数不一致时会出现「明明没过期却被踢」。

### 门禁 2 — LineGrp / HaveCounter

用户 `wLineGrp != ''` 时：

```sql
SELECT g.*
FROM mCompanyLineGrp g
WHERE g.wLineGrp = @userLineGrp
  AND g.wCompNo = @pCompNo          -- 登录界面选的公司
  AND g.wExpireYearMth = ''
  AND g.wHaveCounter IN (1, -1);
```

| wHaveCounter | 含义（SP 注释） |
|--------------|-----------------|
| **1** | 有 Counter，可登录 |
| **-1** | 无 Counter 但要登录并查 agent |
| **0** | 不需登录（佣金设定复制用）— **登录会被清掉** |
| **-2** | 属其他 line group — **登录会被清掉** |

COUNT=0 → SP **TRUNCATE #tmpLoginUser**，表现像密码错/无用户。

### 门禁 3 — 密码 + 域

C# 传入的是 **已哈希** 字符串：

```text
AcsUtils.SHA1(明文)
  → Lang.wSalt（Share.Resources.Lang.wSalt，长度 12）
  → Hash.ServiceProviderEnum.SHA1 + Salt → Encrypt
```

SP 逻辑要点：

- 从 #tmp 取 `wPass`、`wDomain`（优先匹配 `@pDomain` 的行）
- 若 `wPass != @pPassword` **且**（`wDomain != @pDomain` **或** 域空仍密码不等）→ 失败

| 坑 | 说明 |
|----|------|
| 明文插 `wPass` | 必败 |
| 用错 Salt（wSalt2 / AgentWeb / AppPassword） | 必败；**登录只用 `Lang.wSalt`** |
| 域账号逻辑 | 界面 Domain 与 `mUsr.wDomain` 不一致时，仍可能走失败分支 |
| 同工号多域行 | `ORDER BY CASE WHEN wDomain=@pDomain THEN 1 ELSE 0 END DESC` 优先本域 |

### 门禁 4 — 副作用

| 结果 | 写库（非 ReadOnly 登录） |
|------|--------------------------|
| 失败 | `wFailCnt+1`, `wLstFailed=GETDATE()` |
| 成功 | `wFailCnt=0`, `wLstLogin=GETDATE()` |
| SQL 用户是 `RollsMaryUserReadOnly` / `RollexUserReadOnly` | **不更新** FailCnt/LstLogin → 排障时状态「冻住」 |

## 一键诊断脚本

见：`模拟/登录门禁诊断.sql`

## 输出格式（给 VERIFY）

```text
G1 用户资格: ok_status/ok_term/ok_fail/行数 =
G2 LineGrp: wLineGrp=  HaveCounter行数=
G3 哈希: 是否与库中 wPass 等长/相等（不要贴明文密码）
G4 当前 wFailCnt=
主因: E4-资格 | E4-LineGrp | E4-哈希 | E4-锁死 | E2-组织
```
