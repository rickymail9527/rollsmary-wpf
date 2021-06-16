using System;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report.Store {

    /// <summary>
    /// 24.存單()小時內没有取記錄表
    /// Export24RptChipNoMove
    /// </summary>
    public class ExRptChipNoMove : BaseExcelReport, IExcelReport {

        public ExRptChipNoMove(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentCode"] is string) pAgentCode = __valCollect["pAgentCode"].ToString();
            if (__valCollect["pHour"] is string) int.TryParse(__valCollect["pHour"].ToString(), out pHour);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            var _info = new ReportInfo();
            //if (__wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Any()) {
            //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Select(q => q.wCName).ToArray<string>());
            //}
            string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo);
            if (_companiesStr != null) {
                pCompaniesStr = _companiesStr;
            }

            string _Path = __currDirectory + "ExcelTemplate\\RptChipNoMove.xlsx";// Server.MapPath("~/ExcelTemplate/RptChipNoMove.xlsx");
            // 没有spqGetRptChipNoMove，迟点处理
            /* wcf
            try {
                List<spqGetRptChipNoMoveResult> _lst = __wcf.GetRptChipNoMove(pCompNo, pAgentCodeIn, pHour, pLineGrp);
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (spqGetRptChipNoMoveResult _rec in _lst) {
                        if (_rec.wCurDateTime != null) {
                            _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        }
                    }
                }

                __excel.LoadXlsx(_Path, XlsxOptions.None);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //存單()小時內没有取記錄表
                _ws.Cells["A1"].Value = __compGroupName + Lang.rChipNoMove;
                _ws.Cells["B2"].Value = pCompaniesStr;
                _ws.Cells["B3"].Value = pAgentCode;
                _ws.Cells["B4"].Value = pHour;
                _ws.Cells["G3"].Value += __compMainName;
                _ws.Cells["F4"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                int _startRow = 6;

                if (_lst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    int _i = 0;
                    foreach (var item in _lst) {
                        _i++;
                        _ws.Cells["A" + _rowNumStr].Value = item.wCompName;
                        _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentName;
                        _ws.Cells["D" + _rowNumStr].Value = item.wRefNo;
                        _ws.Cells["E" + _rowNumStr].Value = item.wCurDateTime.ToString("yy-MM-dd HH:mm");
                        _ws.Cells["F" + _rowNumStr].Value = item.wCashChip / 10000;
                        _ws.Cells["F" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["G" + _rowNumStr].Value = item.wRemark;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                }
                else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                Response.Write(ex.Message);
            }
             * */
            return __streamArr;
        }
    }
}