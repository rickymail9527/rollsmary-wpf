using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 39.轉碼-->櫃數表-->列印
    ///   Export39AtRptCounterBal
    /// </summary>
    public class ExRptCCStatusList : BaseExcelReport, IExcelReport {

        public ExRptCCStatusList(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {

            //*wcf start
            ReportInfo _info = new ReportInfo();

            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            List<GetRptCreditControlStatusListResult> _RollDataLst = _info.GetRptCreditControlStatusList(pLineGrp).ToList();


            string _Path = __currDirectory + "ExcelTemplate\\RptCreditControlTemp.xlsx";
            __excel.LoadXlsx(_Path, XlsxOptions.None);
            ExcelWorksheet _sheet = __excel.Worksheets[0];

            _sheet.Cells["B3"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

            int _startRow = 5;

            foreach (GetRptCreditControlStatusListResult item in _RollDataLst) {
                _sheet.Cells["A" + _startRow.ToString()].Value += item.wLineGrp;
                _sheet.Cells["B" + _startRow.ToString()].Value += item.wStatus;
                _sheet.Cells["C" + _startRow.ToString()].Value += item.wBookmark.ToString();
                _sheet.Cells["D" + _startRow.ToString()].Value += item.wAgentCode_Display;
                _sheet.Cells["E" + _startRow.ToString()].Value += item.wCName;
                //_sheet.Cells["F" + _startRow.ToString()].Value += item.wTel;
                _sheet.Cells["F" + _startRow.ToString()].Value += decimal.Parse(item.wCredit.ToString()).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
                _sheet.Cells["G" + _startRow.ToString()].Value += decimal.Parse(item.wAmountHKD.ToString()).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
                _sheet.Cells["H" + _startRow.ToString()].Value += decimal.Parse(item.wOverdueHKD.ToString()).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
                _sheet.Cells["I" + _startRow.ToString()].Value += item.wLongestDay.ToString();
                _sheet.Cells["J" + _startRow.ToString()].Value += item.wNoReturn;
                //_sheet.Cells["J" + _startRow.ToString()].Value += 

                _startRow++;
            }

            return ExportExcelStream(__excel);
        }
    }
}


namespace RollsMary.Data.Infos {

    public partial class ReportInfo {

        //GetRptCreditControlStatusListResult
        public List<GetRptCreditControlStatusListResult> GetRptCreditControlStatusList(string pLineGrp) {
            try {
                List<GetRptCreditControlStatusListResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptCreditControlStatusList(pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
    }
}