using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 9.借貸現況表 OR Marker借貸表 (rpt link)
    /// Export9RptMarkerReport
    /// </summary>
    public class ExRptMarkerReport_DICJ : BaseExcelReport, IExcelReport {

        public ExRptMarkerReport_DICJ(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAgentCodeIn = "";
            string pIOUType = "";
            string pSearchType = "";
            string pShowSubLevel = "";
            string pAgentID = "";
            string pShowOverDueOnly = "";
            string pShowLevel = "";
            string pShowLineGrp = "";
            string pIncludeOthLineGrp = "";
            string pShowSubLevelCName = "";
            string pLocation = "";
            string pLocationName = "";
            int? pOverDueDays = null;
            bool pShowUsrId = true;
            string pIncludeInactiveAccount = "";
            string pSheetBySettleCurrency = "N";  //OP#25229,以結算貨幣分sheet顯示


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
            if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pShowOverDueOnly"] is string) pShowOverDueOnly = __valCollect["pShowOverDueOnly"].ToString();
            if (__valCollect["pAgentSubLevelCName"] is string) pAgentSubLevelCName = __valCollect["pAgentSubLevelCName"].ToString();
            if (__valCollect["pShowLevel"] is string) pShowLevel = __valCollect["pShowLevel"].ToString();
            if (__valCollect["pShowLineGrp"] is string) pShowLineGrp = __valCollect["pShowLineGrp"].ToString();
            if (__valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = __valCollect["pIncludeOthLineGrp"].ToString();
            if (__valCollect["pOverDueDays"] is string && __valCollect["pOverDueDays"].ToString() != "") pOverDueDays = Convert.ToInt16(__valCollect["pOverDueDays"].ToString());
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pRollSource"] is string) pRollSource = __valCollect["pRollSource"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pSheetBySettleCurrency"] is string) pSheetBySettleCurrency = __valCollect["pSheetBySettleCurrency"].ToString();


            //1.Get Distinct of Agent Name
            //2.Group(Not sql group by ) Data accorindg to Agent Name
            //Reference
            //CH 現金
            //CC 現金碼
            //IOU 借貸
            //O 未歸還
            //C 已歸還
            try {
                //*wcf start
                ReportInfo _info = new ReportInfo();

                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rMarkerReport");
                langDict = new Dictionary<string, string>();
                AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeMARKERRPT_ReportGrp, "rMarkerReport"));           //借款貸現況表
                AddLangDict("txtShowOutstandingAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowOutstandingAmt", Lang.txtShowOutstandingAmt, "rMarkerReport"));  //只顯示未歸還
                AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea, "rMarkerReport"));                 //地區
                AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.wCurrCode, "rMarkerReport"));               //貨幣
                AddLangDict("txtCutOffDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCutOffDate", Lang.txtCutOffDate, "rMarkerReport"));       //截數日
                AddLangDict("txtUse10KBased", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUse10KBased", Lang.txtUse10KBased, "rMarkerReport"));    //銀碼以(萬)為單位
                AddLangDict("txtAccount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccount", Lang.txtAgentCode, "rMarkerReport"));              //戶口
                AddLangDict("txtLineGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLineGrp", Lang.global_txtLineGrp, "rMarkerReport"));         //組別
                AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.global_txtComp, "rMarkerReport"));            //公司
                AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate, "rMarkerReport"));                           //日期
                AddLangDict("txtRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", Lang.wRefNo, "rMarkerReport"));                        //單號
                AddLangDict("txtBorrower", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBorrower", Lang.global_txtBorrower, "rMarkerReport"));      //借款人
                AddLangDict("txtRealCustName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRealCustName", Lang.txtHasRealCustName, "rMarkerReport")); //有實名登記客人名稱
                AddLangDict("txtDueDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDueDate", Lang.txtDueDate, "rMarkerReport"));                //到期日
                AddLangDict("txtDays", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDays", Lang.txtNumOfDay, "rMarkerReport"));                     //天數
                AddLangDict("txtAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmount", Lang.txtMarkerAmount, "rMarkerReport")); //借貸額
                AddLangDict("txtOutstanding", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOutstanding", Lang.global_txtOutstanding, "rMarkerReport"));//未歸還額
                AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", Lang.global_txtRemark, "rMarkerReport"));            //備註
                AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", Lang.global_txtUpdBy, "rMarkerReport"));               //經手人
                AddLangDict("txtVisible", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtVisible", Lang.txtDisplay, "rMarkerReport"));                //顯示       
                AddLangDict("txtShowCompletedAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowCompletedAmt", Lang.global_optMarker_C, "rMarkerReport"));      //已歸還
                AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate, "rMarkerReport"));          //列印日期
                AddLangDict("txtLevel", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLevel", Lang.global_txtLevel, "rMarkerReport"));               //層
                AddLangDict("txtTotAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotAmount", Lang.wSumAmount, "rMarkerReport"));              //總額
                AddLangDict("txtIOUTranType_S", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_S", Lang.txtSO, "rMarkerReport"));             //股本
                AddLangDict("txtTranGroupI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTranGroupI", Lang.txtTranGroupI, "rMarkerReport"));            //IOU
                AddLangDict("txtTranGroupCI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTranGroupCI", Lang.txtComIOU, "rMarkerReport"));          //公司IOU 
                AddLangDict("txtShowOne", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowOne", Lang.global_txtStanda, "rMarkerReport"));            //單一
                AddLangDict("txtUnderAgentNameShow", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUnderAgentNameShow", Lang.global_txtNameShow, "rMarkerReport"));          //包括下線(顯示下線名) 
                AddLangDict("txtUnderAgentNameHidden", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUnderAgentNameHidden", Lang.global_txtNameHidden, "rMarkerReport")); //包括下線(不顯示下線名)
                AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.global_txtAll, "rMarkerReport")); //所有
                AddLangDict("txtIncludePartner", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIncludePartner", Lang.txtIncludePartner, "rMarkerReport")); //包括外柜數
                AddLangDict("txtAgentCodeInRoll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCodeInRoll", Lang.wAgentCodeInRoll, "rMarkerReport")); //轉碼戶口
                AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord, "rMarkerReport"));          //沒有記錄
                AddLangDict("txtIOUSource", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUSource", Lang.wRollSource, "rMarkerReport"));
                AddLangDict("txtAgentLevel1", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentLevel1", Lang.wTopShare, "rMarkerReport"));
                AddLangDict("txtAgentLevel2", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentLevel2", Lang.wIsShareGrp, "rMarkerReport"));
                AddLangDict("txtAgentLevel3", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentLevel3", Lang.global_txtShare, "rMarkerReport"));
                AddLangDict("txtAgentLevel7", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentLevel7", Lang.wAgent, "rMarkerReport"));
                AddLangDict("txtSelectAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSelectAll", Lang.global_txtSelectAll, "rMarkerReport"));
                AddLangDict("txtMacau", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMacau", Lang.txtMacau, "rMarkerReport"));
                AddLangDict("txtPhilippines", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPhilippines", Lang.txtPhilippines, "rMarkerReport"));
                AddLangDict("txtAustralia", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAustralia", Lang.txtAustralia, "rMarkerReport"));
                AddLangDict("txtKorea", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtKorea", Lang.txtKorea, "rMarkerReport"));
                AddLangDict("txtFreezeAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFreezeAmt", Lang.txtRptFreezeAmt, "rMarkerReport"));
                AddLangDict("txtFreezeOutstanding", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFreezeOutstanding", Lang.txtFreezeOutstanding, "rMarkerReport"));
                AddLangDict("txtUse10KBased", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUse10KBased", "", "rMarkerReport"));

                List<GetLookUpLangResult> _lookupLangList = _info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMPANY" ||
                                                                                                                q.wType == "TT_LOCATION" ||
                                                                                                                q.wType == "TT_LINEGRP" ||
                                                                                                                q.wType == "TT_COMPANY_GRP" ||
                                                                                                                q.wType == "TT_TRAN_TYPE" ||
                                                                                                                q.wType == "TT_ROLLSOURCE").ToList();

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


                //foreach (RollSourceModel iou in RollSource.Options_RollSource_All)
                //        AddLangDict(iou.Key, _info.GetRptTranslatedCode(_langLst, pLangCode, iou.Key, iou.Title, "rMarkerReport"));

                string _sTitle = "";
                foreach (RollSourceModel iou in RollSource.Options_RollSource_All) {
                    _sTitle = "";
                    if (_lookupLangList.Where(q => q.wType == "TT_ROLLSOURCE" && q.wCode == iou.Key).Any()) {
                        _sTitle = _lookupLangList.Where(q => q.wType == "TT_ROLLSOURCE" && q.wCode == iou.Key).Select(s => s.wTitle).FirstOrDefault();
                    }
                    AddLangDict(iou.Key, (string.IsNullOrEmpty(_sTitle) ? iou.Title : _sTitle));
                    //AddLangDict(iou.Key, _info.GetRptTranslatedCode(_langLst, pLangCode, iou.Key, iou.Title, "rMarkerTran"));
                }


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

                List<GetRptMarkerResult> _allLst = _info.GetMarkerReport(pAgentCodeIn, "N", pSearchType, pShowSubLevel, pCompanies, pCages, pRefNo, pSettleDate, pShift, pLineGrp, pShowLevel,
                                                                           pShowOverDueOnly, pShowLineGrp, pIncludeOthLineGrp, pOverDueDays, pType, pRollSource, pLangCode, pIncludeInactiveAccount);
                Dictionary<string, List<GetRptMarkerResult>> _dict = new Dictionary<string, List<GetRptMarkerResult>>();
                string _settleCurrCodeStr = "";
                string _curCode = "";
                if (_allLst.Count() > 0) {
                    foreach (GetRptMarkerResult _rec in _allLst.Where(q => q.wCurrCode == "HKD").OrderBy(o => o.wCurrCode).ThenBy(o => o.RowID)) {
                        if (!__isMacauTime && _rec.wCurDateTime != null) {
                            _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        }
                        if (!__isMacauTime && _rec.wDueDate != null) {
                            _rec.wDueDate = ((DateTime)_rec.wDueDate).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wDueDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wDueDate)) ? 1 : 0);
                        }
                        _curCode = string.IsNullOrWhiteSpace(_rec.wCurrCode) ? "" : _rec.wCurrCode;
                        if (_dict.ContainsKey(_curCode)) {
                            _dict[_curCode].Add(_rec);
                        } else {
                            _dict.Add(_curCode, new List<GetRptMarkerResult>() { _rec });
                        }

                        if (pSheetBySettleCurrency == "Y") {
                            _settleCurrCodeStr = _curCode + "-" + _rec.wSettleCurrCode;
                            if (_dict.ContainsKey(_settleCurrCodeStr)) {
                                _dict[_settleCurrCodeStr].Add(_rec);
                            } else {
                                _dict.Add(_settleCurrCodeStr, new List<GetRptMarkerResult>() { _rec });
                            }
                        }
                    }
                }

                string _templatePath = __currDirectory + "ExcelTemplate\\AtRptMarkerTemp.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                _tempWS.Cells["A2"].Value = langDict["txtShowOutstandingAmt"];
                _tempWS.Cells["A3"].Value = langDict["txtLocation"] + ":";
                _tempWS.Cells["D3"].Value = langDict["txtCurrCode"] + ":";
                _tempWS.Cells["A4"].Value = langDict["txtCutOffDate"] + ":";
                _tempWS.Cells["J4"].Value = langDict["txtUse10KBased"] + ":";
                _tempWS.Cells["A5"].Value = langDict["txtAccount"] + ":";
                _tempWS.Cells["I5"].Value = langDict["txtLineGrp"] + ":";
                _tempWS.Cells["A6"].Value = langDict["txtCompany"] + ":";
                _tempWS.Cells["L4"].Value = langDict["txtUse10KBased"];

                //_tempWS.Cells["A1"].Value = (pLangCode == "en-GB" ? __compGroupEName : __compGroupName) + " " + langDict["txtTitle"];
                _tempWS.Cells["A1"].Value = (_lookupLangList.Where(q => q.wType == "TT_COMPANY_GRP").Select(s => s.wTitle).FirstOrDefault() ?? __compGroupName) + " " + langDict["txtTitle"];
                //_ws.Cells["E3"].Value = __wcf.GetCurrCode(pLocation);
                _tempWS.Cells["B3"].Value = _lookupLangList.Where(q => q.wType == "TT_LOCATION" && q.wCode == pLocation).Select(s => s.wTitle).FirstOrDefault() ?? pLocationName;
                _tempWS.Cells["G3"].Value = langDict["txtVisible"] + ((pSearchType == "O") ? langDict["txtOutstanding"] : (pSearchType == "C") ? langDict["txtShowCompletedAmt"] : "");
                //+ "及" + ((pIOUType == "Y") ? Lang.txtDisplay : "不" + Lang.txtDisplay) + "歸還資料";
                _tempWS.Cells["B4"].Value = String.Format("{0}({1})", pSettleDate.ToString("dd-MM-yyyy"), pShift.ToString());
                _tempWS.Cells["B5"].Value = (pAgentID == "") ? langDict["txtAll"] : (pAgentID + "(" + pAgentCName + ")");
                //_tempWS.Cells["B6"].Value = _info.GetRptFnCompaniesStrByLang(pLocation, pLocationGrp, pCompanies, pLangCode);
                _tempWS.Cells["B6"].Value = _info.GetRptFnCagesStrByLang(pLocation, pLocationGrp, pCages, pLangCode);
                _tempWS.Cells["K6"].Value = langDict["txtPrintDate"] + "： " + __localDateTimeNow.ToString("dd-MM-yyyy HH:mm") + " ("
                                    //+ __compMainName 
                                    + (_lookupLangList.Where(q => q.wType == "TT_COMPANY" && q.wCode == __compMainNo.ToString()).Select(s => s.wTitle).FirstOrDefault() ?? __compMainName)
                                    + ")";
                _tempWS.Cells["E5"].Value = langDict["txtLevel"] + "： " + pAgentSubLevelCName + '/' + pShowSubLevelCName;
                _tempWS.Cells["I5"].Value = langDict["txtLineGrp"] + "： " + pShowLineGrp;
                _tempWS.Cells["J5"].Value = (pIncludeOthLineGrp == "Y") ? "(" + langDict["txtIncludePartner"] + ")" : "";

                string[] _showSubLevelType = new string[] { "Y", "G" };
                //Assume data are in order, Sort By wCurrDateTime, wAgentName , wTranType
                char[] _ALChars = "HI".ToCharArray();
                int _startRows = 8;

                string _headerRowStr = (_startRows - 1).ToString();
                _tempWS.Cells["A" + _headerRowStr].Value = langDict["txtDate"];
                _tempWS.Cells["C" + _headerRowStr].Value = langDict["txtRefNo"];
                _tempWS.Cells["D" + _headerRowStr].Value = langDict["txtBorrower"];
                _tempWS.Cells["E" + _headerRowStr].Value = langDict["txtRealCustName"];
                _tempWS.Cells["F" + _headerRowStr].Value = langDict["txtDueDate"];
                _tempWS.Cells["G" + _headerRowStr].Value = langDict["txtDays"];
                _tempWS.Cells["H" + _headerRowStr].Value = langDict["txtCurrCode"];
                _tempWS.Cells["I" + _headerRowStr].Value = langDict["txtAmount"];
                _tempWS.Cells["J" + _headerRowStr].Value = langDict["txtOutstanding"];
                //_tempWS.Cells["K" + _headerRowStr].Value = langDict["txtFreezeAmt"];
                //_tempWS.Cells["L" + _headerRowStr].Value = langDict["txtFreezeOutstanding"];
                _tempWS.Cells["K" + _headerRowStr].Value = langDict["txtRemark"];
                _tempWS.Cells["L" + _headerRowStr].Value = langDict["txtIOUSource"];
                _tempWS.Cells["M" + _headerRowStr].Value = langDict["txtUpdBy"];
                _tempWS.Cells["N" + _headerRowStr].Value = "";
                _tempWS.Cells["O" + _headerRowStr].Value = "";




                foreach (KeyValuePair<string, List<GetRptMarkerResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
                    _ws.Cells["E3"].Value = _itemLst.Key;
                    string prevAgentCode = "";
                    string prevAgentRoll = "";
                    string prevTranType = "";

                    int startRows = _startRows;
                    int index = 0;
                    List<GetRptMarkerResult> _lst = _itemLst.Value;
                    foreach (var item in _lst) {
                        //Construct Header
                        if ((!String.IsNullOrEmpty(item.wAgentRoll) && String.Compare(prevAgentRoll, item.wAgentRoll) != 0 && pShowSubLevel == "N") ||
                           String.Compare(prevAgentCode, item.wAgentCode) != 0) {
                            if (String.Compare(prevAgentRoll, item.wAgentRoll) != 0 && !String.IsNullOrEmpty(item.wAgentRoll) && pShowSubLevel == "N") {
                                _ws.Cells.GetSubrange("A" + startRows.ToString(), "D" + startRows.ToString()).Merged = true;
                                _ws.Cells["A" + startRows.ToString()].Value =
                                    String.Format(langDict["txtAccount"] + ": {0} ({1})/ " + langDict["txtAgentCodeInRoll"] + ": {2} ({3})", item.wAgentCode_Display, item.wAgentCName,
                                    item.wAgentRoll, item.wAgentRollCName);
                            } else {
                                _ws.Cells.GetSubrange("A" + startRows.ToString(), "D" + startRows.ToString()).Merged = true;
                                _ws.Cells["A" + startRows.ToString()].Value =
                                    String.Format(langDict["txtAccount"] + ": {0} ({1})", item.wAgentCode_Display, item.wAgentCName);
                            }
                            startRows++;
                        }

                        if ((!String.IsNullOrEmpty(item.wTranType) &&
                            String.Compare(prevTranType, item.wTranType) != 0) ||
                             String.Compare(prevAgentCode, item.wAgentCode) != 0) {
                            _ws.Cells["B" + startRows.ToString()].Value =
                                (_lookupLangList.Where(q => q.wType == "TT_TRAN_TYPE" && q.wCode == item.wTranType).Select(s => s.wTitle).FirstOrDefault() ?? this.GetTranTypeDisplayName(item.wTranType));
                            //this.GetTranTypeDisplayName(item.wTranType);
                            startRows++;
                        }

                        _ws.Cells["A" + startRows.ToString()].Value = item.wCurDateTime.Value.ToString("yy-MM-dd HH:mm");
                        //_ws.Cells["B" + startRows.ToString()].Value = string.IsNullOrEmpty(item.wCName_LANG) ? item.wCName : item.wCName_LANG;
                        _ws.Cells["B" + startRows.ToString()].Value = string.IsNullOrEmpty(item.wCageCName_TT) ? item.wCageCName : item.wCageCName_TT;
                        _ws.Cells["C" + startRows.ToString()].Value = item.wRefNo;
                        _ws.Cells["D" + startRows.ToString()].Value = item.wBorrower;
                        _ws.Cells["E" + startRows.ToString()].Value = item.wRealCustName;
                        _ws.Cells["F" + startRows.ToString()].Value = item.wDueDate.HasValue ? item.wDueDate.Value.ToString("yy-MM-dd") : "";
                        _ws.Cells["G" + startRows.ToString()].Value = item.wPassDays.Value;
                        _ws.Cells["H" + startRows.ToString()].Value = item.wCurrCode;
                        _ws.Cells["I" + startRows.ToString()].Value = item.wAmount;
                        _ws.Cells["J" + startRows.ToString()].Value = item.wOutstanding;
                        //_ws.Cells["K" + startRows.ToString()].Value = item.wFreezeAmt;
                        //_ws.Cells["L" + startRows.ToString()].Value = (item.wOutstanding - item.wFreezeAmt);
                        _ws.Cells["K" + startRows.ToString()].Value = item.wRemark;
                        _ws.Cells["L" + startRows.ToString()].Value = (!string.IsNullOrEmpty(item.wRollSource)) ? ((langDict.ContainsKey(item.wRollSource)) ? langDict[item.wRollSource] : item.wRollSource) : string.Empty;
                        //_ws.Cells["L" + startRows.ToString()].Value = item.wUpdateUser;
                        _ws.Cells["M" + startRows.ToString()].Value = pShowUsrId ? item.wUsrId : item.wUpdateUser;
                        foreach (var charV in "ABCDEFGHIJKLMNO") {
                            _ws.Cells[charV + startRows.ToString()].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }
                        //foreach (char _c in _ALChars)
                        //{
                        //    _ws.Cells[_c + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        //    _ws.Cells[_c + startRows.ToString()].Style.NumberFormat = "#,##0.####;-#,##0.####";
                        //}
                        startRows++;
                        //construct footer
                        char[] borderCells = "CDEFGHIJKLMNO".ToCharArray();
                        index++;
                        if (index < _lst.Count()) {
                            //Prefetch Next element to check whether next element has change to determine Subtotal is required to add.
                            //Add Type Subtotal e.g. IOU 總額,股本總額
                            if (String.Compare(_lst.ElementAt(index).wTranType, item.wTranType) != 0 ||
                                String.Compare(_lst.ElementAt(index).wAgentCode, item.wAgentCode) != 0 ||
                                (String.Compare(_lst.ElementAt(index).wAgentRoll, item.wAgentRoll) != 0 && pShowSubLevel == "N")) {
                                var TranTypeSum = from record in _lst
                                                  where record.wAgentCode == item.wAgentCode &&
                                                        (record.wAgentRoll == item.wAgentRoll || _showSubLevelType.Contains(pShowSubLevel)) &&
                                                        record.wTranType == item.wTranType
                                                  group record by new { record.wTranType } into x
                                                  select new {
                                                      wAmount = x.Sum(q => q.wAmount),
                                                      wOutstanding = x.Sum(q => q.wOutstanding),
                                                      wFreezeAmt = x.Sum(q => q.wFreezeAmt),
                                                      wFreezeOutstanding = x.Sum(q => (q.wOutstanding - q.wFreezeAmt))
                                                  };

                                //Fill Cells with Gray Color
                                foreach (var charV in borderCells) {
                                    _ws.Cells[charV + startRows.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                    _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                }
                                _ws.Cells.GetSubrange("F" + startRows.ToString(), "H" + startRows.ToString()).Merged = true;
                                _ws.Cells["H" + startRows.ToString()].Value =
                                    String.Format("{0} " + langDict["txtTotAmount"],
                                    //this.GetTranTypeDisplayName(item.wTranType)
                                    (_lookupLangList.Where(q => q.wType == "TT_TRAN_TYPE" && q.wCode == item.wTranType).Select(s => s.wTitle).FirstOrDefault() ?? this.GetTranTypeDisplayName(item.wTranType))
                                    );
                                _ws.Cells["I" + startRows.ToString()].Value = TranTypeSum.Select(s => s.wAmount).FirstOrDefault();
                                _ws.Cells["J" + startRows.ToString()].Value = TranTypeSum.Select(s => s.wOutstanding).FirstOrDefault();
                                _ws.Cells["K" + startRows.ToString()].Value = TranTypeSum.Select(s => s.wFreezeAmt).FirstOrDefault();
                                _ws.Cells["L" + startRows.ToString()].Value = TranTypeSum.Select(s => s.wFreezeOutstanding).FirstOrDefault();
                                //
                                //foreach (char _c in _ALChars)
                                //{
                                //    _ws.Cells[_c + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                //    _ws.Cells[_c + startRows.ToString()].Style.NumberFormat = "#,##0.####;-#,##0.####";
                                //}
                                startRows++;
                            }
                            // Grand Total of Agent
                            if (String.Compare(_lst.ElementAt(index).wAgentCode, item.wAgentCode) != 0 ||
                                (String.Compare(_lst.ElementAt(index).wAgentRoll, item.wAgentRoll) != 0 && pShowSubLevel == "N")) {
                                var AgentSum = from record in _lst
                                               where record.wAgentCode == item.wAgentCode &&
                                                    (record.wAgentRoll == item.wAgentRoll || _showSubLevelType.Contains(pShowSubLevel))
                                               group record by record.wAgentCode into x
                                               select new {
                                                   wAmount = x.Sum(q => q.wAmount),
                                                   wOutstanding = x.Sum(q => q.wOutstanding),
                                                   wFreezeAmt = x.Sum(q => q.wFreezeAmt),
                                                   wFreezeOutstanding = x.Sum(q => (q.wOutstanding - q.wFreezeAmt))
                                               };

                                foreach (var charV in borderCells) {
                                    _ws.Cells[charV + startRows.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                    _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                }
                                _ws.Cells.GetSubrange("F" + startRows.ToString(), "H" + startRows.ToString()).Merged = true;
                                _ws.Cells["H" + startRows.ToString()].Value =
                                    String.Format("{0}({1})" + langDict["txtTotAmount"], item.wAgentCode_Display, item.wAgentCName);
                                _ws.Cells["I" + startRows.ToString()].Value = AgentSum.Select(s => s.wAmount).FirstOrDefault();
                                _ws.Cells["J" + startRows.ToString()].Value = AgentSum.Select(s => s.wOutstanding).FirstOrDefault();
                                //_ws.Cells["K" + startRows.ToString()].Value = AgentSum.Select(s => s.wFreezeAmt).FirstOrDefault();
                                //_ws.Cells["L" + startRows.ToString()].Value = AgentSum.Select(s => s.wFreezeOutstanding).FirstOrDefault();
                                //
                                //foreach (char _c in _ALChars)
                                //{
                                //    _ws.Cells[_c + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                //    _ws.Cells[_c + startRows.ToString()].Style.NumberFormat = "#,##0.####;-#,##0.####";
                                //}
                                startRows++;
                            }
                        } else {
                            //Should be last row
                            var TranTypeSum = from record in _lst
                                              where record.wAgentCode == item.wAgentCode &&
                                                    record.wAgentRoll == item.wAgentRoll &&
                                                    record.wTranType == item.wTranType
                                              group record by new { record.wTranType } into x
                                              select new {
                                                  wAmount = x.Sum(q => q.wAmount),
                                                  wOutstanding = x.Sum(q => q.wOutstanding),
                                                  wFreezeAmt = x.Sum(q => q.wFreezeAmt),
                                                  wFreezeOutstanding = x.Sum(q => (q.wOutstanding - q.wFreezeAmt))
                                              };

                            foreach (var charV in borderCells) {
                                _ws.Cells[charV + startRows.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            }
                            _ws.Cells.GetSubrange("F" + startRows.ToString(), "H" + startRows.ToString()).Merged = true;
                            _ws.Cells["H" + startRows.ToString()].Value =
                                String.Format("{0}" + langDict["txtTotAmount"], this.GetTranTypeDisplayName(item.wTranType));
                            _ws.Cells["I" + startRows.ToString()].Value = TranTypeSum.Select(s => s.wAmount).FirstOrDefault();
                            _ws.Cells["J" + startRows.ToString()].Value = TranTypeSum.Select(s => s.wOutstanding).FirstOrDefault();
                            //_ws.Cells["K" + startRows.ToString()].Value = TranTypeSum.Select(s => s.wFreezeAmt).FirstOrDefault();
                            //_ws.Cells["L" + startRows.ToString()].Value = TranTypeSum.Select(s => s.wFreezeOutstanding).FirstOrDefault();
                            //
                            //foreach (char _c in _ALChars)
                            //{
                            //    _ws.Cells[_c + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            //    _ws.Cells[_c + startRows.ToString()].Style.NumberFormat = "#,##0.####;-#,##0.####";
                            //}
                            startRows++;
                            var AgentSum = from record in _lst
                                           where record.wAgentCode == item.wAgentCode &&
                                               record.wAgentRoll == item.wAgentRoll
                                           group record by record.wAgentCode into x
                                           select new {
                                               wAmount = x.Sum(q => q.wAmount),
                                               wOutstanding = x.Sum(q => q.wOutstanding),
                                               wFreezeAmt = x.Sum(q => q.wFreezeAmt),
                                               wFreezeOutstanding = x.Sum(q => (q.wOutstanding - q.wFreezeAmt))
                                           };

                            foreach (var charV in borderCells) {
                                _ws.Cells[charV + startRows.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            }
                            _ws.Cells.GetSubrange("F" + startRows.ToString(), "H" + startRows.ToString()).Merged = true;
                            _ws.Cells["H" + startRows.ToString()].Value =
                                String.Format("{0}({1})" + langDict["txtTotAmount"], item.wAgentCode_Display, item.wAgentCName);
                            _ws.Cells["I" + startRows.ToString()].Value = AgentSum.Select(s => s.wAmount).FirstOrDefault();
                            _ws.Cells["J" + startRows.ToString()].Value = AgentSum.Select(s => s.wOutstanding).FirstOrDefault();
                            //_ws.Cells["K" + startRows.ToString()].Value = AgentSum.Select(s => s.wFreezeAmt).FirstOrDefault();
                            //_ws.Cells["L" + startRows.ToString()].Value = AgentSum.Select(s => s.wFreezeOutstanding).FirstOrDefault();
                            //
                            //foreach (char _c in _ALChars)
                            //{
                            //    _ws.Cells[_c + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            //    _ws.Cells[_c + startRows.ToString()].Style.NumberFormat = "#,##0.####;-#,##0.####";
                            //}
                            startRows++;

                            // Show the Grand total
                            string _typeDesc = "";
                            var query = from record in _lst
                                        group record by new { record.wTranType, record.wCurrCode } into x
                                        select new {
                                            wTranType = x.FirstOrDefault().wTranType,
                                            wCurrCode = x.FirstOrDefault().wCurrCode,
                                            wAmount = x.Sum(p => p.wAmount),
                                            wOutstanding = x.Sum(p => p.wOutstanding),
                                            wFreezeAmt = x.Sum(q => q.wFreezeAmt),
                                            wFreezeOutstanding = x.Sum(q => (q.wOutstanding - q.wFreezeAmt))
                                        };
                            //
                            foreach (var _rec in query.ToList().OrderBy(q => q.wTranType).OrderBy(q => q.wCurrCode)) {
                                _typeDesc = (_rec.wTranType == "CIO") ? langDict["txtTranGroupCI"] : (_rec.wTranType == "IO") ? "IOU" : langDict["txtIOUTranType_S"];
                                _ws.Cells.GetSubrange("F" + startRows.ToString(), "G" + startRows.ToString()).Merged = true;
                                _ws.Cells["G" + startRows.ToString()].Value = langDict["txtAll"] + _typeDesc;
                                _ws.Cells["H" + startRows.ToString()].Value = _rec.wCurrCode;
                                _ws.Cells["I" + startRows.ToString()].Value = _rec.wAmount;
                                _ws.Cells["J" + startRows.ToString()].Value = _rec.wOutstanding;
                                //_ws.Cells["K" + startRows.ToString()].Value = _rec.wFreezeAmt;
                                //_ws.Cells["L" + startRows.ToString()].Value = _rec.wFreezeOutstanding;
                                //
                                foreach (var charV in "GHIJKL".ToCharArray()) {
                                    _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                }
                                //
                                //foreach (char _c in _ALChars)
                                //{
                                //    _ws.Cells[_c + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                //    _ws.Cells[_c + startRows.ToString()].Style.NumberFormat = "#,##0.####;-#,##0.####";
                                //}
                                startRows++;
                            }
                        }

                        prevAgentCode = item.wAgentCode;
                        prevAgentRoll = item.wAgentRoll;
                        prevTranType = item.wTranType;
                    }
                }

                if (_allLst.Count == 0) {
                    _tempWS.Cells["A" + _startRows.ToString()].Value = langDict["txtNoRecord"];
                } else {
                    __excel.Worksheets[0].Delete();
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);

            }

            return __streamArr;
        }
    }
}