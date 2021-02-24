using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptTelbetConfirm : BaseExcelReport, IExcelReport {

        public ExRptTelbetConfirm(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pLocation = "";
            string pLocationName = "";
            char pRequestStatus = ' ';



            //if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            //if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            //if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            //if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            //if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            //if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            //if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            //if (__valCollect["pRequestStatus"] is string) pRequestStatus = Convert.ToChar(__valCollect["pRequestStatus"].ToString());

            //string _templatePath = __currDirectory + "ExcelTemplate\\AtRptTelebetConfirmTemp.xlsx";


            //try {
            //    ReportInfo _info = new ReportInfo();
            //    List<GetRptCustomerConfirmedTelebetResult> _Lst = _info.GetRptCustomerConfirmedTelebet(pLocationGrp, pCompNo, pAgentCodeIn, pFDate, pTDate, pRequestStatus).ToList();

            //    if (pCompNo == 0)
            //        pCompaniesStr = Lang.typeCompAll;

            //    else {
            //        pCompaniesStr = _info.GetRptFnCompaniesStr(pLocation, String.Empty, pCompNo);
            //    }

            //    __excel = ExcelFile.Load(_templatePath);
            //    ExcelWorksheet _ws = __excel.Worksheets[0];
            //    _ws.Cells["B2"].Value = pLocationName;
            //    _ws.Cells["B3"].Value = pCompaniesStr;
            //    _ws.Cells["H2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
            //    _ws.Cells["H3"].Value = __compMainName;

            //    int curRow = 6;

            //    foreach (var item in _Lst) {
            //        _ws.Cells["A" + curRow].Value = item.wAgentCode_Display;
            //        _ws.Cells["B" + curRow].Value = item.wType;
            //        _ws.Cells["C" + curRow].Value = (item.wCurDateTime == null) ? "" : (((DateTime)item.wCurDateTime).ToString(ConstantString.STR_DATEMINUTE));
            //        _ws.Cells["D" + curRow].Value = item.wCustomerID;
            //        _ws.Cells["E" + curRow].Value = item.wRemark;
            //        _ws.Cells["F" + curRow].Value = item.wCustCName;
            //        _ws.Cells["G" + curRow].Value = item.wCurrCode;
            //        _ws.Cells["H" + curRow].Value = item.wRolling;
            //        _ws.Cells["I" + curRow].Value = item.wTelbCreditAvaliable;
            //        _ws.Cells["J" + curRow].Value = item.wTelbCashType;
            //        _ws.Cells["K" + curRow].Value = item.wTelbNotifyAgent;
            //        _ws.Cells["L" + curRow].Value = item.wTelbBPlayRatio;
            //        _ws.Cells["M" + curRow].Value = item.wConfirmedContent;
            //        _ws.Cells["N" + curRow].Value = item.wRequestStatus;
            //        _ws.Cells["O" + curRow].Value = item.wUpdByCName;

            //        FormatCellBorder(_ws, curRow);
            //        curRow++;
            //    }

            //    //for (int i = 0; i < 14; i++) {
            //    //    _ws.Columns[i].AutoFit(1, _ws.Rows[6], _ws.Rows[_ws.Rows.Count - 1]);
            //    //}

            //    return ExportExcelStream(__excel);
            //} catch (Exception ex) {
            //    AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            //}
            return __streamArr;
        }

        //private void FormatCellBorder(ExcelWorksheet pWs, int pRow) {
        //    CellStyle _style = new CellStyle {
        //        HorizontalAlignment = HorizontalAlignmentStyle.Center
        //    };

        //    _style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

        //    pWs.Cells["H" + pRow].Value = (Convert.ToDecimal(pWs.Cells["H" + pRow].Value) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
        //    pWs.Cells["I" + pRow].Value = (Convert.ToDecimal(pWs.Cells["I" + pRow].Value) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
        //    pWs.Cells.GetSubrangeAbsolute(pRow - 1, 0, pRow - 1, 14).Style = _style;

        //}

    }
}
