# DICJ 变体 · Poker 中心 · EastBet/Telebet 外线流（纯静态）

> 承接码房 / 转码 / 代理摘要主路径。  
> 本册：**监管/场别变体（DICJ）**、**扑克中心**、**电投/EasyBet 外线** —— 都是「同菜单族、不同 FunctionCd / FlowCd / 预载过滤」。

---

## 0. 总览

| 模式 | 判定 / 入口 | 影响面 |
|------|-------------|--------|
| **DICJ** | 登录后 `Check_RoleFunction("VIEW","AGENT_SUMMARY_DICJ")` → `LoginInfo.wIsDICJ` | 币种仅 HKD、公司仅 macau、码房 TranType 裁剪、多模块 `_DICJ` 画面 |
| **Poker 中心** | `POKERCENTREDTL` / `POKERAGENTROLLLST` | 跳码房/借贷时带 Flow；请求在 **SUNERP** |
| **EastBet / Telebet** | `ParamIn.bFlowCd` + SysParam **`IS_EASYBET_V2`** | 码房/转码外线；币种必须与请求一致；写 Telebet/EasyBet 表 |

```text
主路径演示 ≠ DICJ 演示
  普通：FINANCIAL_CENTRE 全 TranType + 多币
  DICJ：FINANCIAL_CENTRE_DICJ 仅 CHIPB/CHIPI + 全局 HKD/macau 裁剪

外线演示 ≠ 本地码房手开
  必须有 bFlowCd 上下文 + 常依赖电投/SCM 库表
```

---

## 1. DICJ 变体

### 1.1 如何进入

```text
登录成功
  → LoginViewModel：
       LoginInfo.wIsDICJ = Check_RoleFunction("VIEW", "AGENT_SUMMARY_DICJ")
  → MainViewModel.SetDICJ()  （若 wIsDICJ）
```

**静态含义：** DICJ 不是单独 exe，而是**角色挂了 AGENT_SUMMARY_DICJ 的 VIEW** 后，客户端全局收紧。

### 1.2 SetDICJ 全局裁剪（客户端内存）

| 集合 | 动作 |
|------|------|
| SysInfo.CurrencyList / _All | 只留 **HKD** |
| SysInfo.UcCompany | 去掉 **CompNo=95** 与 **Location≠macau**；其余 AvailableCurr=HKD |
| SysInfo.vwCountry | 只留 **macau** |
| SysInfo.RollCombo | 只留 **CurrCode=HKD** |
| SysInfo.mLookup MCHIP | 只留 **HKD** |

→ 转码组合、公司下拉、币种在 **未连库前** 就被滤光。空库/错库时，DICJ 用户会先撞「只有 HKD/澳门」再撞业务空表。

### 1.3 平行 FunctionCd / 画面

| 主码 | DICJ 码 / 类 | 说明 |
|------|--------------|------|
| AGENT_SUMMARY | **AGENT_SUMMARY_DICJ** + `AgentSummary_DICJViewModel` | 查数易变体画面 |
| FINANCIAL_CENTRE | **FINANCIAL_CENTRE_DICJ** + `FinancialCentreViewModel_DICJ` | 码房变体 |
| COUNTERROLLING | **COUNTERROLLING_DICJ** | 账房转码变体 |
| MARKERDTLV2 等 | Marker*_DICJ View | 搜索/开贷跳转看 `wIsDICJ` |
| 报表 | `*_DICJ` Excel 模板 / Info | 输出模板不同 |

菜单授权需挂对应 `*_DICJ` FunctionCd，否则「有主菜单无 DICJ 菜单」或反过来。

### 1.4 码房 TranType / Action 裁剪

`FinancialTranTypeLst.Options_DICJ` / `FinancialActionTypeLst.Options_DICJ`：

| | 主站 Options | **Options_DICJ** |
|--|--------------|------------------|
| TranType | CHIPB, CHIPI, **MTHINTEREST, CAPITAL, FREEZE, HOLD**, (非 TelB 时 IOUSTORE, GROUPM) | **仅 CHIPB + CHIPI** |
| ActionType | CASH, NNCHIP, REPAYMENT, CHIPB, **MTHINTEREST, CAPITAL, FREEZE…** | 在加 MTHINTEREST 等**之前**截断 → **无月息/股本/冻/持等** |

**判决：** DICJ 码房「没有 Hold/月息面板」是**产品裁剪**，不是 eCapitalTran 空（FC3 仍可能，但 UI 根本进不去）。

### 1.5 AgentSummary_DICJ 行为差（静态摘录）

| 点 | 主 `AgentSummaryViewModel` | `_DICJ` |
|----|---------------------------|---------|
| FunctionCd 字段 | `AGENT_SUMMARY` | 构造里仍见 `AGENT_SUMMARY`（菜单码用 `AGENT_SUMMARY_DICJ` 开页） |
| 授权列表过滤 | 排除 ASSISTANT/MARKETNG/DIRECTOR/MDBOSS，BOSS 排序优先 | **排除 BOSS + MDBOSS** 显示 |
| 体量 | 更大（更多子块/入口） | 精简拷贝，共享同一套 GetAgentSummary* SP |

