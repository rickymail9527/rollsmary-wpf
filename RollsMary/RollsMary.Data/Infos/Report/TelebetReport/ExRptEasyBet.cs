using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
//using System.Windows;
//using System.Runtime.InteropServices;
//using Microsoft.Office.Interop.Excel;

namespace RollsMary.Data.Infos.Report {
    public class ExRptEasyBet : BaseExcelReport, IExcelReport {

        public ExRptEasyBet(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAlreadyExit = "";
            pAgentCodeIn = __valCollect["pAgentCodeIn"];
            pAgentCode = __valCollect["pAgentCode"];
            string pIsSysTran = "";

            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAlreadyExit"] is string) pAlreadyExit = __valCollect["pAlreadyExit"].ToString();
            if (__valCollect["pIsSysTran"] is string) pIsSysTran = __valCollect["pIsSysTran"].ToString();

            //if ((pFDate == null || pTDate == null) && pAlreadyExit == "C") {
            //    //ShowMsg global_msgErrDateRange

            //}
            //try {
            //    if (string.IsNullOrEmpty(pYearMth)) {
            //        string _templatePath = __currDirectory + "ExcelTemplate\\RptRETELEBTRPT.xlsx";

            //        ReportInfo rptInfo = new ReportInfo();

            //        List<GetRptEasyBetResult> _lst = rptInfo.GetRptEasyBet(pAgentCodeIn, pFDate, pTDate, pAlreadyExit, pIsSysTran);

            //        __excel = ExcelFile.Load(_templatePath);
            //        ExcelWorksheet _ws = __excel.Worksheets[0];

            //        _ws.Cells["A1"].Value = pAlreadyExit == "O" ? Lang.txtEasyBet_O : Lang.txtEasyBet_C;
            //        _ws.Cells["C2"].Value = pAgentCodeIn == "" ? Lang.txtAll : pAgentCode;
            //        string _date = "";
            //        if (pFDate != null) _date = Lang.txtFr + " " + pFDate.Value.ToString("yyyy/MM/dd");
            //        if (pTDate != null) _date = _date + " " + Lang.txtTo + " " + pTDate.Value.ToString("yyyy/MM/dd");
            //        _ws.Cells["C3"].Value = _date;
            //        _ws.Cells["T3"].Value = Lang.global_txtIsSystemProcess;

            //        if (_lst.Count > 0) {
            //            long? _curSesstionID = -1;

            //            int _StartRow = 5;

            //            var SaveCageList = _lst.Select(x => new { x.wSessionID, x.wSavingCageCodeIn, x.wSavingCageCName, x.wCapital }).Distinct();
            //            var BetCageList = _lst.Select(x => new { x.wSessionID, x.wBetCageCodeIn, x.wBetCageCName, x.wRolling, x.wWinLoss }).Distinct();
            //            var WithdrawList = _lst.Select(x => new { x.wSessionID, x.wWithdrawCageCodeIn, x.wWithdrawCageCName, x.wPartialWithdraw, x.wOutWithdraw }).Distinct();
            //            List<SessionStartRow> RowList = new List<SessionStartRow>();

            //            foreach (GetRptEasyBetResult item in _lst.OrderBy(x => x.wSessionID)) {

            //                if (item.wSessionID != _curSesstionID) {
            //                    RowList.Add(new SessionStartRow {
            //                        wSessionID = item.wSessionID,
            //                        wStartRow = _StartRow
            //                    });

            //                    //int EmptyRow = 0;

            //                    _ws.Cells["A" + _StartRow].Value = item.wSessionID;
            //                    _ws.Cells["B" + _StartRow].Value = item.wInDateTime.ToString();
            //                    _ws.Cells["C" + _StartRow].Value = item.wOutDateTime == Convert.ToDateTime("1900-01-01") ? "" : item.wOutDateTime.ToString();
            //                    _ws.Cells["D" + _StartRow].Value = item.wCurrCode;
            //                    _ws.Cells["E" + _StartRow].Value = item.wBPlayTranRefNo;
            //                    _ws.Cells["F" + _StartRow].Value = (item.wBplayRaito ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
            //                    _ws.Cells["G" + _StartRow].Value = item.wTelbCustomerID;
            //                    _ws.Cells["H" + _StartRow].Value = item.wCustCName;
            //                    _ws.Cells["I" + _StartRow].Value = item.wOpenCageCName;

            //                    _ws.Cells["P" + _StartRow].Value = 0;
            //                    _ws.Cells["Q" + _StartRow].Value = 0;
            //                    _ws.Cells["R" + _StartRow].Value = item.wStatus;
            //                    _ws.Cells["S" + _StartRow].Value = item.wExchangeStatus;
            //                    if (item.wIsSysTran == "Y")
            //                        _ws.Cells["T" + _StartRow].Value = Lang.txtStatusYes;
            //                    else
            //                        _ws.Cells["T" + _StartRow].Value = Lang.global_txtNo;

            //                    _curSesstionID = item.wSessionID;

            //                    SetRowStyle(_ws, _StartRow, false, 18);

            //                    _StartRow = SaveCageList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count() > BetCageList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count()
            //                            ? SaveCageList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count() > WithdrawList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count() ? _StartRow + SaveCageList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count() : _StartRow + WithdrawList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count()
            //                            : BetCageList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count() > WithdrawList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count() ? _StartRow + BetCageList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count() : _StartRow + WithdrawList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count();

            //                    //_StartRow = _StartRow - 1;
            //                }
            //            }

            //            SetRowStyle(_ws, _StartRow - 1, true, 18);


            //            _StartRow = 4;

            //            long? _lastSaveCageSessionID = 0;

            //            foreach (var item in SaveCageList.OrderBy(x => x.wSessionID)) {
            //                if (_StartRow == 4) _lastSaveCageSessionID = item.wSessionID;
            //                _StartRow = _lastSaveCageSessionID == item.wSessionID ? _StartRow + 1 : RowList.Where(x => x.wSessionID.Equals(item.wSessionID)).Select(x => x.wStartRow).FirstOrDefault();
            //                _ws.Cells["J" + _StartRow].Value = item.wSavingCageCName;
            //                _ws.Cells["K" + _StartRow].Value = FormatAmount(item.wCapital);
            //                SetRowStyle(_ws, _StartRow, false, 18);

            //                _lastSaveCageSessionID = item.wSessionID;



            //            }

            //            _StartRow = 4;
            //            long? _curSaveBetSessionID = 0;

            //            foreach (var item in BetCageList.OrderBy(x => x.wSessionID)) {
            //                if (_StartRow == 4) _curSaveBetSessionID = item.wSessionID;

            //                _StartRow = _curSaveBetSessionID == item.wSessionID ? _StartRow + 1 : RowList.Where(x => x.wSessionID.Equals(item.wSessionID)).Select(x => x.wStartRow).FirstOrDefault();
            //                _ws.Cells["L" + _StartRow].Value = item.wBetCageCName;
            //                _ws.Cells["M" + _StartRow].Value = FormatAmount(item.wRolling);
            //                _ws.Cells["N" + _StartRow].Value = FormatAmount(item.wWinLoss);

            //                SetRowStyle(_ws, _StartRow, false, 18);
            //                _curSaveBetSessionID = item.wSessionID;
            //            }

            //            _StartRow = 4;
            //            long? _curWithdrawSessionID = 0;

            //            foreach (var item in WithdrawList.OrderBy(x => x.wSessionID)) {
            //                if (_StartRow == 4) _curWithdrawSessionID = item.wSessionID;

            //                _StartRow = _curWithdrawSessionID == item.wSessionID ? _StartRow + 1 : RowList.Where(x => x.wSessionID.Equals(item.wSessionID)).Select(x => x.wStartRow).FirstOrDefault();
            //                _ws.Cells["O" + _StartRow].Value = item.wWithdrawCageCName;
            //                _ws.Cells["P" + _StartRow].Value = FormatAmount(item.wPartialWithdraw);
            //                _ws.Cells["Q" + _StartRow].Value = FormatAmount(item.wOutWithdraw);

            //                SetRowStyle(_ws, _StartRow, false, 18);
            //                _curWithdrawSessionID = item.wSessionID;
            //            }
            //        }
            //    } else {
            //        string _templatePath = __currDirectory + "ExcelTemplate\\RptRETELEBTROLLINGRPT.xlsx";

            //        ReportInfo rptInfo = new ReportInfo();

            //        List<GetRptEasyBetRollingResult> _lst = rptInfo.GetRptEasyBetRolling(pAgentCodeIn, pYearMth);

            //        __excel = ExcelFile.Load(_templatePath);
            //        ExcelWorksheet _ws = __excel.Worksheets[0];

            //        _ws.Cells["C2"].Value = pAgentCodeIn == "" ? Lang.txtAll : pAgentCode;
            //        _ws.Cells["C3"].Value = pYearMth;

            //        if (_lst.Count > 0) {

            //            long? _curSesstionID = -1;

            //            int _StartRow = 5;

            //            foreach (GetRptEasyBetRollingResult item in _lst.OrderBy(x => x.wSessionID).ThenBy(x => x.wStatus)) {

            //                if (item.wSessionID != _curSesstionID) {
            //                    _ws.Cells["A" + _StartRow].Value = item.wSessionID;
            //                    _ws.Cells["B" + _StartRow].Value = item.wCurrCode;
            //                    _ws.Cells["C" + _StartRow].Value = item.wBPlayTranRefNo;
            //                    _ws.Cells["D" + _StartRow].Value = (item.wBplayRaito ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
            //                    _ws.Cells["E" + _StartRow].Value = item.wTelbCustomerID;
            //                    _ws.Cells["F" + _StartRow].Value = item.wCustCName;
            //                    _ws.Cells["O" + _StartRow].Value = item.wStatus;
            //                }

            //                _ws.Cells["G" + _StartRow].Value = item.wCageCName;
            //                _ws.Cells["H" + _StartRow].Value = FormatAmount(item.wWinLossSum);
            //                _ws.Cells["I" + _StartRow].Value = FormatAmount(item.wCashRoll);
            //                _ws.Cells["J" + _StartRow].Value = FormatAmount(item.wCapitalRoll);
            //                _ws.Cells["K" + _StartRow].Value = FormatAmount(item.wMIRoll);
            //                _ws.Cells["L" + _StartRow].Value = FormatAmount(item.wMCashRoll);
            //                _ws.Cells["M" + _StartRow].Value = FormatAmount(item.wIOURoll);
            //                _ws.Cells["N" + _StartRow].Value = FormatAmount(item.wCIOURoll);
            //                _ws.Cells["P" + _StartRow].Value = FormatAmount(item.wRollSum);
            //                _ws.Cells["Q" + _StartRow].Value = FormatAmount(item.wSettleCommission);
            //                _ws.Cells["R" + _StartRow].Value = item.wSettleInstantAgentCode;

            //                SetRowStyle(_ws, _StartRow, false, 17);

            //                _curSesstionID = item.wSessionID;

            //                _StartRow++;

            //            }

            //            SetRowStyle(_ws, _StartRow - 1, true, 17);
            //        }

            //        _ws = __excel.Worksheets[1];

            //        _ws.Cells["C2"].Value = pAgentCodeIn == "" ? Lang.txtAll : pAgentCode;
            //        _ws.Cells["C3"].Value = pYearMth;

            //        List<GetRptEasyBetRollingSumByCageResult> _slst = rptInfo.GetRptEasyBetRollingSumByCage(pAgentCodeIn, pYearMth);

            //        if (_lst.Count > 0) {

            //            int _StartRow = 5;

            //            foreach (GetRptEasyBetRollingSumByCageResult item in _slst.OrderBy(x => x.wCageCName)) {

            //                _ws.Cells["A" + _StartRow].Value = item.wCageCName;
            //                _ws.Cells["B" + _StartRow].Value = item.wCurrCode;
            //                _ws.Cells["C" + _StartRow].Value = FormatAmount(item.wWinLossSum);
            //                _ws.Cells["D" + _StartRow].Value = FormatAmount(item.wCashRoll);
            //                _ws.Cells["E" + _StartRow].Value = FormatAmount(item.wCapitalRoll);
            //                _ws.Cells["F" + _StartRow].Value = FormatAmount(item.wMIRoll);
            //                _ws.Cells["G" + _StartRow].Value = FormatAmount(item.wMCashRoll);
            //                _ws.Cells["H" + _StartRow].Value = FormatAmount(item.wIOURoll);
            //                _ws.Cells["I" + _StartRow].Value = FormatAmount(item.wCIOURoll);
            //                _ws.Cells["J" + _StartRow].Value = FormatAmount(item.wRollSum);

            //                SetRowStyle(_ws, _StartRow, false, 9);

            //                _StartRow++;

            //                if (FormatAmount(item.wCapitalRollBE) != 0 || FormatAmount(item.wCashRollBE) != 0 || FormatAmount(item.wCIOURollBE) != 0 || FormatAmount(item.wMCashRollBE) != 0 ||
            //                    FormatAmount(item.wIOURollBE) != 0 || FormatAmount(item.wMIRollBE) != 0) {

            //                    _ws.Cells["A" + _StartRow].Value = item.wCageCName + "BE";
            //                    _ws.Cells["B" + _StartRow].Value = item.wCurrCode;
            //                    _ws.Cells["C" + _StartRow].Value = FormatAmount(item.wWinLossSumBE);
            //                    _ws.Cells["D" + _StartRow].Value = FormatAmount(item.wCashRollBE);
            //                    _ws.Cells["E" + _StartRow].Value = FormatAmount(item.wCapitalRollBE);
            //                    _ws.Cells["F" + _StartRow].Value = FormatAmount(item.wMIRollBE);
            //                    _ws.Cells["G" + _StartRow].Value = FormatAmount(item.wMCashRollBE);
            //                    _ws.Cells["H" + _StartRow].Value = FormatAmount(item.wIOURollBE);
            //                    _ws.Cells["I" + _StartRow].Value = FormatAmount(item.wCIOURollBE);
            //                    _ws.Cells["J" + _StartRow].Value = FormatAmount(item.wRollSumBE);

            //                    _StartRow++;
            //                }

            //            }

            //            SetRowStyle(_ws, _StartRow - 1, true, 9);
            //        }
            //    }

            //    return ExportExcelStream(__excel);

            //} catch (Exception ex) {
            //    AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            //}

            return __streamArr;
        }

