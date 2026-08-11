# VERIFY：项目 inventory（总规划 I / CI 缺口）

> 日期：2026-08-09  
> 脚本：`scripts/generate-inventory.py`  
> 产出：`docs/项目全景/inventory.csv` · `inventory-summary.md`

## 冻结点说明

总规划要求冻结提交 **`03a8957` / `帳房合併`**。  
**本机 git 对象库中不存在该 commit**（`git cat-file -t 03a8957` 失败）。  
本轮 inventory 基于工作树 **`ci/offline-deploy` @ 当前 HEAD**（含 docs/演练改动）。

拿到 `03a8957` 后请执行：

```bash
git fetch <remote> 03a8957
git checkout 03a8957 -- RollsMary
python3 scripts/generate-inventory.py
# 与当前 CSV diff
```

## 结果（当前工作树）

| 指标 | 值 |
|------|-----:|
| `*.csproj` 文件 | **135** |
| `RollsMary.sln` 工程引用 | **121**（与总规划「121 项目」对齐） |
| `RollsMary-Jenkins.sln` | **85** |
| 主 sln − Jenkins（CI 漏项） | **36**（与总规划 P1「漏 36」一致） |
| `RollsMary-wcf-Jenkins.sln` | 见 summary |

## 验收

| 项 | 状态 |
|----|------|
| inventory.csv 可机读 | ✅ |
| 121 / 85 / 36 数字可复现 | ✅ |
| 冻结点 03a8957 逐行对账 | ⏳ 缺对象 |

## 与总规划关系

- §6 P1「CI 漏 36 项目」：清单已落在 `inventory-summary.md`「Jenkins 未收录」。  
- §7 升级波次：TF 分布见 summary（大量 `v4.6` / 空 TF）。
