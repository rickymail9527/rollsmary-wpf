# 模拟：登录脊柱 ER / 依赖（逻辑）

```text
                    ┌──────────── mDomain ────────────┐
                    │                                 │
 mCompany ◄──── mCage                         (次要)
    │              │
    │              │
    ├──────── mCompanyLineGrp ◄──── HaveCounter 门禁
    │              ▲
    │              │ wLineGrp
    │         ┌────┴────┐
    │         │  mUsr   │──── wRoleCd ────► mRole ──── RowID
    │         │ wPass   │                      │
    │         │ FailCnt │                      ▼
    │         └────┬────┘              mRoleFunction (Status=A)
    │              │                         │
    │              │                         ▼
    │              │                   mFunction (Status=A,
    │              │                    ActionType=MENU,
    │              │                    Parent 树 ROOT)
    │              │
    ▼              ▼
 mSysTable(SYS)  eCompShift ──► mSettlePeriod
 COMPNO/CAGE…         │
        │             │
        ▼             ▼
   GetLoginInfo(-1)  业务日窗
        │
        ▼
   SUNERP.PitShift  (跨库，非 FK)
```

## 写入方向（登录成功）

```text
ProcessLogin 成功 → UPDATE mUsr SET wFailCnt=0, wLstLogin=GETDATE()
ProcessLogin 失败 → wFailCnt+1, wLstFailed
（ReadOnly 登录跳过 UPDATE）
```

## 默认值陷阱（结构恢复后仍空权限）

| 表.列 | 源控默认 | 有效登录/菜单需要 |
|-------|----------|-------------------|
| mFunction.wStatus | **N** | **A** |
| mRoleFunction.wStatus | **T** | **A** |
| mUsr.wStatus | （业务） | **ACTIVE** |
| mUsr.wDomain | `''` | 与界面域策略一致 |

## 同实例假设

`SUNERP.dbo.PitShift` 三部分名 → 默认 **同一 SQL 实例** 上两个库；  
跨实例需 linked server 改写（生产做法不在本文展开）。
