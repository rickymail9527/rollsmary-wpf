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
    public class ExRptExpTranDtl : BaseExcelReport, IExcelReport {
        public ExRptExpTranDtl(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pAgentCodeIns"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            string _Path = __currDirectory + "ExcelTemplate\\RptExpTranDtl.xlsx";
            string _locationGrp = pLocationGrp;
            try {
                ReportInfo _info = new ReportInfo();
                List<GetRptExpTranDtlResult> _expList = _info.GetRptExpTranDtl(pFDate, pTDate, pAgentCodeIn, pLineGrp);

                __excel.LoadXlsx(_Path, XlsxOptions.None);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //loop for add sheets
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeREXPTRANDTLRPT_Report;
                _ws.Cells["B2"].Value = pAgentCodeIns + " " + pAgentCName;
                _ws.Cells["B3"].Value = Lang.txtFr + " " + pFDate + " " + Lang.txtTo + " " + pTDate;

                _ws.Cells["K3"].Value = __compMainName;
                _ws.Cells["K4"].Value = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);

                int _startRow = 6;
                if (_expList != null && _expList.Count() > 0) {
                    int _rowNum = _startRow;
                    string _currRow = _rowNum.ToString();
                    foreach (GetRptExpTranDtlResult item in _expList) {

                        _ws.Cells["A" + _currRow].Value = Convert.ToDateTime(item.wInvoiceDateTime_CRM).ToString(ConstantString.STR_DATE);
                        _ws.Cells["B" + _currRow].Value = Convert.ToDateTime(item.wVoucherDt).ToString("MM/dd HH:mm");
                        //_ws.Cells["C" + _currRow].Value = item.wCompCName;
                        _ws.Cells["C" + _currRow].Value = item.wCageCName;
                        _ws.Cells["D" + _currRow].Value = item.wAgentCode_Display;
                        _ws.Cells["E" + _currRow].Value = item.wAgentCName;
                        _ws.Cells["F" + _currRow].Value = item.wExpSubCName;
                        _ws.Cells["G" + _currRow].Value = item.wRemark;
                        _ws.Cells["H" + _currRow].Value = item.wExpDesc;

                        _ws.Cells["I" + _currRow].Value = item.wAmount;
                        _ws.Cells["I" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["I" + _currRow].Style.NumberFormat = "#,###.0;-#,###.0";

                        _ws.Cells["J" + _currRow].Value = item.wAmountActual_CRM;
                        _ws.Cells["J" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["J" + _currRow].Style.NumberFormat = "#,###.0;-#,###.0";

                        _ws.Cells["K" + _currRow].Value = item.wExpGroup;

                        _rowNum++;
                        _currRow = _rowNum.ToString();
                    }

                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return ExportExcelStream(__excel);
        }
    }
}
