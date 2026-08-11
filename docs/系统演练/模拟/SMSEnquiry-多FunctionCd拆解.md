# SMSEnquiry · 多 FunctionCd 壳拆解（纯静态）

> VM：一个 `SMSEnquiryViewModel` 服务多条菜单  
> API：`EnquiryInfo.GetSMS` → `spq.GetSMS`  
> 事实：`eSMS` + `arch.vwSMS` + **`SUNERP.dbo.SMS`**（及 Dtl 同源三件套）

---

## 1. 菜单码 → 内部类型 → SP 模式

`InitPage()` 按 `MenuFunctionCd` 设 `__smsType` 与 `FunctionCd`：

| 菜单 FunctionCd | __smsType | EnquiryInfo 改写 pSMSType | _isSpecial |
|-----------------|-----------|---------------------------|------------|
| SMSENQUIRY | normal | `""` | **N**（排除特殊类） |
| CRMSMSENQUIRY | crm | `%CRM%` | Y |
| TELBSMSENQUIRY | telb | `%SMS_TELB_%` | Y |
| OPERATESMSENQUIRY | operate | `SMS_OPERATE_%` | Y |
| FOREIGNSMSENQUIRY | foreign | `SMS_FOREIGN_%` | Y |
| SCMV3SMSENQUIRY | scmv3 | `%SMS_SCMV3_%` | Y |
| BPLAYSMSENQUIRY | bplay | `SMS_BPLAY_%` | Y |

权限：`SMS_MANUAL` 动作绑 **当前 FunctionCd**（各菜单各授）。  
Admin 线：`wText6 == "#" + AdminAccessCode + "#"` 可显示 SearchPanel 第 5 项（线组相关可见性）。

---

## 2. LoadData → GetSMSRt

| UI | Rt 字段 |
|----|---------|
| 公司/厅柜 | pCompNo；Comp=0 时 Cage 置空 |
| RoomId | 选中公司 wRoomId（拼序号用） |
| 代理 | pAgentCodeIn |
| 日期 | pFromDate/pToDate；默认 **UTC+8 今天-3 天 ~ 明天** |
| 类型列表 UcList1 | pType（各菜单不同 Option 列表） |
| 状态 UcList2 | pStatus |
| 消息/电话 | pMessage / pTel(wText2) |
| 登录线组 | pLineGrp |
| pSMSType | 见上表 __smsType（进 Info 再改写） |
| 分页 | PageNum/Size |

---

## 3. SP `spq.GetSMS` 要点

### 数据源（三源并集）

```text
eSMS  ∪  arch.vwSMS  ∪  SUNERP.dbo.SMS
eSMSDtl ∪ arch.vwSMSDtl ∪ SUNERP.dbo.SMSDtl
```

→ **SMS 查询静态依赖 SUNERP.SMS** 可能性高（与登录 GetLoginInfo 类似跨库）。

### 模式

| @pIsSpecialType | 行为印象 |
|-----------------|----------|
| **Y** | `wType like @pSMSType`（及 CRM/TELB 额外 like 分支） |
| **N**（normal） | **排除** OPERATE/BPLAY/TELB/CRM… 等特殊前缀，只剩「普通」短信 |

### 过滤

公司/厅柜/代理/线组/日期/消息/状态/分页等（详见 SP 中后段 WHERE）。

---

## 4. 空库 / 过滤必挂（S 码）

| 码 | 条件 | 后果 |
|----|------|------|
| S1 | eSMS+arch+SUNERP.SMS 皆空 | 必 0 |
| S2 | 无 SUNERP 且主库无 SMS | 查询炸或残 |
| S3 | normal 模式把业务 SMS 全排除 | 「有短信查不到」 |
| S4 | 菜单是 CRM 但类型 like 不匹配 | 0 |
| S5 | 日期默认仅近 3 天 | 旧短信 0 |
| S6 | Comp/Cage/Agent/Line 过严 | 0 |
| S7 | 对应 FunctionCd 无菜单权限 | 进不去 |
| S8 | SMS_MANUAL 未授 | 手工相关功能死 |

---

## 5. 与其它模块

| | SMS | 转码 | IO 查询 |
|--|-----|------|---------|
| 跨库 | **SUNERP.SMS** | Telebet 支线 | arch IOU |
| 多菜单一壳 | **强** | 弱 | 弱 |
| 默认日期 | 近 3 天 | UI 自选 | TDate 上界坑 |

---

## 6. 判决

```text
SMS 0 行
  1) 哪个菜单码 → special 模式 vs normal 排除
  2) eSMS / SUNERP.SMS 有没有行
  3) 日期是否只剩 3 天窗
  4) 公司厅柜代理线组
```