主事实仍是 **mAgent + 子 SP**（见三模块地图 §1）。DICJ 差在 **UI/权限/全局币地**，不是换一套库表。

### 1.6 必挂 DJ1–DJ7

| 码 | 条件 |
|----|------|
| DJ1 | 角色无 AGENT_SUMMARY_DICJ VIEW → 不进 DICJ 模式 |
| DJ2 | 进了 DICJ 但菜单无 FINANCIAL_CENTRE_DICJ 等 |
| DJ3 | 非 HKD 业务数据在 DICJ 下「消失」（客户端过滤） |
| DJ4 | 非 macau 公司被 Remove |
| DJ5 | RollCombo 无 HKD → 转码组合不存在（与 SV3 叠加） |
| DJ6 | 期望 Hold/月息 → DICJ 码房根本无入口 |
| DJ7 | 混用主站与 DICJ 菜单权限导致跳错 View |

---

## 2. Poker 中心

### 2.1 入口

| FunctionCd | VM | 说明 |
|------------|-----|------|
| **POKERCENTREDTL** | `PokerCentreDtlViewModel` | 扑克中心详情/审批弹层 |
| **POKERAGENTROLLLST** | `PokerAgentRollLstViewModel` | 代理扑克转码列表 |

请求/响应该在 **SUNERP**（与 Pit 类似的第二库依赖）：

| SP（SunERP） | 作用 |
|--------------|------|
| GetPokerTranCentreRequest / ByRowID | 请求头 |
| GetPokerTranCentreResponse_ByRowID | 响应分桶 |
| SetPokerTranCentre / Approval / Response | 写/批 |

### 2.2 响应分桶 → 跳码房

响应按类型进 UI 集合：

| 桶 | 含义 | 跳码房 bType / 上下文 |
|----|------|------------------------|
| ECHIP | 存卡类 | ECHIP_B |
| EIOU | 借贷 | EIOU |
| HOLD | 持 | HOLD_STORE |
| All | 全量 | |

```text
POKERCENTREDTL
  → LoadData (SUNERP 请求+响应)
  → 用户操作 Fund In/Out / 批
  → CreatePopup FinancialCentreView
       bFunctionCd = POKERCENTREDTL
       bAgentCodeIn / wCurrCode / wAmount / Card…
       bData.bType = ECHIP_B | HOLD_STORE | EIOU
  → 码房 Before_Save + SetChip/SetCapital（主路径）
  → TransferCentre FlowCd = POKERCENTREDTL（写路径扩展）
```

码房识别：

```csharp
ParamIn.bFunctionCd == "POKERCENTREDTL" || "POKERAGENTROLLLST"
```

→ 显示/动作收窄（类似 REQUEST/ROLLING Display）。

### 2.3 与 Marker / 一条龙

- `MarkerDtlV2` 从 Poker 开贷：`bFunctionCd == POKERCENTREDTL` 时部分 Auto 禁用、FlowCd 传入。  
- 退码默认金额等与普通 Marker 不同（注释 OP#25936）。  
- **SetRollingV2** 资金源可含 **POKER** 类型（见 0024 资金源桶）。

### 2.4 必挂 PK1–PK6

| 码 | 条件 |
|----|------|
| PK1 | SUNERP Poker 请求表空 / 连不上 |
| PK2 | 菜单无 POKERCENTREDTL |
| PK3 | 跳码房缺 Agent/币/金额 |
| PK4 | 码房 DICJ 裁掉 HOLD 但请求要 HOLD |
| PK5 | 审批 SetPokerTranCentreApproval 失败 |
| PK6 | 主库 eChip/eIOU 无对应可提行 |

---

## 3. EastBet / Telebet 外线流

### 3.1 开关

```text
IsEastBetNewFlow = SysInfo.GetLoginInfoSysParam("IS_EASYBET_V2", "")
  → "Y" 时走 TelebetDtl / 新报文字段（码房提交后段）
```

mSysTable / GetLoginInfo 系统参数；空库无参 → 默认旧流。

### 3.2 bFlowCd 字典（码房入口）

| bFlowCd | 语义 | 门禁要点 |
|---------|------|----------|
| Telebet / TelebetB | 电投 V1 | 币种=请求币；B 数要 BPlayRef |
| **Telebet_V2 / TelebetB_V2** | 电投 V2 | 同上 + 新会话 |
| **EasyBet** | EasyBet 出码 | 币种对齐；FundIn 选项 |
| **EasyBetWallet** | 钱包 | 专用提交分支 |
| **EasyBetWallet_V3** / **SCMv3_EasyBet** | SCM V3 | 同上 |
| SCMv3_APlay / SCMv3_BPlay | A/B 数 | Marker/存卡组合 |
| SCMv3_PropsChip | Props 码 | |
| BPlay | B 数 | |
| IVR_Chip_WithDrawal / transfer / ChipB_Roll | IVR | 提/转/出码 |
| PITREQUESTLST / ROLLCENTERDTL | 台桌/一条龙跳入 | 见 0024 |
| POKERCENTREDTL | 扑克 | 见 §2 |

