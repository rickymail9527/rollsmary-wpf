# 技能：转码查询 UI → SP 参数对照

> 证据：`RollingEnquiryViewModel.LoadData` · `spq.GetRollEnq`  
> FunctionCd：`ROLLINGENQUIRY`

## 调用

```text
SearchPanel 控件
  → GetRollEnqRt
  → repository.GetRollEnq
  → WCF → spq.GetRollEnq
  → 结果 wRecType: H=汇总头, D=明细
  → 若 showLevel!="0" 或公司关联代理 → GetRollEnq_Grp 路径
```

## 字段对照（UI → Rt）

| UI / 搜索面板 | GetRollEnqRt 字段 | 备注 |
|---------------|-------------------|------|
| 代理代码 | `pAgentCodeIn` / `pAgentCodeIn_CompRelate` | 空=不限代理 |
| 多选公司 | `pCompNoLst` = join CompNo | **逗号分隔** |
| 多选厅柜 | `pCageLst` = join CageCodeIn | 随公司多选带出 |
| 日期从–到 | `pFromDate` / `pToDate` | 与年月二选一逻辑在 SP |
| 年月 | `pYearMth` | UcDateVM |
| 转码金额阈值 | `pRollingAmt` = 文本×**10000** | UI 按「万」输入 |
| 线组 | `pLineGrp` = **LoginInfo.wLineGrp** | 登录带入，非随便填 |
| 勾选→HKD | `pRtnCur` | CheckBox1 |
| 码类型/代码/币/玩法/身份 | ChipType/Code/Curr/Play/DoubleIdentity | 公司控件 |
| 层级列表 | `pShowLevel` | ≠0 走 Grp 接口 |
| CheckBox2 | `pIncludeRollingInstant` | 即时转码 |
| CheckBox6 | `pIncludeLineGrpType` | |
| CheckBox11 | `pExcludePropsChipAcct` | **排除柴户** |
| CheckBox16 | `pIncludeDownAgent` | 下线 |
| CheckBox21 | `pIsNormalEnq` | |
| CheckBox22 | `pIncludeProgramRolling` | Program 数 |
| CheckBox23 | `pIncludeIsCheckOutSettle` | |
| CheckBox24 | `pWithHiddenPlay` | 需 Role `SHOWHIDDENPLAY` |
| 结算货币列表 | `pSettleCurrCode` | |
| LocationGrp | 代码里 **强制 `""`** | 注释掉了公司 Location |

## 空列表调试顺序

```text
1) 确认 RoleFunction SEARCH/菜单 ROLLINGENQUIRY
2) 看 pCompNoLst / pCageLst 是否空（未选公司）
3) pFromDate/pToDate 或 pYearMth 是否与库内有数期间相交
4) pLineGrp 是否过窄
5) pExcludePropsChipAcct=Y 是否滤光
6) pRollingAmt 单位是否×10000 导致阈值过大
7) showLevel 是否误走 Grp 且无分组数据
8) SSMS 用同样参数 EXEC spq.GetRollEnq …
```

## 权限

- 掩码隐藏：`Check_RoleFunction("SHOWHIDDENPLAY", ROLLINGENQUIRY)`  
- 导出等走非 MENU 动作行  

## 相关

- `技能/业务列表过滤-转码与借贷样例.md`  
- `注释账本/样例键.md`  
