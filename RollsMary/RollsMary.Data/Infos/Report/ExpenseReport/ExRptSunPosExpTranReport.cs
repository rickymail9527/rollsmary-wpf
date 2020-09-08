using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// SUNPOS消費管理->報表
    /// ExRptSunPosExpTranReport
    /// </summary>
    public class ExRptSunPosExpTranReport : BaseExcelReport, IExcelReport {
        public ExRptSunPosExpTranReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            try {

                var _info = new ReportInfo();
                List<GetRptSunPosExpTranResult> _expList = _info.GetRptSunPosExpTran(pCompNo, pCurrCode, pAgentCodeIn, pYearMth, pLineGrp).OrderBy(o => o.wAgentCode).ThenByDescending(od => od.wDate).ThenByDescending(od => od.wCurDateTime).ToList();
                if (!__isMacauTime && _expList.Count() > 0) {
                    foreach (var _rec in _expList) {
                        if (_rec.wCurDateTime != null) {
                            _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        }
                    }
                }

                if (pCompNo == 0) {
                    pCompaniesStr = Lang.typeCompAll.ToString();
                } else {
                    try {
                        pCompaniesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    } catch (Exception ex) {
                        AcsUtils.WriteEvtLog(ex.Message, ex);
                    }
                }

                string _templateSettlePath = __currDirectory + "ExcelTemplate\\RptSunPosExpTran.xlsx";
                __excel.LoadXlsx(_templateSettlePath, XlsxOptions.None);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = __compGroupName + Lang.txtRptSunPosExpTran;
                _ws.Cells["B2"].Value = pCompaniesStr;
                _ws.Cells["B3"].Value = pYearMth;
                _ws.Cells["E2"].Value = pCurrCode;
                if (!string.IsNullOrEmpty(pLineGrp)) {
                    _ws.Cells["G2"].Value = Lang.txtLineGrp + ": ";
                    _ws.Cells["H2"].Value = pLineGrp;
                }
                _ws.Cells["M2"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm");
                _ws.Cells["M3"].Value = __compMainName;

                int _startRow = 5;

                if (_expList.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    decimal _agentExpTotal_Ext = 0;
                    decimal _agentExpTotal_Int = 0;
                    string _currentAgent = _expList.FirstOrDefault().wAgentCodeIn;

                    foreach (var item in _expList) {
                        _ws.Cells["A" + _rowNumStr].Value = Convert.ToDateTime(item.wDate).ToString(ConstantString.STR_DATE);
                        _ws.Cells["B" + _rowNumStr].Value = Convert.ToDateTime(item.wCurDateTime).ToString("MM/dd HH:mm");
                        _ws.Cells["C" + _rowNumStr].Value = item.wCompCName;
                        _ws.Cells["D" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["E" + _rowNumStr].Value = item.wAgentCName;
                        _ws.Cells["F" + _rowNumStr].Value = item.wAuthCName;
                        _ws.Cells["G" + _rowNumStr].Value = item.wCurCode;
                        _ws.Cells["H" + _rowNumStr].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["H" + _rowNumStr].Value = ((item.wExpType == "I") ? (item.wAmount ?? 0) : 0);
                        _ws.Cells["I" + _rowNumStr].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["I" + _rowNumStr].Value = ((item.wExpType == "E") ? (item.wAmount ?? 0) : 0);
                        _ws.Cells["J" + _rowNumStr].Style.WrapText = true;
                        _ws.Cells["J" + _rowNumStr].Value = item.wRemark;
                        _ws.Cells["K" + _rowNumStr].Value = item.wUpdByCName;

                        if (_currentAgent == item.wAgentCodeIn) {
                            _agentExpTotal_Int = _agentExpTotal_Int + ((item.wExpType == "I") ? (item.wAmount ?? 0) : 0);
                            _agentExpTotal_Ext = _agentExpTotal_Ext + ((item.wExpType == "E") ? (item.wAmount ?? 0) : 0);
                        } else {
                            _ws.Cells["L" + (_rowNum - 1).ToString()].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                            _ws.Cells["L" + (_rowNum - 1).ToString()].Value = _agentExpTotal_Int;
                            _ws.Cells["M" + (_rowNum - 1).ToString()].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                            _ws.Cells["M" + (_rowNum - 1).ToString()].Value = _agentExpTotal_Ext;
                            _agentExpTotal_Int = ((item.wExpType == "I") ? (item.wAmount ?? 0) : 0);
                            _agentExpTotal_Ext = ((item.wExpType == "E") ? (item.wAmount ?? 0) : 0);
                            _currentAgent = item.wAgentCodeIn;
                        }

                        char[] _ALChars = "ABCDEFGHIJKLM".ToCharArray();
                        foreach (char _c in _ALChars) {
                            _ws.Cells[_c + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                    _ws.Cells["L" + (_rowNum - 1).ToString()].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                    _ws.Cells["L" + (_rowNum - 1).ToString()].Value = _agentExpTotal_Int;
                    _ws.Cells["M" + (_rowNum - 1).ToString()].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                    _ws.Cells["M" + (_rowNum - 1).ToString()].Value = _agentExpTotal_Ext;

                    int _endRow = _startRow + _expList.Count();
                    if (_endRow > 0) {
                        CellRange crr = _ws.Rows[_endRow - 1].Cells;
                        crr["G"].Value = Lang.txtSum + ":";
                        _ws.Cells["E3"].Formula = crr["H"].Formula = String.Format("=SUM(H{0}:H{1})", _startRow, _endRow - 1);
                        _ws.Cells["E3"].Style.NumberFormat = crr["H"].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["H3"].Formula = crr["I"].Formula = String.Format("=SUM(I{0}:I{1})", _startRow, _endRow - 1);
                        _ws.Cells["H3"].Style.NumberFormat = crr["I"].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
