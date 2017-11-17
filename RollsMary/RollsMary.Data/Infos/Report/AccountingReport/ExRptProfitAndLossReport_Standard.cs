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
    ///75.損益表
    ///  Export75RptProfitAndLossReport_Standard
    /// </summary>
    public class ExRptProfitAndLossReport_Standard : BaseExcelReport, IExcelReport {

        public ExRptProfitAndLossReport_Standard(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            try {
                String _stringFormat = "0,##0.00;(0,##0.00);";
                string _locationGrpCName = "";
                string pPeriodCode = "";
                ReportInfo _info = new ReportInfo();
                ReportAccountInfo _infoAccount = new ReportAccountInfo();
                //string pSettleCurrCode = "";
                if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
                if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
                if (__valCollect["pDeptCode"] is string) pDeptCode = __valCollect["pDeptCode"].ToString();
                if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
                if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
                if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
                //if (__valCollect["pSettleCurrCode"] is string) pSettleCurrCode = __valCollect["pSettleCurrCode"].ToString();
                if (__valCollect["pPeriodCode"] is string) pPeriodCode = __valCollect["pPeriodCode"].ToString();
               
                if (string.IsNullOrEmpty(pLocationGrp)) {
                    _locationGrpCName = Lang.global_txtAll;
                }
                else {
                    _locationGrpCName = _info.GetRptFnLocationGrpCName(pLocationGrp);
                    //_locationGrpCName = _info.GetVwCountry().Where(w => w.wLocationGrp == pLocationGrp).Select(s => s.wTitle).FirstOrDefault() ?? "";
                }

                string pAcctPeriodDesc = "";
                if (__valCollect["pAcctPeriodDesc"] is string) pAcctPeriodDesc = __valCollect["pAcctPeriodDesc"].ToString();

                string _acctTypePositiveStr = "C";
                string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingProfitAndLoss_Standard.xlsx"; // Server.MapPath("~/ExcelTemplate/RptAccountingProfitAndLoss_Standard.xlsx");

                if (!string.IsNullOrEmpty(pPeriodCode)) {
                 List<GetSysPeriodListResult> _sysPeriod =    _infoAccount.GetSysPeriodList();
                   GetSysPeriodListResult _sp = _sysPeriod.Where(x => x.wPeriodCode == pPeriodCode).FirstOrDefault();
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

                List<GetRptProfitAndLossResult> _lst = _infoAccount.GetRptProfitAndLoss(pCompNo, pDeptCode, pFDate, pTDate, pLineGrp, "ALL", pLocationGrp,"MAIN").ToList();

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

                //傳統損益表
                _ws.Cells["A1"].Value = __compGroupName + Lang.txtAProfitAndLossStandard;
                _ws.Cells["A2"].Value += pFDate.Value.ToString(ConstantString.STR_DATE) + " " + Lang.global_txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATE);//pAcctPeriodDesc;
                _ws.Cells["A3"].Value += pDeptCode;
                _ws.Cells["F3"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["G4"].Value = __compMainName;
                _ws.Cells["G5"].Value = _locationGrpCName;

                int _startRow = 8;
                int _rowId = _startRow;
                string _rowIdStr = "";
                //Get Level 1
                // var _baseItems = _lst.Where(w => w.wParentAcctCode == "root").OrderBy(o => o.wAcctNo).ToList();

                List<GetRptProfitAndLossResult> _incomeItems = (from _records in _lst
                                                                   where _records.wParentAcctCode == "NET PRO" && _records.wNormBal.Value.ToString() == "C"
                                                                   select new GetRptProfitAndLossResult { wAcctCode = _records.wAcctCode, wAcctName = _records.wAcctName, wNormBal = _records.wNormBal, wAcctNo = _records.wAcctNo }).ToList();

                List<GetRptProfitAndLossResult> _expenseItems = (from _records in _lst
                                                                    where _records.wParentAcctCode == "NET PRO" && _records.wNormBal.Value.ToString() == "D"
                                                                    select new GetRptProfitAndLossResult { wAcctCode = _records.wAcctCode, wAcctName = _records.wAcctName, wNormBal = _records.wNormBal, wAcctNo = _records.wAcctNo }).ToList();

                Dictionary<List<string>, List<GetRptProfitAndLossResult>> _itemsDict = new Dictionary<List<string>, List<GetRptProfitAndLossResult>>();

                _itemsDict.Add(new List<string>() { Lang.txtInCome, Lang.txtProfit }, _incomeItems);
                _itemsDict.Add(new List<string>() { Lang.txtExpense, Lang.txtTotalExpense }, _expenseItems);

                decimal _incomeTotal = 0;
                decimal _expenseTotal = 0;

                int _colCnt = 0;

                foreach (KeyValuePair<List<string>, List<GetRptProfitAndLossResult>> _iLstDict in _itemsDict) {
                    var _lv1CodeList = _iLstDict.Value.Select(s => new { wAcctCode = s.wAcctCode, wAcctName = s.wAcctName, wNormBal = s.wNormBal, wAcctNo = s.wAcctNo }).Distinct().ToList();
                    decimal _lv0Total = 0;

                    if (_lv1CodeList.Count() > 0) {
                        _rowIdStr = _rowId.ToString();
                        //Set Title
                        _ws.Cells["A" + _rowIdStr].Value = _iLstDict.Key[0];
                        _col = _startCol;
                        _rowId++;

                        foreach (var lv1Code in _lv1CodeList) {
                            //Get Level 2
                            var _lv2Items = _lst.Where(w => w.wParentAcctCode == lv1Code.wAcctCode).OrderBy(o => o.wAcctNo).ToList();
                            var _lv2CodeList = _lv2Items.Select(s => new { wAcctCode = s.wAcctCode, wAcctName = s.wAcctName, wNormBal = s.wNormBal, wAcctNo = s.wAcctNo }).Distinct().ToList();

                            if (_lv2Items.Sum(s => s.wCurAmt) != 0) {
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

                                if (_lv3Items.Sum(s => s.wCurAmt) != 0) {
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

                                    if (_lv4Items.Sum(s => s.wCurAmt) != 0) {
                                        _rowIdStr = _rowId.ToString();
                                        //Set Level 3
                                        _ws.Cells["D" + _rowIdStr].Value = lv3Code.wAcctName;
                                        _col = _startCol;

                                        _rowId++;
                                    }

                                    decimal _lv3Total = 0;
                                    foreach (var lv4Code in _lv4CodeList) {
                                        decimal _lv4Total = _lv4Items.Where(w => w.wAcctCode == lv4Code.wAcctCode).Sum(s => s.wCurAmt);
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
                                            //_rowId++;
                                        }
                                    }

                                    var _lv3obj = _acctTotal.Where(w => w.wAcctCode == lv3Code.wAcctCode).FirstOrDefault();
                                    if (_lv3obj != null && _lv3obj.cnt > 0) {
                                        //_rowId++;
                                        //_ws.Cells[_rowId - 2, _startCol - 1].Value = _lv3Total * (lv3Code.wNormBal == _acctTypePositiveStr ? 1 : -1);
                                        //_ws.Cells[_rowId - 2, _startCol - 1].Style.NumberFormat = _stringFormat;
                                        // _ws.Cells[_rowId - 2, _startCol - 1].Style.FillPattern.SetSolid(Color.Yellow);
                                        //_ws.Cells["F" + _rowIdStr].Value = "小計: " + (_lv3Total * (lv3Code.wNormBal == _acctTypePositiveStr ? 1 : -1));
                                    }
                                    else {
                                        decimal _sumAmt = _lv3Items.Where(w => w.wAcctCode == lv3Code.wAcctCode).Sum(s => s.wCurAmt);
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
                                    //_rowId++;
                                    //_ws.Cells[_rowId - 2, _startCol - 1].Value = _lv2Total * (lv2Code.wNormBal == _acctTypePositiveStr ? 1 : -1);
                                    //_ws.Cells[_rowId - 2, _startCol - 1].Style.NumberFormat = _stringFormat;
                                    //_ws.Cells[_rowId - 2, _startCol - 1].Style.FillPattern.SetSolid(Color.Goldenrod);
                                    //_ws.Cells["D" + _rowIdStr].Value = "小計: " + (_lv2Total * (lv2Code.wNormBal == _acctTypePositiveStr ? 1 : -1));
                                }
                                else {
                                    decimal _sumAmt = _lv2Items.Where(w => w.wAcctCode == lv2Code.wAcctCode).Sum(s => s.wCurAmt);
                                    if (_sumAmt != 0) {
                                        //Set Level 2
                                        _rowIdStr = _rowId.ToString();
                                        _ws.Cells["C" + _rowIdStr].Value = lv2Code.wAcctName;

                                        _rowId++;

                                        _ws.Cells[_rowId - 2, _startCol - 1].Value = _sumAmt;
                                        _lv2Total = _sumAmt * (lv2Code.wNormBal.Value.ToString() == _acctTypePositiveStr ? 1 : -1);
                                        _ws.Cells[_rowId - 2, _startCol - 1].Style.NumberFormat = _stringFormat;
                                    }
                                    //_ws.Cells[_rowId - 2, _startCol - 1].Style.FillPattern.SetSolid(Color.Goldenrod);
                                    //_ws.Cells["D" + _rowIdStr].Value = "小計: " + (_sumAmt * (lv2Code.wNormBal == _acctTypePositiveStr ? 1 : -1));
                                }
                                _lv1Total += _lv2Total;
                            }

                            var _lv1obj = _acctTotal.Where(w => w.wAcctCode == lv1Code.wAcctCode).FirstOrDefault();
                            if (_lv1obj != null && _lv1obj.cnt > 0) {
                                //_rowId++;
                                //_ws.Cells[_rowId - 2, _startCol - 1].Value = _lv1Total * (lv1Code.wNormBal == _acctTypePositiveStr ? 1 : -1);
                                //_ws.Cells[_rowId - 2, _startCol - 1].Style.NumberFormat = _stringFormat;

                                //_ws.Cells[_rowId - 2, _startCol - 1].Style.FillPattern.SetSolid(Color.Gainsboro);
                                //_ws.Cells["B" + _rowIdStr].Value = "總數: " + (_lv1Total * (lv1Code.wNormBal == _acctTypePositiveStr ? 1 : -1));
                            }
                            else {
                                decimal _sumAmt = _acctTotal.Where(w => w.wAcctCode == lv1Code.wAcctCode).Select(s => s.wSumCurAmt).FirstOrDefault();
                                if (_sumAmt != 0) {
                                    //Set Level 1
                                    _rowIdStr = _rowId.ToString();
                                    _ws.Cells["B" + _rowIdStr].Value = lv1Code.wAcctName;

                                    _rowId++;

                                    _ws.Cells[_rowId - 2, _startCol - 1].Value = _sumAmt;
                                    _lv1Total = _sumAmt * (lv1Code.wNormBal.Value.ToString() == _acctTypePositiveStr ? 1 : -1);
                                    _ws.Cells[_rowId - 2, _startCol - 1].Style.NumberFormat = _stringFormat;
                                    //_ws.Cells[_rowId - 2, _startCol - 1].Style.FillPattern.SetSolid(Color.Gainsboro);
                                    //_ws.Cells["B" + _rowIdStr].Value = "總數: " + (_sumAmt * (lv1Code.wNormBal == _acctTypePositiveStr ? 1 : -1));
                                }
                            }
                            _lv0Total += _lv1Total;
                        }

                        //Set Title
                        _ws.Cells[_rowId - 1, 1].Value = _iLstDict.Key[1];

                        _ws.Cells[_rowId - 1, _startCol - 1].Value = _lv0Total * ((_iLstDict.Value == _incomeItems) ? 1 : -1);
                        _colCnt = _ws.CalculateMaxUsedColumns();

                        for (int i = 0; i < _colCnt; i++)
                            _ws.Cells[_rowId - 1, i].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);

                        _ws.Cells[_rowId - 1, _startCol - 1].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[_rowId - 1, _startCol - 1].Style.NumberFormat = _stringFormat;
                        _rowId++;

                        if (_iLstDict.Value == _incomeItems)
                            _incomeTotal = _lv0Total;
                        else if (_iLstDict.Value == _expenseItems)
                            _expenseTotal = _lv0Total;
                    }
                    else {
                        _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                    }
                }

                _colCnt = _ws.CalculateMaxUsedColumns();

                _ws.Cells[_rowId - 1, 1].Value = Lang.txtNetProfit;
                for (int i = 0; i < _colCnt; i++)
                    _ws.Cells[_rowId - 1, i].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);

                _ws.Cells[_rowId - 1, _startCol - 1].Value = _incomeTotal + _expenseTotal;
                _ws.Cells[_rowId - 1, _startCol - 1].Style.Font.Weight = ExcelFont.BoldWeight;
                _ws.Cells[_rowId - 1, _startCol - 1].Style.NumberFormat = _stringFormat;

                //for (int i = 0; i < _colCnt; i++)
                //    _ws.Columns[i].AutoFit();//Width = (int)(35.55 * 150);//AutoFit();

                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex); // Response.Write(ex.Message);
            }

            return __streamArr;
        }
    }
}