# 循环 0021 — Enquiry 全部拆完

## 产出

- `模拟/Enquiry-全部拆解总表.md`（含 ApiAuth / Cisco / PoteRolling 专节）
- 更新 Enquiry 地图：无剩余「仅地图级」业务 VM
- INDEX / STATE / 空库一页纸 / README

## 覆盖清单

| VM | 状态 |
|----|------|
| RollingEnquiry | ✅ 先前 |
| IOU_IOEnquiry | ✅ |
| TranLogEnquiry | ✅ |
| SMSEnquiry | ✅ |
| SettleCommisionEnquiry | ✅ |
| ApiAuthTranEnquiry | ✅ 本轮 |
| CiscoActionHisEnquiry(+Dtl) | ✅ 本轮 |
| PoteRollingAgenEnquiry | ✅ 本轮 |

## 本轮要点

1. ApiAuth：硬过滤 `SUN` + `setTransferCentre`；双 mAgent INNER。  
2. Cisco：eTelRequest+ePushData；默认登录班次窗；DETAIL 动作。  
3. PoteRolling：类型 A–D 名单规则；C 必须 6 天窗；基于转码+信贷+资金。  
