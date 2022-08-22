using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.Infos.Report.Rolling {

    /// <summary>
    /// 32. 查數易 -> 轉碼 -> 報表
    /// Export32RptRollChkSum
    /// </summary>
    public class ExRptRollChkSum : BaseExcelReport, IExcelReport {

        public ExRptRollChkSum(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            __showReturn = pShowReturn;
            ReportInfo _info = new ReportInfo();
            List<GetRollChkSumResult> _dataList = new List<GetRollChkSumResult>();
            try {
                _dataList = _info.GetRollChkSum(pAgentCodeIn, pYearMth).ToList();
            }
            catch (Exception) {
                //SysUtil.WriteEvtLog("error", "ExcelReport-rRollChkSum", ex);
            }
            string _templatePath = __currDirectory + "ExcelTemplate\\RptRollChkSum.xlsx";// Server.MapPath("~/ExcelTemplate/RptRollChkSum.xlsx");
            char[] _ALChars = "BCDEFG".ToCharArray();

            __excel = ExcelFile.Load(_templatePath);
            ExcelWorksheet _ws = __excel.Worksheets[0];
            //轉碼數總計報表
            _ws.Cells["A1"].Value = __compGroupName + Lang.txtRptRollChkSum;
            _ws.Cells["E2"].Value += __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ") + " (" + __compMainName + ")";

            int _startRow = 4;

            if (_dataList.Count() > 0) {
                int _rowNum = _startRow;
                string _rowNumStr = _rowNum.ToString();

                int _i = 0;
                foreach (var item in _dataList) {
                    _i++;
                    if (_i == 1) {
                        _ws.Cells["B2"].Value = item.wAgentCode + " (" + item.wAgentCName + ")";
                    }
                    _ws.Cells["A" + _rowNumStr].Value = item.wCompName;
                    _ws.Cells["B" + _rowNumStr].Value = item.wTotRollAmt / 10000;
                    _ws.Cells["C" + _rowNumStr].Value = item.wCashRollC / 10000;
                    _ws.Cells["D" + _rowNumStr].Value = item.wCashRollS / 10000;
                    _ws.Cells["E" + _rowNumStr].Value = item.wIOURoll / 10000;
                    _ws.Cells["F" + _rowNumStr].Value = item.wCIOURoll / 10000;
                    _ws.Cells["G" + _rowNumStr].Value = item.wMIOURoll / 10000;

                    foreach (char _c in _ALChars) {
                        _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                    }

                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                }

                int _endRow = _rowNum;
                if (_endRow > 0) {
                    CellRange crr = _ws.Rows[_endRow - 1].Cells;
                    crr["A"].Value = Lang.txtSum + ":";
                    foreach (char _c in _ALChars) {
                        crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _endRow - 1);
                        crr[_c.ToString()].Style.NumberFormat = "#,##0;-#,##0";
                        crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    }
                }
            }
            else {
                _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }

            return ExportExcelStream(__excel);
            //return __streamArr;
        }
    }
}