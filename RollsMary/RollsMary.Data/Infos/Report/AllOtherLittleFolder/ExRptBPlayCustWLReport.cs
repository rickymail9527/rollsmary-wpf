using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    ///  上下數報表 --> B數上/下數報表
    ///   Export83RptBPlayCustWLReport
    /// </summary>

    public class ExRptBPlayCustWLReport : BaseExcelReport, IExcelReport {

        public ExRptBPlayCustWLReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] Export(bool pCompOrCust = false) {
            DateTime? pFDate = null;
            DateTime? pTDate = null;
            string pShowCompWinLoss = "Y";
            string pShowCustWinLoss = "N";
            string pShowType = "";
            int pIntroduceMode = 0;
            Int64 pBPlayCompRID = 0;
            int _sBase = 10000;
            string pIncludeInfo = "";
            string pIsCompSummary = "N";
            string pRollTranYearMth = "";
            string pShowEasyBetBOnly = "";
            string pShowSCMv3BOnly = "";
            string pShowIsSecretPlayOnly = "N";

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pShowCompWinLoss"] is string) pShowCompWinLoss = __valCollect["pShowCompWinLoss"].ToString();
            if (__valCollect["pShowCustWinLoss"] is string) pShowCustWinLoss = __valCollect["pShowCustWinLoss"].ToString();
            if (__valCollect["pShowType"] is string) pShowType = __valCollect["pShowType"].ToString();
            if (__valCollect["pIntroduceMode"] is string) int.TryParse(__valCollect["pIntroduceMode"].ToString(), out pIntroduceMode);
            if (__valCollect["pBPlayCompRID"] is string) Int64.TryParse(__valCollect["pBPlayCompRID"].ToString(), out pBPlayCompRID);
            if (__valCollect["pIncludeInfo"] is string) pIncludeInfo = __valCollect["pIncludeInfo"].ToString();
            if (__valCollect["pIsCompSummary"] is string) pIsCompSummary = __valCollect["pIsCompSummary"].ToString();
            if (__valCollect["pRollTranYearMth"] is string) pRollTranYearMth = __valCollect["pRollTranYearMth"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowEasyBetBOnly"] is string) pShowEasyBetBOnly = __valCollect["pShowEasyBetBOnly"].ToString();
            if (__valCollect["pShowSCMv3BOnly"] is string) pShowSCMv3BOnly = __valCollect["pShowSCMv3BOnly"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pShowIsSecretPlayOnly"] is string) pShowIsSecretPlayOnly = __valCollect["pShowIsSecretPlayOnly"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptBPlayCustWinLossTemp.xlsx";// Server.MapPath("~/ExcelTemplate/RptBPlayCustWinLossTemp.xlsx");
            try {
                var rptInfo = new ReportInfo();
                if (pCompNo == 0)
                    pCompaniesStr = Lang.global_txtAll;
                //else if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                //    pCompaniesStr = __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).First().wCName;
                else {
                    pCompaniesStr = rptInfo.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                }
                List<GetRptBPlayWinLossCustResult> _lst = rptInfo.GetRptBPlayWinLossCustList(pCompNo, pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pIntroduceMode, pBPlayCompRID, pShowCustWinLoss, pIsCompSummary, pRollTranYearMth, pLineGrp, pShowEasyBetBOnly, pShowSCMv3BOnly, pIncludeInactiveAccount, pShowIsSecretPlayOnly).ToList();//2017-05-22 R#30577 加上wLineGrp處理
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (GetRptBPlayWinLossCustResult _rec in _lst) {
                        if (_rec.wStartDateTime != null) {
                            _rec.wStartDateTime = ((DateTime)_rec.wStartDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wStartDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wStartDateTime)) ? 1 : 0);
                        }
                    }
                }
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //B數系統-->客人上/下數報表
                _ws.Cells["A1"].Value = __compGroupName + (pCompOrCust ? Lang.txtRBPlayCompWLReport : Lang.txtRBPlayCustWLReport);
                _ws.Cells["F3"].Value = pShowType == "O" ? Lang.global_txtSettleStatusOutstanding : Lang.txtSettleStatusSettled;
                _ws.Cells["B2"].Value = pCompaniesStr;
                _ws.Cells["B3"].Value = Lang.txtFr + ((pFDate == null) ? "" : pFDate.Value.ToString(ConstantString.STR_DATE)) + Lang.global_txtTo + ((pTDate == null) ? "" : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["H3"].Value = pCompOrCust ? Lang.mAgent + ":" + (pAgentCode != "" ? pAgentCode : Lang.All) : "";
                _ws.Cells["T3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["V3"].Value = __compMainName;
                _ws.Cells["M3"].Value = pIncludeInfo;
                _ws.Cells["P3"].Value = Lang.txtRollTranYearMth + ":";
                _ws.Cells["R3"].Value = pRollTranYearMth;
                int _startRow = 5;
                string prevAgentCodeIn = "";
                char[] borderCells = "JKLMNOPQRSTUVWXYZ".ToCharArray();
                char[] highlightCells = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".ToCharArray();
                if (_lst.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (var item in _lst) {
                        if (item.wRptType == 'B') {//Construct Header
                            _ws.Cells.GetSubrange("A" + _rowNum.ToString(), "Z" + _rowNum.ToString()).Merged = true;
                            _ws.Cells["A" + _rowNum.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                            _ws.Cells["A" + _rowNum.ToString()].Value = String.Format(DbLang.wIntroducer + ": {0} ({1}) - {2}", item.wIntroducerCode_Display, item.wIntroducerCName, item.wGameSiteName);
                        } else if (item.wRptType == 'D') { // details
                            if (pShowCompWinLoss == "Y" && item.wSort == 1) {
                                foreach (var charV in highlightCells) {
                                    _ws.Cells[charV + _rowNumStr].Style.FillPattern.SetSolid(Color.LightPink);
                                }
                                _ws.Cells["AA" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightPink);
                                _ws.Cells["AB" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightPink);
                            }
                            _ws.Cells["A" + _rowNumStr].Value = (item.wEndDate == null) ? "" : ((DateTime)item.wEndDate).ToString(ConstantString.STR_DATE);
                            _ws.Cells["B" + _rowNumStr].Value = (item.wStartDateTime == null) ? "" : ((DateTime)item.wStartDateTime).ToString("yy-MM-dd HH:mm");
                            _ws.Cells["C" + _rowNumStr].Value = item.wRefNo;
                            _ws.Cells["D" + _rowNumStr].Value = item.wCompCName;
                            _ws.Cells["E" + _rowNumStr].Value = item.wAgentCode_Display;
                            _ws.Cells["F" + _rowNumStr].Value = item.wAgentCName;
                            _ws.Cells["G" + _rowNumStr].Value = item.wCustCName;

                            _ws.Cells["H" + _rowNumStr].Value = item.wCapitalCurrCName;

                            _ws.Cells["I" + _rowNumStr].Value = (item.wCapital == 0) ? 0 : item.wCapital / _sBase;
                            _ws.Cells["J" + _rowNumStr].Value = item.wCapitalType == "C" ? Lang.wCashBal : (item.wCapitalType == "R" ? Lang.global_txtIsIncludeRewards : Lang.txtTranGroupI);
                            _ws.Cells["K" + _rowNumStr].Value = item.wMarkerRefNo;
                            _ws.Cells["L" + _rowNumStr].Value = (item.wTableCheckOutAmt == 0) ? 0 : item.wTableCheckOutAmt / _sBase;
                            _ws.Cells["M" + _rowNumStr].Value = (item.wWinLoss == 0) ? 0 : item.wWinLoss / _sBase;
                            _ws.Cells["N" + _rowNumStr].Value = (item.wTips == 0) ? 0 : item.wTips / _sBase;
                            _ws.Cells["O" + _rowNumStr].Value = (item.wCashOut == 0) ? 0 : item.wCashOut / _sBase;
                            _ws.Cells["P" + _rowNumStr].Value = ((item.wWinLoss ?? 0) + (item.wTips ?? 0) + (item.wCashOut ?? 0)) / _sBase;

                            _ws.Cells["Q" + _rowNumStr].Value = (item.wRolling == 0) ? 0 : item.wRolling / _sBase;
                            _ws.Cells["R" + _rowNumStr].Value = item.wCommRate;

                            if (item.wAgentCodeIn != item.wBPlayAgentCodeIn) {
                                _ws.Cells["S" + _rowNumStr].Value = (item.wCommission == 0) ? 0 : item.wCommission / _sBase;
                            } else {
                                _ws.Cells["S" + _rowNumStr].Value = (item.wCommission == 0) ? 0 : item.wCommission / _sBase;
                            }

                            _ws.Cells["T" + _rowNumStr].Value = (item.wCommissionIn == 0) ? 0 : item.wCommissionIn / _sBase;

                            _ws.Cells["U" + _rowNumStr].Value = item.wRewardCommRate;
                            _ws.Cells["V" + _rowNumStr].Value = item.wRewardComm / _sBase;

                            _ws.Cells["W" + _rowNumStr].Value = item.wRatio;
                            _ws.Cells["X" + _rowNumStr].Value = item.wShareRatio;

                            if (item.wAgentCodeIn != item.wBPlayAgentCodeIn) {
                                _ws.Cells["Y" + _rowNumStr].Value = (item.wCapitalRealWinLoss_Comp == 0) ? 0 : (item.wCapitalRealWinLoss_Comp + item.wCommission) / _sBase;
                            } else {
                                _ws.Cells["Y" + _rowNumStr].Value = (item.wCapitalRealWinLoss_Comp == 0) ? 0 : (item.wCapitalRealWinLoss_Comp - item.wCommission) / _sBase;
                            }

                            _ws.Cells["Z" + _rowNumStr].Value = (item.wCapitalRealWinLoss_Comp == 0) ? 0 : item.wCapitalRealWinLoss_Comp / _sBase;

                            _ws.Cells["AA" + _rowNumStr].Value = item.wSettleCurrCode;
                            _ws.Cells["AB" + _rowNumStr].Value = item.wSettleFxRate;

                            if (item.wAgentCodeIn != item.wBPlayAgentCodeIn) {
                                _ws.Cells["AC" + _rowNumStr].Value = (item.wSettleRealWinLoss_Comp == 0) ? 0 : (item.wSettleRealWinLoss_Comp + item.wSettleCommission) / _sBase;
                            } else {
                                _ws.Cells["AC" + _rowNumStr].Value = (item.wSettleRealWinLoss_Comp == 0) ? 0 : (item.wSettleRealWinLoss_Comp - item.wSettleCommission) / _sBase;
                            }

                            _ws.Cells["AD" + _rowNumStr].Value = (item.wSettleRealWinLoss_Comp == 0) ? 0 : item.wSettleRealWinLoss_Comp / _sBase;
                            if (pShowType == "S") {
                                _ws.Cells["AE" + _rowNumStr].Value = item.wDiffAmt / _sBase;
                            }
                            _ws.Cells["AF" + _rowNumStr].Value = item.wRemark ?? "";
                            if (!string.IsNullOrWhiteSpace(item.wExchangeStatus)) {
                                _ws.Cells["AG" + _rowNumStr].Value = item.wExchangeStatus;
                            }

                            _ws.Cells["AH" + _rowNumStr].Value = item.wRollTranYearMth;
                        } else if (item.wRptType == 'S') { //SubTotal
                            foreach (var charV in "KLMNOPQRSTUVWXYZ") {
                                _ws.Cells[charV + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                _ws.Cells[charV + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                            }
                            _ws.Cells["AA" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells["AA" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                            _ws.Cells["AB" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells["AB" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                            _ws.Cells["AC" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells["AC" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                            _ws.Cells["AD" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells["AD" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                            _ws.Cells["AE" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells["AE" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                            _ws.Cells["AF" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells["AF" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                            _ws.Cells["AG" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells["AG" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                            _ws.Cells["AH" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells["AH" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);


                            _ws.Cells.GetSubrange("H" + _rowNum.ToString(), "L" + _rowNum.ToString()).Merged = true;
                            _ws.Cells["L" + _rowNumStr].Value = String.Format("{0} ({1}) {2}:", item.wIntroducerCode_Display, item.wIntroducerCName, Lang.txtSum);
                            _ws.Cells["L" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;

                            //_ws.Cells["Q" + _rowNumStr].Value = (item.wCapitalRealWinLoss == 0) ? 0 : (decimal)item.wCapitalRealWinLoss / _sBase;
                            //_ws.Cells["U" + _rowNumStr].Value = (item.wSettleRealWinLoss == 0) ? 0 : (decimal)item.wSettleRealWinLoss / _sBase;

                            _ws.Cells["M" + _rowNumStr].Value = (item.wWinLoss == 0) ? 0 : item.wWinLoss / _sBase;
                            _ws.Cells["N" + _rowNumStr].Value = (item.wTips == 0) ? 0 : item.wTips / _sBase;
                            _ws.Cells["O" + _rowNumStr].Value = (item.wCashOut == 0) ? 0 : item.wCashOut / _sBase;
                            _ws.Cells["Q" + _rowNumStr].Value = (item.wRolling == 0) ? 0 : item.wRolling / _sBase;

                            _ws.Cells["S" + _rowNumStr].Value = (item.wCommission == 0) ? 0 : item.wCommission / _sBase;
                            if (pShowCompWinLoss == "Y") {
                                _ws.Cells["Z" + _rowNumStr].Value = (item.wCapitalRealWinLoss_Comp == 0) ? 0 : (decimal)item.wCapitalRealWinLoss_Comp / _sBase;
                                _ws.Cells["AA" + _rowNumStr].Value = (item.wCapitalRealWinLoss_Comp == 0) ? 0 : (decimal)(item.wCapitalRealWinLoss_Comp - item.wCommission) / _sBase;
                                _ws.Cells["AD" + _rowNumStr].Value = (item.wSettleRealWinLoss_Comp == 0) ? 0 : (decimal)item.wSettleRealWinLoss_Comp / _sBase;
                            }
                        } else if (item.wRptType == 'Z') { //GrandTotal
                            _rowNumStr = _rowNum.ToString();
                            foreach (var charV in borderCells) {
                                _ws.Cells[charV + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);
                            }
                            _ws.Cells["AD" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);
                            _ws.Cells["AE" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);

                            _ws.Cells["L" + _rowNumStr].Value = Lang.All + Lang.txtSum + ":";

                            //_ws.Cells["Q" + _rowNumStr].Value = (item.wCapitalRealWinLoss == 0) ? 0 : (decimal)item.wCapitalRealWinLoss / _sBase;
                            //_ws.Cells["U" + _rowNumStr].Value = (item.wSettleRealWinLoss == 0) ? 0 : (decimal)item.wSettleRealWinLoss / _sBase;


                            _ws.Cells["M" + _rowNumStr].Value = (item.wWinLoss == 0) ? 0 : item.wWinLoss / _sBase;
                            _ws.Cells["N" + _rowNumStr].Value = (item.wTips == 0) ? 0 : item.wTips / _sBase;
                            _ws.Cells["O" + _rowNumStr].Value = (item.wCashOut == 0) ? 0 : item.wCashOut / _sBase;
                            _ws.Cells["Q" + _rowNumStr].Value = (item.wRolling == 0) ? 0 : item.wRolling / _sBase;

                            _ws.Cells["S" + _rowNumStr].Value = (item.wCommission == 0) ? 0 : item.wCommission / _sBase;






                            if (pShowCompWinLoss == "Y") {
                                _ws.Cells["Z" + _rowNumStr].Value = (item.wCapitalRealWinLoss_Comp == 0) ? 0 : (decimal)item.wCapitalRealWinLoss_Comp / _sBase;
                                _ws.Cells["AA" + _rowNumStr].Value = (item.wCapitalRealWinLoss_Comp == 0) ? 0 : (decimal)(item.wCapitalRealWinLoss_Comp - item.wCommission) / _sBase;
                                _ws.Cells["AD" + _rowNumStr].Value = (item.wSettleRealWinLoss_Comp == 0) ? 0 : (decimal)item.wSettleRealWinLoss_Comp / _sBase;
                            }
                        }
                        _ws.Cells["I" + _rowNumStr].Style.NumberFormat = _ws.Cells["K" + _rowNumStr].Style.NumberFormat = _ws.Cells["L" + _rowNumStr].Style.NumberFormat =
                        _ws.Cells["M" + _rowNumStr].Style.NumberFormat = _ws.Cells["N" + _rowNumStr].Style.NumberFormat = _ws.Cells["O" + _rowNumStr].Style.NumberFormat =
                        _ws.Cells["P" + _rowNumStr].Style.NumberFormat = _ws.Cells["Q" + _rowNumStr].Style.NumberFormat = _ws.Cells["R" + _rowNumStr].Style.NumberFormat =
                        _ws.Cells["S" + _rowNumStr].Style.NumberFormat = _ws.Cells["T" + _rowNumStr].Style.NumberFormat = _ws.Cells["U" + _rowNumStr].Style.NumberFormat =
                        _ws.Cells["V" + _rowNumStr].Style.NumberFormat = _ws.Cells["W" + _rowNumStr].Style.NumberFormat = _ws.Cells["Z" + _rowNumStr].Style.NumberFormat =
                        _ws.Cells["AA" + _rowNumStr].Style.NumberFormat = _ws.Cells["AB" + _rowNumStr].Style.NumberFormat = _ws.Cells["AC" + _rowNumStr].Style.NumberFormat =
                        "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _rowNum++;
                        if (item.wRptType == 'S') _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                        prevAgentCodeIn = item.wAgentCodeIn;
                    }
                    _rowNum++;
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                //   Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

        public byte[] ExportExcelReport() {
            return Export();
        }
    }
}
