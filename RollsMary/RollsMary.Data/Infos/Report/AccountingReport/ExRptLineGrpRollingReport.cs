using RollsMary.Share.Resources;
using RollsMary.Share.Global.Constants;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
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
    public class ExRptLineGrpRollingReport : BaseExcelReport, IExcelReport {

        public ExRptLineGrpRollingReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            string pLocationGrp = "";
            string pGroup = "";
            string pYearMth = "";

            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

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

                List<GetRptAccountingLineGrpRollingResult> _lst = _info.GetRptAccountingLineGrpRolling(pYearMth);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = Lang.typeRLINEGRPROLLINGREPORT_Report;
                _ws.Cells["B2"].Value = pYearMth;
                _ws.Cells["J2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["J3"].Value = __compMainName;

                int _startCurrentRow = 5;
                int _startCurrentCol = 0;

                Color _currentHeaderBackColor = Color.Transparent;
                string _currentHeaderName = "";
                decimal _currentRowTotal = 0;

                if (_lst != null && _compLst != null && _lst.Count() > 0 && _compLst.Count() > 0) {
                    string _type = "";


                    #region 各線轉碼
                    _type = "LINEGRP";
                    _currentHeaderBackColor = Color.Yellow;
                    _currentHeaderName = Lang.txtWinLoss;
                    List<GetRptAccountingLineGrpRollingResult> _lineGrpLst = _lst.Where(x => x.wRptSection == _type).OrderBy(x => x.wLineGrp).ToList();

                    //各線轉碼
                    int _currentRow = _startCurrentRow;
                    int _currentCol = _startCurrentCol;
                    int _count = 0;




                    _currentCol = _startCurrentCol;

                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                    _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                    _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_currentRow, _currentCol].Value = Lang.txtLineGrpRolling10K;

                    _currentCol++;
                    _count = _currentCol;

                    // 各線轉碼 Title
                    var _grpColLst = _compLst.ToList().GroupBy(x => new { x.wCompNo, x.wCName, x.wSortSeq })
                        .Select(cl => new {
                            wCompNo = cl.First().wCompNo,
                            wCompName = cl.First().wCName,
                            wSortKey = cl.First().wLocation == "macau" ? 1 : ((cl.First().wLocation == "philippines" || cl.First().wLocation == "manila") ? 2 : (cl.First().wLocation == "australia" ? 3:99) ),
                            wSortSeq = cl.First().wSortSeq,
                            wColumnNo = _count++
                        }).ToList();


                    foreach (var _hdrTitle in _grpColLst.OrderBy(x=>x.wSortKey).ThenBy(s => s.wSortSeq)) {
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _currentHeaderBackColor, _currentHeaderBackColor);
                        _ws.Cells[_currentRow, _currentCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_currentRow, _currentCol].Value = _hdrTitle.wCompName;
                        _currentCol++;
                    }

                    //各線轉碼 Data

                    // 各線轉碼 Grp Data
                    _lst.Where(x => x.wRptSection == _type).OrderBy(x => x.wLineGrp).ToList();
                    var _grpRowLst = _lst.Where(x => x.wRptSection == _type).ToList().GroupBy(x => new { x.wLineGrp })
                        .Select(cl => new {
                            wLineGrp = cl.First().wLineGrp
                        }).ToList();

                    foreach (var _row in _grpRowLst) {
                        _currentCol = _startCurrentCol;
                        _currentRow++;
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells[_currentRow, _currentCol].Value = _row.wLineGrp;

                        // Loop All Company List
                        foreach (var _col in _grpColLst.ToList().OrderBy(s => s.wColumnNo)) {

                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _ws.Cells[_currentRow, _col.wColumnNo].Style.NumberFormat = "#,##0";
                            if (_lineGrpLst.Where(q => q.wLineGrp == _row.wLineGrp && q.wCompNo == _col.wCompNo).Any()) {
                                _ws.Cells[_currentRow, _col.wColumnNo].Value = _lineGrpLst.Where(q => q.wLineGrp == _row.wLineGrp && q.wCompNo == _col.wCompNo).Select(s => s.wRolling).FirstOrDefault();
                            } else {
                                _ws.Cells[_currentRow, _col.wColumnNo].Value = 0;
                            }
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