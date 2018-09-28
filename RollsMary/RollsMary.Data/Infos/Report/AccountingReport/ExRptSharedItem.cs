using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptSharedItem : BaseExcelReport, IExcelReport {
        public ExRptSharedItem(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            int _tenThousand = 10000;
            int _specialBaseUnit = 100000000;

            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            //string _locationGrpCName = "";

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingSharedItem.xlsx";
            __excel = ExcelFile.Load(_templatePath);
            ExcelWorksheet _ws = __excel.Worksheets[0];
            int headerCol = 0;
            int _tempStartRowNum = 4;
            Color _tempbackColor;
            Color _tempcolBcolCbackColor;

            try {


                ReportInfo _info = new ReportInfo();
                if (pLocationGrp == "mac01") {
                    #region 各項攤分 澳門
                    _ws.Clear();
                    //info
                    CellRange _mergedRange = _ws.Cells.GetSubrangeAbsolute(0, headerCol, 0, headerCol + 3);
                    _mergedRange.Merged = true;

                    _ws.Cells["A1"].Value = Lang.typeRACCOUNTINGSHAREDITEM_Report;
                    _ws.Cells["A1"].Style.Font.Size = 22 * 20;
                    _ws.Cells["A1"].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells["A1"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                    _ws.Cells["A2"].Value = Lang.txtAccountingPeriod + " :" + pYearMth;
                    _ws.Cells["A2"].Style.Font.Size = 12 * 20;
                    _ws.Cells["A3"].Value = Lang.txtArea + " :" + _info.GetRptFnLocationGrpCName(pLocationGrp); ;
                    _ws.Cells["A3"].Style.Font.Size = 12 * 20;
                    _ws.Cells["F2"].Value = Lang.txtPrintDate + " :" + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["F2"].Style.Font.Size = 12 * 20;
                    _ws.Cells["F3"].Value = Lang.txtRptPrintLocation + " :" + __compMainName;
                    _ws.Cells["F3"].Style.Font.Size = 12 * 20;

                    List<GetRptAccountingShareExpByCompResult> _lstMisc = _info.GetRptAccountingShareExpByComp(pYearMth, pLocationGrp);
                    if (_lstMisc.Any()) {
                        bool _isYellow = false;

                        // Title
                        foreach (GetRptAccountingShareExpByCompResult _hdr in _lstMisc.Where(q => q.wTranType == "MAIN").OrderBy(s => s.wGrpSeqNo).ToList()) {
                            if (_isYellow) {
                                _tempbackColor = Color.FromArgb(255, 255, 204);  //Yellow
                                _tempcolBcolCbackColor = _tempbackColor;
                                _isYellow = false;
                            } else {
                                _tempbackColor = Color.FromArgb(204, 255, 204);   // Green
                                _tempcolBcolCbackColor = _tempbackColor;
                                _isYellow = true;
                            }
                            _ws.Columns[headerCol].Width = 6000;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Color = Color.Black;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.WrapText = true;
                            _ws.Cells[_tempStartRowNum, headerCol].Value = _hdr.wGrpName;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.None);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.None);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.None);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                            headerCol++;
                        }


                        //賬房包佣+消費折現沉殿數
                        if (_lstMisc.Where(q => q.wTranType == "MAIN" && q.wGrp == "EXPDISCOUNT_GRP").Any()) {
                            GetRptAccountingShareExpByCompResult _rec = _lstMisc.Where(q => q.wTranType == "MAIN" && q.wGrp == "EXPDISCOUNT_GRP").FirstOrDefault();
                            headerCol += 3;
                            _ws.Columns[headerCol].Width = 6000;
                            _ws.Cells[_tempStartRowNum, headerCol].Value = _rec.wGrpName;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.WrapText = true;

                            headerCol++;
                            _ws.Cells[_tempStartRowNum, headerCol].Value = _rec.wAmt;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.None);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.None);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.None);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.None);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(255, 153, 204), Color.FromArgb(255, 153, 204));
                        }

                        // Data
                        headerCol = 0;
                        _tempStartRowNum++;
                        foreach (GetRptAccountingShareExpByCompResult _hdr in _lstMisc.Where(q => q.wTranType == "MAIN").OrderBy(s => s.wGrpSeqNo).ToList()) {
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Color = Color.Black;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                            _ws.Cells[_tempStartRowNum, headerCol].Value = _hdr.wAmt;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            headerCol++;
                        }
                        headerCol += 2;
                        //A轉碼數(萬)
                        _ws.Columns[headerCol].Width = 6000;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.WrapText = true;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = _lstMisc.Where(q => q.wTranType == "SUB-MAIN" && q.wGrp == "ROLLING").Select(s => s.wGrpName).FirstOrDefault();
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.None);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.None);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.None);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.None);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(255, 153, 204), Color.FromArgb(255, 153, 204));



                        headerCol = 0;
                        var _grpCompLst = _lstMisc.Where(q => q.wTranType == "SUB-MAIN" && q.wGrp == "ROLLING").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wSortSeq })
                        .Select(cl => new {
                            wCompNo = cl.First().wCompNo,
                            wCompName = cl.First().wCompName,
                            wSortSeq = cl.First().wSortSeq
                        }).ToList();

                        foreach (var _compRec in _grpCompLst.OrderBy(o => o.wSortSeq)) {
                            headerCol = 0; ;
                            _tempStartRowNum++;
                            foreach (GetRptAccountingShareExpByCompResult _dtl in _lstMisc.Where(q => q.wTranType == "MAIN").OrderBy(s => s.wGrpSeqNo).ToList()) {

                                _ws.Cells[_tempStartRowNum, headerCol].Value = _lstMisc.Where(q => q.wTranType == "EXPBYCOMP" && q.wGrp == _dtl.wGrp && q.wCompNo == _compRec.wCompNo).Select(s => s.wAmt).FirstOrDefault();
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Color = Color.Black;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                headerCol++;
                            }
                            // Comp Name
                            _ws.Columns[headerCol].Width = 6000;
                            _ws.Cells[_tempStartRowNum, headerCol].Value = _compRec.wCompName;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Color = Color.Black;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.WrapText = true;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;

                            // Ratio 
                            headerCol++;
                            if (_lstMisc.Where(q => q.wTranType == "SUB-MAIN" && q.wGrp == "ROLLING_RATIO" && q.wCompNo == _compRec.wCompNo).Any()) {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = _lstMisc.Where(q => q.wTranType == "SUB-MAIN" && q.wGrp == "ROLLING_RATIO" && q.wCompNo == _compRec.wCompNo).Select(s => s.wAmt).FirstOrDefault() / _specialBaseUnit;

                                _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "0.00%";
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Color = Color.Black;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            }
                            // Rolling
                            headerCol++;
                            if (_lstMisc.Where(q => q.wTranType == "SUB-MAIN" && q.wGrp == "ROLLING" && q.wCompNo == _compRec.wCompNo).Any()) {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = _lstMisc.Where(q => q.wTranType == "SUB-MAIN" && q.wGrp == "ROLLING" && q.wCompNo == _compRec.wCompNo).Select(s => s.wAmt).FirstOrDefault() / _tenThousand;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Color = Color.Black;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            }
                            // Discounted Rolling
                            headerCol += 2;
                            if (_lstMisc.Where(q => q.wTranType == "SUB-MAIN" && q.wGrp == "ROLLING_DISC" && q.wCompNo == _compRec.wCompNo).Any()) {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = _lstMisc.Where(q => q.wTranType == "SUB-MAIN" && q.wGrp == "ROLLING_DISC" && q.wCompNo == _compRec.wCompNo).Select(s => s.wAmt).FirstOrDefault();
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Color = Color.Black;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            }



                        }
                        headerCol--;
                        _tempStartRowNum++;
                        if (_lstMisc.Where(q => q.wTranType == "SUB-MAIN" && q.wGrp == "ROLLING").Any()) {
                            _ws.Cells[_tempStartRowNum, headerCol].Value = _lstMisc.Where(q => q.wTranType == "SUB-MAIN" && q.wGrp == "ROLLING").Sum(s => s.wAmt) / _tenThousand;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Color = Color.Black;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        }
                    } else {
                        _ws.Cells["A" + _tempStartRowNum].Value = Lang.txtMsgNoRecord;
                    }

                    #endregion
                } else if (pLocationGrp == "philip02") {
                    // Waiting for data sources/flow 
                    #region 各項攤分 馬尼拉
                    _ws.Clear();
                    //info
                    CellRange _mergedRange = _ws.Cells.GetSubrangeAbsolute(0, headerCol, 0, headerCol + 3);
                    _mergedRange.Merged = true;

                    _ws.Cells["A1"].Value = Lang.typeRACCOUNTINGSHAREDITEM_Report;
                    _ws.Cells["A1"].Style.Font.Size = 22 * 20;
                    _ws.Cells["A1"].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells["A1"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                    _ws.Cells["A2"].Value = Lang.txtAccountingPeriod + " :" + pYearMth;
                    _ws.Cells["A2"].Style.Font.Size = 12 * 20;
                    _ws.Cells["A3"].Value = Lang.txtArea + " :" + _info.GetRptFnLocationGrpCName(pLocationGrp); ;
                    _ws.Cells["A3"].Style.Font.Size = 12 * 20;
                    _ws.Cells["F2"].Value = Lang.txtPrintDate + " :" + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["F2"].Style.Font.Size = 12 * 20;
                    _ws.Cells["F3"].Value = Lang.txtRptPrintLocation + " :" + __compMainName;
                    _ws.Cells["F3"].Style.Font.Size = 12 * 20;

                    List<GetRptAccountingShareExpByCompResult> _lstMisc = _info.GetRptAccountingShareExpByComp(pYearMth, pLocationGrp);
                    if (_lstMisc.Any()) {
                        bool _isYellow = false;
                        bool _isFirstCurrency = true;
                        int _tempStartRowNum_Currency = 0;
                        int _tempStartColNum_TTRolling = 0;
                        headerCol = 0;

                        foreach (GetRptAccountingShareExpByCompResult _curr in _lstMisc.Where(q => q.wTranType == "DTL_CURRENCY").OrderBy(s => s.wSortSeq).ToList()) {
                            headerCol = 1;
                            _isYellow = false;
                            foreach (GetRptAccountingShareExpByCompResult _hdr in _lstMisc.Where(q => q.wTranType == "MAIN_TITLE").OrderBy(s => s.wGrpSeqNo).ToList()) {
                                if (_isYellow) {
                                    _tempbackColor = Color.FromArgb(255, 255, 204);  //Yellow
                                    _tempcolBcolCbackColor = _tempbackColor;
                                    _isYellow = false;
                                } else {
                                    _tempbackColor = Color.FromArgb(204, 255, 204);   // Green
                                    _tempcolBcolCbackColor = _tempbackColor;
                                    _isYellow = true;
                                }
                                _ws.Columns[headerCol].Width = 6000;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Color = Color.Black;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.WrapText = true;
                                _ws.Cells[_tempStartRowNum, headerCol].Value = _hdr.wGrpName;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.None);
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.None);
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.None);
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.None);
                                _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                                headerCol++;
                            }
                            if (_isFirstCurrency) {
                                headerCol += 4;
                                //HKD轉碼數(萬) A100 % +B50 %   

                                CellStyle _tmpStyle = new CellStyle();
                                _tmpStyle.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _tmpStyle.VerticalAlignment = VerticalAlignmentStyle.Center;
                                _tmpStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(255, 255, 204), Color.FromArgb(255, 255, 204));
                                _tmpStyle.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.None);
                                _tmpStyle.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.None);
                                _tmpStyle.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.None);
                                _tmpStyle.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.None);
                                _tmpStyle.WrapText = true;

                                _ws.Columns[headerCol].Width = 6000;
                                CellRange _selectRange = _ws.Cells.GetSubrangeAbsolute(_tempStartRowNum, headerCol, _tempStartRowNum + 1, headerCol);
                                _selectRange.Merged = true;
                                _selectRange.Value = _lstMisc.Where(q => q.wTranType == "DTL_ROLLING_TOTAL").Select(s => s.wGrpName).FirstOrDefault();
                                _selectRange.Style = _tmpStyle;

                                _tempStartColNum_TTRolling = headerCol;
                            }

                            // Top Main Data  by currency 
                            headerCol = 1;
                            _tempStartRowNum++;
                            _tempStartRowNum_Currency = _tempStartRowNum;


                            foreach (GetRptAccountingShareExpByCompResult _hdr in _lstMisc.Where(q => q.wTranType == "MAIN_TITLE").OrderBy(s => s.wGrpSeqNo).ToList()) {
                                decimal _value = 0;
                                if (_lstMisc.Where(q => q.wTranType == "MAIN" && q.wCurrCode == _curr.wCurrCode && q.wGrp == _hdr.wGrp).Any()) {
                                    _value = _lstMisc.Where(q => q.wTranType == "MAIN" && q.wCurrCode == _curr.wCurrCode && q.wGrp == _hdr.wGrp).Select(s => s.wAmt).FirstOrDefault() ?? 0;
                                }
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Color = Color.Black;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                                _ws.Cells[_tempStartRowNum, headerCol].Value = _value;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                _ws.Cells[_tempStartRowNum, headerCol].Style.WrapText = false;
                                headerCol++;
                            }

                            var _grpCompList = _lstMisc.Where(q => q.wTranType == "DTL_ROLLING").ToList().GroupBy(x => new { x.wCompNo, x.wCompName, x.wSortSeq })
                               .Select(cl => new {
                                   wCompNo = cl.First().wCompNo,
                                   wCompName = cl.First().wCompName,
                                   wSortSeq = cl.First().wSortSeq
                               }).ToList();


                            // Rolling 攤分數 by Currency, company

                            foreach (var _complst in _grpCompList.OrderBy(s => s.wSortSeq)) {
                                headerCol = 1;
                                _tempStartRowNum++;
                                decimal _value = 0;

                                foreach (GetRptAccountingShareExpByCompResult _hdr in _lstMisc.Where(q => q.wTranType == "MAIN_TITLE").OrderBy(s => s.wGrpSeqNo).ToList()) {
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Color = Color.Black;
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                                    _value = _lstMisc.Where(q => q.wTranType == "DTL_ROLLING" && q.wGrp == _hdr.wGrp && q.wCurrCode == _curr.wCurrCode && q.wCompNo == _complst.wCompNo).Select(s => s.wAmt).FirstOrDefault() ?? 0;
                                    _ws.Cells[_tempStartRowNum, headerCol].Value = _value;
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.None);
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.None);
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.None);
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.None);
                                    headerCol++;
                                }
                                headerCol += 2;
                                // Company Name
                                _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Cells[_tempStartRowNum, headerCol].Value = _complst.wCompName;
                                //_ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "0.00%";
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.None);
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.None);
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.None);
                                _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.None);
                                _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;


                                if (_isFirstCurrency) {
                                    headerCol++;
                                    // Ratio
                                    _value = _lstMisc.Where(q => q.wTranType == "DTL_ROLL_RATIO_BY_COMP" && q.wCurrCode == "HKD" && q.wCompNo == _complst.wCompNo).Select(s => s.wAmt).FirstOrDefault() / _specialBaseUnit ?? 0;
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                    _ws.Cells[_tempStartRowNum, headerCol].Value = _value;
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "0.00%";
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.None);
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.None);
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.None);
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.None);


                                    headerCol++;
                                    _value = _lstMisc.Where(q => q.wTranType == "DTL_ROLLING_BY_COMP" && q.wCurrCode == "HKD" && q.wCompNo == _complst.wCompNo).Select(s => s.wAmt).FirstOrDefault() ?? 0;
                                    // Rolling in HKD
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                    _ws.Cells[_tempStartRowNum, headerCol].Value = _value;
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.None);
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.None);
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.None);
                                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.None);


                                }


                            }

                            // Currency Title      
                            headerCol = 0;
                            CellStyle _tmpCellStyle = new CellStyle();
                            _tmpCellStyle.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _tmpCellStyle.VerticalAlignment = VerticalAlignmentStyle.Center;
                            _tmpCellStyle.Font.Weight = ExcelFont.BoldWeight; ;
                            _tmpCellStyle.Font.Size = 14 * 20;
                            _tmpCellStyle.Font.Color = Color.FromArgb(102, 102, 255);
                            //_tmpCellStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.Blue, Color.Blue);
                            //_tmpCellStyle.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            //_tmpCellStyle.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                            //_tmpCellStyle.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            //_tmpCellStyle.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                            _tmpCellStyle.WrapText = true;

                            CellRange _mrgdRange = _ws.Cells.GetSubrangeAbsolute(_tempStartRowNum_Currency, headerCol, _tempStartRowNum, headerCol);
                            _mrgdRange.Merged = true;
                            _mrgdRange.Value = _curr.wCurrCode;
                            _mrgdRange.Style = _tmpCellStyle;


                            if (_isFirstCurrency) {
                                _tempStartRowNum++;
                                decimal _ttAmt = 0;
                                _ttAmt = _lstMisc.Where(q => q.wTranType == "DTL_ROLLING_TOTAL").Select(s => s.wAmt).FirstOrDefault() ?? 0;

                                _ws.Cells[_tempStartRowNum, _tempStartColNum_TTRolling].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                _ws.Cells[_tempStartRowNum, _tempStartColNum_TTRolling].Value = _ttAmt;
                                _ws.Cells[_tempStartRowNum, _tempStartColNum_TTRolling].Style.NumberFormat = "#,##0_ ;[Red]-#,##0 ";
                                _ws.Cells[_tempStartRowNum, _tempStartColNum_TTRolling].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.None);
                                _ws.Cells[_tempStartRowNum, _tempStartColNum_TTRolling].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.None);
                                _ws.Cells[_tempStartRowNum, _tempStartColNum_TTRolling].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.None);
                                _ws.Cells[_tempStartRowNum, _tempStartColNum_TTRolling].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.None);
                            }
                            _isFirstCurrency = false;
                            _tempStartRowNum += 3;
                        }

                    } else {
                        _ws.Clear();
                        CellRange _sRange = _ws.Cells.GetSubrangeAbsolute(0, headerCol, 0, headerCol + 3);
                        _sRange.Merged = true;
                        _sRange.Value = Lang.typeRACCOUNTINGSHAREDITEM_Report;
                        _ws.Cells["A" + _tempStartRowNum].Value = Lang.txtMsgNoRecord;
                    }


                    #endregion
                } else {
                    _ws.Clear();
                    CellRange _mergedRange = _ws.Cells.GetSubrangeAbsolute(0, headerCol, 0, headerCol + 3);
                    _mergedRange.Merged = true;
                    _mergedRange.Value = Lang.typeRACCOUNTINGSHAREDITEM_Report;

                    _ws.Cells["A" + _tempStartRowNum].Value = Lang.txtMsgNoRecord;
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
