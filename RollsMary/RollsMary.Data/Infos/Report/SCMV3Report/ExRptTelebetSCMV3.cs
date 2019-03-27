using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptTelebetSCMv3 : BaseExcelReport, IExcelReport {

        public ExRptTelebetSCMv3(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAlreadyExit = "";
            string pIsSysTran = "";
            int pTelbTranVer = 0;

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentCode"] is string) pAgentCode = __valCollect["pAgentCode"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAlreadyExit"] is string) pAlreadyExit = __valCollect["pAlreadyExit"].ToString();
            if (__valCollect["pIsSysTran"] is string) pIsSysTran = __valCollect["pIsSysTran"].ToString();
            if (__valCollect["pTelbTranVer"] is string) int.TryParse(__valCollect["pTelbTranVer"], out pTelbTranVer);
            string sTelbTranVerName = Lang.txtAll;
            if (pTelbTranVer == 1) {
                sTelbTranVerName = Lang.txtTelbTranVer_v1;
            } else if (pTelbTranVer == 2) {
                sTelbTranVerName = Lang.txtTelbTranVer_v2;
            }

            try {
                string _templatePath = __currDirectory + "ExcelTemplate\\RptRETELEBTSCMV3RPT.xlsx";

                ReportInfo rptInfo = new ReportInfo();

                List<GetRptTelebetResult> _lst = rptInfo.GetRptTelebet(pAgentCodeIn, pFDate, pTDate, pTelbTranVer, pAlreadyExit, pIsSysTran);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = pAlreadyExit == "O" ? Lang.txtTelebBet_O : Lang.txtTelebBet_C;
                _ws.Cells["C2"].Value = pAgentCodeIn == "" ? Lang.txtAll : pAgentCode;
                string _date = "";
                if (pFDate != null) _date = Lang.txtFr + " " + pFDate.Value.ToString("yyyy/MM/dd");
                if (pTDate != null) _date = _date + " " + Lang.txtTo + " " + pTDate.Value.ToString("yyyy/MM/dd");
                _ws.Cells["C3"].Value = _date;
                _ws.Cells["G3"].Value = sTelbTranVerName;
                _ws.Cells["R2"].Value = __compMainName;
                _ws.Cells["R3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                //_ws.Cells["U3"].Value = Lang.global_txtIsSystemProcess;

                if (_lst.Count > 0) {
                    long? _curSesstionID = -1;

                    int _StartRow = 5;

                    var SaveCageList = _lst.Select(x => new { x.AdmissionID, x.SavingCageCodeIn, x.SavingCageCName, x.Capital }).Distinct();
                    var BetCageList = _lst.Select(x => new { x.AdmissionID, x.BetCageCodeIn, x.BetCageCName, x.Rolling, x.WinLoss }).Distinct();
                    var WithdrawList = _lst.Select(x => new { x.AdmissionID, x.WithdrawCageCodeIn, x.WithdrawCageCName, x.PartialWithdraw, x.OutWithdraw }).Distinct();
                    List<SessionStartRow> RowList = new List<SessionStartRow>();

                    foreach (GetRptTelebetResult item in _lst.OrderBy(x => x.AdmissionID)) {

                        if (item.AdmissionID != _curSesstionID) {
                            RowList.Add(new SessionStartRow {
                                wSessionID = item.AdmissionID,
                                wStartRow = _StartRow
                            });

                            //int EmptyRow = 0;

                            _ws.Cells["A" + _StartRow].Value = item.AdmissionID;
                            _ws.Cells["B" + _StartRow].Value = item.TelbTranVerName;
                            _ws.Cells["C" + _StartRow].Value = item.InDateTime.ToString();
                            _ws.Cells["D" + _StartRow].Value = item.OutDateTime == Convert.ToDateTime("1900-01-01") ? "" : item.OutDateTime.ToString();
                            _ws.Cells["E" + _StartRow].Value = item.CurrCode;
                            _ws.Cells["F" + _StartRow].Value = item.BPlayTranRefNo;
                            _ws.Cells["G" + _StartRow].Value = (item.BPlayRaito ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
                            _ws.Cells["H" + _StartRow].Value = item.TelbCustomerID;
                            _ws.Cells["I" + _StartRow].Value = item.CustCName;
                            _ws.Cells["J" + _StartRow].Value = item.OpenCageCName;

                            _ws.Cells["Q" + _StartRow].Value = 0;
                            _ws.Cells["R" + _StartRow].Value = 0;
                            _ws.Cells["S" + _StartRow].Value = item.SysStatus;
                            _ws.Cells["T" + _StartRow].Value = item.ExchangeStatus;
                            if (item.IsSysTran == "Y")
                                _ws.Cells["U" + _StartRow].Value = Lang.txtStatusYes;
                            else
                                _ws.Cells["U" + _StartRow].Value = Lang.global_txtNo;

                            _curSesstionID = item.AdmissionID;

                            SetRowStyle(_ws, _StartRow, false, 20);

                            _StartRow = SaveCageList.Where(x => x.AdmissionID.Equals(item.AdmissionID)).Count() > BetCageList.Where(x => x.AdmissionID.Equals(item.AdmissionID)).Count()
                                    ? SaveCageList.Where(x => x.AdmissionID.Equals(item.AdmissionID)).Count() > WithdrawList.Where(x => x.AdmissionID.Equals(item.AdmissionID)).Count() ? _StartRow + SaveCageList.Where(x => x.AdmissionID.Equals(item.AdmissionID)).Count() : _StartRow + WithdrawList.Where(x => x.AdmissionID.Equals(item.AdmissionID)).Count()
                                    : BetCageList.Where(x => x.AdmissionID.Equals(item.AdmissionID)).Count() > WithdrawList.Where(x => x.AdmissionID.Equals(item.AdmissionID)).Count() ? _StartRow + BetCageList.Where(x => x.AdmissionID.Equals(item.AdmissionID)).Count() : _StartRow + WithdrawList.Where(x => x.AdmissionID.Equals(item.AdmissionID)).Count();

                            //_StartRow = _StartRow - 1;
                        }
                    }

                    SetRowStyle(_ws, _StartRow - 1, true, 20);


                    _StartRow = 4;

                    long? _lastSaveCageSessionID = 0;

                    foreach (var item in SaveCageList.OrderBy(x => x.AdmissionID)) {
                        if (_StartRow == 4) _lastSaveCageSessionID = item.AdmissionID;
                        _StartRow = _lastSaveCageSessionID == item.AdmissionID ? _StartRow + 1 : RowList.Where(x => x.wSessionID.Equals(item.AdmissionID)).Select(x => x.wStartRow).FirstOrDefault();
                        _ws.Cells["K" + _StartRow].Value = item.SavingCageCName;
                        _ws.Cells["L" + _StartRow].Value = FormatAmount(item.Capital);
                        SetRowStyle(_ws, _StartRow, false, 20);

                        _lastSaveCageSessionID = item.AdmissionID;



                    }

                    _StartRow = 4;
                    long? _curSaveBetSessionID = 0;

                    foreach (var item in BetCageList.OrderBy(x => x.AdmissionID)) {
                        if (_StartRow == 4) _curSaveBetSessionID = item.AdmissionID;

                        _StartRow = _curSaveBetSessionID == item.AdmissionID ? _StartRow + 1 : RowList.Where(x => x.wSessionID.Equals(item.AdmissionID)).Select(x => x.wStartRow).FirstOrDefault();
                        _ws.Cells["M" + _StartRow].Value = item.BetCageCName;
                        _ws.Cells["N" + _StartRow].Value = FormatAmount(item.Rolling);
                        _ws.Cells["O" + _StartRow].Value = FormatAmount(item.WinLoss);

                        SetRowStyle(_ws, _StartRow, false, 20);
                        _curSaveBetSessionID = item.AdmissionID;
                    }

                    _StartRow = 4;
                    long? _curWithdrawSessionID = 0;

                    foreach (var item in WithdrawList.OrderBy(x => x.AdmissionID)) {
                        if (_StartRow == 4) _curWithdrawSessionID = item.AdmissionID;

                        _StartRow = _curWithdrawSessionID == item.AdmissionID ? _StartRow + 1 : RowList.Where(x => x.wSessionID.Equals(item.AdmissionID)).Select(x => x.wStartRow).FirstOrDefault();
                        _ws.Cells["P" + _StartRow].Value = item.WithdrawCageCName;
                        _ws.Cells["Q" + _StartRow].Value = FormatAmount(item.PartialWithdraw);
                        _ws.Cells["R" + _StartRow].Value = FormatAmount(item.OutWithdraw);

                        SetRowStyle(_ws, _StartRow, false, 20);
                        _curWithdrawSessionID = item.AdmissionID;
                    }
                }

                return ExportExcelStream(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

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


}