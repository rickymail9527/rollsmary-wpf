# Enquiry 模块 · 全部拆解总表（纯静态）

> 覆盖 `RollsMary.Enquiry` 全部业务 ViewModel。  
> 深拆文档见各链；本表是总索引。

---

## 总览

| FunctionCd | 文档 | 主事实表 | WCF 面 | 备注 |
|------------|------|----------|--------|------|
| ROLLINGENQUIRY | GetRollEnq 字典 + UI 对照 | eRollTran* | Enquiry/Rolling | 多公司 |
| IOU_IOENQUIRY | IOU_IOEnquiry 拆解 | **eIOUTran** | Enquiry | 列表几乎只用 TDate |
| （Marker OsList/Rpt） | Marker 字典 | eSpecialIOU / eIOU | Marker | 非 Enquiry 程序集 |
| TRANLOGENQUIRY | TranLog 拆解 | eTranLog | Enquiry | 默认登录班次窗 |
| SMS* 七码 | SMS 多壳拆解 | eSMS + **SUNERP.SMS** | Enquiry | normal 排除特殊 |
| SETTLECOMMISIONENQUIRY | 月结佣金拆解 | eSettleItemSet | Enquiry | 设定表 |
| **APIAUTHTRANENQUIRY** | 下文 §1 | **eApiAuthTran** | Enquiry | 写死 SUN 转账中心 |
| **CISCOACTIONHISENQUIRY** | 下文 §2 | **eTelRequest** + ePushData | Enquiry | 电话记录；DETAIL 动作 |
| CISCOACTIONHISENQUIRYDTL | 随明细 | eTel* / IVR Dtl | Enquiry | 弹层 |
| **POTEROLLINGAGENENQUIRY** | 下文 §3 | eRoll* + 信贷/资金 | Enquiry | 类型 A/B/C/D；周跨度=6 天 |

---

## §1 ApiAuthTranEnquiry

### 链

```text
APIAUTHTRANENQUIRY
  → 代理 + 日期期间 + 分页
  → GetApiAuthTran → spq.GetApiAuthTran
  → 选中/自动 LoadDtl → GetApiAuthTranDtl
```

### UI → 参数

| UI | 参数 |
|----|------|
| 代理 | pAgentCodeIn（可空=全） |
| 日期从–到 | pFromDate / pToDate |
| 分页 | PageNum/Size（列表与明细各一套 pager） |

### SP 硬过滤（静态关键）

```text
eApiAuthTran (∪ arch)
  INNER mAgent (本户)
  INNER mAgent (授权户 wAgentCodeIn_Auth)
WHERE wType = 'SUN'
  AND wProcessType = 'setTransferCentre'
  AND 日期 [From, To+1日)
```

明细：`eApiAuthTranDtl` 按主表关联。

### 必挂码 A1–A6

| 码 | 条件 |
|----|------|
| A1 | eApiAuthTran 空 |
| A2 | 无 Type=SUN + ProcessType=setTransferCentre 行 |
| A3 | 授权代理码在 mAgent 不存在（INNER） |
| A4 | 日期窗外 |
| A5 | 代理过滤过严 |
| A6 | arch 策略导致旧数据不可见 |

---

## §2 CiscoActionHisEnquiry（电话记录）

### 链

```text
CISCOACTIONHISENQUIRY
  → 默认日期 = LoginInfo 班次窗（同 TranLog）
  → GetCiscoActionHistory_Enquiry → spq.GetCiscoActionHistory_Enquiry
  → DETAIL 动作码 → 弹层
       GetCiscoActionHistoryDtl_Enquiry(pGuid)
       或 IVR Dtl（Dtl ViewModel）
```

### UI → 参数

| UI | 参数 |
|----|------|
| 代理 | pAgentCodeIn（可含下线） |
| 电话 | pTelNo (wText1) |
| 类型列表 | pType：CLICK_TO_DIAL / CALLER_DISPLAY… |
| 成功与否 | pIsSuccess (UcList2) |
| GUID | pGuid (wText2) |
| 分机入 | pTelExt_In (wText3) |
| 日期 | pDateFrom/To ← 班次窗默认 |
| 线组 | LoginInfo.wLineGrp |
| 分页/导出 | PageSize 可 9999999 |

