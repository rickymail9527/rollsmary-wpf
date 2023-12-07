using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;


namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 薪金調整表   
    /// </summary>
    public class ExRptLineGrpRollingReport : BaseExcelReport, IExcelReport {

        public ExRptLineGrpRollingReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            // string pLocationGrp = "";
            //string pGroup = "";
            string pYearMth = "";
            string pIncludeProgramRolling = "";

            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pIncludeProgramRolling"] is string) pIncludeProgramRolling = __valCollect["pIncludeProgramRolling"].ToString();

            // Test
            // pYearMth = "201410";

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingLineGrpRolling.xlsx";

            try {

                ReportInfo _info = new ReportInfo();

                List<GetCompanyResult> _compLst = _info.GetRptCompanyList(0, "", "A").Where(q => q.wCompNo != 99
                                                                                                 && q.wCompNo != 62
                                                                                                 && q.wCompNo != 38
                                                                                                 && q.wCompNo != 95
                                                                                                 && q.wCompNo != 97
                                                                                                 && q.wCompNo != 96
                                                                                            )
                                                                                     .OrderBy(s => s.wSortSeq).ToList();

                List<GetRptAccountingLineGrpRollingResult> _lst = _info.GetRptAccountingLineGrpRolling(pYearMth, pIncludeProgramRolling);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = Lang.typeRLINEGRPROLLINGREPORT_Report;
                _ws.Cells["B2"].Value = pYearMth;
                _ws.Cells["J2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["J3"].Value = __compMainName;

                int _startCurrentRow = 4;
                int _startCurrentCol = 0;

                Color _currentHeaderBackColor = Color.Transparent;
                string _stringFormat = "#,##0_ ;[Red]-#,##0";
                string _stringFxRateFormat = "#,##0.0#####";
                if (_lst != null && _compLst != null && _lst.Count() > 0 && _compLst.Count() > 0 && !string.IsNullOrEmpty(pYearMth)) {
                    string _type = "";
                    _currentHeaderBackColor = Color.Yellow;

                    int _currentRow = _startCurrentRow;
                    int _currentCol = _startCurrentCol;
                    int _lastCoumn = 0;
                    int _lastCol_part2 = 0;

                    _currentCol = _startCurrentCol;

                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_currentRow, _currentCol].Value = pYearMth.Substring(0, 4) + Lang.wYear + pYearMth.Substring(4, 2) + Lang.wMonth;

                    _currentCol++;
                    _lastCoumn = _currentCol;

                    #region 各線轉碼
                    // 各線轉碼 Title
                    var _grpColLst = _compLst.ToList().GroupBy(x => new { x.wCompNo, x.wCName, x.wSortSeq })
                        .Select(cl => new {
                            wCompNo = cl.First().wCompNo,
                            wCompName = cl.First().wCName,
                            wSortKey = cl.First().wLocation == "macau" ? 1 : ((cl.First().wLocation == "philippines" || cl.First().wLocation == "manila") ? 2 : (cl.First().wLocation == "australia" ? 3 : 99)),
                            wSortSeq = cl.First().wSortSeq,
                            wColumnNo = _lastCoumn++
                        }).ToList();


                    foreach (var _hdrTitle in _grpColLst.OrderBy(x => x.wSortKey).ThenBy(s => s.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;
                        _currentCol++;
                    }

                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightBlue, Color.LightBlue);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_currentRow, _currentCol].Value = Lang.wTotal;


                    //各線轉碼 Data

                    // 轉碼數 (萬) Total

                    _type = "ALL_ROLLING";

                    if (_lst.Where(x => x.wRptSection == _type && x.wLineGrp == "").Any()) {
                        _currentRow++;
                        List<GetRptAccountingLineGrpRollingResult> _allRollingLst = _lst.Where(x => x.wRptSection == _type && x.wLineGrp == "").ToList();
                        GetRptAccountingLineGrpRollingResult _row = _lst.Where(x => x.wRptSection == _type && x.wLineGrp == "").FirstOrDefault();
                        _currentCol = _startCurrentCol;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Value = Lang.wRolling_10K;

                        // Loop All Company List
                        foreach (var _col in _grpColLst.ToList().OrderBy(s => s.wColumnNo)) {

                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.NumberFormat = "#,##0_ ;[Red]-#,##0";
                            if (_allRollingLst.Where(q => q.wLineGrp == _row.wLineGrp && q.wCompNo == _col.wCompNo).Any()) {
                                _ws.Cells[_currentRow, _col.wColumnNo].Value = _allRollingLst.Where(q => q.wLineGrp == _row.wLineGrp && q.wCompNo == _col.wCompNo).Select(s => s.wRolling).FirstOrDefault();
                            } else {
                                _ws.Cells[_currentRow, _col.wColumnNo].Value = 0;
                            }
                        }
                        // Row Total
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.NumberFormat = _stringFormat;

                        if (_allRollingLst.Where(q => q.wLineGrp == _row.wLineGrp).Any()) {
                            _ws.Cells[_currentRow, _lastCoumn].Value = _allRollingLst.Where(q => q.wLineGrp == _row.wLineGrp).Sum(s => s.wRolling);
                        } else {
                            _ws.Cells[_currentRow, _lastCoumn].Value = 0;
                        }

                        _currentRow++;
                    }

                    // 各線轉碼 Grp Data

                    _type = "LINEGRP";
                    List<GetRptAccountingLineGrpRollingResult> _lineGrpLst = _lst.Where(x => x.wRptSection == _type).OrderBy(x => x.wLineGrp).ToList();

                    foreach (var _row in _lst.Where(x => x.wRptSection == "LINEGRP_NAME").OrderBy(s => s.wRemark).ThenBy(x => x.wLineGrp).ToList()) {
                        _currentCol = _startCurrentCol;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Value = _row.wLineGrp;

                        if (string.IsNullOrEmpty(_row.wRemark)) {
                            // Loop All Company List
                            foreach (var _col in _grpColLst.ToList().OrderBy(s => s.wColumnNo)) {

                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.NumberFormat = _stringFormat;
                                if (_lineGrpLst.Where(q => q.wLineGrp == _row.wLineGrp && q.wCompNo == _col.wCompNo).Any()) {
                                    _ws.Cells[_currentRow, _col.wColumnNo].Value = _lineGrpLst.Where(q => q.wLineGrp == _row.wLineGrp && q.wCompNo == _col.wCompNo).Select(s => s.wRolling).FirstOrDefault();
                                } else {
                                    _ws.Cells[_currentRow, _col.wColumnNo].Value = 0;
                                }
                            }
                            // Row Total
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.NumberFormat = _stringFormat;
                            if (_lineGrpLst.Where(q => q.wLineGrp == _row.wLineGrp).Any()) {
                                _ws.Cells[_currentRow, _lastCoumn].Value = _lineGrpLst.Where(q => q.wLineGrp == _row.wLineGrp).Sum(s => s.wRolling);
                            } else {
                                _ws.Cells[_currentRow, _lastCoumn].Value = 0;
                            }

                        } else {
                            _currentCol++;
                            CellStyle _tmpStyle = new CellStyle();
                            _tmpStyle.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _tmpStyle.VerticalAlignment = VerticalAlignmentStyle.Center;
                            _tmpStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                            _tmpStyle.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _tmpStyle.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _tmpStyle.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _tmpStyle.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _tmpStyle.WrapText = true;

                            CellRange _mergedRange = _ws.Cells.GetSubrangeAbsolute(_currentRow, _currentCol, _currentRow, _lastCoumn - 1);
                            _mergedRange.Merged = true;
                            _mergedRange.Value = _row.wRemark;
                            _mergedRange.Style = _tmpStyle;

                            // Row Total
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.NumberFormat = _stringFormat;
                            _ws.Cells[_currentRow, _lastCoumn].Value = _row.wRolling;
                        }


                        _currentRow++;
                    }

                    // Off Line Counter
                    _type = "OFFLINE_COUNTER";
                    List<GetRptAccountingLineGrpRollingResult> _offLineCounterLst = _lst.Where(x => x.wRptSection == _type).OrderBy(x => x.wLineGrp).ToList();

                    foreach (var _row in _lst.Where(x => x.wRptSection == "OFFLINE_COUNTER").OrderBy(x => x.wCompNo).ToList()) {
                        _currentCol = _startCurrentCol;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Value = _row.wLineGrp;

                        _currentCol++;

                        CellStyle _tmpStyle = new CellStyle();
                        _tmpStyle.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _tmpStyle.VerticalAlignment = VerticalAlignmentStyle.Center;
                        _tmpStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                        _tmpStyle.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _tmpStyle.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _tmpStyle.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _tmpStyle.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _tmpStyle.WrapText = true;

                        CellRange _mergedRange = _ws.Cells.GetSubrangeAbsolute(_currentRow, _currentCol, _currentRow, _lastCoumn - 1);
                        _mergedRange.Merged = true;
                        _mergedRange.Value = _row.wRemark;
                        _mergedRange.Style = _tmpStyle;

                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.NumberFormat = _stringFormat;
                        _ws.Cells[_currentRow, _lastCoumn].Value = _row.wRolling;


                        _currentRow++;
                    }


                    // 集團股東線
                    _type = "GRPSHAREHOLDER";
                    if (_lst.Where(x => x.wRptSection == _type && x.wLineGrp == "").Any()) {

                        GetRptAccountingLineGrpRollingResult _row = _lst.Where(x => x.wRptSection == _type && x.wLineGrp == "").FirstOrDefault();
                        List<GetRptAccountingLineGrpRollingResult> _grpShareholderLst = _lst.Where(x => x.wRptSection == _type && x.wLineGrp == "").ToList();
                        _currentCol = _startCurrentCol;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Value = Lang.txtGrpShareholder;

                        // Loop All Company List
                        foreach (var _col in _grpColLst.ToList().OrderBy(s => s.wColumnNo)) {

                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.NumberFormat = _stringFormat;
                            if (_grpShareholderLst.Where(q => q.wLineGrp == _row.wLineGrp && q.wCompNo == _col.wCompNo).Any()) {
                                _ws.Cells[_currentRow, _col.wColumnNo].Value = _grpShareholderLst.Where(q => q.wLineGrp == _row.wLineGrp && q.wCompNo == _col.wCompNo).Select(s => s.wRolling).FirstOrDefault();
                            } else {
                                _ws.Cells[_currentRow, _col.wColumnNo].Value = 0;
                            }
                        }

                        // Row Total
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.NumberFormat = _stringFormat;
                        _ws.Cells[_currentRow, _lastCoumn].Value = _grpShareholderLst.Sum(s => s.wRolling);

                        _currentRow++;
                    }
                    #endregion

                    #region 補人仔轉碼
                    // 補人仔轉碼

                    string[] _sectionList = { "ROLLING_CNY", "COMM_CURR_DIFF", "COMM_BONUS_CURR_DIFF" };
                    _currentRow++;

                    foreach (string _currentType in _sectionList) {
                        if (_lst.Where(x => x.wRptSection == _currentType).Any()) {

                            if (_currentType == "COMM_CURR_DIFF")
                                _currentRow++;

                            List<GetRptAccountingLineGrpRollingResult> _list = _lst.Where(x => x.wRptSection == _currentType).ToList();
                            GetRptAccountingLineGrpRollingResult _row = _lst.Where(x => x.wRptSection == _currentType).FirstOrDefault();
                            _currentCol = _startCurrentCol;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _row.wRemark;

                            // Loop All Company List
                            foreach (var _col in _grpColLst.ToList().OrderBy(s => s.wColumnNo)) {
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.NumberFormat = _stringFormat;
                                if (_list.Where(q => q.wCompNo == _col.wCompNo).Any()) {
                                    _ws.Cells[_currentRow, _col.wColumnNo].Value = _list.Where(q => q.wCompNo == _col.wCompNo).Select(s => s.wRolling).FirstOrDefault();
                                } else {
                                    _ws.Cells[_currentRow, _col.wColumnNo].Value = 0;
                                }
                            }
                            // Row Total
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.NumberFormat = _stringFormat;

                            if (_list.Any()) {
                                _ws.Cells[_currentRow, _lastCoumn].Value = _list.Sum(s => s.wRolling);
                            } else {
                                _ws.Cells[_currentRow, _lastCoumn].Value = 0;
                            }
                            _currentRow++;
                        }
                    }
                    // Sub-Total
                    if (_lst.Where(x => x.wRptSection == "COMM_CURR_DIFF" || x.wRptSection == "COMM_BONUS_CURR_DIFF").Any()) {
                        // Row Total
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.NumberFormat = _stringFormat;
                        _ws.Cells[_currentRow, _lastCoumn].Value = _lst.Where(x => x.wRptSection == "COMM_CURR_DIFF" || x.wRptSection == "COMM_BONUS_CURR_DIFF").Sum(s => s.wRolling);

                        _currentRow++;
                    }
                    #endregion

                    #region 海外點, 本地客轉碼
                    //海外點, 本地客轉碼

                    _currentRow++;
                    _type = "OVERSEA_TITLE_AUST";
                    if (_lst.Where(x => x.wRptSection == _type).Any()) {
                        _currentCol = _startCurrentCol;

                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightBlue, Color.LightBlue);
                        _ws.Cells[_currentRow, _currentCol].Value = "";

                        _currentCol++;
                        _lastCoumn = _currentCol;

                        // 澳洲 Title                        
                        var _austgrpColLst = _lst.Where(x => x.wRptSection == _type).ToList().GroupBy(x => new { x.wCurrCode, x.wIsLocalCapital, x.wRemark, x.wLineGrp })
                            .Select(cl => new {
                                wCurrCode = cl.First().wCurrCode,
                                wIsLocalCapital = cl.First().wIsLocalCapital,
                                wTitle = cl.First().wRemark,
                                wSortSeq = cl.First().wLineGrp,
                                wColumnNo = _lastCoumn++
                            }).ToList();


                        foreach (var _hdrTitle in _austgrpColLst.OrderBy(x => x.wSortSeq)) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightBlue, Color.LightBlue);
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Style.WrapText = true;
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wTitle;
                            _currentCol++;
                        }

                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightBlue, Color.LightBlue);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Value = _lst.Where(x => x.wRptSection == "OVERSEA_AUST_TO_HKD").Select(s => s.wRemark).FirstOrDefault();

                        _currentCol += 2;

                        _lastCol_part2 = _currentCol;
                        // Currency Title                        
                        var _austFxRategrpColLst = _lst.Where(x => x.wRptSection == "OVERSEA_AUST_FXRATE").ToList().GroupBy(x => new { x.wCurrCode, x.wRemark })
                            .Select(cl => new {
                                wCurrCode = cl.First().wCurrCode,
                                wTitle = cl.First().wRemark,
                                wColumnNo = _lastCol_part2++
                            }).ToList();


                        foreach (var _hdrTitle in _austFxRategrpColLst.OrderBy(x => x.wCurrCode)) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightBlue, Color.LightBlue);
                            _ws.Cells[_currentRow, _currentCol].Style.WrapText = true;
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wTitle;
                            _currentCol++;
                        }

                        // Data

                        // Loop Column List
                        _currentRow++;
                        _currentCol = _startCurrentCol;

                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Value = Lang.wRolling_10K;

                        foreach (var _col in _austgrpColLst.OrderBy(x => x.wColumnNo)) {
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.NumberFormat = _stringFormat;
                            if (_lst.Where(q => q.wRptSection == "OVERSEA" && q.wLineGrp == "australia" && q.wCurrCode == _col.wCurrCode && q.wIsLocalCapital == _col.wIsLocalCapital).Any()) {
                                _ws.Cells[_currentRow, _col.wColumnNo].Value = _lst.Where(q => q.wRptSection == "OVERSEA" && q.wLineGrp == "australia" && q.wCurrCode == _col.wCurrCode && q.wIsLocalCapital == _col.wIsLocalCapital).Select(s => s.wRolling).FirstOrDefault();
                            } else {
                                _ws.Cells[_currentRow, _col.wColumnNo].Value = 0;
                            }
                        }
                        // Row Total
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _lastCoumn].Style.NumberFormat = _stringFormat;
                        _ws.Cells[_currentRow, _lastCoumn].Value = _lst.Where(x => x.wRptSection == "OVERSEA_AUST_TO_HKD").Select(s => s.wRolling).FirstOrDefault();


                        foreach (var _col in _austFxRategrpColLst.OrderBy(x => x.wColumnNo)) {
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.NumberFormat = _stringFxRateFormat;
                            if (_lst.Where(q => q.wRptSection == "OVERSEA_AUST_FXRATE" && q.wCurrCode == _col.wCurrCode).Any()) {
                                _ws.Cells[_currentRow, _col.wColumnNo].Value = _lst.Where(q => q.wRptSection == "OVERSEA_AUST_FXRATE" && q.wCurrCode == _col.wCurrCode).Select(s => s.wRolling).FirstOrDefault();
                            } else {
                                _ws.Cells[_currentRow, _col.wColumnNo].Value = 0;
                            }
                        }

                        _currentRow++;
                    }

                    _currentRow++;
                    _type = "OVERSEA_TITLE_KOR_WALKERHILL";
                    if (_lst.Where(x => x.wRptSection == _type).Any()) {
                        _currentCol = _startCurrentCol;

                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightPink, Color.LightPink);
                        _ws.Cells[_currentRow, _currentCol].Style.WrapText = true;
                        _ws.Cells[_currentRow, _currentCol].Value = "";

                        _currentCol++;
                        _lastCoumn = _currentCol;

                        // Title                        
                        var _korWalkerHillgrpColLst = _lst.Where(x => x.wRptSection == _type).ToList().GroupBy(x => new { x.wCompNo, x.wCurrCode, x.wIsLocalCapital, x.wRemark, x.wLineGrp })
                            .Select(cl => new {
                                wCompNo = cl.First().wCompNo,
                                wCurrCode = cl.First().wCurrCode,
                                wIsLocalCapital = cl.First().wIsLocalCapital,
                                wTitle = cl.First().wRemark,
                                wSortSeq = cl.First().wLineGrp,
                                wColumnNo = _lastCoumn++
                            }).ToList();


                        foreach (var _hdrTitle in _korWalkerHillgrpColLst.OrderBy(x => x.wSortSeq)) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightPink, Color.LightPink);
                            _ws.Cells[_currentRow, _currentCol].Style.WrapText = true;
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wTitle;
                            _currentCol++;
                        }

                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightPink, Color.LightPink);
                        _ws.Cells[_currentRow, _currentCol].Style.WrapText = true;
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Value = _lst.Where(x => x.wRptSection == "OVERSEA_KOR_WALKERHILL_TO_HKD" && x.wRollType == "A").Select(s => s.wRemark).FirstOrDefault();

                        _currentCol += 2;

                        _lastCol_part2 = _currentCol;
                        // Currency Title                        
                        var _korWalkerHillFxRategrpColLst = _lst.Where(x => x.wRptSection == "OVERSEA_KOR_WALKERHILL_FXRATE").ToList().GroupBy(x => new { x.wCurrCode, x.wRemark })
                            .Select(cl => new {
                                wCurrCode = cl.First().wCurrCode,
                                wTitle = cl.First().wRemark,
                                wColumnNo = _lastCol_part2++
                            }).ToList();


                        foreach (var _hdrTitle in _korWalkerHillFxRategrpColLst.OrderBy(x => x.wCurrCode)) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightPink, Color.LightPink);
                            _ws.Cells[_currentRow, _currentCol].Style.WrapText = true;
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wTitle;
                            _currentCol++;
                        }


                        // Data

                        // Loop Column List
                        _currentRow++;
                        string[] _rolltypeLst = { "A", "B" };
                        foreach (string _rollType in _rolltypeLst) {
                            _currentCol = _startCurrentCol;

                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);

                            _ws.Cells[_currentRow, _currentCol].Value = _rollType == "A" ? Lang.txtRollingAPlay_10K : Lang.txtRollingBPlay_10K;

                            foreach (var _col in _korWalkerHillgrpColLst.OrderBy(x => x.wColumnNo)) {
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.NumberFormat = _stringFormat;
                                if (_lst.Where(q => q.wRptSection == "OVERSEA" && q.wCompNo == _col.wCompNo && q.wCurrCode == _col.wCurrCode && q.wIsLocalCapital == _col.wIsLocalCapital && q.wRollType == _rollType).Any()) {
                                    _ws.Cells[_currentRow, _col.wColumnNo].Value = _lst.Where(q => q.wRptSection == "OVERSEA" && q.wCompNo == _col.wCompNo && q.wCurrCode == _col.wCurrCode && q.wIsLocalCapital == _col.wIsLocalCapital && q.wRollType == _rollType).Select(s => s.wRolling).FirstOrDefault();
                                } else {
                                    _ws.Cells[_currentRow, _col.wColumnNo].Value = 0;
                                }
                            }
                            // Row Total
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.NumberFormat = _stringFormat;
                            _ws.Cells[_currentRow, _lastCoumn].Value = _lst.Where(x => x.wRptSection == "OVERSEA_KOR_WALKERHILL_TO_HKD" && x.wRollType == _rollType).Select(s => s.wRolling).FirstOrDefault();

                            // Currency Data
                            foreach (var _col in _korWalkerHillFxRategrpColLst.OrderBy(x => x.wColumnNo)) {
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.NumberFormat = _stringFxRateFormat;
                                if (_lst.Where(q => q.wRptSection == "OVERSEA_KOR_WALKERHILL_FXRATE" && q.wCurrCode == _col.wCurrCode).Any()) {
                                    _ws.Cells[_currentRow, _col.wColumnNo].Value = _lst.Where(q => q.wRptSection == "OVERSEA_KOR_WALKERHILL_FXRATE" && q.wCurrCode == _col.wCurrCode).Select(s => s.wRolling).FirstOrDefault();
                                } else {
                                    _ws.Cells[_currentRow, _col.wColumnNo].Value = 0;
                                }
                            }

                            _currentRow++;
                        }



                    }

                    _currentRow++;
                    _type = "OVERSEA_TITLE_KOR_INCHEON";
                    if (_lst.Where(x => x.wRptSection == _type).Any()) {
                        _currentCol = _startCurrentCol;

                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightYellow, Color.LightYellow);
                        _ws.Cells[_currentRow, _currentCol].Style.WrapText = true;
                        _ws.Cells[_currentRow, _currentCol].Value = "";

                        _currentCol++;
                        _lastCoumn = _currentCol;

                        // Title                        
                        var _korIncheongrpColLst = _lst.Where(x => x.wRptSection == _type).ToList().GroupBy(x => new { x.wCompNo, x.wCurrCode, x.wIsLocalCapital, x.wRemark, x.wLineGrp })
                            .Select(cl => new {
                                wCompNo = cl.First().wCompNo,
                                wCurrCode = cl.First().wCurrCode,
                                wIsLocalCapital = cl.First().wIsLocalCapital,
                                wTitle = cl.First().wRemark,
                                wSortSeq = cl.First().wLineGrp,
                                wColumnNo = _lastCoumn++
                            }).ToList();


                        foreach (var _hdrTitle in _korIncheongrpColLst.OrderBy(x => x.wSortSeq)) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightYellow, Color.LightYellow);
                            _ws.Cells[_currentRow, _currentCol].Style.WrapText = true;
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wTitle;
                            _currentCol++;
                        }

                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightYellow, Color.LightYellow);
                        _ws.Cells[_currentRow, _currentCol].Style.WrapText = true;
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Value = _lst.Where(x => x.wRptSection == "OVERSEA_KOR_INCHEON_TO_HKD" && x.wRollType == "A").Select(s => s.wRemark).FirstOrDefault();


                        _currentCol += 2;

                        _lastCol_part2 = _currentCol;
                        // Currency Title                        
                        var _korIncheonFxRategrpColLst = _lst.Where(x => x.wRptSection == "OVERSEA_KOR_INCHEON_FXRATE").ToList().GroupBy(x => new { x.wCurrCode, x.wRemark })
                            .Select(cl => new {
                                wCurrCode = cl.First().wCurrCode,
                                wTitle = cl.First().wRemark,
                                wColumnNo = _lastCol_part2++
                            }).ToList();


                        foreach (var _hdrTitle in _korIncheonFxRategrpColLst.OrderBy(x => x.wCurrCode)) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightYellow, Color.LightYellow);
                            _ws.Cells[_currentRow, _currentCol].Style.WrapText = true;
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wTitle;
                            _currentCol++;
                        }


                        // Data

                        // Loop Column List
                        _currentRow++;
                        string[] _rolltypeLst = { "A", "B" };
                        foreach (string _rollType in _rolltypeLst) {
                            _currentCol = _startCurrentCol;

                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);

                            _ws.Cells[_currentRow, _currentCol].Value = _rollType == "A" ? Lang.txtRollingAPlay_10K : Lang.txtRollingBPlay_10K;

                            foreach (var _col in _korIncheongrpColLst.OrderBy(x => x.wColumnNo)) {
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.NumberFormat = _stringFormat;
                                if (_lst.Where(q => q.wRptSection == "OVERSEA" && q.wCompNo == _col.wCompNo && q.wCurrCode == _col.wCurrCode && q.wIsLocalCapital == _col.wIsLocalCapital && q.wRollType == _rollType).Any()) {
                                    _ws.Cells[_currentRow, _col.wColumnNo].Value = _lst.Where(q => q.wRptSection == "OVERSEA" && q.wCompNo == _col.wCompNo && q.wCurrCode == _col.wCurrCode && q.wIsLocalCapital == _col.wIsLocalCapital && q.wRollType == _rollType).Select(s => s.wRolling).FirstOrDefault();
                                } else {
                                    _ws.Cells[_currentRow, _col.wColumnNo].Value = 0;
                                }
                            }
                            // Row Total
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _lastCoumn].Style.NumberFormat = _stringFormat;
                            _ws.Cells[_currentRow, _lastCoumn].Value = _lst.Where(x => x.wRptSection == "OVERSEA_KOR_INCHEON_TO_HKD" && x.wRollType == _rollType).Select(s => s.wRolling).FirstOrDefault();


                            // Currency Data
                            foreach (var _col in _korIncheonFxRategrpColLst.OrderBy(x => x.wColumnNo)) {
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _col.wColumnNo].Style.NumberFormat = _stringFxRateFormat;
                                if (_lst.Where(q => q.wRptSection == "OVERSEA_KOR_INCHEON_FXRATE" && q.wCurrCode == _col.wCurrCode).Any()) {
                                    _ws.Cells[_currentRow, _col.wColumnNo].Value = _lst.Where(q => q.wRptSection == "OVERSEA_KOR_INCHEON_FXRATE" && q.wCurrCode == _col.wCurrCode).Select(s => s.wRolling).FirstOrDefault();
                                } else {
                                    _ws.Cells[_currentRow, _col.wColumnNo].Value = 0;
                                }
                            }

                            _currentRow++;
                        }

                    }

                    #endregion


                } else {
                    _ws.Cells["A" + _startCurrentRow].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                //Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
