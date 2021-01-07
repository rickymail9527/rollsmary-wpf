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
    /// 74.什支表
    ///  Export74RptProfitAndLossReport
    /// </summary>
    public class ExRptProfitAndLossReport : BaseExcelReport, IExcelReport {

        public ExRptProfitAndLossReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            try {
                String _stringFormat = "#,##0;(#,##0);";
                string _locationGrpCName = "";
                string _compCName = "";
                string _deptCName = "";
                string pSettleCurrCode = "";
                //string pPeriodCode = "";
                string pYearMth = "";
                string _pCurrDesc = "";
                string pAcctPeriodDesc = "";

                if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
                //if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
                if (__valCollect["pDeptCode"] is string) pDeptCode = __valCollect["pDeptCode"].ToString();
                if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
                if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
                if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
                if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
                if (__valCollect["pSettleCurrCode"] is string) pSettleCurrCode = __valCollect["pSettleCurrCode"].ToString();
                if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();                
                if (__valCollect["pCurrDesc"] is string) _pCurrDesc = __valCollect["pCurrDesc"].ToString();
                if (__valCollect["pAcctPeriodDesc"] is string) pAcctPeriodDesc = __valCollect["pAcctPeriodDesc"].ToString();

                //if (__valCollect["pYear"] is string) pYear = __valCollect["pYear"].ToString();
                //if (__valCollect["pPeriodCode"] is string) pPeriodCode = __valCollect["pPeriodCode"].ToString();              


                //*start wcf
                ReportInfo _info = new ReportInfo();
                ReportAccountInfo _infoAccount = new ReportAccountInfo();
                if (string.IsNullOrEmpty(pLocationGrp)) {
                    _locationGrpCName = Lang.global_txtAll;
                } else {
                    _locationGrpCName = _info.GetRptFnLocationGrpCName(pLocationGrp);
                    //_locationGrpCName = __wcf.GetVwCountry().Where(w => w.wLocationGrp == pLocationGrp).Select(s => s.wTitle).FirstOrDefault() ?? "";
                }

                if (pCompNo == 0) {
                    _compCName = Lang.txtSearchComboEmpty;
                } else {
                    _compCName = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    // _compCName = __wcf.GetMCompanyByCompNo(pCompNo).Select(s => s.wCName).FirstOrDefault() ?? "";
                }

                if (string.IsNullOrEmpty(pDeptCode)) {
                    _deptCName = Lang.txtSearchComboEmpty;
                } else {
                    _deptCName = _infoAccount.GetRptGlDept(pDeptCode).Select(s => s.wDeptName).FirstOrDefault() ?? "";
                    // _deptCName = __wcfAccounting.GetGlDept().Where(w => (w.wDeptCode == pDeptCode || pDeptCode == "")).Select(s => s.wDeptName).FirstOrDefault() ?? "";
                }

                string _acctTypePositiveStr_Report = "D";
                string _acctTypePositiveStr_Lv1 = "C";

                string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingProfitAndLoss.xlsx";

                //if (!string.IsNullOrEmpty(pPeriodCode)) {
                //    List<GetSysPeriodListResult> SysPeriodLstResult = _infoAccount.GetSysPeriodList();
                //    GetSysPeriodListResult _sp = SysPeriodLstResult.Where(x => x.wPeriodCode == pPeriodCode).FirstOrDefault();
                //    if (_sp != null) {
                //        pFDate = _sp.wDateStart;
                //        if (pFDate != null && !string.IsNullOrEmpty(pYear) && Convert.ToInt32(pYear) > 2010) {
                //            pFDate = pFDate.Value.AddYears(pFDate.Value.Year * -1 + Convert.ToInt32(pYear));
                //        }

                //        pTDate = _sp.wDateEnd;
                //        if (pTDate != null && !string.IsNullOrEmpty(pYear) && Convert.ToInt32(pYear) > 2010) {
                //            pTDate = pTDate.Value.AddYears(pTDate.Value.Year * -1 + Convert.ToInt32(pYear));
                //        }

                //        pYearMth = _sp.wDateStart.Value.Year.ToString() + _sp.wDateStart.Value.Month.ToString().PadLeft(2, '0');
                //    }
                //}

                List<GetRptProfitAndLossResult> _lst = _infoAccount.GetRptProfitAndLoss(pCompNo, pDeptCode, pFDate, pTDate, pLineGrp, pCurrCode, pLocationGrp, pSettleCurrCode).ToList();
                //List<GetRptCompExpShareResult> _vcesLst = _infoAccount.GetRptCompExpShare(0);
                List<GetRptCompExpShareGrpListResult> _compLst = _infoAccount.GetRptCompExpShareGrpList(pYearMth, pCompNo, pLocationGrp);
                //List<vwCompExpShare> _vcesLst = __wcfAccounting.GetVwCompExpShare().Where(w => w.wShareRate > 0).ToList();
                //List<vwCompExpShare> _compLst = __wcfAccounting.GetVwCompExpShare().Where(w => w.wShareRate > 0
                //                                                                            && (w.wCompNo == pCompNo || pCompNo == 0)
                //                                                                            && (w.wLocationGrp == pLocationGrp || pLocationGrp == "")).ToList();

                //_vcesLst.Where(w => w.wCompNo == 70).ToList().ForEach(i => i.wCompName = "永利1,2期");
                //_vcesLst.Where(w => w.wCompNo == 25).ToList().ForEach(i => i.wCompName = "凱旋門");

                //_compLst.Where(w => w.wCompNo == 70).ToList().ForEach(i => i.wCompName = "永利1,2期");
                //_compLst.Where(w => w.wCompNo == 25).ToList().ForEach(i => i.wCompName = "凱旋門");

                List<string> _acctNameLst = (from l in _lst select l.wAcctName).Distinct().ToList();

                //var _deptNameLst = wcfAccounting.GetGlDept().Select(s => new { wDeptName = s.wDeptName, wDeptCode = s.wDeptCode, wCompNo = 0, wOrdering = (int)(s.wOrdering ?? 0), wIsCompGroup = true, wColIndex = -1 }).OrderBy(o => o.wOrdering).Where(w => pCompNo == 0 || w.wCompNo == pCompNo).ToList();

                //_deptNameLst.AddRange((from l in _vcesLst select new { wDeptName = l.wCompName, wDeptCode = "", wCompNo = l.wCompNo, wOrdering = (int)(l.wOrdering ?? 0), wIsCompGroup = false, wColIndex = -1 }).Where(w => pDeptCode == "" || w.wDeptCode == pDeptCode).OrderBy(o => o.wOrdering));
                var _deptNameLst = _infoAccount.GetRptGlDept(pDeptCode).Select(s => new { wDeptName = s.wDeptName, wDeptEName = s.wDeptEName, wDeptCode = s.wDeptCode, wCompNo = 0, wOrdering = (int)(s.wOrdering ?? 0), wIsCompGroup = true, wColIndex = -1 }).OrderBy(o => o.wOrdering).ToList();
                // var _deptNameLst = __wcfAccounting.GetGlDept().Where(w => (w.wDeptCode == pDeptCode || pDeptCode == "")).Select(s => new { wDeptName = s.wDeptName, wDeptCode = s.wDeptCode, wCompNo = 0, wOrdering = (int)(s.wOrdering ?? 0), wIsCompGroup = true, wColIndex = -1 }).OrderBy(o => o.wOrdering).ToList();
                _deptNameLst.AddRange((from l in _compLst select new { wDeptName = l.wCompName, wDeptEName = "", wDeptCode = "", wCompNo = (int)l.wCompNo, wOrdering = (int)(l.wOrdering ?? 0), wIsCompGroup = false, wColIndex = -1 }).OrderBy(o => o.wOrdering));
                _deptNameLst.AddRange((from l in _lst where l.wDeptCode != "" && (!_deptNameLst.Any(c => c.wDeptName == l.wDeptName)) select new { wDeptName = l.wDeptName, wDeptEName = l.wDeptEName, wDeptCode = l.wDeptCode, wCompNo = Convert.ToInt32(l.wCompNo ?? 0), wOrdering = 9999, wIsCompGroup = false, wColIndex = -1 }));
                _deptNameLst.Insert(0, new { wDeptName = Lang.typeCompAll, wDeptEName = "Group", wDeptCode = "", wCompNo = 0, wOrdering = 0, wIsCompGroup = true, wColIndex = -1 });

                _deptNameLst = _deptNameLst.Distinct().ToList();

                //去掉wCompNo重複的
                for (int i = 0; i < _deptNameLst.Count; i++) {
                    if (_deptNameLst.Where(x => x.wDeptName == _deptNameLst[i].wDeptName).Count() > 1) {
                        _deptNameLst.Remove(_deptNameLst.Where(x => x.wDeptName == _deptNameLst[i].wDeptName).Last());
                        i--;
                    }
                }

                Dictionary<string, decimal> _deptSumDict = new Dictionary<string, decimal>();

                _deptNameLst.ForEach(i => _deptSumDict.Add(i.wDeptName, 0));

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
                int _startCol = 8;
                int _col = _startCol;
                int _startCompExpShareCol = 999;
                int _endCompExpShareCol = 0;
                int _endCompExpShareRow = 0;

                Dictionary<long, int> _compColIndexDict = new Dictionary<long, int>();

                foreach (var _dept in _deptNameLst) {
                    string _EName = string.IsNullOrEmpty(_dept.wDeptEName) ? "" : string.Format("{0}\r\n", _dept.wDeptEName);
                    _ws.Cells[5, _col].Value = _EName + _dept.wDeptName;
                    _ws.Cells[5, _col].Style.WrapText = true;
                    //_ws.Cells[_rowId - 1, 4].Style.

                    if (!_dept.wIsCompGroup) {
                        _ws.Cells[5, _col].Style.FillPattern.SetSolid(Color.Yellow);
                        _compColIndexDict.Add(_dept.wCompNo, _col);
                        if (_col < _startCompExpShareCol)
                            _startCompExpShareCol = _col;
                        if (_col > _endCompExpShareCol)
                            _endCompExpShareCol = _col;
                    } else {
                        _ws.Cells[5, _col].Style.FillPattern.SetSolid(Color.LightGray);
                    }

                    _ws.Cells[5, _col].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _col++;
                }

                //損益表
                string _titleCName = __compGroupName + Func.GetResourceLang("txtProfitAndLossSheet", LangType.zh_TW) + ((_pCurrDesc.Contains("(")) ? _pCurrDesc : "(" + _pCurrDesc + ")");
                string _titleEName = __compGroupEName + " " + Func.GetResourceLang("txtProfitAndLossSheet", LangType.en_GB) + "(" + pCurrCode + ")";
                _ws.Cells["A1"].Value = _titleCName + " " + _titleEName;
                _ws.Cells["A2"].Value += pFDate.Value.ToString(ConstantString.STR_DATE) + " " + Lang.global_txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATE);//pAcctPeriodDesc;
                _ws.Cells["A3"].Value += _deptCName;
                _ws.Cells["B4"].Value = _compCName;
                _ws.Cells["F3"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["G4"].Value = __compMainName;
                _ws.Cells["G5"].Value = _locationGrpCName;

                int _startRow = 7;
                int _rowId = _startRow;
                string _rowIdStr = "";
                //Get Level 1
                var _baseItems = _lst.Where(w => w.wParentAcctCode == "root").OrderBy(o => o.wAcctNo).ToList();
                var _lv1Items = from _records in _lst
                                where _baseItems.Any(a => a.wAcctCode == _records.wParentAcctCode)
                                select new { wAcctCode = _records.wAcctCode, wAcctName = _records.wAcctName, wAcctEName = _records.wAcctEName, wNormBal = _records.wNormBal, wAcctNo = _records.wAcctNo };

                var _lv1CodeList = _lv1Items.Select(s => new { wAcctCode = s.wAcctCode, wAcctName = s.wAcctName, wAcctEName = s.wAcctEName, wNormBal = s.wNormBal, wAcctNo = s.wAcctNo }).Distinct().ToList();
                decimal _lv0Total = 0;
                if (_lv1CodeList.Count() > 0) {
                    foreach (var lv1Code in _lv1CodeList) {
                        _rowIdStr = _rowId.ToString();
                        //Set Level 1
                        string _lv1EName = (string.IsNullOrEmpty(lv1Code.wAcctEName) ? "" : " " + lv1Code.wAcctEName);
                        _ws.Cells["A" + _rowIdStr].Value = lv1Code.wAcctNo.ToString();
                        _ws.Cells["B" + _rowIdStr].Value = lv1Code.wAcctName + _lv1EName;
                        //_ws.Cells["B" + _rowIdStr].Style.FillPattern.SetSolid(Color.Gainsboro);
                        _acctTypePositiveStr_Lv1 = lv1Code.wNormBal.Value.ToString();

                        _col = _startCol;
                        if (_acctTotal.Where(w => w.wAcctCode == lv1Code.wAcctCode).Count() == 0) {
                            foreach (var _dept in _deptNameLst) {
                                var _data = new decimal();
                                if (_dept.wDeptCode == "" && _dept.wCompNo == 0) {
                                    _data = _lst.Where(w => w.wDeptCode == _dept.wDeptCode && w.wCompNo == _dept.wCompNo && w.wAcctCode == lv1Code.wAcctCode).Sum(s => s.wCurAmt);
                                } else if (_dept.wDeptCode != "") {
                                    _data = _lst.Where(w => w.wDeptCode == _dept.wDeptCode && w.wAcctCode == lv1Code.wAcctCode).Sum(s => s.wCurAmt);
                                } else {
                                    _data = _lst.Where(w => w.wCompNo == _dept.wCompNo && w.wAcctCode == lv1Code.wAcctCode).Sum(s => s.wCurAmt);
                                }

                                if (_deptSumDict.ContainsKey(_dept.wDeptName))
                                    _deptSumDict[_dept.wDeptName] += _data * (lv1Code.wNormBal.Value.ToString() == _acctTypePositiveStr_Report ? 1 : -1);

                                _ws.Cells[_rowId - 1, _col].Value = _data * (lv1Code.wNormBal.Value.ToString() == _acctTypePositiveStr_Lv1 ? 1 : -1);
                                _ws.Cells[_rowId - 1, _col].Style.NumberFormat = _stringFormat;
                                _ws.Cells[_rowId - 1, _col].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                _col++;
                            }
                        }
                        _rowId++;

                        //Get Level 2
                        var _lv2Items = _lst.Where(w => w.wParentAcctCode == lv1Code.wAcctCode).OrderBy(o => o.wAcctNo).ToList();
                        var _lv2CodeList = _lv2Items.Select(s => new { wAcctCode = s.wAcctCode, wAcctName = s.wAcctName, wAcctEName = s.wAcctEName, wNormBal = s.wNormBal, wAcctNo = s.wAcctNo }).Distinct().ToList();
                        decimal _lv1Total = 0;
                        foreach (var lv2Code in _lv2CodeList) {
                            _rowIdStr = _rowId.ToString();
                            //Set Level 2
                            string _lv2EName = (string.IsNullOrEmpty(lv2Code.wAcctEName) ? "" : " " + lv2Code.wAcctEName);
                            _ws.Cells["C" + _rowIdStr].Value = lv2Code.wAcctNo.ToString();
                            _ws.Cells["D" + _rowIdStr].Value = lv2Code.wAcctName + _lv2EName;
                            _col = _startCol;
                            if (_acctTotal.Where(w => w.wAcctCode == lv2Code.wAcctCode).Count() == 0) {
                                foreach (var _dept in _deptNameLst) {
                                    var _data = new decimal();
                                    if (_dept.wDeptCode == "" && _dept.wCompNo == 0) {
                                        _data = _lst.Where(w => w.wDeptCode == _dept.wDeptCode && w.wCompNo == _dept.wCompNo && w.wAcctCode == lv2Code.wAcctCode).Sum(s => s.wCurAmt);
                                    } else if (_dept.wDeptCode != "") {
                                        _data = _lst.Where(w => w.wDeptCode == _dept.wDeptCode && w.wAcctCode == lv2Code.wAcctCode).Sum(s => s.wCurAmt);
                                    } else {
                                        _data = _lst.Where(w => w.wCompNo == _dept.wCompNo && w.wAcctCode == lv2Code.wAcctCode).Sum(s => s.wCurAmt);
                                    }

                                    if (_deptSumDict.ContainsKey(_dept.wDeptName))
                                        _deptSumDict[_dept.wDeptName] += _data * (lv2Code.wNormBal.Value.ToString() == _acctTypePositiveStr_Report ? 1 : -1);

                                    _ws.Cells[_rowId - 1, _col].Value = _data * (lv2Code.wNormBal.Value.ToString() == _acctTypePositiveStr_Lv1 ? 1 : -1);
                                    _ws.Cells[_rowId - 1, _col].Style.NumberFormat = _stringFormat;
                                    _ws.Cells[_rowId - 1, _col].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                    _col++;
                                }
                            }
                            _rowId++;

                            //Get Level 3
                            var _lv3Items = _lst.Where(w => w.wParentAcctCode == lv2Code.wAcctCode).OrderBy(o => o.wAcctNo).ToList();
                            var _lv3CodeList = _lv3Items.Select(s => new { wAcctCode = s.wAcctCode, wAcctName = s.wAcctName, wAcctEName = s.wAcctEName, wNormBal = s.wNormBal, wAcctNo = s.wAcctNo }).Distinct().ToList();
                            decimal _lv2Total = 0;
                            foreach (var lv3Code in _lv3CodeList) {
                                _rowIdStr = _rowId.ToString();
                                //Set Level 3
                                string _lv3EName = (string.IsNullOrEmpty(lv3Code.wAcctEName) ? "" : " " + lv3Code.wAcctEName);
                                _ws.Cells["E" + _rowIdStr].Value = lv3Code.wAcctNo.ToString();
                                _ws.Cells["F" + _rowIdStr].Value = lv3Code.wAcctName + _lv3EName;
                                _col = _startCol;
                                if (_acctTotal.Where(w => w.wAcctCode == lv3Code.wAcctCode).Count() == 0) {
                                    foreach (var _dept in _deptNameLst) {
                                        var _data = new decimal();
                                        if (_dept.wDeptCode == "" && _dept.wCompNo == 0) {
                                            _data = _lst.Where(w => w.wDeptCode == _dept.wDeptCode && w.wCompNo == _dept.wCompNo && w.wAcctCode == lv3Code.wAcctCode).Sum(s => s.wCurAmt);
                                        } else if (_dept.wDeptCode != "") {
                                            _data = _lst.Where(w => w.wDeptCode == _dept.wDeptCode && w.wAcctCode == lv3Code.wAcctCode).Sum(s => s.wCurAmt);
                                        } else {
                                            _data = _lst.Where(w => w.wCompNo == _dept.wCompNo && w.wAcctCode == lv3Code.wAcctCode).Sum(s => s.wCurAmt);
                                        }

                                        if (_deptSumDict.ContainsKey(_dept.wDeptName))
                                            _deptSumDict[_dept.wDeptName] += _data * (lv2Code.wNormBal.Value.ToString() == _acctTypePositiveStr_Report ? 1 : -1);

                                        _ws.Cells[_rowId - 1, _col].Value = _data * (lv3Code.wNormBal.Value.ToString() == _acctTypePositiveStr_Lv1 ? 1 : -1);
                                        _ws.Cells[_rowId - 1, _col].Style.NumberFormat = _stringFormat;
                                        _ws.Cells[_rowId - 1, _col].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                        _col++;
                                    }
                                }
                                _rowId++;

                                //Get Level 4
                                var _lv4Items = _lst.Where(w => w.wParentAcctCode == lv3Code.wAcctCode).OrderBy(o => o.wAcctNo).ToList();
                                var _lv4CodeList = _lv4Items.Select(s => new { wAcctCode = s.wAcctCode, wAcctName = s.wAcctName, wAcctEName = s.wAcctEName, wNormBal = s.wNormBal, wAcctNo = s.wAcctNo }).Distinct().ToList();
                                decimal _lv3Total = 0;
                                foreach (var lv4Code in _lv4CodeList) {
                                    _rowIdStr = _rowId.ToString();
                                    //Set Level 4
                                    string _lv4EName = (string.IsNullOrEmpty(lv4Code.wAcctEName) ? "" : " " + lv4Code.wAcctEName);
                                    _ws.Cells["G" + _rowIdStr].Value = lv4Code.wAcctNo.ToString();
                                    _ws.Cells["H" + _rowIdStr].Value = lv4Code.wAcctName + _lv4EName;
                                    _col = _startCol;
                                    if (_acctTotal.Where(w => w.wAcctCode == lv4Code.wAcctCode).Count() == 0) {
                                        foreach (var _dept in _deptNameLst) {
                                            var _data = new decimal();
                                            if (_dept.wDeptCode == "" && _dept.wCompNo == 0) {
                                                _data = _lst.Where(w => w.wDeptCode == _dept.wDeptCode && w.wCompNo == _dept.wCompNo && w.wAcctCode == lv4Code.wAcctCode).Sum(s => s.wCurAmt);
                                            } else if (_dept.wDeptCode != "") {
                                                _data = _lst.Where(w => w.wDeptCode == _dept.wDeptCode && w.wAcctCode == lv4Code.wAcctCode).Sum(s => s.wCurAmt);
                                            } else {
                                                _data = _lst.Where(w => w.wCompNo == _dept.wCompNo && w.wAcctCode == lv4Code.wAcctCode).Sum(s => s.wCurAmt);
                                            }

                                            if (_deptSumDict.ContainsKey(_dept.wDeptName))
                                                _deptSumDict[_dept.wDeptName] += _data * (lv4Code.wNormBal.Value.ToString() == _acctTypePositiveStr_Report ? 1 : -1);

                                            _ws.Cells[_rowId - 1, _col].Value = _data * (lv4Code.wNormBal.Value.ToString() == _acctTypePositiveStr_Lv1 ? 1 : -1);
                                            _ws.Cells[_rowId - 1, _col].Style.NumberFormat = _stringFormat;
                                            _ws.Cells[_rowId - 1, _col].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                            _col++;
                                        }
                                    }

                                    _rowIdStr = _rowId.ToString();
                                    decimal _lv4Total = _lv4Items.Where(w => w.wAcctCode == lv4Code.wAcctCode).Sum(s => s.wCurAmt);
                                    _rowId++;
                                    _lv3Total += (_lv4Total * (lv4Code.wNormBal.Value.ToString() == _acctTypePositiveStr_Report ? 1 : -1));
                                }
                                _rowIdStr = _rowId.ToString();
                                var _lv3obj = _acctTotal.Where(w => w.wAcctCode == lv3Code.wAcctCode).FirstOrDefault();
                                if (_lv3obj != null && _lv3obj.cnt > 0) {
                                } else {
                                    decimal _sumAmt = _lv3Items.Where(w => w.wAcctCode == lv3Code.wAcctCode).Sum(s => s.wCurAmt);
                                    _lv3Total = _sumAmt * (lv3Code.wNormBal.Value.ToString() == _acctTypePositiveStr_Report ? 1 : -1);
                                }
                                _lv2Total += _lv3Total;
                            }
                            _rowIdStr = _rowId.ToString();
                            var _lv2obj = _acctTotal.Where(w => w.wAcctCode == lv2Code.wAcctCode).FirstOrDefault();
                            if (_lv2obj != null && _lv2obj.cnt > 0) {
                            } else {
                                decimal _sumAmt = _lv2Items.Where(w => w.wAcctCode == lv2Code.wAcctCode).Sum(s => s.wCurAmt);
                                _lv2Total = _sumAmt * (lv2Code.wNormBal.Value.ToString() == _acctTypePositiveStr_Report ? 1 : -1);
                            }
                            _lv1Total += _lv2Total;
                        }

                        _rowIdStr = _rowId.ToString();
                        var _lv1obj = _acctTotal.Where(w => w.wAcctCode == lv1Code.wAcctCode).FirstOrDefault();
                        if (_lv1obj != null && _lv1obj.cnt > 0) {
                        } else {
                            decimal _sumAmt = _acctTotal.Where(w => w.wAcctCode == lv1Code.wAcctCode).Select(s => s.wSumCurAmt).FirstOrDefault();
                            _lv1Total = _sumAmt * (lv1Code.wNormBal.Value.ToString() == _acctTypePositiveStr_Report ? 1 : -1);
                        }
                        _lv0Total += _lv1Total;
                    }

                    _col = _startCol;
                    // _ws.Cells[_rowId - 1, _col - 1].Value = Lang.txtTotal;

                    foreach (KeyValuePair<string, decimal> _kvp in _deptSumDict) {
                        _ws.Cells[_rowId - 1, _col].Value = _kvp.Value;
                        _ws.Cells[_rowId - 1, _col].Style.NumberFormat = _stringFormat;
                        _ws.Cells[_rowId - 1, _col].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _col++;
                    }

                    _rowId++;

                    int _compExpShareRowID = _rowId;

                    //_ws.Cells[_rowId - 1, _startCol - 1].Value = _lv0Total;
                    //_ws.Cells[_rowId - 1, _startCol - 1].Style.Font.Weight = ExcelFont.BoldWeight;
                    //_ws.Cells[_rowId - 1, _startCol - 1].Style.NumberFormat = _stringFormat;

                    decimal _shareAmountTotal = _lst.Where(w => w.wCompNo == 0).Sum(s => s.wCurAmt * (s.wNormBal.ToString() == _acctTypePositiveStr_Report ? 1 : -1));
                    decimal _shareRateTotal = _compLst.Sum(s => s.wShareRate ?? 0);

                    int _shareTblStartCol = 1;

                    _rowId++;
                    _ws.Cells[_rowId - 1, 4].Value = __compGroupName + Lang.txtMsgCompShareDebt;
                    _ws.Cells[_rowId - 1, 4].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells[_rowId - 1, 6].Value = "TOTAL " + ((pSettleCurrCode == "MAIN") ? "HKD" : (pSettleCurrCode == "MAIN2") ? "RMB" : pCurrCode);
                    _ws.Cells[_rowId - 1, 6].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_rowId - 1, 6].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells[_rowId - 1, 7].Value = _shareAmountTotal;
                    _ws.Cells[_rowId - 1, 7].Style.NumberFormat = _stringFormat;

                    _rowId++;
                    _ws.Cells[_rowId - 1, _shareTblStartCol - 1].Value = "";
                    _ws.Cells[_rowId - 1, _shareTblStartCol].Value = DbLang.wCompName;
                    _ws.Cells[_rowId - 1, _shareTblStartCol + 1].Value = DbLang.wShareRate;
                    _ws.Cells[_rowId - 1, _shareTblStartCol + 2].Value = DbLang.wAmount;

                    int _cnt = 0;
                    int _startShareTblRow = _rowId + 1;
                    int _endShareTblRow = _rowId + 1;

                    _endCompExpShareRow = _compExpShareRowID - 1;
                    _ws.Cells[_compExpShareRowID - 1, _startCompExpShareCol - 1].Value = Lang.txtGrpExpCommitment + ": ";
                    _ws.Cells[_compExpShareRowID - 1, _startCompExpShareCol - 1].Style.Font.Weight = ExcelFont.BoldWeight;

                    _ws.Cells[_compExpShareRowID, _startCompExpShareCol - 1].Value = ((pFDate == null) ? "" : (((DateTime)pFDate).Year.ToString() + Lang.wYear + ((DateTime)pFDate).Month.ToString() + Lang.wMonth))
                                                                                     + Lang.txtTotalExpense;
                    _ws.Cells[_compExpShareRowID, _startCompExpShareCol - 1].Style.Font.Weight = ExcelFont.BoldWeight;
                    _ws.Cells[_compExpShareRowID, _startCompExpShareCol - 1].Style.Font.Size = 20 * 20;
                    _ws.Cells[_compExpShareRowID, _startCompExpShareCol - 1].Style.Font.Color = Color.MidnightBlue;
                    _ws.Cells[_compExpShareRowID, _startCompExpShareCol - 1].Style.FillPattern.SetSolid(Color.Yellow);
                    _ws.Cells[_compExpShareRowID, _startCompExpShareCol - 2].Style.FillPattern.SetSolid(Color.Yellow);

                    foreach (GetRptCompExpShareGrpListResult _ces in _compLst) {
                        _rowId++;
                        _endShareTblRow = _rowId;
                        _cnt++;
                        _ws.Cells[_rowId - 1, _shareTblStartCol - 1].Value = _cnt;
                        _ws.Cells[_rowId - 1, _shareTblStartCol - 1].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_rowId - 1, _shareTblStartCol].Value = _ces.wCompName;
                        _ws.Cells[_rowId - 1, _shareTblStartCol].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        _ws.Cells[_rowId - 1, _shareTblStartCol + 1].Value = _ces.wShareRate;
                        _ws.Cells[_rowId - 1, _shareTblStartCol + 1].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                        decimal _shareVal = _shareAmountTotal * ((_ces.wShareRate ?? 0) / _shareRateTotal);
                        _ws.Cells[_rowId - 1, _shareTblStartCol + 2].Value = _shareVal;
                        _ws.Cells[_rowId - 1, _shareTblStartCol + 2].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        //_ws.Cells[_rowId - 1, _shareTblStartCol + 2].Style.NumberFormat = _stringFormat;
                        _ws.Cells[_rowId - 1, _shareTblStartCol + 2].Style.NumberFormat = "#,##0.0#;(#,##0.0#);";//先保留两位，要不然有小数的话数据对不上
                        _ws.Cells[_rowId - 1, _shareTblStartCol + 2].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                        if (_compColIndexDict.Count() > 0) {
                            if (_compColIndexDict.ContainsKey(_ces.wCompNo ?? 0)) {
                                _ws.Cells[_compExpShareRowID - 1, _compColIndexDict[_ces.wCompNo ?? 0]].Value = _shareVal;
                                //_ws.Cells[_compExpShareRowID - 1, _compColIndexDict[_ces.wCompNo ?? 0]].Style.NumberFormat = _stringFormat;
                                _ws.Cells[_compExpShareRowID - 1, _compColIndexDict[_ces.wCompNo ?? 0]].Style.NumberFormat = "#,##0.0#;(#,##0.0#);";//先保留两位，要不然有小数的话数据对不上
                                _ws.Cells[_compExpShareRowID - 1, _compColIndexDict[_ces.wCompNo ?? 0]].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                                _ws.Cells[_compExpShareRowID, _compColIndexDict[_ces.wCompNo ?? 0]].Formula = String.Format("=SUM(" + GetExcelColumnName(_compColIndexDict[_ces.wCompNo ?? 0] + 1) + "{0}:" + GetExcelColumnName(_compColIndexDict[_ces.wCompNo ?? 0] + 1) + "{1})", _compExpShareRowID - 1, _compExpShareRowID);
                                //_ws.Cells[_compExpShareRowID, _compColIndexDict[_ces.wCompNo ?? 0]].Style.NumberFormat = _stringFormat;
                                _ws.Cells[_compExpShareRowID, _compColIndexDict[_ces.wCompNo ?? 0]].Style.NumberFormat = "#,##0.0#;(#,##0.0#);";//先保留两位，要不然有小数的话数据对不上
                                _ws.Cells[_compExpShareRowID, _compColIndexDict[_ces.wCompNo ?? 0]].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                _ws.Cells[_compExpShareRowID, _compColIndexDict[_ces.wCompNo ?? 0]].Style.Font.Weight = ExcelFont.BoldWeight;
                                _ws.Cells[_compExpShareRowID, _compColIndexDict[_ces.wCompNo ?? 0]].Style.Font.Size = 20 * 20;
                                _ws.Cells[_compExpShareRowID, _compColIndexDict[_ces.wCompNo ?? 0]].Style.Font.Color = Color.MidnightBlue;
                                _ws.Cells[_compExpShareRowID, _compColIndexDict[_ces.wCompNo ?? 0]].Style.FillPattern.SetSolid(Color.Yellow);
                            }
                        }
                    }

                    _rowId++;
                    _ws.Cells[_rowId - 1, _shareTblStartCol].Value = Lang.txtTotal + ": ";
                    _ws.Cells[_rowId - 1, _shareTblStartCol].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                    if (!((_rowId == _startShareTblRow) && (_startShareTblRow == _endShareTblRow))) {//解決循環引用警告
                        _ws.Cells[_rowId - 1, _shareTblStartCol + 1].Formula = String.Format("=SUM(C{0}:C{1})", _startShareTblRow, _endShareTblRow);
                    }
                    _ws.Cells[_rowId - 1, _shareTblStartCol + 1].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells[_rowId - 1, _shareTblStartCol + 1].Style.NumberFormat = "#,##0.0###;(#,##0.0###);";
                    _ws.Cells[_rowId - 1, _shareTblStartCol + 1].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                    if (!((_rowId == _startShareTblRow) && (_startShareTblRow == _endShareTblRow))) {//解決循環引用警告
                        _ws.Cells[_rowId - 1, _shareTblStartCol + 2].Formula = String.Format("=SUM(D{0}:D{1})", _startShareTblRow, _endShareTblRow);
                    }
                    _ws.Cells[_rowId - 1, _shareTblStartCol + 2].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    //_ws.Cells[_rowId - 1, _shareTblStartCol + 2].Style.NumberFormat = _stringFormat;
                    _ws.Cells[_rowId - 1, _shareTblStartCol + 2].Style.NumberFormat = "#,##0.0#;(#,##0.0#);";
                    _ws.Cells[_rowId - 1, _shareTblStartCol + 2].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                int _colCnt = _ws.CalculateMaxUsedColumns();
                for (int i = _startCol; i < _colCnt; i++) {
                    _ws.Columns[i].Width = (int)(35.55 * 150);//AutoFit();
                }

                for (int i = 6; i <= _endCompExpShareRow + 2; i++) {
                    _ws.Cells[i - 1, _startCompExpShareCol].Style.Borders.SetBorders(MultipleBorders.Left, Color.Red, LineStyle.Thick);
                }

                return ExportExcelStream(__excel);

                //  * end wcf*/
            } catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}