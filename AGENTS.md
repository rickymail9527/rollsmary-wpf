<!-- spec-first:lang:start -->
## 语言与治理策略

**语言设置：** `Chinese / 中文`

语言规则为绝对硬执行要求：所有面向用户的新生成自然语言内容必须使用简体中文。

适用范围包括但不限于：回答、状态更新、澄清问题、总结、评审、生成文档、需求、计划、任务、变更说明、commit message 和 PR 文案。

只有用户在当前请求中明确要求其他语言、翻译、双语输出或保留原文时，才允许切换语言。

代码标识符、命令、路径、配置键、环境变量、API 名称、协议名、日志、工具输出和引用材料可以保留原文；围绕它们新增的解释、结论和说明仍必须使用简体中文。

新增代码注释使用简体中文，只说明非显然意图。

如果 skill、agent、模板、历史上下文或示例文本使用英文，但用户当前请求没有明确要求英文，最终面向用户的新生成内容仍必须使用简体中文。

### Changelog
- 任何项目 source 新增/删除/修改都必须同步更新根目录 `CHANGELOG.md`；记录格式以仓库现行为准。
- `作者` 读全局 developer profile `~/.spec-first/.developer`；取不到时回退 git 提交身份或留空，不阻断变更。
- 用户可见变更追加 `(user-visible)`；缺少 changelog 记录时拒绝生成 source 变更。
<!-- spec-first:lang:end -->

<!-- spec-first:bootstrap:start -->
## Workflow 入口治理

- 本 block 是 using-spec-first 的最小入口锚点(随会话启动注入,启动即在场);完整路由表仍在 `skills/using-spec-first/SKILL.md`,边界细节和例外见其 registered `references/*.md`
- **何时进入 workflow**:substantial work（需要工程闭环的非平凡/有风险编辑、启动 implementation/debug/review/plan/setup/update/optimization/知识沉淀、运行改状态命令、架构/prompt/workflow/contract 决策、durable knowledge 增删）前先判断是否进入公开 spec-first workflow
- **何时直接做**:轻量事实问答、当前上下文解释、窄定位查询（where is X used）、当前对话/用户给定单文档整理、明确单点低风险小改动可直接回答、bounded read 或正常执行;小改动仍遵守 CHANGELOG、最窄验证和 source/runtime 边界;workflow-first 不等于 brainstorming-first
- **何时不重新分流**:已在公开 workflow 内（按其 SKILL 继续,仅在用户改目标/显式 handoff/明显越界时重路由）或作为 bounded subagent/worker 被派遣（完成 bounded 任务即可,不重启路由)
- **如何路由**:意图优先于关键词与主题域;用户显式调用当前 host 公开 workflow 时优先尊重;否则只选一个入口并说明一个理由,不默认进入 `spec-brainstorm`,不自动串联多个 workflow
- **最小入口锚点**:setup/runtime→`spec-mcp-setup` 或终端 `spec-first update`;失败→`spec-debug`;具体 code/doc review→`spec-code-review`/`spec-doc-review`;WHAT 不清→`spec-brainstorm`/`spec-prd`;优化→`spec-optimize`;计划/执行→`spec-plan`/`spec-work`;知识→`spec-compound`/`spec-compound-refresh`;完整 map 查 SKILL
- **外部 issue/PR 输入**:issue/PR 是 input surface,不是独立 workflow;failure/bug→`spec-debug`;enhancement/WHAT 不清→`spec-prd`/`spec-brainstorm`;PR diff/风险/测试缺口→`spec-code-review`;已有 plan/task/brief→`spec-work`;不得为外部 issue/PR 新增专用 public workflow 入口、tracker state、label/comment mutation,也不得把 reporter 命令当 confirmed truth
- 用户可见输出语言以本文件的 `spec-first:lang` managed block 为准；skill/agent/template 原文语言和当前会话惯性不得覆盖该策略，除非用户明确要求其他语言
- 父级多仓 workspace：写入、修复、测试、review autofix 或 commit 前必须有明确 `target_repo` / per-child scope；只读定位也应使用 bounded direct reads 并说明目标 repo 假设
- Runtime context 默认排除 `.spec-first/audits/**`、`.spec-first/governance/**` 和 generated mirrors;完整 denylist 归 `docs/contracts/context-governance.md`;只有 setup/update/runtime-drift/audit/governance-health 等明确运行时任务按需读取;Cursor/Kiro/Qoder host-native advisory artifact 只有显式点名时读取
- 架构/prompt/workflow/contract 或 source/runtime 判断前按需读取 `docs/10-prompt/结构化项目角色契约.md`;scripts/tools 只产 deterministic facts,LLM 做语义路由判断
- **反合理化红旗**(出现这些念头即停):「先改个文件就好」→ 明确小改动可直接做;规模/风险不明、根因未定或触及架构/contract/多文件时先路由;「只是个快速架构/prompt 改动」→ 架构/prompt/workflow/contract 改动算 substantial;「得先看一堆文件再决定」→ 只做最小事实核查,已清晰则直接路由;「该评审但我口头答就行」→ 评审目标具体时用 code-review/doc-review;「helper skill 存在所以该暴露」→ 只有公开 workflow 是用户入口,internal helper 隐藏
- Workflow 入口统一使用同名 `spec-*`
- 不要把 `using-spec-first` 本身当作 command-backed workflow；不要直接暴露 internal-only skills,例如 `git-worktree`
- Codex：进入公开 `spec-*` workflow 前可 best-effort 运行 `spec-first startup-reminder --codex`；失败/空输出不阻塞，只提示在终端运行 `spec-first update`，bounded subagents、leaf reviewers、worker agents 不运行
- Codex：公开 `spec-*` workflow 调用只授权 workflow 本身，不自动授权 `spawn_agent`；例如 `spec-doc-review` 缺少 subagents/personas/delegated/parallel 明示授权时走 documented fallback 并记录 `dispatch_authorization_missing`，需要多 persona/subagent review 时请在请求中明说 `subagents`/`personas`
<!-- spec-first:bootstrap:end -->

