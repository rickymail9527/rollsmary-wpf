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
    ///71.HotelRoomReserved
    ///Export71AtRptHotelRoomReserved
    /// </summary>
    public class ExRptRptHotelRoomReserved : BaseExcelReport, IExcelReport {

        public ExRptRptHotelRoomReserved(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            ReportInfo _info = new ReportInfo();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pDate"] is string) DateTime.TryParse(__valCollect["pDate"].ToString(), out pDate);
            List<GetRptHotelRoomReservedResult> _HotelRoomLst = _info.GetRptHotelRoomReserved(pCompNo, pDate).ToList();

            try {
                string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo);
                if (_companiesStr != null) {
                    pCompaniesStr = _companiesStr;
                    //if (_info.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Any())
                    //{
                    //    pCompaniesStr = string.Join(",", _info.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Select(q => q.wCName).ToArray<string>());
                    //}
                }
            }
            catch (Exception) {
                //{"Invalid column name 'wSmsStaff'.\r\nInvalid column name 'wRoomId'.\r\nInvalid column name 'wTel'."}
            }

            string _Path = __currDirectory + "ExcelTemplate\\AtRptHotelRoomReservedTemp.xlsx"; // Server.MapPath("~/ExcelTemplate/AtRptHotelRoomReservedTemp.xlsx");
            __excel.LoadXlsx(_Path, XlsxOptions.None);
            ExcelWorksheet _sheet = __excel.Worksheets[0];
            //存碼細數表
            _sheet.Cells["A1"].Value = __compGroupName + Lang.typeCHIPSTORE1RPT_Report;
            _sheet.Cells["A1"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATE);
            _sheet.Cells["C1"].Value = String.Format("{0} -- " + Lang.txtAgentGetReg, pCompaniesStr);

            int _startColumn = 0;
            int _startRow = 3;
            int _endRow = _startRow;
            DataTable dt = new DataTable();
            dt.Columns.Add("rowid", typeof(int));
            dt.Columns.Add(Lang.wAmount, typeof(decimal));
            dt.Columns.Add(DbLang.wAgentCode, typeof(string));
            dt.Columns.Add(Lang.txtAccName, typeof(string));
            dt.Columns.Add(Lang.txtRmNoAndRefNo, typeof(string));
            dt.Columns.Add(Lang.wTranType, typeof(string));
            dt.Columns.Add("IN OUT", typeof(string));
            dt.Columns.Add(Lang.wAuOtherRemark, typeof(string));
            dt.Columns.Add(Lang.txtBookAndGetTime, typeof(string));
            dt.Columns.Add(DbLang.wUpdBy, typeof(string));
            dt.Columns.Add(Lang.txtCustomerSign, typeof(string));
            int rowcount = 1;
            foreach (var item in _HotelRoomLst.OrderBy(x => x.wAgentCode_Display)) {
                dt.Rows.Add(rowcount++, item.wAmount, item.wAgentCode_Display, item.wAgentCName, String.Format("{0},{1}", item.wRoomNo, item.wVoucherNo),
                    item.wRoomTypeCName, String.Format("10 - 10\r\n{0}", item.wRoomDeptDt), item.wRemark, item.wRoomBookDt, item.wUpdByCName, "");
            }
            _sheet.InsertDataTable(dt, _startRow, _startColumn, false);
            if (_HotelRoomLst.Count == 0) {
                _sheet.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }

            return __streamArr;
        }
    }
}