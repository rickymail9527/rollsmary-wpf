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
    ///82. 海外系統-->公司上/下數報表V2
    ///Export82RptForeignCompWLReport
    /// </summary>
    public class ExRptForeignCompWLReportV2 : BaseExcelReport, IExcelReport {

        public ExRptForeignCompWLReportV2(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] Export(bool pCompOrCust = false) {
            DateTime? pFDate = null;
            DateTime? pTDate = null;
            string pShowCompWinLoss = "Y";
            string pShowType = "";
            Int64 pForeignCompRID = 0;
            int _sBase = 10000;
            string pIncludeInfo = "";
            string pShowCustWinLoss = "N";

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
                if (pForeignCompRID == 0)//舊版是沒有顯示場地的，這裡先顯示
                    pCompaniesStr = Lang.global_txtAll;
                else {
                    pCompaniesStr = rptInfo.GetForeignGameSite(pForeignCompRID).wGameSiteCName;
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
                _ws.Cells["B2"].Value = pCompaniesStr;//舊版是沒有顯示場地的，這裡先顯示
                _ws.Cells["B3"].Value = Lang.txtFr + ((pFDate == null) ? "" : pFDate.Value.ToString(ConstantString.STR_DATE)) + Lang.global_txtTo + ((pTDate == null) ? "" : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["R3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["V3"].Value = __compMainName;
                _ws.Cells["K3"].Value = pIncludeInfo;
                int _startRow = 5;
                if (_lst.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (var item in _lst) {
                        if (item.wRptType == 'B') {//Construct Header
                            _ws.Cells.GetSubrange("A" + _rowNum.ToString(), "BA" + _rowNum.ToString()).Merged = true;
                            _ws.Cells["A" + _rowNum.ToString()].Style.FillPattern.SetSolid(Color.LightGray);
                            _ws.Cells["A" + _rowNum.ToString()].Value = String.Format(DbLang.wIntroducer + ": {0} ({1}) - {2}", item.wAgentCode_Display, item.wAgentCName, item.wGameSiteName);
                        }
                        else
                        if (item.wRptType == 'D') {
                            _ws.Cells["A" + _rowNumStr].Value = (item.wEndDate == null) ? "" : ((DateTime)item.wEndDate).ToString(ConstantString.STR_DATE);
                            _ws.Cells["B" + _rowNumStr].Value = (item.wStartDateTime == null) ? "" : ((DateTime)item.wStartDateTime).ToString("yy-MM-dd HH:mm");
                            _ws.Cells["C" + _rowNumStr].Value = item.wForeignTourNo;
                            _ws.Cells["D" + _rowNumStr].Value = item.wRefNo;
                            _ws.Cells["E" + _rowNumStr].Value = item.wAgentCode_Display;
                            _ws.Cells["F" + _rowNumStr].Value = item.wAgentCName;
                            _ws.Cells["G" + _rowNumStr].Value = item.wCustCName;
                            _ws.Cells["H" + _rowNumStr].Value = item.wCapitalType;
                            _ws.Cells["I" + _rowNumStr].Value = String.Format("{0}({1})", item.wCapitalCurrCodeCName, item.wCapitalCurrCode);

                            _ws.Cells["J" + _rowNumStr].Value = item.wTotalCapital / _sBase;
                            _ws.Cells["K" + _rowNumStr].Value = item.wWinLoss / _sBase;
                            _ws.Cells["L" + _rowNumStr].Value = item.wRolling_Cash / _sBase;
                            _ws.Cells["M" + _rowNumStr].Value = item.wRolling_MCash / _sBase;
                            _ws.Cells["N" + _rowNumStr].Value = item.wRolling_IOU / _sBase;
                            _ws.Cells["O" + _rowNumStr].Value = item.wTotalRolling / _sBase;

                            _ws.Cells["P" + _rowNumStr].Value = item.wCommRate_Cash / 100;
                            _ws.Cells["Q" + _rowNumStr].Value = item.wCommRate_MCash / 100;
                            _ws.Cells["R" + _rowNumStr].Value = item.wCommRate_IOU / 100;

                            _ws.Cells["S" + _rowNumStr].Value = item.wCapitalComm_Cash / _sBase;
                            _ws.Cells["T" + _rowNumStr].Value = item.wCapitalComm_MCash / _sBase;
                            _ws.Cells["U" + _rowNumStr].Value = item.wCapitalComm_IOU / _sBase;
                            _ws.Cells["V" + _rowNumStr].Value = item.wCapitalCommission / _sBase;

                            _ws.Cells["W" + _rowNumStr].Value = item.wQuickRepayCommRebateRate / 100;
                            _ws.Cells["X" + _rowNumStr].Value = item.wCapitalQuickRepayCommRebate / _sBase;
                            _ws.Cells["Y" + _rowNumStr].Value = item.wForeignCashRollQuickRepayRebateRate / 100;
                            _ws.Cells["Z" + _rowNumStr].Value = item.wCapitalFCashRollQuickRepayRebate / _sBase;


                            _ws.Cells["AA" + _rowNumStr].Value = item.wDiscountRebateRate / 100;
                            _ws.Cells["AB" + _rowNumStr].Value = item.wCapitalDiscountRebate / _sBase;
                            _ws.Cells["AC" + _rowNumStr].Value = item.wCapitalAirTicketRebate / _sBase;
                            _ws.Cells["AD" + _rowNumStr].Value = item.wRatio / 100;
                            _ws.Cells["AE" + _rowNumStr].Value = item.wDrinkRate / 100;
                            _ws.Cells["AF" + _rowNumStr].Value = item.wCapitalDrink / _sBase;
                            _ws.Cells["AG" + _rowNumStr].Value = item.wCapitalExpRebate / _sBase;
                            _ws.Cells["AH" + _rowNumStr].Value = item.wTotalExp / _sBase;
                            _ws.Cells["AI" + _rowNumStr].Value = item.wOverExp / _sBase;
                            _ws.Cells["AJ" + _rowNumStr].Value = item.wCapitalCash / _sBase;
                            _ws.Cells["AK" + _rowNumStr].Value = item.wCapitalPettyCash / _sBase;
                            _ws.Cells["AL" + _rowNumStr].Value = item.wCapitalRedEnv / _sBase;
                            _ws.Cells["AM" + _rowNumStr].Value = item.wCapitalTips / _sBase;
                            _ws.Cells["AN" + _rowNumStr].Value = item.wFxRate;
                            _ws.Cells["AO" + _rowNumStr].Value = item.wDateFxRate;
                            _ws.Cells["AP" + _rowNumStr].Value = item.wCompWinLoss / _sBase;
                            _ws.Cells["AQ" + _rowNumStr].Value = item.wSettleCompWinLoss / _sBase;
                            _ws.Cells["AR" + _rowNumStr].Value = item.wCreditDay;
                            _ws.Cells["AS" + _rowNumStr].Value = (item.wCreditExpireDate == null) ? "" : ((DateTime)item.wCreditExpireDate).ToString(ConstantString.STR_DATE);
                            _ws.Cells["AT" + _rowNumStr].Value = item.wCompWinLoss2 / _sBase;
                            _ws.Cells["AU" + _rowNumStr].Value = item.wSettleCompWinLoss2 / _sBase;
                            _ws.Cells["AV" + _rowNumStr].Value = item.wQuickRepayDay;
                            _ws.Cells["AW" + _rowNumStr].Value = (item.wQuickRepayExpireDate == null) ? "" : ((DateTime)item.wQuickRepayExpireDate).ToString(ConstantString.STR_DATE);
                            _ws.Cells["AX" + _rowNumStr].Value = String.Format("{0}({1})", item.wSettleCurrCodeCName, item.wSettleCurrCode);
                            _ws.Cells["AY" + _rowNumStr].Value = item.wRemark;
                            _ws.Cells["AZ" + _rowNumStr].Value = item.wGameSiteName;
                            _ws.Cells["BA" + _rowNumStr].Value = item.wUpdByName;


                            List<string> _numberFormatLst = new List<string> { "J", "K", "L", "M", "N", "O", "S", "T", "U", "V", "X", "Z", "AB", "AC", "AF", "AG", "AH", "AI", "AJ", "AK", "AL", "AM", "AP", "AQ", "AT", "AU" };
                            foreach (string _row in _numberFormatLst) {
                                _ws.Cells[_row + _rowNumStr].Style.NumberFormat = "$#,##0.0000;-$#,##0.0000";
                            }

                            List<string> _percentFormatList = new List<string> { "P", "Q", "R", "W", "Y", "AA", "AD", "AE" };
                            foreach (string _row in _percentFormatList) {
                                _ws.Cells[_row + _rowNumStr].Style.NumberFormat = "###,#0.0%";
                            }
                        }

                        _rowNum++;
                        //if (item.wRptType == 'S') _rowNum++;
                        _rowNumStr = _rowNum.ToString();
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
            return Export(true);
        }
    }
}