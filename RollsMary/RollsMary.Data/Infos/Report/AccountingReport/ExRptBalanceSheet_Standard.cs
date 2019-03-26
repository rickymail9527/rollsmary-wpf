using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportAccountContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 76.資產負責表
    ///  Export76RptBalanceSheet_Standard
    /// </summary>
    public class ExRptBalanceSheet_Standard : BaseExcelReport, IExcelReport {

        public ExRptBalanceSheet_Standard(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            try {
                String _stringFormat = "#,##0.00;(#,##0.00);";
                string pPeriodCode = "";
                if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
                if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
                if (__valCollect["pDeptCode"] is string) pDeptCode = __valCollect["pDeptCode"].ToString();
                if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
                if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
                if (__valCollect["pPeriodCode"] is string) pPeriodCode = __valCollect["pPeriodCode"].ToString();
                

                string _acctTypePositiveStr = "D";
                string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingBalanceSheet.xlsx"; //Server.MapPath("~/ExcelTemplate/RptAccountingBalanceSheet.xlsx");
                //*start wcf
                ReportAccountInfo _info = new ReportAccountInfo();
                if (!string.IsNullOrEmpty(pPeriodCode)) {
                    List<GetSysPeriodListResult> SysPeriodLstResult = _info.GetSysPeriodList();
                    GetSysPeriodListResult _sp = SysPeriodLstResult.Where(x => x.wPeriodCode == pPeriodCode).FirstOrDefault();
                    if (_sp != null) {
                        pFDate = _sp.wDateStart;
                        if (pFDate != null && !string.IsNullOrEmpty(pYear) && Convert.ToInt32(pYear) > 2010) {
                            pFDate = pFDate.Value.AddYears(pFDate.Value.Year * -1 + Convert.ToInt32(pYear));
                        }

                        pTDate = _sp.wDateEnd;
                        if (pTDate != null && !string.IsNullOrEmpty(pYear) && Convert.ToInt32(pYear) > 2010) {
                            pTDate = pTDate.Value.AddYears(pTDate.Value.Year * -1 + Convert.ToInt32(pYear));
                        }

                        pYearMth = _sp.wDateStart.Value.Year.ToString() + _sp.wDateStart.Value.Month.ToString().PadLeft(2, '0');
                    }
                }

                List<GetRptBalanceSheetResult> _lst = _info.GetRptBalanceSheet(pCompNo, pDeptCode, pFDate, pTDate, pLineGrp).ToList();

                var _acctTotal = from record in _lst
                                 group record by record.wParentAcctCode into g
                                 select new {
                                     cnt = g.Count(),
                                     wAcctCode = g.Key,
                                     wSumCurAmt = g.Sum(q => q.wCurAmt),
                                     wSumPerAmt = g.Sum(q => q.wPerAmt)
                                 };

                _acctTotal = _acctTotal.ToList();
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                int _startCol = 9;
                int _col = _startCol;

                //資產負責表
                _ws.Cells["A1"].Value = __compGroupName + Lang.txtBalanceSheet;
                _ws.Cells["A2"].Value += pFDate.Value.ToString(ConstantString.STR_DATE) + " " + Lang.global_txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATE);
                _ws.Cells["A3"].Value += pDeptCode;
                _ws.Cells["F3"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["G4"].Value = __compMainName;

                int _startRow = 8;
                int _rowId = _startRow;
                string _rowIdStr = "";
                //Get Level 1
                List<GetRptBalanceSheetResult> _fixAssetsItems = (from _records in _lst
                                                                     where _records.wAcctGrp == "1"
                                                                     && _records.wParentAcctCode == "TOT FA"
                                                                     select new GetRptBalanceSheetResult { wAcctCode = _records.wAcctCode, wAcctName = _records.wAcctName, wNormBal = _records.wNormBal, wAcctNo = _records.wAcctNo }).ToList();

                List<GetRptBalanceSheetResult> _currentAssetsItems = (from _records in _lst
                                                                         where _records.wAcctGrp == "2"
                                                                         && _records.wParentAcctCode == "TOT CA"
                                                                         select new GetRptBalanceSheetResult { wAcctCode = _records.wAcctCode, wAcctName = _records.wAcctName, wNormBal = _records.wNormBal, wAcctNo = _records.wAcctNo }).ToList();

                List<GetRptBalanceSheetResult> _currentLiabilitiesItems = (from _records in _lst
                                                                              where _records.wAcctGrp == "3"
                                                                              && _records.wParentAcctCode == "TOT LIB"
                                                                              select new GetRptBalanceSheetResult { wAcctCode = _records.wAcctCode, wAcctName = _records.wAcctName, wNormBal = _records.wNormBal, wAcctNo = _records.wAcctNo }).ToList();

                List<GetRptBalanceSheetResult> _capitalItems = (from _records in _lst
                                                                   where _records.wAcctGrp == "4"
                                                                   && _records.wParentAcctCode == "TOT CAP"
                                                                   select new GetRptBalanceSheetResult { wAcctCode = _records.wAcctCode, wAcctName = _records.wAcctName, wNormBal = _records.wNormBal, wAcctNo = _records.wAcctNo }).ToList();

                Dictionary<List<string>, List<GetRptBalanceSheetResult>> _itemsDict = new Dictionary<List<string>, List<GetRptBalanceSheetResult>>();

                _itemsDict.Add(new List<string>() { "D", Lang.txtFixedAssets, Lang.txtFixedAssets + Lang.txtTotal }, _fixAssetsItems);
                _itemsDict.Add(new List<string>() { "D", Lang.txtCurrentAssets, Lang.txtCurrentAssets + Lang.txtTotal }, _currentAssetsItems);
                _itemsDict.Add(new List<string>() { "C", Lang.txtCurrentLib, Lang.txtCurrentLib + Lang.txtTotal }, _currentLiabilitiesItems);
                _itemsDict.Add(new List<string>() { "C", Lang.txtCapital, Lang.txtCapital + Lang.txtTotal }, _capitalItems);

                decimal _fixedAssetsTotal = 0;
                decimal _currentAssetsTotal = 0;
                decimal _currentLiabilitiesTotal = 0;
                decimal _capitalTotal = 0;

                int _colCnt = 0;

                foreach (KeyValuePair<List<string>, List<GetRptBalanceSheetResult>> _iLstDict in _itemsDict) {
                    var _lv1CodeList = _iLstDict.Value.Select(s => new { wAcctCode = s.wAcctCode, wAcctName = s.wAcctName, wNormBal = s.wNormBal, wAcctNo = s.wAcctNo }).Distinct().ToList();
                    decimal _lv0Total = 0;
                    _rowIdStr = _rowId.ToString();
                    //Set Title
                    _ws.Cells["A" + _rowIdStr].Value = _iLstDict.Key[1];
                    _rowId++;

                    if (_lv1CodeList.Count() > 0) {
                        _col = _startCol;

                        foreach (var lv1Code in _lv1CodeList) {
                            //Get Level 2
                            var _lv2Items = _lst.Where(w => w.wParentAcctCode == lv1Code.wAcctCode).OrderBy(o => o.wAcctNo).ToList();
                            var _lv2CodeList = _lv2Items.Select(s => new { wAcctCode = s.wAcctCode, wAcctName = s.wAcctName, wNormBal = s.wNormBal, wAcctNo = s.wAcctNo }).Distinct().ToList();

                            if (_lv2Items.Sum(s => s.wPerAmt) != 0) {
                                _rowIdStr = _rowId.ToString();
                                //Set Level 1
                                _ws.Cells["B" + _rowIdStr].Value = lv1Code.wAcctName;
                                _col = _startCol;

                                _rowId++;
                            }

                            decimal _lv1Total = 0;
                            foreach (var lv2Code in _lv2CodeList) {
                                //Get Level 3
                                var _lv3Items = _lst.Where(w => w.wParentAcctCode == lv2Code.wAcctCode).OrderBy(o => o.wAcctNo).ToList();
                                var _lv3CodeList = _lv3Items.Select(s => new { wAcctCode = s.wAcctCode, wAcctName = s.wAcctName, wNormBal = s.wNormBal, wAcctNo = s.wAcctNo }).Distinct().ToList();

                                if (_lv3Items.Sum(s => s.wPerAmt) != 0) {
                                    _rowIdStr = _rowId.ToString();
                                    //Set Level 2
                                    _ws.Cells["C" + _rowIdStr].Value = lv2Code.wAcctName;
                                    _col = _startCol;

                                    _rowId++;
                                }

                                decimal _lv2Total = 0;
                                foreach (var lv3Code in _lv3CodeList) {
                                    //Get Level 4
                                    var _lv4Items = _lst.Where(w => w.wParentAcctCode == lv3Code.wAcctCode).OrderBy(o => o.wAcctNo).ToList();
                                    var _lv4CodeList = _lv4Items.Select(s => new { wAcctCode = s.wAcctCode, wAcctName = s.wAcctName, wNormBal = s.wNormBal, wAcctNo = s.wAcctNo }).Distinct().ToList();

                                    if (_lv4Items.Sum(s => s.wPerAmt) != 0) {
                                        _rowIdStr = _rowId.ToString();
                                        //Set Level 3
                                        _ws.Cells["D" + _rowIdStr].Value = lv3Code.wAcctName;
                                        _col = _startCol;

                                        _rowId++;
                                    }

                                    decimal _lv3Total = 0;
                                    foreach (var lv4Code in _lv4CodeList) {
                                        decimal _lv4Total = _lv4Items.Where(w => w.wAcctCode == lv4Code.wAcctCode).Sum(s => s.wPerAmt);
                                        if (_lv4Total != 0) {
                                            _rowIdStr = _rowId.ToString();
                                            //Set Level 4
                                            _ws.Cells["E" + _rowIdStr].Value = lv4Code.wAcctName;
                                            _col = _startCol;

                                            _rowIdStr = _rowId.ToString();
                                            _rowId++;
                                            _ws.Cells[_rowId - 2, _startCol - 1].Value = _lv4Total;
                                            _ws.Cells[_rowId - 2, _startCol - 1].Style.NumberFormat = _stringFormat;
                                            _lv3Total += (_lv4Total * (lv4Code.wNormBal.Value.ToString() == _acctTypePositiveStr ? 1 : -1));
                                            _rowId++;
                                        }
                                    }

                                    var _lv3obj = _acctTotal.Where(w => w.wAcctCode == lv3Code.wAcctCode).FirstOrDefault();
                                    if (_lv3obj != null && _lv3obj.cnt > 0) {
                                    }
                                    else {
                                        decimal _sumAmt = _lv3Items.Where(w => w.wAcctCode == lv3Code.wAcctCode).Sum(s => s.wPerAmt);
                                        if (_sumAmt != 0) {
                                            //Set Level 3
                                            _rowIdStr = _rowId.ToString();
                                            _ws.Cells["D" + _rowIdStr].Value = lv3Code.wAcctName;

                                            _rowId++;

                                            _ws.Cells[_rowId - 2, _startCol - 1].Value = _sumAmt;
                                            _lv3Total = _sumAmt * (lv3Code.wNormBal.Value.ToString() == _acctTypePositiveStr ? 1 : -1);
                                            _ws.Cells[_rowId - 2, _startCol - 1].Style.NumberFormat = _stringFormat;
                                        }
                                        // _ws.Cells[_rowId - 2, _startCol - 1].Style.FillPattern.SetSolid(Color.Yellow);
                                        //_ws.Cells["F" + _rowIdStr].Value = "小計: " + (_sumAmt * (lv3Code.wNormBal == _acctTypePositiveStr ? 1 : -1));
                                    }
                                    _lv2Total += _lv3Total;
                                }

                                var _lv2obj = _acctTotal.Where(w => w.wAcctCode == lv2Code.wAcctCode).FirstOrDefault();
                                if (_lv2obj != null && _lv2obj.cnt > 0) {
                                }
                                else {
                                    decimal _sumAmt = _lv2Items.Where(w => w.wAcctCode == lv2Code.wAcctCode).Sum(s => s.wPerAmt);
                                    if (_sumAmt != 0) {
                                        //Set Level 2
                                        _rowIdStr = _rowId.ToString();
                                        _ws.Cells["C" + _rowIdStr].Value = lv2Code.wAcctName;

                                        _rowId++;

                                        _ws.Cells[_rowId - 2, _startCol - 1].Value = _sumAmt;
                                        _lv2Total = _sumAmt * (lv2Code.wNormBal.Value.ToString() == _acctTypePositiveStr ? 1 : -1);
                                        _ws.Cells[_rowId - 2, _startCol - 1].Style.NumberFormat = _stringFormat;
                                    }
                                }
                                _lv1Total += _lv2Total;
                            }

                            var _lv1obj = _acctTotal.Where(w => w.wAcctCode == lv1Code.wAcctCode).FirstOrDefault();
                            if (_lv1obj != null && _lv1obj.cnt > 0) {
                            }
                            else {
                                var _lv1Items = _lst.Where(w => w.wAcctCode == lv1Code.wAcctCode).OrderBy(o => o.wAcctNo).ToList();
                                decimal _sumAmt = _lv1Items.Where(w => w.wAcctCode == lv1Code.wAcctCode).Sum(s => s.wPerAmt);
                                if (_sumAmt != 0) {
                                    //Set Level 1
                                    _rowIdStr = _rowId.ToString();
                                    _ws.Cells["B" + _rowIdStr].Value = lv1Code.wAcctName;

                                    _rowId++;

                                    _ws.Cells[_rowId - 2, _startCol - 1].Value = _sumAmt;
                                    _lv1Total = _sumAmt * (lv1Code.wNormBal.Value.ToString() == _acctTypePositiveStr ? 1 : -1);
                                    _ws.Cells[_rowId - 2, _startCol - 1].Style.NumberFormat = _stringFormat;
                                }
                            }
                            _lv0Total += _lv1Total;
                        }

                        //Set Title
                        _ws.Cells[_rowId - 1, 1].Value = _iLstDict.Key[2];

                        _ws.Cells[_rowId - 1, _startCol - 1].Value = _lv0Total * ((_iLstDict.Key[0] == _acctTypePositiveStr) ? 1 : -1);
                        _colCnt = _ws.CalculateMaxUsedColumns();

                        for (int i = 0; i < _colCnt; i++)
                            _ws.Cells[_rowId - 1, i].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);

                        _ws.Cells[_rowId - 1, _startCol - 1].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_rowId - 1, _startCol - 1].Style.NumberFormat = _stringFormat;
                        _rowId++;

                        if (_iLstDict.Value == _fixAssetsItems)
                            _fixedAssetsTotal = _lv0Total * ((_iLstDict.Key[0] == _acctTypePositiveStr) ? 1 : -1);
                        else if (_iLstDict.Value == _currentAssetsItems)
                            _currentAssetsTotal = _lv0Total * ((_iLstDict.Key[0] == _acctTypePositiveStr) ? 1 : -1);
                        else if (_iLstDict.Value == _currentLiabilitiesItems)
                            _currentLiabilitiesTotal = _lv0Total * ((_iLstDict.Key[0] == _acctTypePositiveStr) ? 1 : -1);
                        else if (_iLstDict.Value == _capitalItems)
                            _capitalTotal = _lv0Total * ((_iLstDict.Key[0] == _acctTypePositiveStr) ? 1 : -1);
                    }
                    else {
                        //Set Title
                        _ws.Cells[_rowId - 1, 1].Value = _iLstDict.Key[2];

                        _ws.Cells[_rowId - 1, _startCol - 1].Value = 0;
                        _colCnt = _ws.CalculateMaxUsedColumns();

                        for (int i = 0; i < _colCnt; i++)
                            _ws.Cells[_rowId - 1, i].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);

                        _ws.Cells[_rowId - 1, _startCol - 1].Style.Font.Weight = ExcelFont.BoldWeight;
                        //_ws.Cells[_rowId - 1, _startCol - 1].Style.NumberFormat = _stringFormat;
                        _rowId++;
                    }
                }

                _colCnt = _ws.CalculateMaxUsedColumns();

                //Set Net Current Account
                _ws.Cells[_rowId - 1, 1].Value = Lang.txtNetAsset;
                for (int i = 0; i < _colCnt; i++)
                    _ws.Cells[_rowId - 1, i].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);

                _ws.Cells[_rowId - 1, _startCol - 1].Value = _currentLiabilitiesTotal - (_fixedAssetsTotal + _currentAssetsTotal);
                _ws.Cells[_rowId - 1, _startCol - 1].Style.Font.Weight = ExcelFont.BoldWeight;
                _ws.Cells[_rowId - 1, _startCol - 1].Style.NumberFormat = _stringFormat;

                _rowId++;

                _ws.Cells[_rowId - 1, 1].Value = Lang.txtShareCapital;
                for (int i = 0; i < _colCnt; i++)
                    _ws.Cells[_rowId - 1, i].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);

                _ws.Cells[_rowId - 1, _startCol - 1].Value = _capitalTotal;
                _ws.Cells[_rowId - 1, _startCol - 1].Style.Font.Weight = ExcelFont.BoldWeight;
                _ws.Cells[_rowId - 1, _startCol - 1].Style.NumberFormat = _stringFormat;

                _rowId++;

                //for (int i = 0; i < _colCnt; i++)
                //    _ws.Columns[i].AutoFit();

                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}