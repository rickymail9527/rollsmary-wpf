using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;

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
            string _pDirectCreditAcc = String.Empty;
            string _pChangedPromoDay = String.Empty;

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pDirectCreditAcc"] is string) _pDirectCreditAcc = __valCollect["pDirectCreditAcc"].ToString();
            if (__valCollect["pChangedPromoDay"] is string) _pChangedPromoDay = __valCollect["pChangedPromoDay"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            try {

                ReportInfo _info = new ReportInfo();

                List<GetIOUNewCreditDayUpdateHistoryResult> _allLst = _info.GetIOUNewCreditDayUpdateHistory(pAgentCodeIn, pFDate, pTDate, _pDirectCreditAcc, _pChangedPromoDay, pIncludeInactiveAccount);


                string _templatePath = __currDirectory + "ExcelTemplate\\RptDirectCreditMarkerMaxIOULoanDay.xlsx";
                //_lst = _lst.OrderBy(p=> p.wAgentCode).ToList();
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["B2"].Value = pAgentID;
                //_ws.Cells["D2"].Value = pDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["D2"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["M2"].Value = DateTime.Now.ToString(ConstantString.STR_DATEMINUTE);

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
                    _ws.Cells["J" + _startRow].Value = item.wCurrCName;
                    _ws.Cells["K" + _startRow].Value = FormatAmount(item.wAmount);
                    _ws.Cells["L" + _startRow].Value = FormatAmount(item.wPendingAmount);
                    _ws.Cells["M" + _startRow].Value = item.wOrgCreditDay;
                    _ws.Cells["N" + _startRow].Value = item.wNewCreditDay;
                    _ws.Cells["O" + _startRow].Value = item.wIsUpdate == 'Y' ? Lang.txtYes : Lang.txtNo;
                    _ws.Cells["P" + _startRow].Value = item.wIsCertification == 'Y' ? Lang.txtYes : Lang.global_txtNo;



                    for (int i = 0; i < 16; i++) {

                        _ws.Cells[_startRow - 1, i].Style.Borders.SetBorders(MultipleBorders.Outside, Color.DarkGray, LineStyle.Thin);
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
