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
    /// 81. 海外系統-->客人上/下數報表V2
    /// Export81RptForeignCustWLReport
    /// </summary>
    public class ExRptForeignCustWLReportV2 : BaseExcelReport, IExcelReport {

        public ExRptForeignCustWLReportV2(NameValueCollection valCollect) {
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
            if (__valCollect["pForeignCompRID"] is string) Int64.TryParse(__valCollect["pForeignCompRID"].ToString(), out pForeignCompRID);
            if (__valCollect["pIncludeInfo"] is string) pIncludeInfo = __valCollect["pIncludeInfo"].ToString();
            if (__valCollect["pShowCustWinLoss"] is string) pShowCustWinLoss = __valCollect["pShowCustWinLoss"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptForeignCustWinLossTempV2.xlsx";
            if (pCompOrCust) {
                _templatePath = __currDirectory + "ExcelTemplate\\RptForeignCompWinLossTempV2.xlsx";
            }
            // wcf start
            ReportInfo rptInfo = new ReportInfo();

            try {
                if (pCompNo == 0)
                    pCompaniesStr = Lang.global_txtAll;
                else {
                    pCompaniesStr = rptInfo.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                }
                List<GetRptForeignWinLossCustV2Result> _lst = rptInfo.GetRptForeignWinLossCustListV2(pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pForeignCompRID, pShowCustWinLoss);
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (GetRptForeignWinLossCustV2Result _rec in _lst) {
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
                        //if (item.wRptType == '0') {   // Statistic Remark
                        //    //_ws.Rows[_rowNum - 1].Height = 1000;
                        //    _ws.Cells.GetSubrange("A" + _rowNum.ToString(), "AB" + _rowNum.ToString()).Merged = true;
                        //    _ws.Cells["A" + _rowNum.ToString()].Style.FillPattern.SetSolid(Color.LightSkyBlue);
                        //    _ws.Cells["A" + _rowNum.ToString()].Style.VerticalAlignment = VerticalAlignmentStyle.Top;
                        //    _ws.Cells["A" + _rowNum.ToString()].Value = item.wStatisticRemark;
                        //}
                        //else if (item.wRptType == 'B') {//Construct Header
                        //    _ws.Cells.GetSubrange("A" + _rowNum.ToString(), "AB" + _rowNum.ToString()).Merged = true;
                        //    _ws.Cells["A" + _rowNum.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                        //    _ws.Cells["A" + _rowNum.ToString()].Value = String.Format(DbLang.wIntroducer + ": {0} ({1}) - {2}", item.wIntroducerCode_Display, item.wIntroducerCName, item.wGameSiteName);
                        //}
                        //else if (item.wRptType == 'D') { // details
                        //    if (pShowCompWinLoss == "Y" && item.wSort == 1) {
                        //        foreach (var charV in highlightCells) {
                        //            _ws.Cells[charV + _rowNumStr].Style.FillPattern.SetSolid(Color.LightPink);
                        //        }
                        //        _ws.Cells["AA" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightPink);
                        //        _ws.Cells["AB" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightPink);
                        //    }

                        //    _ws.Cells["A" + _rowNumStr].Value = (item.wEndDate == null) ? "" : ((DateTime)item.wEndDate).ToString(ConstantString.STR_DATE); // 截數時間
                        //    _ws.Cells["B" + _rowNumStr].Value = (item.wStartDateTime == null) ? "" : ((DateTime)item.wStartDateTime).ToString("yy-MM-dd HH:mm"); // 開始時間
                        //    _ws.Cells["C" + _rowNumStr].Value = ""; // 海外團號碼
                        //    _ws.Cells["D" + _rowNumStr].Value = item.wRefNo; // 交易編號
                            
                        //    _ws.Cells["E" + _rowNumStr].Value = item.wAgentCode_Display; // 戶口
                        //    _ws.Cells["F" + _rowNumStr].Value = item.wAgentCName; // 名稱 
                        //    _ws.Cells["G" + _rowNumStr].Value = item.wCustCName; // 客人名稱
                        //    _ws.Cells["H" + _rowNumStr].Value = ""; // 本金類型
                        //    _ws.Cells["I" + _rowNumStr].Value = item.wCapitalCurrCName; // 賭場貨幣

                        //    _ws.Cells["J" + _rowNumStr].Value = (item.wCapital_Cash + item.wCapital_MCash + item.wCapital_IOU) / _sBase; // 本金                            
                        //    _ws.Cells["K" + _rowNumStr].Value = (item.wWinLoss == 0) ? 0 : item.wWinLoss / _sBase; // 輸贏數
                        //    _ws.Cells["L" + _rowNumStr].Value = item.wRolling_Cash / _sBase; // 海外本地現金轉碼
                        //    _ws.Cells["M" + _rowNumStr].Value = item.wRolling_MCash / _sBase; // M現金轉碼
                        //    _ws.Cells["N" + _rowNumStr].Value = item.wRolling_IOU / _sBase; // IOU轉碼
                        //    _ws.Cells["O" + _rowNumStr].Value = (item.wRolling_Cash + item.wRolling_MCash + item.wRolling_IOU) / _sBase; // 總轉碼

                        //    _ws.Cells["P" + _rowNumStr].Value = item.wCommRate_Cash / _sBase; // 海外本地現金轉碼佣金率
                        //    _ws.Cells["Q" + _rowNumStr].Value = item.wCommRate_MCash / _sBase; // M現金轉碼佣金率
                        //    _ws.Cells["R" + _rowNumStr].Value = item.wCommRate_IOU / _sBase; // IOU轉碼佣金率

                        //    decimal _comm_Cash = item.wRolling_Cash ?? 0 * item.wCommRate_Cash ?? 0 / 100;
                        //    decimal _comm_MCash = item.wRolling_MCash ?? 0 * item.wCommRate_MCash ?? 0 / 100;
                        //    decimal _comm_IOU = item.wRolling_IOU ?? 0 * item.wCommRate_IOU ?? 0 / 100;

                        //    _ws.Cells["S" + _rowNumStr].Value = _comm_Cash / _sBase; // 海外本地現金轉碼佣金
                        //    _ws.Cells["T" + _rowNumStr].Value = _comm_MCash / _sBase; // M現金轉碼佣金
                        //    _ws.Cells["U" + _rowNumStr].Value = _comm_IOU / _sBase; // IOU轉碼佣金
                        //    _ws.Cells["V" + _rowNumStr].Value = (_comm_Cash + _comm_MCash + _comm_IOU) / _sBase; // 總佣金


                        //    _ws.Cells["W" + _rowNumStr].Value = 0; // 快速還款佣金回贈率
                        //    _ws.Cells["X" + _rowNumStr].Value = (item.wRolling_MCash + item.wRolling_IOU) * 0 / 100; //快速還款佣金回贈

                        //    _ws.Cells["Y" + _rowNumStr].Value = 0; // 海外本地現金轉碼快速還款回贈率
                        //    _ws.Cells["Z" + _rowNumStr].Value = (item.wRolling_MCash + item.wRolling_IOU) * 0 / 100; //海外本地現金轉碼快速還款回贈佣金

                        //    _ws.Cells["AA" + _rowNumStr].Value = (item.wDiscountRebateRate == 0) ? 0 : item.wDiscountRebateRate; // 下數回贈率
                        //    _ws.Cells["AB" + _rowNumStr].Value = item.wDiscountRebateRate * item.wWinLoss / _sBase; // 下數回贈佣金

                        //    _ws.Cells["AC" + _rowNumStr].Value = 0 / _sBase; // 機票回贈
                        //    _ws.Cells["AD" + _rowNumStr].Value = item.wRatio; // 佔成(%)
                        //    _ws.Cells["AE" + _rowNumStr].Value = item.wDrinkRate; // 積分率
                        //    _ws.Cells["AF" + _rowNumStr].Value = (item.wRolling_Cash + item.wRolling_MCash + item.wRolling_IOU) * item.wDrinkRate; // 積分


                        //    _ws.Cells["AG" + _rowNumStr].Value = item.wExpRebate / _sBase; // 消費回贈
                        //    _ws.Cells["AH" + _rowNumStr].Value = 0; // 總消費
                        //    _ws.Cells["AI" + _rowNumStr].Value = 0; // 超額消費
                        //    _ws.Cells["AJ" + _rowNumStr].Value = item.wCashOut; // 現金
                        //    _ws.Cells["AK" + _rowNumStr].Value = item.wPettyCash / _sBase; // 零用現金
                        //    _ws.Cells["AL" + _rowNumStr].Value = item.wRedEnv / _sBase; // 紅包
                        //    _ws.Cells["AM" + _rowNumStr].Value = item.wTips / _sBase; // 水錢
                        //    _ws.Cells["AN" + _rowNumStr].Value = item.wFxRate; // 公司匯率
                        //    _ws.Cells["AO" + _rowNumStr].Value = 0; // 當日匯率
                        //    _ws.Cells["AP" + _rowNumStr].Value = 0; // 公司1
                        //    _ws.Cells["AQ" + _rowNumStr].Value = 0; // 公司1實數
                        //    _ws.Cells["AR" + _rowNumStr].Value = 0; // 還款天期
                        //    _ws.Cells["AS" + _rowNumStr].Value = 0; // 到期日
                        //    _ws.Cells["AT" + _rowNumStr].Value = 0; // 公司2
                        //    _ws.Cells["AU" + _rowNumStr].Value = 0; // 公司2實數
                        //    _ws.Cells["AV" + _rowNumStr].Value = 0; // 快速還款天期
                        //    _ws.Cells["AW" + _rowNumStr].Value = 0; // 到期日
                        //    _ws.Cells["AX" + _rowNumStr].Value = item.wSettleCurrCName; // 結算貨幣
                        //    _ws.Cells["AY" + _rowNumStr].Value = item.wRemark; // 備註
                        //    _ws.Cells["AZ" + _rowNumStr].Value = item.wGameSiteName; // 場地
                        //    _ws.Cells["BA" + _rowNumStr].Value = 0; // 經手人

                        //    List<string> _numberFormatLst = new List<string> { "J", "K", "L", "M", "N", "O", "S", "T", "U", "V", "X", "Z", "AB", "AC", "AF", "AG", "AH", "AI", "AJ", "AK", "AL", "AM", "AP", "AQ", "AT", "AU" };
                        //    foreach (string _row in _numberFormatLst) {
                        //        _ws.Cells[_row + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                        //    }

                        //    if (item.wType != null) {
                        //        if (new string[] { "COMP", "CUST_EXP", "CUST_CASH" }.Contains(item.wType.ToString()) && pShowCompWinLoss == "Y") {
                        //            _ws.Cells["W" + _rowNumStr].Value = (item.wCapitalRealWinLoss_Comp == 0) ? 0 : item.wCapitalRealWinLoss_Comp / _sBase;
                        //            _ws.Cells["AA" + _rowNumStr].Value = (item.wSettleRealWinLoss_Comp == 0) ? 0 : item.wSettleRealWinLoss_Comp / _sBase;
                        //        }

                        //        if (item.wType.ToString() != "COMP") {
                        //            _ws.Cells["V" + _rowNumStr].Value = (item.wCapitalRealWinLoss == 0) ? 0 : item.wCapitalRealWinLoss / _sBase;
                        //            _ws.Cells["Z" + _rowNumStr].Value = (item.wSettleRealWinLoss == 0) ? 0 : item.wSettleRealWinLoss / _sBase;
                        //        }

                        //        if (new string[] { "CUST_EXP", "CUST_CASH" }.Contains(item.wType.ToString())) {
                        //            foreach (var charV in highlightCells) {
                        //                _ws.Cells[charV + _rowNumStr].Style.FillPattern.SetSolid(Color.Yellow);
                        //            }
                        //            _ws.Cells["AA" + _rowNumStr].Style.FillPattern.SetSolid(Color.Yellow);
                        //            _ws.Cells["AB" + _rowNumStr].Style.FillPattern.SetSolid(Color.Yellow);
                        //        }
                        //    }

                        //    _ws.Cells["AB" + _rowNumStr].Value = item.wRemark ?? "";
                        //}
                        //else if (item.wRptType == 'S') { //SubTotal
                        //    foreach (var charV in "NOPQRSTUVWXYZ") {
                        //        _ws.Cells[charV + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        //        _ws.Cells[charV + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                        //    }

                        //    _ws.Cells["AA" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        //    _ws.Cells["AA" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);

                        //    _ws.Cells["AB" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        //    _ws.Cells["AB" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);

                        //    _ws.Cells.GetSubrange("H" + _rowNum.ToString(), "M" + _rowNum.ToString()).Merged = true;
                        //    _ws.Cells["K" + _rowNumStr].Value = String.Format("{0} ({1}) {2}:", item.wIntroducerCode_Display, item.wIntroducerCName, Lang.txtSum);
                        //    _ws.Cells["K" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;

                        //    _ws.Cells["V" + _rowNumStr].Value = (item.wCapitalRealWinLoss == 0) ? 0 : (decimal)item.wCapitalRealWinLoss / _sBase;
                        //    _ws.Cells["Z" + _rowNumStr].Value = (item.wSettleRealWinLoss == 0) ? 0 : (decimal)item.wSettleRealWinLoss / _sBase;
                        //    if (pShowCompWinLoss == "Y") {
                        //        _ws.Cells["W" + _rowNumStr].Value = (item.wCapitalRealWinLoss_Comp == 0) ? 0 : (decimal)item.wCapitalRealWinLoss_Comp / _sBase;
                        //        _ws.Cells["AA" + _rowNumStr].Value = (item.wSettleRealWinLoss_Comp == 0) ? 0 : (decimal)item.wSettleRealWinLoss_Comp / _sBase;
                        //    }
                        //}
                        //else if (item.wRptType == 'Z') { //GrandTotal
                        //    _rowNumStr = _rowNum.ToString();
                        //    foreach (var charV in borderCells) {
                        //        _ws.Cells[charV + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);
                        //    }
                        //    _ws.Cells["AA" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);
                        //    _ws.Cells["AB" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);

                        //    _ws.Cells["L" + _rowNumStr].Value = Lang.global_txtAll + Lang.txtSum + ":";

                        //    _ws.Cells["V" + _rowNumStr].Value = (item.wCapitalRealWinLoss == 0) ? 0 : (decimal)item.wCapitalRealWinLoss / _sBase;
                        //    _ws.Cells["Z" + _rowNumStr].Value = (item.wSettleRealWinLoss == 0) ? 0 : (decimal)item.wSettleRealWinLoss / _sBase;
                        //    if (pShowCompWinLoss == "Y") {
                        //        _ws.Cells["W" + _rowNumStr].Value = (item.wCapitalRealWinLoss_Comp == 0) ? 0 : (decimal)item.wCapitalRealWinLoss_Comp / _sBase;
                        //        _ws.Cells["AA" + _rowNumStr].Value = (item.wSettleRealWinLoss_Comp == 0) ? 0 : (decimal)item.wSettleRealWinLoss_Comp / _sBase;
                        //    }
                        //}
                        //_ws.Cells["I" + _rowNumStr].Style.NumberFormat = _ws.Cells["J" + _rowNumStr].Style.NumberFormat = _ws.Cells["K" + _rowNumStr].Style.NumberFormat =
                        //_ws.Cells["L" + _rowNumStr].Style.NumberFormat = _ws.Cells["M" + _rowNumStr].Style.NumberFormat = _ws.Cells["N" + _rowNumStr].Style.NumberFormat =
                        //_ws.Cells["O" + _rowNumStr].Style.NumberFormat = _ws.Cells["P" + _rowNumStr].Style.NumberFormat = _ws.Cells["Q" + _rowNumStr].Style.NumberFormat =
                        //_ws.Cells["R" + _rowNumStr].Style.NumberFormat = _ws.Cells["S" + _rowNumStr].Style.NumberFormat = _ws.Cells["T" + _rowNumStr].Style.NumberFormat =
                        //_ws.Cells["U" + _rowNumStr].Style.NumberFormat = _ws.Cells["V" + _rowNumStr].Style.NumberFormat = _ws.Cells["W" + _rowNumStr].Style.NumberFormat =
                        //_ws.Cells["Y" + _rowNumStr].Style.NumberFormat = _ws.Cells["Z" + _rowNumStr].Style.NumberFormat = _ws.Cells["AA" + _rowNumStr].Style.NumberFormat =
                        //"_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        //_rowNum++;
                        //if (item.wRptType == 'S') _rowNum++;
                        //_rowNumStr = _rowNum.ToString();
                        //prevAgentCodeIn = item.wAgentCodeIn;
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