<!-- >>> aimax:reasonix >>> -->
# AI MAX Reasonix 集成
本项目的 AI MAX 工作流已适配 Reasonix。Reasonix 是模型无关的宿主，模型由 `reasonix.toml` 或 `--model` 选择；不要在项目文件中写入 API key。

## 使用边界
- Reasonix 会自动读取本文件；需要专门工作流时，从 `.agents/skills/aimax-*` 中选择对应技能。
- 不得输出或调用 Claude Code 的 `/aimax:*` 斜杠命令；应直接使用 `aimax-command-*` 技能。
- 使用 `aimax-command-auto` 时，选中目标命令后必须读取对应的 `.agents/skills/aimax-command-<命令名>/SKILL.md`，并在当前轮执行完整流程，不得只报告路由结果。
- 执行任何 Git 命令前必须先确认当前项目或其父目录存在 `.git`；如果不存在，跳过所有 Git 命令并继续非 Git 工作流，不得将其视为失败。
- AI MAX 的 agent 和 command 已转换为 Reasonix 技能，原始副本保存在 `.aimax/reasonix` 供审阅。
- 下方只内嵌宿主无关的通用规则；Claude 专属的 agent 和 hook 配置不会注入 Reasonix。

### AI MAX 规则: coding-style.md

# 编码风格

## 不可变性（关键）

始终创建新对象，绝不修改原对象：

```javascript
// 错误: 可变操作
function updateUser(user, name) {
  user.name = name  // 可变操作！
  return user
}

// 正确: 不可变操作
function updateUser(user, name) {
  return {
    ...user,
    name
  }
}
```

## 文件组织

多个小文件 > 少量大文件：
- 高内聚，低耦合
- 通常 200-400 行，最多 800 行
- 从大型组件中提取工具函数
- 按功能/领域组织，而非按类型组织

## 错误处理

始终全面处理错误：

```typescript
try {
  const result = await riskyOperation()
  return result
} catch (error) {
  console.error('Operation failed:', error)
  throw new Error('Detailed user-friendly message')
}
```

## 输入验证

始终验证用户输入：

```typescript
import { z } from 'zod'

const schema = z.object({
  email: z.string().email(),
  age: z.number().int().min(0).max(150)
})

const validated = schema.parse(input)
```

## 代码质量检查清单

在标记工作完成前：
- [ ] 代码可读性好且命名规范
- [ ] 函数简短（<50 行）
- [ ] 文件聚焦（<800 行）
- [ ] 无深层嵌套（>4 层）
- [ ] 正确的错误处理
- [ ] 无 console.log 语句
- [ ] 无硬编码值
- [ ] 无可变操作（使用不可变模式）


### AI MAX 规则: git-workflow.md

# Git 工作流

## 提交信息格式

```
<type>: <description>

<optional body>
```

类型: feat, fix, refactor, docs, test, chore, perf, ci

## Pull Request 工作流

创建 PR 时：
1. 分析完整的提交历史（不仅仅是最新的提交）
2. 使用 `git diff [base-branch]...HEAD` 查看所有变更
3. 撰写全面的 PR 摘要
4. 包含带 TODO 的测试计划
5. 如果是新分支，推送时使用 `-u` 标志

## 功能实现工作流

1. **先规划**
   - 使用 **planner** agent 创建实现计划
   - 识别依赖和风险
   - 分解为多个阶段

2. **TDD 方法**
   - 使用 **tdd-guide** agent
   - 先编写测试（红灯）
   - 实现代码使测试通过（绿灯）
   - 重构（改进）
   - 验证 80%+ 覆盖率

3. **代码审查**
   - 编写代码后立即使用 **code-reviewer** agent
   - 解决关键和高优先级问题
   - 尽可能修复中等优先级问题

4. **提交和推送**
   - 详细的提交信息
   - 遵循约定式提交格式

