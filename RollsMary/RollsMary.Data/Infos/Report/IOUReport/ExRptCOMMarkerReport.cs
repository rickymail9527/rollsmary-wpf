using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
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
    /// 綜合借貸現況表
    /// </summary>
    public class ExRptComMarkerReport : BaseExcelReport, IExcelReport {
        public ExRptComMarkerReport(NameValueCollection valCollect) {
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
            string pShowSpecial = "";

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

            if (__valCollect["pShowSpecial"] is string) pShowSpecial = __valCollect["pShowSpecial"].ToString();
            if (__valCollect["pIncludeNonSettle"] is string) pIncludeNonSettle = __valCollect["pIncludeNonSettle"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = RollsMary.Share.Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = RollsMary.Share.Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pShowNonSettle"] is string) pShowNonSettle = __valCollect["pShowNonSettle"].ToString();
            if (__valCollect["pOperateRefNo"] is string) pOperateRefNo = __valCollect["pOperateRefNo"].ToString();
            if (__valCollect["pForeignTourNo"] is string) pForeignTourNo = __valCollect["pForeignTourNo"].ToString();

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

                string prevAgentCode = "";
                string prevAgentRoll = "";
                string prevTranType = "";

                string _templatePath = __currDirectory + "ExcelTemplate\\RptComMarker.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                #region 借貸
                List<GetRptMarkerResult> _allLst = _info.GetMarkerReport(pAgentCodeIn, "N", pSearchType, pShowSubLevel, pCompanies, pCages, pRefNo, pSettleDate, pShift, pLineGrp, pShowLevel,
                                                                           pShowOverDueOnly, pShowLineGrp, pIncludeOthLineGrp, pOverDueDays, pType, pRollSource, pLangCode);
                Dictionary<string, List<GetRptMarkerResult>> _dict1 = new Dictionary<string, List<GetRptMarkerResult>>();
                if (_allLst.Count() > 0) {
                    foreach (GetRptMarkerResult _rec in _allLst) {
                        if (!__isMacauTime && _rec.wCurDateTime != null) {
                            _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        }
                        if (!__isMacauTime && _rec.wDueDate != null) {
                            _rec.wDueDate = ((DateTime)_rec.wDueDate).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wDueDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wDueDate)) ? 1 : 0);
                        }

                        if (_dict1.ContainsKey(_rec.wCurrCode)) {
                            _dict1[_rec.wCurrCode].Add(_rec);
                        } else {
                            _dict1.Add(_rec.wCurrCode, new List<GetRptMarkerResult>() { _rec });
                        }
                    }
                }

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
                _tempWS.Cells["K" + _headerRowStr].Value = langDict["txtFreezeAmt"];
                _tempWS.Cells["L" + _headerRowStr].Value = langDict["txtFreezeOutstanding"];
                _tempWS.Cells["M" + _headerRowStr].Value = langDict["txtRemark"];
                _tempWS.Cells["N" + _headerRowStr].Value = langDict["txtIOUSource"];
                _tempWS.Cells["O" + _headerRowStr].Value = langDict["txtUpdBy"];



                foreach (KeyValuePair<string, List<GetRptMarkerResult>> _itemLst in _dict1) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(_tempWS.Name + "-" + _itemLst.Key, _tempWS);
                    _ws.Cells["E3"].Value = _itemLst.Key;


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
                        _ws.Cells["K" + startRows.ToString()].Value = item.wFreezeAmt;
                        _ws.Cells["L" + startRows.ToString()].Value = (item.wOutstanding - item.wFreezeAmt);
                        _ws.Cells["M" + startRows.ToString()].Value = item.wRemark;
                        _ws.Cells["N" + startRows.ToString()].Value = (!string.IsNullOrEmpty(item.wRollSource)) ? ((langDict.ContainsKey(item.wRollSource)) ? langDict[item.wRollSource] : item.wRollSource) : string.Empty;
                        //_ws.Cells["L" + startRows.ToString()].Value = item.wUpdateUser;
                        _ws.Cells["O" + startRows.ToString()].Value = pShowUsrId ? item.wUsrId : item.wUpdateUser;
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
                                _ws.Cells["K" + startRows.ToString()].Value = AgentSum.Select(s => s.wFreezeAmt).FirstOrDefault();
                                _ws.Cells["L" + startRows.ToString()].Value = AgentSum.Select(s => s.wFreezeOutstanding).FirstOrDefault();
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
                            _ws.Cells["K" + startRows.ToString()].Value = TranTypeSum.Select(s => s.wFreezeAmt).FirstOrDefault();
                            _ws.Cells["L" + startRows.ToString()].Value = TranTypeSum.Select(s => s.wFreezeOutstanding).FirstOrDefault();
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
                            _ws.Cells["K" + startRows.ToString()].Value = AgentSum.Select(s => s.wFreezeAmt).FirstOrDefault();
                            _ws.Cells["L" + startRows.ToString()].Value = AgentSum.Select(s => s.wFreezeOutstanding).FirstOrDefault();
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
                                _ws.Cells["K" + startRows.ToString()].Value = _rec.wFreezeAmt;
                                _ws.Cells["L" + startRows.ToString()].Value = _rec.wFreezeOutstanding;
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
                    var wsNew = __excel.Worksheets.AddCopy(_tempWS.Name + "1", _tempWS);
                    __excel.Worksheets[0].Delete();
                    wsNew.Name = wsNew.Name.Substring(0, wsNew.Name.Length - 1);
                } else {
                    __excel.Worksheets[0].Delete();
                }
                #endregion 借貸

                //2019-08-19 IsTelB時隱藏營運和海外
                if (!base.__IsTelB) {
                    #region 營運&海外
                    pShowOverDueOnly = "N";
                    pShowNonSettle = "N";
                    if (pShowSpecial.Contains(SpecialMarkerType.SP_EXPRIED.ToString())) {
                        pShowSubLevelCName = ConstantString.CHECKBOXVALUE_Y;
                        pShowOverDueOnly = "Y";
                    }
                    //2018-07-02 Fix OP#20102 之前匯出來的報表是會由之前幾年到2018/6/24所有的客人海外借貸欠數都會全部列出來 (請看附件1),
                    // 但現在匯出的只有最近的客人海外借貸欠數, 沒有之前的資料(請看附件2),
                    //if (pShowSpecial.Contains(SpecialMarkerType.SP_NOSETTLE.ToString()) || (_pType != "Y" && pShowSpecial == "")) {
                    if (pShowSpecial.Contains(SpecialMarkerType.SP_NOSETTLE.ToString())) {
                        pShowNonSettle = ConstantString.CHECKBOXVALUE_Y;
                    }


                    switch (pShowSubLevel) {
                        case "N":
                            pShowSubLevelCName = Lang.global_txtStanda;
                            break;

                        case "Y":
                            pShowSubLevelCName = Lang.global_txtNameShow;
                            break;

                        case "G":
                            pShowSubLevelCName = Lang.global_txtNameHidden;
                            break;
                    }

                    string[] pTypes = new string[] { "Y", "F" };
                    foreach (var _pType in pTypes) {
                        List<GetRptSpecialMarkerResult> _lstAll = _info.GetSpecialMarkerReport(pAgentCodeIn, "N", pSearchType, pShowSubLevel, pCompanies, pCages, pRefNo, pSettleDate, pShift, pLineGrp, pShowLevel,
                                                                                      pShowOverDueOnly, pShowLineGrp, pIncludeOthLineGrp, pOverDueDays, _pType, pFDate, pTDate, pShowNonSettle, pOperateRefNo, pForeignTourNo, pLangCode, pIncludeNonSettle);
                        Dictionary<string, List<GetRptSpecialMarkerResult>> _dict2 = new Dictionary<string, List<GetRptSpecialMarkerResult>>();
                        if (_lstAll.Count() > 0) {
                            foreach (GetRptSpecialMarkerResult _rec in _lstAll) {
                                if (!__isMacauTime && _rec.wCurDateTime != null) {
                                    _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                                    ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                                }
                                if (!__isMacauTime && _rec.wLoanDateTime != null) {
                                    _rec.wLoanDateTime = ((DateTime)_rec.wLoanDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                                    ((DateTime)_rec.wLoanDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wLoanDateTime)) ? 1 : 0);
                                }
                                if (!__isMacauTime && _rec.wCheckOutDateTime != null) {
                                    _rec.wCheckOutDateTime = ((DateTime)_rec.wCheckOutDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                                    ((DateTime)_rec.wCheckOutDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCheckOutDateTime)) ? 1 : 0);
                                }

                                if (_dict2.ContainsKey(_rec.wSettleCurrCode)) {
                                    _dict2[_rec.wSettleCurrCode].Add(_rec);
                                } else {
                                    _dict2.Add(_rec.wSettleCurrCode, new List<GetRptSpecialMarkerResult>() { _rec });
                                }
                            }
                        }

                        //string _templatePath = __currDirectory + "ExcelTemplate\\RptSpecialMarker.xlsx";
                        //__excel = ExcelFile.Load(_templatePath);
                        // ExcelWorksheet _tempWS = __excel.Worksheets[0];
                        //int startRows = 8;
                        //int index = 0;
                        _tempWS = __excel.Worksheets[0];
                        prevAgentCode = "";
                        prevAgentRoll = "";
                        prevTranType = "";
                        if (_pType == "C") {
                            _tempWS.Cells["A1"].Value = __compGroupName + Lang.txtRSpecialMarkerRpt_C;
                            _tempWS.Cells["F7"].Value = "";
                            _tempWS.Cells["G7"].Value = "";
                        }

                        if (_pType == "Y")
                            _tempWS.Cells["A1"].Value = __compGroupName + Lang.typeSPECIALMARKERRPT_ReportGrp;

                        if (_pType == "F") {
                            _tempWS.Cells["A1"].Value = __compGroupName + Lang.typeFORSPECMARKRPT_ReportGrp;
                            _tempWS.Cells["F7"].Value = Lang.wTelSMSForeign;
                            _tempWS.Cells["G7"].Value = Lang.global_txtForeign;
                        }

                        _tempWS.Cells["G2"].Value = Lang.txtDisplay + ((pSearchType == "O") ? Lang.global_optMarker_O : (pSearchType == "C") ? Lang.global_optMarker_C : "")
                                                      + ((pIncludeNonSettle == "Y" && _pType == "F") ? ", " + Lang.txtIncludeNonSettle : "");
                        _tempWS.Cells["F3"].Value = _info.GetCurrencyCode(pLocation);
                        _tempWS.Cells["B3"].Value = pLocationName;
                        //+ "及" + ((pIOUType == "Y") ? Lang.txtDisplay : "不" + Lang.txtDisplay) + "歸還資料";
                        _tempWS.Cells["B4"].Value = String.Format("{0}({1})", pSettleDate.ToString("dd-MM-yyyy"), pShift.ToString());
                        _tempWS.Cells["B5"].Value = (pAgentID == "") ? Lang.global_txtAll : (pAgentID + "(" + pAgentCName + ")");
                        //_tempWS.Cells["B6"].Value = _info.GetRptFnCompaniesStr(pLocation, pLocationGrp, pCompanies);
                        _tempWS.Cells["B6"].Value = _info.GetRptFnCagesStr(pLocation, pLocationGrp, pCages, StatusType.A);
                        _tempWS.Cells["F4"].Value = Lang.txtPrintDate + "： " + DateTime.Now.ToString("dd-MM-yyyy HH:mm") + " (" + __compMainName + ")";
                        _tempWS.Cells["E5"].Value = Lang.global_txtLevel + "： " + pAgentSubLevelCName + '/' + pShowSubLevelCName;
                        _tempWS.Cells["I5"].Value = Lang.txtLineGrp + "： " + pShowLineGrp;
                        _tempWS.Cells["J5"].Value = (pIncludeOthLineGrp == "Y") ? "(" + Lang.txtIncludePartner + ")" : "";
                        foreach (KeyValuePair<string, List<GetRptSpecialMarkerResult>> _itemLst in _dict2) {
                            ExcelWorksheet _ws = __excel.Worksheets.AddCopy(_tempWS.Name + "-" + _itemLst.Key, _tempWS);
                            int index = 0;
                            int startRows = 8;
                            _ws.Cells["F3"].Value = _itemLst.Key;

                            //string[] _showSubLevelType = new string[] { "Y", "G" };
                            _ALChars = "KLOPQR".ToCharArray();
                            List<GetRptSpecialMarkerResult> _lst = _itemLst.Value;
                            foreach (var item in _lst) {
                                //Construct Header
                                if ((!String.IsNullOrEmpty(item.wAgentRoll) && String.Compare(prevAgentRoll, item.wAgentRoll) != 0 && pShowSubLevel == "N") ||
                                   String.Compare(prevAgentCode, item.wAgentCode) != 0) {
                                    if (String.Compare(prevAgentRoll, item.wAgentRoll) != 0 && !String.IsNullOrEmpty(item.wAgentRoll) && pShowSubLevel == "N") {
                                        _ws.Cells.GetSubrange("A" + startRows.ToString(), "F" + startRows.ToString()).Merged = true;
                                        _ws.Cells["A" + startRows.ToString()].Value =
                                            String.Format(Lang.typeAGENT_Core + ": {0} ({1})/ " + DbLang.wAgentCodeInRoll + ": {2} ({3})", item.wAgentCode_Display, item.wAgentCName,
                                            item.wAgentRoll, item.wAgentRollCName); ;
                                    } else {
                                        _ws.Cells.GetSubrange("A" + startRows.ToString(), "F" + startRows.ToString()).Merged = true;
                                        _ws.Cells["A" + startRows.ToString()].Value =
                                            String.Format(Lang.typeAGENT_Core + ": {0} ({1})", item.wAgentCode_Display, item.wAgentCName);
                                    }
                                    startRows++;
                                }

                                if ((!String.IsNullOrEmpty(item.wTranType) &&
                                    String.Compare(prevTranType, item.wTranType) != 0) ||
                                     String.Compare(prevAgentCode, item.wAgentCode) != 0) {
                                    _ws.Cells["B" + startRows.ToString()].Value =
                                        this.GetTranTypeDisplayName(item.wTranType);
                                    startRows++;
                                }

                                _ws.Cells["A" + startRows.ToString()].Value = item.wLoanDateTime.Value.ToString("yy-MM-dd");
                                _ws.Cells["B" + startRows.ToString()].Value = item.wCheckOutDateTime.HasValue ? item.wCheckOutDateTime.Value.ToString("yy-MM-dd") : "";
                                _ws.Cells["C" + startRows.ToString()].Value = item.wCurDateTime.Value.ToString("yy-MM-dd HH:mm");
                                //_ws.Cells["D" + startRows.ToString()].Value = item.wCName;
                                _ws.Cells["D" + startRows.ToString()].Value = item.wCageCName;
                                _ws.Cells["E" + startRows.ToString()].Value = item.wRefNo;
                                if (_pType == "Y")
                                    _ws.Cells["F" + startRows.ToString()].Value = item.wOperateRefNo;
                                else if (pType == "F") {
                                    _ws.Cells["F" + startRows.ToString()].Value = item.wForeignTourNo;
                                }

                                if (_pType == "F") {
                                    _ws.Cells["G" + startRows.ToString()].Value = item.wSiteCName;
                                } else if (item.wStatus == null || item.wStatus == string.Empty) {
                                    _ws.Cells["G" + startRows.ToString()].Value = "";
                                } else {
                                    switch (Int32.Parse(item.wStatus)) {
                                        case 1: // 設定中
                                            _ws.Cells["G" + startRows.ToString()].Value = Lang.txtSetting;
                                            break;

                                        case 2: // 在埸
                                            _ws.Cells["G" + startRows.ToString()].Value = Lang.txtOnSite;
                                            break;

                                        case 3: // 離埸
                                            _ws.Cells["G" + startRows.ToString()].Value = Lang.txtOutSite;
                                            break;

                                        case 4: // 結算
                                            _ws.Cells["G" + startRows.ToString()].Value = Lang.txtSettle;
                                            break;
                                    }
                                }
                                _ws.Cells["H" + startRows.ToString()].Value = item.wBorrower;
                                _ws.Cells["I" + startRows.ToString()].Value = item.wDueDate.HasValue ? item.wDueDate.Value.ToString("yy-MM-dd") : "";
                                _ws.Cells["J" + startRows.ToString()].Value = item.wPassDays;
                                _ws.Cells["K" + startRows.ToString()].Value = item.wCreditDay;
                                _ws.Cells["L" + startRows.ToString()].Value = item.wPenaltyRate;
                                if (item.wTranType == "F") {
                                    _ws.Cells["M" + startRows.ToString()].Value = item.wSiteCName;
                                } else {
                                    _ws.Cells["M" + startRows.ToString()].Value = item.wBetLocation;
                                }
                                _ws.Cells["N" + startRows.ToString()].Value = item.wCurrCode;
                                _ws.Cells["O" + startRows.ToString()].Value = item.wAmount;
                                _ws.Cells["P" + startRows.ToString()].Value = item.wOutstanding;
                                _ws.Cells["Q" + startRows.ToString()].Value = item.wAmount * item.wFxRate;
                                _ws.Cells["R" + startRows.ToString()].Value = item.wOutstanding * item.wFxRate;
                                _ws.Cells["S" + startRows.ToString()].Value = item.wRemark;
                                //_ws.Cells["T" + startRows.ToString()].Value = item.wUpdateUser;
                                _ws.Cells["T" + startRows.ToString()].Value = pShowUsrId ? item.wUsrId : item.wUpdateUser;

                                foreach (var charV in "ABCDEFGHIJKLMNOPQRST") {
                                    _ws.Cells[charV + startRows.ToString()].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                }
                                foreach (char _c in _ALChars) {
                                    _ws.Cells[_c + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                    _ws.Cells[_c + startRows.ToString()].Style.NumberFormat = "#,##0.0#;-#,##0.0#";
                                }
                                startRows++;
                                //construct footer
                                char[] borderCells = "MNOPQRST".ToCharArray();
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
                                                          select new { wAmount = x.Sum(q => q.wAmount), wOutstanding = x.Sum(q => q.wOutstanding) };

                                        //Fill Cells with Gray Color
                                        foreach (var charV in borderCells) {
                                            _ws.Cells[charV + startRows.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                            _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                        }
                                        _ws.Cells.GetSubrange("M" + startRows.ToString(), "P" + startRows.ToString()).Merged = true;
                                        _ws.Cells["N" + startRows.ToString()].Value =
                                            String.Format("{0}" + DbLang.wAmount, this.GetTranTypeDisplayName(item.wTranType));
                                        //_ws.Cells["I" + startRows.ToString()].Value = TranTypeSum.FirstOrDefault().wAmount;
                                        //_ws.Cells["J" + startRows.ToString()].Value = TranTypeSum.FirstOrDefault().wOutstanding;
                                        _ws.Cells["Q" + startRows.ToString()].Value = TranTypeSum.FirstOrDefault().wAmount * item.wFxRate;
                                        _ws.Cells["R" + startRows.ToString()].Value = TranTypeSum.FirstOrDefault().wOutstanding * item.wFxRate;
                                        //
                                        foreach (char _c in _ALChars) {
                                            _ws.Cells[_c + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                            _ws.Cells[_c + startRows.ToString()].Style.NumberFormat = "#,##0.0#;-#,##0.0#";
                                        }
                                        startRows++;
                                    }
                                    // Grand Total of Agent
                                    if (String.Compare(_lst.ElementAt(index).wAgentCode, item.wAgentCode) != 0 ||
                                        (String.Compare(_lst.ElementAt(index).wAgentRoll, item.wAgentRoll) != 0 && pShowSubLevel == "N")) {
                                        var AgentSum = from record in _lst
                                                       where record.wAgentCode == item.wAgentCode &&
                                                            (record.wAgentRoll == item.wAgentRoll || _showSubLevelType.Contains(pShowSubLevel))
                                                       group record by record.wAgentCode into x
                                                       select new { wAmount = x.Sum(q => q.wAmount), wOutstanding = x.Sum(q => q.wOutstanding) };

                                        foreach (var charV in borderCells) {
                                            _ws.Cells[charV + startRows.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                            _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                        }
                                        _ws.Cells.GetSubrange("M" + startRows.ToString(), "P" + startRows.ToString()).Merged = true;
                                        _ws.Cells["N" + startRows.ToString()].Value =
                                            String.Format("{0}({1})" + DbLang.wAmount, item.wAgentCode_Display, item.wAgentCName);
                                        //_ws.Cells["I" + startRows.ToString()].Value = AgentSum.FirstOrDefault().wAmount;
                                        //_ws.Cells["J" + startRows.ToString()].Value = AgentSum.FirstOrDefault().wOutstanding;
                                        _ws.Cells["Q" + startRows.ToString()].Value = AgentSum.FirstOrDefault().wAmount * item.wFxRate;
                                        _ws.Cells["R" + startRows.ToString()].Value = AgentSum.FirstOrDefault().wOutstanding * item.wFxRate;
                                        //
                                        foreach (char _c in _ALChars) {
                                            _ws.Cells[_c + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                            _ws.Cells[_c + startRows.ToString()].Style.NumberFormat = "#,##0.0#;-#,##0.0#";
                                        }
                                        startRows++;
                                    }
                                } else {
                                    //Should be last row
                                    var TranTypeSum = from record in _lst
                                                      where record.wAgentCode == item.wAgentCode &&
                                                            record.wAgentRoll == item.wAgentRoll &&
                                                            record.wTranType == item.wTranType
                                                      group record by new { record.wTranType } into x
                                                      select new { wAmount = x.Sum(q => q.wAmount), wOutstanding = x.Sum(q => q.wOutstanding) };

                                    foreach (var charV in borderCells) {
                                        _ws.Cells[charV + startRows.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                        _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                    }
                                    _ws.Cells.GetSubrange("M" + startRows.ToString(), "P" + startRows.ToString()).Merged = true;
                                    _ws.Cells["N" + startRows.ToString()].Value =
                                        String.Format("{0}" + DbLang.wAmount, this.GetTranTypeDisplayName(item.wTranType));
                                    //_ws.Cells["I" + startRows.ToString()].Value = TranTypeSum.FirstOrDefault().wAmount;
                                    //_ws.Cells["J" + startRows.ToString()].Value = TranTypeSum.FirstOrDefault().wOutstanding;
                                    _ws.Cells["Q" + startRows.ToString()].Value = TranTypeSum.FirstOrDefault().wAmount * item.wFxRate;
                                    _ws.Cells["R" + startRows.ToString()].Value = TranTypeSum.FirstOrDefault().wOutstanding * item.wFxRate;
                                    //
                                    foreach (char _c in _ALChars) {
                                        _ws.Cells[_c + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                        _ws.Cells[_c + startRows.ToString()].Style.NumberFormat = "#,##0.0#;-#,##0.0#";
                                    }
                                    startRows++;
                                    var AgentSum = from record in _lst
                                                   where record.wAgentCode == item.wAgentCode &&
                                                       record.wAgentRoll == item.wAgentRoll
                                                   group record by record.wAgentCode into x
                                                   select new { wAmount = x.Sum(q => q.wAmount), wOutstanding = x.Sum(q => q.wOutstanding) };

                                    foreach (var charV in borderCells) {
                                        _ws.Cells[charV + startRows.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                        _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                    }
                                    _ws.Cells.GetSubrange("M" + startRows.ToString(), "P" + startRows.ToString()).Merged = true;
                                    _ws.Cells["N" + startRows.ToString()].Value =
                                        String.Format("{0}({1})" + DbLang.wAmount, item.wAgentCode_Display, item.wAgentCName);
                                    //_ws.Cells["I" + startRows.ToString()].Value = AgentSum.FirstOrDefault().wAmount;
                                    //_ws.Cells["J" + startRows.ToString()].Value = AgentSum.FirstOrDefault().wOutstanding;
                                    _ws.Cells["Q" + startRows.ToString()].Value = AgentSum.FirstOrDefault().wAmount * item.wFxRate;
                                    _ws.Cells["R" + startRows.ToString()].Value = AgentSum.FirstOrDefault().wOutstanding * item.wFxRate;
                                    //
                                    foreach (char _c in _ALChars) {
                                        _ws.Cells[_c + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                        _ws.Cells[_c + startRows.ToString()].Style.NumberFormat = "#,##0.0#;-#,##0.0#";
                                    }
                                    startRows++;

                                    // Show the Grand total
                                    string _typeDesc = "";
                                    decimal _CIOTotalAmt = 0; decimal _CIOTotalOut = 0;
                                    decimal _IOTotalAmt = 0; decimal _IOTotalOut = 0;
                                    decimal _CapTotalAmt = 0; decimal _CapTotalOut = 0;
                                    decimal _TSOTotalAmt = 0; decimal _TSOTotalOut = 0;
                                    decimal _CWOTotalAmt = 0; decimal _CWOTotalOut = 0;
                                    var query = from record in _lst
                                                group record by new { record.wTranType, record.wCurrCode } into x
                                                select new {
                                                    wTranType = x.FirstOrDefault().wTranType,
                                                    wCurrCode = x.FirstOrDefault().wCurrCode,
                                                    wAmount = x.Sum(p => p.wAmount),
                                                    wOutstanding = x.Sum(p => p.wOutstanding),
                                                    wFxRate = x.FirstOrDefault().wFxRate
                                                };
                                    //
                                    foreach (var _rec in query.ToList().OrderBy(q => q.wTranType).OrderBy(q => q.wCurrCode)) {
                                        //_typeDesc = (_rec.wTranType == "CIO") ? Lang.txtComIOU : (_rec.wTranType == "IO") ? "IOU" : Lang.txtSO;
                                        switch (_rec.wTranType) {
                                            case "CIO":
                                                _typeDesc = Lang.txtComIOU;
                                                _CIOTotalAmt += (decimal)(_rec.wAmount * _rec.wFxRate);
                                                _CIOTotalOut += (decimal)(_rec.wOutstanding * _rec.wFxRate);
                                                break;

                                            case "IO":
                                                _typeDesc = Lang.txtTranGroupI;
                                                _IOTotalAmt += (decimal)(_rec.wAmount * _rec.wFxRate);
                                                _IOTotalOut += (decimal)(_rec.wOutstanding * _rec.wFxRate);
                                                break;

                                            case "TSO":
                                                _typeDesc = Lang.txtInsSave;
                                                _TSOTotalAmt += (decimal)(_rec.wAmount * _rec.wFxRate);
                                                _TSOTotalOut += (decimal)(_rec.wOutstanding * _rec.wFxRate);
                                                break;

                                            case "CWO":
                                                _typeDesc = Lang.txtIOUTranTypeLst;
                                                _CWOTotalAmt += (decimal)(_rec.wAmount * _rec.wFxRate);
                                                _CWOTotalOut += (decimal)(_rec.wOutstanding * _rec.wFxRate);
                                                break;

                                            case "SO":
                                                _typeDesc = Lang.global_txtIOUTran_SO;
                                                _CapTotalAmt += (decimal)(_rec.wAmount * _rec.wFxRate);
                                                _CapTotalOut += (decimal)(_rec.wOutstanding * _rec.wFxRate);
                                                break;
                                        }
                                        _ws.Cells.GetSubrange("J" + startRows.ToString(), "K" + startRows.ToString()).Merged = true;
                                        _ws.Cells["K" + startRows.ToString()].Value = Lang.global_txtAll + _typeDesc;
                                        _ws.Cells["L" + startRows.ToString()].Value = _rec.wCurrCode;
                                        //_ws.Cells["I" + startRows.ToString()].Value = _rec.wAmount;
                                        //_ws.Cells["J" + startRows.ToString()].Value = _rec.wOutstanding;
                                        _ws.Cells["M" + startRows.ToString()].Value = _rec.wAmount;
                                        _ws.Cells["N" + startRows.ToString()].Value = _rec.wOutstanding;
                                        //
                                        foreach (var charV in "JKLMN".ToCharArray()) {
                                            _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                        }
                                        //
                                        foreach (char _c in _ALChars) {
                                            _ws.Cells[_c + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                            _ws.Cells[_c + startRows.ToString()].Style.NumberFormat = "#,##0.0#;-#,##0.0#";
                                        }

                                        startRows++;
                                    }
                                    startRows++;

                                    foreach (var charV in "JKLMN".ToCharArray()) {
                                        _ws.Cells.GetSubrange("K" + startRows.ToString(), "L" + startRows.ToString()).Merged = true;
                                        _ws.Cells.GetSubrange("M" + startRows.ToString(), "N" + startRows.ToString()).Merged = true;
                                        _ws.Cells[charV + startRows.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                        _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                        _ws.Cells["K" + startRows.ToString()].Value = Lang.txtIOUTotalAmt + "(HKD)";
                                        _ws.Cells["M" + startRows.ToString()].Value = Lang.txtOutstandingTotalAmt + "(HKD)";
                                        _ws.Cells["K" + startRows.ToString()].Style.Font.Weight = ExcelFont.BoldWeight;
                                        _ws.Cells["M" + startRows.ToString()].Style.Font.Weight = ExcelFont.BoldWeight;
                                    }
                                    startRows++;

                                    if ((_CIOTotalAmt > 0) || (_CIOTotalOut > 0)) {
                                        _ws.Cells.GetSubrange("K" + startRows.ToString(), "L" + startRows.ToString()).Merged = true;
                                        _ws.Cells.GetSubrange("M" + startRows.ToString(), "N" + startRows.ToString()).Merged = true;
                                        _ws.Cells["J" + startRows.ToString()].Value = Lang.txtComIOU;
                                        _ws.Cells["J" + startRows.ToString()].Style.Font.Weight = ExcelFont.BoldWeight;
                                        _ws.Cells["K" + startRows.ToString()].Value = _CIOTotalAmt;
                                        _ws.Cells["M" + startRows.ToString()].Value = _CIOTotalOut;
                                        foreach (var charV in "JKLMN".ToCharArray()) {
                                            _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                            _ws.Cells[charV + startRows.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                        }
                                        foreach (var charV in "JKLMN".ToCharArray()) {
                                            _ws.Cells[charV + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                            _ws.Cells[charV + startRows.ToString()].Style.NumberFormat = "#,##0.0#;-#,##0.0#";
                                        }
                                        startRows++;
                                    }
                                    if ((_IOTotalAmt > 0) || (_IOTotalOut > 0)) {
                                        _ws.Cells.GetSubrange("K" + startRows.ToString(), "L" + startRows.ToString()).Merged = true;
                                        _ws.Cells.GetSubrange("M" + startRows.ToString(), "N" + startRows.ToString()).Merged = true;
                                        _ws.Cells["J" + startRows.ToString()].Value = "IOU";
                                        _ws.Cells["J" + startRows.ToString()].Style.Font.Weight = ExcelFont.BoldWeight;
                                        _ws.Cells["K" + startRows.ToString()].Value = _IOTotalAmt;
                                        _ws.Cells["M" + startRows.ToString()].Value = _IOTotalOut;
                                        foreach (var charV in "JKLMN".ToCharArray()) {
                                            _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                            _ws.Cells[charV + startRows.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                        }
                                        foreach (var charV in "KLMN".ToCharArray()) {
                                            _ws.Cells[charV + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                            _ws.Cells[charV + startRows.ToString()].Style.NumberFormat = "#,##0.0#;-#,##0.0#";
                                        }
                                        startRows++;
                                    }
                                    if ((_CapTotalAmt > 0) || (_CapTotalOut > 0)) {
                                        _ws.Cells.GetSubrange("K" + startRows.ToString(), "L" + startRows.ToString()).Merged = true;
                                        _ws.Cells.GetSubrange("M" + startRows.ToString(), "N" + startRows.ToString()).Merged = true;
                                        _ws.Cells["J" + startRows.ToString()].Value = Lang.txtSO;
                                        _ws.Cells["J" + startRows.ToString()].Style.Font.Weight = ExcelFont.BoldWeight;
                                        _ws.Cells["K" + startRows.ToString()].Value = _CapTotalAmt;
                                        _ws.Cells["M" + startRows.ToString()].Value = _CapTotalOut;
                                        foreach (var charV in "JKLMN".ToCharArray()) {
                                            _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                            _ws.Cells[charV + startRows.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                        }
                                        foreach (var charV in "KLMN".ToCharArray()) {
                                            _ws.Cells[charV + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                            _ws.Cells[charV + startRows.ToString()].Style.NumberFormat = "#,##0.0#;-#,##0.0#";
                                        }
                                        startRows++;
                                    }
                                    if ((_TSOTotalAmt < 0) || (_TSOTotalOut < 0)) {
                                        _ws.Cells.GetSubrange("K" + startRows.ToString(), "L" + startRows.ToString()).Merged = true;
                                        _ws.Cells.GetSubrange("M" + startRows.ToString(), "N" + startRows.ToString()).Merged = true;
                                        _ws.Cells["J" + startRows.ToString()].Value = Lang.txtInsSave;
                                        _ws.Cells["J" + startRows.ToString()].Style.Font.Weight = ExcelFont.BoldWeight;
                                        _ws.Cells["K" + startRows.ToString()].Value = _TSOTotalAmt;
                                        _ws.Cells["M" + startRows.ToString()].Value = _TSOTotalOut;
                                        foreach (var charV in "JKLMN".ToCharArray()) {
                                            _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                            _ws.Cells[charV + startRows.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                        }
                                        foreach (var charV in "KLMN".ToCharArray()) {
                                            _ws.Cells[charV + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                            _ws.Cells[charV + startRows.ToString()].Style.NumberFormat = "#,##0.0#;-#,##0.0#";
                                        }
                                        startRows++;
                                    }
                                    if ((_CWOTotalAmt < 0) || (_CWOTotalOut < 0)) {
                                        _ws.Cells.GetSubrange("K" + startRows.ToString(), "L" + startRows.ToString()).Merged = true;
                                        _ws.Cells.GetSubrange("M" + startRows.ToString(), "N" + startRows.ToString()).Merged = true;
                                        _ws.Cells["J" + startRows.ToString()].Value = Lang.txtIOUTranTypeLst;
                                        _ws.Cells["J" + startRows.ToString()].Style.Font.Weight = ExcelFont.BoldWeight;
                                        _ws.Cells["K" + startRows.ToString()].Value = _CWOTotalAmt;
                                        _ws.Cells["M" + startRows.ToString()].Value = _CWOTotalOut;
                                        foreach (var charV in "JKLMN".ToCharArray()) {
                                            _ws.Cells[charV + startRows.ToString()].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                            _ws.Cells[charV + startRows.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                                        }
                                        foreach (var charV in "KLMN".ToCharArray()) {
                                            _ws.Cells[charV + startRows.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                            _ws.Cells[charV + startRows.ToString()].Style.NumberFormat = "#,##0.0#;-#,##0.0#";
                                        }
                                        startRows++;
                                    }
                                }

                                prevAgentCode = item.wAgentCode;
                                prevAgentRoll = item.wAgentRoll;
                                prevTranType = item.wTranType;
                            }
                            //Hide column for non-F report
                            if (pType != "F") {
                                //_ws.Columns["G"].Hidden = true;
                                //_ws.Columns["H"].Hidden = true;
                                //_ws.Columns["K"].Hidden = true;
                                //_ws.Columns["L"].Hidden = true;
                                _ws.Cells["M6"].Value = Lang.txtSite;
                            }
                            if (pType == "C") {
                                _ws.Columns["A"].Delete();
                                _ws.Columns["B"].Delete();
                            }
                        }

                        if (_lstAll.Count == 0) {
                            _tempWS.Cells["A8"].Value = Lang.txtMsgNoRecord;
                            var wsNew = __excel.Worksheets.AddCopy(_tempWS.Name + "1", _tempWS);
                            __excel.Worksheets[0].Delete();
                            wsNew.Name = wsNew.Name.Substring(0, wsNew.Name.Length - 1);
                        } else {
                            __excel.Worksheets[0].Delete();
                        }
                    }
                    #endregion 營運
                } else {
                    __excel.Worksheets[0].Delete();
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
