using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 業績分紅表   
    /// </summary>
    public class ExRptIncomeDividendReport : BaseExcelReport, IExcelReport {

        class CompPerformance {
            public string Item { get; set; }
            public int CompNo { get; set; }
            public decimal Amt { get; set; }
        }

        public ExRptIncomeDividendReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            string pLocationGrp = "";
            string pGroup = "";
            string pYearMth = "";

            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pGroup"] is string) pGroup = __valCollect["pGroup"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingIncomeDividend.xlsx";
            DateTime _reportDate = new DateTime(Int16.Parse(pYearMth.Substring(0, 4)), Int16.Parse(pYearMth.Substring(4, 2)), 1);

            try {

                ReportInfo _info = new ReportInfo();

                List<GetAccountingIncomeItemResult> _itemLst = _info.GetRptAccountingIncomeItem(pLocationGrp, pGroup, pYearMth, 'A');
                List<GetAccountingIncomeResult> _lst = _info.GetRptAccountingIncome(pLocationGrp, pGroup, pYearMth, 'A');
                List<GetRptAccountingIncomeDividendRollingHKDResult> _rollingLst = _info.GetRptAccountingIncomeDividendRollingHKD(pYearMth, pLocationGrp);
                List<CompPerformance> _compPerformance = new List<CompPerformance>();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = Lang.typeINCOMEDIVIDENDLST_Report;
                _ws.Cells["B2"].Value = pYearMth;
                _ws.Cells["B3"].Value = _info.GetRptFnLocationGrpCName(pLocationGrp);
                _ws.Cells["J2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["J3"].Value = __compMainName;

                int _startCurrentRow = 4;
                int _startCurrentCol = 0;

                Color _currentHeaderBackColor = Color.FromArgb(191, 191, 191);
                string _currentHeaderName = "";
                //  decimal _currentRowTotal = 0;

                if (_lst != null && _itemLst != null && _lst.Count() > 0 && _itemLst.Count() > 0) {
                    string _type = "";

                    #region 業績分紅
                    int _currentRow = _startCurrentRow;
                    int _currentCol = _startCurrentCol;

                    _type = "DIVIDENDS";
                    //_currentHeaderBackColor = Color.Orange;
                    _currentHeaderName = Lang.txtDividendsAmount;
                    List<GetAccountingIncomeResult> _dividendsLst = _lst.Where(x => x.wAccountingIncomeItemType == _type).OrderBy(x => x.wSortSeq).ToList();

                    var _dividendsGrpLst = _lst.Where(q => q.wAccountingIncomeItemType == _type).ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                        .Select(cl => new {
                            wCompNo = cl.First().wCompNo,
                            wCompName = cl.First().wCompName,
                            wCurrCode = cl.First().wCurrCode,
                            wSortSeq = cl.First().wSortSeq
                        }).ToList();

                    _currentCol = _startCurrentCol;

                    #region 轉碼數(太陽城)
                    _ws.Cells[_currentRow, _currentCol].Value = "轉碼數(太陽城)";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;

                    //title
                    _currentCol++;
                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {
                        //_currentCol = _startCurrentCol;

                        _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        //_currentRow++;
                        _currentCol++;
                    }

                    _ws.Cells[_currentRow, _currentCol].Value = "集團";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;

                    _currentRow++;
                    //data
                    for (int i = 0; i < 13; i++) {
                        _currentCol = _startCurrentCol;
                        _ws.Cells[_currentRow, _currentCol].Value = _reportDate.AddYears(-1).AddMonths(i).Year.ToString().Substring(2, 2) + "年" + _reportDate.AddYears(-1).AddMonths(i).Month.ToString() + "月份";
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _currentCol++;
                        foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {

                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _rollingLst.Where(x => x.wYearMth == _reportDate.AddYears(-1).AddMonths(i).Year.ToString() + _reportDate.AddYears(-1).AddMonths(i).Month.ToString().PadLeft(2, '0') && x.wCompNo == _hdrTitle.wCompNo).Select(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD).FirstOrDefault() ?? 0;
                            _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "#,##0";
                            _currentCol++;

                            if (_currentCol == _dividendsGrpLst.GroupBy(x => x.wCompNo).Count() + 1) {
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Value = _rollingLst.Where(x => _dividendsGrpLst.Select(d => d.wCompNo).Distinct().ToList().Contains(x.wCompNo) && x.wYearMth == _reportDate.AddYears(-1).AddMonths(i).Year.ToString() + _reportDate.AddYears(-1).AddMonths(i).Month.ToString().PadLeft(2, '0')).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;
                                _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "#,##0";
                            }
                        }
                        //
                        _currentRow++;
                    }

                    #endregion

                    #region 平均轉碼
                    //title
                    _currentRow++;
                    _currentCol = _startCurrentCol;
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _currentCol++;
                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _currentCol++;
                    }
                    _ws.Cells[_currentRow, _currentCol].Value = "集團";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentCol = _startCurrentCol;

                    _currentRow++;

                    //data
                    _ws.Cells[_currentRow, _currentCol].Value = _reportDate.Month.ToString() + "月~" + _reportDate.AddMonths(-1).Month.ToString() + "月平均轉碼";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentCol++;

                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {

                        _ws.Cells[_currentRow, _currentCol].Value = _rollingLst.Where(x => x.wYearMth != _reportDate.Year.ToString() + _reportDate.Month.ToString().PadLeft(2, '0') && x.wCompNo == _hdrTitle.wCompNo).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) / 12 ?? 0;

                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "#,##0";
                        _currentCol++;

                        if (_currentCol == _dividendsGrpLst.GroupBy(x => x.wCompNo).Count() + 1) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _rollingLst.Where(x => _dividendsGrpLst.Select(d => d.wCompNo).Distinct().ToList().Contains(x.wCompNo) && x.wYearMth != _reportDate.Year.ToString() + _reportDate.Month.ToString().PadLeft(2, '0')).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) / 12 ?? 0;
                            _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "#,##0";
                        }
                    }
                    _currentRow++;

                    //上一月份平均轉碼
                    //title
                    _currentRow++;
                    _currentCol = _startCurrentCol;
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _currentCol++;
                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _currentCol++;
                    }
                    _ws.Cells[_currentRow, _currentCol].Value = "集團";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentRow++;
                    _currentCol = _startCurrentCol;

                    _ws.Cells[_currentRow, _currentCol].Value = _reportDate.AddMonths(-1).Year.ToString().Substring(2, 2) + "年" + _reportDate.AddMonths(-1).Month.ToString() + "月份";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentCol++;

                    //data last month
                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {

                        var lastMonthRolling = _rollingLst.Where(x => x.wYearMth == _reportDate.AddMonths(-1).Year.ToString() + _reportDate.AddMonths(-1).Month.ToString().PadLeft(2, '0') && x.wCompNo == _hdrTitle.wCompNo).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;
                        var last2MonthRolling = _rollingLst.Where(x => x.wYearMth == _reportDate.AddMonths(-2).Year.ToString() + _reportDate.AddMonths(-2).Month.ToString().PadLeft(2, '0') && x.wCompNo == _hdrTitle.wCompNo).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;
                        try {
                            _ws.Cells[_currentRow, _currentCol].Value = (lastMonthRolling - last2MonthRolling) / last2MonthRolling;
                        }
                        catch {

                            _ws.Cells[_currentRow, _currentCol].Value = 0; //"("+lastMonthRolling+" - " + last2MonthRolling +")"+" / " + last2MonthRolling +" undefined";
                        }
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";

                        _currentCol++;
                        if (_currentCol == _dividendsGrpLst.GroupBy(x => x.wCompNo).Count() + 1) {

                            var sumLastMonthRolling = _rollingLst.Where(x => x.wYearMth == _reportDate.AddMonths(-1).Year.ToString() + _reportDate.AddMonths(-1).Month.ToString().PadLeft(2, '0') && _dividendsGrpLst.Select(d => d.wCompNo).Distinct().ToList().Contains(x.wCompNo)).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;
                            var sumLast2MonthRolling = _rollingLst.Where(x => x.wYearMth == _reportDate.AddMonths(-2).Year.ToString() + _reportDate.AddMonths(-2).Month.ToString().PadLeft(2, '0') && _dividendsGrpLst.Select(d => d.wCompNo).Distinct().ToList().Contains(x.wCompNo)).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;
                            try {
                                _ws.Cells[_currentRow, _currentCol].Value = (sumLastMonthRolling - sumLast2MonthRolling) / sumLast2MonthRolling;
                            }
                            catch {

                                _ws.Cells[_currentRow, _currentCol].Value = 0;
                            }
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                        }
                    }

                    _currentRow++;
                    _currentCol = _startCurrentCol;

                    //data current month
                    _ws.Cells[_currentRow, _currentCol].Value = _reportDate.Year.ToString().Substring(2, 2) + "年" + _reportDate.Month.ToString() + "月份";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentCol++;

                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {

                        var curMonthRolling = _rollingLst.Where(x => x.wYearMth == _reportDate.Year.ToString() + _reportDate.Month.ToString().PadLeft(2, '0') && x.wCompNo == _hdrTitle.wCompNo).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;
                        var lastMonthRolling = _rollingLst.Where(x => x.wYearMth == _reportDate.AddMonths(-1).Year.ToString() + _reportDate.AddMonths(-1).Month.ToString().PadLeft(2, '0') && x.wCompNo == _hdrTitle.wCompNo).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;
                        try {
                            _ws.Cells[_currentRow, _currentCol].Value = (curMonthRolling - lastMonthRolling) / lastMonthRolling;
                        }
                        catch {

                            _ws.Cells[_currentRow, _currentCol].Value = 0;
                        }
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                        _currentCol++;
                        if (_currentCol == _dividendsGrpLst.GroupBy(x => x.wCompNo).Count() + 1) {

                            var sumCurMonthRolling = _rollingLst.Where(x => x.wYearMth == _reportDate.Year.ToString() + _reportDate.Month.ToString().PadLeft(2, '0') && _dividendsGrpLst.Select(d => d.wCompNo).Distinct().ToList().Contains(x.wCompNo)).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;
                            var sumLastMonthRolling = _rollingLst.Where(x => x.wYearMth == _reportDate.AddMonths(-1).Year.ToString() + _reportDate.AddMonths(-1).Month.ToString().PadLeft(2, '0') && _dividendsGrpLst.Select(d => d.wCompNo).Distinct().ToList().Contains(x.wCompNo)).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;
                            try {
                                _ws.Cells[_currentRow, _currentCol].Value = (sumCurMonthRolling - sumLastMonthRolling) / sumLastMonthRolling;
                            }
                            catch {

                                _ws.Cells[_currentRow, _currentCol].Value = 0;
                            }
                            _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                        }
                    }

                    _currentRow++;
                    _currentCol = _startCurrentCol;
                    _currentRow++;
                    #endregion

                    #region 業績

                    //_ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    ////_ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    //_ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    //_ws.Cells[_currentRow, _currentCol].Value = _reportDate.Year.ToString().Substring(2,2)+ "年" + _reportDate.Month.ToString()+ "月份各館業績"; //18年1月份各館業績
                    //_currentCol++;

                    //foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {
                    //    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    //   // _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    //    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    //    _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;

                    //    _currentCol++;
                    //}

                    //// Data  
                    //_currentRow++;
                    //foreach (var _row in _itemLst.Where(q => q.wType == _type).ToList().OrderBy(s => s.wSeqNo)) {
                    //    _currentCol = _startCurrentCol;
                    //    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    //    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    //    if (_row.wItemCd== "ROLLING_PER_TABLE_INDEX") {
                    //        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(216, 228, 188), Color.FromArgb(216, 228, 188));
                    //    }
                    //    _ws.Cells[_currentRow, _currentCol].Value = _row.wItemCName;
                    //    _currentCol++;
                    //    foreach (var _col in _dividendsLst.Where(q => q.wAccountingIncomeItemRid == _row.RowID).ToList().OrderBy(s => s.wSortSeq).ToList()) {
                    //        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    //        _ws.Cells[_currentRow, _currentCol].Value = _col.wAmt;
                    //        _currentCol++;
                    //    }
                    //    _currentRow++;
                    //}

                    //title
                    _currentCol = _startCurrentCol;
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Value = _reportDate.Year.ToString().Substring(2, 2) + "年" + _reportDate.Month.ToString() + "月份各館業績"; //18年1月份各館業績
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentCol++;
                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _currentCol++;
                    }
                    _ws.Cells[_currentRow, _currentCol].Value = "集團";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentCol = _startCurrentCol;

                    _currentRow++;

                    //data 上月業績"
                    _ws.Cells[_currentRow, _currentCol].Value = "上月業績";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentCol++;

                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {
                        decimal lastMthAmtVal = 0;
                        try {
                            lastMthAmtVal = _lst.Where(x => x.wCompNo == _hdrTitle.wCompNo && x.wAccountingIncomeItemCd == "LAST_MTH_AMT").Select(x => x.wAmt).FirstOrDefault();
                            _ws.Cells[_currentRow, _currentCol].Value = lastMthAmtVal;
                        }
                        catch {
                            lastMthAmtVal = 0;
                            _ws.Cells[_currentRow, _currentCol].Value = lastMthAmtVal;
                        }

                        _compPerformance.Add(new CompPerformance() { Item = "LAST_MTH_AMT", CompNo = _hdrTitle.wCompNo, Amt = lastMthAmtVal });

                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                        _currentCol++;

                        if (_currentCol == _dividendsGrpLst.GroupBy(x => x.wCompNo).Count() + 1) {
                            decimal sumLastMthAmtVal = 0;
                            try {
                                sumLastMthAmtVal = _lst.Where(x => _dividendsGrpLst.Select(d => d.wCompNo).Distinct().ToList().Contains(x.wCompNo) && x.wAccountingIncomeItemCd == "LAST_MTH_AMT").Sum(x => x.wAmt);
                            }
                            catch {

                                sumLastMthAmtVal = 0;
                            }
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = sumLastMthAmtVal;
                            _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                            _compPerformance.Add(new CompPerformance() { Item = "SUM_LAST_MTH_AMT", CompNo = 0, Amt = sumLastMthAmtVal });
                        }
                    }
                    _currentCol = _startCurrentCol;
                    _currentRow++;

                    //data 本月業績"
                    _ws.Cells[_currentRow, _currentCol].Value = "本月業績";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentCol++;

                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {
                        var curMonthRolling = _rollingLst.Where(x => x.wYearMth == _reportDate.Year.ToString() + _reportDate.Month.ToString().PadLeft(2, '0') && x.wCompNo == _hdrTitle.wCompNo).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;
                        var lastMonthRolling = _rollingLst.Where(x => x.wYearMth == _reportDate.AddMonths(-1).Year.ToString() + _reportDate.AddMonths(-1).Month.ToString().PadLeft(2, '0') && x.wCompNo == _hdrTitle.wCompNo).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;
                        decimal currMthAmtVal = 0;
                        try {

                            if (curMonthRolling < 1000000) {
                                currMthAmtVal = ((curMonthRolling - lastMonthRolling) / lastMonthRolling) / 2;
                                _ws.Cells[_currentRow, _currentCol].Value = currMthAmtVal;
                            }
                            else {
                                currMthAmtVal = (curMonthRolling - lastMonthRolling) / lastMonthRolling;
                                _ws.Cells[_currentRow, _currentCol].Value = currMthAmtVal;
                            }

                        }
                        catch {
                            currMthAmtVal = 0;
                            _ws.Cells[_currentRow, _currentCol].Value = currMthAmtVal;
                        }

                        _compPerformance.Add(new CompPerformance() { Item = "CURR_MTH_AMT", CompNo = _hdrTitle.wCompNo, Amt = currMthAmtVal });
                        _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _currentCol++;

                        if (_currentCol == _dividendsGrpLst.GroupBy(x => x.wCompNo).Count() + 1) {
                            var sumCurMonthRolling = _rollingLst.Where(x => x.wYearMth == _reportDate.Year.ToString() + _reportDate.Month.ToString().PadLeft(2, '0') && _dividendsGrpLst.Select(d => d.wCompNo).Distinct().ToList().Contains(x.wCompNo)).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;
                            var sumLastMonthRolling = _rollingLst.Where(x => x.wYearMth == _reportDate.AddMonths(-1).Year.ToString() + _reportDate.AddMonths(-1).Month.ToString().PadLeft(2, '0') && _dividendsGrpLst.Select(d => d.wCompNo).Distinct().ToList().Contains(x.wCompNo)).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;

                            decimal sumCurrMthAmtVal = 0;
                            try {

                                if (sumCurMonthRolling < 1000000) {
                                    sumCurrMthAmtVal = ((sumCurMonthRolling - sumLastMonthRolling) / sumLastMonthRolling) / 2;
                                    _ws.Cells[_currentRow, _currentCol].Value = sumCurrMthAmtVal;
                                }
                                else {
                                    sumCurrMthAmtVal = (sumCurMonthRolling - sumLastMonthRolling) / sumLastMonthRolling;
                                    _ws.Cells[_currentRow, _currentCol].Value = sumCurrMthAmtVal;
                                }

                            }
                            catch {
                                sumCurrMthAmtVal = 0;
                                _ws.Cells[_currentRow, _currentCol].Value = sumCurrMthAmtVal;
                            }
                            _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                            _compPerformance.Add(new CompPerformance() { Item = "SUM_CURR_MTH_AMT", CompNo = 0, Amt = sumCurrMthAmtVal });
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }
                    }
                    _currentCol = _startCurrentCol;
                    _currentRow++;

                    //data 平均增長"
                    _ws.Cells[_currentRow, _currentCol].Value = "平均增長";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentCol++;

                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {
                        var curMonthRolling = _rollingLst.Where(x => x.wYearMth == _reportDate.Year.ToString() + _reportDate.Month.ToString().PadLeft(2, '0') && x.wCompNo == _hdrTitle.wCompNo).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;
                        var averageRolling = _rollingLst.Where(x => x.wYearMth != _reportDate.Year.ToString() + _reportDate.Month.ToString().PadLeft(2, '0') && x.wCompNo == _hdrTitle.wCompNo).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) / 12 ?? 0;

                        decimal avgIncreaseVal = 0;
                        try {
                            if (curMonthRolling < 1000000) {
                                avgIncreaseVal = ((curMonthRolling - averageRolling) / averageRolling) / 2;
                                _ws.Cells[_currentRow, _currentCol].Value = avgIncreaseVal;
                            }
                            else {
                                avgIncreaseVal = (curMonthRolling - averageRolling) / averageRolling;
                                _ws.Cells[_currentRow, _currentCol].Value = avgIncreaseVal;
                            }

                        }
                        catch {
                            avgIncreaseVal = 0;
                            _ws.Cells[_currentRow, _currentCol].Value = avgIncreaseVal;
                        }

                        _compPerformance.Add(new CompPerformance() { Item = "AVERGAGE_INCREASE", CompNo = _hdrTitle.wCompNo, Amt = avgIncreaseVal });
                        _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _currentCol++;

                        if (_currentCol == _dividendsGrpLst.GroupBy(x => x.wCompNo).Count() + 1) {
                            var sumCurMonthRolling = _rollingLst.Where(x => x.wYearMth == _reportDate.Year.ToString() + _reportDate.Month.ToString().PadLeft(2, '0') && _dividendsGrpLst.Select(d => d.wCompNo).Distinct().ToList().Contains(x.wCompNo)).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) ?? 0;
                            var sumAverageRolling = _rollingLst.Where(x => _dividendsGrpLst.Select(d => d.wCompNo).Distinct().ToList().Contains(x.wCompNo) && x.wYearMth != _reportDate.Year.ToString() + _reportDate.Month.ToString().PadLeft(2, '0')).Sum(x => x.wRollingAPlayHKD + x.wRollingBPlayHKD) / 12 ?? 0;

                            decimal sumAvgIncreaseVal = 0;
                            try {
                                if (sumCurMonthRolling < 1000000) {
                                    sumAvgIncreaseVal = ((sumCurMonthRolling - sumAverageRolling) / sumAverageRolling) / 2;
                                    _ws.Cells[_currentRow, _currentCol].Value = sumAvgIncreaseVal;
                                }
                                else {
                                    sumAvgIncreaseVal = (sumCurMonthRolling - sumAverageRolling) / sumAverageRolling;
                                    _ws.Cells[_currentRow, _currentCol].Value = sumAvgIncreaseVal;
                                }
                            }
                            catch {
                                sumAvgIncreaseVal = 0;
                                _ws.Cells[_currentRow, _currentCol].Value = sumAvgIncreaseVal;
                            }
                            _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                            _compPerformance.Add(new CompPerformance() { Item = "SUM_AVERGAGE_INCREASE", CompNo = 0, Amt = sumAvgIncreaseVal });
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }
                    }
                    _currentCol = _startCurrentCol;
                    _currentRow++;

                    #region 指數 / 增長冠軍

                    foreach (var _row in _itemLst.Where(q => q.wType == _type && (q.wItemCd == "SCENSE_INDEX" || q.wItemCd == "CAGE_INDEX" || q.wItemCd == "SCENSE_MGR_INDEX" || q.wItemCd == "CAGE_MGR_INDEX" || q.wItemCd == "COMPANY_INDEX" || q.wItemCd == "ROLLING_PER_TABLE_INDEX")).ToList().OrderBy(s => s.wSeqNo)) {
                        _currentCol = _startCurrentCol;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        //if (_row.wItemCd == "ROLLING_PER_TABLE_INDEX") {
                        //    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(216, 228, 188), Color.FromArgb(216, 228, 188));
                        //}
                        _ws.Cells[_currentRow, _currentCol].Value = _row.wItemCName;
                        _currentCol++;

                        foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {

                            decimal value = 0;
                            try {
                                value = _dividendsLst.Where(x => x.wAccountingIncomeItemRid == _row.RowID && x.wCompNo == _hdrTitle.wCompNo).Sum(x => x.wAmt);
                                _ws.Cells[_currentRow, _currentCol].Value = value;
                            }
                            catch {
                                value = 0;
                                _ws.Cells[_currentRow, _currentCol].Value = value;
                            }

                            _compPerformance.Add(new CompPerformance() { Item = _row.wItemCd, CompNo = _hdrTitle.wCompNo, Amt = value });

                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                            _currentCol++;

                            if (_currentCol == _dividendsGrpLst.GroupBy(x => x.wCompNo).Count() + 1) {
                                decimal sumValue = 0;
                                try {
                                    sumValue = _dividendsLst.Where(x => x.wAccountingIncomeItemRid == _row.RowID && _dividendsGrpLst.Select(d => d.wCompNo).Distinct().ToList().Contains(x.wCompNo)).Sum(x => x.wAmt);
                                    _ws.Cells[_currentRow, _currentCol].Value = sumValue;
                                } //x => _dividendsGrpLst.Select(d => d.wCompNo).Distinct().ToList().Contains(x.wCompNo) &&
                                catch {
                                    sumValue = 0;
                                    _ws.Cells[_currentRow, _currentCol].Value = sumValue;
                                }
                                _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                                _compPerformance.Add(new CompPerformance() { Item = "SUM_" + _row.wItemCd, CompNo = 0, Amt = sumValue });
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            }
                        }

                        _currentRow++;
                    }

                    _currentCol = _startCurrentCol;

                    #endregion

                    #region 實出數

                    //data 公關實出數"
                    _ws.Cells[_currentRow, _currentCol].Value = "公關實出數";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentCol++;

                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {

                        try {

                            _ws.Cells[_currentRow, _currentCol].Value = _compPerformance.Where(x => x.CompNo == _hdrTitle.wCompNo && (x.Item == "LAST_MTH_AMT" || x.Item == "CURR_MTH_AMT" || x.Item == "AVERGAGE_INCREASE" || x.Item == "SCENSE_INDEX" || x.Item == "ROLLING_PER_TABLE_INDEX")).Sum(x => x.Amt);

                        }
                        catch {

                            _ws.Cells[_currentRow, _currentCol].Value = 0;
                        }

                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                        _currentCol++;

                        if (_currentCol == _dividendsGrpLst.GroupBy(x => x.wCompNo).Count() + 1) {

                            try {
                                _ws.Cells[_currentRow, _currentCol].Value = _compPerformance.Where(x => x.Item == "SUM_LAST_MTH_AMT" || x.Item == "SUM_CURR_MTH_AMT" || x.Item == "SUM_AVERGAGE_INCREASE" || x.Item == "SUM_SCENSE_INDEX" || x.Item == "SUM_ROLLING_PER_TABLE_INDEX").Sum(x => x.Amt);
                            }
                            catch {

                                _ws.Cells[_currentRow, _currentCol].Value = 0;
                            }
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }
                    }
                    _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                    _currentCol = _startCurrentCol;
                    _currentRow++;

                    //data 賬房實出數"
                    _ws.Cells[_currentRow, _currentCol].Value = "賬房實出數";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentCol++;

                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {

                        try {

                            _ws.Cells[_currentRow, _currentCol].Value = _compPerformance.Where(x => x.CompNo == _hdrTitle.wCompNo && (x.Item == "LAST_MTH_AMT" || x.Item == "CURR_MTH_AMT" || x.Item == "AVERGAGE_INCREASE" || x.Item == "CAGE_INDEX" || x.Item == "ROLLING_PER_TABLE_INDEX")).Sum(x => x.Amt);

                        }
                        catch {

                            _ws.Cells[_currentRow, _currentCol].Value = 0;
                        }
                        _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _currentCol++;

                        if (_currentCol == _dividendsGrpLst.GroupBy(x => x.wCompNo).Count() + 1) {

                            try {
                                _ws.Cells[_currentRow, _currentCol].Value = _compPerformance.Where(x => x.Item == "SUM_LAST_MTH_AMT" || x.Item == "SUM_CURR_MTH_AMT" || x.Item == "SUM_AVERGAGE_INCREASE" || x.Item == "SUM_CAGE_INDEX" || x.Item == "SUM_ROLLING_PER_TABLE_INDEX").Sum(x => x.Amt);
                            }
                            catch {

                                _ws.Cells[_currentRow, _currentCol].Value = 0;
                            }
                            _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }
                    }
                    _currentCol = _startCurrentCol;
                    _currentRow++;

                    //data 場面總監實出數
                    _ws.Cells[_currentRow, _currentCol].Value = "場面總監實出數";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentCol++;

                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {

                        try {

                            _ws.Cells[_currentRow, _currentCol].Value = _compPerformance.Where(x => x.CompNo == _hdrTitle.wCompNo && (x.Item == "LAST_MTH_AMT" || x.Item == "CURR_MTH_AMT" || x.Item == "AVERGAGE_INCREASE" || x.Item == "SCENSE_MGR_INDEX" || x.Item == "ROLLING_PER_TABLE_INDEX")).Sum(x => x.Amt);

                        }
                        catch {

                            _ws.Cells[_currentRow, _currentCol].Value = 0;
                        }
                        _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _currentCol++;

                        if (_currentCol == _dividendsGrpLst.GroupBy(x => x.wCompNo).Count() + 1) {

                            try {
                                _ws.Cells[_currentRow, _currentCol].Value = _compPerformance.Where(x => x.Item == "SUM_LAST_MTH_AMT" || x.Item == "SUM_CURR_MTH_AMT" || x.Item == "SUM_AVERGAGE_INCREASE" || x.Item == "SUM_SCENSE_MGR_INDEX" || x.Item == "SUM_ROLLING_PER_TABLE_INDEX").Sum(x => x.Amt);
                            }
                            catch {

                                _ws.Cells[_currentRow, _currentCol].Value = 0;
                            }
                            _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }
                    }
                    _currentCol = _startCurrentCol;
                    _currentRow++;

                    //data 賬房總監實出數"
                    _ws.Cells[_currentRow, _currentCol].Value = "賬房總監實出數";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentCol++;

                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {

                        try {

                            _ws.Cells[_currentRow, _currentCol].Value = _compPerformance.Where(x => x.CompNo == _hdrTitle.wCompNo && (x.Item == "LAST_MTH_AMT" || x.Item == "CURR_MTH_AMT" || x.Item == "AVERGAGE_INCREASE" || x.Item == "CAGE_MGR_INDEX" || x.Item == "ROLLING_PER_TABLE_INDEX")).Sum(x => x.Amt);

                        }
                        catch {

                            _ws.Cells[_currentRow, _currentCol].Value = 0;
                        }
                        _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _currentCol++;

                        if (_currentCol == _dividendsGrpLst.GroupBy(x => x.wCompNo).Count() + 1) {

                            try {
                                _ws.Cells[_currentRow, _currentCol].Value = _compPerformance.Where(x => x.Item == "SUM_LAST_MTH_AMT" || x.Item == "SUM_CURR_MTH_AMT" || x.Item == "SUM_AVERGAGE_INCREASE" || x.Item == "SUM_CAGE_MGR_INDEX" || x.Item == "SUM_ROLLING_PER_TABLE_INDEX").Sum(x => x.Amt);
                            }
                            catch {

                                _ws.Cells[_currentRow, _currentCol].Value = 0;
                            }
                            _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }
                    }
                    _currentCol = _startCurrentCol;
                    _currentRow++;

                    //data 集團實出數"
                    _ws.Cells[_currentRow, _currentCol].Value = "集團實出數";
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currentCol++;

                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {

                        try {

                            _ws.Cells[_currentRow, _currentCol].Value = _compPerformance.Where(x => x.CompNo == _hdrTitle.wCompNo && (x.Item == "LAST_MTH_AMT" || x.Item == "CURR_MTH_AMT" || x.Item == "AVERGAGE_INCREASE" || x.Item == "COMPANY_INDEX")).Sum(x => x.Amt);

                        }
                        catch {

                            _ws.Cells[_currentRow, _currentCol].Value = 0;
                        }
                        _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _currentCol++;

                        if (_currentCol == _dividendsGrpLst.GroupBy(x => x.wCompNo).Count() + 1) {

                            try {
                                _ws.Cells[_currentRow, _currentCol].Value = _compPerformance.Where(x => x.Item == "SUM_LAST_MTH_AMT" || x.Item == "SUM_CURR_MTH_AMT" || x.Item == "SUM_AVERGAGE_INCREASE" || x.Item == "SUM_COMPANY_INDEX").Sum(x => x.Amt);
                            }
                            catch {

                                _ws.Cells[_currentRow, _currentCol].Value = 0;
                            }
                            _ws.Cells[_currentRow, _currentCol].Style.NumberFormat = "0.0%";
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }
                    }
                    _currentCol = _startCurrentCol;
                    _currentRow++;
                    #endregion

                    #endregion
                    #endregion

                }
                else {
                    _ws.Cells["A" + _startCurrentRow].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                //Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

    }
}