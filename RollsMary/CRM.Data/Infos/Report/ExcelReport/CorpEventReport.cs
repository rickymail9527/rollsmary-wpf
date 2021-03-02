using CRM.Data.DataContext.ReportDataContext;
using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public class CorpEventReport : ExcelReport, IExcelReport {
        public CorpEventReport(NameValueCollection valueCollection) : base(valueCollection) {
        }

        public Tuple<string, byte[]> Export() {
            var @params = this.ValueCollection;

            var _xmlFilter = @params["pXMLFilter"];
            var _lang = @params["pLangCd"];

            var _msg = "OK";
            var _buffer = this.Export(_xmlFilter, _lang, ref _msg);

            return new Tuple<string, byte[]>(_msg, _buffer);
        }

        private byte[] Export(string pXMLFilter, string pLangCd, ref string pMsg) {
            var _info = new ExcelReportInfo();
            var _lst = _info.GetRptCorpEvent(pXMLFilter, pLangCd, ref pMsg);

            if (pMsg == "OK" && _lst?.Length > 0) {
                return this.Export(_lst, ref pMsg);
            }

            return null;
        }

        private byte[] Export(GetRptCorpEventResult[] lst, ref string pMsg) {
            string templateXlsx = "CorpEventRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null)
                pMsg = $"The template file {{{templateXlsx}}} doesn't find.";
            else {
                var sheet = excel.Worksheets[0];
                sheet.Cells["B2"].Value = DateTime.Now.ToString("yyyy/MM/dd HH:mm:ss");

                var ws = excel.Worksheets[0];

                var row = 2;
                foreach (var item in lst.OrderByDescending(item => item.wStartDt).ThenBy(item => item.wCorpEventName)) {
                    row++;

                    // 開始日期
                    ws.Cells[row, 0].Value = item.wStartDt.ToString("yyyy-MM-dd");
                    // 結束日期
                    ws.Cells[row, 1].Value = item.wEndDt.ToString("yyyy-MM-dd");
                    // 戶口
                    ws.Cells[row, 2].Value = item.wAgentCode_Display;
                    // 戶口名稱
                    ws.Cells[row, 3].Value = item.wAgentCName;
                    // 節目名稱
                    ws.Cells[row, 4].Value = item.wCorpEventName;
                    // 節目類型
                    ws.Cells[row, 5].Value = item.wCategoryName;
                    // 節目副類別
                    ws.Cells[row, 6].Value = item.wSubCategoryName;
                    // 回覆
                    ws.Cells[row, 7].Value = item.wResponseName;
                    // 邀請人數
                    ws.Cells[row, 8].Value = item.wGuestInvited;
                    // 確認出席人數
                    ws.Cells[row, 9].Value = item.wCfmGuestAttend;
                    // 實際出席人數
                    ws.Cells[row, 10].Value = item.wGuestAttend;
                    // 出席比率
                    ws.Cells[row, 11].Value = item.wAttendedPercent?.ToString("P0").Replace("%", "");
                    // 收費
                    ws.Cells[row, 12].Value = item.wIsCharged == 'Y' ? "√" : "";
                    // 備註
                    ws.Cells[row, 13].Value = item.wRemark;
                    // 狀態
                    ws.Cells[row, 14].Value = item.wStatusName;
                    // 更新時間
                    ws.Cells[row, 15].Value = item.wUpdDt.ToString("yyyy-MM-dd HH:mm:ss");
                    // 經手人
                    ws.Cells[row, 16].Value = item.wUpdByName;

                    ws.Rows[row].Style.WrapText = true; // 自動換行
                }

                return ExportExcelStream(excel);
            }

            return null;
        }
    }
}