### 3.3 Before_Save 外线专条（回顾）

- **#13** 外线：金额币种必须 = `ParamIn.wCurrCode`（Area O 看 To 币）。  
- TelebetB：缺 BPlay 单号失败。  
- 会话占用：RollTran 已绑其它 Session。  
- 成功写：`SetChipTran` / Mapping / **`SetTelebetTranDtl`** / Props 等；表如 **eTelebetTran**、**eTelebetTranDtl**、**eTelebetTranInfo_EasyBet**、**telb.eEasyBet***。

### 3.4 与账房转码

`CounterRolling` 同样吃 Telebet/BPlay/CustExtRoll 的 `RollingModel.bFlowCd`，校验币种与 BPlayRef（0025 C10）。

### 3.5 必挂 EB1–EB8

| 码 | 条件 |
|----|------|
| EB1 | 无 bFlowCd 当外线开 → 走本地逻辑错位 |
| EB2 | IS_EASYBET_V2 与真实 SCM 版本不一致 |
| EB3 | 币种与请求不一致（#13） |
| EB4 | eTelebet* / EasyBet 会话空 |
| EB5 | BPlay 单无效（SetRolling Invalid BPlay） |
| EB6 | IVR 密码/授权失败 |
| EB7 | 外线服务/API 不可达（WCF 外） |
| EB8 | DICJ 仅 HKD 与外线多币请求冲突 |

---

## 4. 三模式交叉判决

| 现象 | 先判 |
|------|------|
| 登录后币种只剩 HKD、公司变少 | **wIsDICJ**（DJ*） |
| 码房没有月息/Hold 按钮 | DICJ Options 裁剪，不是 FC2 |
| 扑克请求列表空 | **SUNERP** PK1，不是 eChip 空 |
| 扑克能开码房但提交币种错 | EB3 / 请求币 |
| EasyBet 提款失败、本地手开成功 | 缺 FlowCd 或 Telebet 表（EB1/EB4） |
| 主站用户看到 DICJ 菜单 | 角色误挂 AGENT_SUMMARY_DICJ VIEW |

```text
演示数据优先级（外线/扑克）：
  1) 主路径登录+码房 CHIPB
  2) 若测 DICJ：角色 VIEW + 仅 HKD/macau 主数据
  3) 若测 Poker：SUNERP 请求行 + 主库可提余额
  4) 若测 EasyBet：mSysTable IS_EASYBET_V2 + eTelebet*/会话 + 匹配币
```

---

## 5. VERIFY（有库）

```sql
-- DICJ 角色
-- mRoleFunction 是否含 FunctionCd='AGENT_SUMMARY_DICJ' AND ActionType 含 VIEW

-- 系统参数
SELECT wItemCode, wValue FROM mSysTable
WHERE wItemCode IN ('IS_EASYBET_V2','IS_EASYBET');  -- 以实际 ItemCode 为准

-- 扑克（SUNERP）
-- SELECT TOP 20 * FROM …PokerTranCentre… ORDER BY UpdDT DESC;

-- 电投
SELECT TOP 20 * FROM eTelebetTran ORDER BY wUpdDt DESC;  -- 列名以库为准
SELECT COUNT(*) FROM eTelebetTranInfo_EasyBet;
```

---

## 6. 源码锚点

| 项 | 路径 |
|----|------|
| wIsDICJ | `LoginViewModel`（VIEW AGENT_SUMMARY_DICJ） |
| SetDICJ | `MainViewModel.SetDICJ` |
| 码房选项 | `FinancialTranTypeLst` / `FinancialActionTypeLst` Options_DICJ |
| 摘要 DICJ | `AgentSummary_DICJViewModel` |
| 码房 DICJ | `FinancialCentreViewModel_DICJ` |
| 扑克中心 | `PokerCentreDtlViewModel`；SunERP `*PokerTranCentre*` |
| 扑克报表 | [**Poker报表-FunctionCd拆片.md**](./Poker报表-FunctionCd拆片.md) |
| EastBet 流 | `FinancialCentreViewModel` bFlowCd switch；`IS_EASYBET_V2` |
| 表 | `eTelebet*`、`telb.eEasyBet*`、`eTelebetTranInfo_EasyBet` |

---

## 7. 未展开（可下轮）

- ExecuteQueProcs Windows 服务名 / 调度  
- SetSettleItemSetGenerate 内部 RollType 展开  
- Marker_DICJ / 报表 DICJ 模板字段 diff  
- ~~SCMv3 API 报文与 WebAPI 控制器对照~~ → **[SCMv3-bFlowCd对照.md](./SCMv3-bFlowCd对照.md)**
