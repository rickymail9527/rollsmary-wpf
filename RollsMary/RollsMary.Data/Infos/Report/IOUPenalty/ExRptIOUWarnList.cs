using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 47. IOU提示表 (rpt link)
    /// Export47RptIOUWarnList
    /// </summary>
    public class ExRptIOUWarnList : BaseExcelReport, IExcelReport {

        public ExRptIOUWarnList(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            string pShowSubLevel = "";
            string pShowOverDueOnly = "";
            string pShowOverDue = "";
            DateTime? pCutOffDate = null;
            string pShowLevel = "";
            string pShowLineGrp = "";
            int? pOverDueDays = null;
            string pGenSMS = "N";
            string pType = "";

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pTranType"] is string) pTranType = __valCollect["pTranType"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pShowOverDue"] is string) pShowOverDue = __valCollect["pShowOverDue"].ToString();
            if (__valCollect["pCutOffDate"] is string) pCutOffDate = Utils.StringToDateTime(__valCollect["pCutOffDate"].ToString());
            if (__valCollect["pShowLevel"] is string) pShowLevel = __valCollect["pShowLevel"].ToString();
            if (__valCollect["pShowLineGrp"] is string) pShowLineGrp = __valCollect["pShowLineGrp"].ToString();
            if (__valCollect["pOverDueDays"] is string && __valCollect["pOverDueDays"].ToString() != "") pOverDueDays = Convert.ToInt16(__valCollect["pOverDueDays"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pGenSMS"] is string) pGenSMS = __valCollect["pGenSMS"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            Int64 _pUpdBy = 0;
            Int64.TryParse(pUpdBy, out _pUpdBy);

            string _templatePath = __currDirectory + "ExcelTemplate\\RptIOUWarning.xlsx"; // Server.MapPath("~/ExcelTemplate/RptIOUWarning.xlsx");

            try {
                //*wcf start
                ReportInfo _info = new ReportInfo();
                List<GetIOUWarnListResult> _lst = new List<GetIOUWarnListResult>();
                _lst = _info.GetIOUWarnList(pAgentCodeIn, pTranType, pShowSubLevel, pShowOverDue, pCutOffDate, pShowLevel, pShowLineGrp, pOverDueDays, pLineGrp, pGenSMS, _pUpdBy, pType);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //"IOU 提示報表 "
                _ws.Cells["A1"].Value = __compGroupName;
                _ws.Cells["A1"].Value += Lang.txtRptIOUWarningList + "(" + (pType == "IOU" ? Lang.global_txtSpecialIOULoan : (pType == "CH" ? Lang.txtCashLoan : (pType == "Y" ? Lang.txtOperating : Lang.global_txtForeign))) + ")";
                //_ws.Cells["C2"].Value = (pAgentCode != "") ? (pAgentName + "(" + pAgentCode + ")") : Lang.global_txtAll;
                _ws.Cells["H2"].Value = pCutOffDate.Value.ToString(ConstantString.STR_DATE);
                _ws.Cells["V2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["U3"].Value = __compMainName;
                _ws.Cells["D5"].Value = (pShowOverDue == "Y") ? Lang.txtCutOffDate : Lang.txtIOUDate2;

                int _startRowNum = 6;
                string _reportKey = null;   // report Type + wAgentCodeIn
                if (_lst.Count > 0) {
                    int _rowNum = _startRowNum;
                    string _rowNumStr = _rowNum.ToString();

                    List<int> _subSumRowList = new List<int>();
                    char[] _ALChars_F = "JKLRWHI".ToCharArray();
                    char[] _ALChars_I = "FOPU".ToCharArray();
                    char[] _ALCharsSum = "".ToCharArray();

                    foreach (var item in _lst) {
                        // Share Info
                        if (_reportKey != item.wReportType + item.wAgentCodeIn) {
                            _ws.Cells["A" + _rowNumStr].Value = item.wAgentCode;
                            _ws.Cells["B" + _rowNumStr].Value = item.wAgentName;
                            _ws.Cells["C" + _rowNumStr].Value = item.wAgentTelSMS;
                            _ws.Cells["D" + _rowNumStr].Value = (item.wCutOffDate == null) ? "" : ((DateTime)item.wCutOffDate).ToString(ConstantString.STR_DATE);
                            _ws.Cells["E" + _rowNumStr].Value = (item.wDueDate == null) ? "" : ((DateTime)item.wDueDate).ToString(ConstantString.STR_DATE);
                            _ws.Cells["F" + _rowNumStr].Value = (@pShowOverDue == "Y") ? item.wTotOverDueAmt : item.wTotOutstandAmt;
                            _ws.Cells["G" + _rowNumStr].Value = item.wMaxOverdueDay;
                            _ws.Cells["H" + _rowNumStr].Value = item.wMasterCasinoCreditAmt;
                            _ws.Cells["I" + _rowNumStr].Value = item.wMthInterestAmt;
                            _ws.Cells["J" + _rowNumStr].Value = item.wCurDatePenalty;
                            _ws.Cells["K" + _rowNumStr].Value = item.wCurMthPenalty;
                            _ws.Cells["L" + _rowNumStr].Value = item.wTotPenalty;
                            _reportKey = item.wReportType + item.wAgentCodeIn;
                        }
                        // DownLine Info
                        _ws.Cells["M" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells["R" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["M" + _rowNumStr].Value = item.wDnAgentCode;
                        _ws.Cells["N" + _rowNumStr].Value = item.wDnAgentName;
                        _ws.Cells["O" + _rowNumStr].Value = item.wDnOutstandAmt;
                        _ws.Cells["P" + _rowNumStr].Value = item.wDnOverDueAmt;
                        _ws.Cells["Q" + _rowNumStr].Value = item.wDnMaxOverdueDay;
                        _ws.Cells["R" + _rowNumStr].Value = item.wDnPenalty;
                        // IOU Info
                        _ws.Cells["S" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        _ws.Cells["W" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        _ws.Cells["S" + _rowNumStr].Value = item.wCompName;
                        _ws.Cells["T" + _rowNumStr].Value = item.wRefNo;
                        _ws.Cells["U" + _rowNumStr].Value = item.wOutstandAmt;
                        _ws.Cells["V" + _rowNumStr].Value = item.wOverdueDay;
                        _ws.Cells["W" + _rowNumStr].Value = item.wPenalty;

                        foreach (char _c in _ALChars_I) {
                            _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                        }

                        foreach (char _c in _ALChars_F) {
                            _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        }

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    /*
                    CellRange crr = _ws.Rows[_rowNum - 1].Cells;
                    crr["A"].Value = Lang.txtSum+":";
                    foreach (char _c in _ALChars)
                    {
                        crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRowNum, _rowNum - 1);
                        crr[_c.ToString()].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    }

                    foreach (char _c in _ALCharsSum)
                    {
                        crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRowNum, _rowNum - 1);
                        crr[_c.ToString()].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    }
                    */
                }
                else {
                    _ws.Cells["A" + _startRowNum.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                //      Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}