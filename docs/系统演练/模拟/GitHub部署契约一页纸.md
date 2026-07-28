# GitHub 部署契约一页纸（阶段 1 · D1）

> 状态：用户 **2026-07-28 接受默认**  
> 完整目标：`docs/plans/2026-07-28-GitHub自动化部署项目目标.md`  
> 口径：演练 SQL 结构/演示世界，**非** L4 / 生产 / IIS / WPF

---

## 1. 拍板记录（T0）

| 项 | 取值 |
|----|------|
| 部署对象 | **D1** Docker SQL + 演示种子 + e2e |
| 触发通道 | **G1** GitHub Actions + **G3** self-hosted runner（标签 `rollsmary-drill`） |
| 允许路径 | `.github/**` + `docs/**`；**禁止**业务/源控功能改动 |
| 环境 | 本机/可销毁 `rollsmary-sql`；禁止默认生产 |
| 宣称边界 | 与 `离线自治完成报告.md` 一致 |

---

## 2. 成功定义

| 级别 | 命令入口 | 成功 |
|------|----------|------|
| 快路径 | `bash docs/系统演练/工具/gha_offline_deploy.sh verify` | 收口脚本 OVERALL PASS |
| 默认部署 | `… gha_offline_deploy.sh seed-e2e` | `probes_ok=11/11`，进程 exit 0 |
| 仅探针 | `… e2e` | 同上（不重灌种子） |
| 全量结构 | `… full` | 结构脚本完成 + e2e 11/11（慢，手动选） |
| 失败注入 | `… fail-sql` | **必须** exit ≠ 0（A4） |

**绿 ≠ 产品上线。** 禁止据此宣称 L4 / bak 全量 / 正式 Set*。

---

## 3. 工作流

| 文件 | `.github/workflows/ci-offline-deploy.yml` |
|------|------------------------------------------|
| 触发 | `workflow_dispatch`（必选输入 `mode`）· `push`/`pull_request` 仅 path：`docs/系统演练/**`、`.github/workflows/ci-offline-deploy.yml` |
| Runner | `runs-on: [self-hosted, linux, rollsmary-drill]` |
| Jobs | `verify`（始终）· `deploy`（dispatch 或 push 到主路径；mode 默认 `seed-e2e`）· `fail-proof`（仅 dispatch 且 mode=`fail-sql`） |
| Artifact | `docs/系统演练/清单/gha-artifacts/run-*` 上传 |

push 上的 deploy job 默认 **`e2e`**（快），避免每次 PR 全量重灌；完整 `seed-e2e` / `full` 用手动 dispatch。

---

## 4. Secrets / 环境变量名表

| 名称 | 必填 | 说明 |
|------|------|------|
| `ROLLSMARY_SQL_PASSWORD` | 建议 | 覆盖演练 SA 密码；未设则工具默认本地演练值 |
| `ROLLSMARY_SQL_CONTAINER` | 否 | 默认 `rollsmary-sql` |
| `ROLLSMARY_SQL_USER` | 否 | 默认 `sa` |
| `ROLLSMARY_SQL_DB` | 否 | 默认 `RollsMary` |
| `ROLLSMARY_ROOT` | 否 | Actions 用 `GITHUB_WORKSPACE` |

**禁止**把生产密码写入 workflow 明文或提交到 git。  
当前工具默认密码仅用于**本机 Docker 演练**（历史文档已写）；CI 应通过 env/secret 覆盖。

---

## 5. Runner 前提

1. 机器可 `docker` 且容器 `rollsmary-sql` 已 `Up`  
2. 已注册 GitHub Actions runner，标签含 **`self-hosted` `linux` `rollsmary-drill`**  
3. 能 checkout 本仓；Python3 + bash  
4. 安装步骤见 `模拟/GitHub-Runner安装一页纸.md`

**无 runner 时：** 本地仍可用同一 `gha_offline_deploy.sh` dry-run；GitHub 上 job 会 **Queued** 直到 runner 上线。

---

## 6. 验收映射（A1–A8）

| ID | 契约对应 |
|----|----------|
| A1 | workflow 文件存在 |
| A2 | `workflow_dispatch` |
| A3 | `seed-e2e`/`e2e` → 11/11 |
| A4 | `fail-sql` job 失败 |
| A5 | secret 名表；无新生产密码进仓 |
| A6 | 仅 `.github` + `docs` |
| A7 | 本页 + 目标文档边界 |
| A8 | plans 关闭段 / 清单证据 |

---

## 7. 非范围（再次声明）

WPF/WCF/IIS 发布 · 生产 bak · 账房合并 · 修改 `RollsMary/` 业务逻辑 · fractal 替代本脚本链
