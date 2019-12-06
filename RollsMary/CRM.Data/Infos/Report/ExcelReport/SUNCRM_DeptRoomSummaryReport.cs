using CRM.Data.DataContext.ReportDataContext;
using GemBox.Spreadsheet;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public class SUNCRM_DeptRoomSummaryReport : ExcelReport, IExcelReport {
        public SUNCRM_DeptRoomSummaryReport(NameValueCollection valueCollection) : base(valueCollection) {
        }

        public Tuple<string, byte[]> Export() {
            var @params = this.ValueCollection;

            var _langCd = @params["pLangCd"];
            var _filter = new Dictionary<string, string>();
            _filter.Add("pADAccount", @params["pADAccount"]);
            _filter.Add("pRegion", @params["pRegion"]);
            _filter.Add("pIncludeLongRoom", @params["pLongRoom"]);
            _filter.Add("pHotelRID", @params["pHotelRID"]);
            _filter.Add("pStartDate", @params["pStartDate"]);
            _filter.Add("pEndDate", @params["pEndDate"]);

            var _filterXML = $"<Filter {string.Join(" ", _filter.Select(item => $"{item.Key}=\"{item.Value}\""))} />";

            var _msg = "OK";
            var _buffer = this.Export(_filterXML, _langCd, ref _msg);

            return new Tuple<string, byte[]>(_msg, _buffer);
        }

        private byte[] Export(string pFilterXML, string pLangCd, ref string pMsg) {
            var _info = new ExcelReportInfo();
            var _lst = _info.SUNCRM_GetRptDeptRoomSummary(pFilterXML, pLangCd, ref pMsg);

            if (pMsg == "OK") {
                return _lst?.Length > 0 ? this.Export(_lst, ref pMsg) : this.Export(ref pMsg);
            }

            return null;
        }

        private byte[] Export(ref string msg) {
            string templateXlsx = "SUNCRM_DeptRoomSummaryRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null) {
                msg = $"The template file {{{templateXlsx}}} doesn't find.";
            } else {
                excel.Worksheets.Remove(0);
                excel.Worksheets.Remove(0);

                return this.ExportPdfStream(excel);
            }

            return null;
        }

        private byte[] Export(SUNCRM_GetRptDeptRoomSummaryResult[] lst, ref string msg) {
            string templateXlsx = "SUNCRM_DeptRoomSummaryRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null) {
                msg = $"The template file {{{templateXlsx}}} doesn't find.";
            } else {
                var ws = excel.Worksheets[1];

                var _hotelTitle = ws.Cells["A1"].StringValue;
                var _allomentQtyTitle = ws.Cells["B2"].StringValue;
                var _bookedQtyTitle = ws.Cells["C2"].StringValue;
                var _balanceQtyTitle = ws.Cells["D2"].StringValue;
                var _pendingQtyTitle = ws.Cells["E2"].StringValue;
                var _unCompletedQtyTitle = ws.Cells["F2"].StringValue;
                var _totalQtyTitle = ws.Cells["A27"].StringValue;

                var _cellWidth = ws.Cells["B2"].Column.Width;
                var _cellHeight = ws.Cells["B2"].Row.Height;
                var _hotelTitleColor = SpreadsheetColor.FromArgb(0xEF, 0xF9, 0xFF);
                var _titleColor1 = SpreadsheetColor.FromArgb(0xEF, 0xF9, 0xFF);
                var _titleColor2 = SpreadsheetColor.FromArgb(0xD5, 0xEF, 0xFF);
                var _cellColor1 = SpreadsheetColor.FromArgb(0xF3, 0xF3, 0xF3);
                var _cellColor2 = SpreadsheetColor.FromArgb(0xFF, 0xFF, 0xFF);

                var _dayFormat = new string[] {
                    ws.Cells["B1"].StringValue,
                    ws.Cells["G1"].StringValue,
                    ws.Cells["L1"].StringValue,
                    ws.Cells["Q1"].StringValue,
                    ws.Cells["V1"].StringValue,
                    ws.Cells["AA1"].StringValue,
                    ws.Cells["AF1"].StringValue
                };

                excel.Worksheets.Remove(1);
                excel.Worksheets.Remove(1);

                ws = excel.Worksheets[0];

                var _startDate = lst.Where(item => item.wDate > DateTime.MinValue).Min(item => item.wDate);
                var _endDate = lst.Where(item => item.wDate > DateTime.MinValue).Max(item => item.wDate);
                var _hotelQty = lst.Count(item => item.wDate == DateTime.MinValue);

                var _row = 0;
                var _column = 0;

                // 酒店名稱
                ws.Rows[_row].Cells[_column].Value = _hotelTitle;
                ws.Rows[_row].Cells[_column].Column.Width = _cellWidth * 5;
                ws.Rows[_row].Cells[_column].Row.Height = _cellHeight;
                ws.Rows[_row + 1].Cells[_column].Row.Height = _cellHeight;
                ws.Rows[_row].Cells[_column].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                ws.Rows[_row].Cells[_column].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                ws.Rows[_row].Cells[_column].Style.FillPattern.SetSolid(_hotelTitleColor);
                ws.Cells.GetSubrangeAbsolute(_row, 0, _row + 1, 0).Merged = true;

                _column = 1;
                var _color = _titleColor1;

                for (var _day = _startDate; _day <= _endDate; _day = _day.AddDays(1)) {
                    _color = _color == _titleColor1 ? _titleColor2 : _titleColor1;

                    ws.Rows[_row].Cells[_column].Value = _day.ToString(_dayFormat[(int)_day.DayOfWeek]);
                    ws.Rows[_row].Cells[_column].Row.Height = _cellHeight;
                    ws.Rows[_row].Cells[_column].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Rows[_row].Cells[_column].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    ws.Rows[_row].Cells[_column].Style.FillPattern.SetSolid(_color);
                    ws.Cells.GetSubrangeAbsolute(_row, _column, _row, _column + 4).Merged = true;

                    ws.Rows[_row + 1].Cells[_column].Value = _allomentQtyTitle;
                    ws.Rows[_row + 1].Cells[_column].Column.Width = _cellWidth;
                    ws.Rows[_row + 1].Cells[_column].Row.Height = _cellHeight;
                    ws.Rows[_row + 1].Cells[_column].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Rows[_row + 1].Cells[_column].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    ws.Rows[_row + 1].Cells[_column].Style.FillPattern.SetSolid(_color);

                    ws.Rows[_row + 1].Cells[_column + 1].Value = _bookedQtyTitle;
                    ws.Rows[_row + 1].Cells[_column + 1].Column.Width = _cellWidth;
                    ws.Rows[_row + 1].Cells[_column + 1].Row.Height = _cellHeight;
                    ws.Rows[_row + 1].Cells[_column + 1].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Rows[_row + 1].Cells[_column + 1].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    ws.Rows[_row + 1].Cells[_column + 1].Style.FillPattern.SetSolid(_color);

                    ws.Rows[_row + 1].Cells[_column + 2].Value = _balanceQtyTitle;
                    ws.Rows[_row + 1].Cells[_column + 2].Column.Width = _cellWidth;
                    ws.Rows[_row + 1].Cells[_column + 2].Row.Height = _cellHeight;
                    ws.Rows[_row + 1].Cells[_column + 2].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Rows[_row + 1].Cells[_column + 2].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    ws.Rows[_row + 1].Cells[_column + 2].Style.FillPattern.SetSolid(_color);

                    ws.Rows[_row + 1].Cells[_column + 3].Value = _pendingQtyTitle;
                    ws.Rows[_row + 1].Cells[_column + 3].Column.Width = _cellWidth;
                    ws.Rows[_row + 1].Cells[_column + 3].Row.Height = _cellHeight;
                    ws.Rows[_row + 1].Cells[_column + 3].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Rows[_row + 1].Cells[_column + 3].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    ws.Rows[_row + 1].Cells[_column + 3].Style.FillPattern.SetSolid(_color);

                    ws.Rows[_row + 1].Cells[_column + 4].Value = _unCompletedQtyTitle;
                    ws.Rows[_row + 1].Cells[_column + 4].Column.Width = (int)Math.Ceiling(_cellWidth * 1.2);
                    ws.Rows[_row + 1].Cells[_column + 4].Row.Height = _cellHeight;
                    ws.Rows[_row + 1].Cells[_column + 4].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Rows[_row + 1].Cells[_column + 4].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    ws.Rows[_row + 1].Cells[_column + 4].Style.FillPattern.SetSolid(_color);

                    _column += 5;
                }

                _row = 2;
                _column = 0;

                foreach (var item in lst.Where(item => item.wDate == DateTime.MinValue).OrderBy(item => item.wSeqNo)) {
                    ws.Rows[_row].Cells[_column].Value = $"{item.wCode} - {item.wName}";
                    ws.Rows[_row].Cells[_column].Row.Height = _cellHeight;
                    ws.Rows[_row].Cells[_column].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Rows[_row].Cells[_column].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    ws.Rows[_row].Cells[_column].Style.FillPattern.SetSolid(_hotelTitleColor);

                    _row++;
                }

                _column = 1;
                _color = _cellColor2;

                for (var _day = _startDate; _day <= _endDate; _day = _day.AddDays(1)) {

                    _row = 2;
                    _color = _color == _cellColor2 ? _cellColor1 : _cellColor2;

                    foreach (var item in lst.Where(item => item.wDate == _day).OrderBy(item => item.wSeqNo)) {
                        ws.Rows[_row].Cells[_column].Value = item.wAllotmentQty;
                        ws.Rows[_row].Cells[_column].Row.Height = _cellHeight;
                        ws.Rows[_row].Cells[_column].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Rows[_row].Cells[_column].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Rows[_row].Cells[_column].Style.FillPattern.SetSolid(_color);

                        ws.Rows[_row].Cells[_column + 1].Value = item.wBookedQty;
                        ws.Rows[_row].Cells[_column + 1].Row.Height = _cellHeight;
                        ws.Rows[_row].Cells[_column + 1].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Rows[_row].Cells[_column + 1].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Rows[_row].Cells[_column + 1].Style.FillPattern.SetSolid(_color);

                        ws.Rows[_row].Cells[_column + 2].Value = item.wBalanceQty;
                        ws.Rows[_row].Cells[_column + 2].Row.Height = _cellHeight;
                        ws.Rows[_row].Cells[_column + 2].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Rows[_row].Cells[_column + 2].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Rows[_row].Cells[_column + 2].Style.FillPattern.SetSolid(_color);

                        ws.Rows[_row].Cells[_column + 3].Value = item.wPendingQty;
                        ws.Rows[_row].Cells[_column + 3].Row.Height = _cellHeight;
                        ws.Rows[_row].Cells[_column + 3].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Rows[_row].Cells[_column + 3].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Rows[_row].Cells[_column + 3].Style.FillPattern.SetSolid(_color);

                        ws.Rows[_row].Cells[_column + 4].Value = item.wUnCompletedQty;
                        ws.Rows[_row].Cells[_column + 4].Row.Height = _cellHeight;
                        ws.Rows[_row].Cells[_column + 4].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Rows[_row].Cells[_column + 4].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Rows[_row].Cells[_column + 4].Style.FillPattern.SetSolid(_color);

                        _row++;
                    }

                    _column += 5;
                }

                // 總數量
                _row = _hotelQty + 3;
                _column = 0;

                ws.Rows[_row].Cells[_column].Value = _totalQtyTitle;
                ws.Rows[_row].Cells[_column].Row.Height = _cellHeight;
                ws.Rows[_row].Cells[_column].Style.Font.Weight = ExcelFont.BoldWeight;
                ws.Rows[_row].Cells[_column].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                ws.Rows[_row].Cells[_column].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                ws.Rows[_row].Cells[_column].Style.FillPattern.SetSolid(_hotelTitleColor);
                ws.Rows[_row - 1].Cells[_column].Style.FillPattern.SetSolid(_hotelTitleColor);

                _column = 1;
                _color = _cellColor2;

                for (var _day = _startDate; _day <= _endDate; _day = _day.AddDays(1)) {
                    _color = _color == _cellColor2 ? _cellColor1 : _cellColor2;

                    var _lst = lst.Where(item => item.wDate == _day).ToArray();

                    ws.Rows[_row].Cells[_column].Value = _lst.Sum(item => item.wAllotmentQty);
                    ws.Rows[_row].Cells[_column].Row.Height = _cellHeight;
                    ws.Rows[_row].Cells[_column].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Rows[_row].Cells[_column].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    ws.Rows[_row].Cells[_column].Style.FillPattern.SetSolid(_color);
                    ws.Rows[_row - 1].Cells[_column].Style.FillPattern.SetSolid(_color);

                    ws.Rows[_row].Cells[_column + 1].Value = _lst.Sum(item => item.wBookedQty);
                    ws.Rows[_row].Cells[_column + 1].Row.Height = _cellHeight;
                    ws.Rows[_row].Cells[_column + 1].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Rows[_row].Cells[_column + 1].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    ws.Rows[_row].Cells[_column + 1].Style.FillPattern.SetSolid(_color);
                    ws.Rows[_row - 1].Cells[_column + 1].Style.FillPattern.SetSolid(_color);

                    ws.Rows[_row].Cells[_column + 2].Value = _lst.Sum(item => item.wBalanceQty);
                    ws.Rows[_row].Cells[_column + 2].Row.Height = _cellHeight;
                    ws.Rows[_row].Cells[_column + 2].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Rows[_row].Cells[_column + 2].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    ws.Rows[_row].Cells[_column + 2].Style.FillPattern.SetSolid(_color);
                    ws.Rows[_row - 1].Cells[_column + 2].Style.FillPattern.SetSolid(_color);

                    ws.Rows[_row].Cells[_column + 3].Value = _lst.Sum(item => item.wPendingQty);
                    ws.Rows[_row].Cells[_column + 3].Row.Height = _cellHeight;
                    ws.Rows[_row].Cells[_column + 3].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Rows[_row].Cells[_column + 3].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    ws.Rows[_row].Cells[_column + 3].Style.FillPattern.SetSolid(_color);
                    ws.Rows[_row - 1].Cells[_column + 3].Style.FillPattern.SetSolid(_color);

                    ws.Rows[_row].Cells[_column + 4].Value = _lst.Sum(item => item.wUnCompletedQty);
                    ws.Rows[_row].Cells[_column + 4].Row.Height = _cellHeight;
                    ws.Rows[_row].Cells[_column + 4].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Rows[_row].Cells[_column + 4].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    ws.Rows[_row].Cells[_column + 4].Style.FillPattern.SetSolid(_color);
                    ws.Rows[_row - 1].Cells[_column + 4].Style.FillPattern.SetSolid(_color);

                    _column += 5;
                }

                return this.ExportPdfStream(excel);
            }

            return null;
        }
    }
}
