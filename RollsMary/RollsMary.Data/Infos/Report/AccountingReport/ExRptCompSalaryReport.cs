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
    /// 會計各館薪金   
    /// </summary>
    public class ExRptCompSalaryReport : BaseExcelReport, IExcelReport {

        public ExRptCompSalaryReport(NameValueCollection valCollect) {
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

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingCompSalary.xlsx";

            try {

                ReportInfo _info = new ReportInfo();



                List<GetAccountingMiscResult> _lst = _info.GetRptAccountingMisc(pLocationGrp, pGroup, pYearMth, 'A');


                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = Lang.typeCOMPSALARYLST_Report;
                _ws.Cells["A1"].Style.Font.Size = 22 * 20;
                _ws.Cells["A2"].Value = Lang.txtPeriod + " :" + pYearMth;
                _ws.Cells["A2"].Style.Font.Size = 12 * 20;
                _ws.Cells["A3"].Value = Lang.txtArea + " :" + _info.GetRptFnLocationGrpCName(pLocationGrp);
                _ws.Cells["A3"].Style.Font.Size = 12 * 20;
                _ws.Cells["C2"].Value = Lang.txtPrintDate + " :" + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["C2"].Style.Font.Size = 12 * 20;
                _ws.Cells["C3"].Value = Lang.txtRptPrintLocation + " :" + __compMainName;
                _ws.Cells["C3"].Style.Font.Size = 12 * 20;
            

                int _startCurrentRow = 4;
                int _startCurrentCol = 0;
                int _maxCurrentCol = 0;

                Color _currentHeaderBackColor = Color.Transparent;
                _currentHeaderBackColor = Color.DarkGray;

                //  decimal _currentRowTotal = 0;

                if (_lst != null && _lst.Count() > 0) {
                    int _currentRow = _startCurrentRow;
                    int _currentCol = _startCurrentCol;
                    if (pLocationGrp == "mac01") {
                        #region 會計各館薪金表 澳門
                        //_ws.Clear();
                        List<GetRptAccountingCompSalaryRollingAHKDResult> _rollingLst = _info.GetRptAccountingCompSalaryRollingAHKD(pYearMth, pLocationGrp);
                        decimal _totalRollingAHKD = _rollingLst.Where(x => _lst.Select(l => l.wCompNo).Distinct().Contains(x.wCompNo)).Sum(x => x.wRollingAPlayHKD) ?? 0;
                        decimal _totalDevWage = _rollingLst.Select(x => x.wTotalDevWage).FirstOrDefault() ?? 0;


                        //_currentHeaderBackColor = Color.DarkGray;
                        List<GetAccountingMiscResult> _compSalaryLst = _lst.OrderBy(x => x.wSortSeq).ToList();

                        var _compSalaryGrpLst = _lst.ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wAmt, x.wSortSeq })
                            .Select(cl => new {
                                wCompNo = cl.First().wCompNo,
                                wCompName = cl.First().wCompName,
                                wAmt = cl.First().wAmt,
                                wSortSeq = cl.First().wSortSeq
                            }).ToList();

                        _currentCol = _startCurrentCol;


                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Value = Lang.wLocation;

                        _ws.Cells[_currentRow, _currentCol + 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol + 1].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol + 1].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol + 1].Value = "少玲報數";
                        _ws.Cells[_currentRow, _currentCol + 2].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol + 2].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol + 3].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol + 3].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                        _ws.Cells[_currentRow, _currentCol + 3].Value = "承担集團員工後報入月結數";
                        _ws.Cells[_currentRow + 1, _currentCol + 2].Value = _compSalaryGrpLst.Where(x => x.wCompNo < 1000 || x.wCompNo == 1051 || x.wCompNo == 1052 || x.wCompNo == 1053).Sum(x => x.wAmt);

                        _currentRow++;

                        foreach (var _hdrTitle in _compSalaryGrpLst.Where(x => x.wCompNo == 1051 || x.wCompNo == 1052 || x.wCompNo == 1053).OrderBy(s => s.wSortSeq)) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;

                            _ws.Cells[_currentRow, _currentCol + 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol + 1].Value = _hdrTitle.wAmt;
                            var compRollingVal = _rollingLst.Where(x => x.wCompNo == _hdrTitle.wCompNo).Select(x => x.wRollingAPlayHKD).FirstOrDefault() ?? 0;



                            _ws.Cells[_currentRow, _currentCol + 3].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol + 2].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                            _currentRow++;
                        }

                        foreach (var _hdrTitle in _compSalaryGrpLst.Where(x => x.wCompNo < 1000).OrderBy(s => s.wSortSeq)) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;

                            _ws.Cells[_currentRow, _currentCol + 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol + 1].Value = _hdrTitle.wAmt;
                            var compRollingVal = _rollingLst.Where(x => x.wCompNo == _hdrTitle.wCompNo).Select(x => x.wRollingAPlayHKD).FirstOrDefault() ?? 0;


                            if (_hdrTitle.wCompNo != 1051 && _hdrTitle.wCompNo != 1052 && _hdrTitle.wCompNo != 1053) {

                                try {
                                    _ws.Cells[_currentRow, _currentCol + 3].Value = _totalDevWage * (compRollingVal / _totalRollingAHKD);
                                }
                                catch {

                                    _ws.Cells[_currentRow, _currentCol + 3].Value = 0;
                                }

                            }
                            _ws.Cells[_currentRow, _currentCol + 3].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol + 2].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                            _currentRow++;
                        }

                        _currentRow++;
                        _ws.Cells[_currentRow, _currentCol + 2].Value = _compSalaryGrpLst.Where(x => x.wCompNo > 1000 && x.wCompNo != 1051 && x.wCompNo != 1052 && x.wCompNo != 1053).Sum(x => x.wAmt);
                        foreach (var _hdrTitle in _compSalaryGrpLst.Where(x => x.wCompNo > 1000 && x.wCompNo != 1051 && x.wCompNo != 1052 && x.wCompNo != 1053).OrderBy(s => s.wSortSeq)) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;

                            _ws.Cells[_currentRow, _currentCol + 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol + 1].Value = _hdrTitle.wAmt;
                            _ws.Cells[_currentRow, _currentCol + 2].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _currentRow++;
                        }

                        for (int i = 0; i < 4; i++) {
                           
                            _ws.Columns[i].Style.Font.Size = 12 * 20;
                           
                        }

                        _ws.Cells["A1"].Style.Font.Size = 22 * 20;

                        #endregion
                    }
                    else if (pLocationGrp == "philip02") {
                        #region  會計各館薪金表 馬尼拉
                        List<GetAccountingMiscItemResult> _itemLst = _info.GetRptAccountingMiscItem(pLocationGrp, pGroup, pYearMth, 'A');

                        _ws.Clear();
                        _ws.Cells["A1"].Value = Lang.typeCOMPSALARYLST_Report;
                        _ws.Cells["A1"].Style.Font.Size = 22 * 20;
                        _ws.Cells["A1"].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells["A1"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells["A2"].Value = Lang.txtPeriod + " :" + pYearMth;
                        _ws.Cells["A2"].Style.Font.Size = 12 * 20;
                        _ws.Cells["A3"].Value = Lang.txtArea + " :" + _info.GetRptFnLocationGrpCName(pLocationGrp);
                        _ws.Cells["A3"].Style.Font.Size = 12 * 20;
                        _ws.Cells["D2"].Value = Lang.txtPrintDate + " :" + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["D2"].Style.Font.Size = 12 * 20;
                        _ws.Cells["D3"].Value = Lang.txtRptPrintLocation + " :" + __compMainName;
                        _ws.Cells["D3"].Style.Font.Size = 12 * 20;

                        CellRange _mergedTitle = _ws.Cells.GetSubrange("A1", "F1");
                        _mergedTitle.Merged = true;

                        CellRange _mergedPeriod = _ws.Cells.GetSubrange("A2", "B2");
                        _mergedPeriod.Merged = true;

                        CellRange _mergedLocation = _ws.Cells.GetSubrange("A3", "B3");
                        _mergedLocation.Merged = true;

                        CellRange _mergedPrintDate = _ws.Cells.GetSubrange("D2", "E2");
                        _mergedPrintDate.Merged = true;

                        CellRange _mergedPrintLocation = _ws.Cells.GetSubrange("D3", "E3");
                        _mergedPrintLocation.Merged = true;

                        //PHP Title
                        _ws.Cells[_currentRow, _currentCol].Value = Lang.wLocation;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _currentCol++;
                        foreach (var _hdrTitle in _itemLst.Where(x => x.wType == "SALARY_PHP").OrderBy(x => x.wSeqNo)) {
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wItemCName;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _currentCol++;
                        }
                        _ws.Cells[_currentRow, _currentCol].Value = Lang.txtTotalNum;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        if (_currentCol > _maxCurrentCol) {
                            _maxCurrentCol = _currentCol;
                        }
                        _currentCol = _startCurrentCol;

                        _currentRow++;
                        //PHP Data
                        foreach (var _compName in _lst.Where(x => x.wAccountingMiscItemType == "SALARY_PHP" && x.wCurrCode == "PHP").GroupBy(x => new {
                            x.wCompNo,
                            x.wCompName,
                            x.wSortSeq
                        }).Select(x => new {
                            x.Key.wCompName,
                            x.Key.wCompNo,
                            x.Key.wSortSeq,
                            _sumAmt = x.Sum(s => s.wAmt)
                        }).OrderBy(x => x.wSortSeq).ToList()) {

                            _ws.Cells[_currentRow, _currentCol].Value = _compName.wCompName;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            // _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _currentCol++;

                            var _valLst = _lst.Where(x => x.wAccountingMiscItemType == "SALARY_PHP" && x.wCurrCode == "PHP" && x.wCompNo == _compName.wCompNo).
                                Join(_itemLst.Where(x => x.wType == "SALARY_PHP"), a => a.wAccountingMiscItemRid, b => b.RowID, (a, b) => new {
                                    a.wCompNo,
                                    a.wCompName,
                                    a.wAmt,
                                    a.wSortSeq,
                                    _itemSeqNo = b.wSeqNo
                                }).Where(x => x.wCompNo == _compName.wCompNo).
                                OrderBy(x => x._itemSeqNo).ToList();
                            foreach (var _val in _valLst) {
                                _ws.Cells[_currentRow, _currentCol].Value = _val.wAmt;
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _currentCol++;
                            }
                            _ws.Cells[_currentRow, _currentCol].Value = _compName._sumAmt;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _currentCol = _startCurrentCol;

                            _currentRow++;
                        }
                        //PHP Col Data total
                        _ws.Cells[_currentRow, _currentCol].Value = Lang.txtTotalNum;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        // _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _currentCol++;
                        foreach (var _val in _lst.Where(x => x.wAccountingMiscItemType == "SALARY_PHP" && x.wCurrCode == "PHP").
                            Join(_itemLst.Where(x => x.wType == "SALARY_PHP"), a => a.wAccountingMiscItemRid, b => b.RowID, (a, b) => new {
                                a.wAccountingMiscItemCd,
                                a.wAmt,
                                _itemSeqNo = b.wSeqNo
                            }).GroupBy(x => new {
                                x.wAccountingMiscItemCd,
                                x._itemSeqNo
                            }).Select(x => new {
                                x.Key.wAccountingMiscItemCd,
                                _sumAmt = x.Sum(s => s.wAmt),
                                x.Key._itemSeqNo
                            }).OrderBy(x => x._itemSeqNo).ToList()) {
                            _ws.Cells[_currentRow, _currentCol].Value = _val._sumAmt;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _currentCol++;
                        }
                        _ws.Cells[_currentRow, _currentCol].Value = _lst.Where(x => x.wAccountingMiscItemType == "SALARY_PHP" && x.wCurrCode == "PHP").Sum(x => x.wAmt);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _currentCol = _startCurrentCol;
                        _currentRow++;
                        _currentRow++;



                        //HKD Title
                        _ws.Cells[_currentRow, _currentCol].Value = Lang.wLocation;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _currentCol++;
                        foreach (var _hdrTitle in _itemLst.Where(x => x.wType == "SALARY_HKD").OrderBy(x => x.wSeqNo)) {
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wItemCName;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _currentCol++;
                        }
                        _ws.Cells[_currentRow, _currentCol].Value = Lang.txtTotalNum;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        if (_currentCol > _maxCurrentCol) {
                            _maxCurrentCol = _currentCol;
                        }
                        _currentCol = _startCurrentCol;
                        _currentRow++;
                        //HKD Data
                        foreach (var _compName in _lst.Where(x => x.wAccountingMiscItemType == "SALARY_HKD" && x.wCurrCode == "HKD").GroupBy(x => new {
                            x.wCompNo,
                            x.wCompName,
                            x.wSortSeq
                        }).Select(x => new {
                            x.Key.wCompName,
                            x.Key.wCompNo,
                            x.Key.wSortSeq,
                            _sumAmt = x.Sum(s => s.wAmt)
                        }).OrderBy(x => x.wSortSeq).ToList()) {

                            _ws.Cells[_currentRow, _currentCol].Value = _compName.wCompName;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            //_ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _currentCol++;

                            var _valLst = _lst.Where(x => x.wAccountingMiscItemType == "SALARY_HKD" && x.wCurrCode == "HKD" && x.wCompNo == _compName.wCompNo).
                                Join(_itemLst.Where(x => x.wType == "SALARY_HKD"), a => a.wAccountingMiscItemRid, b => b.RowID, (a, b) => new {
                                    a.wCompNo,
                                    a.wCompName,
                                    a.wAmt,
                                    a.wSortSeq,
                                    _itemSeqNo = b.wSeqNo
                                }).Where(x => x.wCompNo == _compName.wCompNo).
                                OrderBy(x => x._itemSeqNo).ToList();
                            foreach (var _val in _valLst) {
                                _ws.Cells[_currentRow, _currentCol].Value = _val.wAmt;
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _currentCol++;
                            }
                            _ws.Cells[_currentRow, _currentCol].Value = _compName._sumAmt;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _currentCol = _startCurrentCol;
                            _currentRow++;
                        }
                        //HKD Col Data total
                        _ws.Cells[_currentRow, _currentCol].Value = Lang.txtTotalNum;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        // _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _currentCol++;
                        foreach (var _val in _lst.Where(x => x.wAccountingMiscItemType == "SALARY_HKD" && x.wCurrCode == "HKD").
                            Join(_itemLst.Where(x => x.wType == "SALARY_HKD"), a => a.wAccountingMiscItemRid, b => b.RowID, (a, b) => new {
                                a.wAccountingMiscItemCd,
                                a.wAmt,
                                _itemSeqNo = b.wSeqNo
                            }).GroupBy(x => new {
                                x.wAccountingMiscItemCd,
                                x._itemSeqNo
                            }).Select(x => new {
                                x.Key.wAccountingMiscItemCd,
                                _sumAmt = x.Sum(s => s.wAmt),
                                x.Key._itemSeqNo
                            }).OrderBy(x => x._itemSeqNo).ToList()) {
                            _ws.Cells[_currentRow, _currentCol].Value = _val._sumAmt;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _currentCol++;
                        }
                        _ws.Cells[_currentRow, _currentCol].Value = _lst.Where(x => x.wAccountingMiscItemType == "SALARY_HKD" && x.wCurrCode == "HKD").Sum(x => x.wAmt);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _currentCol = _startCurrentCol;
                        _currentRow++;
                        _currentRow++;

                        //CNY Title
                        _ws.Cells[_currentRow, _currentCol].Value = Lang.wLocation;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _currentCol++;
                        foreach (var _hdrTitle in _itemLst.Where(x => x.wType == "SALARY_CNY").OrderBy(x => x.wSeqNo)) {
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wItemCName;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _currentCol++;
                        }
                        _ws.Cells[_currentRow, _currentCol].Value = Lang.txtTotalNum;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        if (_currentCol > _maxCurrentCol) {
                            _maxCurrentCol = _currentCol;
                        }
                        _currentCol = _startCurrentCol;

                        _currentRow++;
                        //CNY Data
                        foreach (var _compName in _lst.Where(x => x.wAccountingMiscItemType == "SALARY_CNY" && x.wCurrCode == "CNY").GroupBy(x => new {
                            x.wCompNo,
                            x.wCompName,
                            x.wSortSeq
                        }).Select(x => new {
                            x.Key.wCompName,
                            x.Key.wCompNo,
                            x.Key.wSortSeq,
                            _sumAmt = x.Sum(s => s.wAmt)
                        }).OrderBy(x => x.wSortSeq).ToList()) {

                            _ws.Cells[_currentRow, _currentCol].Value = _compName.wCompName;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            //_ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                            _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _currentCol++;

                            var _valLst = _lst.Where(x => x.wAccountingMiscItemType == "SALARY_CNY" && x.wCurrCode == "CNY" && x.wCompNo == _compName.wCompNo).
                                Join(_itemLst.Where(x => x.wType == "SALARY_CNY"), a => a.wAccountingMiscItemRid, b => b.RowID, (a, b) => new {
                                    a.wCompNo,
                                    a.wCompName,
                                    a.wAmt,
                                    a.wSortSeq,
                                    _itemSeqNo = b.wSeqNo
                                }).Where(x => x.wCompNo == _compName.wCompNo).
                                OrderBy(x => x._itemSeqNo).ToList();
                            foreach (var _val in _valLst) {
                                _ws.Cells[_currentRow, _currentCol].Value = _val.wAmt;
                                _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _currentCol++;

                            }
                            _ws.Cells[_currentRow, _currentCol].Value = _compName._sumAmt;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _currentCol = _startCurrentCol;

                            _currentRow++;
                        }
                        //CNY Col Data total
                        _ws.Cells[_currentRow, _currentCol].Value = Lang.txtTotalNum;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        //_ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _currentCol++;
                        foreach (var _val in _lst.Where(x => x.wAccountingMiscItemType == "SALARY_CNY" && x.wCurrCode == "CNY").
                            Join(_itemLst.Where(x => x.wType == "SALARY_CNY"), a => a.wAccountingMiscItemRid, b => b.RowID, (a, b) => new {
                                a.wAccountingMiscItemCd,
                                a.wAmt,
                                _itemSeqNo = b.wSeqNo
                            }).GroupBy(x => new {
                                x.wAccountingMiscItemCd,
                                x._itemSeqNo
                            }).Select(x => new {
                                x.Key.wAccountingMiscItemCd,
                                _sumAmt = x.Sum(s => s.wAmt),
                                x.Key._itemSeqNo
                            }).OrderBy(x => x._itemSeqNo).ToList()) {
                            _ws.Cells[_currentRow, _currentCol].Value = _val._sumAmt;
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _currentCol++;
                        }
                        _ws.Cells[_currentRow, _currentCol].Value = _lst.Where(x => x.wAccountingMiscItemType == "SALARY_CNY" && x.wCurrCode == "CNY").Sum(x => x.wAmt);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _currentCol = _startCurrentCol;
                        _currentRow++;
                        _currentRow++;


                        //col format
                        _ws.Columns[0].Width = 32 * 256;
                        _ws.Columns[0].Style.Font.Size = 12 * 20;

                        for (int i = 1; i <= _maxCurrentCol; i++) {
                            _ws.Columns[i].AutoFit();
                           _ws.Columns[i].Width = 28 * 256;
                            _ws.Columns[i].Style.Font.Size = 12 * 20;
                        }

                      
                        #endregion

                    }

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