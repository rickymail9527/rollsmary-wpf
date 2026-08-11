# 循环状态（离线收口）

- 更新：2026-07-27 **0068 · 业务扩量（多户多单）**
- 约束：仅 `docs/**`  
- **离线状态：完成** — 见 `../离线自治完成报告.md`  
- **环境：** AGENT**11** · eIOU/eRoll/eChipI/B **各11** · Hold/Freeze/Credit **6** · e2e 主探针仍适用  
- **总计划：** …0067 关闭 · **0068 合成业务加量**（非 bak）  
- **移交（人侧）：** L4 · **真 bak** · 正式 Set*  
- **明白度：** `模拟/模块明白度清单.md` · **禁止**宣称全模块已懂 / L4  
- **Settlement 口径：** 设定 / 出粮 / 转码 三表分离；干净库空 = E1  
- **SCMv3 口径：** 入站 WebAPI.SCM ≠ 出站 SCMv3_API_URL；无请求行 = E1/API1  
- **Master 口径：** 配置写 mRole/mRoleFunction；读链见空菜单；RF7 鸡生蛋  
- **Accounting/报表口径：** 业务 VM ≠ 报表壳；REPORT 授权 + mParam；ExRpt 发现法  
- **队列口径：** CallExeProcs 类型目录；佣金仅 SP；SMS 需通道  
- **Rolling 报表：** ROLLING1/2…；eRoll 空=E1  
- **GlVou/月结：** 总账 ≠ SetMthEndInfo；**余额符号/BS·P&L 与 CreateRec·TryRun 见 BalUpdate 册**  
- **IOU/Store 报表：** RMARKER*/CHIP*；eIOU vs eChip；DICJ HKD  
- **Operate 报表：** ROPERATE*/RFOREIGN*；OPDB 公司  
- **Telebet/SCMv3 报表：** 好E vs E城；pTelbTranVer  
- **MD 杀数：** RMDWINLOSSRPT V1–V5  
- **Poker 报表：** 五码；业务中心 ≠ 报表  
- **KPI-MD：** 期间佣/业绩；SetProcessMDKPIComm；KPI1–KPI10  
- **BalUpdate/SetMthEnd：** add\|delete 符号；AcctGrp≤4 BS vs P&L；CreateRec/TryRun/Location；BM1–BM16  
- **L4–L5：** **不宣称 L4**；L5 仅 **演示 sqlcmd 列表**（非正式写 / 非生产包）  
- **选项 B + 自治种子：** 户口/转码/借贷/码房 I·B·Hold·Freeze/**一条龙**/eCredit 行 · e2e 11/11  


## 进度

| 级别 | 状态 | 说明 |
|------|------|------|
| **L0 地图** | ✅ 完成 | 清单/模拟/架构全说明书 |
| **L1 连接** | ✅ 完成（文档） | 如何指远程 SQL / 多库 TSV；**未**真连 |
| **L2 结构** | ✅ 完成（文档） | 恢复包分类、分析脚本、空库边界 |
| **L3 登录逻辑** | ✅ 完成 | 静态技能齐 + **Docker：ProcessLogin/GetLoginInfo/RF 实测成功** |
| **L4 真连** | ⏳ **移交** | 需客户端 WCF/IIS VERIFY（sqlcmd ≠ L4） |
| **L5 画面数据** | ✅ **演示 sqlcmd 关闭** | e2e 列表非空；**非正式写 / 非 L4 画面** |
| **离线自治** | ✅ **关闭** | `离线自治完成报告.md` |

## 入口

| 角色 | 文件 |
|------|------|
| 症状索引 | `技能/INDEX.md`（含 **P0 全表映射**） |
| 坑总表 | `发现问题清单.md` |
| 架构搭建 | `架构与搭建全说明书.md` |
| 短步骤 | `开工手册.md` |
| 本 GOAL | `GOAL.md` |
| 完成报告 | `演习完成报告.md` |
| **离线自治完成** | **`../离线自治完成报告.md`** |

## 0010 薄项（已关闭）

| 项 | 状态 |
|----|------|
| SearchPanel | ✅ 技能 |
| UPDATE_ENDPOINT | ✅ 技能 |
| 注释 exec 批量 | ✅ 工具+清单 |
| 其它 Enquiry 逐页 SP | **明确不在 L0–L3**（SearchPanel 模式 + 转码样例足够脊柱） |

