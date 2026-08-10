# VERIFY Windows L4 / L5

- **日期**: 2026-08-09
- **Windows**: `45.140.90.5`
- **WCF**: `http://localhost/RollsMary.Wcf/Services/`
- **工具**: `C:\src\LoginProbe.exe` · `C:\src\QuickL5.exe` · `C:\src\ListProbe.exe`

## L4 — 登录（WCF UserLogin）

| 项 | 值 |
|----|-----|
| Endpoint | `CoreService.svc` · customBinding binary+GZip |
| 账号 | `admin` / `Demo@123` / Comp **10** |
| 结果 | **wSuccess=Y** · wUsrRid=**1000000001** · Administrator · msg=**OK** |
| 探针 | LoginProbe / QuickL5 均 exit 0（2026-08-09 复核） |

密码：`SHA1(plain + "RollexSamLin")` → `mUsr.wPass`。

## L5 — 列表有数据（WCF 读路径，QuickL5）

| 调用 | 行数 | msg |
|------|------|-----|
| GetCompany_UserControl | **46** | OK |
| **GetAgentList**（Comp10 / ShowLevel0 / Status A） | **14** | OK |
| SUNCRM_GetAgentPerformance_Rolling | **12** | OK |
| GetAgentCompanyStoreCard | **14** | OK |
| SUNCRM_GetAgentPerformance | **1** | OK |
| GetAgentWinLossByYears | **1** | OK |
| SUNCRM_GetAgentLastActivity | **1** | OK |
| GetAgentSummary_RollingAmtByComp_Instant | **1** | OK |
| GetAgentSummary_MthInterestByComp | **1** | OK |
| GetAgentSummary_CreditRollRatio | **1** | OK |

### SQL 演示数据（摘要）

| 表 | 行数 |
|----|------|
| mUsr | 5 |
| mCompany | 45 |
| mAgent | 58（Comp10=14） |
| mCage | 46 |
| eCompShift | 45 |
| eChipTran / eIOUTran / eRollTran | 22 / 11 / 11 |

## 本轮加固（2026-08-09）

1. 全库开启 **Snapshot Isolation + RCSI**：`RollsMary` / `CRM` / `SUNERP` / `RollexAcct` / `RollsMary_Operate`  
   - 原先失败的 `SUNCRM_GetAgentPerformance`、`GetAgentWinLossByYears` 已恢复出数  
2. **QuickL5**：正确填充 `GetAgentList` 过滤（`pShowLevel=0`、`pStatus=A`、`pCompNo=10`）→ **14 条户口**  
3. 公共桌面快捷方式：`RollsMary-Core.lnk` + `RollsMary-LOGIN.txt`（Public / test / Administrator）

## 客户端 GUI

- 产物：`...\RollsMary.Core\bin\Release\RollsMary.Core.exe`
- SSH/WMI 可起进程但 **MainWindowHandle=0**（会话 0，无交互桌面）
- **RDP 后**：双击桌面 `RollsMary-Core`，admin / Demo@123 / Comp 10

## 门禁结论

- [x] L4：WCF 登录成功  
- [x] L5：公司列表 46、代理列表 14、业绩/门店卡等多接口非空  
- [ ] L5-GUI 截图（可选，RDP 人工）

**验收判定：L4/L5 服务层通过并加固完成。**
