# 双智能体协作目标

保持 `docs/项目全景` **严格 100%**（`scripts/check-loop-gates.py` 必须 `pass: true`）。

若门检失败：编排器拆任务，执行器补 modules / PROGRESS 阶段表 / 证据，禁止虚高分数。  
若门检已通过：检查 README 读序与 modules 索引是否完整，小修后 `done`。

约束：
- 只写 `docs/项目全景/**`（必要时一行 CHANGELOG）
- 不改业务 `.cs` 除非目标明确要求
- 简体中文 + 路径证据
