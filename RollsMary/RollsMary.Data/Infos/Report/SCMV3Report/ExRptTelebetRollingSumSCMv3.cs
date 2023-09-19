using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptTelebetRollingSumSCMv3 : BaseExcelReport, IExcelReport {

        public ExRptTelebetRollingSumSCMv3(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            int pTelbTranVer = 0;

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentCode"] is string) pAgentCode = __valCollect["pAgentCode"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pTelbTranVer"] is string) int.TryParse(__valCollect["pTelbTranVer"], out pTelbTranVer);
            string sTelbTranVerName = Lang.txtAll;
            if (pTelbTranVer == 1) {
                sTelbTranVerName = Lang.txtTelbTranVer_v1;
            } else if (pTelbTranVer == 2) {
                sTelbTranVerName = Lang.txtTelbTranVer_v2;
            }

            try {
                string _templatePath = __currDirectory + "ExcelTemplate\\RptRETELEBTROLLINGSCMV3RPT.xlsx";

                ReportInfo rptInfo = new ReportInfo();

                List<GetRptTelebetRollingResult> _lst = rptInfo.GetRptTelebetRolling(pAgentCodeIn, pYearMth, pTelbTranVer);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                // 2023-09-11 Osborn fix, OP#662
                _ws.Cells["E2"].Value = pAgentCodeIn == "" ? Lang.txtAll : pAgentCode;
                _ws.Cells["E3"].Value = pYearMth;
                _ws.Cells["H3"].Value = sTelbTranVerName;

                if (_lst.Count > 0) {

                    long? _curSesstionID = -1;

                    int _StartRow = 5;

                    foreach (GetRptTelebetRollingResult item in _lst.OrderBy(x => x.AdmissionID).ThenBy(x => x.SysStatus)) {

                        if (item.AdmissionID != _curSesstionID) {
                            _ws.Cells["A" + _StartRow].Value = item.TelbTranVerType;
                            // 2023-09-11 Osborn fix, OP#662
                            _ws.Cells["B" + _StartRow].Value = item.AgentCode;
                            _ws.Cells["C" + _StartRow].Value = item.AdmissionID;
                            _ws.Cells["D" + _StartRow].Value = item.TelbTranVerName;
                            _ws.Cells["E" + _StartRow].Value = item.CurrCode;
                            _ws.Cells["F" + _StartRow].Value = item.BPlayTranRefNo;
                            _ws.Cells["G" + _StartRow].Value = (item.BPlayRaito ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
                            _ws.Cells["H" + _StartRow].Value = item.TelbCustomerID;
                            _ws.Cells["I" + _StartRow].Value = item.CustCName;
                            _ws.Cells["S" + _StartRow].Value = item.SysStatus;
                        }

                        _ws.Cells["J" + _StartRow].Value = item.CageCName;
                        _ws.Cells["K" + _StartRow].Value = FormatAmount(item.WinLossSum);
                        _ws.Cells["L" + _StartRow].Value = FormatAmount(item.TipsSum);
                        _ws.Cells["M" + _StartRow].Value = FormatAmount(item.CashRoll);
                        _ws.Cells["N" + _StartRow].Value = FormatAmount(item.CapitalRoll);
                        _ws.Cells["O" + _StartRow].Value = FormatAmount(item.MIRoll);
                        _ws.Cells["P" + _StartRow].Value = FormatAmount(item.MCashRoll);
                        _ws.Cells["Q" + _StartRow].Value = FormatAmount(item.IOURoll);
                        _ws.Cells["R" + _StartRow].Value = FormatAmount(item.CIOURoll);
                        _ws.Cells["T" + _StartRow].Value = FormatAmount(item.RollSum);
                        _ws.Cells["U" + _StartRow].Value = FormatAmount(item.SettleCommission);
                        _ws.Cells["V" + _StartRow].Value = item.SettleInstantAgentCode;
                        //2023-08-21 Osborn add, 雙錢包遊戲類型
                        _ws.Cells["W" + _StartRow].Value = item.GameType;
                        SetRowStyle(_ws, _StartRow, false, 22);

                        _curSesstionID = item.AdmissionID;

                        _StartRow++;

                    }

                    SetRowStyle(_ws, _StartRow - 1, true, 22);
                }

                _ws = __excel.Worksheets[1];
                // 2023-09-11 Osborn fix, OP#663
                _ws.Cells["D2"].Value = pAgentCodeIn == "" ? Lang.txtAll : pAgentCode;
                _ws.Cells["D3"].Value = pYearMth;
                _ws.Cells["H3"].Value = sTelbTranVerName;

                List<GetRptTelebetRollingSumByCageResult> _slst = rptInfo.GetRptTelebetRollingSumByCage(pAgentCodeIn, pYearMth, pTelbTranVer);

                if (_lst.Count > 0) {

                    int _StartRow = 5;

                    foreach (GetRptTelebetRollingSumByCageResult item in _slst.OrderBy(x => x.CageCName)) {
                        /**
                        _ws.Cells["A" + _StartRow].Value = item.CageCName;
                        _ws.Cells["B" + _StartRow].Value = item.CurrCode;
                        // 2023-09-13 Osborn fix, OP#663
                        _ws.Cells["C" + _StartRow].Value = item.Ratio;
                        _ws.Cells["D" + _StartRow].Value = FormatAmount(item.WinLossSum);
                        _ws.Cells["E" + _StartRow].Value = FormatAmount(item.TipsSum);
                        _ws.Cells["F" + _StartRow].Value = FormatAmount(item.CashRoll);
                        _ws.Cells["G" + _StartRow].Value = FormatAmount(item.CapitalRoll);
                        _ws.Cells["H" + _StartRow].Value = FormatAmount(item.MIRoll);
                        _ws.Cells["I" + _StartRow].Value = FormatAmount(item.MCashRoll);
                        _ws.Cells["J" + _StartRow].Value = FormatAmount(item.IOURoll);
                        _ws.Cells["K" + _StartRow].Value = FormatAmount(item.CIOURoll);
                        _ws.Cells["L" + _StartRow].Value = FormatAmount(item.RollSum);

                        SetRowStyle(_ws, _StartRow, false, 11);

                        _StartRow++;

                        //2019-04-19,加上WinLossSumBE判斷，否則  細數 和 總數 可能不同
                        if (FormatAmount(item.WinLossSumBE) != 0 || FormatAmount(item.CapitalRollBE) != 0 || FormatAmount(item.CashRollBE) != 0 || FormatAmount(item.CIOURollBE) != 0 || FormatAmount(item.MCashRollBE) != 0 ||
                            FormatAmount(item.IOURollBE) != 0 || FormatAmount(item.MIRollBE) != 0 || FormatAmount(item.RollSumBE) != 0) {

                            _ws.Cells["A" + _StartRow].Value = item.CageCName + "BE";
                            _ws.Cells["B" + _StartRow].Value = item.CurrCode;
                            // 2023-09-13 Osborn fix, OP#663
                            _ws.Cells["C" + _StartRow].Value = item.Ratio;
                            _ws.Cells["D" + _StartRow].Value = FormatAmount(item.WinLossSumBE);
                            _ws.Cells["E" + _StartRow].Value = FormatAmount(item.TipsSumBE);
                            _ws.Cells["F" + _StartRow].Value = FormatAmount(item.CashRollBE);
                            _ws.Cells["G" + _StartRow].Value = FormatAmount(item.CapitalRollBE);
                            _ws.Cells["H" + _StartRow].Value = FormatAmount(item.MIRollBE);
                            _ws.Cells["I" + _StartRow].Value = FormatAmount(item.MCashRollBE);
                            _ws.Cells["J" + _StartRow].Value = FormatAmount(item.IOURollBE);
                            _ws.Cells["K" + _StartRow].Value = FormatAmount(item.CIOURollBE);
                            _ws.Cells["L" + _StartRow].Value = FormatAmount(item.RollSumBE);

                            //_StartRow++;
                        }
                        **/
                        // 2023-09-18 Osborn fix, 改用 Ratio 判斷
                        if (item.Ratio == 0) {
                            _ws.Cells["A" + _StartRow].Value = item.CageCName;
                            _ws.Cells["D" + _StartRow].Value = FormatAmount(item.WinLossSum);
                            _ws.Cells["E" + _StartRow].Value = FormatAmount(item.TipsSum);
                            _ws.Cells["F" + _StartRow].Value = FormatAmount(item.CashRoll);
                            _ws.Cells["G" + _StartRow].Value = FormatAmount(item.CapitalRoll);
                            _ws.Cells["H" + _StartRow].Value = FormatAmount(item.MIRoll);
                            _ws.Cells["I" + _StartRow].Value = FormatAmount(item.MCashRoll);
                            _ws.Cells["J" + _StartRow].Value = FormatAmount(item.IOURoll);
                            _ws.Cells["K" + _StartRow].Value = FormatAmount(item.CIOURoll);
                            _ws.Cells["L" + _StartRow].Value = FormatAmount(item.RollSum);
                        }
                        else {
                            _ws.Cells["A" + _StartRow].Value = item.CageCName + "BE";
                            _ws.Cells["D" + _StartRow].Value = FormatAmount(item.WinLossSumBE);
                            _ws.Cells["E" + _StartRow].Value = FormatAmount(item.TipsSumBE);
                            _ws.Cells["F" + _StartRow].Value = FormatAmount(item.CashRollBE);
                            _ws.Cells["G" + _StartRow].Value = FormatAmount(item.CapitalRollBE);
                            _ws.Cells["H" + _StartRow].Value = FormatAmount(item.MIRollBE);
                            _ws.Cells["I" + _StartRow].Value = FormatAmount(item.MCashRollBE);
                            _ws.Cells["J" + _StartRow].Value = FormatAmount(item.IOURollBE);
                            _ws.Cells["K" + _StartRow].Value = FormatAmount(item.CIOURollBE);
                            _ws.Cells["L" + _StartRow].Value = FormatAmount(item.RollSumBE);
                        }
                        _ws.Cells["B" + _StartRow].Value = item.CurrCode;
                        _ws.Cells["C" + _StartRow].Value = item.Ratio;
                        SetRowStyle(_ws, _StartRow, false, 11);
                        _StartRow++;
                    }

                    SetRowStyle(_ws, _StartRow - 1, true, 11);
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
