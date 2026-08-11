# 100% 停止条件（严格 · 机器可判定）

「100%」= **工程可定位理解**，不是 1.3 万文件逐行读完。  
**禁止**加权分虚高：阶段表任一项 &lt;100 时，加权分不得写成 100。

判定脚本：`scripts/check-loop-gates.py`（exit 0=通过，1=未通过）。

---

## 硬门（全部必须为真）

### G1. 阶段表 P1–P6 全部 = 100%
`PROGRESS.md` 中「总体进度」表格，下列行第三列必须为 `100%`：

| 行键（行名包含即可） | 要求 |
|----------------------|------|
| P1 | 100% |
| P2 | 100% |
| P3 | 100% |
| P4 | 100% |
| P5 | 100% |
| P6 | 100% |

P0 也必须 100%。

### G2. 加权分一致
- 存在行：`加权工程完成度：100/100`
- **且** G1 全部满足（否则加权 100 视为作弊，门失败）
- **且** 不得在理由中同时写「待深潜 / 待补 / 收口中」作为未完成项

### G3. 必出 modules（存在且 ≥ 800 字节、≥ 40 行）
- `modules/CoreInfo-ProcessLogin.md`
- `modules/WCF-契约地图.md`
- `modules/DB-项目对比.md`
- `modules/SignalR-IM-深潜.md`
- `modules/Rolling.md`
- `modules/Master.md`
- `modules/Settlement.md`
- `modules/Accounting.md`
- `modules/Marker.md`
- `modules/Poker.md`

### G4. 主文档 01–10 存在且非空（≥ 1KB，01–09 例外：09 可 ≥500B）
`01`…`10` 对应文件均存在。

### G5. 证据与禁词
- 每个必出 module 至少含 8 处路径样式证据（`RollsMary/` 或 `.cs` / `.sql`）
- `PROGRESS.md` 质量门自检中，与 100% 相关的项须为 `[x]`，不得勾选后仍写「待深潜」矛盾句

### G6. 状态机
`LOOP-STATE.json` 仅在 G1–G5 全过时才允许 `status=completed` 且 `score=100`。  
脚本在通过前会把任何虚高的 `score:100` 纠正为根据阶段表计算的诚实分。

---

## 诚实分计算公式（脚本用）

```
honest_score = min(P1, P2, P3, P4, P5, P6)
# 若缺表项 → 0
# 加权行若 > honest_score → 门失败（虚高）
```

停止条件：`honest_score == 100` 且 G3–G5 通过。

---

## 仍不算 100 的情况（明确排除）

- 只有 modules 齐、加权写 100，但 P6=70
- Marker/Poker 未出 modules
- 理由里写「待深潜」却标 100
- 循环脚本只检查文件大小不检查阶段表