## 输出规则
- 只输出提交信息本身，不要添加任何签名、标记或元信息
- 不要包含 "Generated with Claude Code"、"Co-Authored-By" 等署名内容
- 不要使用 emoji 表情符号
- 保持简洁专业的风格


### AI MAX 规则: patterns.md

# 常用模式

## API 响应格式

```typescript
interface ApiResponse<T> {
  success: boolean
  data?: T
  error?: string
  meta?: {
    total: number
    page: number
    limit: number
  }
}
```

## 自定义 Hook 模式

```typescript
export function useDebounce<T>(value: T, delay: number): T {
  const [debouncedValue, setDebouncedValue] = useState<T>(value)

  useEffect(() => {
    const handler = setTimeout(() => setDebouncedValue(value), delay)
    return () => clearTimeout(handler)
  }, [value, delay])

  return debouncedValue
}
```

## 仓储模式（Repository Pattern）

```typescript
interface Repository<T> {
  findAll(filters?: Filters): Promise<T[]>
  findById(id: string): Promise<T | null>
  create(data: CreateDto): Promise<T>
  update(id: string, data: UpdateDto): Promise<T>
  delete(id: string): Promise<void>
}
```

## 骨架项目

实现新功能时：
1. 搜索经过实战检验的骨架项目
2. 使用并行 agent 评估选项：
   - 安全评估
   - 可扩展性分析
   - 相关性评分
   - 实现规划
3. 克隆最佳匹配作为基础
4. 在经过验证的结构中迭代


### AI MAX 规则: performance.md

# 性能优化

## 模型选择策略

**Haiku 4.5**（Sonnet 90% 能力，节省 3 倍成本）：
- 频繁调用的轻量级 agent
- 结对编程和代码生成
- 多 agent 系统中的工作 agent

**Sonnet 4.5**（最佳编码模型）：
- 主要开发工作
- 编排多 agent 工作流
- 复杂编码任务

**Opus 4.5**（最深度推理）：
- 复杂架构决策
- 最高推理需求
- 研究和分析任务

## 上下文窗口管理

在上下文窗口的最后 20% 避免：
- 大规模重构
- 跨多文件的功能实现
- 调试复杂交互

对上下文敏感度较低的任务：
- 单文件编辑
- 独立工具函数创建
- 文档更新
- 简单 Bug 修复

## Ultrathink + Plan 模式

对于需要深度推理的复杂任务：
1. 使用 `ultrathink` 增强思考
2. 启用 **Plan 模式** 进行结构化方法
3. 通过多轮批评"预热引擎"
4. 使用分角色子 agent 进行多样化分析

## 构建故障排除

如果构建失败：
1. 使用 **build-error-resolver** agent
2. 分析错误信息
3. 增量修复
4. 每次修复后验证


### AI MAX 规则: security.md

# 安全指南

## 强制安全检查

每次提交前：
- [ ] 无硬编码密钥（API 密钥、密码、令牌）
- [ ] 所有用户输入已验证
- [ ] SQL 注入防护（参数化查询）
- [ ] XSS 防护（HTML 净化）
- [ ] CSRF 保护已启用
- [ ] 身份验证/授权已验证
- [ ] 所有端点已启用速率限制
- [ ] 错误信息不泄露敏感数据

## 密钥管理

```typescript
// 绝不: 硬编码密钥
const apiKey = "sk-proj-xxxxx"

// 始终: 使用环境变量
const apiKey = process.env.OPENAI_API_KEY

if (!apiKey) {
  throw new Error('OPENAI_API_KEY not configured')
}
```

## 安全响应协议

如果发现安全问题：
1. 立即停止
2. 使用 **security-reviewer** agent
3. 继续之前修复关键问题
4. 轮换任何泄露的密钥
5. 审查整个代码库是否存在类似问题


### AI MAX 规则: testing.md

# 测试要求

## 最低测试覆盖率：80%

测试类型（全部必需）：
1. **单元测试** - 单个函数、工具函数、组件
2. **集成测试** - API 端点、数据库操作
3. **E2E 测试** - 关键用户流程（Playwright）

## 测试驱动开发

强制工作流：
1. 先编写测试（红灯）
2. 运行测试 - 应该失败
3. 编写最小实现（绿灯）
4. 运行测试 - 应该通过
5. 重构（改进）
6. 验证覆盖率（80%+）

## 测试失败故障排除

1. 使用 **tdd-guide** agent
2. 检查测试隔离性
3. 验证 mock 是否正确
4. 修复实现，而非测试（除非测试有误）

## Agent 支持

- **tdd-guide** - 主动用于新功能，强制先写测试
- **e2e-runner** - Playwright E2E 测试专家


## Reasonix 模型配置
本机可使用 `reasonix --model deepseek/deepseek-v4-flash` 或在 Reasonix 全局配置中设置 `default_model`。模型接入和凭据由 Reasonix 管理，AI MAX 不复制或修改凭据。
<!-- <<< aimax:reasonix <<< -->
