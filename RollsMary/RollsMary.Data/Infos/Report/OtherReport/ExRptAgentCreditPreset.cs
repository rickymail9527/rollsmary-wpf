using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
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
    public class ExRptAgentCreditPreset : BaseExcelReport, IExcelReport {
        public ExRptAgentCreditPreset(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pIncludeDownLine = String.Empty;
            string pLocation = string.Empty;
            string pAgentID = "";
            char? _status = ' ';
            DateTime? pEndDateFm = null;
            DateTime? pEndDateTo = null;
            bool pShowUsrId = true;

            try {
                if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
                if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
                if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
                if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
                if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
                if (__valCollect["pEndFDate"] is string) pEndDateFm = Utils.StringToDateTime(__valCollect["pEndFDate"].ToString());
                if (__valCollect["pEndTDate"] is string) pEndDateTo = Utils.StringToDateTime(__valCollect["pEndTDate"].ToString());
                if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
                if (__valCollect["pStatus"] is string) pStatus = __valCollect["pStatus"].ToString();
                if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
                if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
                if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
                _status = string.IsNullOrEmpty(pStatus) ? ' ' : Convert.ToChar(pStatus);

                var _info = new ReportInfo();
                List<GetRptAgentCreditPresetResult> _agentSummaryCreditReportLst = _info.GetRptAgentCreditPreset(pAgentCodeIn, pCurrCode, _status, pFDate, pTDate, pEndDateFm, pEndDateTo, pLineGrp, pIncludeInactiveAccount);
                string _templatePath = __currDirectory + "ExcelTemplate\\ExRptAgentCreditPreset.xlsx"; //Server.MapPath("~/ExcelTemplate/RptAgentSummary_Credit.xlsx");
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                _tempWS.Cells["B2"].Value = (pAgentID == "") ? Lang.txtAll : (pAgentID + "(" + pAgentCName + ")");
                _tempWS.Cells["B3"].Value = pCurrCode;
                _tempWS.Cells["B4"].Value = returnStatusText(pStatus);

                _tempWS.Cells["I2"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : ((DateTime)pFDate).ToString(ConstantString.STR_DATE)) + " " + Lang.txtTo + " " + ((pTDate == null) ? Lang.txtLatest : ((DateTime)pTDate).ToString(ConstantString.STR_DATE));
                _tempWS.Cells["I3"].Value = Lang.txtFr + " " + ((pEndDateFm == null) ? Lang.txtPreliminary : ((DateTime)pEndDateFm).ToString(ConstantString.STR_DATE)) + " " + Lang.txtTo + " " + ((pEndDateTo == null) ? Lang.txtLatest : ((DateTime)pEndDateTo).ToString(ConstantString.STR_DATE));
                _tempWS.Cells["I4"].Value = __compMainName;
                _tempWS.Cells["I5"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);


                int _startRow = 9;
                if (_agentSummaryCreditReportLst.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (GetRptAgentCreditPresetResult item in _agentSummaryCreditReportLst) {
                        _tempWS.Cells["A" + _rowNumStr].Value = item.wAgentName;
                        _tempWS.Cells["B" + _rowNumStr].Value = item.wCapitalCurrCName;
                        _tempWS.Cells["C" + _rowNumStr].Value = item.wCompName;
                        _tempWS.Cells["D" + _rowNumStr].Value = (item.wCreditStartDate == null) ? "" : ((DateTime)item.wCreditStartDate).ToString(ConstantString.STR_DATE); ;
                        _tempWS.Cells["E" + _rowNumStr].Value = (item.wCreditEndDate == null) ? "" : ((DateTime)item.wCreditEndDate).ToString(ConstantString.STR_DATE);
                        _tempWS.Cells["F" + _rowNumStr].Value = returnStatusText(item.wStatus.ToString());
                        _tempWS.Cells["G" + _rowNumStr].Value = (item.wCreditCapitalAmt > 0) ? item.wCreditCapitalAmt / 10000 : 0;
                        _tempWS.Cells["G" + _rowNumStr].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _tempWS.Cells["H" + _rowNumStr].Value = item.wURemark;
                        _tempWS.Cells["I" + _rowNumStr].Value = pShowUsrId ? item.wUsrId : item.wUpdByName;
                        _tempWS.Cells["J" + _rowNumStr].Value = item.wRemark;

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

        private string returnStatusText(string wStatus) {
            string _statusText = string.Empty;
            switch (wStatus) {
                case "P":
                    _statusText = Lang.txtPending;
                    break;
                case "A":
                    _statusText = Lang.statusActive;
                    break;
                case "C":
                    _statusText = Lang.txtCancel;
                    break;
                case "D":
                    _statusText = Lang.txtFinished;
                    break;
            }
            return _statusText;

        }

    }
}
