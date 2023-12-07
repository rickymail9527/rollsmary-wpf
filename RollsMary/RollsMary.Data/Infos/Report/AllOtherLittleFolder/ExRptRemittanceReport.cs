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
    /// 103.匯款報表
    /// Export103RptRemittance
    /// </summary>
    public class ExRptRemittanceReport : BaseExcelReport, IExcelReport {

        public ExRptRemittanceReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptRemittance.xlsx";// Server.MapPath("~/ExcelTemplate/RptRemittance.xlsx");

            try {
                //*wcf start
                var rpt = new ReportInfo();
                List<GetRptRemittanceTranResult> _lst = new List<GetRptRemittanceTranResult>();

                _lst = rpt.GetRptRemittanceTranList(pCompNo, pAgentCodeIn, pFDate, pTDate, pType, pLineGrp, pIncludeInactiveAccount);
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (var _rec in _lst) {
                        if (_rec.wCurDateTime != null) {
                            _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        }
                    }
                }
                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                //else if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Select(q => q.wCName).ToArray<string>());
                else {
                    string _pCompaniesStr = rpt.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_pCompaniesStr != null) {
                        pCompaniesStr = _pCompaniesStr;
                    }
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //匯款報表
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRREMITTANCERPT_Report;
                _ws.Cells["B3"].Value = pCompaniesStr;
                _ws.Cells["B2"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["L3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["L2"].Value = Lang.txtPrintLocation + ": " + __compMainName;
                int _startRow = 5;

                if (_lst.Count() > 0) {
                    int _sBase = 10000;
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (var item in _lst) {
                        _ws.Cells["A" + _rowNumStr].Value = item.wTranType == "CS" ? DbLang.wRemittanceDeposit : DbLang.wRemittanceWithdraw;
                        _ws.Cells["A" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        //_ws.Cells["B" + _rowNumStr].Value = item.wCurDateTime.ToString("yyyy-MM-dd HH:mm ");
                        _ws.Cells["B" + _rowNumStr].Value = item.wInputDate.ToString(ConstantString.STR_DATE);
                        _ws.Cells["B" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["C" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        _ws.Cells["D" + _rowNumStr].Value = item.wAgentCName;
                        _ws.Cells["D" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;

                        _ws.Cells["E" + _rowNumStr].Value = item.wStore;
                        _ws.Cells["E" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;

                        //OP#26121 匯款諮詢部報表上新增MC代號
                        _ws.Cells["F" + _rowNumStr].Value = item.wMoneyChanger;
                        _ws.Cells["F" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;

                        _ws.Cells["G" + _rowNumStr].Value = item.wLocation;
                        _ws.Cells["G" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;

                        _ws.Cells["H" + _rowNumStr].Value = item.wFromCurrCName;
                        _ws.Cells["H" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        _ws.Cells["I" + _rowNumStr].Value = (item.wAmount == 0) ? 0 : item.wAmount / _sBase * (item.wTranType == "CS" ? 1 : -1);
                        _ws.Cells["I" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        //_ws.Cells["F" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                        //if  (item.wTranType == "CS") _ws.Cells["F" + _rowNumStr].Style.Font.Color = Color.Red;
                        _ws.Cells["J" + _rowNumStr].Value = (item.wFromFxRate == 0) ? 0 : item.wFromFxRate;
                        _ws.Cells["J" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        //_ws.Cells["G" + _rowNumStr].Style.NumberFormat = "#,##0.####";
                        _ws.Cells["K" + _rowNumStr].Value = (item.wFromFxRateDiv == 0) ? 0 : item.wFromFxRateDiv;
                        _ws.Cells["K" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        //_ws.Cells["H" + _rowNumStr].Style.NumberFormat = "#,##0.####";
                        _ws.Cells["L" + _rowNumStr].Value = item.wToCurrCName;
                        _ws.Cells["L" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        _ws.Cells["M" + _rowNumStr].Value = (item.wHandlingAmt == 0) ? 0 : item.wHandlingAmt / _sBase;
                        _ws.Cells["M" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        // _ws.Cells["J" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["N" + _rowNumStr].Value = (item.wTrasferredAmt == 0) ? 0 : item.wTrasferredAmt / _sBase * (item.wTranType == "CS" ? 1 : -1);
                        _ws.Cells["N" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        // _ws.Cells["K" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                        //if (item.wTranType == "CS") _ws.Cells["K" + _rowNumStr].Style.Font.Color = Color.Red;
                        _ws.Cells["O" + _rowNumStr].Value = item.wRemark;
                        _ws.Cells["O" + _rowNumStr].Style.WrapText = true;
                        _ws.Cells["O" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                    _ws.Columns[11].AutoFit(1, _ws.Rows[1], _ws.Rows[_ws.Rows.Count - 1]);
                    _ws.Columns[12].AutoFit(1, _ws.Rows[1], _ws.Rows[_ws.Rows.Count - 1]);
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
                //end wcf*/
            } catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
