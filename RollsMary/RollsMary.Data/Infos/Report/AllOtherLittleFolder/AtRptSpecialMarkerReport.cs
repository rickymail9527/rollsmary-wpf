using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 營運, 海外Marker借貸表
    /// ExportAtRptSpecialMarkerReport
    /// </summary>
    public class AtRptSpecialMarkerReport : BaseActiveReport, IActiveReport {

        public string _pType = "";
        public AtRptSpecialMarkerReport(NameValueCollection valCollect, string pType) {
            __valCollect = valCollect;
            _pType = pType;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            bool export = true;
            string pAgentCodeIn = "";
            string pIOUType = "";
            string pSearchType = "";
            string pShowSubLevel = "";
            string pShowOverDueOnly = "";
            string pAgentSubLevelCName = "";
            string pShowLevel = "";
            string pShowLineGrp = "";
            string pIncludeOthLineGrp = "";
            string pLocation = "";
            string pLocationName = "";
            string pLocationGrp = "";
            int? pOverDueDays = null;
            string pShowNonSettle = ConstantString.CHECKBOXVALUE_N;
            string pOperateRefNo = String.Empty;
            string pForeignTourNo = String.Empty;
            bool pShowUsrId = true;

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pShowAll"] is string) pShowAll = __valCollect["pShowAll"].ToString();
            if (__valCollect["pShowReturn"] is string) pShowReturn = __valCollect["pShowReturn"].ToString();
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pSettleDate"] is string) DateTime.TryParse(__valCollect["pSettleDate"].ToString(), out pSettleDate);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIOUType"] is string) pIOUType = __valCollect["pIOUType"].ToString();
            if (__valCollect["pSearchType"] is string) pSearchType = __valCollect["pSearchType"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pShift"] is string) pShift = __valCollect["pShift"].ToString();
            if (__valCollect["pShowOverDueOnly"] is string) pShowOverDueOnly = __valCollect["pShowOverDueOnly"].ToString();
            if (__valCollect["pAgentSubLevelCName"] is string) pAgentSubLevelCName = __valCollect["pAgentSubLevelCName"].ToString();
            if (__valCollect["pShowLevel"] is string) pShowLevel = __valCollect["pShowLevel"].ToString();
            if (__valCollect["pShowLineGrp"] is string) pShowLineGrp = __valCollect["pShowLineGrp"].ToString();
            if (__valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = __valCollect["pIncludeOthLineGrp"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pShowNonSettle"] is string) pShowNonSettle = __valCollect["pShowNonSettle"].ToString();
            if (__valCollect["pOperateRefNo"] is string) pOperateRefNo = __valCollect["pOperateRefNo"].ToString();
            if (__valCollect["pOverDueDays"] is string && __valCollect["pOverDueDays"].ToString() != "") pOverDueDays = Convert.ToInt16(__valCollect["pOverDueDays"].ToString());
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pForeignTourNo"] is string) pForeignTourNo = __valCollect["pForeignTourNo"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;

            var _info = new ReportInfo();

            List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rMarkerReport");
            langDict = new Dictionary<string, string>();
            AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeMARKERRPT_ReportGrp, "rMarkerReport"));           //借款貸現況表
            AddLangDict("txtCutOffDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCutOffDate", Lang.txtCutOffDate, "rMarkerReport"));           //截數日
            AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate, "rMarkerReport"));        //列印地點
            AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea, "rMarkerReport"));                 //地區
            AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.wCurrCode, "rMarkerReport"));             //貨幣
            AddLangDict("txtLevel", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLevel", Lang.global_txtLevel, "rMarkerReport"));             //層
            AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation, "rMarkerReport")); //列印地點
            AddLangDict("txtLineGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLineGrp", Lang.global_txtLineGrp, "rMarkerReport"));       //組別
            AddLangDict("txtPage", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPage", Lang.wPrtPage, "rMarkerReport"));                      //頁數
            AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.global_txtComp, "rMarkerReport"));          //公司
            AddLangDict("txtUse10KBased", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUse10KBased", Lang.txtUse10KBased, "rMarkerReport"));  //銀碼以(萬)為單位
            AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate, "rMarkerReport"));                         //日期
            AddLangDict("txtRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", Lang.wRefNo, "rMarkerReport"));                      //單號
            AddLangDict("txtBorrower", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBorrower", Lang.global_txtBorrower, "rMarkerReport"));    //借款人
            AddLangDict("txtDueDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDueDate", Lang.txtDueDate, "rMarkerReport"));              //到期日
            AddLangDict("txtPassedDay", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPassedDay", Lang.wDaysPassed, "rMarkerReport"));         //已簽天數
            AddLangDict("txtAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmount", Lang.txtMarkerAmount, "rMarkerReport"));//借貸額
            AddLangDict("txtOutstanding", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOutstanding", Lang.global_txtOutstanding, "rMarkerReport"));//未歸還額
            AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", Lang.global_txtRemark, "rMarkerReport"));          //備註
            AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", Lang.global_txtUpdBy, "rMarkerReport"));             //經手人
            AddLangDict("txtAccount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccount", Lang.txtAgentCode, "rMarkerReport"));            //戶口
            AddLangDict("txtTotAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotAmount", Lang.wSumAmount, "rMarkerReport"));          //總額
            AddLangDict("txtIOUTranType_CI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_CI", Lang.global_txtRollTypeCodeCIOU, "rMarkerReport"));          //公司U
            AddLangDict("txtIOUTranType_S", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_S", Lang.txtSO, "rMarkerReport"));             //股本
            AddLangDict("txtTranGroupI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_I", Lang.txtTranGroupI, "rMarkerReport"));            //IOU
            AddLangDict("txtTranGroupCI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_CI", Lang.txtComIOU, "rMarkerReport"));          //公司IOU 
            AddLangDict("txtAgentCodeInRoll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCodeInRoll", Lang.wAgentCodeInRoll, "rMarkerReport")); //轉碼戶口
            AddLangDict("txtShowOne", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowOne", Lang.global_txtStanda, "rMarkerReport"));            //單一
            AddLangDict("txtUnderAgentNameShow", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUnderAgentNameShow", Lang.global_txtNameShow, "rMarkerReport"));          //包括下線(顯示下線名) 
            AddLangDict("txtUnderAgentNameHidden", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUnderAgentNameHidden", Lang.global_txtNameHidden, "rMarkerReport")); //包括下線(不顯示下線名)
            AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.global_txtAll, "rMarkerReport")); //所有
            AddLangDict("txtVisible", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtVisible", Lang.txtDisplay, "rMarkerReport")); //顯示            
            AddLangDict("txtHidden", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtHidden", Lang.txtHidden, "rMarkerReport")); //隱藏
            AddLangDict("txtIncludePartner", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIncludePartner", Lang.txtIncludePartner, "rMarkerReport")); //包括外柜數
            AddLangDict("txtShowOutstandingAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowOutstandingAmt", Lang.txtDisplay + Lang.global_optMarker_O, "rMarkerReport")); //顯示未歸還
            AddLangDict("txtShowCompletedAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowCompletedAmt", Lang.txtDisplay + Lang.global_optMarker_C, "rMarkerReport")); //顯示已歸還         
            AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.txtAll, "GLOBAL")); //所有
            AddLangDict("txtAgentLevel1", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentLevel1", Lang.wTopShare, "rMarkerReport"));
            AddLangDict("txtAgentLevel2", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentLevel2", Lang.wIsShareGrp, "rMarkerReport"));
            AddLangDict("txtAgentLevel3", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentLevel3", Lang.global_txtShare, "rMarkerReport"));
            AddLangDict("txtAgentLevel7", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentLevel7", Lang.wAgent, "rMarkerReport"));
            AddLangDict("txtSelectAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSelectAll", Lang.global_txtSelectAll, "rMarkerReport"));
            AddLangDict("txtMacau", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMacau", Lang.txtMacau, "rMarkerReport"));
            AddLangDict("txtPhilippines", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPhilippines", Lang.txtPhilippines, "rMarkerReport"));
            AddLangDict("txtAustralia", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAustralia", Lang.txtAustralia, "rMarkerReport"));
            AddLangDict("txtKorea", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtKorea", Lang.txtKorea, "rMarkerReport"));
            AddLangDict("txtUnitedStates", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUnitedStates", Lang.txtUnitedStates, "rMarkerReport"));
            AddLangDict("txtItaly", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtItaly", Lang.txtItaly, "rMarkerReport"));
            AddLangDict("txtCambodia", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCambodia", Lang.txtCambodia, "rMarkerReport"));
            AddLangDict("txtMalaysia", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMalaysia", Lang.txtMalaysia, "rMarkerReport"));
            AddLangDict("txtVietnam", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtVietnam", Lang.txtVietnam, "rMarkerReport"));
            AddLangDict("txtSingapore", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSingapore", Lang.txtSingapore, "rMarkerReport"));
            AddLangDict("txtCzechRepublic", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCzechRepublic", Lang.txtCzechRepublic, "rMarkerReport"));
            AddLangDict("txtOperating", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOperating", Lang.txtOperating, "rMarkerReport"));
            AddLangDict("txtForeign", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtForeign", Lang.global_txtForeign, "rMarkerReport"));
            AddLangDict("txtCashBal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCashBal", Lang.wCashBal, "rMarkerReport"));


            if (pShowLevel == "0")
                pAgentSubLevelCName = langDict["txtSelectAll"];
            else if (pShowLevel == "1")
                pAgentSubLevelCName = langDict["txtAgentLevel1"];
            else if (pShowLevel == "2")
                pAgentSubLevelCName = langDict["txtAgentLevel2"];
            else if (pShowLevel == "3")
                pAgentSubLevelCName = langDict["txtAgentLevel3"];
            else if (pShowLevel == "7")
                pAgentSubLevelCName = langDict["txtAgentLevel7"];

            if (pLangCode == "en-GB") {
                if (pLocation == "")   // Select All
                    pLocationName = langDict["txtSelectAll"];
                else {
                    pLocationName = _info.GetRptLookUpList(pShowLineGrp, "COUNTRY", pLocation, "Y").FirstOrDefault().wDescr ?? pLocationName;
                }
            }

            //For display
            string pAgentID = "";
            string pAgentCName = "";
            string pHeaderType = "";
            if (_pType == "Y") {
                pHeaderType = langDict["txtOperating"];
            } else if (_pType == "F") {
                pHeaderType = langDict["txtForeign"];
            } else {
                pHeaderType = langDict["txtCashBal"];
            }
            if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();

            __showReturn = pShowReturn;

            //CH 現金
            //CC 現金碼
            //IOU 借貸
            //O 未歸還
            //C 已歸還


            pShowAllString = (pSearchType == "O") ? langDict["txtShowOutstandingAmt"] : (pSearchType == "C") ? langDict["txtShowCompletedAmt"] : "";

            //+"及"+ ((pIOUType.Equals("Y")) ? "" : "不") + Lang.visible + "歸還資料";
            //var _info = new ReportInfo();
            List<GetRptSpecialMarkerResult> _markerDataLst = _info.GetSpecialMarkerReport(pAgentCodeIn, "N", pSearchType, pShowSubLevel, pCompanies, pCages, pRefNo, pSettleDate, pShift, pLineGrp,
                pShowLevel, pShowOverDueOnly, pShowLineGrp, pIncludeOthLineGrp, pOverDueDays, _pType, pFDate, pTDate, pShowNonSettle, pOperateRefNo, pForeignTourNo, pLangCode, "Y");

            foreach (GetRptSpecialMarkerResult _r in _markerDataLst) {
                if (pShowSubLevel == "N") {
                    if (_r.wAgentRoll != null && _r.wAgentRoll != "") {
                        _r.wAgentRoll = " /" + langDict["txtAgentCodeInRoll"] + ": " + _r.wAgentRoll + "(" + _r.wAgentRollCName + ")";
                    }
                } else {
                    _r.wAgentRoll = "";
                }

                _r.wAgentCode = System.String.Format("{0} ({1})", _r.wAgentCode, _r.wAgentCName) + _r.wAgentRoll;

                _r.wTranGroup = ((_r.wTranGroup == "S") ? Lang.txtSO : (_r.wTranGroup == "I") ? Lang.txtTranGroupI : (_r.wTranGroup == "TS") ? Lang.txtInsSave : (_r.wTranGroup == "CW") ? Lang.txtIOUTranTypeLst : (_r.wTranGroup == "CI") ? Lang.txtComIOU : _r.wTranGroup);
                if (!__isMacauTime && _markerDataLst.Count() > 0) {
                    if (_r.wCheckOutDateTime != null) {
                        _r.wCheckOutDateTime = ((DateTime)_r.wCheckOutDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)_r.wCheckOutDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_r.wCheckOutDateTime)) ? 1 : 0);
                    }
                }
            }

            //int[] _compNoAry = { };
            string[] _cageCodeInAry = { };
            try {
                //if (pCompanies.IndexOf(',') >= 0) {
                //    _compNoAry = StringArrayToIntArray(pCompanies.Split(','));
                //    int _length = _compNoAry.Length;

                //    //if (_wcf.GetMCompany().Where(q => (_compNoAry.Contains(q.wCompNo) || _length == 0) && (pLocation == "" || q.wLocation == pLocation)).Any()) {
                //    //    pCompaniesStr = string.Join(",", _wcf.GetMCompany().Where(q => (_compNoAry.Contains(q.wCompNo) || _length == 0) && (pLocation == "" || q.wLocation == pLocation) && (pLocationGrp == "" || q.wLocationGrp == pLocationGrp)).Select(q => q.wCName).ToArray<string>());
                //    //}
                //    if (_length == 0) {
                //        pCompaniesStr = _info.GetRptFnCompaniesStr(pLocation, pLocationGrp, 0);
                //    } else {
                //        pCompaniesStr = _info.GetRptFnCompaniesStr(pLocation, pLocationGrp, pCompanies, StatusType.ALL, pLangCode);
                //    }
                //} else {
                //    if (string.IsNullOrEmpty(pCompanies)) {
                //        pCompaniesStr = string.Empty;
                //    } else {
                //        int.TryParse(pCompanies, out pCompNo);
                //        //if (_wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (pLocation == "" || q.wLocation == pLocation) && (pLocationGrp == "" || q.wLocationGrp == pLocationGrp)).Select(q => q.wCName).Any()) {
                //        //    pCompaniesStr = string.Join(",", _wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (pLocation == "" || q.wLocation == pLocation)).Select(q => q.wCName).ToArray<string>());
                //        //}
                //        //string _pCompaniesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo);
                //        string _pCompaniesStr = _info.GetRptFnCompaniesStrByCompNoByLang(String.Empty, String.Empty, pCompNo, pLangCode);
                //        if (_pCompaniesStr != null) {
                //            pCompaniesStr = _pCompaniesStr;
                //        }
                //    }
                //}
                if (pCages.IndexOf(',') >= 0) {

                    _cageCodeInAry = pCages.Split(',');
                    int _length = _cageCodeInAry.Length;

                    if (_length == 0) {

                        pCompaniesStr = _info.GetRptFnCagesStr(pLocation, pLocationGrp, "", StatusType.A);
                    } else {

                        pCompaniesStr = _info.GetRptFnCagesStr(pLocation, pLocationGrp, pCages, StatusType.ALL);
                    }
                } else {
                    if (string.IsNullOrEmpty(pCages)) {
                        pCompaniesStr = string.Empty;
                    } else {

                        string _pCompaniesStr = _info.GetRptFnCageStrByCageCodeInByLang(String.Empty, String.Empty, pCageCodeIn, pLangCode);
                        if (_pCompaniesStr != null) {
                            pCompaniesStr = _pCompaniesStr;
                        }
                    }
                }
            } catch (Exception ex) {
                //SysUtil.WriteEvtLog("error", "ActiveReport-SpecialMarkerReport Type:" + pType, ex);
                AcsUtils.WriteEvtLog(ex.Message, ex);
            }
            List<GetRptSpecialMarkerResult> _lst = _markerDataLst.Where(q => q.wTranType == "SO" || q.wTranType == "IO" || q.wTranType == "CIO" || q.wTranType == "PO" || q.wTranType == "TSO" || q.wTranType == "CWO").ToList();

            string pShowSubLevelCName = "";
            if (_markerDataLst.Count() > 0) {
                switch (pShowSubLevel) {
                    case "N":
                        pShowSubLevelCName = langDict["txtShowOne"];
                        break;

                    case "Y":
                        pShowSubLevelCName = langDict["txtUnderAgentNameShow"];
                        break;

                    case "G":
                        pShowSubLevelCName = langDict["txtUnderAgentNameHidden"];
                        break;
                }
                //
                AtRptSpecialMarker rptMarker = new AtRptSpecialMarker();
                rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = (pLangCode == "en-GB" ? __compGroupEName : __compGroupName) + " " + langDict["txtTitle"], PromptUser = false });
                rptMarker.SetOpParam(_markerDataLst, langDict, pLangCode, pShowUsrId);
                rptMarker.DataSource = _lst;
                try {
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIns", Value = (pAgentID == "") ? langDict["txtAll"] : (pAgentCName + "(" + pAgentID + ")"), PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowAll", Value = pShowAllString, PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowReturn", Value = pShowReturn == "Y" ? langDict["txtVisible"] : langDict["txtHidden"], PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSettleDate", Value = pSettleDate.ToString(ConstantString.STR_DATE), PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSubReportHidden", Value = (pShowReturn == "Y") ? "false" : "true", PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowLevel", Value = pAgentSubLevelCName + '/' + pShowSubLevelCName, PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowLineGrp", Value = pShowLineGrp, PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pIncludeOthLineGrp", Value = (pIncludeOthLineGrp == "Y") ? "(" + Lang.txtIncludePartner + ")" : "", PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pHeaderType", Value = pHeaderType, PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = pLocationName, PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = _info.GetCurrencyCode(pLocation), PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = (pLangCode == "en-GB" ? __compMainShortEName : __compMainShortName), PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                } catch (Exception ex) {
                    //SysUtil.WriteEvtLog("error", "ActiveReport-rSpecialMarkerReport add Param", ex);
                    AcsUtils.WriteEvtLog(ex.Message, ex);
                }

                rptMarker.Run(false);

                return ExportPDF(rptMarker.Document);
            } else {
                if (export) {
                    PrintNotRecord();
                }
            }
            return EmptyPDFDocument;
        }
    }
}