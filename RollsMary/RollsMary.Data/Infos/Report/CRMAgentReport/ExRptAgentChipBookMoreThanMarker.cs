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
    /// 99.每月存款大於過期Marker
    /// Export99RptAgentChipBookMoreThanMarker
    /// </summary>

    public class ExRptAgentChipBookMoreThanMarker : BaseExcelReport, IExcelReport {

        public ExRptAgentChipBookMoreThanMarker(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);

            string _wAgentCodeIn = "";
            string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentChipBookMoreThanMarker.xlsx"; //Server.MapPath("~/ExcelTemplate/RptAgentChipBookMoreThanMarker.xlsx");
            DateTime startTime = __localDateTimeNow;
            //*wcf start
            ReportInfo _info = new ReportInfo();
            List<GetRptCRM30Result> _lst = new List<GetRptCRM30Result>();
            _lst = _info.GetCRM30Report("GetAgentChipBookMoreThanMarker", pCompNo, pCageCodeIn, null, null, null, pYearMth, "", "", 0, 0, pLineGrp);

            try {
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                // 每月存款大於過期Marker
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRAGECHIBOMTHMARRPT_Report;
                _ws.Cells["J2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                int startRow = 4;
                if (_lst.Count() > 0) {
                    string _rowId = startRow.ToString();
                    foreach (var item in _lst) {
                        _rowId = startRow.ToString();

                        if (_wAgentCodeIn == "" || item.wAgentCodeIn != _wAgentCodeIn) {
                            _ws.Cells["A" + _rowId].Value = item.wAgentCode;
                            _ws.Cells["B" + _rowId].Value = item.wAgentCName;
                            _ws.Cells["C" + _rowId].Value = item.wTel;
                            _ws.Cells["D" + _rowId].Value = item.wLineGrp;
                            _ws.Cells["E" + _rowId].Value = ((item.wCreditAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                            _ws.Cells["F" + _rowId].Value = item.wRefNo;
                            _ws.Cells["G" + _rowId].Value = ((item.wIOUOverDueAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                            _ws.Cells["H" + _rowId].Value = item.wMaxOverdueDay;
                            _ws.Cells["I" + _rowId].Value = ((item.wTotOverdueAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                            _ws.Cells["J" + _rowId].Value = ((item.wMthInterestDespoit ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                            _ws.Cells["K" + _rowId].Value = ((item.wTotCashChip ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        } else {
                            _ws.Cells["A" + _rowId].Value = "";
                            _ws.Cells["B" + _rowId].Value = "";
                            _ws.Cells["C" + _rowId].Value = "";
                            _ws.Cells["D" + _rowId].Value = "";
                            _ws.Cells["E" + _rowId].Value = "";
                            _ws.Cells["F" + _rowId].Value = item.wRefNo;
                            _ws.Cells["G" + _rowId].Value = ((item.wIOUOverDueAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                            _ws.Cells["H" + _rowId].Value = item.wMaxOverdueDay;
                            _ws.Cells["I" + _rowId].Value = "";
                            _ws.Cells["J" + _rowId].Value = "";
                            _ws.Cells["K" + _rowId].Value = "";
                        }

                        _wAgentCodeIn = item.wAgentCodeIn;
                        startRow++;
                    }
                } else {
                    _ws.Cells["A" + startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            // end wcf*/
            return __streamArr;
        }
    }
}