using CRM.Data.DataContext.ReportDataContext;
using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public class DeptRequestRoomSummaryReport : ExcelReport, IExcelReport {
        public DeptRequestRoomSummaryReport(NameValueCollection valueCollection) : base(valueCollection) {
        }

        public Tuple<string, byte[]> Export() {
            var @params = this.ValueCollection;

            var _eventRid = @params["pEventRid"];
            var _lang = @params["pLangCode"];

            var _msg = "OK";
            var _buffer = this.Export(_eventRid.TryParse(default(long?)), _lang, ref _msg);

            return new Tuple<string, byte[]>(_msg, _buffer);
        }

        private byte[] Export(long? pEventRid, string pLangCd, ref string pMsg) {
            var _info = new ExcelReportInfo();
            var _lst = _info.GetRptDeptRequestRoomSummary(pEventRid, pLangCd, ref pMsg);

            if (pMsg == "OK" && _lst?.Length > 0) {
                return this.Export(_lst, ref pMsg);
            }

            return null;
        }

        private byte[] Export(GetRptDeptRequestRoomSummaryResult[] lst, ref string msg) {
            string templateXlsx = "DeptRequestRoomSummaryRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null)
                msg = $"The template file {{{templateXlsx}}} doesn't find.";
            else {
                var ws = excel.Worksheets[0];
                ws.Cells["B2"].Value = lst[0].wEventName;
                ws.Cells["B3"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");

                var _color = new[] { SpreadsheetColor.FromArgb(255, 242, 204), SpreadsheetColor.FromArgb(255, 255, 255) };

                var _row = 4;
                var _groupIndex = 0;
                foreach (var group in lst.GroupBy(item => new { item.wHotelRid, item.wHotelName }).OrderBy(group => group.Key.wHotelName)) {

                    var _bgcolor = _color[(_groupIndex++) % 2];
                    var _fontColor = SpreadsheetColor.FromArgb(0, 0, 0);

                    foreach (var item in group.OrderBy(item => item.wDate)) {
                        _row++;

                        // 日期
                        ws.Cells[_row, 0].Value = item.wDate.ToString("yyyy-MM-dd");
                        ws.Cells[_row, 0].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _bgcolor, _fontColor);

                        // 酒店
                        ws.Cells[_row, 1].Value = item.wHotelName;
                        ws.Cells[_row, 1].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _bgcolor, _fontColor);

                        // 大床
                        ws.Cells[_row, 2].Value = item.wTotalBigBedQty;
                        ws.Cells[_row, 2].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _bgcolor, _fontColor);

                        // 雙床
                        ws.Cells[_row, 3].Value = item.wTotalTwinBedQty;
                        ws.Cells[_row, 3].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _bgcolor, _fontColor);

                        // 套房1
                        ws.Cells[_row, 4].Value = item.wTotalSuiteRoom1Qty;
                        ws.Cells[_row, 4].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _bgcolor, _fontColor);

                        // 套房2
                        ws.Cells[_row, 5].Value = item.wTotalSuiteRoom2Qty;
                        ws.Cells[_row, 5].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _bgcolor, _fontColor);

                        // 套房3
                        ws.Cells[_row, 6].Value = item.wTotalSuiteRoom3Qty;
                        ws.Cells[_row, 6].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _bgcolor, _fontColor);

                        // 房間數量
                        ws.Cells[_row, 7].Value = item.wTotalRoomQty;
                        ws.Cells[_row, 7].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _bgcolor, _fontColor);
                    }
                }

                return ExportExcelStream(excel);
            }

            return null;
        }
    }
}