        private decimal FormatAmount(decimal? pValue) {

            decimal _rtn = 0;
            if (pValue != null)
                _rtn = pValue.Value / 10000;
            return _rtn;
        }

        private void SetRowStyle(ExcelWorksheet pWS, int pCurRow, bool pIsBottom, int pTotCol) {
            pWS.Cells[pCurRow - 1, 5].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            pWS.Cells[pCurRow - 1, 10].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            pWS.Cells[pCurRow - 1, 12].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            pWS.Cells[pCurRow - 1, 13].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;

            for (int i = 0; i <= pTotCol; i++) {
                pWS.Cells[pCurRow - 1, i].Style.Borders.SetBorders(MultipleBorders.Outside, System.Drawing.Color.Black, LineStyle.Thin);

                if (i == 0) pWS.Cells[pCurRow - 1, i].Style.Borders.SetBorders(MultipleBorders.Left, System.Drawing.Color.Black, LineStyle.Medium);
                if (i == pTotCol) pWS.Cells[pCurRow - 1, i].Style.Borders.SetBorders(MultipleBorders.Right, System.Drawing.Color.Black, LineStyle.Medium);
                if (pIsBottom) pWS.Cells[pCurRow - 1, i].Style.Borders.SetBorders(MultipleBorders.Bottom, System.Drawing.Color.Black, LineStyle.Medium);
            }
        }


    }
    public class SessionStartRow {
        public long? wSessionID { get; set; }

        public int wStartRow { get; set; }
    }


}
