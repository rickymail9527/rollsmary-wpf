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


                //List<GetAccountingMiscItemResult> _itemLst = _info.GetRptAccountingMiscItem(pLocationGrp, pGroup, pYearMth, 'A');
                List<GetAccountingMiscResult> _lst = _info.GetRptAccountingMisc(pLocationGrp, pGroup, pYearMth, 'A');
                List<GetRptAccountingCompSalaryRollingAHKDResult> _rollingLst = _info.GetRptAccountingCompSalaryRollingAHKD(pYearMth, pLocationGrp);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = Lang.typeCOMPSALARYLST_Report;
                _ws.Cells["A2"].Value += " "+pYearMth;
                _ws.Cells["A3"].Value += " "+_info.GetRptFnLocationGrpCName(pLocationGrp);
                _ws.Cells["C2"].Value += " " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["C3"].Value += " " + __compMainName;

                int _startCurrentRow = 5;
                int _startCurrentCol = 0;

                Color _currentHeaderBackColor = Color.Transparent;
                string _currentHeaderName = "";
                string _currentHeaderName2 = "";


                decimal _totalRollingAHKD = _rollingLst.Where(x => _lst.Select(l => l.wCompNo).Distinct().Contains(x.wCompNo)).Sum(x => x.wRollingAPlayHKD) ?? 0;
                decimal _totalDevWage = _rollingLst.Select(x => x.wTotalDevWage).FirstOrDefault() ?? 0;
                //  decimal _currentRowTotal = 0;

                if (_lst != null && _lst.Count() > 0) {
                    int _currentRow = _startCurrentRow;
                    int _currentCol = _startCurrentCol;
                    if (pLocationGrp == "mac01") {
                        #region 會計各館薪金表 澳門


                       

                        _currentHeaderBackColor = Color.DarkGray;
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
                        _ws.Cells[_currentRow, _currentCol].Value = "地點";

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

                        foreach (var _hdrTitle in _compSalaryGrpLst.Where(x=> x.wCompNo == 1051 || x.wCompNo == 1052 || x.wCompNo == 1053).OrderBy(s => s.wSortSeq)) {
                            _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;

                            _ws.Cells[_currentRow, _currentCol + 1].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol + 1].Value = _hdrTitle.wAmt;
                            var compRollingVal = _rollingLst.Where(x => x.wCompNo == _hdrTitle.wCompNo).Select(x => x.wRollingAPlayHKD).FirstOrDefault() ?? 0;


                          
                            _ws.Cells[_currentRow, _currentCol + 3].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _currentCol + 2].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                            _currentRow++;
                        }

                        foreach (var _hdrTitle in _compSalaryGrpLst.Where(x => x.wCompNo < 1000 ).OrderBy(s => s.wSortSeq)) {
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