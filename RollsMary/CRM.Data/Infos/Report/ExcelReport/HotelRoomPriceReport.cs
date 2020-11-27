using CRM.Data.DataContext.ReportDataContext;
using GemBox.Spreadsheet;
using RollsMary.Share.CRM.Utils;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public class HotelRoomPriceReport : ExcelReport, IExcelReport {
        public HotelRoomPriceReport(NameValueCollection valueCollection) : base(valueCollection) {

        }

        public Tuple<string, byte[]> Export() {
            var @params = this.ValueCollection;
            var _filter = new Dictionary<string, string>();
            _filter.Add("wStartDate", @params["pFDate"]);
            _filter.Add("wEndDate", @params["pTDate"]);
            _filter.Add("wHotel", @params["pHotel"]);

            var _filterXML = $"<Filter {string.Join(" ", _filter.Select(item => $"{item.Key}=\"{item.Value}\""))} />";

            var _msg = "OK";
            var _buffer = this.Export(_filterXML, @params["pLangCode"], ref _msg);

            return new Tuple<string, byte[]>(_msg, _buffer);

        }

        private byte[] Export(string pFilterXML, string pLangCd, ref string pMsg) {
            var _info = new ExcelReportInfo();
            var _lst = _info.GetRptHotelRoomPrice(pFilterXML, pLangCd, ref pMsg);

            if (pMsg == "OK" && _lst?.Length > 0) {
                return this.Export(_lst, ref pMsg);
            }

            return null;
        }

        private byte[] Export(GetRptHotelRoomPriceResult[] lst, ref string msg) {
            string templateXlsx = "HotelRoomPriceRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null) {
                msg = $"The template file {{{templateXlsx}}} doesn't find.";
            } else {
                var ws = excel.Worksheets[0];

                var _hotelRoomTitle = ws.Cells["A4"].StringValue;
                var _normalDayTitle = ws.Cells["C4"].StringValue;
                var _specialDayTitle = ws.Cells["E4"].StringValue;
                var _friSatTitle = ws.Cells["G4"].StringValue;
                var _priceTitle = ws.Cells["C5"].StringValue;
                var _costTitle = ws.Cells["D5"].StringValue;


                var _hotelFontColor = SpreadsheetColor.FromArgb(255, 0, 0);
                var _roomFontColor = SpreadsheetColor.FromArgb(0, 112, 192);
                var _specialBgColor = SpreadsheetColor.FromArgb(255, 80, 80);
                var _friSatBgColor = SpreadsheetColor.FromArgb(255, 255, 0);
                var _borderColor = SpreadsheetColor.FromArgb(0, 0, 0);

                excel.Worksheets.Remove(0);

                foreach (var hotel in lst.GroupBy(item => new { item.wHotelName })) {
                    ws = excel.Worksheets.Add(hotel.Key.wHotelName);

                    ws.Columns[0].SetWidth(200, LengthUnit.Pixel);
                    ws.DefaultRowHeight = 20 * 20;

                    ws.Cells.GetSubrange("A1", "B3").Merged = true;
                    ws.Cells["A1"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Cells["A1"].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                    ws.Cells["A1"].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                    ws.Cells["A1"].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Medium);
                    ws.Cells["A1"].Style.Font.Size = 20 * 20;
                    ws.Cells["A1"].Style.Font.Color = _hotelFontColor;
                    ws.Cells["A1"].Value = hotel.Key.wHotelName;

                    ws.Cells.GetSubrange("A4", "B4").Merged = true;
                    ws.Cells["A4"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Cells["A4"].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                    ws.Cells["A4"].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);
                    ws.Cells["A4"].Style.Font.Size = 14 * 20;
                    ws.Cells["A4"].Value = _hotelRoomTitle;

                    ws.Cells.GetSubrange("A5", "B5").Merged = true;
                    ws.Cells["A5"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Cells["A5"].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                    ws.Cells["A5"].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);
                    ws.Cells["A5"].Style.Font.Size = 14 * 20;

                    var _rowIndex = 4;
                    var _columnIndex = 2;
                    foreach (var date in hotel.GroupBy(item => new { item.wRoomCode, item.wRoomName }).First().OrderBy(item => item.wDate)) {
                        ws.Columns[_columnIndex].SetWidth(128, LengthUnit.Pixel);
                        ws.Columns[_columnIndex + 1].SetWidth(128, LengthUnit.Pixel);
                        ws.Cells.GetSubrangeAbsolute(0, _columnIndex, 0, _columnIndex + 1).Merged = true;
                        ws.Cells.GetSubrangeAbsolute(1, _columnIndex, 1, _columnIndex + 1).Merged = true;
                        ws.Cells.GetSubrangeAbsolute(2, _columnIndex, 2, _columnIndex + 1).Merged = true;
                        ws.Cells.GetSubrangeAbsolute(3, _columnIndex, 3, _columnIndex + 1).Merged = true;

                        ws.Cells[0, _columnIndex].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells[0, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Thin);
                        ws.Cells[0, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);
                        ws.Cells[0, _columnIndex].Style.Font.Size = 12 * 20;
                        ws.Cells[0, _columnIndex].Value = date.wDateString;

                        ws.Cells[1, _columnIndex].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells[1, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Thin);
                        ws.Cells[1, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);
                        ws.Cells[1, _columnIndex].Style.Font.Size = 12 * 20;
                        ws.Cells[1, _columnIndex].Value = date.wWeekday;

                        ws.Cells[2, _columnIndex].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Thin);
                        ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Medium);
                        ws.Cells[2, _columnIndex].Style.Font.Size = 12 * 20;
                        ws.Cells[2, _columnIndex].Value = ChineseCalendar.GetLunarDay(date.wDate.Value);

                        ws.Cells[3, _columnIndex].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells[3, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                        ws.Cells[3, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);
                        ws.Cells[3, _columnIndex].Style.Font.Size = 12 * 20;
                        ws.Cells[3, _columnIndex].Value = date.wIsSpecial == "Y" ? _specialDayTitle : (date.wDate.Value.DayOfWeek == DayOfWeek.Friday || date.wDate.Value.DayOfWeek == DayOfWeek.Saturday ? _friSatTitle : _normalDayTitle);

                        ws.Cells[4, _columnIndex].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells[4, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Thin);
                        ws.Cells[4, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);
                        ws.Cells[4, _columnIndex].Style.Font.Size = 12 * 20;
                        ws.Cells[4, _columnIndex].Value = _priceTitle;

                        ws.Cells[4, _columnIndex + 1].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells[4, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                        ws.Cells[4, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);
                        ws.Cells[4, _columnIndex + 1].Style.Font.Size = 12 * 20;
                        ws.Cells[4, _columnIndex + 1].Value = _costTitle;

                        if (date.wIsSpecial == "Y" || date.wDate.Value.DayOfWeek == DayOfWeek.Friday || date.wDate.Value.DayOfWeek == DayOfWeek.Saturday) {
                            ws.Cells[3, _columnIndex].Style.FillPattern.SetSolid(date.wIsSpecial == "Y" ? _specialBgColor : _friSatBgColor);
                            ws.Cells[4, _columnIndex].Style.FillPattern.SetSolid(date.wIsSpecial == "Y" ? _specialBgColor : _friSatBgColor);
                            ws.Cells[4, _columnIndex + 1].Style.FillPattern.SetSolid(date.wIsSpecial == "Y" ? _specialBgColor : _friSatBgColor);
                        }

                        _columnIndex += 2;
                    }

                    ws.Cells[0, _columnIndex - 1].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                    ws.Cells[1, _columnIndex - 1].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                    ws.Cells[2, _columnIndex - 1].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                    ws.Cells[3, _columnIndex - 1].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);

                    _columnIndex = 0;
                    foreach (var room in hotel.GroupBy(item => new { item.wRoomCode, item.wRoomName })) {
                        ws.Cells[_rowIndex, 0].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                        ws.Cells[_rowIndex, 0].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Thin);
                        ws.Cells[_rowIndex, 0].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);
                        ws.Cells[_rowIndex, 0].Style.Font.Size = 14 * 20;
                        ws.Cells[_rowIndex, 0].Value = room.Key.wRoomName;

                        ws.Cells[_rowIndex, 1].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                        ws.Cells[_rowIndex, 1].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                        ws.Cells[_rowIndex, 1].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);
                        ws.Cells[_rowIndex, 1].Style.Font.Size = 14 * 20;
                        ws.Cells[_rowIndex, 1].Style.Font.Color = _roomFontColor;
                        ws.Cells[_rowIndex, 1].Value = room.Key.wRoomCode;

                        _columnIndex = 2;
                        foreach (var date in room.OrderBy(item => item.wDate)) {
                            ws.Cells[_rowIndex, _columnIndex].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            ws.Cells[_rowIndex, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Thin);
                            ws.Cells[_rowIndex, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);
                            ws.Cells[_rowIndex, _columnIndex].Style.Font.Size = 14 * 20;
                            ws.Cells[_rowIndex, _columnIndex].Value = $"{date.wCurrCode}${date.wPrice?.ToString("#,##0.##")}";

                            ws.Cells[_rowIndex, _columnIndex + 1].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            ws.Cells[_rowIndex, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                            ws.Cells[_rowIndex, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);
                            ws.Cells[_rowIndex, _columnIndex + 1].Style.Font.Size = 14 * 20;
                            ws.Cells[_rowIndex, _columnIndex + 1].Value = $"{date.wCurrCode}${date.wCost?.ToString("#,##0.##")}";

                            if (date.wIsSpecial == "Y" || date.wDate.Value.DayOfWeek == DayOfWeek.Friday || date.wDate.Value.DayOfWeek == DayOfWeek.Saturday) {
                                ws.Cells[_rowIndex, _columnIndex].Style.FillPattern.SetSolid(date.wIsSpecial == "Y" ? _specialBgColor : _friSatBgColor);
                                ws.Cells[_rowIndex, _columnIndex + 1].Style.FillPattern.SetSolid(date.wIsSpecial == "Y" ? _specialBgColor : _friSatBgColor);
                            }

                            _columnIndex += 2;
                        }

                        ws.Cells[_rowIndex, _columnIndex - 1].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);

                        _rowIndex++;
                    }
                }

                return ExportExcelStream(excel);
            }

            return null;
        }
    }
}
