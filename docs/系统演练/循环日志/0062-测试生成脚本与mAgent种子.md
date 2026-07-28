# 0062 · 代码内测试/生成脚本目录 + mAgent 最小种子

- 日期：2026-07-27  
- 触发：用户「自治 · 代码里有测试生成的脚本」  
- 约束：仅 `docs/**`；Docker sqlcmd 验证  

## 做了什么

1. 全仓分类 **Generate / spzCreate / test 写入 / OP CreateComp / zData Init / 脱敏**  
2. 纠正：`util.Generate*` 是 **SP 生成器**；`spzRunForTrainingOrDemo` 是 **脱敏**  
3. 抽出真正可灌 mAgent 的母本：**`util.spzCreateSysRec`**（+ CreateCompany STOREC 形态）  
4. 新增 `模拟/mAgent最小种子.sql` 与 `模拟/代码内测试与生成脚本目录.md`  
5. 编排器接入 mAgent 环；更新缺口矩阵 / 明白度 / STATE / GOAL  

## 验收预期

| 检查 | 期望 |
|------|------|
| mAgent COUNT | ≥ 1 + 公司数（STORE）+ DEMO |
| GetAgentList 首页 | 有行 |
| GetAgentSummary DEMO | 主档有；金额子块可 0 |
| eRoll / eIOU | 仍 0（未宣称业务 L5） |

## 未做

- 未调用完整 `EXEC util.spzCreateSysRec`（会与已有 mUsr/Chip 冲突）  
- 未灌 eRoll 试验 XML（下轮）  
- 未 L4 客户端  
