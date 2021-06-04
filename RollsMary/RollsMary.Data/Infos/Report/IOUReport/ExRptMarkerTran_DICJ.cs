using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 10.借貸提存表 (rpt link)
    /// Export10RptMarkerTran
    /// </summary>
    public class ExRptMarkerTran_DICJ : BaseExcelReport, IExcelReport {

        public ExRptMarkerTran_DICJ(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pIOUType = "";
            //string pAgentID = "";
            string pAgentCode_Display = "";
            string pAgentCName = "";
            string pLocation = "";
            string pLocationName = "";
            string pIsFromAPI = "";
            string pIncludeInactiveAccount = "";


            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pIOUType"] is string) pIOUType = __valCollect["pIOUType"].ToString();
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            //For display
            //if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode_Display = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pRollSource"] is string) pRollSource = __valCollect["pRollSource"].ToString();
            if (__valCollect["pIsFromAPI"] is string) pIsFromAPI = __valCollect["pIsFromAPI"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            __showReturn = pShowReturn;

            //CH 現金
            //CC 現金碼
            //IOU 借貸
            //*wcf start
            var _info = new ReportInfo();
            List<GetRptMarkerTranResult> _markerDataLst = _info.GetMarkerTran2(pAgentCodeIn, pShowSubLevel, pCompanies, pCages, pFDate, pTDate, pIOUType, pRefNo, pLineGrp, pType, pRollSource, pLangCode, pIncludeInactiveAccount);

            langDict = new Dictionary<string, string>();
            List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rMarkerTran");
            AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeRFORSPECMARKTRANRPT_Report, "rMarkerTran")); //表名            
            AddLangDict("txtAgent", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgent", Lang.txtAgent, "rMarkerTran"));                        //會員賬號
            AddLangDict("txtVisible", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtVisible", Lang.txtDisplay, "rMarkerTran"));                  //顯示
            AddLangDict("txtIOUTranType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType", Lang.txtCapitalMType, "rMarkerTran"));     //借貸類型
            AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea, "rMarkerTran"));                   //地區
            AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.wCurrCode, "rMarkerTran"));                 //貨幣
            AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate, "rMarkerTran"));            //列印日期
            AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate, "rMarkerTran"));                             //日期
            AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation, "rMarkerTran")); //列印地點
            AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.global_txtComp, "rMarkerTran"));              //公司
            AddLangDict("txtRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", Lang.wRefNo, "rMarkerTran"));                          //單號
            AddLangDict("txtRefNo_Rtn", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo_Rtn", Lang.wRtnRefNo, "rMarkerTran"));               //歸還(單號)
            AddLangDict("txtAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmount", Lang.txtMarkerAmount10K, "rMarkerTran"));            //借貸額(萬)
            AddLangDict("txtTotSetAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotSetAmt", Lang.txtTotSetAmt10K, "rMarkerTran"));         //歸還額(萬)
            AddLangDict("txtAccAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccAmount", Lang.txtAccAmount10K, "rMarkerTran"));         //累計數(萬)
            AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.global_txtAll, "rMarkerTran"));                       //所有
            AddLangDict("txtIOUTranType_S", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_S", Lang.global_txtIOUTran_SO, "rMarkerTran"));//股本
            AddLangDict("txtIOUTranType_I", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_I", Lang.txtTranGroupI, "rMarkerTran"));//IOU
            AddLangDict("txtIOUTranType_CI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_CI", Lang.txtComIOU, "rMarkerTran"));     //公司U
            AddLangDict("txtFrom", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFrom", Lang.txtFr, "rMarkerTran"));                             //由
            AddLangDict("txtPreliminary", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPreliminary", Lang.txtPreliminary, "rMarkerTran"));      //最初
            AddLangDict("txtTo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTo", Lang.global_txtTo, "rMarkerTran"));                          //至
            AddLangDict("txtLatest", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLatest", Lang.txtLatest, "rMarkerTran"));                     //最新
            AddLangDict("txtUnderAgent", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUnderAgent", Lang.txtUnderAgent, "rMarkerTran"));         //下線
            AddLangDict("txtOwn", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOwn", Lang.txtOwn, "rMarkerTran"));                              //本人
            AddLangDict("txtSum", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSum", Lang.txtSum, "rMarkerTran"));                              //總和
            AddLangDict("txtAccount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccount", Lang.txtAgentCode, "rMarkerTran"));                //戶口
            AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord, "rMarkerTran"));            //沒有記錄  
            AddLangDict("txtBFAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBFAmount", Lang.txtBFAmount, "rMarkerTran"));            //前額  
            AddLangDict("txtBalance", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBalance", Lang.global_txtBalance, "rMarkerTran"));          //結餘        
            AddLangDict("txtSubLevelBal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSubLevelBal", Lang.txtSubLevelBal, "rMarkerTran"));      //下線累計數  
            AddLangDict("txtSuffix10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSuffix10K", "", "rMarkerTran"));      //下線累計數  
            AddLangDict("txtIOUSource", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUSource", Lang.wRollSource, "rMarkerTran"));                    //借貸來源
            AddLangDict("txtRealCustName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRealCustName", Lang.txtHasRealCustName, "rMarkerTran")); //有實名登記客人名稱
            AddLangDict("txtSelectAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSelectAll", Lang.global_txtSelectAll, "rMarkerTran"));

            List<GetLookUpLangResult> _lookupLangList = _info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMPANY" ||
                                                                                                                q.wType == "TT_LOCATION" ||
                                                                                                                q.wType == "TT_LINEGRP" ||
                                                                                                                q.wType == "TT_COMPANY_GRP" ||
                                                                                                                q.wType == "TT_TRAN_TYPE" ||
                                                                                                                q.wType == "TT_ROLLSOURCE").ToList();
            string _sTitle = "";
            foreach (RollSourceModel iou in RollSource.Options_RollSource_All) {
                _sTitle = "";
                if (_lookupLangList.Where(q => q.wType == "TT_ROLLSOURCE" && q.wCode == iou.Key).Any()) {
                    _sTitle = _lookupLangList.Where(q => q.wType == "TT_ROLLSOURCE" && q.wCode == iou.Key).FirstOrDefault().wTitle;
                }
                AddLangDict(iou.Key, (string.IsNullOrEmpty(_sTitle) ? iou.Title : _sTitle));
                //AddLangDict(iou.Key, _info.GetRptTranslatedCode(_langLst, pLangCode, iou.Key, iou.Title, "rMarkerTran"));
            }

            Dictionary<string, List<GetRptMarkerTranResult>> _dict = new Dictionary<string, List<GetRptMarkerTranResult>>();

            string _prevAgentCode = "";
            string _prevAgentName = "";
            string _curCode = "";
            foreach (GetRptMarkerTranResult _r in _markerDataLst.Where(q => q.wCurrCode == "HKD")) {
                _r.wTranTypeDesc = (_r.wRptType == "B") ? langDict["txtBFAmount"] + ":" : (_r.wRptType == "D") ? "" : (_r.wRptType == "S") ? langDict["txtBalance"] + ":" : "";

                if (_prevAgentCode == _r.wAgentCode)
                    _r.wAgentCode = "";
                else
                    _prevAgentCode = _r.wAgentCode;

                if (_prevAgentName == _r.wAgentName)
                    _r.wAgentName = "";
                else
                    _prevAgentName = _r.wAgentName;

                if (!__isMacauTime && _r.wTranDate != null) {
                    _r.wTranDate = _r.wTranDate.AddHours(-8).AddHours(__timeZoneDiff);
                    _r.wTranDate.AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime(_r.wTranDate)) ? 1 : 0);
                }
                _curCode = string.IsNullOrWhiteSpace(_r.wCurrCode) ? "" : _r.wCurrCode;
                if (_dict.ContainsKey(_curCode)) {
                    _dict[_curCode].Add(_r);
                } else {
                    _dict.Add(_curCode, new List<GetRptMarkerTranResult>() { _r });
                }
            }

            string _templatePath = __currDirectory + "ExcelTemplate\\RptMarkerTran.xlsx";// Server.MapPath("~/ExcelTemplate/RptMarkerTran.xlsx");
            __excel = ExcelFile.Load(_templatePath);
            ExcelWorksheet _tempWS = __excel.Worksheets[0];

            //try {
            //    if (pCompanies.IndexOf(',') >= 0) {
            //        pCompaniesStr = _info.GetRptFnCompaniesStrByLang(pLocation, String.Empty, pCompanies, pLangCode);
            //    } else {
            //        if (string.IsNullOrEmpty(pCompanies)) {
            //            pCompaniesStr = string.Empty;
            //        } else {
            //            int.TryParse(pCompanies, out pCompNo);
            //            //if (__wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (pLocation == "" || q.wLocation == pLocation)).Any()) {
            //            //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (pLocation == "" || q.wLocation == pLocation)).Select(q => q.wCName).ToArray<string>());
            //            //}
            //            pCompaniesStr = _info.GetRptFnCompaniesStrByCompNoByLang(pLineGrp, String.Empty, pCompNo, pLangCode);
            //        }
            //    }
            try {
                if (pCages.IndexOf(',') >= 0) {
                    pCompaniesStr = _info.GetRptFnCagesStrByLang(pLocation, pLocationGrp, pCages, pLangCode);
                } else {
                    if (string.IsNullOrEmpty(pCages)) {
                        pCompaniesStr = string.Empty;
                    } else {
                        int.TryParse(pCompanies, out pCompNo);
                        //if (__wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (pLocation == "" || q.wLocation == pLocation)).Any()) {
                        //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (pLocation == "" || q.wLocation == pLocation)).Select(q => q.wCName).ToArray<string>());
                        //}
                        pCompaniesStr = _info.GetRptFnCagesStrByLang(pLocation, pLocationGrp, pCages, pLangCode);
                    }
                }
                _tempWS.Cells["A2"].Value = langDict["txtAgent"] + ":";
                _tempWS.Cells["F2"].Value = langDict["txtVisible"] + ":";
                _tempWS.Cells["A3"].Value = langDict["txtIOUTranType"] + ":";
                _tempWS.Cells["A4"].Value = langDict["txtLocation"] + ":";
                _tempWS.Cells["D4"].Value = langDict["txtCurrCode"] + ":";
                _tempWS.Cells["F4"].Value = langDict["txtPrintDate"] + ":";
                _tempWS.Cells["A5"].Value = langDict["txtDate"] + ":";
                _tempWS.Cells["F5"].Value = langDict["txtPrintLocation"] + ":";
                _tempWS.Cells["A6"].Value = langDict["txtCompany"] + ":";

                //  if (pLangCode == "en-GB") {
                if (pLocation == "")   // Select All
                    pLocationName = langDict["txtSelectAll"];
                //      else {
                //         pLocationName = _info.GetRptLookUpList(pShowLineGrp, "COUNTRY", pLocation, "Y").FirstOrDefault().wDescr ?? pLocationName;
                //     }
                // }

                //_tempWS.Cells["A1"].Value = (pLangCode == "en-GB" ? __compGroupEName: __compGroupName) + langDict["txtTitle"];
                _tempWS.Cells["A1"].Value = (_lookupLangList.Where(q => q.wType == "TT_COMPANY_GRP").FirstOrDefault().wTitle ?? __compGroupName) + " " + langDict["txtTitle"];

                //_ws.Cells["B2"].Value = (pAgentID == "") ? Lang.global_txtAll : (pAgentID + "(" +pAgentCName + ")");
                _tempWS.Cells["B2"].Value = (pAgentCode_Display == "") ? langDict["txtAll"] : (pAgentCode_Display + "(" + pAgentCName + ")");
                _tempWS.Cells["B3"].Value = (pIOUType == "S") ? langDict["txtIOUTranType_S"] : (pIOUType == "I") ? langDict["txtIOUTranType_I"] : (pIOUType == "CI") ? langDict["txtIOUTranType_CI"] : (pIOUType == "") ? langDict["txtAll"] : "";
                //_tempWS.Cells["E4"].Value = __wcf.GetCurrCode(pLocation);
                _tempWS.Cells["B4"].Value = string.IsNullOrEmpty(_lookupLangList.Where(q => q.wType == "TT_LOCATION" && q.wCode == pLocation).FirstOrDefault().wTitle) ? pLocationName :
                                                                         _lookupLangList.Where(q => q.wType == "TT_LOCATION" && q.wCode == pLocation).FirstOrDefault().wTitle;
                _tempWS.Cells["B5"].Value = langDict["txtFrom"] + " " + ((pFDate == null) ? langDict["txtPreliminary"] : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + langDict["txtTo"] + " " + ((pTDate == null) ? langDict["txtLatest"] : pTDate.Value.ToString(ConstantString.STR_DATE));
                _tempWS.Cells["B6"].Value = pCompaniesStr;
                _tempWS.Cells["B6"].Style.WrapText = true;
                _tempWS.Cells["G4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATETIME);
                _tempWS.Cells["G2"].Value = (pShowSubLevel == "Y") ? langDict["txtUnderAgent"] : langDict["txtOwn"];

                _tempWS.Cells["G5"].Value = (string.IsNullOrEmpty(_lookupLangList.Where(q => q.wType == "TT_COMPANY" && q.wCode == __compMainNo.ToString()).FirstOrDefault().wTitle) ? __compMainName :
                                                            _lookupLangList.Where(q => q.wType == "TT_COMPANY" && q.wCode == __compMainNo.ToString()).FirstOrDefault().wTitle
                                                 );
                //pLangCode == "en-GB" ? __compMainEName: __compMainName;

                //If there are record ,list each record in Excel
                //Else Export an Excel Template with first Cells of record indicate no record
                int _startRow = 9;
                string _headerRowStr = (_startRow - 1).ToString();
                _tempWS.Cells["A" + _headerRowStr].Value = langDict["txtDate"];
                _tempWS.Cells["C" + _headerRowStr].Value = langDict["txtRefNo"];
                _tempWS.Cells["D" + _headerRowStr].Value = langDict["txtRefNo_Rtn"];
                _tempWS.Cells["F" + _headerRowStr].Value = langDict["txtAmount"] + langDict["txtSuffix10K"];
                _tempWS.Cells["G" + _headerRowStr].Value = langDict["txtTotSetAmt"] + langDict["txtSuffix10K"];
                _tempWS.Cells["H" + _headerRowStr].Value = langDict["txtAccAmount"] + langDict["txtSuffix10K"];
                if (pIsFromAPI == "Y") {
                    _tempWS.Cells["I" + _headerRowStr].Value = "";
                    _tempWS.Cells["J" + _headerRowStr].Value = "";
                } else {
                    _tempWS.Cells["I" + _headerRowStr].Value = langDict["txtIOUSource"];
                    _tempWS.Cells["J" + _headerRowStr].Value = langDict["txtRealCustName"];
                }



                foreach (KeyValuePair<string, List<GetRptMarkerTranResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
                    int _rowNum = _startRow;

                    _ws.Cells["E4"].Value = _itemLst.Key;

                    string _rowNumStr = _rowNum.ToString();
                    char[] _ALCharsAll = "ABCDEFGHIJ".ToCharArray();
                    char[] _ALChars = "FGH".ToCharArray();
                    bool _isB = false;
                    decimal _totalOAmt = 0;
                    decimal _totalRAmt = 0;
                    decimal _totalBalAmt = 0;
                    decimal _agentBalAmt = 0;
                    decimal _totalAgentBalAmt = 0;
                    List<GetRptMarkerTranResult> _lst = _itemLst.Value;
                    //decimal _totalSubLineOAmt = 0;
                    //decimal _totalSubLineRAmt = 0;
                    //decimal _totalSubLineBalAmt = 0;

                    foreach (var item in _lst) {
                        if (item.wAgentCode != "") {
                            _ws.Cells.GetSubrange("A" + _rowNumStr, "C" + _rowNumStr).Merged = true;
                            foreach (char _c in _ALCharsAll)
                                _ws.Cells[_c + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGray);
                            //_ws.Cells["A" + _rowNumStr].Value = Lang.typeAGENT_Core + ":" + item.wAgentName + "(" + item.wAgentCode_Display + ")";
                            _ws.Cells["A" + _rowNumStr].Value = langDict["txtAccount"] + ":" + item.wAgentCode_Display + "(" + item.wAgentName + ")";
                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                        }

                        if (item.wRptType == "D")
                            _ws.Cells["A" + _rowNumStr].Value = Convert.ToDateTime(item.wTranDate).ToString(ConstantString.STR_DATEMINUTE);

                        if (item.wRptType == "D" || item.wRptType == "S" || item.wRptType == "B") {
                            //_ws.Cells["B" + _rowNumStr].Value = string.IsNullOrEmpty(item.wCompName_LANG) ? item.wCompName : item.wCompName_LANG;
                            _ws.Cells["B" + _rowNumStr].Value = string.IsNullOrEmpty(item.wCageCName_TT) ? item.wCageCName : item.wCageCName_TT;
                            _ws.Cells["C" + _rowNumStr].Value = item.wORefNo;
                            _ws.Cells["D" + _rowNumStr].Value = item.wRRefNo;
                            _ws.Cells["E" + _rowNumStr].Value = item.wTranTypeDesc;
                            _ws.Cells["F" + _rowNumStr].Value = item.wOAmt;
                            _ws.Cells["G" + _rowNumStr].Value = item.wRAmt;
                            _ws.Cells["H" + _rowNumStr].Value = item.wBalAmt;
                            if (pIsFromAPI != "Y") {
                                _ws.Cells["I" + _rowNumStr].Value = (!string.IsNullOrEmpty(item.wRollSource)) ? ((langDict.ContainsKey(item.wRollSource)) ? langDict[item.wRollSource] : item.wRollSource) : string.Empty;
                                _ws.Cells["J" + _rowNumStr].Value = item.wRealCustName;
                            }
                            //_ws.Cells["H" + _rowNumStr].Value = item.wSubLineBalAmt;
                        }

                        if (item.wRptType == "T") {
                            _totalAgentBalAmt += item.wBalAmt;
                            _ws.Cells["G" + _rowNumStr].Value = langDict["txtSubLevelBal"] + ":";
                            _ws.Cells["G" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells["H" + _rowNumStr].Value = item.wBalAmt;
                            _ws.Cells["H" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                            _ws.Cells["G" + _rowNumStr].Value = langDict["txtSum"] + ":";
                            _ws.Cells["G" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells["H" + _rowNumStr].Value = _agentBalAmt + item.wBalAmt;
                            _ws.Cells["H" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                            _rowNum++;
                        }

                        if (item.wRptType == "S") {
                            _agentBalAmt = 0;
                            _totalOAmt += item.wOAmt;
                            _totalOAmt += item.wOAmt;
                            _totalRAmt += item.wRAmt;
                            _totalBalAmt += item.wBalAmt;
                            _agentBalAmt = item.wBalAmt;
                            //_totalSubLineOAmt += (item.wSubLineOAmt == null) ? 0 : item.wSubLineOAmt;
                            //_totalSubLineRAmt += (item.wSubLineRAmt == null) ? 0 : item.wSubLineRAmt;
                            //_totalSubLineBalAmt += (item.wSubLineBalAmt == null) ? 0 : item.wSubLineBalAmt;
                        }

                        if (item.wRptType == "S" && _isB) {
                            char[] _ALCharsLine = "EFGHIJ".ToCharArray();
                            foreach (char _c in _ALCharsLine) {
                                _ws.Cells[_c + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                _ws.Cells[_c + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGray);
                            }
                            _isB = false;
                        }

                        if (item.wRptType == "B")
                            _isB = true;

                        foreach (char _c in _ALChars) {
                            _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                        }

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    int _endRow = _rowNum;
                    if (_endRow > 0) {
                        CellRange crr = _ws.Rows[_endRow - 1].Cells;
                        crr["E"].Value = langDict["txtAll"] + langDict["txtSum"] + ":";
                        crr["F"].Value = _totalOAmt;
                        crr["G"].Value = _totalRAmt;
                        crr["H"].Value = _totalBalAmt + _totalAgentBalAmt;
                        //crr["H"].Value = _totalSubLineBalAmt;
                        foreach (char _c in _ALChars) {
                            crr[_c.ToString()].Style.NumberFormat = "#,##0;-#,##0";
                        }

                        foreach (char _c in _ALCharsAll) {
                            crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            crr[_c.ToString()].Style.FillPattern.SetSolid(Color.LightGreen);
                        }
                    }
                }
                if (_markerDataLst.Count == 0) {
                    _tempWS.Cells["A" + _startRow.ToString()].Value = langDict["txtNoRecord"];
                } else {
                    __excel.Worksheets[0].Delete();
                }

                if (pKioskType == "Y")
                    if (_markerDataLst.Count > 0) {
                        return ExportPDF(__excel);
                    } else {
                        XElement __responseXml = new XElement("Empty");
                        __responseXml = new XElement("result",
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", __localDateTimeNow.ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", 0));

                        var _ex = new Exception(__responseXml.ToString());
                        AcsUtils.WriteEvtLog(_ex.Message, _ex);
                        throw _ex;
                    } else {
                    return ExportExcelStream(__excel);
                }
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
                // Response.Write(ex.Message);
            }

            return __streamArr;
        }
    }
}
