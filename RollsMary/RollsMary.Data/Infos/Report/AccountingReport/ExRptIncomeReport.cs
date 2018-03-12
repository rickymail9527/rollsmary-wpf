using RollsMary.Share.Resources;
using RollsMary.Share.Global.Constants;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;


namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 薪金調整表   
    /// </summary>
    public class ExRptIncomeReport : BaseExcelReport, IExcelReport {

        public ExRptIncomeReport(NameValueCollection valCollect) {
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

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingIncome.xlsx";

            try {

                ReportInfo _info = new ReportInfo();


                List<GetAccountingIncomeItemResult> _itemLst = _info.GetRptAccountingIncomeItem(pLocationGrp, pGroup, pYearMth, 'A');
                List<GetAccountingIncomeResult> _lst = _info.GetRptAccountingIncome(pLocationGrp, pGroup, pYearMth, 'A');

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = Lang.typeINCOMELST_Report;
                _ws.Cells["B2"].Value = pYearMth;
                _ws.Cells["B3"].Value = _info.GetRptFnLocationGrpCName(pLocationGrp);
                _ws.Cells["J2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["J3"].Value = __compMainName;

                int _startCurrentRow = 5;
                int _startCurrentCol = 0;

                Color _currentHeaderBackColor = Color.Transparent;
                string _currentHeaderName = "";
                decimal _currentRowTotal = 0;

                if (_lst != null && _itemLst != null && _lst.Count() > 0 && _itemLst.Count() > 0) {
                    string _type = "";
                    /*
                    IsVisWinLoss = Visibility.Visible;
                    IsVisTips = Visibility.Visible;
                    IsVisTipsDistribute = Visibility.Visible;
                    IsVisExpCard = Visibility.Visible;
                    IsVisOther = Visibility.Visible;

                    if (__curLocationGrp == "philip02") {
                        IsVisCard = Visibility.Collapsed;
                        IsVisWinLossDividends = Visibility.Collapsed;
                        IsVisWynnPointComm = Visibility.Collapsed;
                    } else {
                        IsVisCard = Visibility.Visible;
                        IsVisWynnPointComm = Visibility.Visible;
                        IsVisWinLossDividends = Visibility.Visible;
                    }*/

                    #region 上下數
                    _type = "WINLOSS";
                    _currentHeaderBackColor = Color.Yellow;
                    _currentHeaderName = Lang.txtWinLoss;
                    List<GetAccountingIncomeResult> _winlossLst = _lst.Where(x => x.wAccountingIncomeItemType == _type).OrderBy(x => x.wSortSeq).ToList();

                    //上下數
                    int _currentRow = _startCurrentRow;
                    int _currentCol = _startCurrentCol;

                    // 上下數 Title
                    var _grpLst = _lst.Where(q => q.wAccountingIncomeItemType == _type).ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                        .Select(cl => new {
                            wCompNo = cl.First().wCompNo,
                            wCompName = cl.First().wCompName,
                            wCurrCode = cl.First().wCurrCode,
                            wSortSeq = cl.First().wSortSeq
                        }).ToList();


                    _currentCol = _startCurrentCol;

                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_currentRow, _currentCol].Value = _currentHeaderName;
                    _currentCol++;

                    foreach (var _hdrTitle in _grpLst.OrderBy(s => s.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;

                        _currentCol++;
                    }
                    // Total
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_currentRow, _currentCol].Value = Lang.wTotal;

                    //上下數 Data
                    _currentRow++;
                    foreach (var _row in _itemLst.Where(q => q.wType == _type).ToList().OrderBy(s => s.wSeqNo)) {
                        _currentCol = _startCurrentCol;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Value = _row.wItemCName;
                        _currentCol++;
                        _currentRowTotal = 0;
                        foreach (var _col in _winlossLst.Where(q => q.wAccountingIncomeItemRid == _row.RowID).ToList().OrderBy(s => s.wSortSeq).ToList()) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _col.wAmt;
                            _currentRowTotal += _col.wAmt;
                            _currentCol++;
                        }
                        // Total
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Value = _currentRowTotal;
                        _currentRow++;
                    }
                    #endregion


                    #region 茶資
                    _currentRow++;
                    // 茶資 Title
                    _type = "TIPS";
                    _currentHeaderBackColor = Color.LightBlue;
                    _currentHeaderName = Lang.txtTeaTimeInfo;
                    List<GetAccountingIncomeResult> _tipsLst = _lst.Where(x => x.wAccountingIncomeItemType == _type).OrderBy(x => x.wSortSeq).ToList();


                    var _tipsGrpLst = _lst.Where(q => q.wAccountingIncomeItemType == _type).ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                        .Select(cl => new {
                            wCompNo = cl.First().wCompNo,
                            wCompName = cl.First().wCompName,
                            wCurrCode = cl.First().wCurrCode,
                            wSortSeq = cl.First().wSortSeq
                        }).ToList();

                    _currentCol = _startCurrentCol;


                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_currentRow, _currentCol].Value = _currentHeaderName;
                    _currentCol++;

                    foreach (var _hdrTitle in _tipsGrpLst.OrderBy(s => s.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;

                        _currentCol++;
                    }

                    //茶資 Data
                    _currentRow++;


                    foreach (var _row in _itemLst.Where(q => q.wType == _type).ToList().OrderBy(s => s.wSeqNo)) {

                        _currentCol = _startCurrentCol;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Value = _row.wItemCName;
                        _currentCol++;
                        foreach (var _col in _tipsLst.Where(q => q.wAccountingIncomeItemRid == _row.RowID).ToList().OrderBy(s => s.wSortSeq).ToList()) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _col.wAmt;
                            _currentCol++;
                        }
                        _currentRow++;
                    }

                    #endregion

                    #region 茶資份數
                    _currentRow++;
                    // 茶資 Title
                    _type = "TIPS_DISTRIBUTE";
                    _currentHeaderBackColor = Color.LightBlue;
                    _currentHeaderName = Lang.txtTeaTimeInfoRatio;
                    List<GetAccountingIncomeResult> _tipsDistributeLst = _lst.Where(x => x.wAccountingIncomeItemType == _type).OrderBy(x => x.wSortSeq).ToList();


                    var _tipsDistributeGrpLst = _lst.Where(q => q.wAccountingIncomeItemType == _type).ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                        .Select(cl => new {
                            wCompNo = cl.First().wCompNo,
                            wCompName = cl.First().wCompName,
                            wCurrCode = cl.First().wCurrCode,
                            wSortSeq = cl.First().wSortSeq
                        }).ToList();

                    _currentCol = _startCurrentCol;


                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_currentRow, _currentCol].Value = _currentHeaderName;
                    _currentCol++;

                    foreach (var _hdrTitle in _tipsDistributeGrpLst.OrderBy(s => s.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;

                        _currentCol++;
                    }

                    //茶資份數 Data
                    _currentRow++;


                    foreach (var _row in _itemLst.Where(q => q.wType == _type).ToList().OrderBy(s => s.wSeqNo)) {

                        _currentCol = _startCurrentCol;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Value = _row.wItemCName;
                        _currentCol++;
                        foreach (var _col in _tipsDistributeLst.Where(q => q.wAccountingIncomeItemRid == _row.RowID).ToList().OrderBy(s => s.wSortSeq).ToList()) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _col.wAmt;
                            _currentCol++;
                        }
                        _currentRow++;
                    }

                    #endregion

                    if (pLocationGrp != "philip02") {
                        #region 刷卡數

                        _currentRow++;
                        _type = "CARD";
                        _currentHeaderBackColor = Color.Orange;
                        _currentHeaderName = Lang.txtCardAmount;
                        List<GetAccountingIncomeResult> _cardLst = _lst.Where(x => x.wAccountingIncomeItemType == _type).OrderBy(x => x.wSortSeq).ToList();

                        var _cardGrpLst = _lst.Where(q => q.wAccountingIncomeItemType == _type).ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                            .Select(cl => new {
                                wCompNo = cl.First().wCompNo,
                                wCompName = cl.First().wCompName,
                                wCurrCode = cl.First().wCurrCode,
                                wSortSeq = cl.First().wSortSeq
                            }).ToList();

                        _currentCol = _startCurrentCol;


                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Value = _currentHeaderName;
                        _currentCol++;

                        foreach (var _hdrTitle in _cardGrpLst.OrderBy(s => s.wSortSeq)) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;

                            _currentCol++;
                        }

                        // Data
                        _currentRow++;
                        foreach (var _row in _itemLst.Where(q => q.wType == _type).ToList().OrderBy(s => s.wSeqNo)) {
                            _currentCol = _startCurrentCol;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _row.wItemCName;
                            _currentCol++;
                            foreach (var _col in _cardLst.Where(q => q.wAccountingIncomeItemRid == _row.RowID).ToList().OrderBy(s => s.wSortSeq).ToList()) {
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Value = _col.wAmt;
                                _currentCol++;
                            }
                            _currentRow++;
                        }
                        #endregion
                    }


                    #region 咭消費數
                    _currentRow++;
                    _type = "EXPENSECARD";
                    _currentHeaderBackColor = Color.PaleGreen;
                    _currentHeaderName = Lang.txtExpenseCardAmount;
                    List<GetAccountingIncomeResult> _expensecardLst = _lst.Where(x => x.wAccountingIncomeItemType == _type).OrderBy(x => x.wSortSeq).ToList();

                    var _expensecardGrpLst = _lst.Where(q => q.wAccountingIncomeItemType == _type).ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                        .Select(cl => new {
                            wCompNo = cl.First().wCompNo,
                            wCompName = cl.First().wCompName,
                            wCurrCode = cl.First().wCurrCode,
                            wSortSeq = cl.First().wSortSeq
                        }).ToList();

                    _currentCol = _startCurrentCol;


                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_currentRow, _currentCol].Value = _currentHeaderName;
                    _currentCol++;

                    foreach (var _hdrTitle in _expensecardGrpLst.OrderBy(s => s.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;

                        _currentCol++;
                    }

                    // Data
                    _currentRow++;
                    foreach (var _row in _itemLst.Where(q => q.wType == _type).ToList().OrderBy(s => s.wSeqNo)) {
                        _currentCol = _startCurrentCol;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Value = _row.wItemCName;
                        _currentCol++;
                        foreach (var _col in _expensecardLst.Where(q => q.wAccountingIncomeItemRid == _row.RowID).ToList().OrderBy(s => s.wSortSeq).ToList()) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _col.wAmt;
                            _currentCol++;
                        }
                        _currentRow++;
                    }

                    #endregion
                    if (pLocationGrp != "philip02") {                       
                        #region 賣永利積分佣金
                        _currentRow++;
                        _type = "WYNN_POINT_COMM";
                        _currentHeaderBackColor = Color.YellowGreen;
                        _currentHeaderName = Lang.txtBuyWynnPointComm;
                        List<GetAccountingIncomeResult> _wynnPointCommLst = _lst.Where(x => x.wAccountingIncomeItemType == _type).OrderBy(x => x.wSortSeq).ToList();

                        var _wynnPointCommGrpLst = _lst.Where(q => q.wAccountingIncomeItemType == _type).ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                            .Select(cl => new {
                                wCompNo = cl.First().wCompNo,
                                wCompName = cl.First().wCompName,
                                wCurrCode = cl.First().wCurrCode,
                                wSortSeq = cl.First().wSortSeq
                            }).ToList();

                        _currentCol = _startCurrentCol;


                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Value = _currentHeaderName;
                        _currentCol++;

                        foreach (var _hdrTitle in _wynnPointCommGrpLst.OrderBy(s => s.wSortSeq)) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;

                            _currentCol++;
                        }

                        // Data
                        _currentRow++;
                        foreach (var _row in _itemLst.Where(q => q.wType == _type).ToList().OrderBy(s => s.wSeqNo)) {
                            _currentCol = _startCurrentCol;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _row.wItemCName;
                            _currentCol++;
                            foreach (var _col in _wynnPointCommLst.Where(q => q.wAccountingIncomeItemRid == _row.RowID).ToList().OrderBy(s => s.wSortSeq).ToList()) {
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Value = _col.wAmt;
                                _currentCol++;
                            }
                            _currentRow++;
                        }

                        #endregion

                        #region (外勤+司機)殺數分紅份數
                        _currentRow++;
                        _type = "WINLOSS_DIVIDENDS";
                        _currentHeaderBackColor = Color.YellowGreen;
                        _currentHeaderName = Lang.txtWinLossDividendsAmount;
                        List<GetAccountingIncomeResult> _winlossDividendsCommLst = _lst.Where(x => x.wAccountingIncomeItemType == _type).OrderBy(x => x.wSortSeq).ToList();

                        var _winlossDividendsCommGrpLst = _lst.Where(q => q.wAccountingIncomeItemType == _type).ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                            .Select(cl => new {
                                wCompNo = cl.First().wCompNo,
                                wCompName = cl.First().wCompName,
                                wCurrCode = cl.First().wCurrCode,
                                wSortSeq = cl.First().wSortSeq
                            }).ToList();

                        _currentCol = _startCurrentCol;


                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Value = _currentHeaderName;
                        _currentCol++;

                        foreach (var _hdrTitle in _winlossDividendsCommGrpLst.OrderBy(s => s.wSortSeq)) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;

                            _currentCol++;
                        }

                        // Data
                        _currentRow++;
                        foreach (var _row in _itemLst.Where(q => q.wType == _type).ToList().OrderBy(s => s.wSeqNo)) {
                            _currentCol = _startCurrentCol;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _row.wItemCName;
                            _currentCol++;
                            foreach (var _col in _winlossDividendsCommLst.Where(q => q.wAccountingIncomeItemRid == _row.RowID).ToList().OrderBy(s => s.wSortSeq).ToList()) {
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Value = _col.wAmt;
                                _currentCol++;
                            }
                            _currentRow++;
                        }
                        #endregion

                    } else {
                        #region 底薪
                        _currentRow++;
                        _type = "SALARY";
                        List<GetAccountingIncomeResult> _salaryLst = _lst.Where(x => x.wAccountingIncomeItemType == _type).OrderBy(x => x.wSortSeq).ToList();
                        
                        _currentHeaderBackColor = Color.LightGoldenrodYellow;
                        _currentHeaderName = Lang.txtBasicSalary;
                        
                        /*
                        var _winlossDividendsCommGrpLst = _lst.Where(q => q.wAccountingIncomeItemType == _type).ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wCurrCode, x.wSortSeq })
                            .Select(cl => new {
                                wCompNo = cl.First().wCompNo,
                                wCompName = cl.First().wCompName,
                                wCurrCode = cl.First().wCurrCode,
                                wSortSeq = cl.First().wSortSeq
                            }).ToList();
                            */

                        _currentCol = _startCurrentCol;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Value = _currentHeaderName;
                        _currentCol++;

                        /*
                        foreach (var _hdrTitle in _winlossDividendsCommGrpLst.OrderBy(s => s.wSortSeq)) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;

                            _currentCol++;
                        }
                        */
                        // Data
                        _currentRow++;
                        foreach (var _row in _itemLst.Where(q => q.wType == _type).ToList().OrderBy(s => s.wSeqNo)) {
                            _currentCol = _startCurrentCol;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _row.wItemCName;
                            _currentCol++;
                            foreach (var _col in _salaryLst.Where(q => q.wAccountingIncomeItemRid == _row.RowID).ToList().OrderBy(s => s.wSortSeq).ToList()) {
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Value = _col.wAmt;
                                _currentCol++;
                            }
                            _currentRow++;
                        }
                        #endregion
                    }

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