# Reasonix 扩展安装与状态

> 整理时间：2026-08-07  
> 范围：全局 `~/.reasonix` + 项目 `/root/rollsmary-wpf`

## 1. 一键自检

```bash
cd /root/rollsmary-wpf
reasonix doctor
reasonix mcp list
reasonix plugin list
ls ~/.reasonix/skills
ls .agents/skills | head
```

## 2. 已安装清单

### 2.1 Global Skills（`~/.reasonix/skills/`）

| 名称 | 来源 |
|------|------|
| `ds-vision-skill-plus` | KagaribiDev/ds-vision-skill-plus |
| `mental-seal` | laozhaomimi/mental-seal |
| `arch-optimize` | bfxh/arch-optimize（根 SKILL.md） |
| `agent-bridge` | xyva-yuangui/roundtable（根 SKILL.md） |
| `picident` | picture-identification-MCP（main-v2 skill） |
| `tdd-workflow` | aimax-reasonix/skills |
| `security-review` | aimax-reasonix/skills |

### 2.2 Plugin

| 名称 | 版本 | 路径 |
|------|------|------|
| `picident` | 0.1.2 | `~/.reasonix/plugins/picident` |

### 2.3 MCP（stdio）

| 名称 | 命令 | 状态 | 备注 |
|------|------|------|------|
| `pw-to-markdown-mcp` | `/root/.local/bin/pw-to-markdown-mcp` | 就绪 | PDF/Word→Markdown，5 tools |
| `oceanbase-mcp` | `/root/.local/bin/oceanbase-oracle-mcp` | 进程可起 | 需配置 `OB_*` 环境变量才有业务意义 |
| `picident` | `/root/.cache/picident/picident-server --stdio` | 就绪 | 视觉走 xAI；token 在 `~/.reasonix/.env` |

### 2.4 项目级 aimax（`aimax install --target reasonix`）

- 约 50 个 `.agents/skills/aimax-*`
- `AGENTS.md` 受管区块
- 已将 Claude 工具名映射为 Reasonix：`Read→read_file` 等

## 3. 凭据与配置位置

| 用途 | 位置 |
|------|------|
| Reasonix 模型密钥 | `~/.reasonix/.env`（`DEEPSEEK_API_KEY` / `XAI_API_KEY`） |
| picident 视觉 token | 同文件 `PICIDENT__providers__xai__token`（由 XAI 复制） |
| picident 供应商配置 | `~/.config/picident/config.toml` |
| MCP 声明 | `~/.reasonix/config.toml` 的 `[[plugins]]` |
| 插件注册表 | `~/.reasonix/plugin-packages.json` |

**安全约定：** `config.toml` 里只用 `${VAR}` 引用，不写明文密钥。

## 4. 可选后续

### OceanBase（仅当你有库时）

在 `~/.reasonix/.env` 增加（示例）：

```bash
OB_HOST=...
OB_PORT=2883
OB_USER=user@tenant#cluster
OB_PASS=...
OB_BACKUP_DIR=/tmp/ob-backup
```

然后：

```bash
reasonix mcp retry oceanbase-mcp
```

### picident 换供应商

编辑 `~/.config/picident/config.toml` 的 `[[providers]]`，并在 `.env` 增加对应 `PICIDENT__providers__<id>__token`。

### 日常启动

```bash
cd /root/rollsmary-wpf && reasonix
# 或任务式
reasonix run --permission-mode bypassPermissions "用 pw-to-markdown-mcp 转换某 PDF"
```

## 5. 已知限制

1. **aimax-reasonix 不是标准 plugin 包**（无 `reasonix-plugin.json`），只能用 `aimax install` 或拆 skill。
2. **GitHub 仓库 URL 不能直接当 HTTP MCP 端点**；stdio 型需本机安装命令后再注册。
3. **OceanBase 源码依赖 mcp&lt;2**；本机用 uv 锁定 1.x。
4. **PDF-Word 仓库缺 build-system**；本机安装时补过 pyproject（仅本地，未改上游）。
5. **picident** 依赖具备视觉能力的模型；当前默认 xAI `grok-4.5`。

## 6. 安装命令备忘

```bash
# 插件
reasonix plugin install https://github.com/HaoyueQin/picture-identification-MCP --yes

# MCP（示例）
reasonix mcp add pw-to-markdown-mcp /root/.local/bin/pw-to-markdown-mcp
reasonix mcp add oceanbase-mcp /root/.local/bin/oceanbase-oracle-mcp
reasonix mcp add picident --env PICIDENT__providers__xai__token=${PICIDENT__providers__xai__token} \
  /root/.cache/picident/picident-server --stdio

# skill：在 reasonix 会话内用 install_source（plan → apply）
```

## 7. 最佳实践

已落地优化见 **`12-Reasonix最佳实践.md`**（权限 ask、沙箱 enforce、密钥隔离、项目 `reasonix.toml`、MCP 最小启用）。
