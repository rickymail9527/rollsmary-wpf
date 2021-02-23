using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptEasyBetMth : BaseExcelReport, IExcelReport {

        public ExRptEasyBetMth(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            pYearMth = __valCollect["pYearMth"];

            //if ((pFDate == null || pTDate == null) && pAlreadyExit == "C") {
            //    //ShowMsg global_msgErrDateRange

            //}

            string _templatePath = __currDirectory + "ExcelTemplate\\RptRETELEBTMTHRPT.xlsx";
            //try {
            //    ReportInfo rptInfo = new ReportInfo();

            //    List<GetRptMthEndEasyBetResult> _lst = rptInfo.GetRptMthEndEasyBet(pYearMth);

            //    __excel = ExcelFile.Load(_templatePath);
            //    ExcelWorksheet _ws = __excel.Worksheets[0];

            //    _ws.Cells["A1"].Value = Lang.txtEasyBetMth;
            //    _ws.Cells["C2"].Value = pYearMth;

            //    if (_lst.Count > 0) {
            //        long? _curSesstionID = -1;

            //        int _StartRow = 4;

            //        var SaveCageList = _lst.Select(x => new { x.wSessionID, x.wSavingCageCodeIn, x.wSavingCageCName, x.wCapital }).Distinct();
            //        var BetCageList = _lst.Select(x => new { x.wSessionID, x.wBetCageCodeIn, x.wBetCageCName, x.wRolling, x.wWinLoss }).Distinct();
            //        var WithdrawList = _lst.Select(x => new { x.wSessionID, x.wWithdrawCageCodeIn, x.wWithdrawCageCName, x.wPartialWithdraw, x.wOutWithdraw }).Distinct();
            //        List<SessionStartRow> RowList = new List<SessionStartRow>();

            //        foreach (GetRptMthEndEasyBetResult item in _lst) {


            //            RowList.Add(new SessionStartRow {
            //                wSessionID = item.wSessionID,
            //                wStartRow = _StartRow
            //            });

            //            if (item.wSessionID != _curSesstionID) {
            //                _ws.Cells["A" + _StartRow].Value = item.wSessionID;
            //                _ws.Cells["B" + _StartRow].Value = item.wInDateTime.ToString();
            //                _ws.Cells["C" + _StartRow].Value = item.wOutDateTime == Convert.ToDateTime("1900-01-01") ? "" : item.wOutDateTime.ToString();
            //                _ws.Cells["D" + _StartRow].Value = item.wCurrCode;
            //                _ws.Cells["E" + _StartRow].Value = item.wBPlayTranRefNo;
            //                _ws.Cells["F" + _StartRow].Value = (item.wBplayRaito ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
            //                _ws.Cells["G" + _StartRow].Value = (item.wCommRate ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
            //                _ws.Cells["H" + _StartRow].Value = item.wTelbCustomerID;
            //                _ws.Cells["I" + _StartRow].Value = item.wCustCName;
            //                _ws.Cells["J" + _StartRow].Value = item.wOpenCageCName;

            //                _ws.Cells["Q" + _StartRow].Value = 0;
            //                _ws.Cells["R" + _StartRow].Value = 0;
            //                _ws.Cells["S" + _StartRow].Value = item.wStatus;
            //                _ws.Cells["T" + _StartRow].Value = item.wExchangeStatus;

            //                _curSesstionID = item.wSessionID;


            //                SetRowStyle(_ws, _StartRow, false);

            //                _StartRow = SaveCageList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count() > BetCageList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count()
            //                        ? SaveCageList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count() > WithdrawList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count() ? _StartRow + SaveCageList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count() : _StartRow + WithdrawList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count()
            //                        : BetCageList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count() > WithdrawList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count() ? _StartRow + BetCageList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count() : _StartRow + WithdrawList.Where(x => x.wSessionID.Equals(item.wSessionID)).Count();




            //            }
            //        }

            //        SetRowStyle(_ws, _StartRow - 1, true);

            //        _StartRow = 3;
            //        long? _lastSaveCageSessionID = 0;

            //        foreach (var item in SaveCageList.OrderBy(x => x.wSessionID)) {
            //            if (_StartRow == 3) _lastSaveCageSessionID = item.wSessionID;

            //            _StartRow = _lastSaveCageSessionID == item.wSessionID ? _StartRow + 1 : RowList.Where(x => x.wSessionID.Equals(item.wSessionID)).Select(x => x.wStartRow).FirstOrDefault();
            //            _ws.Cells["K" + _StartRow].Value = item.wSavingCageCName;
            //            _ws.Cells["L" + _StartRow].Value = FormatAmount(item.wCapital);

            //            SetRowStyle(_ws, _StartRow, false);

            //            _lastSaveCageSessionID = item.wSessionID;



            //        }

            //        _StartRow = 3;

            //        long? _curSaveBetSessionID = 0;

            //        foreach (var item in BetCageList.OrderBy(x => x.wSessionID)) {
            //            if (_StartRow == 3) _curSaveBetSessionID = item.wSessionID;

            //            _StartRow = _curSaveBetSessionID == item.wSessionID ? _StartRow + 1 : RowList.Where(x => x.wSessionID.Equals(item.wSessionID)).Select(x => x.wStartRow).FirstOrDefault();
            //            _ws.Cells["M" + _StartRow].Value = item.wBetCageCName;
            //            _ws.Cells["N" + _StartRow].Value = FormatAmount(item.wRolling);
            //            _ws.Cells["O" + _StartRow].Value = FormatAmount(item.wWinLoss);


            //            SetRowStyle(_ws, _StartRow, false);
            //            _curSaveBetSessionID = item.wSessionID;
            //        }

            //        long? _curWithdrawSessionID = 0;

            //        _StartRow = 3;

            //        foreach (var item in WithdrawList.OrderBy(x => x.wSessionID)) {
            //            if (_StartRow == 3) _curWithdrawSessionID = item.wSessionID;

            //            if ((item.wPartialWithdraw != 0 || item.wOutWithdraw != 0)) {
            //                _StartRow = _curWithdrawSessionID == item.wSessionID ? _StartRow + 1 : RowList.Where(x => x.wSessionID.Equals(item.wSessionID)).Select(x => x.wStartRow).FirstOrDefault();
            //                _ws.Cells["P" + _StartRow].Value = item.wWithdrawCageCName;
            //                _ws.Cells["Q" + _StartRow].Value = FormatAmount(item.wPartialWithdraw);
            //                _ws.Cells["R" + _StartRow].Value = FormatAmount(item.wOutWithdraw);
            //            }


            //            SetRowStyle(_ws, _StartRow, false);
            //            _curWithdrawSessionID = item.wSessionID;
            //        }
            //        return ExportExcelStream(__excel);
            //    }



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

        //private void SetHeadStyle(ExcelWorksheet pWS) {
        //    pWS.Cells[2, 0].GetCharacters(16, 3).Font.Color = Color.Red;
        //}
        private void SetRowStyle(ExcelWorksheet pWS, int pCurRow, bool pIsBottom) {
            pWS.Cells[pCurRow - 1, 6].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            pWS.Cells[pCurRow - 1, 5].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            pWS.Cells[pCurRow - 1, 11].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            pWS.Cells[pCurRow - 1, 13].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            pWS.Cells[pCurRow - 1, 14].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;

            for (int i = 0; i <= 19; i++) {
                pWS.Cells[pCurRow - 1, i].Style.Borders.SetBorders(MultipleBorders.Outside, System.Drawing.Color.Black, LineStyle.Thin);

                if (i == 0) pWS.Cells[pCurRow - 1, i].Style.Borders.SetBorders(MultipleBorders.Left, System.Drawing.Color.Black, LineStyle.Medium);
                if (i == 19) pWS.Cells[pCurRow - 1, i].Style.Borders.SetBorders(MultipleBorders.Right, System.Drawing.Color.Black, LineStyle.Medium);
                if (pIsBottom) pWS.Cells[pCurRow - 1, i].Style.Borders.SetBorders(MultipleBorders.Bottom, System.Drawing.Color.Black, LineStyle.Medium);
            }
        }


    }


}
