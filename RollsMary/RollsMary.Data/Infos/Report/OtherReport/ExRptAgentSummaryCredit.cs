using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 64. 借貸批額報表
    /// Export64RptCreditTran
    /// </summary>
    public class ExRptAgentSummaryCredit : BaseExcelReport, IExcelReport {
        public ExRptAgentSummaryCredit(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pIncludeDownLine = String.Empty;
            string pLocation = string.Empty;
            string pAgentID = "";
            try {
                if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
                if (__valCollect["pIncludeDownLine"] is string) pIncludeDownLine = __valCollect["pIncludeDownLine"].ToString();
                if (__valCollect["pLoginLocation"] is string) pLocation = __valCollect["pLoginLocation"].ToString();
                if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
                if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
                if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
                if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

                var _info = new ReportInfo();
                List<GetRptAgentSummaryCreditResult> _agentSummaryCreditReportLst = _info.GetRptAgentSummaryCredit(pAgentCodeIn, pLocation, pIncludeDownLine, pLineGrp, pIncludeInactiveAccount);
                string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentSummary_Credit.xlsx"; //Server.MapPath("~/ExcelTemplate/RptAgentSummary_Credit.xlsx");
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                _tempWS.Cells["L2"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["L3"].Value = __compMainName;
                _tempWS.Cells["B2"].Value = (pAgentID == "") ? Lang.txtAll : (pAgentID + "(" + pAgentCName + ")");
                _tempWS.Cells["B3"].Value = (pIncludeDownLine == "Y") ? Lang.txtUnderAgent : Lang.txtOwn;

                int _startRow = 5;
                if (_agentSummaryCreditReportLst.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (GetRptAgentSummaryCreditResult item in _agentSummaryCreditReportLst) {
                        _tempWS.Cells["A" + _rowNumStr].Value = item.wAgentCode;
                        _tempWS.Cells["B" + _rowNumStr].Value = item.wAgentCName;
                        _tempWS.Cells["C" + _rowNumStr].Value = (item.wStoreCashChip / 10000 ?? 0).ToString("0.0");
                        _tempWS.Cells["D" + _rowNumStr].Value = (item.wHoldChipAmt / 10000 ?? 0).ToString("0.0");
                        _tempWS.Cells["E" + _rowNumStr].Value = (item.wCapitalAmt / 10000 ?? 0).ToString("0.0"); ;
                        _tempWS.Cells["F" + _rowNumStr].Value = (item.wMthInterestAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["G" + _rowNumStr].Value = (item.wMasterCasinoCreditAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["H" + _rowNumStr].Value = (item.wNonGroupCreditAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["I" + _rowNumStr].Value = (item.wIOUTotalAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["J" + _rowNumStr].Value = (item.wIOUTotalLineAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["K" + _rowNumStr].Value = (item.wIOUExpiredAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["L" + _rowNumStr].Value = (item.wIOUExpiredLineAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["M" + _rowNumStr].Value = item.wIOUDayPass;
                        _tempWS.Cells["N" + _rowNumStr].Value = (item.wCreditCapitalAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["O" + _rowNumStr].Value = (item.wIOUUTotalAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["P" + _rowNumStr].Value = (item.wIOUUTotalLineAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["Q" + _rowNumStr].Value = (item.wIOUUExpiredAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["R" + _rowNumStr].Value = (item.wIOUUExpiredLineAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["S" + _rowNumStr].Value = item.wIOUUDayPass;
                        _tempWS.Cells["U" + _rowNumStr].Value = (item.wIOUCashTotalLineAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["V" + _rowNumStr].Value = item.wIOUCashDayPass;
                        _tempWS.Cells["W" + _rowNumStr].Value = (item.wFreezeAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["X" + _rowNumStr].Value = (item.wFreezeLineAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["Y" + _rowNumStr].Value = (item.wExpCreditAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["AA" + _rowNumStr].Value = (item.wIOUForeignTotalAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["AB" + _rowNumStr].Value = (item.wIOUForeignTotalLineAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["AC" + _rowNumStr].Value = (item.wIOUForeignExpiredAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["AD" + _rowNumStr].Value = (item.wIOUForeignExpiredLineAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["AE" + _rowNumStr].Value = item.wForeignIOUDayPass;
                        _tempWS.Cells["AG" + _rowNumStr].Value = (item.wIOUYellowTotalAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["AH" + _rowNumStr].Value = (item.wIOUYellowTotalLineAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["AI" + _rowNumStr].Value = (item.wIOUYellowExpiredAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["AJ" + _rowNumStr].Value = (item.wIOUYellowExpiredLineAmt / 10000 ?? 0).ToString("#,##0.0");
                        _tempWS.Cells["AK" + _rowNumStr].Value = item.wIOUYellowDayPass;
                        _tempWS.Cells["AM" + _rowNumStr].Value = (item.wIOUPenalty / 10000 ?? 0).ToString("#,##0.####");
                        _tempWS.Cells["AN" + _rowNumStr].Value = (item.wIOUYPenalty / 10000 ?? 0).ToString("#,##0.####");
                        _tempWS.Cells["AO" + _rowNumStr].Value = (item.wIOUFPenalty / 10000 ?? 0).ToString("#,##0.####");
                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _tempWS.Cells["A" + _startRow.ToString()].Value = Lang.global_msgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}
