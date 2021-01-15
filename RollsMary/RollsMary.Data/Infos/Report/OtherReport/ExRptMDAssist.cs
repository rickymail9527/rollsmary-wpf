using System;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report.OtherReport {
    class ExRptMDAssist : BaseExcelReport, IExcelReport {

        public ExRptMDAssist(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            string pAgentType = "", pYearMthFrom = "", pYearMthTo = "", pMDOnly = "";
            if (__valCollect["pFDate"] is string) pFDate = Convert.ToDateTime(__valCollect["pFDate"]);
            if (__valCollect["pTDate"] is string) pTDate = Convert.ToDateTime(__valCollect["pTDate"]);
            if (__valCollect["pAgentType"] is string) pAgentType = __valCollect["pAgentType"].ToString();
            if (__valCollect["pMDOnly"] is string) pMDOnly = __valCollect["pMDOnly"].ToString();


            pYearMthFrom = pFDate.HasValue ? pFDate.Value.ToString("yyyy/MM/dd") : "";
            if (!pTDate.HasValue) pTDate = DateTime.UtcNow.AddHours(8);
            pYearMthTo = pTDate.Value.ToString("yyyy/MM/dd");


            ReportInfo _info = new ReportInfo();
            var _lst = _info.GetRptMDBusinessAssit(pAgentType, pFDate.Value, pTDate.Value, pMDOnly);

            string _templatePath = __currDirectory + "ExcelTemplate\\RptMDAssistTemp.xlsx";// Server.MapPath("~/ExcelTemplate/RptMDAssistTemp.xlsx");
            string isMask = _info.GetSysTable_ByItemCode("MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();
            //string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();


            __excel = ExcelFile.Load(_templatePath);
            ExcelWorksheet _ws = __excel.Worksheets[0];

            int startRow = 7;

            _ws.Cells["B2"].Value = pYearMthFrom + " - " + pYearMthTo;
            _ws.Cells["B3"].Value = pAgentType == "GAMBLERS" ? Lang.txtPlayer : Lang.wAgent;
            _ws.Cells["B4"].Value = pMDOnly == "Y" ? Lang.txtMarketDept : Lang.txtAll;

            char[] _ALChars = "FGHIJKLMNOPQRSTUVWXY".ToCharArray();

            if (_lst.Count > 0) {
                var currentRow = startRow;
                string currentRowStr = currentRow.ToString();
                foreach (var rec in _lst) {

                    _ws.Cells["A" + currentRowStr].Value = rec.wAgentCode_Display;
                    _ws.Cells["B" + currentRowStr].Value = isMask == "Y" ? "***" : rec.wAgentCName;
                    _ws.Cells["C" + currentRowStr].Value = rec.wAgentLevel;
                    _ws.Cells["D" + currentRowStr].Value = rec.wUpperAgentCode;
                    _ws.Cells["E" + currentRowStr].Value = rec.wAgentType;
                    _ws.Cells["F" + currentRowStr].Value = rec.wCashRollC_All;
                    _ws.Cells["G" + currentRowStr].Value = rec.wCashRollS_All;
                    _ws.Cells["H" + currentRowStr].Value = rec.wIOURoll_All;
                    _ws.Cells["I" + currentRowStr].Value = rec.wCIOURoll_All;
                    _ws.Cells["J" + currentRowStr].Value = rec.wMIOURoll_All;
                    _ws.Cells["K" + currentRowStr].Value = rec.wTotRollAmt_All;
                    _ws.Cells["L" + currentRowStr].Value = rec.wCashRollC_WithoutMacau;
                    _ws.Cells["M" + currentRowStr].Value = rec.wCashRollS_WithoutMacau;
                    _ws.Cells["N" + currentRowStr].Value = rec.wIOURoll_WithoutMacau;
                    _ws.Cells["O" + currentRowStr].Value = rec.wCIOURoll_WithoutMacau;
                    _ws.Cells["P" + currentRowStr].Value = rec.wMIOURoll_WithoutMacau;
                    _ws.Cells["Q" + currentRowStr].Value = rec.wTotRollAmt_WithoutMacau;
                    _ws.Cells["R" + currentRowStr].Value = rec.wCashRollC_MacauCNY;
                    _ws.Cells["S" + currentRowStr].Value = rec.wCashRollS_MacauCNY;
                    _ws.Cells["T" + currentRowStr].Value = rec.wIOURoll_MacauCNY;
                    _ws.Cells["U" + currentRowStr].Value = rec.wCIOURoll_MacauCNY;
                    _ws.Cells["V" + currentRowStr].Value = rec.wMIOURoll_MacauCNY;
                    _ws.Cells["W" + currentRowStr].Value = rec.wTotRollAmt_MacauCNY;
                    _ws.Cells["X" + currentRowStr].Value = rec.wRollingHKD;
                    _ws.Cells["Y" + currentRowStr].Value = rec.wWinLoss;


                    foreach (char _c in _ALChars) {
                        _ws.Cells[_c + currentRowStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                    }

                    currentRow++;
                    currentRowStr = currentRow.ToString();
                }
            } else {
                _ws.Cells["A" + startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }

            return ExportExcelStream(__excel);
        }
    }
}
