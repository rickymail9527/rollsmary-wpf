# ProcessLogin 状态机 · 一页纸（纯静态）

> 源：`spa.ProcessLogin.sql` · C#：`CoreInfo.ProcessLogin` 先 `AcsUtils.SHA1` 再调 SP  
> 详版：`ProcessLogin-SQL门禁推演.md` · 技能：`ProcessLogin门禁SQL.md`

---

## 入参（到 SP 时）

| 参数 | 已是什么 |
|------|----------|
| `@pUser` | 工号；若域 suncity-group 可能已被 LDAP 换成 EmployeeId |
| `@pPassword` | **哈希后** Base64(SHA1(UTF8(明文+Salt))) |
| `@pCompNo` | 登录选的公司 |
| `@pDomain` | 界面域 |

---

## 状态机

```text
                    ┌──────────────┐
                    │   进入 SP    │
                    └──────┬───────┘
                           ▼
         mUsr: ACTIVE ∧ 未到期(fnUTC8Now) ∧ FailCnt<99
                           │
              ┌────────────┴────────────┐
              │ 0 行                     │ ≥1 行
              ▼                          ▼
         失败空结果              取 wPass,wDomain,wLineGrp
         (像没这人)             (优先匹配 @pDomain 行)
                                         │
                          wLineGrp ≠ '' ？─┤
                           是│            │否
                             ▼            │
              mCompanyLineGrp 存在：        │
              同 LineGrp+Comp               │
              Expire=''                   │
              HaveCounter IN (1,-1)       │
                      否│    是│          │
                        ▼      └────┬─────┘
                 TRUNCATE #tmp      │
                 清空成「没用户」    ▼
                              wPass == @pPassword
                              （及域比较分支）
                                 │
                    ┌────────────┴────────────┐
                    │ 否                       │ 是
                    ▼                          ▼
              Success=N                  Success=Y
              FailCnt+1*                 FailCnt=0*
              空骨架行                   回 Role/Comp/Cage/Dept…
```

\* SQL 用户为 `RollsMaryUserReadOnly` / `RollexUserReadOnly` 时 **不 UPDATE**。

---

## 空库 / 错数据 · 必挂码

| 码 | 条件 | 现象像 |
|----|------|--------|
| L1 | mUsr 0 行或无 ACTIVE | 登录失败 |
| L2 | FailCnt≥99 | 像没用户 |
| L3 | TerminationDate 过期（相对 fnUTC8Now） | 像没用户 |
| L4 | 无 fnUTC8Now | SP/比较异常 |
| L5 | 有 LineGrp 但无 HaveCounter 1/-1 | 像没用户（TRUNCATE） |
| L6 | 明文或错 Salt 哈希 | 失败 + FailCnt↑ |
| L7 | 域 suncity-group + LDAP 失败/改错工号 | 查错人（C# 侧） |
| L8 | 只起 UI 不起 WCF | 根本进不了 SP |

---

## 与 GetLoginInfo 边界

| | ProcessLogin | GetLoginInfo |
|--|--------------|--------------|
| 验密 | ✅ | ❌ |
| 班次/SUNERP | ❌ | ✅ |
| 空 mUsr | 必挂 | 哨兵 -1 仍可跑 |

---

## 静态判决三问

```text
1) 请求有没有到 WCF/SP？（L8）
2) mUsr 行能否进 #tmp？（L1–L5）
3) 哈希是否等于 wPass？（L6）
```
