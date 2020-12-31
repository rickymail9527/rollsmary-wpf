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
    ///92. 業務進步約見名單
    /// Export92RptAgentBookingProgressive
    /// </summary>
    public class ExRptAgentBookingProgressive : BaseExcelReport, IExcelReport {

        public ExRptAgentBookingProgressive(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pYear"] is string) pYear = __valCollect["pYear"].ToString();
            if (__valCollect["pSeason"] is string) pSeason = __valCollect["pSeason"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentBookingProgressive.xlsx";// Server.MapPath("~/ExcelTemplate/RptAgentBookingProgressive.xlsx");
            DateTime startTime = __localDateTimeNow;
            //*wcf start
            ReportInfo _info = new ReportInfo();
            List<GetRptCRM30Result> _lst = new List<GetRptCRM30Result>();
            _lst = _info.GetCRM30Report("GetAgentBookingProgressive", pCompNo, pCageCodeIn, null, null, null, "", pYear, pSeason, 0, 0, pLineGrp);

            try {
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                // 業務進步約見名單
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRAGBOOKINGPRORPT_Report;
                _ws.Cells["T2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                int startRow = 4;
                if (_lst.Count() > 0) {
                    string _rowId = startRow.ToString();
                    foreach (var item in _lst) {
                        _rowId = startRow.ToString();
                        _ws.Cells["A" + _rowId].Value = item.wAgentCode;
                        _ws.Cells["B" + _rowId].Value = item.wAgentCName;
                        _ws.Cells["C" + _rowId].Value = item.wTel;
                        _ws.Cells["D" + _rowId].Value = item.wLevelType;
                        _ws.Cells["E" + _rowId].Value = item.wAccountType;
                        _ws.Cells["F" + _rowId].Value = item.wAgentType;
                        _ws.Cells["G" + _rowId].Value = ((item.wCapitalAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["H" + _rowId].Value = ((item.wMthInterestAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["I" + _rowId].Value = ((item.wMasterCasinoCreditAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["J" + _rowId].Value = ((item.wCreditAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["K" + _rowId].Value = ((item.wCreditCapitalAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["L" + _rowId].Value = ((item.wCashLoanAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["M" + _rowId].Value = ((item.wFreezeAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["O" + _rowId].Value = ((item.wWinLoss ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["N" + _rowId].Value = item.wCompWinLossRatio;
                        _ws.Cells["P" + _rowId].Value = ((item.wCashIOUOutAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["Q" + _rowId].Value = ((item.wRolling ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["R" + _rowId].Value = ((item.wRollingDnLvl ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["S" + _rowId].Value = ((item.wRollingTotal ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["T" + _rowId].Value = item.wFollowBusAssistant;
                        _ws.Cells["U" + _rowId].Value = item.wFollowMktAssistant;

                        startRow++;
                    }
                } else {
                    _ws.Cells["A" + startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            //end wcf*/
            return __streamArr;
        }
    }
}