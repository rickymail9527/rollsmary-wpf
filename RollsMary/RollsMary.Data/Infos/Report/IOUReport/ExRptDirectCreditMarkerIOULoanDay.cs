using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 直接授信MARKER天期報表
    /// ExportDirectCreditMarkerIOULoanDay
    /// </summary>
    public class ExRptDirectCreditMarkerIOULoanDay : BaseExcelReport, IExcelReport {

        public ExRptDirectCreditMarkerIOULoanDay(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            DateTime? pDate = null;
            string pAgentID = null;

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pDate"] is string) pDate = Utils.StringToDateTime(__valCollect["pDate"].ToString());


            try {

                ReportInfo _info = new ReportInfo();

                List<GetIOUNewCreditDayUpdateHistoryResult> _allLst = _info.GetIOUNewCreditDayUpdateHistory(pAgentCodeIn, pDate);


                string _templatePath = __currDirectory + "ExcelTemplate\\RptDirectCreditMarkerMaxIOULoanDay.xlsx";
                //_lst = _lst.OrderBy(p=> p.wAgentCode).ToList();
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["B2"].Value = pAgentID;
                _ws.Cells["D2"].Value = pDate;

                int _startRow = 4;

                foreach (var item in _allLst) {
                    _ws.Cells["A" + _startRow].Value = item.wAgentCode_Display;
                    _ws.Cells["B" + _startRow].Value = item.wAgentCName;
                    _ws.Cells["C" + _startRow].Value = item.wCustomerCName;
                    _ws.Cells["D" + _startRow].Value = item.wCustomerIDType;
                    _ws.Cells["E" + _startRow].Value = item.wCustomerIDNo;
                    _ws.Cells["F" + _startRow].Value = item.wCageCodeIn;
                    _ws.Cells["G" + _startRow].Value = item.wOutDateTime.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["H" + _startRow].Value = item.wCompCName;
                    _ws.Cells["I" + _startRow].Value = item.wIOURefNo;
                    _ws.Cells["J" + _startRow].Value = Share.Global.OptionLst.CurrCodeLst.Options.Where(x => x.Key == item.wCurrCode).Select(x => x.Title).FirstOrDefault() ?? "";
                    _ws.Cells["K" + _startRow].Value = FormatAmount(item.wAmount);
                    _ws.Cells["L" + _startRow].Value = FormatAmount(item.wPendingAmount);
                    _ws.Cells["M" + _startRow].Value = item.wOrgCreditDay;
                    _ws.Cells["N" + _startRow].Value = item.wNewCreditDay;



                    for (int i = 0; i < 14; i++) {
                        _ws.Columns[i].AutoFit(1, _ws.Rows[_startRow - 1], _ws.Rows[_startRow - 1]);
                        _ws.Cells[_startRow - 1, i].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    }
                    _startRow++;
                }





                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

        private string FormatAmount(decimal? pValue) {
            if (pValue != null && pValue != 0) {
                return (pValue.Value / 10000).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
            }
            return "0";
        }


    }
}
