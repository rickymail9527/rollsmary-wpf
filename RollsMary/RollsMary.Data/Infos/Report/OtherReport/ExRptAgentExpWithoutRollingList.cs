using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 57.有消費沒轉碼戶口列表
    /// ExportAgent57ExpenseWithoutRollingList
    /// </summary>
    public class ExRptAgentExpWithoutRollingList : BaseExcelReport, IExcelReport {

        public ExRptAgentExpWithoutRollingList(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pLocation = "";
            string pLocationName = "";
            string pLocationGrp = "";

            DateTime pDateTime = new DateTime(1900, 1, 1);
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            //if (__valCollect["pLoginLocation"] is string) pLocation = __valCollect["pLoginLocation"].ToString();
            if (__valCollect["pLoginLocName"] is string) pLocationName = __valCollect["pLoginLocName"].ToString();
            //if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pFDate"] is string) pDateTime = (string.IsNullOrEmpty(__valCollect["pFDate"].ToString())) ? new DateTime(1900, 1, 1) : Convert.ToDateTime(__valCollect["pFDate"]);
            //if (__valCollect["pTDate"] is string) pTDate = (string.IsNullOrEmpty(__valCollect["pTDate"].ToString())) ? new DateTime(1900, 1, 1) : Convert.ToDateTime(__valCollect["pTDate"]);


            string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentExpenseWithoutRollingList.xlsx";
            ReportInfo _info = new ReportInfo();
            try {
                List<GetRptAgentExpNoRollingLstResult> _Mainlst = new List<GetRptAgentExpNoRollingLstResult>();

                _Mainlst = _info.GetAgentExpenseWithoutRollingList(pLocation, pLocationGrp, pCompNo, pCageCodeIn, pYearMth, pLineGrp, pDateTime).ToList();

                bool _IsSettleYearMth = false;
                if (_info.GetRptCurrShiftYearMth() == pYearMth) {
                    _IsSettleYearMth = true;
                }
                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                    //if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                    //pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Select(q => q.wCName).ToArray<string>());
                }
                //string _showBFDrink = ""; //A = Show 哂共用及非共用(選集團時用) N = Show 非共用(選非共用公司) S = Show 共用(選共用公司)
                //if (pCompNo == 0) {
                //    _showBFDrink = "A";
                //}
                //else {
                //    int _DrinkGrp = (int)__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).FirstOrDefault().wDrinkGrp;
                //    if (_DrinkGrp == 1) {
                //        _showBFDrink = "N";
                //    }
                //    else {
                //        _showBFDrink = "S";
                //    }
                //}
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //有消費沒有轉碼戶口報表
                _ws.Cells["A1"].Value = __compGroupName + (string.IsNullOrEmpty(pYearMth) ? Lang.type48hrsExpNoRolling_Report : Lang.txtRptAgeExpWithoutRoLst);
                //_ws.Cells["D2"].Value = _info.GetCurrencyCode(pLocation);
                //_ws.Cells["B2"].Value = pLocationName;
                _ws.Cells["A3"].Value = Lang.wComp + ": " + pCompaniesStr;
                _ws.Cells["A4"].Value = Lang.wDate + ": " + ((string.IsNullOrEmpty(pYearMth)) ? pDateTime.ToString(ConstantString.STR_DATEMINUTE) : pYearMth.Substring(0, 4) + "-" + pYearMth.Substring(4, 2));
                _ws.Cells["J3"].Value = Lang.txtPrintLocation + ": " + __compMainName;
                _ws.Cells["J4"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                char[] _ALChars = "EFG".ToCharArray();

                var _locationlst = from q in _Mainlst
                                   group q.wLocation
                                   by new { q.wLocation };

                int _CurWorksheets = 0;

                //loop for add sheets
                foreach (var _location in _locationlst) {
                    _ws = __excel.Worksheets[0];
                    if (_CurWorksheets > 0) {
                        _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_location.Key.wLocation) ? "NIL" : _location.Key.wLocation, _ws);
                    } else {
                        _ws.Name = string.IsNullOrWhiteSpace(_location.Key.wLocation) ? "NIL" : _location.Key.wLocation;
                    }

                    _ws.Cells["B2"].Value = _location.Key.wLocation;// __wcf.GetCurrCode(pLocation);

                    _CurWorksheets++;
                }

                //reset sheet
                _CurWorksheets = 0;
                if (_locationlst.Count().Equals(0))
                    _ws.Cells["B6"].Value = Lang.txtMsgNoRecord;
                foreach (var _location in _locationlst) {
                    _ws = __excel.Worksheets[_CurWorksheets];

                    //若消費大於食津才需要顯示
                    List<GetRptAgentExpNoRollingLstResult> _lst = _Mainlst.Where(q => q.wLocation == _location.Key.wLocation).Where(x => x.wExpAmt > x.wBFDrinkAmount || x.wNonExpAmt > x.wNonBFDrinkAmount).ToList();

                    //if (_showBFDrink == "N") {
                    //    _ws.Columns["E"].Delete();
                    //}
                    //else if (_showBFDrink == "S") {
                    //    _ws.Columns["F"].Delete();
                    //}
                    int _startRow = 6;

                    if (_lst.Count() > 0) {
                        int _rowNum = _startRow;
                        string _rowNumStr = _rowNum.ToString();

                        int _i = 0;
                        string _perviousAgent = "";

                        foreach (var item in _lst) {
                            _i++;
                            decimal _totExp = 0;
                            //若消費大於食津才需要顯示
                            //if (item.wExpAmt > item.wBFDrinkAmount || item.wNonExpAmt > item.wNonBFDrinkAmount) {
                            foreach (char _c in _ALChars) {
                                _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                            }

                            _ws.Cells["A" + _rowNumStr].Value = _i.ToString();
                            if (item.wAgentCode == _perviousAgent) {
                                _ws.Cells["B" + _rowNumStr].Value = "";
                                _ws.Cells["C" + _rowNumStr].Value = "";
                                _ws.Cells["D" + _rowNumStr].Value = "";
                                _ws.Cells["E" + _rowNumStr].Value = "";
                                _ws.Cells["F" + _rowNumStr].Value = "";
                            } else {
                                _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode_Display;
                                _ws.Cells["C" + _rowNumStr].Value = item.wCName;
                                _ws.Cells["D" + _rowNumStr].Value = item.IsShareHolder ?? 'N';
                                //2019-04-30 Fix wAccountType找不到對應的Value導致的Bug: RAGEXWITHOUTROLLSTRPT Object reference not set to an instance of an object.bug
                                _ws.Cells["E" + _rowNumStr].Value = Share.Global.OptionLst.AgentAccountTypeLst.Options_All.Where(x => x.Key.Equals(item.wAccountType)).Select(x => x.Title).FirstOrDefault();
                                // _ws.Cells["E" + _rowNumStr].Value = Share.Global.OptionLst.AgentAccountTypeLst.Options.Where(x => x.Key.Equals(item.wAccountType)).FirstOrDefault().Title;
                                _ws.Cells["F" + _rowNumStr].Value = item.wType.Equals("AGENT") ? Lang.wAgent : Lang.txtPlayer;
                            }
                            _ws.Cells["G" + _rowNumStr].Value = item.wCurCode;
                            _ws.Cells["H" + _rowNumStr].Value = item.wNumOfExp;
                            if (item.wExpAmt > item.wBFDrinkAmount) {
                                _ws.Cells["I" + _rowNumStr].Value = item.wExpAmt - item.wBFDrinkAmount;
                                _totExp += (item.wExpAmt - item.wBFDrinkAmount) ?? 0;
                            } else {
                                _ws.Cells["I" + _rowNumStr].Value = 0;
                            }
                            if (item.wNonExpAmt > item.wNonBFDrinkAmount) {
                                _ws.Cells["J" + _rowNumStr].Value = item.wNonExpAmt - item.wNonBFDrinkAmount;
                                _totExp += (item.wNonExpAmt - item.wNonBFDrinkAmount) ?? 0;
                            } else {
                                _ws.Cells["J" + _rowNumStr].Value = 0;
                            }
                            _ws.Cells["K" + _rowNumStr].Value = _totExp;

                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                            _perviousAgent = item.wAgentCode;
                            //}
                        }
                    } else {
                        _ws.Cells["B" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                    }

                    _CurWorksheets++;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}