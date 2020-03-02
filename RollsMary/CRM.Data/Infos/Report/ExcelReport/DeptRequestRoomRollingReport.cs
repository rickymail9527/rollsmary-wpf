using CRM.Data.DataContext.ReportDataContext;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public class DeptRequestRoomRollingReport : ExcelReport, IExcelReport {
        public DeptRequestRoomRollingReport(NameValueCollection valueCollection) : base(valueCollection) {
        }

        public Tuple<string, byte[]> Export() {
            var @params = this.ValueCollection;

            var _filter = new Dictionary<string, string>();
            _filter.Add("wAgentCodeIn", @params["pAgentCodeIn"]);
            _filter.Add("wStartDate", @params["pFDate"]);
            _filter.Add("wEndDate", @params["pTDate"]);
            _filter.Add("wHotelRid", @params["pHotelRid"]);
            _filter.Add("wCompNo", @params["pCompNo"]);

            var _filterXML = $"<Filter {string.Join(" ", _filter.Select(item => $"{item.Key}=\"{item.Value}\""))} />";

            var _msg = "OK";
            var _buffer = this.Export(_filterXML, @params["pFDate"], @params["pTDate"], @params["pLangCode"], ref _msg);

            return new Tuple<string, byte[]>(_msg, _buffer);
        }

        private byte[] Export(string pFilterXML, string pFromDate, string pToDate, string pLangCd, ref string pMsg) {
            var _info = new ExcelReportInfo();
            var _lst = _info.GetRptDeptRequestRoomRolling(pFilterXML, pLangCd, ref pMsg);

            if (pMsg == "OK" && _lst?.Length > 0) {
                return this.Export(_lst, pFromDate, pToDate, ref pMsg);
            }

            return null;
        }

        private byte[] Export(GetRptDeptRequestRoomRollingResult[] lst, string pFromDate, string pToDate, ref string msg) {
            string templateXlsx = "DeptRequestRoomRollingRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null)
                msg = $"The template file {{{templateXlsx}}} doesn't find.";
            else {
                var _startDate = DateTime.Parse(pFromDate).Date;
                var _endDate = DateTime.Parse(pToDate).Date;

                var ws = excel.Worksheets[1];

                var _rangeTitle = ws.Cells["A1"].StringValue;
                var _rangeValue = ws.Cells["B1"].StringValue;
                var _agentCodeTitle = ws.Cells["A3"].StringValue;
                var _agentCodeWidth = ws.Cells["A3"].Column.Width;
                var _agentNameTitle = ws.Cells["B3"].StringValue;
                var _agentNameWidth = ws.Cells["B3"].Column.Width;
                var _agentTypeLevelTitle = ws.Cells["C3"].StringValue;
                var _agentTypeLevelWidth = ws.Cells["C3"].Column.Width;
                var _hotelTitle = ws.Cells["D3"].StringValue;
                var _hotelWidth = ws.Cells["D3"].Column.Width;
                var _roomQtyTitle = ws.Cells["E3"].StringValue;
                var _companyTitle = ws.Cells["F3"].StringValue;
                var _companyWidth = ws.Cells["F3"].Column.Width;
                var _currCodeTitle = ws.Cells["G3"].StringValue;
                var _rollingAmtTitle = ws.Cells["H3"].StringValue;
                var _rollingAmtWidth = ws.Cells["H3"].Column.Width;
                var _totalCompRollingAmtTitle = ws.Cells["I3"].StringValue;
                var _totalCompRollingAmtWidth = ws.Cells["I3"].Column.Width;
                var _compWinlossTitle = ws.Cells["J3"].StringValue;
                var _totalAgentRollingAmtTitle = ws.Cells["K3"].StringValue;
                var _totalAgentRollingAmtWidth = ws.Cells["K3"].Column.Width;
                var _rangeRollingTitle = ws.Cells["I2"].StringValue;
                var _rangeRoomQtyTitle = ws.Cells["L2"].StringValue;

                excel.Worksheets.Remove(1);

                ws = excel.Worksheets[0];

                var _defaultBgColor = SpreadsheetColor.FromArgb(191, 191, 191);
                var _fontColor = SpreadsheetColor.FromArgb(0, 0, 0);
                var _borderColor = SpreadsheetColor.FromArgb(0, 0, 0);
                var _color = new[] { SpreadsheetColor.FromArgb(255, 242, 204), SpreadsheetColor.FromArgb(189, 215, 238) };

                ws.Cells["A1"].Value = _rangeTitle;
                ws.Cells["B1"].Value = _rangeValue.Replace("[FromDate]", _startDate.ToString("yyyy-MM-dd")).Replace("[ToDate]", _endDate.ToString("yyyy-MM-dd"));

                ws.Cells["A3"].Value = _agentCodeTitle;
                ws.Cells["A3"].Column.Width = _agentCodeWidth;
                ws.Cells["A3"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                ws.Cells["A3"].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _defaultBgColor, _fontColor);
                ws.Cells["A3"].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                ws.Cells["A3"].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Thin);
                ws.Cells["A3"].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);

                ws.Cells["B3"].Value = _agentNameTitle;
                ws.Cells["B3"].Column.Width = _agentNameWidth;
                ws.Cells["B3"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                ws.Cells["B3"].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _defaultBgColor, _fontColor);
                ws.Cells["B3"].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Thin);
                ws.Cells["B3"].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                ws.Cells["B3"].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                ws.Cells["B3"].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);

                ws.Cells["C3"].Value = _agentTypeLevelTitle;
                ws.Cells["C3"].Column.Width = _agentTypeLevelWidth;
                ws.Cells["C3"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                ws.Cells["C3"].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _defaultBgColor, _fontColor);
                ws.Cells["C3"].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Thin);
                ws.Cells["C3"].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                ws.Cells["C3"].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                ws.Cells["C3"].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);

                // 表頭
                var _day = 0;
                var _columnIndex = 3;
                while (_startDate.AddDays(_day).Date <= _endDate.Date) {
                    var _bgcolor = _color[(_day) % 2];

                    // 日期
                    ws.Cells.GetSubrangeAbsolute(1, _columnIndex, 1, _columnIndex + 4).Merged = true;
                    ws.Cells[1, _columnIndex].Value = _startDate.AddDays(_day).ToString("yyyyMMdd");
                    ws.Cells[1, _columnIndex].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Cells[1, _columnIndex].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _bgcolor, _fontColor);
                    ws.Cells[1, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Thin);
                    ws.Cells[1, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Thin);
                    ws.Cells[1, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Thin);

                    // 入住酒店
                    ws.Cells[2, _columnIndex].Value = _hotelTitle;
                    ws.Cells[2, _columnIndex].Column.Width = _hotelWidth;
                    ws.Cells[2, _columnIndex].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Cells[2, _columnIndex].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _bgcolor, _fontColor);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Medium);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Thin);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);

                    // 房數
                    ws.Cells[2, ++_columnIndex].Value = _roomQtyTitle;
                    ws.Cells[2, _columnIndex].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Cells[2, _columnIndex].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _bgcolor, _fontColor);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Thin);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);

                    // 轉碼場館
                    ws.Cells[2, ++_columnIndex].Value = _companyTitle;
                    ws.Cells[2, _columnIndex].Column.Width = _companyWidth;
                    ws.Cells[2, _columnIndex].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Cells[2, _columnIndex].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _bgcolor, _fontColor);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Medium);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Thin);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);

                    // 貨幣
                    ws.Cells[2, ++_columnIndex].Value = _currCodeTitle;
                    ws.Cells[2, _columnIndex].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Cells[2, _columnIndex].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _bgcolor, _fontColor);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Thin);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Thin);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);

                    // 轉碼數量
                    ws.Cells[2, ++_columnIndex].Value = _rollingAmtTitle;
                    ws.Cells[2, _columnIndex].Column.Width = _rollingAmtWidth;
                    ws.Cells[2, _columnIndex].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    ws.Cells[2, _columnIndex].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _bgcolor, _fontColor);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Thin);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                    ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Thin);

                    _columnIndex++;
                    _day++;
                }

                // 期間轉碼
                ws.Cells.GetSubrangeAbsolute(1, _columnIndex, 1, _columnIndex + 2).Merged = true;
                ws.Cells[1, _columnIndex].Value = _rangeRollingTitle;
                ws.Cells[1, _columnIndex].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                ws.Cells[1, _columnIndex].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _defaultBgColor, _fontColor);
                ws.Cells[1, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Medium);
                ws.Cells[1, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                ws.Cells[1, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                ws.Cells[1, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Medium);

                // 期間房數
                ws.Cells[1, _columnIndex + 3].Value = _rangeRoomQtyTitle;
                ws.Cells[1, _columnIndex + 3].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _defaultBgColor, _fontColor);
                ws.Cells[1, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Medium);
                ws.Cells[1, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                ws.Cells[1, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                ws.Cells[1, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Medium);

                // 期間轉碼
                ws.Cells[2, _columnIndex].Value = _totalCompRollingAmtTitle;
                ws.Cells[2, _columnIndex].Column.Width = _totalCompRollingAmtWidth;
                ws.Cells[2, _columnIndex].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _defaultBgColor, _fontColor);
                ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Medium);
                ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                ws.Cells[2, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Medium);

                // 期間殺數
                ws.Cells[2, _columnIndex + 1].Value = _compWinlossTitle;
                ws.Cells[2, _columnIndex + 1].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _defaultBgColor, _fontColor);
                ws.Cells[2, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Medium);
                ws.Cells[2, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                ws.Cells[2, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                ws.Cells[2, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Medium);

                // 期間總轉碼
                ws.Cells[2, _columnIndex + 2].Value = _totalAgentRollingAmtTitle;
                ws.Cells[2, _columnIndex + 2].Column.Width = _totalAgentRollingAmtWidth;
                ws.Cells[2, _columnIndex + 2].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _defaultBgColor, _fontColor);
                ws.Cells[2, _columnIndex + 2].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Medium);
                ws.Cells[2, _columnIndex + 2].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                ws.Cells[2, _columnIndex + 2].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                ws.Cells[2, _columnIndex + 2].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Medium);

                // 期間房數
                ws.Cells[2, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Medium);
                ws.Cells[2, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                ws.Cells[2, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                ws.Cells[2, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Medium);

                var _rowIndex = 3;
                foreach (var group in lst.GroupBy(item => new { item.wAgentCodeIn, item.wAgentCode_Display, item.wAgentCodeName, item.wAgentType, item.wAgentLevel }).OrderBy(item => item.Key.wAgentCode_Display)) {
                    // 戶口
                    var _maxRow = group.GroupBy(item => item.wDate).Max(item => item.Count());
                    for (int i = 0; i < _maxRow; i++) {
                        // 扣數戶口
                        ws.Cells[_rowIndex + i, 0].Value = group.Key.wAgentCode_Display;
                        // 扣數戶口名稱
                        ws.Cells[_rowIndex + i, 1].Value = group.Key.wAgentCodeName;
                        // 戶口身份/級別
                        ws.Cells[_rowIndex + i, 2].Value = $"{group.Key.wAgentType}/{group.Key.wAgentLevel}";
                        ws.Cells[_rowIndex + i, 2].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);

                        if (i == _maxRow - 1) {
                            ws.Cells[_rowIndex + i, 0].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Double);
                            ws.Cells[_rowIndex + i, 1].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Double);
                            ws.Cells[_rowIndex + i, 2].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Double);
                        }
                    }

                    _day = 0;
                    _columnIndex = 3;
                    while (_startDate.AddDays(_day) <= _endDate) {
                        var _lst = group.Where(item => item.wDate == _startDate.AddDays(_day)).OrderBy(item => item.wCompanyName).ThenBy(item => item.wHotelName).ToArray();
                        var _companyName = string.Empty;

                        for (int i = 0; i < _maxRow; i++) {
                            // 入住酒店
                            ws.Cells[_rowIndex + i, _columnIndex].Value = _lst.Length == 0 ? (i == 0 ? Lang.global_msgNoRecord : string.Empty) : (i < _lst.Length ? _lst[i].wHotelName : string.Empty);
                            ws.Cells[_rowIndex + i, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Medium);
                            ws.Cells[_rowIndex + i, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Thin);
                            // 房數
                            ws.Cells[_rowIndex + i, _columnIndex + 1].Value = _lst.Length == 0 || i >= _lst.Length ? string.Empty : _lst[i].wBookedRoomQty.ToString("#,##0.##");
                            ws.Cells[_rowIndex + i, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Thin);
                            ws.Cells[_rowIndex + i, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);

                            if ((_lst.Length == 0 || i >= _lst.Length ? string.Empty : _lst[i].wCompanyName) != _companyName) {
                                _companyName = _lst.Length == 0 || i >= _lst.Length ? string.Empty : _lst[i].wCompanyName;

                                // 轉碼場館
                                ws.Cells[_rowIndex + i, _columnIndex + 2].Value = _lst.Length == 0 || i >= _lst.Length ? string.Empty : _lst[i].wCompanyName;
                                // 貨幣
                                ws.Cells[_rowIndex + i, _columnIndex + 3].Value = _lst.Length == 0 || i >= _lst.Length ? string.Empty : _lst[i].wCurrCode;
                                // 轉碼數量
                                ws.Cells[_rowIndex + i, _columnIndex + 4].Value = _lst.Length == 0 || i >= _lst.Length ? string.Empty : _lst[i].wCompRollingAmt?.ToString("#,##0.##");
                            }

                            // 轉碼場館
                            ws.Cells[_rowIndex + i, _columnIndex + 2].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Medium);
                            ws.Cells[_rowIndex + i, _columnIndex + 2].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Thin);
                            // 貨幣
                            ws.Cells[_rowIndex + i, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Thin);
                            ws.Cells[_rowIndex + i, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Thin);
                            // 轉碼數量
                            ws.Cells[_rowIndex + i, _columnIndex + 4].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Thin);
                            ws.Cells[_rowIndex + i, _columnIndex + 4].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);

                            if (i == _maxRow - 1) {
                                ws.Cells[_rowIndex + i, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Double);
                                ws.Cells[_rowIndex + i, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Double);
                                ws.Cells[_rowIndex + i, _columnIndex + 2].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Double);
                                ws.Cells[_rowIndex + i, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Double);
                                ws.Cells[_rowIndex + i, _columnIndex + 4].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Double);
                            }
                        }

                        _columnIndex += 5;

                        _day++;
                    }

                    var _totalCompRollingAmt = group.Sum(item => item.wCompRollingAmt.GetValueOrDefault());
                    var _totalCompWinLossAmt = group.Sum(item => item.wCompWinLossAmt.GetValueOrDefault());
                    var _totalAgentRollingAmt = group.Sum(item => item.wAgentRollingAmt.GetValueOrDefault());
                    var _totalRoomQty = group.Sum(item => item.wBookedRoomQty);

                    // 期間轉碼
                    ws.Cells[_rowIndex, _columnIndex].Value = _totalCompRollingAmt.ToString("#,##0.##");
                    ws.Cells[_rowIndex, _columnIndex].Style.FillPattern.SetPattern(FillPatternStyle.Solid, SpreadsheetColor.FromArgb(189, 215, 238), _fontColor);
                    ws.Cells[_rowIndex, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Medium);
                    ws.Cells[_rowIndex, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                    ws.Cells[_rowIndex, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                    ws.Cells[_rowIndex, _columnIndex].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Medium);

                    // 期間殺數
                    ws.Cells[_rowIndex, _columnIndex + 1].Value = $"{(_totalCompRollingAmt == 0 ? "0" : (_totalCompWinLossAmt / _totalCompRollingAmt * 100).ToString("#,##0.##"))}%";
                    ws.Cells[_rowIndex, _columnIndex + 1].Style.FillPattern.SetPattern(FillPatternStyle.Solid, SpreadsheetColor.FromArgb(189, 215, 238), _fontColor);
                    ws.Cells[_rowIndex, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Medium);
                    ws.Cells[_rowIndex, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                    ws.Cells[_rowIndex, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                    ws.Cells[_rowIndex, _columnIndex + 1].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Medium);

                    // 期間殺數
                    ws.Cells[_rowIndex, _columnIndex + 2].Value = _totalAgentRollingAmt.ToString("#,##0.##");
                    ws.Cells[_rowIndex, _columnIndex + 2].Style.FillPattern.SetPattern(FillPatternStyle.Solid, SpreadsheetColor.FromArgb(189, 215, 238), _fontColor);
                    ws.Cells[_rowIndex, _columnIndex + 2].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Medium);
                    ws.Cells[_rowIndex, _columnIndex + 2].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                    ws.Cells[_rowIndex, _columnIndex + 2].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                    ws.Cells[_rowIndex, _columnIndex + 2].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Medium);

                    // 期間房數
                    ws.Cells[_rowIndex, _columnIndex + 3].Value = _totalRoomQty;
                    ws.Cells[_rowIndex, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Left, _borderColor, LineStyle.Medium);
                    ws.Cells[_rowIndex, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Top, _borderColor, LineStyle.Medium);
                    ws.Cells[_rowIndex, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Right, _borderColor, LineStyle.Medium);
                    ws.Cells[_rowIndex, _columnIndex + 3].Style.Borders.SetBorders(MultipleBorders.Bottom, _borderColor, LineStyle.Medium);

                    _rowIndex += _maxRow;
                }

                return ExportExcelStream(excel);
            }

            return null;
        }
    }
}