## 无未关闭的离线必做项（登录脊柱）

登录脊柱 L0–L3 无强制剩余项。  
**新开范围（干净环境总计划）：** 优先 P1 拓扑 + 源控结构部署剧本；P3 按 backlog 点名深挖。

后续只接受：

1. 执行总计划 P1–P3（只写 docs）  
2. 用户提供干净 SQL 输出 → 记结构/E1（不伪造 L5）  
3. 用户点名新业务模块 → 新开静态地图  

## VERIFY 包（L4–L5 用户执行）

**总入口：** [`模拟/L4-L5-VERIFY一页纸.md`](../模拟/L4-L5-VERIFY一页纸.md)（V1–V9 顺序 + 贴回格式）

1. `模拟/恢复后检查清单.sql`  
2. `模拟/登录门禁诊断.sql`  
3. `模拟/菜单与班次诊断.sql`  
4. `模拟/业务列表与开关诊断.sql`  
5. `模拟/数据库分层就绪诊断.sql`（可选）  
6. 浏览器 `…/RollsMary.Wcf/Services/CoreService.svc`  
7. 可选 CRM HealthCheck / IM；佣金查 Queue 服务  
8. 失败：`logs\`、`requestLogs\`  
9. 外网避免 suncity-group 域  

## 循环日志

0001–0011 见同目录（离线登录脊柱关闭于 0011）。  
**0012**：`0012-编译循环.md` — 本机 Linux **静态编译链演习**已跑：

| 门禁 | 结果 |
|------|------|
| G1 sln 可解析 | ✅ |
| G2 Core/Wcf/Data/Share | ✅ |
| G3 最小链 ProjectReference | ✅ |
| G4 nuget packages/ | ❌ 未 restore |
| G5 msbuild | ❌ 无 Windows 工具链 |

报告：`清单/编译循环演习报告.md`  
复跑：`python3 docs/系统演练/工具/编译循环演习.py`

**0013**：数据库分层推理（只读）

| 层 | 要点 |
|----|------|
| L-DB2 | ProcessLogin ≈ mUsr + LineGrp |
| L-DB3–5 | GetLoginInfo + 菜单 + 班次 |
| L-DB6 | **SUNERP.PitShift 跨库** |
| 入口 | `技能/数据库分层推理.md` · `模拟/数据库分层就绪诊断.sql` |

**0014**：纯静态表字典（不连库）

| 文档 | 内容 |
|------|------|
| `模拟/空库静态推演一页纸.md` | 总时间线 + 必挂矩阵 |
| `模拟/GetLoginInfo-表级字典与空库必挂.md` | S0–S12 + K1–K8 |
| `模拟/GetRollEnq-表级字典与空库必挂.md` | eRoll* INNER + R1–R10 |

**0015**：ProcessLogin 一页纸 + 借贷 Marker 字典

| 文档 | 码 |
|------|-----|
| `ProcessLogin-状态机一页纸.md` | L1–L8 |
| `Marker借贷-表级字典与空库必挂.md` | M1–M10；OsList=eSpecialIOUTran |

**0016**：空菜单一页纸 + 最小数据概念清单

| 文档 | 内容 |
|------|------|
| `RoleFunction-空菜单一页纸.md` | F1–F8 |
| `最小数据概念清单-按L-DB层.md` | L-DB1…8 数据形状（非 INSERT 脚本） |

**0017**：启动调用序 + 配置双轨深挖

| 文档 | 内容 |
|------|------|
| `启动预加载调用序-深挖.md` | 构造/重连/登后第二波；统一 ConnectTimeOut |
| `配置双轨-深挖.md` | 客户端 Endpoint vs DbConfig vs Settings；C1–C8 |
| `清单/启动预加载与端点摘录.txt` | 自动摘录 |

**0018**：OnLogin 全链路 + Enquiry 地图

| 文档 | 内容 |
|------|------|
| `OnLoginCommand-登录点击全链路.md` | 点击登录逐步；失败文案分界 |
| `Enquiry查询模块地图.md` | Enquiry VM/FunctionCd 清单 |

**0019**：IOU_IO + TranLog 拆解

| 文档 | 要点 |
|------|------|
| `IOU_IOEnquiry-UI到SP拆解.md` | eIOUTran；列表 `wDate < TDate` 忽略 FDate；Dtl pType 空 |
| `TranLogEnquiry-UI到SP拆解.md` | eTranLog；默认日期=登录班次窗 |

**0020**：SMS + 月结佣金

| 文档 | 要点 |
|------|------|
| `SMSEnquiry-多FunctionCd拆解.md` | 7 菜单一壳；normal 排除特殊；eSMS∪SUNERP.SMS |
| `SettleCommisionEnquiry-拆解.md` | eSettleItemSet；年月+代理档 |

**0021**：Enquiry **全部**拆完

| 文档 | 内容 |
|------|------|
| `Enquiry-全部拆解总表.md` | 全员表 + ApiAuth/Cisco/PoteRolling 专节 |
| `Enquiry查询模块地图.md` | 无剩余未拆 VM |

**0022**：Marker 业务列表地图（非 Enquiry）

| 文档 | 内容 |
|------|------|
| `Marker模块-列表与报表地图.md` | MARKERLST / Special F-Y / Credit / 报表衔接 |

**0023**：Agent 摘要 + 码房 + Rolling 中心（三模块）

| 文档 | 内容 |
|------|------|
| `Agent-码房-Rolling三模块地图.md` | AGENT_SUMMARY / FINANCIAL_CENTRE / ROLLCENTERLST；AS/FC/RC 必挂码 |

**0024**：一条龙详情 / 台桌请求 / 码房写门禁

| 文档 | 内容 |
|------|------|
| `ROLLCENTERDTL-Pit-码房提交门禁.md` | 资金源类型；Save_Checking；SetRollingV2；Pit→分流；Before_Save；SetChip/SetCapital |

**0025**：SetRollingV2 状态机 · 账房 CounterRolling 对照

| 文档 | 内容 |
|------|------|
| `SetRollingV2状态机与CounterRolling对照.md` | P0–P20；Err 1/3/4/9/999；Que 佣金；COUNTERROLLING vs 一条龙 |

**0026**：eQueProcs 佣金队列 · SetRolling vs V2

| 文档 | 内容 |
|------|------|
| `eQueProcs佣金队列与SetRolling对照.md` | SETSETTLEITEMSET→Generate；ExecuteQueProcs；Q1–Q8；账房 SetRolling 错误文案 |

**0027**：DICJ 变体 · Poker 中心 · EastBet/Telebet

| 文档 | 内容 |
|------|------|
| `DICJ变体-Poker中心-EastBet外线流.md` | wIsDICJ 裁剪；码房仅 CHIPB/I；Poker SUNERP；bFlowCd 字典 |

**0028**：ExecuteQueProcs 宿主 · Generate 展开

| 文档 | 内容 |
|------|------|
| `ExecuteQueProcs宿主与SettleItemSetGenerate展开.md` | QueueService；10s Timer；mRollType×期×层级；H/G 必挂 |

**0029**：L4–L5 VERIFY 移交一页纸

| 文档 | 内容 |
|------|------|
| `L4-L5-VERIFY一页纸.md` | V1–V9；L5 矩阵；CallExeProcs + ProcsType 附录 |

**0030**：Marker_DICJ 与报表模板

| 文档 | 内容 |
|------|------|
| `Marker_DICJ与报表模板对照.md` | MARKERLST_DICJ / MARKERDTLV2_DICJ；同 SP；报表 HKD 硬滤；MD1–MD8 |

**0031**：干净环境总计划初始化  

**0032**：P1 拓扑 + 源控结构部署剧本

| 文档 | 内容 |
|------|------|
| `干净环境拓扑一页纸.md` | 组件矩阵；降级档 D0–D5；T0–T7 |
| `源控结构部署剧本.md` | 库序/对象序；RedGate；结构 VERIFY；非 L5 |

**0033**：P1-3 结构就绪诊断

| 文档 | 内容 |
|------|------|
| `结构就绪诊断.sql` | L2c-0..9；登录/业务 OBJECT_ID；行数 0=OK；structure_verdict |

**0034**：P1-4 登录最小集 vs 列表最小集

| 文档 | 内容 |
|------|------|
| `登录最小集与列表最小集对照.md` | E0–E4；两套集合；现象表；干净环境口径 |
| `空库静态推演一页纸.md` | 重写收口；链对照文档 |

**0035**：P2 干净环境登录路径

| 文档 | 内容 |
|------|------|
| `干净环境-登录路径推演.md` | 配置→WCF→SHA1→ProcessLogin；L1–L8；文案分界 |
| `L4-L5-VERIFY一页纸.md` 附录 C | 干净库各步期望 |

**0036**：P3 Settlement

| 文档 | 内容 |
|------|------|
| `Settlement出粮与佣金设定地图.md` | SETTLEITEMSET / SETTLETRAN*；eSettleItemSet vs eSettleTran；SI/ST 码 |

**0037**：P3 SCMv3 ↔ bFlowCd

| 文档 | 内容 |
|------|------|
| `SCMv3-bFlowCd对照.md` | WebAPI.SCM V3→SP→bFlowCd→码房回呼；EB/API 必挂 |

**0038**：P3 Master 权限维护

| 文档 | 内容 |
|------|------|
| `Master-权限维护地图.md` | ROLE/USR/SYSTABLE；SetRole+SetRoleFunction；RF1–RF10 |

**0039**：P3 Accounting / 报表 FunctionCd

| 文档 | 内容 |
|------|------|
| `Accounting-报表FunctionCd地图.md` | Accounting 全 VM；REPORTSUMMARY 管道；AR1–AR10 |

**0040**：P3 CallExeProcs / SMS 类型

| 文档 | 内容 |
|------|------|
| `CallExeProcs-SMS类型表.md` | 全 case 分类；Ext1/Retry；SETSETTLEITEMSET；QE1–QE10 |

**0041**：Rolling 报表拆片

| 文档 | 内容 |
|------|------|
| `Rolling报表-FunctionCd拆片.md` | ROLLING1/2/LIST/DAILY/SHARE/OPENPLACE；RR1–RR10 |

**0042**：GlVou · 月结状态机

| 文档 | 内容 |
|------|------|
| `GlVou-月结状态机地图.md` | GlVouCUD RecordState；BalUpdate；SetMthEndInfo；GV1–GV10 |

**0043**：IOU / Store 报表拆片

| 文档 | 内容 |
|------|------|
| `IOU-Store报表-FunctionCd拆片.md` | RMARKER*/RSPEC*/CHIP*；pType 分流；IS1–IS10 |

**0044**：Operate 营运报表拆片

| 文档 | 内容 |
|------|------|
| `Operate报表-FunctionCd拆片.md` | ROPERATE*/RFOREIGN*/RCOMPWINLOSS*；OPDB 公司；OP1–OP10 |

**0045**：Telebet / SCMV3 报表拆片

| 文档 | 内容 |
|------|------|
| `Telebet-SCMV3报表-FunctionCd拆片.md` | RETELEBT*/TELEBWALLET*/SCMV3；TB1–TB10 |

**0046**：MD 杀数报表拆片

| 文档 | 内容 |
|------|------|
| `MD杀数报表-FunctionCd拆片.md` | RMDWINLOSSRPT V1–V5；邻码 KPI；MD1–MD10 |

**0047**：Poker 报表拆片

| 文档 | 内容 |
|------|------|
| `Poker报表-FunctionCd拆片.md` | 五 POKER* 报表码；业务中心边界；PKR1–PKR10 |

**0048**：KPI MD 报表拆片

| 文档 | 内容 |
|------|------|
| `KPI-MD报表-FunctionCd拆片.md` | KPIMD* 期间报；SetProcessMDKPIComm；KPI1–KPI10 |

**0049**：BalUpdate / SetMthEnd 分支地图 · **离线残留收口**

| 文档 | 内容 |
|------|------|
| `BalUpdate-SetMthEnd分支地图.md` | 借贷符号；BS/P&L；CreateRec·TryRun·Location；DailyTryRun；SETMTHENDINFO；BM1–BM16 |

**离线深度分析状态：** P0–P3 + 报表拆片 + 本残留 **已关闭**。L4–L5 仍仅移交（无有数库不宣称跑通）。
