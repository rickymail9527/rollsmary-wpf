using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 59. 戶口狀況查詢
    ///  Export59RptCustWinLoss
    /// </summary>
    public class ExRptCustWinLoss : BaseExcelReport, IExcelReport {

        public ExRptCustWinLoss(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            DateTime? pDate = null;
            string pLocation = "";
            string pLocationName = "";
            string pAgentData_AgentCode = "";
            string pIsSummary = "";
            string pChipType = "";
            string pWithHiddenPlay = "N";

            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCode"] is string) pAgentData_AgentCode = __valCollect["pAgentCode"].ToString();
            //if (__valCollect["pDate"] is string) pDate = Util.StringToDateTime(__valCollect["pDate"].ToString());
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAmt"] is string) decimal.TryParse(__valCollect["pAmt"].ToString(), out pAmt);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = __valCollect["pIncludeOthLineGrp"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pIsSummary"] is string) pIsSummary = __valCollect["pIsSummary"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pWithHiddenPlay"] is string) pWithHiddenPlay = __valCollect["pWithHiddenPlay"].ToString();

            string _templatePath = "";
            if (pIsSummary == "Y")
                _templatePath = __currDirectory + "ExcelTemplate\\AtRptCustWinLossSumTemp.xlsx"; // Server.MapPath("~/ExcelTemplate/AtRptCustWinLossSumTemp.xlsx");
            else
                _templatePath = __currDirectory + "ExcelTemplate\\AtRptCustWinLossTemp.xlsx"; // Server.MapPath("~/ExcelTemplate/AtRptCustWinLossTemp.xlsx");

            ReportInfo _info = new ReportInfo();
            try {
                string _langType = "rCustWinLossReport";

                //AddLookUpLangDict
                List<GetLookUpLangResult> _lookUpLangLst = _info.GetLookUpLang("", "", pLangCode);
                lookUplangDict = new Dictionary<string, string>();
                foreach (GetLookUpLangResult _rec in _lookUpLangLst.Where(q => q.wType == "TT_COMPANY")) {
                    AddLookUpLangDict("TT_COMPANY_" + _rec.wCode, _rec.wTitle);
                }
                foreach (GetLookUpLangResult _rec in _lookUpLangLst.Where(q => q.wType == "TT_LINEGRP")) {
                    AddLookUpLangDict("TT_LINEGRP" + _rec.wCode, _rec.wTitle);
                }

                AddLookUpLangDict("TT_LOCATION", _info.GetLookUpTranslatedByCode(_lookUpLangLst, "TT_LOCATION", pLocation, pLangCode, pLocation));
                AddLookUpLangDict("FORMAT_AGENTCODE", _info.GetLookUpTranslatedByCode(_lookUpLangLst, "FORMAT_AGENTCODE", "groupno", pLangCode, Lang.txtGroup));
                AddLookUpLangDict("COMPANY_GRPNAME", _info.GetLookUpTranslatedByCode(_lookUpLangLst, "TT_COMPANY_GRP", "", pLangCode, __compGroupName));

                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, _langType);
                langDict = new Dictionary<string, string>();
                AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All));                                                         // 所有
                AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeRCUSTWINLOSSRPT_Report, _langType));                           // 上下數報表
                AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea));                                           // 地區
                AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.global_txtCurrency));                                       // 貨幣
                AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation));                     // 列印地點
                AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate));                                                      // 日期
                AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate));                                       // 列印日期
                AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.txtCompany));                                          // 公司
                AddLangDict("txtStatus_C", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStatus_C", Lang.RollStatusOptC, _langType));                         // 離場
                AddLangDict("txtStatus_O", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStatus_O", Lang.RollStatusOptO, _langType));                         // 在場
                AddLangDict("txtSum", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSum", Lang.txtSum, _langType));
                AddLangDict("txtAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmt", Lang.wAmount, _langType));                                  //金額
                AddLangDict("txtTo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTo", Lang.txtTo));
                AddLangDict("txtChipType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChipType", Lang.txtChipType));                                     //數類
                if (!string.IsNullOrEmpty(pWithHiddenPlay) && pWithHiddenPlay == "Y")
                    AddLangDict("txtWithHiddenPlay", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWithHiddenPlay", Lang.txtWithHiddenPlay, "WithHiddenPlay")); //包含保密玩

                //string _companiesStr = _info.GetRptFnCompaniesStr(pLocation, pLocationGrp, pCompNo);
                string _companiesStr = _info.GetRptFnCagesStr(pLocation, pLocationGrp, pCageCodeIn);
                if (_companiesStr != null) {

                    if (pCompNo == 0)
                        pCompaniesStr = langDict["txtAll"];
                    else {
                        //var _rt = new RequestModels.Report.GetCompNameList_ByCompNoListRt();
                        var _rt = new RequestModels.Report.GetCageNameList_ByCageNoListRt();
                        _rt.pCageCodeIn = pCageCodeIn.ToString();
                        _rt.pLang = pLangCode;
                        _companiesStr = _info.GetCageNameList_ByCageNoList(_rt).FirstOrDefault().CageName;
                        if (_companiesStr != null) {
                            pCompaniesStr = _companiesStr;
                        }
                    }



                    //pCompaniesStr = _companiesStr;

                    //if (__wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (q.wLocation == pLocation) && (q.wLocationGrp == pLocationGrp)).Any()) {
                    //   pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (q.wLocation == pLocation) && (q.wLocationGrp == pLocationGrp)).Select(q => q.wCName).ToArray<string>());
                }

                string _mainCompanyStr = _info.GetRptFnCompaniesStrByCompNoByLang(String.Empty, String.Empty, __compMainNo, pLangCode);

                List<GetRptCustWinLossResult> _lstMain = _info.GetWinLoss(pLocation, pLocationGrp, pCompNo, pCageCodeIn, pAgentData_AgentCode, pFDate, pTDate, pAmt, pLineGrp, pIncludeOthLineGrp, pIncludeInactiveAccount, pWithHiddenPlay);
                if (!__isMacauTime && _lstMain.Count() > 0) {
                    foreach (GetRptCustWinLossResult _rec in _lstMain) {
                        if (_rec.rStartTime != null) {
                            _rec.rStartTime = ((DateTime)_rec.rStartTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.rStartTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.rStartTime)) ? 1 : 0);
                        }
                        if (_rec.rEndTime != null) {
                            _rec.rEndTime = ((DateTime)_rec.rEndTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.rEndTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.rEndTime)) ? 1 : 0);
                        }
                    }
                }
                foreach (GetRptCustWinLossResult _r in _lstMain) {
                    _r.rStatus = _r.rStatus == null ? "" : (_r.rStatus.Equals("T")) ? langDict["txtStatus_C"] : langDict["txtStatus_O"];
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                //Set Lang Dict & Column
                if (pIsSummary == "N") {
                    int _startRow = 6;
                    string _headerRowStr = (_startRow - 1).ToString();
                    AddLangDict("txtCompName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompName", _ws.Cells["A" + _headerRowStr].Value.ToString(), _langType));                          // 開工場館
                    AddLangDict("txtAgentCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCode", _ws.Cells["B" + _headerRowStr].Value.ToString(), _langType));                        // 戶口號碼
                    AddLangDict("txtOwnerName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOwnerName", _ws.Cells["C" + _headerRowStr].Value.ToString(), _langType));                        // 戶主姓名
                    AddLangDict("txtName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtName", _ws.Cells["D" + _headerRowStr].Value.ToString(), _langType));                                  // 名稱
                    AddLangDict("txtOperateType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOperateType", _ws.Cells["E" + _headerRowStr].Value.ToString(), _langType));                    //營運類型
                    AddLangDict("txtCapitalRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCapitalRemark", _ws.Cells["F" + _headerRowStr].Value.ToString(), _langType));                // 本金備註
                    AddLangDict("txtLeaveRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLeaveRemark", _ws.Cells["G" + _headerRowStr].Value.ToString(), _langType));                    // 離開備註
                    AddLangDict("txtSysRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSysRemark", _ws.Cells["H" + _headerRowStr].Value.ToString(), _langType));                        // 內部備註
                    AddLangDict("txtStart", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStart", _ws.Cells["I" + _headerRowStr].Value.ToString(), _langType));                                // 開始
                    AddLangDict("txtLeave", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLeave", _ws.Cells["J" + _headerRowStr].Value.ToString(), _langType));                                // 離枱
                    //2024-06-18 Osborn add, OP#1303
                    AddLangDict("txtRolling", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRolling", _ws.Cells["K" + _headerRowStr].Value.ToString(), _langType));                            // 轉碼數(萬)
                    AddLangDict("txtWin", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWin", _ws.Cells["L" + _headerRowStr].Value.ToString(), _langType));                                    // 上數(萬)
                    AddLangDict("txtLoss", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLoss", _ws.Cells["M" + _headerRowStr].Value.ToString(), _langType));                                  // 下數(萬)
                    AddLangDict("txtWinLoss", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWinLoss", _ws.Cells["N" + _headerRowStr].Value.ToString(), _langType));                            // 輸羸數(萬)
                    AddLangDict("txtWinlossMultiple", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWinlossMultiple", _ws.Cells["O" + _headerRowStr].Value.ToString(), _langType));            // 羸錢倍數                
                    AddLangDict("txtStatus", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStatus", _ws.Cells["P" + _headerRowStr].Value.ToString(), _langType));                              // 狀態
                    AddLangDict("txtType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", _ws.Cells["Q" + _headerRowStr].Value.ToString(), _langType));                                  // 類型
                    AddLangDict("txtPlayType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPlayType", _ws.Cells["R" + _headerRowStr].Value.ToString(), _langType));

                    _ws.Cells["A" + _headerRowStr].Value = langDict["txtCompName"];
                    _ws.Cells["B" + _headerRowStr].Value = langDict["txtAgentCode"];
                    _ws.Cells["C" + _headerRowStr].Value = langDict["txtOwnerName"];
                    _ws.Cells["D" + _headerRowStr].Value = langDict["txtName"];
                    _ws.Cells["E" + _headerRowStr].Value = langDict["txtOperateType"];
                    _ws.Cells["F" + _headerRowStr].Value = langDict["txtCapitalRemark"];
                    _ws.Cells["G" + _headerRowStr].Value = langDict["txtLeaveRemark"];
                    _ws.Cells["H" + _headerRowStr].Value = langDict["txtSysRemark"];
                    _ws.Cells["I" + _headerRowStr].Value = langDict["txtStart"];
                    _ws.Cells["J" + _headerRowStr].Value = langDict["txtLeave"];
                    //2024-06-18 Osborn add, OP#1303
                    _ws.Cells["K" + _headerRowStr].Value = langDict["txtRolling"];
                    _ws.Cells["L" + _headerRowStr].Value = langDict["txtWin"];
                    _ws.Cells["M" + _headerRowStr].Value = langDict["txtLoss"];
                    _ws.Cells["N" + _headerRowStr].Value = langDict["txtWinLoss"];
                    _ws.Cells["O" + _headerRowStr].Value = langDict["txtWinlossMultiple"];
                    _ws.Cells["P" + _headerRowStr].Value = langDict["txtStatus"];
                    _ws.Cells["Q" + _headerRowStr].Value = langDict["txtType"];
                    _ws.Cells["R" + _headerRowStr].Value = langDict["txtPlayType"];
                    _ws.Cells["S" + _headerRowStr].Value = langDict["txtChipType"];

                    //上下數報表
                    _ws.Cells["A1"].Value = lookUplangDict["COMPANY_GRPNAME"] + langDict["txtTitle"];
                    _ws.Cells["A2"].Value = langDict["txtLocation"] + ":";
                    _ws.Cells["A3"].Value = langDict["txtCompany"] + ":";
                    _ws.Cells["D3"].Value = langDict["txtAgentCode"] + ":";
                    _ws.Cells["A4"].Value = langDict["txtDate"] + ":";
                    _ws.Cells["D2"].Value = langDict["txtCurrCode"] + ":";
                    _ws.Cells["E2"].Value = _info.GetCurrencyCode(pLocation);
                    _ws.Cells["B2"].Value = lookUplangDict["TT_LOCATION"];  // pLocationName;
                    //_ws.Cells["E3"].Value = pAgentCode == null ? Lang.txtAll : pAgentCode;
                    _ws.Cells["E3"].Value = pAgentCode == null ? langDict["txtAll"] : pAgentCode;
                    _ws.Cells["G3"].Value = langDict["txtAmt"] + ":";
                    _ws.Cells["H3"].Value = pAmt;
                    _ws.Cells["H3"].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                    _ws.Cells["B3"].Value = pCompaniesStr + (pIncludeOthLineGrp == "Y" ? " (" + Lang.txtIncludePartner + ")" : "");
                    //_ws.Cells["B4"].Value = (pFDate == null && pTDate == null) ? Lang.All : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + langDict["txtTo"] + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["B4"].Value = (pFDate == null && pTDate == null) ? langDict["txtAll"] : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + langDict["txtTo"] + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["J4"].Value = langDict["txtPrintDate"] + ": " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["G4"].Value = langDict["txtPrintLocation"] + ":";
                    //_ws.Cells["H4"].Value = lookUplangDict["TT_COMPANY_" + __compMainNo.ToString()]; // __compMainName;
                    _ws.Cells["H4"].Value = _mainCompanyStr;
                    _ws.Cells["G2"].Value = langDict["txtChipType"] + ":";
                    _ws.Cells["H2"].Value = string.IsNullOrWhiteSpace(pChipType) ? langDict["txtAll"] : pChipType + "數";
                } else if (pIsSummary == "Y") {

                    int _startRow = 6;
                    string _headerRowStr = (_startRow - 1).ToString();



                    langDict.Add("txtCompName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompName", _ws.Cells["A" + _headerRowStr].Value.ToString(), _langType));                          // 開工場館
                    langDict.Add("txtAgentCode_Old", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCode_Old", _ws.Cells["B" + _headerRowStr].Value.ToString(), _langType));                // 舊戶口號碼
                    langDict.Add("txtAgentCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCode", _ws.Cells["C" + _headerRowStr].Value.ToString(), _langType));                        // 戶口號碼
                    AddLangDict("txtOwnerName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOwnerName", _ws.Cells["D" + _headerRowStr].Value.ToString(), _langType));                        // 戶主姓名
                    langDict.Add("txtName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtName", _ws.Cells["E" + _headerRowStr].Value.ToString(), _langType));                                  // 名稱
                    AddLangDict("txtOperateType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOperateType", _ws.Cells["F" + _headerRowStr].Value.ToString(), _langType));                    //營運類型

                    langDict.Add("txtCapitalRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCapitalRemark", _ws.Cells["G" + _headerRowStr].Value.ToString(), _langType));                // 本金備註
                    langDict.Add("txtLeaveRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLeaveRemark", _ws.Cells["H" + _headerRowStr].Value.ToString(), _langType));                    // 離開備註
                    langDict.Add("txtSysRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSysRemark", _ws.Cells["I" + _headerRowStr].Value.ToString(), _langType));                        // 內部備註
                    langDict.Add("txtStart", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStart", _ws.Cells["J" + _headerRowStr].Value.ToString(), _langType));                                // 開始
                    langDict.Add("txtLeave", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLeave", _ws.Cells["K" + _headerRowStr].Value.ToString(), _langType));                                // 離枱
                    langDict.Add("txtBetCurr", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBetCurr", _ws.Cells["L" + _headerRowStr].Value.ToString(), _langType));                            // 投注貨幣
                    langDict.Add("txtWin", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWin", _ws.Cells["M" + _headerRowStr].Value.ToString(), _langType));                                    // 上數(萬)
                    langDict.Add("txtLoss", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLoss", _ws.Cells["N" + _headerRowStr].Value.ToString(), _langType));                                  // 下數(萬)
                    langDict.Add("txtWinLoss", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWinLoss", _ws.Cells["O" + _headerRowStr].Value.ToString(), _langType));                            // 輸羸數(萬)
                    langDict.Add("txtWinHKD", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWinHKD", _ws.Cells["P" + _headerRowStr].Value.ToString(), _langType));                              // 上數(萬)[港幣結算]
                    langDict.Add("txtLossHKD", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLossHKD", _ws.Cells["Q" + _headerRowStr].Value.ToString(), _langType));                            // 下數(萬)[港幣結算]
                    langDict.Add("txtWinLossHKD", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWinLossHKD", _ws.Cells["R" + _headerRowStr].Value.ToString(), _langType));                      // 輸羸數(萬)[港幣結算]
                    AddLangDict("txtWinlossMultiple", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWinlossMultiple", _ws.Cells["S" + _headerRowStr].Value.ToString(), _langType));            // 羸錢倍數  
                    langDict.Add("txtStatus", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStatus", _ws.Cells["T" + _headerRowStr].Value.ToString(), _langType));
                    langDict.Add("txtType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", _ws.Cells["U" + _headerRowStr].Value.ToString(), _langType));                                  // 類型
                    langDict.Add("txtPlayType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPlayType", _ws.Cells["V" + _headerRowStr].Value.ToString(), _langType));

                    // 狀態
                    _ws.Cells["A" + _headerRowStr].Value = langDict["txtCompName"];
                    _ws.Cells["B" + _headerRowStr].Value = langDict["txtAgentCode_Old"];
                    _ws.Cells["C" + _headerRowStr].Value = langDict["txtAgentCode"];
                    _ws.Cells["D" + _headerRowStr].Value = langDict["txtOwnerName"];
                    _ws.Cells["E" + _headerRowStr].Value = langDict["txtName"];
                    _ws.Cells["F" + _headerRowStr].Value = langDict["txtOperateType"];
                    _ws.Cells["G" + _headerRowStr].Value = langDict["txtCapitalRemark"];
                    _ws.Cells["H" + _headerRowStr].Value = langDict["txtLeaveRemark"];
                    _ws.Cells["I" + _headerRowStr].Value = langDict["txtSysRemark"];
                    _ws.Cells["J" + _headerRowStr].Value = langDict["txtStart"];
                    _ws.Cells["K" + _headerRowStr].Value = langDict["txtLeave"];
                    _ws.Cells["L" + _headerRowStr].Value = langDict["txtBetCurr"];
                    _ws.Cells["M" + _headerRowStr].Value = langDict["txtWin"];
                    _ws.Cells["N" + _headerRowStr].Value = langDict["txtLoss"];
                    _ws.Cells["O" + _headerRowStr].Value = langDict["txtWinLoss"];
                    _ws.Cells["P" + _headerRowStr].Value = langDict["txtWinHKD"];
                    _ws.Cells["Q" + _headerRowStr].Value = langDict["txtLossHKD"];
                    _ws.Cells["R" + _headerRowStr].Value = langDict["txtWinLossHKD"];
                    _ws.Cells["S" + _headerRowStr].Value = langDict["txtWinlossMultiple"];
                    _ws.Cells["T" + _headerRowStr].Value = langDict["txtStatus"];
                    _ws.Cells["U" + _headerRowStr].Value = langDict["txtType"];
                    _ws.Cells["V" + _headerRowStr].Value = langDict["txtPlayType"];
                    _ws.Cells["W" + _headerRowStr].Value = langDict["txtChipType"];

                    _ws.Cells["A1"].Value = lookUplangDict["TT_LINEGRP" + __compLineGrp.ToString()] + langDict["txtTitle"] + "(" + Lang.txtSummaryLst + ")";
                    _ws.Cells["A2"].Value = langDict["txtLocation"] + ":";
                    _ws.Cells["A3"].Value = langDict["txtCompany"] + ":";
                    _ws.Cells["A4"].Value = langDict["txtDate"] + ":";
                    //_ws.Cells["E2"].Value = langDict["txtCurrCode"] + ": " + Lang.All;
                    _ws.Cells["E2"].Value = langDict["txtCurrCode"] + ": " + langDict["txtAll"];
                    _ws.Cells["B2"].Value = lookUplangDict["TT_LOCATION"]; //pLocationName;
                    _ws.Cells["B3"].Value = pCompaniesStr + (pIncludeOthLineGrp == "Y" ? " (" + Lang.txtIncludePartner + ")" : "");
                    //_ws.Cells["B4"].Value = (pFDate == null && pTDate == null) ? Lang.All : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + langDict["txtTo"] + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["B4"].Value = (pFDate == null && pTDate == null) ? langDict["txtAll"] : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + langDict["txtTo"] + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["J4"].Value = langDict["txtPrintDate"] + ": " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    //_ws.Cells["H4"].Value = langDict["txtPrintLocation"] + ":" + __compMainName;
                    _ws.Cells["H4"].Value = _mainCompanyStr;
                    _ws.Cells["G2"].Value = langDict["txtChipType"] + ":";
                    _ws.Cells["H2"].Value = string.IsNullOrWhiteSpace(pChipType) ? langDict["txtAll"] : pChipType + "數";

                }

                //上下數報表
                //MultiLang
                if (_lstMain.Count() == 0) {
                    _ws.Cells["A6"].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord);
                } else {
                    if (pIsSummary == "N") {
                        int _startRow = 6;
                        string _headerRowStr = (_startRow - 1).ToString();
                        //AddLangDict("txtCompName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompName", _ws.Cells["A" + _headerRowStr].Value.ToString(), _langType));                          // 開工場館
                        //AddLangDict("txtAgentCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCode", _ws.Cells["B" + _headerRowStr].Value.ToString(), _langType));                        // 戶口號碼
                        //AddLangDict("txtName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtName", _ws.Cells["C" + _headerRowStr].Value.ToString(), _langType));                                  // 名稱
                        //AddLangDict("txtCapitalRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCapitalRemark", _ws.Cells["D" + _headerRowStr].Value.ToString(), _langType));                // 本金備註
                        //AddLangDict("txtLeaveRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLeaveRemark", _ws.Cells["E" + _headerRowStr].Value.ToString(), _langType));                    // 離開備註
                        //AddLangDict("txtCustRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCustRemark", _ws.Cells["F" + _headerRowStr].Value.ToString(), _langType));                      // 客人特徵
                        //AddLangDict("txtStart", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStart", _ws.Cells["G" + _headerRowStr].Value.ToString(), _langType));                                // 開始
                        //AddLangDict("txtLeave", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLeave", _ws.Cells["H" + _headerRowStr].Value.ToString(), _langType));                                // 離枱
                        //AddLangDict("txtWin", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWin", _ws.Cells["I" + _headerRowStr].Value.ToString(), _langType));                                    // 上數(萬)
                        //AddLangDict("txtLoss", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLoss", _ws.Cells["J" + _headerRowStr].Value.ToString(), _langType));                                  // 下數(萬)
                        //AddLangDict("txtWinLoss", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWinLoss", _ws.Cells["K" + _headerRowStr].Value.ToString(), _langType));                            // 輸羸數(萬)
                        //AddLangDict("txtStatus", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStatus", _ws.Cells["L" + _headerRowStr].Value.ToString(), _langType));                              // 狀態
                        //AddLangDict("txtType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", _ws.Cells["M" + _headerRowStr].Value.ToString(), _langType));                                  // 類型
                        //AddLangDict("txtPlayType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPlayType", _ws.Cells["N" + _headerRowStr].Value.ToString(), _langType));
                        // 至

                        //_ws.Cells["A" + _headerRowStr].Value = langDict["txtCompName"];
                        //_ws.Cells["B" + _headerRowStr].Value = langDict["txtAgentCode"];
                        //_ws.Cells["C" + _headerRowStr].Value = langDict["txtName"];
                        //_ws.Cells["D" + _headerRowStr].Value = langDict["txtCapitalRemark"];
                        //_ws.Cells["E" + _headerRowStr].Value = langDict["txtLeaveRemark"];
                        //_ws.Cells["F" + _headerRowStr].Value = langDict["txtCustRemark"];
                        //_ws.Cells["G" + _headerRowStr].Value = langDict["txtStart"];
                        //_ws.Cells["H" + _headerRowStr].Value = langDict["txtLeave"];
                        //_ws.Cells["I" + _headerRowStr].Value = langDict["txtWin"];
                        //_ws.Cells["J" + _headerRowStr].Value = langDict["txtLoss"];
                        //_ws.Cells["K" + _headerRowStr].Value = langDict["txtWinLoss"];
                        //_ws.Cells["L" + _headerRowStr].Value = langDict["txtStatus"];
                        //_ws.Cells["M" + _headerRowStr].Value = langDict["txtType"];
                        //_ws.Cells["N" + _headerRowStr].Value = langDict["txtPlayType"];

                        ////上下數報表
                        //_ws.Cells["A1"].Value = lookUplangDict["COMPANY_GRPNAME"] + langDict["txtTitle"];
                        //_ws.Cells["A2"].Value = langDict["txtLocation"] + ":";
                        //_ws.Cells["A3"].Value = langDict["txtCompany"] + ":";
                        //_ws.Cells["D3"].Value = langDict["txtAgentCode"] + ":";
                        //_ws.Cells["A4"].Value = langDict["txtDate"] + ":";
                        //_ws.Cells["D2"].Value = langDict["txtCurrCode"] + ":";
                        //_ws.Cells["E2"].Value = _info.GetCurrencyCode(pLocation);
                        //_ws.Cells["B2"].Value = lookUplangDict["TT_LOCATION"];  // pLocationName;
                        //_ws.Cells["E3"].Value = pAgentCode == null ? Lang.txtAll : pAgentCode;
                        //_ws.Cells["G3"].Value = langDict["txtAmt"] + ":";
                        //_ws.Cells["H3"].Value = pAmt;
                        //_ws.Cells["H3"].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        //_ws.Cells["B3"].Value = pCompaniesStr + (pIncludeOthLineGrp == "Y" ? " (" + Lang.txtIncludePartner + ")" : "");
                        //_ws.Cells["B4"].Value = (pFDate == null && pTDate == null) ? Lang.All : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + langDict["txtTo"] + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                        //_ws.Cells["J4"].Value = langDict["txtPrintDate"] + ": " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                        //_ws.Cells["G4"].Value = langDict["txtPrintLocation"] + ":";
                        //_ws.Cells["H4"].Value = lookUplangDict["TT_COMPANY_" + __compMainNo.ToString()]; // __compMainName;
                        var _Currlst = from q in _lstMain
                                       group q.wCurrCode
                                       by new { q.wCurrCode };

                        int _CurWorksheets = 0;

                        //loop for add sheets
                        foreach (var _Curr in _Currlst) {
                            string _currCode = string.IsNullOrEmpty(_Curr.Key.wCurrCode) ? "NIL" : _Curr.Key.wCurrCode;
                            _ws = __excel.Worksheets[0];
                            if (_CurWorksheets > 0) {
                                _ws = __excel.Worksheets.AddCopy(_currCode, _ws);
                            } else {
                                _ws.Name = _currCode;
                            }
                            _ws.Cells["E2"].Value = _Curr.Key.wCurrCode;//__wcf.GetCurrCode(pLocation);
                            _CurWorksheets++;
                        }

                        //reset sheet
                        _CurWorksheets = 0;

                        foreach (var _Curr in _Currlst) {
                            _ws = __excel.Worksheets[_CurWorksheets];

                            List<GetRptCustWinLossResult> _lst = _lstMain.Where(q => q.wCurrCode == _Curr.Key.wCurrCode).ToList();

                            if (_lst.Count > 0) {
                                int _rowNum = _startRow;
                                string _rowNumStr = _rowNum.ToString();
                                //2024-06-18 Osborn add, OP#1303
                                char[] _ALChars = "KLMN".ToCharArray();

                                int _i = 0;
                                foreach (var item in _lst) {
                                    _i++;

                                    //_ws.Cells["A" + _rowNumStr].Value = item.rCompName;
                                    //_ws.Cells["B" + _rowNumStr].Value = item.rAgentCode_Display;
                                    _ws.Cells["A" + _rowNumStr].Value = lookUplangDict["TT_COMPANY_" + item.rCompNo.ToString()];
                                    // if (pLangCode == "ko-KR")
                                    //     _ws.Cells["B" + _rowNumStr].Value = item.rAgentCode_Display.Replace("組", lookUplangDict["FORMAT_AGENTCODE"]);
                                    // else
                                    _ws.Cells["B" + _rowNumStr].Value = item.rAgentCode_Display;
                                    _ws.Cells["C" + _rowNumStr].Value = item.rOwnerCName;
                                    _ws.Cells["D" + _rowNumStr].Value = item.rCustName;
                                    _ws.Cells["E" + _rowNumStr].Value = item.OperateType;
                                    _ws.Cells["F" + _rowNumStr].Value = item.rCapitalRemark;
                                    _ws.Cells["G" + _rowNumStr].Value = item.rLeaveRemark;
                                    _ws.Cells["H" + _rowNumStr].Value = item.rCustRemark;
                                    _ws.Cells["I" + _rowNumStr].Value = (item.rStartTime == null) ? "" : ((DateTime)item.rStartTime).ToString("yy-MM-dd HH:mm");
                                    _ws.Cells["J" + _rowNumStr].Value = (item.rEndTime == null) ? "" : ((DateTime)item.rEndTime).ToString("yy-MM-dd HH:mm");
                                    //2024-06-18 Osborn add, OP#1303
                                    _ws.Cells["K" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                    _ws.Cells["K" + _rowNumStr].Value = item.rRollingAmt;
                                    //temp remark, 等待sp更新
                                    //_ws.Cells["I" + _rowNumStr].Value = item.rWin;
                                    _ws.Cells["L" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                    //temp remark, 等待sp更新
                                    //_ws.Cells["J" + _rowNumStr].Value = item.rLoss;
                                    _ws.Cells["M" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                    _ws.Cells["N" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                    _ws.Cells["N" + _rowNumStr].Value = item.rWinLoss;
                                    _ws.Cells["O" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                    _ws.Cells["O" + _rowNumStr].Value = item.rWinLossMultiple;
                                    _ws.Cells["P" + _rowNumStr].Value = item.rStatus;
                                    _ws.Cells["Q" + _rowNumStr].Value = item.wAgentType;
                                    _ws.Cells["R" + _rowNumStr].Value = string.IsNullOrEmpty(item.wPlayType) ? "" : PlayTypeLst.Options.FirstOrDefault(m => m.Key == item.wPlayType) == null ? "" : PlayTypeLst.Options.FirstOrDefault(m => m.Key == item.wPlayType).Title;
                                    _ws.Cells["S" + _rowNumStr].Value = item.wShowType;
                                    _ws.Cells["T" + _rowNumStr].Value = item.wRefNoOperate;
                                    _ws.Cells["U" + _rowNumStr].Value = item.wRefNoBPlay;
                                    _ws.Cells["V" + _rowNumStr].Value = item.ProgramName;
                                    _ws.Cells["W" + _rowNumStr].Value = item.ATARefNo;
                                    _rowNum++;
                                    _rowNumStr = _rowNum.ToString();
                                }

                                int _endRow = _rowNum;
                                if (_endRow > 0) {
                                    CellRange crr = _ws.Rows[_endRow - 1].Cells;
                                    crr["J"].Value = langDict["txtSum"] + ":";
                                    crr["J"].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                    foreach (char _c in _ALChars) {
                                        crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _endRow - 1);
                                        crr[_c.ToString()].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                        crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                    }
                                }
                            }
                            _CurWorksheets++;
                        }
                    } else if (pIsSummary == "Y") {
                        int _Curworksheets = 0;
                        _ws = __excel.Worksheets[_Curworksheets];
                        //_ws.Cells["A1"].Value = lookUplangDict["TT_LINEGRP" + __compLineGrp.ToString()] + langDict["txtTitle"] + "(" + Lang.txtSummaryLst + ")";
                        //_ws.Cells["A2"].Value = langDict["txtLocation"] + ":";
                        //_ws.Cells["A3"].Value = langDict["txtCompany"] + ":";
                        //_ws.Cells["A4"].Value = langDict["txtDate"] + ":";
                        //_ws.Cells["E2"].Value = langDict["txtCurrCode"] + ": " + Lang.All;
                        //_ws.Cells["B2"].Value = pLocationName;
                        //_ws.Cells["B3"].Value = pCompaniesStr + (pIncludeOthLineGrp == "Y" ? " (" + Lang.txtIncludePartner + ")" : "");
                        //_ws.Cells["B4"].Value = (pFDate == null && pTDate == null) ? Lang.All : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + langDict["txtTo"] + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                        //_ws.Cells["J4"].Value = langDict["txtPrintDate"] + ": " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                        //_ws.Cells["H4"].Value = langDict["txtPrintLocation"] + ":" + __compMainName;
                        _ws.Name = Lang.txtSummaryLst;
                        List<GetRptCustWinLossResult> _lst = _lstMain.ToList();
                        if (_lst.Count > 0) {
                            int _startRow = 6;
                            string _headerRowStr = (_startRow - 1).ToString();

                            //langDict.Add("txtCompName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompName", _ws.Cells["A" + _headerRowStr].Value.ToString(), _langType));                          // 開工場館
                            //langDict.Add("txtAgentCode_Old", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCode_Old", _ws.Cells["B" + _headerRowStr].Value.ToString(), _langType));                // 舊戶口號碼
                            //langDict.Add("txtAgentCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCode", _ws.Cells["C" + _headerRowStr].Value.ToString(), _langType));                        // 戶口號碼
                            //langDict.Add("txtName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtName", _ws.Cells["D" + _headerRowStr].Value.ToString(), _langType));                                  // 名稱
                            //langDict.Add("txtCapitalRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCapitalRemark", _ws.Cells["E" + _headerRowStr].Value.ToString(), _langType));                // 本金備註
                            //langDict.Add("txtLeaveRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLeaveRemark", _ws.Cells["F" + _headerRowStr].Value.ToString(), _langType));                    // 離開備註
                            //langDict.Add("txtCustRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCustRemark", _ws.Cells["G" + _headerRowStr].Value.ToString(), _langType));                      // 客人特徵
                            //langDict.Add("txtStart", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStart", _ws.Cells["H" + _headerRowStr].Value.ToString(), _langType));                                // 開始
                            //langDict.Add("txtLeave", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLeave", _ws.Cells["I" + _headerRowStr].Value.ToString(), _langType));                                // 離枱
                            //langDict.Add("txtBetCurr", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBetCurr", _ws.Cells["J" + _headerRowStr].Value.ToString(), _langType));                            // 投注貨幣
                            //langDict.Add("txtWin", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWin", _ws.Cells["K" + _headerRowStr].Value.ToString(), _langType));                                    // 上數(萬)
                            //langDict.Add("txtLoss", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLoss", _ws.Cells["L" + _headerRowStr].Value.ToString(), _langType));                                  // 下數(萬)
                            //langDict.Add("txtWinLoss", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWinLoss", _ws.Cells["M" + _headerRowStr].Value.ToString(), _langType));                            // 輸羸數(萬)
                            //langDict.Add("txtWinHKD", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWinHKD", _ws.Cells["N" + _headerRowStr].Value.ToString(), _langType));                              // 上數(萬)[港幣結算]
                            //langDict.Add("txtLossHKD", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLossHKD", _ws.Cells["O" + _headerRowStr].Value.ToString(), _langType));                            // 下數(萬)[港幣結算]
                            //langDict.Add("txtWinLossHKD", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWinLossHKD", _ws.Cells["P" + _headerRowStr].Value.ToString(), _langType));                      // 輸羸數(萬)[港幣結算]
                            //langDict.Add("txtStatus", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStatus", _ws.Cells["Q" + _headerRowStr].Value.ToString(), _langType));
                            //langDict.Add("txtType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", _ws.Cells["R" + _headerRowStr].Value.ToString(), _langType));                                  // 類型
                            //langDict.Add("txtPlayType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPlayType", _ws.Cells["S" + _headerRowStr].Value.ToString(), _langType));

                            //// 狀態
                            //_ws.Cells["A" + _headerRowStr].Value = langDict["txtCompName"];
                            //_ws.Cells["B" + _headerRowStr].Value = langDict["txtAgentCode_Old"];
                            //_ws.Cells["C" + _headerRowStr].Value = langDict["txtAgentCode"];
                            //_ws.Cells["D" + _headerRowStr].Value = langDict["txtName"];
                            //_ws.Cells["E" + _headerRowStr].Value = langDict["txtCapitalRemark"];
                            //_ws.Cells["F" + _headerRowStr].Value = langDict["txtLeaveRemark"];
                            //_ws.Cells["G" + _headerRowStr].Value = langDict["txtCustRemark"];
                            //_ws.Cells["H" + _headerRowStr].Value = langDict["txtStart"];
                            //_ws.Cells["I" + _headerRowStr].Value = langDict["txtLeave"];
                            //_ws.Cells["J" + _headerRowStr].Value = langDict["txtBetCurr"];
                            //_ws.Cells["K" + _headerRowStr].Value = langDict["txtWin"];
                            //_ws.Cells["L" + _headerRowStr].Value = langDict["txtLoss"];
                            //_ws.Cells["M" + _headerRowStr].Value = langDict["txtWinLoss"];
                            //_ws.Cells["N" + _headerRowStr].Value = langDict["txtWinHKD"];
                            //_ws.Cells["O" + _headerRowStr].Value = langDict["txtLossHKD"];
                            //_ws.Cells["P" + _headerRowStr].Value = langDict["txtWinLossHKD"];
                            //_ws.Cells["Q" + _headerRowStr].Value = langDict["txtStatus"];
                            //_ws.Cells["R" + _headerRowStr].Value = langDict["txtType"];
                            //_ws.Cells["S" + _headerRowStr].Value = langDict["txtPlayType"];

                            int _rowNum = _startRow;
                            string _rowNumStr = _rowNum.ToString();
                            char[] _ALChars = "MNOPQR".ToCharArray();

                            int _i = 0;
                            foreach (var item in _lst.OrderBy(q => q.rCompNo).ThenBy(q => q.rAgentCode_Display).ThenBy(q => q.rStartTime)) {
                                _i++;
                                //_ws.Cells["A" + _rowNumStr].Value = item.rCompName;
                                _ws.Cells["A" + _rowNumStr].Value = item.rCageCName;
                                _ws.Cells["B" + _rowNumStr].Value = item.rAgentCode_Old;
                                _ws.Cells["C" + _rowNumStr].Value = item.rAgentCode_Display;
                                _ws.Cells["D" + _rowNumStr].Value = item.rOwnerCName;
                                _ws.Cells["E" + _rowNumStr].Value = item.rCustName;
                                _ws.Cells["F" + _rowNumStr].Value = item.OperateType;
                                _ws.Cells["G" + _rowNumStr].Value = item.rCapitalRemark;
                                _ws.Cells["H" + _rowNumStr].Value = item.rLeaveRemark;
                                _ws.Cells["I" + _rowNumStr].Value = item.rCustRemark;
                                _ws.Cells["J" + _rowNumStr].Value = (item.rStartTime == null) ? "" : ((DateTime)item.rStartTime).ToString("yy-MM-dd HH:mm");
                                _ws.Cells["K" + _rowNumStr].Value = (item.rEndTime == null) ? "" : ((DateTime)item.rEndTime).ToString("yy-MM-dd HH:mm");
                                _ws.Cells["L" + _rowNumStr].Value = item.wCurrCode;
                                _ws.Cells["M" + _rowNumStr].Value = item.rWin;
                                _ws.Cells["M" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                _ws.Cells["N" + _rowNumStr].Value = item.rLoss;
                                _ws.Cells["N" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                _ws.Cells["O" + _rowNumStr].Value = item.rWinLoss;
                                _ws.Cells["O" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                _ws.Cells["P" + _rowNumStr].Value = item.rWinHKD;
                                _ws.Cells["P" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                _ws.Cells["Q" + _rowNumStr].Value = item.rLossHKD;
                                _ws.Cells["Q" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                _ws.Cells["R" + _rowNumStr].Value = item.rWinLossHKD;
                                _ws.Cells["R" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                _ws.Cells["S" + _rowNumStr].Value = item.rWinLossMultiple;
                                _ws.Cells["T" + _rowNumStr].Value = item.rStatus;
                                _ws.Cells["U" + _rowNumStr].Value = item.wAgentType;
                                _ws.Cells["V" + _rowNumStr].Value = string.IsNullOrEmpty(item.wPlayType) ? "" : PlayTypeLst.Options.FirstOrDefault(m => m.Key == item.wPlayType) == null ? "" : PlayTypeLst.Options.FirstOrDefault(m => m.Key == item.wPlayType).Title;
                                _ws.Cells["W" + _rowNumStr].Value = item.wShowType;
                                _ws.Cells["X" + _rowNumStr].Value = item.wRefNoOperate;
                                _ws.Cells["Y" + _rowNumStr].Value = item.wRefNoBPlay;
                                _ws.Cells["Z" + _rowNumStr].Value = item.ProgramName;
                                _ws.Cells["AA" + _rowNumStr].Value = item.ATARefNo;
                                _rowNum++;
                                _rowNumStr = _rowNum.ToString();
                            }

                            int _endRow = _rowNum;
                            if (_endRow > 0) {
                                CellRange crr = _ws.Rows[_endRow - 1].Cells;
                                crr["L"].Value = langDict["txtSum"] + ":";
                                crr["L"].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                foreach (char _c in _ALChars) {
                                    crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _endRow - 1);
                                    crr[_c.ToString()].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                                    crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                }
                            }
                        }
                    }
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);//  Response.Write(ex.Message);
            }

            return __streamArr;
        }


    }
}
