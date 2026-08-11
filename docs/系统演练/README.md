# 系统演练（只动 docs）

| 你是… | 先看 |
|--------|------|
| **离线是否做完 / L4 怎么接** | **[循环日志/STATE.md](./循环日志/STATE.md)** · [演习完成报告.md](./演习完成报告.md) · **[L4–L5 VERIFY 一页纸](./模拟/L4-L5-VERIFY一页纸.md)** |
| **干净环境 · 下一阶段总计划（2026-07-26）** | **[../plans/2026-07-26-干净环境深度分析总计划.md](../plans/2026-07-26-干净环境深度分析总计划.md)** · [环境约束](../plans/2026-07-26-环境约束-无远程库.md) |
| **干净环境拓扑 / 结构部署** | [**干净环境拓扑一页纸**](./模拟/干净环境拓扑一页纸.md) · [**源控结构部署剧本**](./模拟/源控结构部署剧本.md) · [**结构就绪诊断.sql**](./模拟/结构就绪诊断.sql) |
| **登录集 vs 列表集 / 空库** | [**登录最小集与列表最小集对照**](./模拟/登录最小集与列表最小集对照.md) · [空库一页纸](./模拟/空库静态推演一页纸.md) |
| **干净环境登录路径** | [**干净环境-登录路径推演**](./模拟/干净环境-登录路径推演.md) · VERIFY [附录 C](./模拟/L4-L5-VERIFY一页纸.md) |
| **Settlement 出粮/佣金设定** | [**Settlement出粮与佣金设定地图**](./模拟/Settlement出粮与佣金设定地图.md) |
| **SCMv3 / 电投 bFlowCd** | [**SCMv3-bFlowCd对照**](./模拟/SCMv3-bFlowCd对照.md) |
| **Master 权限维护** | [**Master-权限维护地图**](./模拟/Master-权限维护地图.md) |
| **Accounting / 报表 FunctionCd** | [**Accounting-报表FunctionCd地图**](./模拟/Accounting-报表FunctionCd地图.md) |
| **CallExeProcs / 队列 SMS 类型** | [**CallExeProcs-SMS类型表**](./模拟/CallExeProcs-SMS类型表.md) |
| **Rolling 转码报表 \*RPT** | [**Rolling报表-FunctionCd拆片**](./模拟/Rolling报表-FunctionCd拆片.md) |
| **GlVou 凭证 / 业务月结** | [**GlVou-月结状态机地图**](./模拟/GlVou-月结状态机地图.md) |
| **IOU/Store 借贷·存码报表** | [**IOU-Store报表-FunctionCd拆片**](./模拟/IOU-Store报表-FunctionCd拆片.md) |
| **Operate 营运/海外上下数报表** | [**Operate报表-FunctionCd拆片**](./模拟/Operate报表-FunctionCd拆片.md) |
| **Telebet / 好E / SCMV3 报表** | [**Telebet-SCMV3报表-FunctionCd拆片**](./模拟/Telebet-SCMV3报表-FunctionCd拆片.md) |
| **MD 杀数/客户画像报表** | [**MD杀数报表-FunctionCd拆片**](./模拟/MD杀数报表-FunctionCd拆片.md) |
| **Poker 扑克报表** | [**Poker报表-FunctionCd拆片**](./模拟/Poker报表-FunctionCd拆片.md) |
| **KPI MD 业绩/佣金报表** | [**KPI-MD报表-FunctionCd拆片**](./模拟/KPI-MD报表-FunctionCd拆片.md) |
| **BalUpdate 余额 / SetMthEnd 分支** | [**BalUpdate-SetMthEnd分支地图**](./模拟/BalUpdate-SetMthEnd分支地图.md) |
| **按症状找技能（含 P0 表）** | **[技能/INDEX.md](./技能/INDEX.md)** |
| **要完整架构图 + 流程图 + 逐步搭建** | **[架构与搭建全说明书.md](./架构与搭建全说明书.md)** |
| **短步骤开工** | [开工手册.md](./开工手册.md) |
| 看发现了哪些坑 | [发现问题清单.md](./发现问题清单.md)（含 0006 门禁） |
| **登录 SQL 门禁 / SSMS 诊断** | [技能/ProcessLogin门禁SQL.md](./技能/ProcessLogin门禁SQL.md) · [模拟/登录门禁诊断.sql](./模拟/登录门禁诊断.sql) |
| **启动 GetLoginInfo(-1)** | [技能/GetLoginInfo哨兵与SysTable.md](./技能/GetLoginInfo哨兵与SysTable.md) |
| **登后菜单空** | [技能/RoleFunction菜单空.md](./技能/RoleFunction菜单空.md) |
| **列表空 / 班次** | [技能/班次eCompShift与E3.md](./技能/班次eCompShift与E3.md) · [模拟/菜单与班次诊断.sql](./模拟/菜单与班次诊断.sql) |
| **多库 / SUNERP** | [技能/多库连接与SUNERP依赖.md](./技能/多库连接与SUNERP依赖.md) · [清单/多库连接名.tsv](./清单/多库连接名.tsv) |
| **mSysTable 开关** | [技能/mSysTable与功能开关.md](./技能/mSysTable与功能开关.md) |
| **列表仍空（转码/借贷）** | [技能/业务列表过滤-转码与借贷样例.md](./技能/业务列表过滤-转码与借贷样例.md) |
| **CRM 模块** | [技能/CRM-Wcf部署检查单.md](./技能/CRM-Wcf部署检查单.md) |
| **自建用户密码** | [技能/密码哈希可复现.md](./技能/密码哈希可复现.md) |
| **域登录 / 日志** | [技能/域登录LDAP与日志NLog.md](./技能/域登录LDAP与日志NLog.md) |
| **转码 UI→SP** | [技能/转码查询UI到SP对照.md](./技能/转码查询UI到SP对照.md) |
| **客户端注册** | [技能/客户端注册与ACCESS_CODE.md](./技能/客户端注册与ACCESS_CODE.md) |
| **IM** | [技能/IM-WebAPI检查单.md](./技能/IM-WebAPI检查单.md) |
| **数据库分层 / 恢复顺序** | [技能/数据库分层推理.md](./技能/数据库分层推理.md) · [模拟/数据库分层就绪诊断.sql](./模拟/数据库分层就绪诊断.sql) |
| **空库静态推演（不连库）** | [一页纸](./模拟/空库静态推演一页纸.md) · [ProcessLogin](./模拟/ProcessLogin-状态机一页纸.md) · [空菜单](./模拟/RoleFunction-空菜单一页纸.md) · [GetLoginInfo](./模拟/GetLoginInfo-表级字典与空库必挂.md) · [转码](./模拟/GetRollEnq-表级字典与空库必挂.md) · [借贷](./模拟/Marker借贷-表级字典与空库必挂.md) · [最小数据概念](./模拟/最小数据概念清单-按L-DB层.md) |
| **启动 / 配置深挖** | [预加载](./模拟/启动预加载调用序-深挖.md) · [配置双轨](./模拟/配置双轨-深挖.md) · [OnLogin](./模拟/OnLoginCommand-登录点击全链路.md) · [Enquiry 地图](./模拟/Enquiry查询模块地图.md) |
| **Enquiry 全部** | [**总表**](./模拟/Enquiry-全部拆解总表.md) · [地图](./模拟/Enquiry查询模块地图.md) · 分册见总表 |
| **Marker 业务列表** | [Marker模块-列表与报表地图.md](./模拟/Marker模块-列表与报表地图.md) |
| **Agent 摘要 / 码房 / 一条龙** | [**Agent-码房-Rolling三模块地图.md**](./模拟/Agent-码房-Rolling三模块地图.md) |
| **一条龙详情 / Pit / 码房提交** | [**ROLLCENTERDTL-Pit-码房提交门禁.md**](./模拟/ROLLCENTERDTL-Pit-码房提交门禁.md) |
| **SetRollingV2 / 账房转码** | [**SetRollingV2状态机与CounterRolling对照.md**](./模拟/SetRollingV2状态机与CounterRolling对照.md) |
| **佣金队列 / SetRolling 对照** | [**eQueProcs佣金队列与SetRolling对照.md**](./模拟/eQueProcs佣金队列与SetRolling对照.md) |
| **DICJ / Poker / EastBet** | [**DICJ变体-Poker中心-EastBet外线流.md**](./模拟/DICJ变体-Poker中心-EastBet外线流.md) |
| **Que 宿主 / Generate 展开** | [**ExecuteQueProcs宿主与SettleItemSetGenerate展开.md**](./模拟/ExecuteQueProcs宿主与SettleItemSetGenerate展开.md) |
| **真库 VERIFY（L4–L5）** | [**L4-L5-VERIFY一页纸.md**](./模拟/L4-L5-VERIFY一页纸.md) |
| **Marker DICJ / 报表模板** | [**Marker_DICJ与报表模板对照.md**](./模拟/Marker_DICJ与报表模板对照.md) |
| **技能症状索引** | [技能/INDEX.md](./技能/INDEX.md) |
| **编译 + IIS** | [技能/编译与IIS运行时.md](./技能/编译与IIS运行时.md) |
| 技能怎么搭配 | [技能/匹配技能与坑对照.md](./技能/匹配技能与坑对照.md) |
| 为何启动就超时 | [模拟/启动预加载与WCF拓扑.md](./模拟/启动预加载与WCF拓扑.md) |
| 看离线演练边界 | [演习完成报告.md](./演习完成报告.md) |

**目标：** [GOAL.md](./GOAL.md)  
**状态：** [循环日志/STATE.md](./循环日志/STATE.md)  
**Agent 技能：** [技能/只读演练循环.md](./技能/只读演练循环.md)

## 一键刷新只读产物

```bash
cd /root/rollsmary-wpf/docs/系统演练
./工具/跑一轮演练.sh
```

## 目录

| 路径 | 内容 |
|------|------|
| `技能/` | 给 Agent 用的步骤技能 |
| `工具/` | 只读 shell/python |
| `模拟/` | 调用链/空库推演 |
| `清单/` | 自动生成矩阵 |
| `循环日志/` | 每轮记录 |

## 与注释账本

```bash
cd ../注释账本 && ./搜索.sh '关键词'
./工具/分析恢复SQL.sh /path/to/restore-sql
```
