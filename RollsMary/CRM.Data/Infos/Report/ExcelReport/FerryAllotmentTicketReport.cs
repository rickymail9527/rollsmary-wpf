using CRM.Data.DataContext.ReportDataContext;
using CRM.Data.RequestModels.Report;
using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public sealed class FerryAllotmentTicketReport : ExcelReport, IExcelReport {
        public FerryAllotmentTicketReport(NameValueCollection valueCollection) : base(valueCollection) {
        }

        public Tuple<string, byte[]> Export() {
            string msg = "OK";
            byte[] buffer = null;
            var @params = this.ValueCollection;
            if (@params?.AllKeys.Any() != true) {
                msg = "There is no params.";
            } else if (!@params.AllKeys.Contains("pReport") || string.IsNullOrWhiteSpace(@params["pReport"])) {
                msg = "The param of {pReport} is required.";
            } else if (!@params.AllKeys.Contains("pLangCode") || string.IsNullOrWhiteSpace(@params["pLangCode"])) {
                msg = "The param of {pLangCode} is required.";
            } else if (!@params.AllKeys.Contains("pCompMainNo") || !@params["pCompMainNo"].IsNumber()) {
                msg = "The param of {pCompMainNo} is empty or invalid";
            } else {
                //報表類型
                string pReport = @params["pReport"];
                //語言
                string pLangCode = @params["pLangCode"];
                //場館
                int pCompMainNo = int.Parse(@params["pCompMainNo"]);
                //戶口
                string pAgentCodeIn = @params.AllKeys.Contains("pAgentCodeIn") ? @params["pAgentCodeIn"] : null;
                //船票類型
                string pTicketType = @params.AllKeys.Contains("pTicketType") ? @params["pTicketType"] : null;
                //船票編號
                string pTicketNo = @params.AllKeys.Contains("pTicketNo") ? @params["pTicketNo"] : null;
                //船票艙等
                string pTicketClass = @params.AllKeys.Contains("pTicketClass") ? @params["pTicketClass"] : null;
                //船票狀態
                string pTicketStatus = @params.AllKeys.Contains("pTicketStatus") ? @params["pTicketStatus"] : null;
                //扣數日期開始
                DateTime? pFDate = @params.AllKeys.Contains("pFDate") && @params["pFDate"].IsDateTime() ? DateTime.Parse(@params["pFDate"]).Date : default(DateTime?);
                //扣數日期結束
                DateTime? pTDate = @params.AllKeys.Contains("pTDate") && @params["pTDate"].IsDateTime() ? DateTime.Parse(@params["pTDate"]).Date : default(DateTime?);

                //扣數日期開始不能大於扣數日期結束
                if (pFDate.HasValue && pTDate.HasValue && pTDate.Value.Subtract(pFDate.Value).TotalDays < 0) {
                    msg = "The {pTDate} must equal or greater than {pFDate}.";
                } else {
                    buffer = this.Export(pReport, pCompMainNo, pAgentCodeIn, pTicketType, pTicketNo, pTicketClass, pTicketStatus, pFDate, pTDate, pLangCode, ref msg);
                }
            }

            return new Tuple<string, byte[]>(msg, buffer);
        }

        private byte[] Export(string pReport, int pCompMainNo, string pAgentCodeIn, string pTicketType, string pTicketNo, string pTicketClass, string pTicketStatus, DateTime? pFDate, DateTime? pTDate, string pLangCode, ref string msg) {
            var pRt = new GetRptFerryAllotmentTicketRt {
                pAgentCodeIn = pAgentCodeIn,
                pTicketType = pTicketType,
                pTicketNo = pTicketNo,
                pTicketClass = pTicketClass,
                pTicketStaus = pTicketStatus,
                pFDate = pFDate,
                pTDate = pTDate,
                pLangCode = pLangCode
            };
            var list = new ExcelReportInfo().GetRptFerryAllotmentTicket(pRt, ref msg);
            if (msg == "OK" && list?.Any() == true) {
                return this.Export(pReport, list, ref msg);
            }

            return null;
        }

        public byte[] Export(string pReport, GetRptFerryAllotmentTicketResult[] list, ref string msg) {
            string templateXlsx = "FerryAllotmentTicketRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null)
                msg = $"The template file {{{templateXlsx}}} doesn't find.";
            else {
                var sheet = excel.Worksheets[0];
                sheet.Cells["B2"].Value = DateTime.Now.ToString("yyyy/MM/dd HH:mm:ss");

                var ws = excel.Worksheets[0];

                for (int i = 0, row = 3; i < list.Length; i++, row++) {
                    var item = list[i];

                    //預訂編號
                    ws.Cells[row, 0].Value = item.wBookingRefNo;
                    //扣數日期
                    ws.Cells[row, 1].Value = item.wDebitDt?.ToString("yyyy-MM-dd");
                    //扣數櫃台
                    ws.Cells[row, 2].Value = item.wDebitCounterName;
                    //扣數戶口
                    ws.Cells[row, 3].Value = item.wDebitAgentName;
                    //船票種類
                    ws.Cells[row, 4].Value = item.wTicketType;
                    //船票編號
                    ws.Cells[row, 5].Value = item.wTicketNo;
                    //船票艙等
                    ws.Cells[row, 6].Value = item.wTicketClass;
                    //船票狀態
                    ws.Cells[row, 7].Value = item.wTicketStatus;

                    ws.Rows[row].AutoFit();
                }

                return ExportExcelStream(excel);
            }

            return null;
        }
    }
}
