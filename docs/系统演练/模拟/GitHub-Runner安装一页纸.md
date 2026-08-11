# GitHub Self-hosted Runner 安装一页纸（rollsmary-drill）

> 阶段 1 需要 runner 才能在 GitHub UI 上真正变绿。  
> 本机探测（2026-07-28）：**尚未**注册 `actions.runner` / `/root/actions-runner`。

---

## 1. 前置

| 项 | 要求 |
|----|------|
| 仓库权限 | 目标仓 Settings → Actions → Runners 可添加 |
| 系统 | Linux x64（本演练环境） |
| Docker | `docker ps` 可见 `rollsmary-sql` Running |
| 工具 | `python3`、`bash`、`git` |

启动演练库（若未起）：

```bash
docker start rollsmary-sql
# 或首次：
# docker run -d --name rollsmary-sql \
#   -e 'ACCEPT_EULA=Y' -e 'MSSQL_SA_PASSWORD=RollsMary_Str0ng!' \
#   -e 'MSSQL_PID=Developer' -p 1433:1433 --memory=8g \
#   mcr.microsoft.com/mssql/server:2022-latest
```

---

## 2. 注册（需在 GitHub UI 取 token）

1. 打开仓库 **Settings → Actions → Runners → New self-hosted runner**  
2. 选 Linux x64，按页面命令下载并配置（示例目录 `/opt/actions-runner` 或 `$HOME/actions-runner`）  
3. `./config.sh` 时标签增加：`rollsmary-drill`（另会有 `self-hosted` `Linux` `X64`）  
4. `./run.sh` 或安装为服务：`sudo ./svc.sh install && sudo ./svc.sh start`

验证：

```bash
# runner 进程
pgrep -af Runner.Listener || true
# SQL
docker inspect -f '{{.State.Running}}' rollsmary-sql
```

GitHub → Runners 页应显示 **Idle**。

---

## 3. Secrets（可选但建议）

Repository **Settings → Secrets and variables → Actions**：

| Secret | 示例用途 |
|--------|----------|
| `ROLLSMARY_SQL_PASSWORD` | 覆盖默认演练 SA 密码 |

Workflow 已映射到 env `ROLLSMARY_SQL_PASSWORD`。

---

## 4. 与契约对齐

- `runs-on: [self-hosted, linux, rollsmary-drill]`  
- 详见 `GitHub部署契约一页纸.md`  
- 无 runner 时：本地 `bash docs/系统演练/工具/gha_offline_deploy.sh verify|e2e|seed-e2e`

---

## 5. 安全提示

- Runner 默认对仓库 workflow 有高权限；仅受信仓库启用  
- 勿在生产库主机注册同一 runner 标签  
- 演练密码勿用于生产
