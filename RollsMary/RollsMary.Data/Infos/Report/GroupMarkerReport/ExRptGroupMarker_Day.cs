using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 外團系統會計對數報表 - 日表
    /// ExRptGroupMarker_Day
    /// </summary>
    public class ExRptGroupMarker_Day : BaseExcelReport, IExcelReport {

        public ExRptGroupMarker_Day(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());

            string _FmDateStr = pFDate == null ? Lang.txtPreliminary : ((DateTime)pFDate).ToString(ConstantString.STR_DATE);
            string _ToDateStr = pTDate == null ? DateTime.Now.ToString(ConstantString.STR_DATE) : ((DateTime)pTDate).ToString(ConstantString.STR_DATE);

            string _templatePath = __currDirectory + "ExcelTemplate\\RptGroupMarker_Day.xlsx";
            ReportInfo _info = new ReportInfo();
            try {
                List<GetRptGroupMarkerResult> _Mainlst = new List<GetRptGroupMarkerResult>();

                _Mainlst = _info.GetRptGroupMarker(pAgentCodeIn, pFDate, pTDate, pYearMth).ToList();

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //_ws.Cells["D2"].Value = _info.GetCurrencyCode(pLocation);
                //_ws.Cells["B2"].Value = pLocationName;
                _ws.Cells["A3"].Value = Lang.wComp + ": " + pCompaniesStr;
                _ws.Cells["A4"].Value = Lang.wDate + ": " + ((string.IsNullOrEmpty(pYearMth)) ? (_FmDateStr + " - " + _ToDateStr) : (pYearMth.Substring(0, 4) + "-" + pYearMth.Substring(4, 2)));
                _ws.Cells["J3"].Value = Lang.txtPrintLocation + ": " + __compMainName;
                _ws.Cells["J4"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                char[] _NumCols = "IJKLMN".ToCharArray();
                char[] _DateTimeCols = "GH".ToCharArray();

                var _currCodelst = from q in _Mainlst
                                   group q.wCurrCode
                                   by new { q.wCurrCode };

                int _CurWorksheets = 0;

                //loop for add sheets
                foreach (var _currCode in _currCodelst) {
                    _ws = __excel.Worksheets[0];
                    if (_CurWorksheets > 0) {
                        _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_currCode.Key.wCurrCode) ? "NIL" : _currCode.Key.wCurrCode, _ws);
                    } else {
                        _ws.Name = string.IsNullOrWhiteSpace(_currCode.Key.wCurrCode) ? "NIL" : _currCode.Key.wCurrCode;
                    }

                    _ws.Cells["B2"].Value = _currCode.Key.wCurrCode;// __wcf.GetCurrCode(pLocation);

                    _CurWorksheets++;
                }

                //reset sheet
                _CurWorksheets = 0;
                if (_currCodelst.Count().Equals(0))
                    _ws.Cells["A6"].Value = Lang.txtMsgNoRecord;

                foreach (var _currCode in _currCodelst) {
                    _ws = __excel.Worksheets[_CurWorksheets];

                    List<GetRptGroupMarkerResult> _lst = _Mainlst.Where(q => q.wCurrCode == _currCode.Key.wCurrCode).ToList();
                    var _complst = from m in _lst
                                   group m.wCompCName
                                   by new { m.wCompCName };

                    List<SummaryModel> _summary = new List<SummaryModel>();
                    foreach (var _comp in _complst) {
                        _summary.Add(new SummaryModel {
                            wCompCName = _comp.Key.wCompCName,
                            wWinLoss = 0,
                            wRolling = 0
                        });
                    }

                    CellStyle _lstStyle = new CellStyle();
                    _lstStyle.Borders.SetBorders(MultipleBorders.Outside, System.Drawing.Color.Black, LineStyle.Thin);

                    int _startRow = 6;

                    if (_lst.Count() > 0) {
                        int _rowNum = _startRow;
                        string _rowNumStr = _rowNum.ToString();

                        foreach (var item in _lst) {
                            _ws.Cells.GetSubrange("A" + _rowNumStr, "O" + _rowNumStr).Style = _lstStyle;

                            foreach (char _c in _NumCols) {
                                _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                            }

                            _ws.Cells["A" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE);
                            _ws.Cells["B" + _rowNumStr].Value = item.wCompCName;
                            _ws.Cells["C" + _rowNumStr].Value = item.wAgentCardCodeDisplay;
                            _ws.Cells["D" + _rowNumStr].Value = item.wAgentCName;
                            _ws.Cells["E" + _rowNumStr].Value = item.wCurrCode;
                            _ws.Cells["F" + _rowNumStr].Value = item.wExtGrpProfitRate;
                            _ws.Cells["G" + _rowNumStr].Value = item.wInDateTime != null ? ((DateTime)item.wInDateTime).ToString(ConstantString.STR_DATEMINUTE) : "";
                            _ws.Cells["H" + _rowNumStr].Value = item.wOutDateTime != null ? ((DateTime)item.wOutDateTime).ToString(ConstantString.STR_DATEMINUTE) : "";
                            _ws.Cells["I" + _rowNumStr].Value = item.wRollingKey / 10000;
                            _ws.Cells["J" + _rowNumStr].Value = item.wTableCheckOutAmt / 10000;

                            _ws.Cells["K" + _rowNumStr].Value = item.wWinLossBeforeTips / 10000;
                            if (item.wWinLossBeforeTips < 0) _ws.Cells["K" + _rowNumStr].Style.Font.Color = System.Drawing.Color.Red;

                            _ws.Cells["L" + _rowNumStr].Value = item.wTips / 10000;

                            _ws.Cells["M" + _rowNumStr].Value = item.wWinLoss / 10000;
                            if (item.wWinLoss < 0) _ws.Cells["M" + _rowNumStr].Style.Font.Color = System.Drawing.Color.Red;

                            _ws.Cells["N" + _rowNumStr].Value = item.wRolling / 10000;
                            _ws.Cells["O" + _rowNumStr].Value = item.wStatus == 'O' ? Lang.RollStatusOptO : Lang.RollStatusOptC;

                            // Summary
                            _summary.Where(m => m.wCompCName == item.wCompCName).ToList().ForEach(m => { m.wWinLoss += item.wWinLoss; m.wRolling += item.wRolling; });

                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                        }

                        _rowNum = _rowNum + 2;
                        _rowNumStr = _rowNum.ToString();
                        var _summaryHdStartRow = _rowNum.ToString();

                        // Summary header
                        _ws.Cells["B" + _rowNumStr].Value = "總和";
                        _ws.Cells["C" + _rowNumStr].Value = "總實收上下數(萬)";
                        _ws.Cells["D" + _rowNumStr].Value = "轉碼(萬)";

                        CellStyle _summaryHdStyle = new CellStyle();
                        ExcelFont _summaryHdFont = new ExcelFont {
                            Name = "新細明體",
                            Size = 11 * 20
                        };
                        _summaryHdStyle.Font = _summaryHdFont;
                        _summaryHdStyle.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _summaryHdStyle.FillPattern.SetPattern(FillPatternStyle.Solid, System.Drawing.Color.LightGray, System.Drawing.Color.LightGray);
                        _summaryHdStyle.Borders.SetBorders(MultipleBorders.Outside, System.Drawing.Color.Black, LineStyle.Thin);

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();

                        _ws.Cells.GetSubrange("B" + _summaryHdStartRow, "D" + _summaryHdStartRow).Style = _summaryHdStyle;

                        //CellStyle _summaryStyle = new CellStyle();
                        //_summaryStyle.Borders.SetBorders(MultipleBorders.Outside, System.Drawing.Color.Black, LineStyle.Thin);
                        //_ws.Cells.GetSubrange("B" + _summaryHdStartRow, "D" + (_summary.Count + _rowNum - 1).ToString()).Style = _summaryStyle;

                        // Summary Content
                        foreach (var _comp in _summary) {
                            _ws.Cells["B" + _rowNumStr].Value = _comp.wCompCName;
                            _ws.Cells["B" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, System.Drawing.Color.Black, LineStyle.Thin);

                            _ws.Cells["C" + _rowNumStr].Value = _comp.wWinLoss / 10000;
                            _ws.Cells["C" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                            _ws.Cells["C" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, System.Drawing.Color.Black, LineStyle.Thin);
                            if (_comp.wWinLoss < 0) _ws.Cells["C" + _rowNumStr].Style.Font.Color = System.Drawing.Color.Red;

                            _ws.Cells["D" + _rowNumStr].Value = _comp.wRolling / 10000;
                            _ws.Cells["D" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                            _ws.Cells["D" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, System.Drawing.Color.Black, LineStyle.Thin);

                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                        }

                    } else {
                        _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                    }

                    _CurWorksheets++;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }

    public class SummaryModel {
        public string wCompCName { get; set; }
        public decimal? wWinLoss { get; set; }
        public decimal? wRolling { get; set; }
    }
}