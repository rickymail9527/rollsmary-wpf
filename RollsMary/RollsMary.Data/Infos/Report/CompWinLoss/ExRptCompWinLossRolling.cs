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
    // 集團上下數報表
    /// </summary>
    public class ExRptCompWinLossRolling : BaseExcelReport, IExcelReport {

        public ExRptCompWinLossRolling(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            //decimal baseAmt = 10000;
            //string pAgentName = "";
            string pLocation = "";
            string pLocationName = "";
            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            //if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            //if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            //if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            //if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            //if (__valCollect["pMType"] is string) pMType = __valCollect["pMType"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptCompWinLossRolling.xlsx";

            try {
                //wcf start
                var rpt = new ReportInfo();
                List<GetRptCompWinLossRollingTranResult> _allLst = rpt.GetRptCompWinLossRollingTran(pLocation, pCompNo, pCageCodeIn, pYearMth, pCurrCode);
                List<GetCompanyResult> _compLst = rpt.GetRptCompanyList(0, "", "A").Where(q => (q.wLocation == pLocation || pLocation == "") && (q.wCompNo == pCompNo || pCompNo == 0)).ToList();

                //public List<GetCompanyResult> _rp = RptBa .GetRptCompanyList(0, string pLocationGrp, string pStatus)
                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                //else if (__wcf.GetMCompany().Where(q => (q.wCompNo == pCompNo) && q.wStatus == "A" && (pLocation == "" || q.wLocation == pLocation)).Any())
                //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => (q.wCompNo == pCompNo) && (pLocation == "" || q.wLocation == pLocation)).Select(q => q.wCName).ToArray<string>());
                else {
                    pCompaniesStr = rpt.GetRptFnCompaniesStr(pLocation, String.Empty, pCompNo);
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                // Selection Fields

                _tempWS.Cells["A1"].Value = Lang.typeRCOMPWINLOSSROLLINGRPT_Report + " " + pCurrCode;
                _tempWS.Cells["B2"].Value = pLocationName;
                //_tempWS.Cells["F2"].Value = __wcf.GetCurrCode(pLocation);
                _tempWS.Cells["B3"].Value = pCompaniesStr;
                _tempWS.Cells["B4"].Value = pYearMth;
                _tempWS.Cells["H2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["H3"].Value = __compMainName;

                int headerCol = 0;
                int _tempStartRowNum = 6;
                int _tempStartSectionRowNum = 0;
                int _tempEndSectionRowNum = 0;
                int _tempSectionMaxRowNum = 0;
                int _tempTotalColumn = 0;

                decimal _tempAccAmount = 0;
                Color _tempbackColor;
                Color _tempcolBcolCbackColor;
                ExcelWorksheet _ws = __excel.Worksheets.AddCopy(Lang.txtWinLoss, _tempWS);

                if (_allLst.Count == 0) {
                    _tempWS.Cells["A" + (_tempStartRowNum + 1).ToString()].Value = Lang.txtMsgNoRecord;
                } else {

                    #region WinLoss ChipType A 
                    headerCol = 0;
                    _tempbackColor = Color.AliceBlue;
                    _tempcolBcolCbackColor = Color.LightSteelBlue;

                    #region header WinLoss A
                    _tempStartSectionRowNum = _tempStartRowNum;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "各館A數";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.Yellow, Color.Yellow);


                    _tempStartRowNum++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "場館";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);

                    headerCol++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "當日上下數";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);

                    headerCol++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "本月累計上下數";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);

                    headerCol++;

                    DateTime _startdate = _allLst.Where(q => q.wType == "StartDate").Select(s => s.wDate).FirstOrDefault();
                    DateTime _enddate = _allLst.Where(q => q.wType == "EndDate").Select(s => s.wDate).FirstOrDefault();
                    DateTime _tmpDate = _startdate;
                    string _tmpDateString = "";
                    string[] _tmpMthName = new string[] { "", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" };
                    while (_tmpDate <= _enddate) {
                        _tmpDateString = _tmpDate.ToString("d-{0}-yy"); ;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = String.Format(_tmpDateString, _tmpMthName[_tmpDate.Month]);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        headerCol++;
                        _tmpDate = _tmpDate.AddDays(1);
                    }
                    #endregion header Win Loss A

                    #region Details WinLoss ChipType A 
                    foreach (GetCompanyResult _compRec in _compLst.OrderBy(o => o.wSortSeq)) {
                        headerCol = 0;
                        _tempStartRowNum++;
                        _tmpDate = _startdate;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = _compRec.wCName;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        headerCol++;
                        if (_allLst.Where(x => x.wType == "WL_CurA" && x.wCompNo == _compRec.wCompNo).Any()) {
                            _ws.Cells[_tempStartRowNum, headerCol].Value = _allLst.Where(x => x.wType == "WL_CurA" && x.wCompNo == _compRec.wCompNo).Select(s => s.wAmount).FirstOrDefault();
                        } else {
                            _ws.Cells[_tempStartRowNum, headerCol].Value = 0;
                        }
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        headerCol++;
                        _tempAccAmount = _allLst.Where(x => x.wType == "WL_A" && x.wCompNo == _compRec.wCompNo).Sum(s => s.wAmount) ?? 0;
                        //_ws.Cells[_tempStartRowNum, headerCol].Value = Math.Floor((_tempAccAmount * (_tempAccAmount < 0 ? -1 : 1)) / 10000) * 10000;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = _tempAccAmount;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        // start date to end date
                        while (_tmpDate <= _enddate) {
                            headerCol++;
                            if (_allLst.Where(x => x.wType == "WL_A" && x.wCompNo == _compRec.wCompNo && x.wDate == _tmpDate).Any()) {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = _allLst.Where(x => x.wType == "WL_A" && x.wCompNo == _compRec.wCompNo && x.wDate == _tmpDate).Select(s => s.wAmount).FirstOrDefault();
                            } else {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = 0;
                            }
                            _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                            _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                            if (_tempSectionMaxRowNum == 0 && _tmpDate == _enddate)
                                _tempSectionMaxRowNum = headerCol;

                            _tmpDate = _tmpDate.AddDays(1);
                        }
                    }
                    _tempEndSectionRowNum = _tempStartRowNum;

                    _tempStartRowNum++;
                    headerCol = 0;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "集團總計";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                    headerCol++;

                    _tempTotalColumn = ExcelColumnCollection.ColumnNameToIndex("B");
                    while (_tempTotalColumn <= _tempSectionMaxRowNum) {
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Formula = string.Format("=SUM({0}:{1})", CellRange.RowColumnToPosition(_tempStartSectionRowNum + 2, _tempTotalColumn), CellRange.RowColumnToPosition(_tempEndSectionRowNum, _tempTotalColumn));
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        if (_tempTotalColumn == ExcelColumnCollection.ColumnNameToIndex("B") || _tempTotalColumn == ExcelColumnCollection.ColumnNameToIndex("C")) {
                            _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        } else {
                            _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        }

                        _tempTotalColumn++;
                    }
                    #endregion WinLoss ChipType Detail A

                    #endregion WinLoss ChipType A

                    #region WinLoss ChipType B

                    _tempStartRowNum += 2;
                    headerCol = 0;

                    _tempbackColor = Color.Ivory;
                    _tempcolBcolCbackColor = Color.Honeydew;

                    #region header WinLoss B
                    _tempStartSectionRowNum = _tempStartRowNum;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "各館B數";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.Yellow, Color.Yellow);


                    _tempStartRowNum++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "場館";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);

                    headerCol++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "當日上下數";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);

                    headerCol++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "本月累計上下數";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);

                    headerCol++;

                    _startdate = _allLst.Where(q => q.wType == "StartDate").Select(s => s.wDate).FirstOrDefault();
                    _enddate = _allLst.Where(q => q.wType == "EndDate").Select(s => s.wDate).FirstOrDefault();
                    _tmpDate = _startdate;
                    _tmpDateString = "";

                    while (_tmpDate <= _enddate) {
                        _tmpDateString = _tmpDate.ToString("d-{0}-yy"); ;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = String.Format(_tmpDateString, _tmpMthName[_tmpDate.Month]);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        headerCol++;
                        _tmpDate = _tmpDate.AddDays(1);
                    }
                    #endregion header  Win Loss B

                    #region Details WinLoss ChipType A 
                    foreach (GetCompanyResult _compRec in _compLst.OrderBy(o => o.wSortSeq)) {
                        headerCol = 0;
                        _tempStartRowNum++;
                        _tmpDate = _startdate;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = _compRec.wCName;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        headerCol++;
                        if (_allLst.Where(x => x.wType == "WL_CurB" && x.wCompNo == _compRec.wCompNo).Any()) {
                            _ws.Cells[_tempStartRowNum, headerCol].Value = _allLst.Where(x => x.wType == "WL_CurB" && x.wCompNo == _compRec.wCompNo).Select(s => s.wAmount).FirstOrDefault();
                        } else {
                            _ws.Cells[_tempStartRowNum, headerCol].Value = 0;
                        }
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        headerCol++;
                        _tempAccAmount = _allLst.Where(x => x.wType == "WL_B" && x.wCompNo == _compRec.wCompNo).Sum(s => s.wAmount) ?? 0;
                        //_ws.Cells[_tempStartRowNum, headerCol].Value = Math.Floor((_tempAccAmount * (_tempAccAmount < 0 ? -1 : 1)) / 10000) * 10000;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = _tempAccAmount;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        // start date to end date
                        while (_tmpDate <= _enddate) {
                            headerCol++;
                            if (_allLst.Where(x => x.wType == "WL_B" && x.wCompNo == _compRec.wCompNo && x.wDate == _tmpDate).Any()) {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = _allLst.Where(x => x.wType == "WL_B" && x.wCompNo == _compRec.wCompNo && x.wDate == _tmpDate).Select(s => s.wAmount).FirstOrDefault();
                            } else {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = 0;
                            }
                            _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                            _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                            if (_tempSectionMaxRowNum == 0 && _tmpDate == _enddate)
                                _tempSectionMaxRowNum = headerCol;

                            _tmpDate = _tmpDate.AddDays(1);
                        }
                    }
                    _tempEndSectionRowNum = _tempStartRowNum;

                    _tempStartRowNum++;
                    headerCol = 0;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "集團總計";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                    headerCol++;

                    _tempTotalColumn = ExcelColumnCollection.ColumnNameToIndex("B");
                    while (_tempTotalColumn <= _tempSectionMaxRowNum) {
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Formula = string.Format("=SUM({0}:{1})", CellRange.RowColumnToPosition(_tempStartSectionRowNum + 2, _tempTotalColumn), CellRange.RowColumnToPosition(_tempEndSectionRowNum, _tempTotalColumn));
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        if (_tempTotalColumn == ExcelColumnCollection.ColumnNameToIndex("B") || _tempTotalColumn == ExcelColumnCollection.ColumnNameToIndex("C")) {
                            _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        } else {
                            _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        }

                        _tempTotalColumn++;
                    }
                    #endregion WinLoss ChipType Detail B

                    #endregion WinLoss ChipType B

                    #region WinLoss ChipType A+B

                    _tempStartRowNum += 2;
                    headerCol = 0;

                    _tempbackColor = Color.GhostWhite;
                    _tempcolBcolCbackColor = Color.FloralWhite;

                    #region header WinLoss A+B
                    _tempStartSectionRowNum = _tempStartRowNum;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "各館A+B數";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.Yellow, Color.Yellow);


                    _tempStartRowNum++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "場館";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);

                    headerCol++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "當日上下數";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);

                    headerCol++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "本月累計上下數";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);

                    headerCol++;

                    _startdate = _allLst.Where(q => q.wType == "StartDate").Select(s => s.wDate).FirstOrDefault();
                    _enddate = _allLst.Where(q => q.wType == "EndDate").Select(s => s.wDate).FirstOrDefault();
                    _tmpDate = _startdate;
                    _tmpDateString = "";

                    while (_tmpDate <= _enddate) {
                        _tmpDateString = _tmpDate.ToString("d-{0}-yy"); ;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = String.Format(_tmpDateString, _tmpMthName[_tmpDate.Month]);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        headerCol++;
                        _tmpDate = _tmpDate.AddDays(1);
                    }
                    #endregion header  Win Loss A+B

                    #region Details WinLoss ChipType A+B 
                    foreach (GetCompanyResult _compRec in _compLst.OrderBy(o => o.wSortSeq)) {
                        headerCol = 0;
                        _tempStartRowNum++;
                        _tmpDate = _startdate;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = _compRec.wCName;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        headerCol++;
                        if (_allLst.Where(x => x.wType == "WL_CurAB" && x.wCompNo == _compRec.wCompNo).Any()) {
                            _ws.Cells[_tempStartRowNum, headerCol].Value = _allLst.Where(x => x.wType == "WL_CurAB" && x.wCompNo == _compRec.wCompNo).Select(s => s.wAmount).FirstOrDefault();
                        } else {
                            _ws.Cells[_tempStartRowNum, headerCol].Value = 0;
                        }
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        headerCol++;
                        _tempAccAmount = _allLst.Where(x => x.wType == "WL_AB" && x.wCompNo == _compRec.wCompNo).Sum(s => s.wAmount) ?? 0;
                        //_ws.Cells[_tempStartRowNum, headerCol].Value = Math.Floor((_tempAccAmount * (_tempAccAmount < 0 ? -1 : 1)) / 10000) * 10000;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = _tempAccAmount;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        // start date to end date
                        while (_tmpDate <= _enddate) {
                            headerCol++;
                            if (_allLst.Where(x => x.wType == "WL_AB" && x.wCompNo == _compRec.wCompNo && x.wDate == _tmpDate).Any()) {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = _allLst.Where(x => x.wType == "WL_AB" && x.wCompNo == _compRec.wCompNo && x.wDate == _tmpDate).Select(s => s.wAmount).FirstOrDefault();
                            } else {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = 0;
                            }
                            _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                            _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                            if (_tempSectionMaxRowNum == 0 && _tmpDate == _enddate)
                                _tempSectionMaxRowNum = headerCol;

                            _tmpDate = _tmpDate.AddDays(1);
                        }
                    }
                    _tempEndSectionRowNum = _tempStartRowNum;

                    _tempStartRowNum++;
                    headerCol = 0;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "集團總計";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                    headerCol++;

                    _tempTotalColumn = ExcelColumnCollection.ColumnNameToIndex("B");
                    while (_tempTotalColumn <= _tempSectionMaxRowNum) {
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Formula = string.Format("=SUM({0}:{1})", CellRange.RowColumnToPosition(_tempStartSectionRowNum + 2, _tempTotalColumn), CellRange.RowColumnToPosition(_tempEndSectionRowNum, _tempTotalColumn));
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        if (_tempTotalColumn == ExcelColumnCollection.ColumnNameToIndex("B") || _tempTotalColumn == ExcelColumnCollection.ColumnNameToIndex("C")) {
                            _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        } else {
                            _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        }

                        _tempTotalColumn++;
                    }
                    #endregion WinLoss ChipType Detail A+B

                    #endregion WinLoss ChipType A+B

                    #region Rolling PlayType A

                    _tempStartRowNum += 2;
                    headerCol = 0;

                    _tempbackColor = Color.AliceBlue;
                    _tempcolBcolCbackColor = Color.LightSteelBlue;

                    #region header Rolling A
                    _tempStartSectionRowNum = _tempStartRowNum;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "各館A轉";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.Yellow, Color.Yellow);


                    _tempStartRowNum++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "場館";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);

                    headerCol++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "當日轉碼";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);

                    headerCol++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "本月累計轉碼";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);

                    headerCol++;

                    _startdate = _allLst.Where(q => q.wType == "StartDate").Select(s => s.wDate).FirstOrDefault();
                    _enddate = _allLst.Where(q => q.wType == "EndDate").Select(s => s.wDate).FirstOrDefault();
                    _tmpDate = _startdate;
                    _tmpDateString = "";

                    while (_tmpDate <= _enddate) {
                        _tmpDateString = _tmpDate.ToString("d-{0}-yy"); ;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = String.Format(_tmpDateString, _tmpMthName[_tmpDate.Month]);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        headerCol++;
                        _tmpDate = _tmpDate.AddDays(1);
                    }
                    #endregion header  Win Loss A+B

                    #region Details WinLoss ChipType A+B 
                    foreach (GetCompanyResult _compRec in _compLst.OrderBy(o => o.wSortSeq)) {
                        headerCol = 0;
                        _tempStartRowNum++;
                        _tmpDate = _startdate;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = _compRec.wCName;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        headerCol++;
                        if (_allLst.Where(x => x.wType == "Roll_CurA" && x.wCompNo == _compRec.wCompNo).Any()) {
                            _ws.Cells[_tempStartRowNum, headerCol].Value = _allLst.Where(x => x.wType == "Roll_CurA" && x.wCompNo == _compRec.wCompNo).Select(s => s.wAmount).FirstOrDefault();
                        } else {
                            _ws.Cells[_tempStartRowNum, headerCol].Value = 0;
                        }
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        headerCol++;
                        _tempAccAmount = _allLst.Where(x => x.wType == "Roll_A" && x.wCompNo == _compRec.wCompNo).Sum(s => s.wAmount) ?? 0;
                        //_ws.Cells[_tempStartRowNum, headerCol].Value = Math.Floor((_tempAccAmount * (_tempAccAmount < 0 ? -1 : 1)) / 10000) * 10000;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = _tempAccAmount;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        // start date to end date
                        while (_tmpDate <= _enddate) {
                            headerCol++;
                            if (_allLst.Where(x => x.wType == "Roll_A" && x.wCompNo == _compRec.wCompNo && x.wDate == _tmpDate).Any()) {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = _allLst.Where(x => x.wType == "Roll_A" && x.wCompNo == _compRec.wCompNo && x.wDate == _tmpDate).Select(s => s.wAmount).FirstOrDefault();
                            } else {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = 0;
                            }
                            _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                            _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                            if (_tempSectionMaxRowNum == 0 && _tmpDate == _enddate)
                                _tempSectionMaxRowNum = headerCol;

                            _tmpDate = _tmpDate.AddDays(1);
                        }
                    }
                    _tempEndSectionRowNum = _tempStartRowNum;

                    _tempStartRowNum++;
                    headerCol = 0;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "集團總計";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                    headerCol++;

                    _tempTotalColumn = ExcelColumnCollection.ColumnNameToIndex("B");
                    while (_tempTotalColumn <= _tempSectionMaxRowNum) {
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Formula = string.Format("=SUM({0}:{1})", CellRange.RowColumnToPosition(_tempStartSectionRowNum + 2, _tempTotalColumn), CellRange.RowColumnToPosition(_tempEndSectionRowNum, _tempTotalColumn));
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        if (_tempTotalColumn == ExcelColumnCollection.ColumnNameToIndex("B") || _tempTotalColumn == ExcelColumnCollection.ColumnNameToIndex("C")) {
                            _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        } else {
                            _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        }

                        _tempTotalColumn++;
                    }
                    #endregion Rolling PlayType Detail A

                    #endregion Rolling PlayType A

                    #region Rolling PlayType B

                    _tempStartRowNum += 2;
                    headerCol = 0;

                    _tempbackColor = Color.Ivory;
                    _tempcolBcolCbackColor = Color.Honeydew;

                    #region header Rolling A
                    _tempStartSectionRowNum = _tempStartRowNum;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "各館B轉";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.Yellow, Color.Yellow);


                    _tempStartRowNum++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "場館";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);

                    headerCol++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "當日轉碼";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);

                    headerCol++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "本月累計轉碼";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);

                    headerCol++;

                    _startdate = _allLst.Where(q => q.wType == "StartDate").Select(s => s.wDate).FirstOrDefault();
                    _enddate = _allLst.Where(q => q.wType == "EndDate").Select(s => s.wDate).FirstOrDefault();
                    _tmpDate = _startdate;
                    _tmpDateString = "";

                    while (_tmpDate <= _enddate) {
                        _tmpDateString = _tmpDate.ToString("d-{0}-yy"); ;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = String.Format(_tmpDateString, _tmpMthName[_tmpDate.Month]);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        headerCol++;
                        _tmpDate = _tmpDate.AddDays(1);
                    }
                    #endregion header  Rolling B

                    #region Details Rolling B 
                    foreach (GetCompanyResult _compRec in _compLst.OrderBy(o => o.wSortSeq)) {
                        headerCol = 0;
                        _tempStartRowNum++;
                        _tmpDate = _startdate;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = _compRec.wCName;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        headerCol++;
                        if (_allLst.Where(x => x.wType == "Roll_CurB" && x.wCompNo == _compRec.wCompNo).Any()) {
                            _ws.Cells[_tempStartRowNum, headerCol].Value = _allLst.Where(x => x.wType == "Roll_CurB" && x.wCompNo == _compRec.wCompNo).Select(s => s.wAmount).FirstOrDefault();
                        } else {
                            _ws.Cells[_tempStartRowNum, headerCol].Value = 0;
                        }
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        headerCol++;
                        _tempAccAmount = _allLst.Where(x => x.wType == "Roll_B" && x.wCompNo == _compRec.wCompNo).Sum(s => s.wAmount) ?? 0;
                        //_ws.Cells[_tempStartRowNum, headerCol].Value = Math.Floor((_tempAccAmount * (_tempAccAmount < 0 ? -1 : 1)) / 10000) * 10000;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = _tempAccAmount;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        // start date to end date
                        while (_tmpDate <= _enddate) {
                            headerCol++;
                            if (_allLst.Where(x => x.wType == "Roll_B" && x.wCompNo == _compRec.wCompNo && x.wDate == _tmpDate).Any()) {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = _allLst.Where(x => x.wType == "Roll_B" && x.wCompNo == _compRec.wCompNo && x.wDate == _tmpDate).Select(s => s.wAmount).FirstOrDefault();
                            } else {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = 0;
                            }
                            _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                            _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                            if (_tempSectionMaxRowNum == 0 && _tmpDate == _enddate)
                                _tempSectionMaxRowNum = headerCol;

                            _tmpDate = _tmpDate.AddDays(1);
                        }
                    }
                    _tempEndSectionRowNum = _tempStartRowNum;

                    _tempStartRowNum++;
                    headerCol = 0;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "集團總計";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                    headerCol++;

                    _tempTotalColumn = ExcelColumnCollection.ColumnNameToIndex("B");
                    while (_tempTotalColumn <= _tempSectionMaxRowNum) {
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Formula = string.Format("=SUM({0}:{1})", CellRange.RowColumnToPosition(_tempStartSectionRowNum + 2, _tempTotalColumn), CellRange.RowColumnToPosition(_tempEndSectionRowNum, _tempTotalColumn));
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        if (_tempTotalColumn == ExcelColumnCollection.ColumnNameToIndex("B") || _tempTotalColumn == ExcelColumnCollection.ColumnNameToIndex("C")) {
                            _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        } else {
                            _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        }

                        _tempTotalColumn++;
                    }
                    #endregion Rolling PlayType Detail B

                    #endregion Rolling PlayType B

                    #region Rolling PlayType A+B

                    _tempStartRowNum += 2;
                    headerCol = 0;

                    _tempbackColor = Color.GhostWhite;
                    _tempcolBcolCbackColor = Color.FloralWhite;

                    #region header Rolling A+B
                    _tempStartSectionRowNum = _tempStartRowNum;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "各館A+B轉";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.Yellow, Color.Yellow);


                    _tempStartRowNum++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "場館";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);

                    headerCol++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "當日轉碼";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);

                    headerCol++;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "本月累計轉碼";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);

                    headerCol++;

                    _startdate = _allLst.Where(q => q.wType == "StartDate").Select(s => s.wDate).FirstOrDefault();
                    _enddate = _allLst.Where(q => q.wType == "EndDate").Select(s => s.wDate).FirstOrDefault();
                    _tmpDate = _startdate;
                    _tmpDateString = "";

                    while (_tmpDate <= _enddate) {
                        _tmpDateString = _tmpDate.ToString("d-{0}-yy"); ;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = String.Format(_tmpDateString, _tmpMthName[_tmpDate.Month]);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        headerCol++;
                        _tmpDate = _tmpDate.AddDays(1);
                    }
                    #endregion header  Rolling A+B

                    #region Details Rolling A+B 
                    foreach (GetCompanyResult _compRec in _compLst.OrderBy(o => o.wSortSeq)) {
                        headerCol = 0;
                        _tempStartRowNum++;
                        _tmpDate = _startdate;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = _compRec.wCName;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        headerCol++;
                        if (_allLst.Where(x => x.wType == "Roll_CurAB" && x.wCompNo == _compRec.wCompNo).Any()) {
                            _ws.Cells[_tempStartRowNum, headerCol].Value = _allLst.Where(x => x.wType == "Roll_CurAB" && x.wCompNo == _compRec.wCompNo).Select(s => s.wAmount).FirstOrDefault();
                        } else {
                            _ws.Cells[_tempStartRowNum, headerCol].Value = 0;
                        }
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        headerCol++;
                        _tempAccAmount = _allLst.Where(x => x.wType == "Roll_AB" && x.wCompNo == _compRec.wCompNo).Sum(s => s.wAmount) ?? 0;
                        //_ws.Cells[_tempStartRowNum, headerCol].Value = Math.Floor((_tempAccAmount * (_tempAccAmount < 0 ? -1 : 1)) / 10000) * 10000;
                        _ws.Cells[_tempStartRowNum, headerCol].Value = _tempAccAmount;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        // start date to end date
                        while (_tmpDate <= _enddate) {
                            headerCol++;
                            if (_allLst.Where(x => x.wType == "Roll_AB" && x.wCompNo == _compRec.wCompNo && x.wDate == _tmpDate).Any()) {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = _allLst.Where(x => x.wType == "Roll_AB" && x.wCompNo == _compRec.wCompNo && x.wDate == _tmpDate).Select(s => s.wAmount).FirstOrDefault();
                            } else {
                                _ws.Cells[_tempStartRowNum, headerCol].Value = 0;
                            }
                            _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_tempStartRowNum, headerCol].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                            _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                            _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                            if (_tempSectionMaxRowNum == 0 && _tmpDate == _enddate)
                                _tempSectionMaxRowNum = headerCol;

                            _tmpDate = _tmpDate.AddDays(1);
                        }
                    }
                    _tempEndSectionRowNum = _tempStartRowNum;

                    _tempStartRowNum++;
                    headerCol = 0;
                    _ws.Cells[_tempStartRowNum, headerCol].Value = "集團總計";
                    _ws.Cells[_tempStartRowNum, headerCol].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);
                    _ws.Cells[_tempStartRowNum, headerCol].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                    headerCol++;

                    _tempTotalColumn = ExcelColumnCollection.ColumnNameToIndex("B");
                    while (_tempTotalColumn <= _tempSectionMaxRowNum) {
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Formula = string.Format("=SUM({0}:{1})", CellRange.RowColumnToPosition(_tempStartSectionRowNum + 2, _tempTotalColumn), CellRange.RowColumnToPosition(_tempEndSectionRowNum, _tempTotalColumn));
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Double);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Dotted);
                        _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Dotted);

                        if (_tempTotalColumn == ExcelColumnCollection.ColumnNameToIndex("B") || _tempTotalColumn == ExcelColumnCollection.ColumnNameToIndex("C")) {
                            _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempcolBcolCbackColor, _tempcolBcolCbackColor);
                        } else {
                            _ws.Cells[_tempStartRowNum, _tempTotalColumn].Style.FillPattern.SetPattern(FillPatternStyle.Solid, _tempbackColor, _tempbackColor);
                        }

                        _tempTotalColumn++;
                    }
                    #endregion Rolling PlayType Detail A+B

                    #endregion Rolling PlayType A+B

                    __excel.Worksheets[0].Delete();
                }

                return ExportExcelStream(__excel);
                // end wcf*/
            } catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }




    }
}