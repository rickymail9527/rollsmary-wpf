using System;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 60. 上/下數 > 場面管理
    ///  Export60RptAgentWinLoss
    /// </summary>
    public class ExRptAgentWinLoss : BaseExcelReport, IExcelReport {

        public ExRptAgentWinLoss(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            DateTime? pDate = null;
            string pLocation = "";
            string pLocationName = "";
            int _sBase = 10000;
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pDate"] is string) pDate = Utils.StringToDateTime(__valCollect["pDate"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\AtRptCustWinLossTemp2.xlsx"; //  Server.MapPath("~/ExcelTemplate/AtRptCustWinLossTemp2.xlsx");
            ReportInfo _info = new ReportInfo();
            try {
                //*wcf start
                //if (_info.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (q.wLocation == pLocation)).Any())
                //{
                //    pCompaniesStr = string.Join(",", _info.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (q.wLocation == pLocation)).Select(q => q.wCName).ToArray<string>());
                //}                
                pCompaniesStr = _info.GetRptFnCompaniesStr(pLocation, String.Empty, pCompNo);

                var _lst = _info.GetRptVwCustWinLossTranDisplay(pLocation, pLocationGrp, pCompNo, pCageCodeIn, pLineGrp, pDate)
                                                        .OrderByDescending(q => q.wStatus).ThenBy(q => q.wStartTime).ThenBy(q => q.wSort1).ThenBy(q => q.wSort2).ThenBy(q => q.wSort3).ToList();
                if (!__isMacauTime && _lst.Count > 0) {
                    foreach (var _rec in _lst) {
                        if (_rec.wStartTime != null) {
                            _rec.wStartTime = ((DateTime)_rec.wStartTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wStartTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wStartTime)) ? 1 : 0);
                        }
                        if (_rec.wEndTime != null) {
                            _rec.wEndTime = ((DateTime)_rec.wEndTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wEndTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wEndTime)) ? 1 : 0);
                        }
                    }
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //上下數報表
                _ws.Cells["A1"].Value = __compGroupName + Lang.txtRptDailyAgentWinLoss;
                _ws.Cells["E2"].Value = _info.GetCurrencyCode(pLocation);
                _ws.Cells["B2"].Value = pLocationName;

                _ws.Cells["B3"].Value = pCompaniesStr;
                _ws.Cells["B4"].Value = ((pDate == null) ? "" : pDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["H4"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["F4"].Value = Lang.txtPrintLocation + ":" + __compMainName;
                int _startRow = 6;

                if (_lst.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    char[] _ALChars = "GH".ToCharArray();

                    int _i = 0;
                    foreach (var item in _lst) {
                        _i++;
                        _ws.Cells["A" + _rowNumStr].Value = (item.wStartTime == null) ? "" : ((DateTime)item.wStartTime).ToString("HH:mm");
                        _ws.Cells["B" + _rowNumStr].Value = item.wRoomCName ?? "";
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["D" + _rowNumStr].Value = item.wAgentCName;
                        _ws.Cells["E" + _rowNumStr].Value = item.wCapitalRemark ?? "";
                        _ws.Cells["F" + _rowNumStr].Value = item.wLeaveRemark ?? "";
                        _ws.Cells["G" + _rowNumStr].Value = (item.wWinLoss >= 0) ? item.wWinLoss / _sBase : 0;
                        _ws.Cells["G" + _rowNumStr].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["H" + _rowNumStr].Value = (item.wWinLoss < 0) ? (item.wWinLoss * -1) / _sBase : 0;
                        _ws.Cells["H" + _rowNumStr].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["I" + _rowNumStr].Value = (item.wEndTime == null) ? "" : ((DateTime)item.wEndTime).ToString("HH:mm");
                        _ws.Cells["J" + _rowNumStr].Value = item.wUpdByCName;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    int _endRow = _rowNum;
                    if (_endRow > 0) {
                        CellRange crr = _ws.Rows[_endRow - 1].Cells;
                        crr["F"].Value = Lang.txtSum + ":";
                        crr["F"].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        foreach (char _c in _ALChars) {
                            crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _endRow - 1);
                            crr[_c.ToString()].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                            crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        }
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                //end wcf*/
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
                //  Response.Write(ex.Message);
            }

            return ExportExcelStream(__excel);
        }
    }
}