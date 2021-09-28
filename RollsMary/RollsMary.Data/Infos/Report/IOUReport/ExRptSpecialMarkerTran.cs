using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 16. (營運, 海外)借貸提存表
    /// Export16RptSpecialMarkerTran
    /// </summary>
    public class ExRptSpecialMarkerTran : BaseExcelReport, IExcelReport {

        public string _pType = "";
        public ExRptSpecialMarkerTran(NameValueCollection valCollect, string pType) {
            __valCollect = valCollect;
            _pType = pType;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pIOUType = "";
            string pAgentID = "";
            string pAgentCName = "";
            string pLocation = "";
            string pLocationName = "";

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
            if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pIncludeNonSettle"] is string) pIncludeNonSettle = __valCollect["pIncludeNonSettle"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptSpecialMarkerTran.xlsx";
            __showReturn = pShowReturn;

            //CH 現金
            //CC 現金碼
            //IOU 借貸
            //*wcf start
            ReportInfo _info = new ReportInfo();
            List<GetRptSpecialMarkerTranResult> _markerDataLst = _info.GetSpecialMarkerTran(pAgentCodeIn, pShowSubLevel, pCompanies, pCages, pFDate, pTDate, pIOUType, pRefNo, pLineGrp, _pType, pLangCode, pIncludeNonSettle, pIncludeInactiveAccount);
            if (!__isMacauTime && _markerDataLst.Count() > 0) {
                foreach (GetRptSpecialMarkerTranResult _rec in _markerDataLst) {
                    if (_rec.wLoanDateTime != null) {
                        _rec.wLoanDateTime = ((DateTime)_rec.wLoanDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)_rec.wLoanDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wLoanDateTime)) ? 1 : 0);
                    }
                    if (_rec.wCheckOutDateTime != null) {
                        _rec.wCheckOutDateTime = ((DateTime)_rec.wCheckOutDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)_rec.wCheckOutDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCheckOutDateTime)) ? 1 : 0);
                    }
                }
            }

            string _prevAgentCode = "";
            string _prevAgentName = "";
            foreach (GetRptSpecialMarkerTranResult _r in _markerDataLst) {
                _r.wTranTypeDesc = (_r.wRptType == "B") ? Lang.txtBFAmount + ":" : (_r.wRptType == "D") ? "" : (_r.wRptType == "S") ? Lang.global_txtBalance + ":" : "";
                if (_prevAgentCode == _r.wAgentCode)
                    _r.wAgentCode = "";
                else
                    _prevAgentCode = _r.wAgentCode;

                if (_prevAgentName == _r.wAgentName)
                    _r.wAgentName = "";
                else
                    _prevAgentName = _r.wAgentName;
            }
            string[] _compNoAry = { };
            try {
                //if (pCompanies.IndexOf(',') >= 0) {
                //    _compNoAry = StringArrayToIntArray(pCompanies.Split(','));
                //    int _length = _compNoAry.Length;
                //    if (_length == 0) {
                //        pCompanies = "0";
                //    }
                //    pCompaniesStr = _info.GetRptFnCompaniesStr(pLocation, String.Empty, pCompanies, StatusType.ALL);
                //    //if (_info.GetMCompany().Where(q => (_compNoAry.Contains(q.wCompNo) || _length == 0) && (pLocation == "" || q.wLocation == pLocation)).Any())
                //    //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => (_compNoAry.Contains(q.wCompNo) || _length == 0) && (pLocation == "" || q.wLocation == pLocation)).Select(q => q.wCName).ToArray<string>());
                //} else {
                //    if (string.IsNullOrEmpty(pCompanies)) {
                //        pCompaniesStr = string.Empty;
                //    } else {
                //        int.TryParse(pCompanies, out pCompNo);
                //        pCompaniesStr = _info.GetRptFnCompaniesStr(pLocation, String.Empty, pCompNo);
                //        /* if (__wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (pLocation == "" || q.wLocation == pLocation)).Any()) {
                //             pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (pLocation == "" || q.wLocation == pLocation)).Select(q => q.wCName).ToArray<string>());
                //         }
                //         * */
                //    }
                //}
                if (pCages.IndexOf(',') >= 0) {
                    _compNoAry = pCages.Split(',');
                    int _length = _compNoAry.Length;
                    if (_length == 0) {
                        pCages = "";
                    }
                    pCompaniesStr = _info.GetRptFnCagesStr(pLocation, String.Empty, pCages, StatusType.ALL);

                } else {
                    if (string.IsNullOrEmpty(pCages)) {
                        pCompaniesStr = string.Empty;
                    } else {

                        pCompaniesStr = _info.GetRptFnCagesStr(pLocation, String.Empty, pCages);

                    }
                }
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                if (_pType == "C")
                    _ws.Cells["A1"].Value = __compGroupName + Lang.txtRSpecialMarkerTran_C;

                if (_pType == "Y")
                    _ws.Cells["A1"].Value = __compGroupName + Lang.txtRSpecialMarkerTran_Y;

                if (_pType == "F")
                    _ws.Cells["A1"].Value = __compGroupName + Lang.txtRSpecialMarkerTran_F;
                _ws.Cells["B2"].Value = (pAgentID == "") ? Lang.global_txtAll : (pAgentID + "(" + pAgentCName + ")");
                _ws.Cells["B3"].Value = (pIOUType == "S") ? Lang.global_txtIOUTran_SO : (pIOUType == "I") ? Lang.txtTranGroupI : (pIOUType == "CI") ? Lang.txtComIOU : (pIOUType == "") ? Lang.global_txtAll : "";
                _ws.Cells["E4"].Value = _info.GetCurrencyCode(pLocation);
                _ws.Cells["B4"].Value = pLocationName;
                _ws.Cells["B5"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["B6"].Value = pCompaniesStr;
                _ws.Cells["B6"].Style.WrapText = true;
                _ws.Cells["H3"].Value += DateTime.Now.ToString(ConstantString.STR_DATETIME);
                _ws.Cells["H4"].Value += __compMainName;

                //If there are record ,list each record in Excel
                //Else Export an Excel Template with first Cells of record indicate no record
                int _startRow = 9;
                int _rowNum = _startRow;
                if (_markerDataLst.Count > 0) {
                    string _rowNumStr = _rowNum.ToString();
                    char[] _ALCharsAll = "ABCDEFGHIJ".ToCharArray();
                    char[] _ALChars = "GHIJ".ToCharArray();
                    bool _isB = false;
                    decimal _totalOAmt = 0;
                    decimal _totalRAmt = 0;
                    decimal _totalBalAmt = 0;
                    foreach (var item in _markerDataLst) {
                        if (item.wAgentCode != "") {
                            _ws.Cells["A" + _rowNumStr].Value = Lang.typeAGENT_Core + ":" + item.wAgentName + "(" + item.wAgentCode_Display + ")";
                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                        }

                        if (item.wRptType == "D")
                            _ws.Cells["A" + _rowNumStr].Value = item.wLoanDateTime.Value.ToString("yy-MM-dd");
                        _ws.Cells["B" + _rowNumStr].Value = item.wCheckOutDateTime.HasValue ? item.wCheckOutDateTime.Value.ToString("yy-MM-dd") : "";
                        // _ws.Cells["C" + _rowNumStr].Value = item.wCompName;
                        _ws.Cells["C" + _rowNumStr].Value = item.wCageCName;
                        _ws.Cells["D" + _rowNumStr].Value = item.wORefNo;
                        _ws.Cells["E" + _rowNumStr].Value = item.wRRefNo;
                        _ws.Cells["F" + _rowNumStr].Value = item.wSiteCName;
                        _ws.Cells["G" + _rowNumStr].Value = item.wTranTypeDesc;
                        _ws.Cells["H" + _rowNumStr].Value = item.wOAmt;
                        _ws.Cells["I" + _rowNumStr].Value = item.wRAmt;
                        _ws.Cells["J" + _rowNumStr].Value = item.wBalAmt;

                        if (item.wRptType == "S") {
                            _totalOAmt += (item.wOAmt == null) ? 0 : (decimal)item.wOAmt;
                            _totalRAmt += (item.wRAmt == null) ? 0 : (decimal)item.wRAmt;
                            _totalBalAmt += (item.wBalAmt == null) ? 0 : (decimal)item.wBalAmt;
                        }

                        if (item.wRptType == "S" && _isB) {
                            char[] _ALCharsLine = "GHIJ".ToCharArray();
                            foreach (char _c in _ALCharsLine) {
                                _ws.Cells[_c + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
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
                        crr["G"].Value = Lang.txtSum + ":";
                        crr["H"].Value = _totalOAmt;
                        crr["I"].Value = (decimal)_totalRAmt;
                        crr["J"].Value = _totalBalAmt;
                        foreach (char _c in _ALChars) {
                            crr[_c.ToString()].Style.NumberFormat = "#,##0;-#,##0";
                        }

                        foreach (char _c in _ALCharsAll) {
                            crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        }
                    }

                    // hide columns for non-F report
                    //if (_pType != "F")
                    //    _ws.Cells["F7"].Value = String.Empty;
                    //    _ws.Columns["E"].Hidden = true;
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
