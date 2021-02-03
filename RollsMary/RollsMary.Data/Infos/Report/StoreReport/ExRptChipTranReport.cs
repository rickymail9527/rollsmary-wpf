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

namespace RollsMary.Data.Infos.Report.Store {

    /// <summary>
    ///  25.存單管理Entry->報表
    ///  Export25ChipTranReport
    /// </summary>
    public class ExRptChipTranReport : BaseExcelReport, IExcelReport {

        public ExRptChipTranReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pStatus = "";
            string pLocation = "";
            string pLocationName = "";
            string pIsInternal = "N";
            string pDepositor = "";
            string pIsInternalUse = "N";
            bool pShowUsrId = true;
            string pIsSysTran = "";

            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pTranType"] is string) pTranType = __valCollect["pTranType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pStatus"] is string) pStatus = __valCollect["pStatus"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pIsInternal"] is string) pIsInternal = __valCollect["pIsInternal"].ToString();
            if (__valCollect["pDepositor"] is string) pDepositor = __valCollect["pDepositor"].ToString();
            if (__valCollect["pIsInternalUse"] is string) pIsInternalUse = __valCollect["pIsInternalUse"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            pIsSysTran = "Y";

            string _templatePath = __currDirectory + "ExcelTemplate\\RptChipTranTemp.xlsx";
            var _info = new ReportInfo();
            try {
                if (pCompNo == 0)
                    pCompaniesStr = Lang.global_txtAll;
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }

                List<GetRptChipCapitalTranByTypeResult> _lstMain = _info.GetChipCapitalTranByType(pAgentCodeIn, pTranType, pType, pLineGrp, pFDate, pTDate, pCompNo, pCageCodeIn, pAgentCName,
                    "", pStatus, "CA", 0, pLocation, pLocationGrp, pIsInternal, pDepositor, pIsInternalUse, pIsSysTran);
                if (!__isMacauTime && _lstMain.Count() > 0) {
                    foreach (GetRptChipCapitalTranByTypeResult _rec in _lstMain) {
                        if (_rec.wCurDateTime != null) {
                            _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        }
                    }
                    if (pFDate != null) {
                        pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                    }
                    if (pTDate != null) {
                        pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
                    }
                }

                string _searchAgentCode = "";
                if (!String.IsNullOrEmpty(pAgentCodeIn)) {
                    var agent = _info.GetRptAgentList(pAgentCodeIn, string.Empty).FirstOrDefault();
                    if (agent != null) {
                        _searchAgentCode = agent.wAgentCode;
                    }
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //存單報表

                _ws.Cells["A1"].Value = __compGroupName + Lang.typeCHIPTRANTMP_Report;
                _ws.Cells["A1"].Value += ("(" + pCompaniesStr + ")");
                // _ws.Cells["B2"].Value = pAgentCName;// +((pAgentCodeIn != "") ? ("(" + pAgentCodeIn + ")") : "");
                _ws.Cells["B3"].Value = _searchAgentCode;
                if (_ws.Cells["B3"].Value.ToString() == "")
                    _ws.Cells["B3"].Value = Lang.global_txtAll;
                _ws.Cells["M3"].Value = __compMainName;
                _ws.Cells["M4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["B4"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                _ws.Cells["B2"].Value = pLocationName;
                _ws.Cells["I2"].Value = pDepositor;

                if (_lstMain.Count == 0) {
                    _ws.Cells["A6"].Value = Lang.txtMsgNoRecord;
                }

                var _Currlst = from q in _lstMain
                               group q.wCurrCode
                               by new { q.wCurrCode };

                int _CurWorksheets = 0;

                //loop for add sheets
                foreach (var _Curr in _Currlst) {
                    _ws = __excel.Worksheets[0];
                    if (_CurWorksheets > 0) {
                        _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_Curr.Key.wCurrCode) ? "NIL" : _Curr.Key.wCurrCode, _ws);
                    } else {
                        _ws.Name = string.IsNullOrWhiteSpace(_Curr.Key.wCurrCode) ? "NIL" : _Curr.Key.wCurrCode;
                    }

                    _ws.Cells["E2"].Value = _Curr.Key.wCurrCode;// __wcf.GetCurrCode(pLocation);

                    _CurWorksheets++;
                }

                //reset sheet
                _CurWorksheets = 0;
                foreach (var _Curr in _Currlst) {
                    _ws = __excel.Worksheets[_CurWorksheets];

                    List<GetRptChipCapitalTranByTypeResult> _lst = _lstMain.Where(q => q.wCurrCode == _Curr.Key.wCurrCode).ToList();

                    int _startRow = 6;
                    //計算agentCodeIn 承前總數
                    decimal _agentCodeInPreviousCSAmt = 0;
                    decimal _agentCodeInPreviousCRAmt = 0;
                    decimal _agentCodeInPreviousAmt = 0;
                    if (pType == "I" && pFDate != null && !String.IsNullOrEmpty(pAgentCodeIn)) {
                        var _pQuery = _info.GetChipTranAmtByAgentCodeIn(pTranType, pType, pLineGrp, pFDate, pTDate, pCompNo, pAgentCodeIn);

                        if (_pQuery.Any()) {
                            if (_pQuery.Where(q => q.wTranType == "CS").ToList().Count > 0)
                                _agentCodeInPreviousCSAmt = (_pQuery.Where(q => q.wTranType == "CS").Sum(q => q.wTotalAmount) / 10000) ?? 0;

                            if (_pQuery.Where(q => q.wTranType == "CR").ToList().Count > 0)
                                _agentCodeInPreviousCRAmt = ((_pQuery.Where(q => q.wTranType == "CR").Sum(q => q.wTotalAmount) / 10000) ?? 0) * -1;
                        }
                        _agentCodeInPreviousAmt = _agentCodeInPreviousCSAmt + _agentCodeInPreviousCRAmt;
                        _startRow = 6;
                    }

                    if (_lst.Count() > 0) {
                        decimal wTotalAmountSum = 0;
                        int _rowNum = _startRow;
                        string _rowNumStr = _rowNum.ToString();
                        char[] _ALChars = "HIJK".ToCharArray();

                        if (pType == "I" && pFDate != null && !String.IsNullOrEmpty(pAgentCodeIn)) {
                            int _previousRowNum = _rowNum - 1;
                            string _previousRowNumStr = _previousRowNum.ToString();
                            _ws.Cells["I" + _previousRowNumStr].Value = Lang.txtPrevious;
                            _ws.Cells["J" + _previousRowNumStr].Style.NumberFormat = "#,##0.0###;#,##0.0###";
                            _ws.Cells["J" + _previousRowNumStr].Value = _agentCodeInPreviousAmt;
                        }

                        foreach (var item in _lst) {
                            _ws.Cells["A" + _rowNumStr].Value = item.wCurDateTime.ToString(ConstantString.STR_DATEMINUTE);
                            _ws.Cells["B" + _rowNumStr].Value = item.wRefNo;
                            //_ws.Cells["C" + _rowNumStr].Value = item.wCompCName;
                            _ws.Cells["C" + _rowNumStr].Value = item.wCageCName;
                            _ws.Cells["D" + _rowNumStr].Value = item.wAgentCode_Display;
                            _ws.Cells["E" + _rowNumStr].Value = item.wAgentCName;
                            _ws.Cells["F" + _rowNumStr].Value = item.wDepositor;
                            _ws.Cells["G" + _rowNumStr].Value = item.wTranTypeDesc;
                            _ws.Cells["H" + _rowNumStr].Value = (item.wCashChip / 10000) * ((item.wTranType == "CS") ? 1 : -1);
                            _ws.Cells["I" + _rowNumStr].Value = item.wNNChip * ((item.wTranType == "CS") ? 1 : -1);
                            _ws.Cells["J" + _rowNumStr].Value = item.wTotalAmount * ((item.wTranType == "CS") ? 1 : -1) / 10000;
                            _ws.Cells["K" + _rowNumStr].Value = item.wTotalPendingAmount * ((item.wTranType == "CS") ? 1 : -1) / 10000;
                            _ws.Cells["L" + _rowNumStr].Value = item.wRemark;
                            _ws.Cells["M" + _rowNumStr].Value = item.wSysRemark;
                            _ws.Cells["N" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE);
                            _ws.Cells["O" + _rowNumStr].Value = pShowUsrId ? item.wUsrId : item.wUserName;
                            _ws.Cells["P" + _rowNumStr].Value = item.wAuthByCName;

                            foreach (char _c in _ALChars) {
                                _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;#,##0.0###";
                                _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            }

                            wTotalAmountSum = wTotalAmountSum + (decimal)((item.wTotalAmount * ((item.wTranType == "CS") ? 1 : -1) / (decimal)10000));

                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                        }

                        int _endRow = _rowNum;
                        if (_endRow > 0) {
                            CellRange crr = _ws.Rows[_endRow - 1].Cells;
                            crr["G"].Value = Lang.txtSum + ":";
                            foreach (char _c in _ALChars) {
                                crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _endRow - 1);
                                crr[_c.ToString()].Style.NumberFormat = "#,##0.0###;#,##0.0###";
                                crr[_c.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            }
                            char[] _ALCharsAll = "GHIJK".ToCharArray();
                            foreach (char _c in _ALCharsAll) {
                                crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            }
                        }
                        //----------------------------------------------------------------------------------------
                        if (pType == "I" && pFDate != null && !String.IsNullOrEmpty(pAgentCodeIn)) {
                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                            _ws.Cells["G" + _rowNumStr].Value = Lang.global_txtBalance;
                            _ws.Cells["J" + _rowNumStr].Style.NumberFormat = "#,##0.0###;#,##0.0###";
                            _ws.Cells["J" + _rowNumStr].Value = _agentCodeInPreviousAmt + wTotalAmountSum;
                        }
                        //----------------------------------------------------------------------------------------
                    } else {
                        decimal wTotalAmountSum = 0;
                        int _rowNum = _startRow;
                        string _rowNumStr = _rowNum.ToString();
                        char[] _ALChars = "HIJK".ToCharArray();

                        if (pType == "I" && pFDate != null && !String.IsNullOrEmpty(pAgentCodeIn)) {
                            int _previousRowNum = _rowNum - 1;
                            string _previousRowNumStr = _previousRowNum.ToString();
                            _ws.Cells["I" + _previousRowNumStr].Value = Lang.txtPrevious;
                            _ws.Cells["J" + _previousRowNumStr].Style.NumberFormat = "#,##0.0###;#,##0.0###";
                            _ws.Cells["J" + _previousRowNumStr].Value = _agentCodeInPreviousAmt;
                        }

                        if (pType == "I" && pFDate != null && !String.IsNullOrEmpty(pAgentCodeIn)) {
                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                            _ws.Cells["G" + _rowNumStr].Value = Lang.global_txtBalance;
                            _ws.Cells["J" + _rowNumStr].Style.NumberFormat = "#,##0.0###;#,##0.0###";
                            _ws.Cells["J" + _rowNumStr].Value = _agentCodeInPreviousAmt + wTotalAmountSum;
                        }

                        _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                    }

                    _CurWorksheets++;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
