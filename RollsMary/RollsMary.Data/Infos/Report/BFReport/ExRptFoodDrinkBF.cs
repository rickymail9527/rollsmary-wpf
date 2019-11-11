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

    /// <summary>
    /// 49.食津累數報表
    ///  Export49RptFoodDrinkBF
    /// </summary>
    public class ExRptFoodDrinkBF : BaseExcelReport, IExcelReport {

        public ExRptFoodDrinkBF(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pShowCurrent = ConstantString.CHECKBOXVALUE_N, pExpireYearMth = "";
            string pShowFoodDrink = "";
            pShowReturn = ConstantString.CHECKBOXVALUE_N;
            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pExpireYearMth"] is string) pExpireYearMth = __valCollect["pExpireYearMth"].ToString();
            if (__valCollect["pShowFoodDrink"] is string) pShowFoodDrink = __valCollect["pShowFoodDrink"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            string _templatePath = __currDirectory + "ExcelTemplate\\RptFoodDrinkBF.xlsx"; // Server.MapPath("~/ExcelTemplate/RptFoodDrinkBF.xlsx");
            if (pShowFoodDrink.Equals(RFOODDRINKBFType.DFRTN.ToString())) {
                pShowReturn = ConstantString.CHECKBOXVALUE_Y;
            }
            if (pShowFoodDrink.Equals(RFOODDRINKBFType.CURRENT.ToString())) {
                pShowCurrent = ConstantString.CHECKBOXVALUE_Y;
            }

            try {
                //*wcf start
                ReportInfo _info = new ReportInfo();
                List<GetRptFoodDrinkBFResult> _allLst = new List<GetRptFoodDrinkBFResult>();
                Dictionary<string, List<GetRptFoodDrinkBFResult>> _dict = new Dictionary<string, List<GetRptFoodDrinkBFResult>>();
                if (pYearMth != "" && pYearMth.Length == 6) {
                    string _year = pYearMth.Substring(0, 4);
                    string _month = pYearMth.Substring(4, 2);
                    _allLst = _info.GetFoodDrinkBF(pCompNo, pCardCodeIn, pAgentCodeIn, _year, _month, pExpireYearMth, pShowReturn, pShowCurrent, pLineGrp, pLocationGrp, pIncludeInactiveAccount).ToList<GetRptFoodDrinkBFResult>();
                    //_allLst = _info.GetFoodDrinkBF(10, "", "", "2015", "10", "", "Y", "N", "", "mac01", pIncludeInactiveAccount).ToList<GetRptFoodDrinkBFResult>();
                    //_allLst = _info.GetFoodDrinkBF(0, "", "1000010180", "2017", "06", "", "Y", "N", "", "mac01", pIncludeInactiveAccount).ToList<GetRptFoodDrinkBFResult>();
                    //_allLst = _info.GetFoodDrinkBF(61, "", "", "2017", "06", "", "N", "N", "", "mac01", pIncludeInactiveAccount).ToList<GetRptFoodDrinkBFResult>();
                    //_allLst = _info.GetFoodDrinkBF(61, "", "", "2017", "06", "", "Y", "N", "", "mac01", pIncludeInactiveAccount).ToList<GetRptFoodDrinkBFResult>();
                    //_allLst = _info.GetFoodDrinkBF(0, "", "", "2017", "06", "", "N", "N", "", "mac01", pIncludeInactiveAccount).ToList<GetRptFoodDrinkBFResult>();
 

                }

                if (_allLst.Count() > 0) {
                    string _curCode = "";
                    foreach (GetRptFoodDrinkBFResult _rec in _allLst) {
                        _curCode = string.IsNullOrWhiteSpace(_rec.wCurrCode) ? "" : _rec.wCurrCode;
                        if (_dict.ContainsKey(_curCode)) {
                            _dict[_curCode].Add(_rec);
                        } else {
                            _dict.Add(_curCode, new List<GetRptFoodDrinkBFResult>() { _rec });
                        }
                    }
                }

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }
                //else if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Select(q => q.wCName).ToArray<string>());

                char[] _ALChars = "DEFGHIJKL".ToCharArray();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                //食津累數報表
                _tempWS.Cells["A1"].Value = __compGroupName + Lang.typeRFOODDRINKBFRPT_Report;
                _tempWS.Cells["B2"].Value = pCompaniesStr;
                _tempWS.Cells["B3"].Value = pYearMth.Substring(0, 4) + "-" + pYearMth.Substring(4, 2);
                _tempWS.Cells["L2"].Value = __compMainName;
                _tempWS.Cells["L3"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _tempWS.Cells["O3"].Value = Lang.txtDisplay + ": " + ((pShowReturn == "N") ? Lang.txtFReRecord +
                                        ((pShowCurrent == "N") ? "" : "(" + Lang.txtTMthRecord + ")") : Lang.txtAccURecord);
                int _tempStartRow = 5;

                foreach (KeyValuePair<string, List<GetRptFoodDrinkBFResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
                    List<GetRptFoodDrinkBFResult> _lst = _itemLst.Value;
                    int _startRow = _tempStartRow;
                    _ws.Cells["H2"].Value = Lang.wCurrCode + ":";
                    _ws.Cells["I2"].Value = _itemLst.Key;
                    string _rowNumStr = _startRow.ToString();
                    List<string> _agentNameLst = _lst.Where(w => w.wAgentCode_Display != "").OrderBy(o => o.wAgentCode_Display).Select(s => s.wAgentCode_Display).Distinct().ToList();
                    decimal _totalwInAmtShare = 0;
                    decimal decimal_totalwInAmt_wynn = 0;
                    decimal _totalwInAmtNonShare = 0;
                    decimal _totalwTotSetAmtShare = 0;
                    decimal decimal_totalwTotSetAmt_wynn = 0;
                    decimal _totalwTotSetAmtNonShare = 0;
                    decimal _totalwBalShare = 0;
                    decimal decimal_totalwBal_wynn = 0;
                    decimal _totalwBalNonShare = 0;

                    foreach (var _ac in _agentNameLst) {
                        _ws.Cells["A" + _rowNumStr].Value = _ac;
                        if (_lst.Where(w => w.wAgentCode_Display == _ac).Count() > 0) {
                            GetRptFoodDrinkBFResult _r = _lst.Where(w => w.wAgentCode_Display == _ac).First();
                            _ws.Cells["B" + _rowNumStr].Value = _r.wAgentName;
                            //_ws.Cells["C" + _rowNumStr].Value = _r.wCompName;
                        }

                        int _startRowNum = _startRow;

                        foreach (var item in _lst.Where(w => w.wAgentCode_Display == _ac)) {
                            //_ws.Cells["A" + _rowNumStr].Value = item.wAgentCode;
                            //_ws.Cells["B" + _rowNumStr].Value = item.wAgentName;
                            //_ws.Cells["C" + _rowNumStr].Value = item.wCompName;
                            _ws.Cells["C" + _rowNumStr].Value = item.wCageCName;
                            _ws.Cells["D" + _rowNumStr].Value = item.wInAmtShare;
                            _ws.Cells["E" + _rowNumStr].Value = item.wInAmt_wynn;
                            _ws.Cells["F" + _rowNumStr].Value = item.wInAmtNonShare;
                            _ws.Cells["G" + _rowNumStr].Value = item.wTotSetAmtShare;
                            _ws.Cells["H" + _rowNumStr].Value = item.wTotSetAmt_wynn;
                            _ws.Cells["I" + _rowNumStr].Value = item.wTotSetAmtNonShare;
                            _ws.Cells["J" + _rowNumStr].Value = item.wBalShare;
                            _ws.Cells["K" + _rowNumStr].Value = item.wBal_wynn;
                            _ws.Cells["L" + _rowNumStr].Value = item.wBalNonShare;
                            _ws.Cells["M" + _rowNumStr].Value = item.wYearMth;
                            _ws.Cells["N" + _rowNumStr].Value = item.wExpirePeriod;
                            _ws.Cells["O" + _rowNumStr].Value = item.wRemark;

                            foreach (char _c in _ALChars) {
                                _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,###;-#,###";
                            }

                            _startRow++;
                            _rowNumStr = _startRow.ToString();

                            _totalwInAmtShare += item.wInAmtShare ?? 0;
                            decimal_totalwInAmt_wynn += item.wInAmt_wynn ?? 0;
                            _totalwInAmtNonShare += item.wInAmtNonShare ?? 0;
                            _totalwTotSetAmtShare += item.wTotSetAmtShare ?? 0;
                            decimal_totalwTotSetAmt_wynn += item.wTotSetAmt_wynn ?? 0;
                            _totalwTotSetAmtNonShare += item.wTotSetAmtNonShare ?? 0;
                            _totalwBalShare += item.wBalShare ?? 0;
                            decimal_totalwBal_wynn += item.wBal_wynn ?? 0;
                            _totalwBalNonShare += item.wBalNonShare ?? 0;
                        }

                        CellRange crr = _ws.Rows[_startRow - 1].Cells;

                        crr["C"].Value = Lang.txtSubTotal + ":";
                        foreach (char _c in _ALChars) {
                            crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRowNum, _startRow - 1);
                            crr[_c.ToString()].Style.NumberFormat = "#,###;-#,###";
                            crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        }
                        _startRow++;
                        _startRow++;
                        _rowNumStr = _startRow.ToString();
                    }

                    int _endRow = _startRow;
                    if (_endRow > 0) {
                        CellRange crr = _ws.Rows[_endRow - 1].Cells;

                        crr["C"].Value = Lang.txtSum + ":";
                        crr["D"].Value = _totalwInAmtShare;
                        crr["E"].Value = decimal_totalwInAmt_wynn;
                        crr["F"].Value = _totalwInAmtNonShare;
                        crr["G"].Value = _totalwTotSetAmtShare;
                        crr["H"].Value = decimal_totalwTotSetAmt_wynn;
                        crr["I"].Value = _totalwTotSetAmtNonShare;
                        crr["J"].Value = _totalwBalShare;
                        crr["K"].Value = decimal_totalwBal_wynn;
                        crr["L"].Value = _totalwBalNonShare;

                        foreach (char _c in _ALChars) {
                            crr[_c.ToString()].Style.NumberFormat = "#,###;-#,###";
                            crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        }
                    }
                }

                if (_allLst.Count == 0) {
                    _tempWS.Cells["A" + _tempStartRow.ToString()].Value = Lang.txtMsgNoRecord;
                } else {
                    __excel.Worksheets[0].Delete();
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
