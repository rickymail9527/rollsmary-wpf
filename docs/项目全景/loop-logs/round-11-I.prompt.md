# 自动循环第 11 轮 · 任务包 I：ACCESS_CODE与离线登录

工作目录：/root/rollsmary-wpf
当前加权完成度：100/100
停止条件见：docs/项目全景/LOOP-CRITERIA.md
你必须把本轮结果**落盘**，禁止只口头总结。

## 严格评分约束（硬）
- 必须维护 PROGRESS.md「总体进度」表：P1–P6 每行第三列为真实 %
- **禁止虚高**：若任一 Pi&lt;100，加权工程完成度不得写 100/100
- 诚实分 = min(P1..P6)；加权分必须 ≤ 诚实分；目标两者都到 100
- 未完成必须写清缺口；完成才可把对应 Pi 调到 100
- 必出 modules 含 Marker.md / Poker.md（≥800B、≥40行、≥8处路径证据）
- 停止条件见 LOOP-CRITERIA.md；由 scripts/check-loop-gates.py 机器判定


## 本轮硬目标
1. 完成任务包 **I**，主要产出：`docs/项目全景/modules/AccessCode-Offline.md`（充实、有路径证据）
2. 同步更新相关主文档（01–10 中受影响的章节）
3. 更新 `docs/项目全景/PROGRESS.md`：
   - 刷新各阶段完成度 %
   - 更新 **加权工程完成度：N/100**（有理由；证据够才能上调；目标最终 100）
   - 记录本轮完成的任务包 I
4. 更新 `docs/项目全景/10-盲区与续写清单.md`：关闭本轮已解决的高优先级盲区
5. 若本轮后认为已达 100%，在 PROGRESS 写明质量门全部打勾

## 任务包内容（执行这个）

ACCESS_CODE 与离线登录深潜：
1. rg ACCESS_CODE / Offline / mDomain / wGUID 于 RollsMary.Data / RollsMary.Wcf / RollsMary.Core
2. 梳理 ACCESS_CODE 生成/校验 SP 与 WCF 接口（含失败码）
3. 离线登录模式实现（搜索 Offline 相关类与本地缓存）
4. mDomain 与 AD/LDAP 映射（含 wGUID 注释段）
5. 输出 docs/项目全景/modules/AccessCode-Offline.md（≥40行/≥8路径证据）
6. 回写 06-登录与权限链路.md 与 10-盲区清单关闭对应 3 项

## 规则
- 简体中文；路径/符号原文
- 只写 docs/项目全景/**（可改 CHANGELOG 一行）
- 禁止改业务 .cs 源码
- 证据优先：结论后跟 `路径`
- 已授权写入：直接 write_file/edit_file，不要 ask
- 大量 bash/rg 枚举；关键文件 read_file

开始执行任务包 I。
