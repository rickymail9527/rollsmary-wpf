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
    /// 業績分紅表   
    /// </summary>
    public class ExRptIncomeDividendReport : BaseExcelReport, IExcelReport {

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

            try {

                ReportInfo _info = new ReportInfo();

                               
                List<GetAccountingIncomeItemResult> _itemLst = _info.GetRptAccountingIncomeItem(pLocationGrp, pGroup, pYearMth, 'A');
                List<GetAccountingIncomeResult> _lst = _info.GetRptAccountingIncome(pLocationGrp, pGroup, pYearMth, 'A');

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = Lang.typeINCOMEDIVIDENDLST_Report;
                _ws.Cells["B2"].Value = pYearMth;
                _ws.Cells["B3"].Value = _info.GetRptFnLocationGrpCName(pLocationGrp);
                _ws.Cells["J2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["J3"].Value = __compMainName;

                int _startCurrentRow = 5;
                int _startCurrentCol = 0;

                Color _currentHeaderBackColor = Color.Transparent;
                string _currentHeaderName = "";
              //  decimal _currentRowTotal = 0;

                if (_lst != null && _itemLst != null && _lst.Count() > 0 && _itemLst.Count() > 0) {
                    string _type = "";

                    #region 業績分紅
                    int _currentRow = _startCurrentRow;
                    int _currentCol = _startCurrentCol;

                    _currentRow++;
                    _type = "DIVIDENDS";
                    _currentHeaderBackColor = Color.Orange;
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


                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_currentRow, _currentCol].Value = _currentHeaderName;
                    _currentCol++;

                    foreach (var _hdrTitle in _dividendsGrpLst.OrderBy(s => s.wSortSeq)) {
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
                        foreach (var _col in _dividendsLst.Where(q => q.wAccountingIncomeItemRid == _row.RowID).ToList().OrderBy(s => s.wSortSeq).ToList()) {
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