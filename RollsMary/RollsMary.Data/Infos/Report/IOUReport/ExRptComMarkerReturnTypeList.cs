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

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 綜合借貸歸還類別報表
    /// </summary>
    public class ExRptComMarkerReturnTypeList : BaseExcelReport, IExcelReport {

        public ExRptComMarkerReturnTypeList(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }
        public byte[] ExportExcelReport() {
            string pShowSubLevel = "";
            string pUseCurDateTimeFilter = "";
            string pReturnType = "";
            string pLocation = "";
            string pLocationName = "";
            string pReport = "";
            bool pShowUsrId = true;
            string pIncludeInactiveAccount = "Y";


            if (__valCollect["pReport"] is string) pReport = __valCollect["pReport"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pCompanies"] is string) pSelectedCompany = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pReturnType"] is string) pReturnType = __valCollect["pReturnType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pUseCurDateTimeFilter"] is string) pUseCurDateTimeFilter = __valCollect["pUseCurDateTimeFilter"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pSettleDate"] is string) DateTime.TryParse(__valCollect["pSettleDate"].ToString(), out pSettleDate);
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pRollSource"] is string) pRollSource = __valCollect["pRollSource"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pIncludeNonSettle"] is string) pIncludeNonSettle = __valCollect["pIncludeNonSettle"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            //*wcf start
            ReportInfo _info = new ReportInfo();

            langDict = new Dictionary<string, string>();
            List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rMarkerReturnTypeList");
            AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeRMARKRETTYLSTRPT_Report, "rMarkerReturnTypeList"));   //借貸歸還類別報表
            AddLangDict("txtType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", Lang.wTranType, "rMarkerReturnTypeList"));                       //類型
            AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea, "rMarkerReturnTypeList"));                 //地區
            AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate, "rMarkerReturnTypeList"));                           //日期
            AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.global_txtCurrCode, "rMarkerReturnTypeList"));      //貨幣
            AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation, "rMarkerReturnTypeList"));//列印地點
            AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate, "rMarkerReturnTypeList"));          //列印日期
            AddLangDict("txtFrom", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFrom", Lang.txtFr, "rMarkerReturnTypeList"));                           //由
            AddLangDict("txtPreliminary", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPreliminary", Lang.txtPreliminary, "rMarkerReturnTypeList"));    //最初
            AddLangDict("txtTo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTo", Lang.global_txtTo, "rMarkerReturnTypeList"));                        //至
            AddLangDict("txtLatest", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLatest", Lang.txtLatest, "rMarkerReturnTypeList"));                   //最新
            AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord, "rMarkerReturnTypeList"));          //沒有記錄
            AddLangDict("txt10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txt10K", Lang.global_txtTenk, "rMarkerReturnTypeList"));          //萬
            AddLangDict("txtIOUSource", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUSource", Lang.wRollSource, "rMarkerReturnTypeList"));             //借貸來源
            AddLangDict("txtHallName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtHallName", Lang.global_txtCageCName, "rMarkerReturnTypeList"));        //廳名
            AddLangDict("txtAccount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccount", Lang.mAgent, "rMarkerReturnTypeList"));                      //戶口
            AddLangDict("txtAccName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccName", Lang.txtAgentCName, "rMarkerReturnTypeList"));                //戶口名稱
            AddLangDict("txtBorrower", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBorrower", Lang.wRptBorrower, "rMarkerReturnTypeList"));                //貸款人
            AddLangDict("txtRealCustName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRealCustName", Lang.txtHasRealCustName, "rMarkerReturnTypeList")); //有實名登記客人名稱
            AddLangDict("txtRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", Lang.wVoucherNo, "rMarkerReturnTypeList"));                //單編號
            AddLangDict("txtReturnCurrency", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtReturnCurrency", Lang.txtReturnCurrency, "rMarkerReturnTypeList"));  //還款貨幣
            AddLangDict("txtCurDateTime", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurDateTime", Lang.txtBorrowerDate, "rMarkerReturnTypeList"));                //貸款日期
            AddLangDict("txtCheckOutDateTime", _info.GetRptTranslatedCode(_langLst, pLangCode, "CheckOutDateTime", Lang.txtFromDate, "rMarkerReturnTypeList"));                //結算日期
            AddLangDict("txtAmount10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmount10K", Lang.txtBorrowerAmt10K, "rMarkerReturnTypeList"));                //貸款金額(萬)
            AddLangDict("txtTotSetAmt10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotSetAmt10K", Lang.txtTotSetAmt10K, "rMarkerReturnTypeList"));                //還款金額(萬)
            AddLangDict("txtTotSetAmtHKD10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotSetAmtHKD10K", Lang.txtTotSetAmtHKD10K, "rMarkerReturnTypeList"));       //還款金額(萬)(港幣結算)

            AddLangDict("txtReturnType_M10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtReturnType_M10K", Lang.txtMRM10K, "rMarkerReturnTypeList"));              //M還M(萬)
            AddLangDict("txtReturnType_R10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtReturnType_R10K", Lang.txtMarkerReturnTypeR10K, "rMarkerReturnTypeList")); //存M還M(萬)
            AddLangDict("txtReturnType_C10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtReturnType_C10K", Lang.txtMarkerReturnTypeC10K, "rMarkerReturnTypeList")); //現碼還M(萬)
            AddLangDict("txtReturnType_W10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtReturnType_W10K", Lang.txtGRM10K, "rMarkerReturnTypeList"));                //贏錢回舊M(萬)
            AddLangDict("txtReturnType_S10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtReturnType_S10K", Lang.txtCommRetM10K, "rMarkerReturnTypeList"));                //佣金回M(萬)
            AddLangDict("txtReturnType_T10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtReturnType_T10K", Lang.txtMarkerReturnTypeT10K, "rMarkerReturnTypeList"));       //匯款回M(萬)
            AddLangDict("txtReturnDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtReturnDate", Lang.txtReturnDate, "rMarkerReturnTypeList"));                //還款日期
            AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", Lang.wUpdBy, "rMarkerReturnTypeList"));                //經手人
            AddLangDict("txt_Day", _info.GetRptTranslatedCode(_langLst, pLangCode, "txt_Day", Lang.txt_DAY, "rMarkerReturnTypeList"));                //日數
            AddLangDict("txtExpirePeriod", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpirePeriod", Lang.wExpirePeriod, "rMarkerReturnTypeList"));                //限期
            AddLangDict("txtOverdue", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOverdue", Lang.global_txtTtlExpireOutstanding, "rMarkerReturnTypeList"));                //過期
            AddLangDict("txtIOUSource", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUSource", Lang.wRollSource, "rMarkerReturnTypeList"));
            AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.txtAll, "rMarkerReturnTypeList"));
            AddLangDict("txtVoucherNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtVoucherNo", Lang.wVoucherNo, "rMarkerReturnTypeList"));
            AddLangDict("txtSelectAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txSelecttAll", Lang.global_txtSelectAll, "rMarkerReturnTypeList"));
            AddLangDict("txtGrandTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtGrandTotal", Lang.txtTotal, "rMarkerReturnTypeList"));
            AddLangDict("txtIOURtnDays", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOURtnDays", Lang.txtIOURtnDays, "rMarkerReturnTypeList"));                //借貸單還款日數
            AddLangDict("txtIOUNoOfOverDue", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUNoOfOverDue", Lang.txtIOUNoOfOverDue, "rMarkerReturnTypeList"));    //借貸單過期次數
            AddLangDict("txtRepayMan", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRepayMan", Lang.txtRepayMan, "rMarkerReturnTypeList"));                //歸還人

            if (pLangCode == "en-GB") {
                if (pLocation == "")   // Select All
                    pLocationName = langDict["txtSelectAll"];
                else {
                    pLocationName = _info.GetRptLookUpList(pLineGrp, "COUNTRY", pLocation, "Y").FirstOrDefault().wDescr ?? pLocationName;
                }
            }

            foreach (RollSourceModel iou in RollSource.Options_RollSource_All) {
                AddLangDict(iou.Key, _info.GetRptTranslatedCode(_langLst, pLangCode, iou.Key, iou.Title, "rMarkerReturnTypeList"));
            }


            try {

                string _templatePath = __currDirectory + "ExcelTemplate\\RptComMarkerReturnTypeList.xlsx";
                __excel = ExcelFile.Load(_templatePath);

                string[] MarkerTypeLst = new string[] { "O", "Y", "F" };   //2019-03-26 OP#26372,將N改為O狀態,O狀態不包括營運和海外

                //2019-08-19 IsTelB時隱藏營運和海外
                if (base.__IsTelB) {
                    MarkerTypeLst = new string[] { "O" };
                }

                foreach (var pMarkerType in MarkerTypeLst) {
                    ExcelWorksheet _tempWS = __excel.Worksheets[0];

                    List<GetRptMarkerReturnTypeLstResult> _allLst = _info.GetMarkerReturnTypeList(pAgentCodeIn, pShowSubLevel, pSelectedCompany, pCages, pFDate, pTDate, pRefNo,
                        pReturnType, pUseCurDateTimeFilter, pLineGrp, pType, pMarkerType, pSettleDate, pRollSource, pLangCode, pIncludeNonSettle, pIncludeInactiveAccount);

                    Dictionary<string, List<GetRptMarkerReturnTypeLstResult>> _dict = new Dictionary<string, List<GetRptMarkerReturnTypeLstResult>>();
                    if (_allLst.Count() > 0) {
                        foreach (GetRptMarkerReturnTypeLstResult _rec in _allLst) {
                            if (!__isMacauTime && _rec.wIOUDate != null) {
                                _rec.wIOUDate = ((DateTime)_rec.wIOUDate).AddHours(-8).AddHours(__timeZoneDiff);
                                ((DateTime)_rec.wIOUDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wIOUDate)) ? 1 : 0);
                            }
                            if (!__isMacauTime && _rec.wRtnDate != null) {
                                _rec.wRtnDate = ((DateTime)_rec.wRtnDate).AddHours(-8).AddHours(__timeZoneDiff);
                                ((DateTime)_rec.wRtnDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wRtnDate)) ? 1 : 0);
                            }

                            if (_dict.ContainsKey(_rec.wCurrCode)) {
                                _dict[_rec.wCurrCode].Add(_rec);
                            } else {
                                _dict.Add(_rec.wCurrCode, new List<GetRptMarkerReturnTypeLstResult>() { _rec });
                            }
                        }
                    }
                    //借貸歸還類別報表
                    _tempWS.Cells["A2"].Value = langDict["txtType"] + ":";
                    _tempWS.Cells["A3"].Value = langDict["txtLocation"] + ":";
                    _tempWS.Cells["E3"].Value = langDict["txtCurrCode"] + ":";
                    _tempWS.Cells["N3"].Value = langDict["txtPrintLocation"] + ":";
                    _tempWS.Cells["A4"].Value = langDict["txtDate"] + ":";
                    _tempWS.Cells["N4"].Value = langDict["txtPrintDate"] + ":";

                    _tempWS.Cells["A1"].Value = (pLangCode == "en-GB" ? __compGroupEName : __compGroupName) + " " + langDict["txtTitle"];

                    _tempWS.Cells["B2"].Value = ((pReturnType == "") ? langDict["txtAll"] :            // Lang.txtAll : 
                                                 (pReturnType == "R") ? langDict["txtReturnType_R10K"] :   // Lang.txtSMRM : 
                                                 (pReturnType == "M") ? langDict["txtReturnType_M10K"] :   // Lang.txtMRM : 
                                                 (pReturnType == "C") ? langDict["txtReturnType_C10K"] :   // Lang.txtCRM : 
                                                 (pReturnType == "W") ? langDict["txtReturnType_W10K"] :   // Lang.txtWMRM :
                                                        ""
                                                 ) + ((pRefNo != "") ? ("(" + langDict["txtVoucherNo"] + pRefNo + ")") : "");


                    //_ws.Cells["E3"].Value = __wcf.GetCurrCode(pLocation);
                    _tempWS.Cells["B3"].Value = pLocationName;
                    _tempWS.Cells["O3"].Value = pLangCode == "en-GB" ? __compMainEName : __compMainName;
                    _tempWS.Cells["O4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    _tempWS.Cells["B4"].Value = langDict["txtFrom"] + " " + ((pFDate == null) ? langDict["txtPreliminary"] : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + langDict["txtTo"] + " " + ((pTDate == null) ? langDict["txtLatest"] : pTDate.Value.ToString(ConstantString.STR_DATE));
                    _tempWS.Cells["M2"].Value += ((pIncludeNonSettle == "Y" && pMarkerType == "F") ? Lang.txtIncludeNonSettle : "");
                    int _tempStartRow = 6;
                    string _headerRowStr = (_tempStartRow - 1).ToString();
                    _tempWS.Cells["A" + _headerRowStr].Value = langDict["txtRefNo"];
                    _tempWS.Cells["B" + _headerRowStr].Value = langDict["txtHallName"];
                    _tempWS.Cells["C" + _headerRowStr].Value = langDict["txtAccount"];
                    _tempWS.Cells["D" + _headerRowStr].Value = langDict["txtAccName"];
                    _tempWS.Cells["E" + _headerRowStr].Value = langDict["txtAccount"];
                    _tempWS.Cells["F" + _headerRowStr].Value = langDict["txtBorrower"];
                    _tempWS.Cells["G" + _headerRowStr].Value = langDict["txtRealCustName"];
                    _tempWS.Cells["H" + _headerRowStr].Value = langDict["txtCurDateTime"];
                    _tempWS.Cells["I" + _headerRowStr].Value = langDict["txtCheckOutDateTime"];
                    _tempWS.Cells["J" + _headerRowStr].Value = langDict["txtType"];
                    _tempWS.Cells["K" + _headerRowStr].Value = langDict["txtIOUSource"];
                    _tempWS.Cells["L" + _headerRowStr].Value = langDict["txtReturnCurrency"];
                    _tempWS.Cells["M" + _headerRowStr].Value = langDict["txtTotSetAmtHKD10K"];
                    _tempWS.Cells["N" + _headerRowStr].Value = langDict["txtAmount10K"];
                    _tempWS.Cells["O" + _headerRowStr].Value = langDict["txtExpirePeriod"];
                    _tempWS.Cells["P" + _headerRowStr].Value = langDict["txtTotSetAmt10K"];
                    _tempWS.Cells["Q" + _headerRowStr].Value = langDict["txtReturnType_M10K"];
                    _tempWS.Cells["R" + _headerRowStr].Value = langDict["txtReturnType_R10K"];
                    _tempWS.Cells["S" + _headerRowStr].Value = langDict["txtReturnType_C10K"];
                    _tempWS.Cells["T" + _headerRowStr].Value = langDict["txtReturnType_W10K"];
                    _tempWS.Cells["U" + _headerRowStr].Value = langDict["txtReturnType_S10K"];
                    _tempWS.Cells["V" + _headerRowStr].Value = langDict["txtReturnType_T10K"];
                    _tempWS.Cells["W" + _headerRowStr].Value = langDict["txtReturnDate"];
                    _tempWS.Cells["X" + _headerRowStr].Value = langDict["txtUpdBy"];
                    _tempWS.Cells["Y" + _headerRowStr].Value = langDict["txtIOURtnDays"];
                    _tempWS.Cells["Z" + _headerRowStr].Value = langDict["txtIOUNoOfOverDue"];
                    _tempWS.Cells["AA" + _headerRowStr].Value = langDict["txtRepayMan"];
                    foreach (KeyValuePair<string, List<GetRptMarkerReturnTypeLstResult>> _itemLst in _dict) {
                        ExcelWorksheet _ws = __excel.Worksheets.AddCopy(_tempWS.Name + "-" + _itemLst.Key, _tempWS);
                        _ws.Cells["F3"].Value = _itemLst.Key;
                        List<GetRptMarkerReturnTypeLstResult> _lst = _itemLst.Value;

                        int startRow = _tempStartRow;
                        string _rowId = startRow.ToString();
                        foreach (var item in _lst) {
                            _rowId = startRow.ToString();
                            _ws.Cells["A" + _rowId].Value = item.wRefNo;
                            //_ws.Cells["B" + _rowId].Value = item.wCompanyName;
                            _ws.Cells["B" + _rowId].Value = item.wCageCName;
                            _ws.Cells["C" + _rowId].Value = item.wAgentCode_Display;
                            _ws.Cells["D" + _rowId].Value = item.wAgentName;
                            _ws.Cells["E" + _rowId].Value = item.wAgentCode_Old;
                            _ws.Cells["F" + _rowId].Value = item.wBorrower;
                            _ws.Cells["G" + _rowId].Value = item.wRealCustName;
                            _ws.Cells["H" + _rowId].Value = (item.wIOUDate == null) ? "" : item.wIOUDate.Value.ToString("yy-MM-dd HH:mm");
                            _ws.Cells["I" + _rowId].Value = (item.wCheckOutDateTime == null) ? "" : item.wCheckOutDateTime.Value.ToString("yy-MM-dd HH:mm");
                            _ws.Cells["J" + _rowId].Value = item.wTranTypeName;
                            _ws.Cells["K" + _rowId].Value = (!string.IsNullOrEmpty(item.wRollSource)) ? ((langDict.ContainsKey(item.wRollSource)) ? langDict[item.wRollSource] : item.wRollSource) : string.Empty;
                            _ws.Cells["L" + _rowId].Value = item.wCurrCode;
                            _ws.Cells["M" + _rowId].Value = ((item.wRtnAmtHKD ?? 0) / 10000).ToString("#,##0;-#,##0");
                            _ws.Cells["N" + _rowId].Value = ((item.wIOUAmount ?? 0) / 10000).ToString("#,##0;-#,##0");
                            _ws.Cells["O" + _rowId].Value = item.wCreditDay;
                            _ws.Cells["P" + _rowId].Value = ((item.wRtnAmt ?? 0) / 10000).ToString("#,##0;-#,##0");
                            _ws.Cells["Q" + _rowId].Value = ((item.wReturnM_toM ?? 0) / 10000).ToString("#,##0;-#,##0");
                            _ws.Cells["R" + _rowId].Value = ((item.wDeposit_toM ?? 0) / 10000).ToString("#,##0;-#,##0");
                            _ws.Cells["S" + _rowId].Value = ((item.wCashChip_toM ?? 0) / 10000).ToString("#,##0;-#,##0");
                            _ws.Cells["T" + _rowId].Value = ((item.wWinCash_toM ?? 0) / 10000).ToString("#,##0;-#,##0");
                            _ws.Cells["U" + _rowId].Value = ((item.wComm_toM ?? 0) / 10000).ToString("#,##0;-#,##0");
                            _ws.Cells["V" + _rowId].Value = ((item.wRemittance_toM ?? 0) / 10000).ToString("#,##0;-#,##0");
                            _ws.Cells["W" + _rowId].Value = item.wRtnDate.Value.ToString("yy-MM-dd HH:mm");
                            _ws.Cells["X" + _rowId].Value = pShowUsrId ? item.wUsrId : item.wUpdByName;
                            _ws.Cells["Y" + _rowId].Value = item.wRtnDays;
                            _ws.Cells["Z" + _rowId].Value = item.wNoOfOverDue;
                            _ws.Cells["AA" + _rowId].Value = item.wRepayMan;

                            _ws.Cells.GetSubrangeRelative(startRow - 1, 0, 27, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            for (int i = 0; i < 27; i++) {
                                ExcelCell _cell = _ws.Cells[startRow - 1, i];
                                _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            }
                            startRow++;
                        }
                        _rowId = startRow.ToString();
                        var Total = (from p in _lst
                                     select new {
                                         wIOUAmount = _lst.Sum(s => s.wIOUAmount),
                                         wRtnAmt = _lst.Sum(s => s.wRtnAmt),
                                         wRtnAmtHKD = _lst.Sum(s => s.wRtnAmtHKD),
                                         wReturnM_toM = _lst.Sum(s => s.wReturnM_toM),
                                         wCashChip_toM = _lst.Sum(s => s.wCashChip_toM),
                                         wDeposit_toM = _lst.Sum(s => s.wDeposit_toM),
                                         wWinCash_toM = _lst.Sum(s => s.wWinCash_toM),
                                         wComm_toM = _lst.Sum(s => s.wComm_toM),
                                         wRemittance_toM = _lst.Sum(s => s.wRemittance_toM)
                                     }).FirstOrDefault();

                        _ws.Cells.GetSubrangeRelative(startRow - 1, 0, 27, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        for (int i = 0; i < 27; i++) {
                            ExcelCell _cell = _ws.Cells[startRow - 1, i];
                            _cell.Style.FillPattern.SetSolid(Color.LightGray);
                            _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        }
                        _ws.Cells["L" + _rowId].Value = langDict["txtGrandTotal"];
                        _ws.Cells["M" + _rowId].Value = (((Total.wRtnAmtHKD ?? 0) / 10000).ToString("#,##0;-#,##0"));
                        _ws.Cells["O" + _rowId].Value = (((Total.wIOUAmount ?? 0) / 10000).ToString("#,##0;-#,##0"));
                        _ws.Cells["P" + _rowId].Value = (((Total.wRtnAmt ?? 0) / 10000).ToString("#,##0;-#,##0"));
                        _ws.Cells["Q" + _rowId].Value = (((Total.wReturnM_toM ?? 0) / 10000).ToString("#,##0;-#,##0"));
                        _ws.Cells["R" + _rowId].Value = (((Total.wDeposit_toM ?? 0) / 10000).ToString("#,##0;-#,##0"));
                        _ws.Cells["S" + _rowId].Value = (((Total.wCashChip_toM ?? 0) / 10000).ToString("#,##0;-#,##0"));
                        _ws.Cells["T" + _rowId].Value = (((Total.wWinCash_toM ?? 0) / 10000).ToString("#,##0;-#,##0"));
                        _ws.Cells["U" + _rowId].Value = (((Total.wComm_toM ?? 0) / 10000).ToString("#,##0;-#,##0"));
                        _ws.Cells["V" + _rowId].Value = (((Total.wRemittance_toM ?? 0) / 10000).ToString("#,##0;-#,##0"));

                        if (pReport == "RMARKRETTYLSTRPT") {
                            _ws.Columns["I"].Hidden = true;
                        }
                    }

                    if (_allLst.Count == 0) {
                        _tempWS.Cells["A" + _tempStartRow.ToString()].Value = langDict["txtNoRecord"];
                        var wsNew = __excel.Worksheets.AddCopy(_tempWS.Name + "1", _tempWS);
                        __excel.Worksheets[0].Delete();
                        wsNew.Name = wsNew.Name.Substring(0, wsNew.Name.Length - 1);
                    } else {
                        __excel.Worksheets[0].Delete();
                    }
                }

                //2019-08-19 IsTelB時隱藏營運和海外
                if (base.__IsTelB) {
                    __excel.Worksheets[0].Delete();
                    __excel.Worksheets[0].Delete();
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            //wcf end*/
            return __streamArr;
        }
    }
}
