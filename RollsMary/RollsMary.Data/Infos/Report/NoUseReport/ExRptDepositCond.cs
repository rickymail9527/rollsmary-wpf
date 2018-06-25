using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 68.查詢-->存碼狀況查詢-->tab存碼()小時內...-->列印
    ///   Export68AtRptDepositCond
    /// </summary>
    public class ExRptDepositCond : BaseExcelReport, IExcelReport {

        public ExRptDepositCond(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pFAgentCode"] is string) pFAgentCode = __valCollect["pFAgentCode"].ToString();
            if (__valCollect["pTAgentCode"] is string) pTAgentCode = __valCollect["pTAgentCode"].ToString();
            if (__valCollect["pHour"] is string) int.TryParse(__valCollect["pHour"].ToString(), out pHour);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCompanies"] is string) pCompaniesStr = __valCollect["pCompanies"].ToString();
            ReportInfo _info = new ReportInfo();
            try {
                List<GetHaveStoreChipNotRollingByHourResult> _DepositCondLst = _info.GetHaveStoreChipNotRollingByHour(pCompNo, bCageCodeIn, pFAgentCode, pTAgentCode, pHour, pLineGrp).OrderBy(c => c.rCurDateTime).ToList();

                string _Path = __currDirectory + "ExcelTemplate\\AtRptDepositCondTemp.xlsx"; // Server.MapPath("~/ExcelTemplate/AtRptDepositCondTemp.xlsx");
                __excel.LoadXlsx(_Path, XlsxOptions.None);
                ExcelWorksheet _sheet = __excel.Worksheets[0];
                //存碼狀態查詢
                _sheet.Cells["A1"].Value = __compGroupName + Lang.txtRptDepositCondTemp;
                _sheet.Cells["B2"].Value = pCompaniesStr;
                _sheet.Cells["B3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATE);
                _sheet.Cells["B4"].Value = pLineGrp;

                _sheet.Cells["H2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                int _startColumn = 0;
                int _startRow = 6;
                int _endRow = _startRow;
                DataTable dt = new DataTable();
                dt.Columns.Add(Lang.wDate, typeof(DateTime));
                dt.Columns.Add("代理", typeof(string));
                dt.Columns.Add("名稱", typeof(string));
                dt.Columns.Add("存款人", typeof(string));
                dt.Columns.Add(Lang.wTranType, typeof(string));
                dt.Columns.Add(DbLang.wRefNo, typeof(string));
                dt.Columns.Add("籌碼代碼", typeof(string));
                dt.Columns.Add("現碼", typeof(decimal));
                dt.Columns.Add("特碼", typeof(decimal));
                dt.Columns.Add(Lang.wAuOtherRemark, typeof(string));
                foreach (var item in _DepositCondLst.OrderBy(x => x.rCurDateTime)) {
                    dt.Rows.Add(item.rCurDateTime, item.rAgentCode_Display, item.rName, item.rDepositor, item.rTranType, item.rRefNo, item.rChipCode, item.rCashChip, item.rNNChip, item.rRemark);
                }
                _sheet.InsertDataTable(dt, _startRow, _startColumn, false);
                if (_DepositCondLst.Count == 0) {
                    _sheet.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
            }
            catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex); // Response.Write(ex.Message);
            }

            return __streamArr;
        }
    }
}