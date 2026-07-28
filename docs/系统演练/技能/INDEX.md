# 系统演练 · 技能总索引

> 只读 docs；循环 **0001–0011**。离线 L0–L3 **已关闭**（见 `循环日志/STATE.md`）。按**症状**找技能。

## 症状 → 技能

| 症状 | 技能 |
|------|------|
| 完全连不上 / 超时 | WCF与启动预加载排障 · 启动预加载调用序-深挖 · 配置双轨-深挖 · 编译与IIS运行时 · 域登录LDAP与日志NLog |
| 登录失败 | ProcessLogin门禁SQL · 密码哈希可复现 · 登录链分析 · OnLoginCommand-登录点击全链路 |
| 启动就 ConnectTimeOut | GetLoginInfo哨兵与SysTable · WCF与启动预加载 |
| 未超时但不能登 / 要注册 | 客户端注册与ACCESS_CODE |
| 登上无菜单 | RoleFunction菜单空 · 模拟/RoleFunction-空菜单一页纸.md · **[Master-权限维护地图.md](../模拟/Master-权限维护地图.md)**（配置侧） |
| 如何改角色授权 / 绑用户角色 | Master-权限维护地图.md（ROLELST/ROLEDTL/USRDTL · RF1–RF10） |
| 开不了角色维护画面 | 同上 RF7（鸡生蛋：ROLELST 也要授权） |
| 报表中心空白 / 无报表树 | **[Accounting-报表FunctionCd地图.md](../模拟/Accounting-报表FunctionCd地图.md)**（REPORT 授权 · AR1） |
| 会计凭证/科目列表空 | 同上 §1（VOULST/CHARTOFACC · AR2/AR3）· **[GlVou-月结状态机地图.md](../模拟/GlVou-月结状态机地图.md)** |
| 凭证保存/复核失败 | GlVou-月结状态机地图.md（RecordState · 自复核 · GV*） |
| 凭证有余额不动 / 借贷符号怪 | **[BalUpdate-SetMthEnd分支地图.md](../模拟/BalUpdate-SetMthEnd分支地图.md)**（add\|delete · NormBal · BM1–BM8） |
| 业务月结/出粮空但凭证有 | GlVou §0 §2（SetMthEndInfo ≠ GlVou）· BalUpdate 册 §2–§3 |
| 月结 Preview 有正式无 / TryRun 混 | BalUpdate-SetMthEnd分支地图.md（CreateRec·TryRun·BM10–11） |
| 异步月结不落 / Service Already existed | 同上 SETMTHENDINFO · eServiceLog · BM12–13 |
| 报表能开无参数或导出无记录 | 同上 mParam / AR4–AR5 |
| 某 *RPT 对应哪类/SP | 同上 §3 发现法（Infos/Report + GetRpt*） |
| 转码总数/细数/日报表空或参数怪 | **[Rolling报表-FunctionCd拆片.md](../模拟/Rolling报表-FunctionCd拆片.md)**（ROLLING1/2/DAILY · RR*） |
| ROLLING1RPT vs 佣金设定空 | 同上 §3（报表读 eRoll；佣金看 Que） |
| 借贷现况/提存报表空或 DICJ 仅 HKD | **[IOU-Store报表-FunctionCd拆片.md](../模拟/IOU-Store报表-FunctionCd拆片.md)**（RMARKER* · IS*） |
| 存码总/细/出入报表空或 pType 错 | 同上 §2（CHIPSTORE* / RCHIPTRAN* 分流） |
| 普通贷 vs 营运/海外特殊贷报表 | 同上 §1.2（Special pType Y\|F） |
| 营运上下数报表公司空/无记录 | **[Operate报表-FunctionCd拆片.md](../模拟/Operate报表-FunctionCd拆片.md)**（OPDB · OP1/OP2） |
| 海外上下数 V1/V2 | 同上 §2（pForeignV2） |
| 赌场/集团上下数 vs 转码报 | 同上 §3（RCOMPWINLOSS*） |
| 好E投/E城日结报表空 | **[Telebet-SCMV3报表-FunctionCd拆片.md](../模拟/Telebet-SCMV3报表-FunctionCd拆片.md)**（RETELEBT* · TB*） |
| 电投钱包出入/结余报表 | 同上 §2–§3（TELEBWALLETTRAN_*） |
| 好E码 vs SCMV3 码混用 | 同上 §3.1 成对对照 |
| 报表空 vs 出码 bFlowCd 失败 | 同上 §5；出码见 SCMv3-bFlowCd对照 |
| MD 杀数/客户画像报空或栏被裁 | **[MD杀数报表-FunctionCd拆片.md](../模拟/MD杀数报表-FunctionCd拆片.md)**（V1–V5 · MD*） |
| 杀数 vs 营运上下数混查 | 同上 §0 §3（单户画像 ≠ ROPERATE*） |
| MD KPI/归属/助理报 | 同上 §2 · **[KPI-MD报表-FunctionCd拆片.md](../模拟/KPI-MD报表-FunctionCd拆片.md)** |
| KPI 佣金/业绩/Marker 明细空 | KPI-MD报表-FunctionCd拆片.md（SetProcessMDKPIComm · KPI3–5） |
| KPI 期间报 vs 杀数单户 | 同上 §0 |
| 扑克出码/上下数/佣金报表空 | **[Poker报表-FunctionCd拆片.md](../模拟/Poker报表-FunctionCd拆片.md)**（POKER* · PKR*） |
| 扑克中心列表空 vs 报表空 | 中心→DICJ-Poker 册 PK1；报表→同上 PKR3 |
| 有菜单按钮灰 | RoleFunction（非 MENU）· mSysTable与功能开关 · 域登录LDAP与日志NLog · Master 地图 §2 |
| 有菜单列表空 | 班次eCompShift与E3 · 业务列表过滤-转码与借贷样例 |
| 转码查询条件对仍空 | 转码查询UI到SP对照 · GetRollEnq-表级字典 · **eRoll一笔最小种子.sql**（演示 H/D） |
| Docker 转码列表 0 行但结构在 | eRoll一笔最小种子（三件套+mAgentLevel+mRollCombo） |
| 报 SUNERP / 多库 | 多库连接与SUNERP依赖 |
| CRM 挂 | CRM-Wcf部署检查单 |
| IM/聊天挂 | IM-WebAPI检查单 |
| 自建用户 | 密码哈希可复现 · ProcessLogin门禁SQL |
| 客户端更新失败 | UPDATE_ENDPOINT客户端更新 |
| 其它 Enquiry 筛选壳 | SearchPanel通用搜索面板 |
| 要历史 exec 样例 | 清单/注释exec-可参考清单.tsv · 注释exec-登录相关.txt |
| 恢复包不知是否有数据 | 恢复包分类 |
| 库该先恢复什么 / 缺哪层数据 | 数据库分层推理 · 模拟/数据库分层就绪诊断.sql · 模拟/数据库ER-登录脊柱.md |
| 空库会挂哪（纯静态） | 模拟/空库静态推演一页纸.md · ProcessLogin/RoleFunction 一页纸 · GetLoginInfo/GetRollEnq/Marker 字典 |
| 每层最少要有什么数据（概念） | 模拟/最小数据概念清单-按L-DB层.md |
| 借贷/Marker 列表空 | Marker借贷-表级字典 · Marker模块地图 · **eIOU一笔最小种子.sql**（演示） |
| 贷款管理列表 MARKERLST 空 | Marker模块 §2 · **eIOU一笔最小种子**（IO/O/Pending；wIOUType≤5） |
| DICJ 贷款列表/详情跳错或权限失败 | Marker_DICJ与报表模板对照.md（MARKERLST_DICJ / MD1） |
| DICJ 借贷报表只有 HKD / 像丢数 | 同上 §3（ExRptMarker*_DICJ 硬滤 HKD） |
| 报表选项类找不到 _DICJ | 同上 §3.1（pSource 后缀回退） |
| 特殊贷列表空 | Marker模块 §3（eSpecialIOUTran F/Y） |
| 批额列表 CREDITLST 空 | Marker模块 §4（eCreditTran） |
| 查数易/代理摘要 AGENT_SUMMARY 空或全 0 | Agent-码房-Rolling三模块地图.md §1（mAgent / eCredit / eIOU / eRoll 分块）· **mAgent最小种子.sql**（演示主档） |
| 不知仓内哪些脚本能造数 / Generate 有没有用 | **[代码内测试与生成脚本目录.md](../模拟/代码内测试与生成脚本目录.md)**（0062） |
| 户口列表空但结构在 | mAgent最小种子.sql · spzCreateSysRec 形态；正式开户 spa.mAgentInsert |
| 码房 FINANCIAL_CENTRE 无余额/无单 | Agent-码房-Rolling §2 · eChip 码房/ B / Freeze 种子（0065–0067） |
| 码房 Freeze 空 | eCredit与Freeze一笔 · Type=F+CS+O+mAgentIOU.RefNo |
| 离线演练是否做完 | **[离线自治完成报告.md](../离线自治完成报告.md)** · `工具/演示e2e验收.py` |
| 一条龙 ROLLCENTERLST 空 | Agent-码房-Rolling §3 · **eChipB与RollingCentre一笔最小种子**（PlayType=A · ECHIP_B O · 部署 GetRollingCenterLst） |
| 存卡列表空、存单有 | GetChipTran pType=B · eChip Type=B 种子 |
| 一条龙开数保存失败 / 资金源空 | ROLLCENTERDTL-Pit-码房提交门禁.md §1（Save_Checking / 源类型 / SetRollingV2） |
| 台桌请求 PITREQUESTLST 空 | 同上 §2（**SUNERP** GetPitRequestList） |
| 码房有余额仍无法提交 | 同上 §3（Before_Save 金额对齐 / CashOut / SetChip） |
| Pit 接单后跳错画面 | 同上 §2.3（CHECKIN→详情；DEPOSIT 等→码房） |
| 报「转码组合不存在」 | SetRollingV2状态机与CounterRolling对照.md（**mRollCombo** / Err 3） |
| 报「转码卡已存在」/ Zero Rolling | 同上 Err 4 / 1 |
| 账房能转一条龙不能（或相反） | 同上 §0 §2.3（中心资金源 vs wNotForRolling） |
| 转码成功但月结佣金设定仍空 | eQueProcs佣金队列与SetRolling对照.md（Q1–Q8；Execute 未跑） |
| 账房转码保存失败 | SetRollingV2状态机与CounterRolling对照.md §2；eQueProcs…§2 SetRolling 文案 |
| eQueProcs 堆 O 不消 | ExecuteQueProcs宿主与SettleItemSetGenerate展开.md（**RollsMary.QueueService** / IsIncludeQueProcs） |
| Queue 服务已开佣金仍无 | 同上 §2（mRollType/期/Type=D；G1–G9） |
| 如何手工消费一条队列 | ExecuteQueProcs宿主…§3；L4-L5-VERIFY一页纸 附录 A |
| **开始真库验收 / 贴 COUNT** | **[模拟/L4-L5-VERIFY一页纸.md](../模拟/L4-L5-VERIFY一页纸.md)**（V1–V9） |
| 无远程库 / 干净环境怎么摆 | 干净环境拓扑一页纸.md（档 D0–D5） |
| 源控如何部署到空 SQL | 源控结构部署剧本.md（仅结构；E1 预期） |
| 结构部署后验什么 | **结构就绪诊断.sql**（structure_verdict）· 部署剧本 §5 |
| 结构已齐再查数据层 | 数据库分层就绪诊断.sql（缺表会报错） |
| 能登但列表空 / 缺什么数据 | **登录最小集与列表最小集对照.md**（E1 vs E4） |
| 空库每步挂哪 | 空库静态推演一页纸.md · 同上对照 |
| 干净库点登录为何失败 / 超时 | **干净环境-登录路径推演.md**（L1–L8 · 文案分界） |
| VERIFY 空库期望结果 | L4-L5-VERIFY一页纸.md **附录 C** |
| 出粮管理/综合出粮列表空 | Settlement出粮与佣金设定地图.md（eSettleTran · ST1） |
| 佣金设定表空（非 Enquiry） | 同上 §1（eSettleItemSet · SI1 / 队列） |
| 有转码无出粮单 | 同上 §4（三表分离） |
| CallExeProcs / 队列类型表 | L4-L5-VERIFY一页纸 附录 A/B · **[CallExeProcs-SMS类型表.md](../模拟/CallExeProcs-SMS类型表.md)** |
| eQueProcs 堆 O / 某 SMS 不发 | CallExeProcs-SMS类型表.md（QE1–QE10 · Ext1） |
| 佣金队列 vs 全 SMS 类型 | 同上 §0–§2.1（SETSETTLEITEMSET 仅 SP） |
| Invalid BPlay/Operate/Foreign Ref | eQueProcs…§2（**spa.SetRolling** 账房专有） |
| 佣金查 V1 无、可能在 V2 | eQueProcs…§1.4（SetSettleItemSetV2 另路） |
| 登录后只剩 HKD / 公司变少 | DICJ变体-Poker中心-EastBet外线流.md §1（wIsDICJ / SetDICJ） |
| 码房没有月息/Hold 面板 | 同上 §1.4（Options_DICJ 仅 CHIPB/CHIPI） |
| 扑克中心请求空 | 同上 §2（**SUNERP** PokerTranCentre） |
| EasyBet/电投币种或会话失败 | 同上 §3（bFlowCd + IS_EASYBET_V2）· **[SCMv3-bFlowCd对照.md](../模拟/SCMv3-bFlowCd对照.md)** |
| 电投审批列表空 / 外线进不来 | SCMv3-bFlowCd对照.md（API1 · E1 · WebAPI.SCM） |
| 码房成功但外线不关单 | 同上 EB7（`SCMv3_API_URL` / fundInComplete） |
| SCMv3_APlay/BPlay/EasyBet 该走哪 | 同上 §1–§5（bFlowCd 字典 + 端到端表） |
| 主站/DICJ 菜单跳错画面 | 同上 DJ7 / LoginInfo.wIsDICJ |
| IO 查询（IOU_IOENQUIRY）空 | IOU_IOEnquiry-UI到SP拆解.md（eIOUTran；注意列表日期） |
| 资料日志查询空 | TranLogEnquiry-UI到SP拆解.md |
| SMS 查询空 | SMSEnquiry-多FunctionCd拆解.md + **eSMS-Docker只读地图.md**（宽窗有数 / **近 3 天必 0** / normal 排除） |
| SMS 明细/词库 | **eSMS-词库明细只读地图.md**（GetSMSDtl* · Lex L1–3 · 电话本仍 0） |
| 报表参数面板空 | **mParam-FunctionCd只读地图.md** + `清单/mParam-by-FunctionCd.tsv`（66/67 有参；查 E1/mAgent） |
| Docker 还能做什么 | **Docker就绪天花板一页纸.md**（L0–L5 · 多库 E1 · 判决树 · 停止条件） |
| 唯一缺参报表 | `RCREDITCONTROL_STATUS_LIST_RPT`（无 mParam 包 = AR4） |
| 哪份 SQL 算数 / 对象依赖 | **数据库权威源仲裁与全对象依赖.md** + `工具/权威源仲裁与依赖解析.py` |
| 最小登录要部署哪些对象 | **登录闭包与模块依赖子图.md** + `清单/最小登录闭包-部署序建议.tsv` |
| 模块依赖多大 | 同文档 · `清单/模块依赖子图-摘要.tsv`（Agent 节点 ~2k） |
| 闭包怎么部署到 Docker | **登录闭包部署与AB冲突摘要.md** · `python3 …/部署登录闭包.py` |
| A 与 Rollex.Db 差多少 | 同文档 · `权威冲突-AB内容摘要.tsv`（3030 全 divergent） |
| 结构到演示登录怎么跑 | **操作员一页纸-结构到演示登录.md**（部署→漂移→种子） |
| 对象是否漂移 | `python3 …/结构漂移扫描.py --closure` · 闭包 TSV |
| **全量结构对账** | `python3 …/结构漂移扫描.py --full` · **`结构漂移-全量对账.md`** |
| **按缺失补部署** | `python3 …/补部署缺失结构.py --rescan` · **`补部署缺失结构.md`** |
| **剩余为何装不上** | **`剩余结构阻塞与天花板.md`** · `结构漂移-剩余阻塞分类.tsv`（列漂移/链接服务器…） |
| **各模块算不算弄明白** | **`模块明白度清单.md`**（静态/sqlcmd/有数/客户端 四列） |
| 演示数据一键灌 | `python3 …/演示种子编排.py` |
| 月结佣金设定查询空 | SettleCommisionEnquiry-拆解.md（eSettleItemSet） |
| Api 授权流水 / 电话记录 / 潜力代理名单 | Enquiry-全部拆解总表.md §1–§3 |
| Enquiry 全表 | Enquiry-全部拆解总表.md · Enquiry查询模块地图.md |
| 继续演练 / 对照 | 只读演练循环 · 匹配技能与坑对照 |

