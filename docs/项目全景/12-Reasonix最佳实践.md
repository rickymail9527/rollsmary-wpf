# Reasonix 最佳实践（本机已落地）

## 设计原则

1. **密钥永不进 git / 永不进 toml 明文** → 只在 `~/.reasonix/.env`，toml 用 `${VAR}`
2. **默认安全，批量显式放开** → 全局 `permissions.mode=ask` + deny 高危；CI 用 flag
3. **沙箱默认 enforce** → bash 走 bwrap；写盘限制在 workspace + 白名单
4. **MCP 最小启用** → 未配凭据的服务 `enabled=false`（OceanBase）
5. **模型分层** → 日常 flash；恢复/子代理/审查 pro
6. **项目覆盖用户** → `./reasonix.toml` 只写仓库相关，不复制密钥

## 配置层次

| 层 | 路径 | 职责 |
|----|------|------|
| 密钥 | `~/.reasonix/.env` | API keys、OB_*、picident token |
| 用户 | `~/.reasonix/config.toml` | 模型、全局权限、MCP、沙箱 |
| 项目 | `./reasonix.toml` | 本仓语言/压缩/允许写 docs |
| 运行时 flag | `--permission-mode` / `--model` | 单次覆盖 |

解析顺序：**flag > ./reasonix.toml > ~/.reasonix/config.toml > 内置默认**。

## 推荐命令

```bash
cd /root/rollsmary-wpf

# 交互（安全默认：ask + sandbox enforce）
reasonix

# 受控自动改文件（仍非完全 YOLO）
reasonix run --permission-mode acceptEdits "修复 docs 错字"

# 无人值守批处理（信任完整提示词时）
reasonix run --permission-mode bypassPermissions --model deepseek-pro "长任务"

# 自检
reasonix doctor
reasonix mcp list
reasonix plugin list
```

## MCP 策略

| 服务 | 默认 | 原因 |
|------|------|------|
| picident | 启用 | 已配 xAI 视觉 |
| pw-to-markdown-mcp | 启用 | 无密钥、文档转换 |
| oceanbase-mcp | **禁用** | 无库凭据不占启动/工具表 |

启用 OceanBase：

```bash
# 编辑 ~/.reasonix/.env 填入 OB_*
reasonix mcp enable oceanbase-mcp
reasonix mcp retry oceanbase-mcp
```

## 权限策略摘要

- **deny**：`rm -rf`、`git push -f`、`git reset --hard`、危险管道等
- **allow**：只读 git/查询类 bash、`docs/**` 与 CHANGELOG 编辑（项目级）
- **其余写操作 / 未知 bash**：ask（交互确认）

## 模型策略

| 场景 | 模型 |
|------|------|
| 日常问答 / 小改 | `deepseek-flash`（默认） |
| 架构/审查/登录链深潜 | `deepseek-pro` |
| 备选长上下文 | `grok-4.5` |
| 恢复 / subagent review | pro（config 已设） |

## 仓库约定（与 AGENTS.md 一致）

- 面向用户输出：**简体中文**
- 改 source 同步 **CHANGELOG.md**
- 工程理解文档：`docs/项目全景/`
- 密钥与本机状态：**勿提交**（见 `.gitignore`）

## 自检清单

- [ ] `reasonix doctor`：keys present、sandbox enforce、permissions ask
- [ ] `config.toml` 无明文 `sk-` / `xai-`
- [ ] `~/.reasonix/.env` 权限 `600`
- [ ] OceanBase 未配库时保持 disabled
- [ ] 批跑使用显式 `--permission-mode`，不长期全局 `allow`
