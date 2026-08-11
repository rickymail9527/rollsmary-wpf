# 模拟：ProcessLogin SQL 门禁推演（无库也能读懂）

## 输入

| 符号 | 来源 |
|------|------|
| `@pUser` | 登录框工号 |
| `@pPassword` | **已是** C# `AcsUtils.SHA1(明文)` 后的串 |
| `@pCompNo` | 界面公司 |
| `@pDomain` | 界面域 |

## 状态机

```text
                    ┌─────────────┐
                    │  开始登录    │
                    └──────┬──────┘
                           ▼
              选 mUsr: ACTIVE + 未到期 + FailCnt<99
                           │
              ┌────────────┴────────────┐
              │ 0 行                     │ ≥1 行
              ▼                          ▼
         失败空结果              取 wPass/wDomain/wLineGrp
                                         │
                          wLineGrp 非空？──┤
                           是│           │否
                             ▼           │
                   HaveCounter∈{1,-1}    │
                   且 Comp 匹配？        │
                      否│  是│           │
                        ▼    └─────┬─────┘
                   清空#tmp        │
                   等同无用户       ▼
                              wPass == @pPassword
                              （域条件见 SP）
                                 │
                          否─────┴─────是
                          ▼            ▼
                    FailCnt+1     FailCnt=0
                    Success=N     Success=Y
                                  返回角色/公司/厅柜…
```

## 空库推演（E1）

| 步 | 结果 |
|----|------|
| mUsr COUNT=0 | 永远 0 行 → 登录失败 |
| 仅有结构无 SYS 哨兵 | 可能 **点登录前** 已 AllowLogin=false |
| 有用户无 LineGrp 配置 | 门禁 2 清空 |
| 有用户明文密码 | 门禁 3 失败并抬 FailCnt |

## 与客户端文案映射

| 用户看到 | 更可能门禁 |
|----------|------------|
| ConnectTimeOut / 重连 | WCF/预加载（未进 SP） |
| 登录失败（业务） | G1–G3 |
| 几次后彻底废 | FailCnt→99 |
| 登入成功菜单空 | RoleFunction / SysParam（已出 SP） |

## 相关文件

- 技能：`技能/ProcessLogin门禁SQL.md`
- SQL：`模拟/登录门禁诊断.sql`
- SP：`spa.ProcessLogin.sql`
