using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 35.卡消費管理->報表
    /// Export35RptCardExpenseTran
    /// </summary>
    public class ExRptCardExpenseTranReport : BaseExcelReport, IExcelReport {

        public ExRptCardExpenseTranReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pCardNo = "";
            string pLineGrp = "";

            if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCardNo"] is string) pCardNo = __valCollect["pCardNo"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            try {
                //*wcf start
                var _info = new ReportInfo();
                List<GetRptExpTranResult> _expList = _info.GetRptVwExpTranList(pCompNo, pLineGrp, pAgentCodeIn, pCardNo, pYearMth)
                    .OrderBy(o => o.wAgentCode).ThenByDescending(od => od.wDate).ThenByDescending(od => od.wCurDateTime).ToList();
                if (!__isMacauTime && _expList.Count() > 0) {
                    foreach (var _rec in _expList) {
                        if (_rec.wCurDateTime != null) {
                            _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        }
                    }
                }
                // SHR_MODE -----------------------------------------------------------------------
                if (!String.IsNullOrEmpty(pAgentCodeIn)) {
                    //var _agent = __wcf.GetMAgentByCodeIn(pAgentCodeIn);
                    var _agent = _info.GetRptAgentList(pAgentCodeIn, "");
                    List<GetRptFnLevelListWithFilterResult> _SHRagentCodeInLst = new List<GetRptFnLevelListWithFilterResult>();
                    _SHRagentCodeInLst.Add(new GetRptFnLevelListWithFilterResult() { wAgentCodeIn = pAgentCodeIn });
                    if (_agent.Any()) {
                        if (_agent.FirstOrDefault().wAgentLevel == 1) {
                            _SHRagentCodeInLst.AddRange(_info.GetRptFnLevelListWithFilterList(null, pYearMth, "O", "O", "", pAgentCodeIn, 0, "Y").ToList());
                        }
                    }
                    _expList = _expList.Where(q => _SHRagentCodeInLst.Select(r => r.wAgentCodeIn).Contains(q.wAgentCodeIn)).ToList();
                }
                //------------------------------------------------------------------------------------

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll.ToString();
                else {
                    try {
                        //if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Count() >= 0)
                        //    pCompaniesStr = __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).FirstOrDefault().wCName;
                        pCompaniesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    } catch (Exception ex) {
                        // SysUtil.WriteEvtLog("error", "ActiveReport-rCardExpenseTranReport pCompaniesStr", ex);
                        AcsUtils.WriteEvtLog(ex.Message, ex);
                    }
                }

                string _currentAgent = "";
                string _templateSettlePath = __currDirectory + "ExcelTemplate\\RptCardExpenseTran.xlsx";// Server.MapPath("~/ExcelTemplate/RptCardExpenseTran.xlsx");
                __excel.LoadXlsx(_templateSettlePath, XlsxOptions.None);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                // 卡消費記錄報表
                _ws.Cells["A1"].Value = __compGroupName + Lang.txtRptCardExpenseTran;
                _ws.Cells["B2"].Value = pCompaniesStr;
                _ws.Cells["M2"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["M3"].Value = Lang.txtPrintLocation + ": " + __compMainName;
                _ws.Cells["J2"].Value = (pLineGrp != "") ? Lang.txtLineGrp + ": " + pLineGrp : "";
                _ws.Cells["B3"].Value = pYearMth;
                int _startRow = 5;

                if (_expList.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    decimal _agentExpTotal_Ext = 0;
                    decimal _agentExpTotal_Int = 0;
                    _currentAgent = _expList.FirstOrDefault().wAgentCodeIn;

                    int _i = 0;
                    foreach (var item in _expList) {
                        _i++;
                        if (_currentAgent == item.wAgentCodeIn) {
                            _agentExpTotal_Int = _agentExpTotal_Int + ((item.wExpType == "I") ? (item.wAmount ?? 0) : 0);
                            _agentExpTotal_Ext = _agentExpTotal_Ext + ((item.wExpType == "E") ? (item.wAmount ?? 0) : 0);
                        } else {
                            _ws.Cells["N" + (_rowNum - 1).ToString()].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                            _ws.Cells["N" + (_rowNum - 1).ToString()].Value = _agentExpTotal_Int;
                            _ws.Cells["O" + (_rowNum - 1).ToString()].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                            _ws.Cells["O" + (_rowNum - 1).ToString()].Value = _agentExpTotal_Ext;
                            _agentExpTotal_Int = ((item.wExpType == "I") ? (item.wAmount ?? 0) : 0);
                            _agentExpTotal_Ext = ((item.wExpType == "E") ? (item.wAmount ?? 0) : 0);
                            _currentAgent = item.wAgentCodeIn;
                        }
                        _ws.Cells["A" + _rowNumStr].Value = Convert.ToDateTime(item.wDate).ToString(ConstantString.STR_DATE);
                        _ws.Cells["B" + _rowNumStr].Value = Convert.ToDateTime(item.wCurDateTime).ToString("MM/dd HH:mm");
                        _ws.Cells["C" + _rowNumStr].Value = item.wCompCName;
                        _ws.Cells["D" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["E" + _rowNumStr].Value = item.wAgentCName;
                        _ws.Cells["F" + _rowNumStr].Value = item.wMemberCardNo;
                        _ws.Cells["G" + _rowNumStr].Value = item.wShopName;
                        _ws.Cells["H" + _rowNumStr].Value = item.wProductDetail;
                        _ws.Cells["I" + _rowNumStr].Value = item.wVoucherNo;
                        _ws.Cells["J" + _rowNumStr].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["J" + _rowNumStr].Value = ((item.wExpType == "I") ? (item.wAmount ?? 0) : 0);
                        _ws.Cells["K" + _rowNumStr].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["K" + _rowNumStr].Value = ((item.wExpType == "E") ? (item.wAmount ?? 0) : 0);
                        _ws.Cells["L" + _rowNumStr].Style.WrapText = true;
                        _ws.Cells["L" + _rowNumStr].Value = item.wRemark;
                        _ws.Cells["M" + _rowNumStr].Value = item.wUpdCName;
                        _ws.Cells["P" + _rowNumStr].Value = item.wProductCategory;
                        _ws.Cells["Q" + _rowNumStr].Value = ExpCategoryOptLst.Options.Where(e => e.Key == item.wExpCategory).Select(p => p.Title).FirstOrDefault();

                        char[] _ALChars = "ABCDEFGHIJKLMNOPQ".ToCharArray();
                        foreach (char _c in _ALChars) {
                            _ws.Cells[_c + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                    _ws.Cells["N" + (_rowNum - 1).ToString()].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                    _ws.Cells["N" + (_rowNum - 1).ToString()].Value = _agentExpTotal_Int;
                    _ws.Cells["O" + (_rowNum - 1).ToString()].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                    _ws.Cells["O" + (_rowNum - 1).ToString()].Value = _agentExpTotal_Ext;

                    int _endRow = _startRow + _expList.Count();
                    if (_endRow > 0) {
                        CellRange crr = _ws.Rows[_endRow - 1].Cells;
                        crr["I"].Value = Lang.txtSum + ":";
                        _ws.Cells["D2"].Formula = crr["J"].Formula = String.Format("=SUM(J{0}:J{1})", _startRow, _endRow - 1);
                        _ws.Cells["D2"].Style.NumberFormat = crr["J"].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["F2"].Formula = crr["K"].Formula = String.Format("=SUM(K{0}:K{1})", _startRow, _endRow - 1);
                        _ws.Cells["F2"].Style.NumberFormat = crr["K"].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
                //*  end wcf*/
            } catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}