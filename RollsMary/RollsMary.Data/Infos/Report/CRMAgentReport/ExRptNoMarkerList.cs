using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///93.停M名單
    /// Export93RptNoMarkerList
    /// </summary>
    public class ExRptNoMarkerList : BaseExcelReport, IExcelReport {

        public ExRptNoMarkerList(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            string _templatePath = __currDirectory + "ExcelTemplate\\RptNoMarkerList.xlsx"; //Server.MapPath("~/ExcelTemplate/RptNoMarkerList.xlsx");
            DateTime startTime = __localDateTimeNow;
            //*wcf start
            ReportInfo _info = new ReportInfo();
            List<GetRptCRM30Result> _lst = new List<GetRptCRM30Result>();
            _lst = _info.GetCRM30Report("GetNoMarkerList", pCompNo, pCageCodeIn, null, pFDate, pTDate, "", "", "", 0, 0, pLineGrp);

            try {
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                // 停M名單
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRNOMARKERLSTRPT_Report;
                _ws.Cells["N2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                int startRow = 4;
                if (_lst.Count() > 0) {
                    string _rowId = startRow.ToString();
                    foreach (var item in _lst) {
                        _rowId = startRow.ToString();
                        _ws.Cells["A" + _rowId].Value = item.wAgentCode;
                        _ws.Cells["B" + _rowId].Value = item.wAgentCName;
                        _ws.Cells["C" + _rowId].Value = item.wTel;
                        _ws.Cells["D" + _rowId].Value = item.wLineGrp;
                        _ws.Cells["E" + _rowId].Value = ((item.wCapitalAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["F" + _rowId].Value = ((item.wMthInterestAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["G" + _rowId].Value = ((item.wMasterCasinoCreditAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["H" + _rowId].Value = ((item.wCreditAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["I" + _rowId].Value = ((item.wCreditCapitalAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["J" + _rowId].Value = ((item.wCashLoanAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["K" + _rowId].Value = ((item.wFreezeAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["L" + _rowId].Value = ((item.wRollingPast3Month ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["M" + _rowId].Value = item.wUpLvlAgentCName;
                        _ws.Cells["N" + _rowId].Value = ((item.wTotOverdueAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + Lang.global_txtTenk;
                        _ws.Cells["O" + _rowId].Value = item.wMaxOverdueDay;

                        startRow++;
                    }
                } else {
                    _ws.Cells["A" + startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                //if (pIsReturnStream)
                return ExportExcelStream(__excel);
                // else
                //  ExportExcel(__excel);
            } catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            // end wcf*/
            return __streamArr;
        }
    }
}