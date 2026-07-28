# Enquiry 查询模块地图（纯静态 · 全覆盖）

> 程序集：`RollsMary.Enquiry`  
> **总表（含未单开分册的三模块）：** [`Enquiry-全部拆解总表.md`](./Enquiry-全部拆解总表.md)

---

## 1. 统一模式

```text
菜单 FunctionCd → XxxEnquiryViewModel
  → SearchPanel(FunctionCd) → SEARCH
  → LoadData → *Rt → EnquiryService → spq.*
  → Grid（± 明细 / 弹层）
```

---

## 2. 全员状态

| ViewModel | FunctionCd | 深度 | 文档 |
|-----------|------------|------|------|
| RollingEnquiryViewModel | ROLLINGENQUIRY | 深 | GetRollEnq 字典 + 转码 UI 对照 |
| IOU_IOEnquiryViewModel | IOU_IOENQUIRY | 深 | IOU_IOEnquiry-UI到SP拆解 |
| TranLogEnquiryViewModel | TRANLOGENQUIRY | 中 | TranLogEnquiry-UI到SP拆解 |
| SMSEnquiryViewModel | SMS* 七码 | 深 | SMSEnquiry-多FunctionCd拆解 |
| SettleCommisionEnquiryViewModel | SETTLECOMMISIONENQUIRY | 中 | SettleCommisionEnquiry-拆解 |
| ApiAuthTranEnquiryViewModel | APIAUTHTRANENQUIRY | 中 | **Enquiry-全部拆解总表 §1** |
| CiscoActionHisEnquiryViewModel | CISCOACTIONHISENQUIRY | 中 | **总表 §2** |
| CiscoActionHisEnquiryDtlViewModel | CISCOACTIONHISENQUIRYDTL | 随主 | 总表 §2 明细/IVR |
| PoteRollingAgenEnquiryViewModel | POTEROLLINGAGENENQUIRY | 中 | **总表 §3** |

**Enquiry 业务 VM：无剩余未拆项。**

---

## 3. 主事实表速查

| 模块 | 主表 |
|------|------|
| 转码 | eRollTran / Dtl / Ratio |
| IO 查询 | eIOUTran |
| Marker OsList | eSpecialIOUTran |
| 资料日志 | eTranLog |
| SMS | eSMS + SUNERP.SMS |
| 月结佣金 | eSettleItemSet |
| Api 授权 | eApiAuthTran(+Dtl) |
| 电话记录 | eTelRequest + ePushData |
| 潜力代理 | eRoll* + eCreditTran + eCapitalTran |

---

## 4. 判决

见总表「统一判决口诀」。
