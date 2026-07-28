# GHA 本地 dry-run 证据（T4 · 2026-07-28）

> 未推送 / 未装 self-hosted runner 时的本机验收。命令与 workflow 相同入口。

## 命令

```bash
export ROLLSMARY_ROOT=/root/rollsmary-wpf
export PYTHONPATH=$ROLLSMARY_ROOT/docs/系统演练/工具
bash docs/系统演练/工具/gha_offline_deploy.sh verify
bash docs/系统演练/工具/gha_offline_deploy.sh e2e
bash docs/系统演练/工具/gha_offline_deploy.sh fail-sql   # 期望 exit≠0
```

## 结果

| mode | 结果 |
|------|------|
| verify | OVERALL PASS · MODE_VERIFY_OK |
| e2e | probes_ok=**11/11** · MODE_E2E_OK |
| fail-sql | probes_ok=0/11 · MODE_FAIL_SQL_EXPECTED_RED · exit=1 |

## 映射

| 验收 | 状态 |
|------|------|
| A3 成功路径 | ✅ 本地 e2e 11/11 |
| A4 失败路径 | ✅ 本地 fail-sql 非零退出 |
| A1 workflow 文件 | ✅ `.github/workflows/ci-offline-deploy.yml` |
| A2/A5–A8 GitHub 侧 | ⏳ 待 runner + push |

## Artifact 目录

`docs/系统演练/清单/gha-artifacts/run-*`
