using CRM.Data.DataContext.ReportDataContext;
using CRM.Data.RequestModels.Report;
using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public sealed class HotelCheckInReport : ExcelReport, IExcelReport {
        public HotelCheckInReport(NameValueCollection valueCollection) : base(valueCollection) {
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
                //扣數櫃檯
                string pDebitCounter = @params.AllKeys.Contains("pDebitCounter") ? @params["pDebitCounter"] : null;
                //扣數場館地區
                string pDebitCounterRegion = @params.AllKeys.Contains("pDebitCounterRegion") ? @params["pDebitCounterRegion"] : null;
                //酒店名稱
                string pHotelName = @params.AllKeys.Contains("pHotelName") ? @params["pHotelName"] : null;
                //是否外館房
                string pAgencyRoom = @params.AllKeys.Contains("pAgencyRoom") ? @params["pAgencyRoom"] : null;
                //入住狀態
                string pCheckInStatus = @params.AllKeys.Contains("pCheckInStatus") ? @params["pCheckInStatus"] : null;
                //預訂日期開始
                DateTime? pFDate = @params.AllKeys.Contains("pFDate") && @params["pFDate"].IsDateTime() ? DateTime.Parse(@params["pFDate"]).Date : default(DateTime?);
                //預訂日期結束
                DateTime? pTDate = @params.AllKeys.Contains("pTDate") && @params["pTDate"].IsDateTime() ? DateTime.Parse(@params["pTDate"]).Date : default(DateTime?);

                //扣數日期開始不能大於扣數日期結束
                if (pFDate.HasValue && pTDate.HasValue && pTDate.Value.Subtract(pFDate.Value).TotalDays < 0) {
                    msg = "The {pTDate} must equal or greater than {pFDate}.";
                } else {
                    buffer = this.Export(pReport, pCompMainNo, pAgentCodeIn, pDebitCounter, pDebitCounterRegion, pHotelName, pAgencyRoom, pCheckInStatus, pFDate, pTDate, pLangCode, ref msg);
                }
            }

            return new Tuple<string, byte[]>(msg, buffer);
        }

        private byte[] Export(string pReport, int pCompMainNo, string pAgentCodeIn, string pDebitCounter, string pDebitCounterRegion, string pHotelName, string pAgencyRoom, string pCheckInStatus, DateTime? pFDate, DateTime? pTDate, string pLangCode, ref string msg) {
            var pRt = new GetRptHotelCheckInRt {
                pAgentCodeIn = pAgentCodeIn,
                pDebitCounter = pDebitCounter,
                pDebitCounterRegion = pDebitCounterRegion,
                pHotelName = pHotelName,
                pAgencyRoom = pAgencyRoom,
                pCheckInStatus = pCheckInStatus,
                pFDate = pFDate,
                pTDate = pTDate,
                pLangCode = pLangCode
            };
            var list = new ExcelReportInfo().GetRptHotelCheckIn(pRt, ref msg);
            if (msg == "OK" && list?.Any() == true) {
                return this.Export(pReport, list, ref msg);
            }

            return null;
        }

        public byte[] Export(string pReport, GetRptHotelCheckInResult[] list, ref string msg) {
            string templateXlsx = "HotelCheckInRpt.xlsx";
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

                    //房間預訂編號
                    ws.Cells[row, 0].Value = item.wBookingRefNo;
                    //扣數地區
                    ws.Cells[row, 1].Value = item.wRegionName;
                    //扣數日期
                    ws.Cells[row, 2].Value = item.wDebitDt?.ToString("yyyy-MM-dd");
                    //扣數櫃檯
                    ws.Cells[row, 3].Value = item.wDebitCounterName;
                    //預訂日期
                    ws.Cells[row, 4].Value = item.wBookingDt.ToString("yyyy-MM-dd");
                    //扣數戶口
                    ws.Cells[row, 5].Value = item.wDebitAgentCode;
                    //扣數戶口名稱
                    ws.Cells[row, 6].Value = item.wDebitAgentName;
                    //使用戶口
                    ws.Cells[row, 7].Value = item.wReqAgentCode;
                    //使用戶口名稱
                    ws.Cells[row, 8].Value = item.wReqAgentName;
                    //付款方式
                    ws.Cells[row, 9].Value = item.wPaymentMethod;
                    //是否外館房
                    ws.Cells[row, 10].Value = item.wAgencyRoom;
                    //地區
                    ws.Cells[row, 11].Value = item.wHotelRegionName;
                    //酒店名稱
                    ws.Cells[row, 12].Value = item.wHotelName;
                    //房間類型
                    ws.Cells[row, 13].Value = item.wHotelRoomName;
                    // OP#1049 人數
                    ws.Cells[row, 14].Value = item.wOccupancy;
                    //配額名稱
                    ws.Cells[row, 15].Value = item.wAllotmentName;
                    //是否續房
                    ws.Cells[row, 16].Value = item.wExtentRoom;
                    //貨幣
                    ws.Cells[row, 17].Value = item.wCurrencyName;
                    //房間價格
                    ws.Cells[row, 18].Value = item.wDayPrice;
                    //成本
                    ws.Cells[row, 19].Value = item.wDayCost;
                    //入住日期
                    ws.Cells[row, 20].Value = item.wStartDt.ToString("yyyy-MM-dd");
                    //退房日期
                    ws.Cells[row, 21].Value = item.wEndDt.ToString("yyyy-MM-dd");
                    //房號
                    ws.Cells[row, 22].Value = item.wRoomNo;
                    //總值
                    ws.Cells[row, 23].Value = item.wTotalAmount;
                    //總成本
                    ws.Cells[row, 24].Value = item.wTotalCost;
                    //狀態
                    ws.Cells[row, 25].Value = item.wStatus;
                    //活動代碼
                    ws.Cells[row, 26].Value = item.wEventCode;                 


                    ws.Rows[row].AutoFit();
                }

                return ExportExcelStream(excel);
            }

            return null;
        }
    }
}
