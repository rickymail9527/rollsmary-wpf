using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 81. 海外系統-->客人上/下數報表
    /// Export81RptForeignCustWLReport
    /// </summary>
    public class ExRptForeignCustWLReport : BaseExcelReport, IExcelReport {

        public ExRptForeignCustWLReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] Export(bool pCompOrCust = false) {
            DateTime? pFDate = null;
            DateTime? pTDate = null;
            string pShowCompWinLoss = "";
            string pShowType = "";
            int pIntroduceMode = 0;
            Int64 pForeignCompRID = 0;
            int _sBase = 10000;
            string pIncludeInfo = "";
            string pShowCustWinLoss = "Y";

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pShowCompWinLoss"] is string) pShowCompWinLoss = __valCollect["pShowCompWinLoss"].ToString();
            if (__valCollect["pShowType"] is string) pShowType = __valCollect["pShowType"].ToString();
            if (__valCollect["pIntroduceMode"] is string) int.TryParse(__valCollect["pIntroduceMode"].ToString(), out pIntroduceMode);
            if (__valCollect["pForeignCompRID"] is string) Int64.TryParse(__valCollect["pForeignCompRID"].ToString(), out pForeignCompRID);
            if (__valCollect["pIncludeInfo"] is string) pIncludeInfo = __valCollect["pIncludeInfo"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowCustWinLoss"] is string) pShowCustWinLoss = __valCollect["pShowCustWinLoss"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptForeignCustWinLossTemp.xlsx"; // Server.MapPath("~/ExcelTemplate/RptForeignCustWinLossTemp.xlsx");
            if (pCompOrCust) {
                _templatePath = __currDirectory + "ExcelTemplate\\RptForeignCompWinLossTemp.xlsx";
            }
            // wcf start
            ReportInfo rptInfo = new ReportInfo();

            try {
                if (pCompNo == 0)
                    pCompaniesStr = Lang.global_txtAll;
                else {
                    pCompaniesStr = rptInfo.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                }
                List<GetRptForeignWinLossCustResult> _lst = rptInfo.GetRptForeignWinLossCustList(pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pIntroduceMode, pForeignCompRID, pShowCustWinLoss, pLineGrp);
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (GetRptForeignWinLossCustResult _rec in _lst) {
                        if (_rec.wStartDateTime != null) {
                            _rec.wStartDateTime = ((DateTime)_rec.wStartDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wStartDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wStartDateTime)) ? 1 : 0);
                        }
                    }
                }
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //海外系統-->客人上/下數報表
                _ws.Cells["A1"].Value = __compGroupName + (pCompOrCust ? Lang.txtRForeignCompWLReport : Lang.txtRForeignCustWLReport);
                _ws.Cells["F3"].Value = pShowType == "O" ? Lang.global_txtSettleStatusOutstanding : Lang.txtSettleStatusSettled;
                _ws.Cells["B3"].Value = Lang.txtFr + ((pFDate == null) ? "" : pFDate.Value.ToString(ConstantString.STR_DATE)) + Lang.global_txtTo + ((pTDate == null) ? "" : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["R3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["V3"].Value = __compMainName;
                _ws.Cells["K3"].Value = pIncludeInfo;
                int _startRow = 5;
                string prevAgentCodeIn = "";
                char[] borderCells = "JKLMNOPQRSTUVWXYZ".ToCharArray();
                char[] highlightCells = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".ToCharArray();
                if (_lst.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    //char[] _ALChars = "L".ToCharArray();

                    foreach (var item in _lst) {
                        if (item.wRptType == '0') {   // Statistic Remark
                            //_ws.Rows[_rowNum - 1].Height = 1000;
                            _ws.Cells.GetSubrange("A" + _rowNum.ToString(), "AB" + _rowNum.ToString()).Merged = true;
                            _ws.Cells["A" + _rowNum.ToString()].Style.FillPattern.SetSolid(Color.LightSkyBlue);
                            _ws.Cells["A" + _rowNum.ToString()].Style.VerticalAlignment = VerticalAlignmentStyle.Top;
                            _ws.Cells["A" + _rowNum.ToString()].Value = item.wStatisticRemark;
                        }
                        else if (item.wRptType == 'B') {//Construct Header
                            _ws.Cells.GetSubrange("A" + _rowNum.ToString(), "AB" + _rowNum.ToString()).Merged = true;
                            _ws.Cells["A" + _rowNum.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                            _ws.Cells["A" + _rowNum.ToString()].Value = String.Format(DbLang.wIntroducer + ": {0} ({1}) - {2}", item.wIntroducerCode_Display, item.wIntroducerCName, item.wGameSiteName);
                        }
                        else if (item.wRptType == 'D') { // details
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
                            //  _ws.Cells["G" + _rowNumStr].Value = item.wGameSiteName;
                            //  _ws.Cells["H" + _rowNumStr].Value = item.wCapitalCurrCName;
                            _ws.Cells["H" + _rowNumStr].Value = item.wCapitalCurrCName;
                            //_ws.Cells["I" + _rowNumStr].Value = item.wFxRate;
                            _ws.Cells["I" + _rowNumStr].Value = (item.wCapital == 0) ? 0 : item.wCapital / _sBase;
                            _ws.Cells["I" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                            _ws.Cells["J" + _rowNumStr].Value = (item.wWinLoss == 0) ? 0 : item.wWinLoss / _sBase;
                            _ws.Cells["J" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";

                            _ws.Cells["K" + _rowNumStr].Value = (item.wTips == 0) ? 0 : item.wTips / _sBase;
                            _ws.Cells["K" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";

                            _ws.Cells["L" + _rowNumStr].Value = (item.wDiscountRebateRate == 0) ? 0 : item.wDiscountRebateRate;

                            _ws.Cells["M" + _rowNumStr].Value = (item.wWinLoss == 0) ? 0 : (item.wWinLoss * (1 - (item.wDiscountRebateRate == 0 ? 0 : item.wDiscountRebateRate / 100)) + (item.wTips == 0 ? 0 : item.wTips)) / _sBase;
                            _ws.Cells["M" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";

                            _ws.Cells["N" + _rowNumStr].Value = (item.wRolling == 0) ? 0 : item.wRolling / _sBase;
                            _ws.Cells["N" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";

                            _ws.Cells["O" + _rowNumStr].Value = item.wCommRate;

                            _ws.Cells["P" + _rowNumStr].Value = (item.wRolling == 0) ? 0 : (item.wRolling * item.wCommRate) * (item.wRatio / 100) / 100 / _sBase;
                            _ws.Cells["P" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";

                            _ws.Cells["Q" + _rowNumStr].Value = (item.wDrinkRate == 0) ? 0 : item.wDrinkRate;
                            _ws.Cells["R" + _rowNumStr].Value = (item.wCustDrink == 0) ? 0 : item.wCustDrink / _sBase;

                            _ws.Cells["S" + _rowNumStr].Value = (item.wExpense == 0) ? 0 : item.wExpense / _sBase;
                            _ws.Cells["S" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";

                            _ws.Cells["T" + _rowNumStr].Value = (item.wCashOut == 0) ? 0 : item.wCashOut / _sBase;
                            _ws.Cells["T" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";

                            _ws.Cells["X" + _rowNumStr].Value = item.wSettleCurrCName;
                            _ws.Cells["Y" + _rowNumStr].Value = item.wSettleFxRate;

                            _ws.Cells["U" + _rowNumStr].Value = item.wRatio;

                            if (item.wType != null) {
                                if (new string[] { "COMP", "CUST_EXP", "CUST_CASH" }.Contains(item.wType.ToString()) && pShowCompWinLoss == "Y") {
                                    _ws.Cells["W" + _rowNumStr].Value = (item.wCapitalRealWinLoss_Comp == 0) ? 0 : item.wCapitalRealWinLoss_Comp / _sBase;
                                    _ws.Cells["AA" + _rowNumStr].Value = (item.wSettleRealWinLoss_Comp == 0) ? 0 : item.wSettleRealWinLoss_Comp / _sBase;
                                }

                                if (item.wType.ToString() != "COMP") {
                                    _ws.Cells["V" + _rowNumStr].Value = (item.wCapitalRealWinLoss == 0) ? 0 : item.wCapitalRealWinLoss / _sBase;
                                    _ws.Cells["Z" + _rowNumStr].Value = (item.wSettleRealWinLoss == 0) ? 0 : item.wSettleRealWinLoss / _sBase;
                                }

                                if (new string[] { "CUST_EXP", "CUST_CASH" }.Contains(item.wType.ToString())) {
                                    foreach (var charV in highlightCells) {
                                        _ws.Cells[charV + _rowNumStr].Style.FillPattern.SetSolid(Color.Yellow);
                                    }
                                    _ws.Cells["AA" + _rowNumStr].Style.FillPattern.SetSolid(Color.Yellow);
                                    _ws.Cells["AB" + _rowNumStr].Style.FillPattern.SetSolid(Color.Yellow);
                                }
                            }

                            _ws.Cells["AB" + _rowNumStr].Value = item.wRemark ?? "";
                        }
                        else if (item.wRptType == 'S') { //SubTotal
                            foreach (var charV in "NOPQRSTUVWXYZ") {
                                _ws.Cells[charV + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                _ws.Cells[charV + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                            }

                            _ws.Cells["AA" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells["AA" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);

                            _ws.Cells["AB" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells["AB" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);

                            _ws.Cells.GetSubrange("H" + _rowNum.ToString(), "M" + _rowNum.ToString()).Merged = true;
                            _ws.Cells["K" + _rowNumStr].Value = String.Format("{0} ({1}) {2}:", item.wIntroducerCode_Display, item.wIntroducerCName, Lang.txtSum);
                            _ws.Cells["K" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;

                            _ws.Cells["V" + _rowNumStr].Value = (item.wCapitalRealWinLoss == 0) ? 0 : (decimal)item.wCapitalRealWinLoss / _sBase;
                            _ws.Cells["Z" + _rowNumStr].Value = (item.wSettleRealWinLoss == 0) ? 0 : (decimal)item.wSettleRealWinLoss / _sBase;
                            if (pShowCompWinLoss == "Y") {
                                _ws.Cells["W" + _rowNumStr].Value = (item.wCapitalRealWinLoss_Comp == 0) ? 0 : (decimal)item.wCapitalRealWinLoss_Comp / _sBase;
                                _ws.Cells["AA" + _rowNumStr].Value = (item.wSettleRealWinLoss_Comp == 0) ? 0 : (decimal)item.wSettleRealWinLoss_Comp / _sBase;
                            }
                        }
                        else if (item.wRptType == 'Z') { //GrandTotal
                            _rowNumStr = _rowNum.ToString();
                            foreach (var charV in borderCells) {
                                _ws.Cells[charV + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);
                            }
                            _ws.Cells["AA" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);
                            _ws.Cells["AB" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);

                            _ws.Cells["L" + _rowNumStr].Value = Lang.global_txtAll + Lang.txtSum + ":";

                            _ws.Cells["V" + _rowNumStr].Value = (item.wCapitalRealWinLoss == 0) ? 0 : (decimal)item.wCapitalRealWinLoss / _sBase;
                            _ws.Cells["Z" + _rowNumStr].Value = (item.wSettleRealWinLoss == 0) ? 0 : (decimal)item.wSettleRealWinLoss / _sBase;
                            if (pShowCompWinLoss == "Y") {
                                _ws.Cells["W" + _rowNumStr].Value = (item.wCapitalRealWinLoss_Comp == 0) ? 0 : (decimal)item.wCapitalRealWinLoss_Comp / _sBase;
                                _ws.Cells["AA" + _rowNumStr].Value = (item.wSettleRealWinLoss_Comp == 0) ? 0 : (decimal)item.wSettleRealWinLoss_Comp / _sBase;
                            }
                        }
                        _ws.Cells["I" + _rowNumStr].Style.NumberFormat = _ws.Cells["J" + _rowNumStr].Style.NumberFormat = _ws.Cells["K" + _rowNumStr].Style.NumberFormat =
                        _ws.Cells["L" + _rowNumStr].Style.NumberFormat = _ws.Cells["M" + _rowNumStr].Style.NumberFormat = _ws.Cells["N" + _rowNumStr].Style.NumberFormat =
                        _ws.Cells["O" + _rowNumStr].Style.NumberFormat = _ws.Cells["P" + _rowNumStr].Style.NumberFormat = _ws.Cells["Q" + _rowNumStr].Style.NumberFormat =
                        _ws.Cells["R" + _rowNumStr].Style.NumberFormat = _ws.Cells["S" + _rowNumStr].Style.NumberFormat = _ws.Cells["T" + _rowNumStr].Style.NumberFormat =
                        _ws.Cells["U" + _rowNumStr].Style.NumberFormat = _ws.Cells["V" + _rowNumStr].Style.NumberFormat = _ws.Cells["W" + _rowNumStr].Style.NumberFormat =
                        _ws.Cells["Y" + _rowNumStr].Style.NumberFormat = _ws.Cells["Z" + _rowNumStr].Style.NumberFormat = _ws.Cells["AA" + _rowNumStr].Style.NumberFormat =
                        "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _rowNum++;
                        if (item.wRptType == 'S') _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                        prevAgentCodeIn = item.wAgentCodeIn;
                    }
                    _rowNum++;
                }
                else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            // *end wcf
            return __streamArr;
        }

        public byte[] ExportExcelReport() {
            return Export();
        }
    }
}