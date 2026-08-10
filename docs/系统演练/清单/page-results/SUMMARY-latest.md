# PAGE CONTRACT RUN

- date: 2026-08-09 08:37
- map: `C:\src\page-api-map.json`
- ok: **10** fail: **2** dataOk(P-2 candidates): **1**

| FunctionCd | Module | Method | count | msg | err | ok |
|------------|--------|--------|------:|-----|-----|----|
| COMPANYLST | Master | GetCompany | 3 | OK |  | ✅ |
| DEVICELST | Master | GetDeviceList | 0 | OK |  | ✅ |
| CURRENCY_RATE_LST | Master | GetCurrencyRate | 0 | OK |  | ✅ |
| INTERESTRATELST | Master | GetInterestRateLst | 0 | OK |  | ✅ |
| EXPTRANLST | Expense | GetExpenseManagement | 0 | OK |  | ✅ |
| EXPTRANCARDLST | Expense | GetExpTranCard | 0 | OK |  | ✅ |
| ROLLINGENQUIRY | Enquiry | GetRollEnq | -1 | Procedure or function GetRollEnq has too many arguments spec… | E2 | ❌ |
| IOU_IOENQUIRY | Enquiry | GetIOEnquiry | 0 | OK |  | ✅ |
| USRLST | Master | GetUserLst | -1 | err_SYSTEM_ERROR | E2 | ❌ |
| ROLELST | Master | GetRoleLst | 0 | OK |  | ✅ |
| SYSTABLELST | Master | GetSysTableLst | 0 | OK |  | ✅ |
| DEPARTMENTLST | Master | GetDepartmentLst | 0 | OK |  | ✅ |
