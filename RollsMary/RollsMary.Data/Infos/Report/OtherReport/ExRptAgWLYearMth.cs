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
    /// 58. 上下數總報表
    /// Export58AtRptAgWLYearMth
    /// </summary>
    public class ExRptAgWLYearMth : BaseExcelReport, IExcelReport {

        public ExRptAgWLYearMth(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pLocation = "";
            string pLocationName = "";
            string pWithHiddenPlay = "N";//OP#44929,保密玩


            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pWithHiddenPlay"] is string) pWithHiddenPlay = __valCollect["pWithHiddenPlay"].ToString();

            string _template5Path = __currDirectory + "ExcelTemplate\\RptAgWLYearMth.xlsx"; // Server.MapPath("~/ExcelTemplate/RptAgWLYearMth.xlsx");
            ReportInfo _info = new ReportInfo();
            try {
                List<GetRptAgWLYearMthResult> _lstMain = new List<GetRptAgWLYearMthResult>();

                if (pYearMth != "")
                    //_lstMain = _info.GetAgWLYearMth(pLocation, pLocationGrp, pCompNo, pCageCodeIn, pAgentCodeIn, pYearMth, pLineGrp).OrderBy(o => o.wCompName).ToList<GetRptAgWLYearMthResult>();
                    _lstMain = _info.GetAgWLYearMth(pLocation, pLocationGrp, pCompNo, pCageCodeIn, pAgentCodeIn, pYearMth, pLineGrp, pIncludeInactiveAccount, pWithHiddenPlay).OrderBy(o => o.wCageCName).ToList<GetRptAgWLYearMthResult>();

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                    //if (_info.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                    //pCompaniesStr = string.Join(",", _info.GetMCompany().Where(q => q.wCompNo == pCompNo).Select(q => q.wCName).ToArray<string>());
                }
                __excel.LoadXlsx(_template5Path, XlsxOptions.None);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                //上下數月結總表
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRAGWLYEARMTHRPT_Report;
                _ws.Cells["E2"].Value = _info.GetCurrencyCode(pLocation);
                _ws.Cells["B2"].Value = pLocationName;
                _ws.Cells["B3"].Value = pCompaniesStr;
                _ws.Cells["B4"].Value = pYearMth.Substring(0, 4) + "-" + pYearMth.Substring(4, 2);
                _ws.Cells["E4"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ") + " (" + __compMainName + ")";
                // No Record
                if (_lstMain.Count() == 0) {
                    _ws.Cells["A6"].Value = Lang.txtMsgNoRecord;
                } else {
                    var _Currlst = from q in _lstMain
                                   group q.wCurrCode
                                   by new { q.wCurrCode };

                    int _CurWorksheets = 0;

                    //loop for add sheets
                    foreach (var _Curr in _Currlst) {
                        _ws = __excel.Worksheets[0];
                        if (_CurWorksheets > 0) {
                            _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_Curr.Key.wCurrCode) ? "NIL" : _Curr.Key.wCurrCode, _ws);
                        } else {
                            _ws.Name = string.IsNullOrWhiteSpace(_Curr.Key.wCurrCode) ? "NIL" : _Curr.Key.wCurrCode;
                        }
                        _ws.Cells["E2"].Value = _Curr.Key.wCurrCode;//__wcf.GetCurrCode(pLocation);
                        _CurWorksheets++;
                    }

                    //reset sheet
                    _CurWorksheets = 0;

                    foreach (var _Curr in _Currlst) {
                        int _startRow = 6;
                        _ws = __excel.Worksheets[_CurWorksheets];

                        List<GetRptAgWLYearMthResult> _lst = _lstMain.Where(q => q.wCurrCode == _Curr.Key.wCurrCode).ToList();

                        if (_lst.Count > 0) {
                            string _rowNumStr = _startRow.ToString();

                            //List<string> _compNameLst = _lst.Where(w => w.wCompName != "").OrderBy(o => o.wCompName).Select(s => s.wCompName).Distinct().ToList();
                            List<string> _compNameLst = _lst.Where(w => w.wCageCName != "").OrderBy(o => o.wCageCName).Select(s => s.wCageCName).Distinct().ToList();

                            List<int> _subSumRowList = new List<int>();
                            char[] _ALChars = "DEF".ToCharArray();

                            foreach (var _cn in _compNameLst) {
                                _ws.Cells["A" + _rowNumStr].Value = _cn;

                                foreach (char _c in _ALChars) {
                                    _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                }
                                _startRow++;
                                _rowNumStr = _startRow.ToString();
                                decimal _winTotal = 0;
                                decimal _lossTotal = 0;
                                //foreach (var item in _lst.Where(w => w.wCompName == _cn)) {
                                foreach (var item in _lst.Where(w => w.wCageCName == _cn)) {
                                    _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode_Display;
                                    _ws.Cells["C" + _rowNumStr].Value = item.wAgentName;
                                    _ws.Cells["D" + _rowNumStr].Value = (item.wWinAmt == null) ? 0.ToString(ConstantString.STR_AMT_FORMAT) : ((decimal)item.wWinAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                                    _ws.Cells["E" + _rowNumStr].Value = (item.wLosAmt == null) ? 0.ToString(ConstantString.STR_AMT_FORMAT) : ((decimal)item.wLosAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                                    _ws.Cells["E" + _rowNumStr].Style.Font.Color = Color.Red;
                                    _ws.Cells["F" + _rowNumStr].Value = (item.wTotAmt == null) ? 0.ToString(ConstantString.STR_AMT_FORMAT) : ((decimal)item.wTotAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT);

                                    foreach (char _c in _ALChars) {
                                        _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                    }

                                    _startRow++;
                                    _rowNumStr = _startRow.ToString();
                                    _winTotal += (item.wWinAmt == null) ? 0 : (decimal)item.wWinAmt;
                                    _lossTotal += (item.wLosAmt == null) ? 0 : (decimal)item.wLosAmt;
                                }

                                _ws.Cells["C" + _rowNumStr].Value = _cn + Lang.txtSum + ":";
                                _ws.Cells["D" + _rowNumStr].Value = (_winTotal / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                                _ws.Cells["E" + _rowNumStr].Value = (_lossTotal / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                                _ws.Cells["E" + _rowNumStr].Style.Font.Color = Color.Red;
                                _ws.Cells["F" + _rowNumStr].Value = ((_winTotal + _lossTotal) / 10000).ToString(ConstantString.STR_AMT_FORMAT);

                                foreach (char _c in _ALChars) {
                                    _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                    _ws.Cells[_c + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                }
                                _startRow++;
                                _rowNumStr = _startRow.ToString();
                            }

                            //foreach (var item in _lst) {
                            //    _ws.Cells["A" + _rowNumStr].Value = item.wCompName;
                            //    _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode;
                            //    _ws.Cells["C" + _rowNumStr].Value = item.wAgentName;
                            //    _ws.Cells["D" + _rowNumStr].Value = (item.wWinAmt == null) ? 0.ToString(ConstantString.STR_AMT_FORMAT) : ((decimal)item.wWinAmt).ToString(ConstantString.STR_AMT_FORMAT);
                            //    _ws.Cells["E" + _rowNumStr].Value = (item.wLosAmt == null) ? 0.ToString(ConstantString.STR_AMT_FORMAT) : ((decimal)item.wLosAmt).ToString(ConstantString.STR_AMT_FORMAT);
                            //    _ws.Cells["E" + _rowNumStr].Style.Font.Color = Color.Red;
                            //    _ws.Cells["F" + _rowNumStr].Value = (item.wTotAmt == null) ? 0.ToString(ConstantString.STR_AMT_FORMAT) : ((decimal)item.wTotAmt).ToString(ConstantString.STR_AMT_FORMAT);

                            //    char[] _ALChars = "DEF".ToCharArray();
                            //    foreach (char _c in _ALChars) {
                            //        _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            //    }

                            //    _rowNum++;
                            //    _rowNumStr = _rowNum.ToString();
                            //}
                        }
                        _CurWorksheets++;
                    }
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex); //  Response.Write(ex.Message);
            }
            return __streamArr;
        }
    }
}
