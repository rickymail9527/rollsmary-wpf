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
    /// 41. 賬房銀頭報表
    /// Export41CounterBalAudit
    /// </summary>
    public class ExRptCounterBalAudit : BaseExcelReport, IExcelReport {

        public ExRptCounterBalAudit(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pDate"]);//DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            try {
                ReportInfo _info = new ReportInfo();
                List<GetRptCounterBalAuditResult> _RptCounterBalAudit = _info.GetRptCounterBalAudit(pLineGrp, pFDate ?? __localDateTimeNow.Date, pType);

                string _templatePath = __currDirectory + "ExcelTemplate\\RptCounterBalAudit.xlsx"; // Server.MapPath("~/ExcelTemplate/RptCounterBalAudit.xlsx");
                __excel = ExcelFile.Load(_templatePath);
                //*wcf start
                ExcelWorksheet _ws = __excel.Worksheets[0];
                _ws.Cells["A1"].Value += _ws.Cells["A1"].Value + " (" + pType + " " + DbLang.wCounter + ")";
                _ws.Cells["L2"].Value += " " + __compMainName;
                _ws.Cells["L3"].Value += " " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["B2"].Value += " " + pFDate.Value.ToString("dd-MMM-yyyy") + " (" + GetWeekName(pFDate.Value) + ")";

                int _startRow = 5;

                if (_RptCounterBalAudit.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    decimal ttlgrpsTotalChipIAmt = 0;
                    decimal ttlgrpsTotalChipBAmt = 0;
                    decimal ttlgrpsTotalIOUAmt = 0;
                    decimal ttlwCashAmt = 0;
                    decimal ttlwNNChipForeignAmt = 0;
                    decimal ttlwCashChipAmt = 0;
                    decimal ttlwNNChipAmt = 0;
                    decimal ttlwPromissoryNoteAmt = 0;
                    decimal ttlwBalToBeSettledAmt = 0;

                    foreach (var _i in _RptCounterBalAudit) {
                        _ws.Cells["A" + _rowNumStr].Value = _i.wCName;
                        _ws.Cells["A" + _rowNumStr].Style.Font.Color = Color.Red;
                        _ws.Cells["A" + _rowNumStr].Style.FillPattern.SetSolid(Color.Gainsboro);
                        _ws.Cells["A" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells["A" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells["A" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["A" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                        _ws.Cells["B" + _rowNumStr].Value = _i.wCurrCode;
                        _ws.Cells["B" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells["B" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells["B" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["B" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                        _ws.Cells["C" + _rowNumStr].Value = GetThousand(_i.wTotalChipBAmt);//總大薄

                        if (_i.wTotalChipBAmt != 0) {
                            _ws.Cells["C" + _rowNumStr].Style.NumberFormat = "#,#.####";
                        };
                        ttlgrpsTotalChipBAmt += _i.wTotalChipBAmtHKD;
                        _ws.Cells["C" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells["C" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells["C" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["C" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                        _ws.Cells["D" + _rowNumStr].Value = GetThousand(_i.wTotalChipIAmt.Value);//總存款
                        if (_i.wTotalChipIAmt != 0) {
                            _ws.Cells["D" + _rowNumStr].Style.NumberFormat = "#,#.####";
                        };
                        ttlgrpsTotalChipIAmt += _i.wTotalChipIAmtHKD ?? 0;
                        _ws.Cells["D" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells["D" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells["D" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["D" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                        _ws.Cells["E" + _rowNumStr].Value = GetThousand(_i.wTotalIOUAmt);//總貸款
                        if (_i.wTotalIOUAmt != 0) {
                            _ws.Cells["E" + _rowNumStr].Style.NumberFormat = "#,#.####";
                        };
                        ttlgrpsTotalIOUAmt += _i.wTotalIOUAmtHKD;
                        _ws.Cells["E" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells["E" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells["E" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["E" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                        _ws.Cells["F" + _rowNumStr].Value = GetThousand(_i.wCashAmt.Value);//現金

                        if (_i.wCashAmt != 0) {
                            _ws.Cells["F" + _rowNumStr].Style.NumberFormat = "#,#.####";
                        };
                        ttlwCashAmt += _i.wCashAmtHKD ?? 0;
                        _ws.Cells["F" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells["F" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells["F" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["F" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                        _ws.Cells["G" + _rowNumStr].Value = GetThousand(_i.wNNChipForeignAmt.Value);//外館碼
                        if (_i.wNNChipForeignAmt != 0) {
                            _ws.Cells["G" + _rowNumStr].Style.NumberFormat = "#,#.####";
                        };

                        ttlwNNChipForeignAmt += _i.wNNChipForeignAmtHKD ?? 0;
                        _ws.Cells["G" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells["G" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells["G" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["G" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                        _ws.Cells["H" + _rowNumStr].Value = GetThousand(_i.wCashChipAmt.Value);//現金碼
                        if (_i.wCashChipAmt != 0) {
                            _ws.Cells["H" + _rowNumStr].Style.NumberFormat = "#,#.####";
                        };
                        ttlwCashChipAmt += _i.wCashChipAmtHKD ?? 0;
                        _ws.Cells["H" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells["H" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells["H" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["H" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                        _ws.Cells["I" + _rowNumStr].Value = GetThousand(_i.wNNChipAmt.Value);//泥碼
                        if (_i.wNNChipAmt != 0) {
                            _ws.Cells["I" + _rowNumStr].Style.NumberFormat = "#,#.####";
                        };
                        ttlwNNChipAmt += _i.wNNChipAmtHKD ?? 0;

                        _ws.Cells["I" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells["I" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells["I" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["I" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                        _ws.Cells["J" + _rowNumStr].Value = GetThousand(_i.wPromissoryNoteAmt.Value);//本票
                        if (_i.wPromissoryNoteAmt != 0) {
                            _ws.Cells["J" + _rowNumStr].Style.NumberFormat = "#,#.####";
                        }
                        ttlwPromissoryNoteAmt += _i.wPromissoryNoteAmtHKD ?? 0;
                        _ws.Cells["J" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells["J" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells["J" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["J" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                        _ws.Cells["K" + _rowNumStr].Value = GetThousand(_i.wBalToBeSettledAmt.Value);//掛數
                        if (_i.wBalToBeSettledAmt != 0) {
                            _ws.Cells["K" + _rowNumStr].Style.NumberFormat = "#,#.####";
                        }
                        ttlwBalToBeSettledAmt += _i.wBalToBeSettledAmtHKD ?? 0;
                        _ws.Cells["K" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells["K" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells["K" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["K" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                        //總銀頭數
                        if (_i.wCashAmt + _i.wNNChipForeignAmt + _i.wCashChipAmt + _i.wNNChipAmt + _i.wPromissoryNoteAmt + _i.wBalToBeSettledAmt != 0) {
                            _ws.Cells["L" + _rowNumStr].Style.NumberFormat = "#,#.####";
                        };
                        _ws.Cells["L" + _rowNumStr].Value = GetThousand(_i.wCashAmt.Value + _i.wNNChipForeignAmt.Value + _i.wCashChipAmt.Value + _i.wNNChipAmt.Value + _i.wPromissoryNoteAmt.Value + _i.wBalToBeSettledAmt.Value);

                        _ws.Cells["L" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells["L" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells["L" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["L" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                        //差額
                        _ws.Cells["M" + _rowNumStr].Value = GetThousand((_i.wCashAmt.Value + _i.wNNChipForeignAmt.Value + _i.wCashChipAmt.Value + _i.wNNChipAmt.Value + _i.wPromissoryNoteAmt.Value + _i.wBalToBeSettledAmt.Value) - (_i.wTotalChipBAmt + _i.wTotalChipIAmt.Value - _i.wTotalIOUAmt));

                        if ((_i.wCashAmt + _i.wNNChipForeignAmt + _i.wCashChipAmt + _i.wNNChipAmt + _i.wPromissoryNoteAmt + _i.wBalToBeSettledAmt) - (_i.wTotalChipBAmt + _i.wTotalChipIAmt - _i.wTotalIOUAmt) != 0) {
                            _ws.Cells["M" + _rowNumStr].Style.NumberFormat = "#,#.####";
                        };

                        _ws.Cells["M" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells["M" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells["M" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells["M" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    _ws.Cells["A" + _rowNumStr].Value = Lang.txtTotalNumHKD + "(" + Lang.global_txtTenk + ")";
                    _ws.Cells["A" + _rowNumStr].Style.FillPattern.SetSolid(Color.Gainsboro);
                    _ws.Cells["A" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["A" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["A" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells["A" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                    _ws.Cells["B" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["B" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["B" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells["B" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                    _ws.Cells["C" + _rowNumStr].Value = GetThousand(ttlgrpsTotalChipBAmt);
                    if (ttlgrpsTotalChipBAmt != 0) {
                        _ws.Cells["C" + _rowNumStr].Style.NumberFormat = "#,#.####";
                    };
                    _ws.Cells["C" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["C" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["C" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells["C" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                    _ws.Cells["D" + _rowNumStr].Value = GetThousand(ttlgrpsTotalChipIAmt);
                    if (ttlgrpsTotalChipIAmt != 0) {
                        _ws.Cells["D" + _rowNumStr].Style.NumberFormat = "#,#.####";
                    };

                    _ws.Cells["D" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["D" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["D" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells["D" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                    _ws.Cells["E" + _rowNumStr].Value = GetThousand(ttlgrpsTotalIOUAmt);
                    if (ttlgrpsTotalIOUAmt != 0) {
                        _ws.Cells["E" + _rowNumStr].Style.NumberFormat = "#,#.####";
                    };

                    _ws.Cells["E" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["E" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["E" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells["E" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                    _ws.Cells["F" + _rowNumStr].Value = GetThousand(ttlwCashAmt);

                    if (ttlwCashAmt != 0) {
                        _ws.Cells["F" + _rowNumStr].Style.NumberFormat = "#,#.####";
                    };
                    _ws.Cells["F" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["F" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["F" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells["F" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                    _ws.Cells["G" + _rowNumStr].Value = GetThousand(ttlwNNChipForeignAmt);
                    if (ttlwNNChipForeignAmt != 0) {
                        _ws.Cells["G" + _rowNumStr].Style.NumberFormat = "#,#.####";
                    };
                    _ws.Cells["G" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["G" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["G" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells["G" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                    _ws.Cells["H" + _rowNumStr].Value = GetThousand(ttlwCashChipAmt);
                    if (ttlwCashChipAmt != 0) {
                        _ws.Cells["H" + _rowNumStr].Style.NumberFormat = "#,#.####";
                    };
                    _ws.Cells["H" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["H" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["H" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells["H" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                    _ws.Cells["I" + _rowNumStr].Value = GetThousand(ttlwNNChipAmt);
                    if (ttlwNNChipAmt != 0) {
                        _ws.Cells["I" + _rowNumStr].Style.NumberFormat = "#,#.####";
                    };
                    _ws.Cells["I" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["I" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["I" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells["I" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                    _ws.Cells["J" + _rowNumStr].Value = GetThousand(ttlwPromissoryNoteAmt);
                    if (ttlwPromissoryNoteAmt != 0) {
                        _ws.Cells["J" + _rowNumStr].Style.NumberFormat = "#,#.####";
                    }
                    _ws.Cells["J" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["J" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["J" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells["J" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                    _ws.Cells["K" + _rowNumStr].Value = GetThousand(ttlwBalToBeSettledAmt);
                    if (ttlwBalToBeSettledAmt != 0) {
                        _ws.Cells["K" + _rowNumStr].Style.NumberFormat = "#,#.####";
                    }

                    _ws.Cells["K" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["K" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["K" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells["K" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                    _ws.Cells["L" + _rowNumStr].Value = GetThousand(ttlwCashAmt + ttlwNNChipForeignAmt + ttlwCashChipAmt + ttlwNNChipAmt + ttlwPromissoryNoteAmt + ttlwBalToBeSettledAmt);
                    _ws.Cells["L" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["L" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["L" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells["L" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                    if (ttlwCashAmt + ttlwNNChipForeignAmt + ttlwCashChipAmt + ttlwNNChipAmt + ttlwPromissoryNoteAmt != 0) {
                        _ws.Cells["L" + _rowNumStr].Style.NumberFormat = "#,#.####";
                    }

                    _ws.Cells["M" + _rowNumStr].Value = GetThousand((ttlwCashAmt + ttlwNNChipForeignAmt + ttlwCashChipAmt + ttlwNNChipAmt + ttlwPromissoryNoteAmt + ttlwBalToBeSettledAmt) - (ttlgrpsTotalChipBAmt + ttlgrpsTotalChipIAmt - ttlgrpsTotalIOUAmt));
                    if ((ttlwCashAmt + ttlwNNChipForeignAmt + ttlwCashChipAmt + ttlwNNChipAmt + ttlwPromissoryNoteAmt + ttlwBalToBeSettledAmt) - (ttlgrpsTotalChipBAmt + ttlgrpsTotalChipIAmt - ttlgrpsTotalIOUAmt) != 0) {
                        _ws.Cells["M" + _rowNumStr].Style.NumberFormat = "#,#.####";
                    }

                    _ws.Cells["M" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["M" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells["M" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells["M" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                    if (pType == "B") {
                        _ws.Columns["D"].Delete();
                    }
                }
                else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}