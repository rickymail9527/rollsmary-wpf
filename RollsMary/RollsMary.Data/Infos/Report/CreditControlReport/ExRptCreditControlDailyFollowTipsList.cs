using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 39.轉碼-->櫃數表-->列印
    ///   Export39AtRptCounterBal
    /// </summary>
    public class ExRptCreditControlDailyFollowTipsList : BaseExcelReport {
                
        public ExRptCreditControlDailyFollowTipsList() {
            
        }

        public byte[] ExportExcelReport(string pType) {
            return GenFollowTipsEx(pType);
        }

        public byte[] GenFollowTipsEx(string pType) {
            ReportInfo _info = new ReportInfo();

            List<GetCreditControlDailyFollowTipsResult> _RollDataLst = _info.GetRptCreditControlDailyFollowTips(pType).ToList();

            //string _Path = __currDirectory + "ExcelTemplate\\RptCreditControlTemp.xlsx";
            //__excel.LoadXlsx(_Path, XlsxOptions.None);
            ExcelWorksheet _sheet = __excel.Worksheets.Add("Sheet1");
            _sheet.Cells["A1"].Value = Lang.txtAgentCode;
            _sheet.Cells["B1"].Value = Lang.global_txtName;
            _sheet.Cells["C1"].Value = Lang.txtExpireAmt;
            _sheet.Cells["D1"].Value = Lang.wLstOverDueDay;
            _sheet.Cells["E1"].Value = Lang.txtLastResponse;

            int _startRow = 2;
            foreach (GetCreditControlDailyFollowTipsResult item in _RollDataLst) {
                _sheet.Cells["A" + _startRow.ToString()].Value = item.wAgentCode_Display;
                _sheet.Cells["B" + _startRow.ToString()].Value = item.wCName;
                _sheet.Cells["C" + _startRow.ToString()].Value = (item.wOverdueHKD ?? 0) / 10000; 
                _sheet.Cells["C" + _startRow.ToString()].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                _sheet.Cells["D" + _startRow.ToString()].Value = item.wDayPassed.ToString();
                _sheet.Cells["E" + _startRow.ToString()].Value = item.wResponse;

                _startRow++;
            }

            return ExportExcelStream(__excel);
        }
    }
}