# 自动循环第 1 轮 · 任务包 A：登录链C#深潜

工作目录：/root/rollsmary-wpf
当前加权完成度：78/100
停止条件见：docs/项目全景/LOOP-CRITERIA.md
你必须把本轮结果**落盘**，禁止只口头总结。

## 本轮硬目标
1. 完成任务包 **A**，主要产出：`docs/项目全景/modules/CoreInfo-ProcessLogin.md`（充实、有路径证据）
2. 同步更新相关主文档（01–10 中受影响的章节）
3. 更新 `docs/项目全景/PROGRESS.md`：
   - 刷新各阶段完成度 %
   - 更新 **加权工程完成度：N/100**（有理由；证据够才能上调；目标最终 100）
   - 记录本轮完成的任务包 A
4. 更新 `docs/项目全景/10-盲区与续写清单.md`：关闭本轮已解决的高优先级盲区
5. 若本轮后认为已达 100%，在 PROGRESS 写明质量门全部打勾

## 任务包内容（执行这个）

追踪 ProcessLogin 的 C# 端完整实现：
1. 读 RollsMary/RollsMary.Data 中 CoreInfo / ProcessLogin
2. 确认 SHA1/Lang.wSalt 调用
3. 读 AcsUtils.SHA1（或等价）实现
4. 域处理 GetSuncityCasinoEmployeeID 等
5. 输出 docs/项目全景/modules/CoreInfo-ProcessLogin.md
6. 回写 06-登录与权限链路.md 补证据

## 规则
- 简体中文；路径/符号原文
- 只写 docs/项目全景/**（可改 CHANGELOG 一行）
- 禁止改业务 .cs 源码
- 证据优先：结论后跟 `路径`
- 已授权写入：直接 write_file/edit_file，不要 ask
- 大量 bash/rg 枚举；关键文件 read_file

开始执行任务包 A。