### 主表

| 表 | 作用 |
|----|------|
| **eTelRequest** (+ arch.vwTelRequest) | 电话请求主 |
| **ePushData** (+ arch) | 状态推送/成败 |
| **mAgent** | 代理维 |

### 必挂码 C1–C7

| 码 | 条件 |
|----|------|
| C1 | eTelRequest 空（未打过 ClickToDial 等） |
| C2 | 登录班次窗空 → 默认日期废 |
| C3 | 类型/成功过滤过严 |
| C4 | 线组过滤 |
| C5 | 明细无 Guid 匹配 |
| C6 | DETAIL 动作未授权 |
| C7 | DTMF 列仅 Administrator / IT NETWORK TEAM 角色可见 |

---

## §3 PoteRollingAgenEnquiry（潜力/名单类转码代理）

### 链

```text
POTEROLLINGAGENENQUIRY
  → List1 类型 A/B/C/D + 日期 + 代理多选 ListBox + 账户类型
  → GetPotentialAgent (spq.GetPotentialAgent)
  → 类型 C：强制 日期跨度 == 6 天，否则 InvalidYearMth
  → 类型 C 多周批加载 LoadPotentialRollingAgentType
```

### 类型语义（SP 注释）

| pType | 含义（注释） |
|-------|----------------|
| **A** | 上月转码过亿今月不过名单 |
| **B** | 批额超 1 千万转码不过亿名单 |
| **C** | 无批额本週转码过亿；UI 要求 **恰好 6 天** 窗 |
| **D** | 无批额本月转码过亿 |

### 主数据（SP 内）

| 表 | 作用 |
|----|------|
| 转码明细 **eRollTranDtl** + **eRollTran** (+arch) | 转码量 |
| **eCreditTran** (+arch) | 批额/信贷 |
| **eCapitalTran** (+arch) | 资金 |
| **mAgentLevel** | 层级展开 |
| mAgent 等 | 展示 |

### 必挂码 P1–P8

| 码 | 条件 |
|----|------|
| P1 | 无 eRoll* / 信贷事实 | 
| P2 | 类型 C 但日期不是 6 天 | 直接提示非法，不查 |
| P3 | 日期缺 | MsgInfoDateMissing |
| P4 | 名单规则阈值（亿/千万）无命中 | 0 行「正常」 |
| P5 | 代理 List 空/线组 | 收窄 |
| P6 | 账户类型 List2 过滤 | 0 |
| P7 | 周批加载只取 WkRolling>0 种子 | 首周 0 则列表空 |
| P8 | arch/UseArch 策略 | 旧月无数据 |

---

## 统一判决口诀（全部 Enquiry）

```text
1) 菜单 FunctionCd 有 MENU 授权吗？
2) 点的是哪条菜单（SMS 尤其）？
3) 主事实表是哪张？（不要混 eIOU / eSpecialIOU / eRoll / eSMS / eTel / eApiAuth / eSettle）
4) 默认日期从哪来？（班次窗 / 近3天 / 当前月 / 用户选）
5) 有无写死业务类型？（ApiAuth 的 SUN+setTransferCentre）
6) 有无跨库？（SMS→SUNERP.SMS）
7) 再谈过滤过严
```

---

## 相关分册

| 已有深拆 | 路径 |
|----------|------|
| 转码 | `GetRollEnq-表级字典与空库必挂.md` · `转码查询UI到SP对照.md` |
| IO 查询 | `IOU_IOEnquiry-UI到SP拆解.md` |
| Marker **报表** | `Marker借贷-表级字典与空库必挂.md` |
| Marker **业务列表** | `Marker模块-列表与报表地图.md`（MarkerLst/Special/Credit） |
| 日志 | `TranLogEnquiry-UI到SP拆解.md` |
| SMS | `SMSEnquiry-多FunctionCd拆解.md` |
| 月结佣金 | `SettleCommisionEnquiry-拆解.md` |
| 本文 | ApiAuth / Cisco / PoteRolling |
