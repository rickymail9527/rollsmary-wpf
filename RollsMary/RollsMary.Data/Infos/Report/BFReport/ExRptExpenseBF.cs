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
    /// 48. 欠前消費報表
    /// Export48RptExpenseBF
    /// </summary>
    public class ExRptExpenseBF : BaseExcelReport, IExcelReport {

        public ExRptExpenseBF(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pShowCurrent = ConstantString.CHECKBOXVALUE_N;
            string pLocation = "";
            string pLocationName = "";
            string pShowBf = "";
            pShowReturn = ConstantString.CHECKBOXVALUE_N;

            if (__valCollect["pCompMainNo"] is string) int.TryParse(__valCollect["pCompMainNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pShowBf"] is string) pShowBf = __valCollect["pShowBf"].ToString();
            //if (__valCollect["pShowSettle"] is string) pShowReturn = __valCollect["pShowSettle"].ToString();
            //if (__valCollect["pShowCurrent"] is string) pShowCurrent = __valCollect["pShowCurrent"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            if (pShowBf.Equals(ExpenseBFSettleType.BFRTN.ToString()))
                pShowReturn = ConstantString.CHECKBOXVALUE_Y;
            if (pShowBf.Equals(ExpenseBFSettleType.CURRENT.ToString()))
                pShowCurrent = ConstantString.CHECKBOXVALUE_Y;

            string _templatePath = __currDirectory + "ExcelTemplate\\RptExpenseBF.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptExpenseBF.xlsx");

            try {
                //*wcf start
                ReportInfo _info = new ReportInfo();
                List<GetRptExpenseBFResult> _allLst = new List<GetRptExpenseBFResult>();

                if (pYearMth != "" && pYearMth.Length == 6) {
                    string _year = pYearMth.Substring(0, 4);
                    string _month = pYearMth.Substring(4, 2);
                    _allLst = _info.GetExpenseBF(pLocation, pLocationGrp, pCompNo, pAgentCodeIn, _year, _month, pShowReturn, pShowCurrent, pLineGrp, pIncludeInactiveAccount).ToList<GetRptExpenseBFResult>();
                }

                Dictionary<string, List<GetRptExpenseBFResult>> _dict = new Dictionary<string, List<GetRptExpenseBFResult>>();

                if (_allLst.Count() > 0) {
                    string _curCode = "";
                    foreach (GetRptExpenseBFResult _rec in _allLst) {
                        _curCode = string.IsNullOrWhiteSpace(_rec.wCurrCode) ? "" : _rec.wCurrCode;
                        if (_dict.ContainsKey(_curCode)) {
                            _dict[_curCode].Add(_rec);
                        } else {
                            _dict.Add(_curCode, new List<GetRptExpenseBFResult>() { _rec });
                        }
                    }
                }

                if (pCompNo == 0) {
                    pCompaniesStr = Lang.typeCompAll;
                } else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }
                //else if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                //   pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Select(q => q.wCName).ToArray<string>());

                char[] _ALChars = "DEFG".ToCharArray();

                string _langCode = pLangCode;
                string _langType = "rExpenseBF";
                var _langList = _info.GetRptLang(_langCode, _langType).ToList();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                //欠前消費報表
                _tempWS.Cells["A1"].Value = __compGroupName + _info.GetRptTranslatedCode(_langList, _langCode, "txtTitle", Lang.typeREXPENSEBFRPT_Report, _langType);
                _tempWS.Cells["A3"].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtCompany", _tempWS.Cells["A3"].Value.ToString()) + ":";
                _tempWS.Cells["B3"].Value = pCompaniesStr;
                _tempWS.Cells["A4"].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtMonth", _tempWS.Cells["A4"].Value.ToString()) + ":";
                _tempWS.Cells["B4"].Value = pYearMth.Substring(0, 4) + "-" + pYearMth.Substring(4, 2);
                _tempWS.Cells["E3"].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtPrintLocation", _tempWS.Cells["E3"].Value.ToString()) + ":";
                _tempWS.Cells["F3"].Value = __compMainName;
                _tempWS.Cells["E4"].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtPrintDate", _tempWS.Cells["F3"].Value.ToString()) + ":";
                _tempWS.Cells["F4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["H4"].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtShowType", Lang.visible, _langType) + ": " + ((pShowReturn == "N") ? Lang.txtArrRemainRecord +
                                         ((pShowCurrent == "N") ? "" : "(" + Lang.txtTMthRecord + ")") : Lang.txtReRecord);

                //_ws.Cells["E2"].Value = __wcf.GetCurrCode(pLocation);
                _tempWS.Cells["A2"].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtLocation", _tempWS.Cells["A2"].Value.ToString()) + ":";
                _tempWS.Cells["B2"].Value = pLocationName;
                int _tempStartRow = 6;
                string _startRowStr = "5";
                _tempWS.Cells["A" + _startRowStr].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtAccount", _tempWS.Cells["A" + _startRowStr].Value.ToString());
                _tempWS.Cells["B" + _startRowStr].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtAgentName", _tempWS.Cells["B" + _startRowStr].Value.ToString());
                _tempWS.Cells["C" + _startRowStr].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtCompany", _tempWS.Cells["C" + _startRowStr].Value.ToString());
                _tempWS.Cells["D" + _startRowStr].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtExpense", _tempWS.Cells["D" + _startRowStr].Value.ToString(), _langType);
                _tempWS.Cells["E" + _startRowStr].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtCardExpense", _tempWS.Cells["E" + _startRowStr].Value.ToString(), _langType);
                _tempWS.Cells["F" + _startRowStr].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtPaid", _tempWS.Cells["F" + _startRowStr].Value.ToString(), _langType);
                _tempWS.Cells["G" + _startRowStr].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtBalance", _tempWS.Cells["G" + _startRowStr].Value.ToString(), _langType);
                _tempWS.Cells["H" + _startRowStr].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtYearMth", _tempWS.Cells["H" + _startRowStr].Value.ToString());
                _tempWS.Cells["I" + _startRowStr].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtRemark", _tempWS.Cells["I" + _startRowStr].Value.ToString());

                foreach (KeyValuePair<string, List<GetRptExpenseBFResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
                    _tempWS.Cells["D2"].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtCurrCode", _tempWS.Cells["D2"].Value.ToString()) + ":";
                    _ws.Cells["E2"].Value = _itemLst.Key;
                    List<GetRptExpenseBFResult> _lst = _itemLst.Value;
                    int _startRow = _tempStartRow;
                    string _rowNumStr = _startRow.ToString();
                    List<string> _agentNameLst = _lst.Where(w => w.wAgentCode_Display != "").OrderBy(o => o.wAgentCode_Display).Select(s => s.wAgentCode_Display).Distinct().ToList();
                    decimal _totalwInAmt = 0;
                    decimal _totalUOwInAmt = 0;
                    decimal _totalwTotSetAmt = 0;
                    decimal _totalwBalAmt = 0;

                    foreach (var _ac in _agentNameLst) {
                        _ws.Cells["A" + _rowNumStr].Value = _ac;
                        if (_lst.Where(w => w.wAgentCode_Display == _ac).Count() > 0) {
                            GetRptExpenseBFResult _r = _lst.Where(w => w.wAgentCode_Display == _ac).First();
                            _ws.Cells["B" + _rowNumStr].Value = _r.wAgentName;
                            //_ws.Cells["C" + _rowNumStr].Value = _r.wCompName;
                        }

                        int _startRowNum = _startRow;

                        foreach (var item in _lst.Where(w => w.wAgentCode_Display == _ac)) {
                            //_ws.Cells["A" + _rowNumStr].Value = item.wAgentCode;
                            //_ws.Cells["B" + _rowNumStr].Value = item.wAgentName;
                            _ws.Cells["C" + _rowNumStr].Value = item.wCompName;
                            if (item.wExpGroup != "UO") {
                                _ws.Cells["D" + _rowNumStr].Value = item.wInAmt;
                            } else {
                                _ws.Cells["E" + _rowNumStr].Value = item.wInAmt;
                            }
                            _ws.Cells["F" + _rowNumStr].Value = item.wTotSetAmt;
                            _ws.Cells["G" + _rowNumStr].Value = item.wBalAmt;
                            _ws.Cells["H" + _rowNumStr].Value = item.wYearMth;
                            _ws.Cells["I" + _rowNumStr].Value = item.wRemark;

                            foreach (char _c in _ALChars) {
                                _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,###;-#,###";
                            }

                            _startRow++;
                            _rowNumStr = _startRow.ToString();

                            _totalwInAmt += item.wExpGroup == "UO" ? 0 : item.wInAmt ?? 0;
                            _totalUOwInAmt += item.wExpGroup != "UO" ? 0 : item.wInAmt ?? 0;
                            _totalwTotSetAmt += item.wTotSetAmt ?? 0;
                            _totalwBalAmt += item.wBalAmt ?? 0;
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

                        crr["C"].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtSum", Lang.txtSum) + ":";
                        crr["D"].Value = _totalwInAmt;
                        crr["E"].Value = _totalUOwInAmt;
                        crr["F"].Value = _totalwTotSetAmt;
                        crr["G"].Value = _totalwBalAmt;

                        foreach (char _c in _ALChars) {
                            crr[_c.ToString()].Style.NumberFormat = "#,###;-#,###";
                            crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        }
                    }

                }

                if (_allLst.Count == 0) {
                    _tempWS.Cells["A6"].Value = _info.GetRptTranslatedCode(_langList, _langCode, "txtNoRecord", Lang.txtMsgNoRecord);
                } else {
                    __excel.Worksheets[0].Delete();
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