## P0 → 技能 / SQL（门禁对照）

| P0 | 映射 |
|----|------|
| P0-1 无带数据 | 恢复包分类 · 模拟/恢复后检查清单.sql · L4 移交 |
| P0-2 内网不可达 | 多库连接与SUNERP依赖 · 清单/多库连接名.tsv · 开工手册 |
| P0-3 必须 WCF | WCF与启动预加载排障 · 编译与IIS运行时 · 登录链分析 |
| P0-4 多环境 config | 多库连接与SUNERP依赖 · 编译与IIS运行时 |
| P0-5 启动即 WCF | WCF与启动预加载排障 · GetLoginInfo哨兵与SysTable · 模拟/启动预加载与WCF拓扑.md |
| P0-6 localhost 路径 | 编译与IIS运行时 · WCF与启动预加载排障 |
| P0-7 customBinding GZip | 编译与IIS运行时 · WCF与启动预加载排障 |
| P0-8 登后 RoleFunction | RoleFunction菜单空 · 模拟/菜单与班次诊断.sql · Master-权限维护地图.md |
| P0-9 域自动登录 | 域登录LDAP与日志NLog |
| P0-10 LDAP 改工号 | 域登录LDAP与日志NLog · 密码哈希可复现 |
| P0-11 GetLoginInfo(-1) SYS | GetLoginInfo哨兵与SysTable · 模拟/登录门禁诊断.sql |
| P0-12 FailCnt≥99 | ProcessLogin门禁SQL · 模拟/登录门禁诊断.sql |
| P0-13 fnUTC8Now 到期 | ProcessLogin门禁SQL · 模拟/登录门禁诊断.sql |
| P0-14 mRoleFunction INNER 实质 | RoleFunction菜单空 · 模拟/菜单与班次诊断.sql |
| P0-15 MENU+ROOT | RoleFunction菜单空 |
| P0-16 SUNERP PitShift | 多库连接与SUNERP依赖 · 班次eCompShift与E3 |
| P0-17 mSysTable 空 | mSysTable与功能开关 · 模拟/业务列表与开关诊断.sql |
| P0-18 CRM 独立 | CRM-Wcf部署检查单 |
| P0-19 LDAP 10.1.100.11 | 域登录LDAP与日志NLog |
| P0-20 域启动自动登录 | 域登录LDAP与日志NLog |

## SSMS 诊断包（VERIFY）

1. `模拟/数据库分层就绪诊断.sql`（总览 L-DB0…6，优先）  
2. `模拟/登录门禁诊断.sql`  
3. `模拟/菜单与班次诊断.sql`  
4. `模拟/业务列表与开关诊断.sql`  
5. `模拟/恢复后检查清单.sql`  

## 一键刷新

```bash
cd docs/系统演练 && ./工具/跑一轮演练.sh
```
