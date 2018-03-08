using RollsMary.Share.Resources;
using RollsMary.Share.Global.Constants;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;


namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 股東盈虧報表   
    /// </summary>
    public class ExRptShareholderProfitAndLossReport : BaseExcelReport, IExcelReport {

        public ExRptShareholderProfitAndLossReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            string pLocationGrp = "";
            string pGroup = "";
            string pYearMth = "";
            
            if (__valCollect["pGroup"] is string) pGroup = __valCollect["pGroup"].ToString();
            

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingShareholderProfitAndLoss.xlsx";

            try {

                ReportInfo _info = new ReportInfo();

                               
                List<GetAccountingIncomeItemResult> _itemLst = _info.GetRptAccountingIncomeItem(pLocationGrp, pGroup, pYearMth, 'A');
                List<GetAccountingIncomeResult> _lst = _info.GetRptAccountingIncome(pLocationGrp, pGroup, pYearMth, 'A');

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = Lang.typeINCOMELST_Report;
                _ws.Cells["B2"].Value = pYearMth;
                _ws.Cells["B3"].Value = _info.GetRptFnLocationGrpCName(pLocationGrp);
                _ws.Cells["J2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["J3"].Value = __compMainName;

                int _startCurrentRow = 5;
                int _startCurrentCol = 0;

                Color _currentHeaderBackColor = Color.Transparent;
                string _currentHeaderName = "";
                decimal _currentRowTotal = 0;

                if (_lst != null && _itemLst != null && _lst.Count() > 0 && _itemLst.Count() > 0) {
                 
                    

                } else {
                    _ws.Cells["A" + _startCurrentRow].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                //Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}