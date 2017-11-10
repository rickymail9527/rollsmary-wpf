using CRM.Data.DataContext.ReportDataContext;
using CRM.Data.RequestModels.Report;
using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public sealed class BookingPrivatePlaneReport : ExcelReport, IExcelReport {
        public BookingPrivatePlaneReport(NameValueCollection valueCollection) : base(valueCollection) {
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
            } else if (!@params.AllKeys.Contains("pFDate") || !@params["pFDate"].IsDateTime()) {
                msg = "The param of {pFDate} is empty or invalid";
            } else if (!@params.AllKeys.Contains("pTDate") || !@params["pTDate"].IsDateTime()) {
                msg = "The param of {pTDate} is empty or invalid";
            } else if (!@params.AllKeys.Contains("pDebitCounter") || string.IsNullOrWhiteSpace(@params["pDebitCounter"])) {
                msg = "The param of {pDebitCounter} is required.";
            } else if (!@params.AllKeys.Contains("pRequestCounter") || string.IsNullOrWhiteSpace(@params["pRequestCounter"])) {
                msg = "The param of {pRequestCounter} is required.";
            } else if (@params.AllKeys.Contains("pSupplierType") && !string.IsNullOrWhiteSpace(@params["pSupplierType"]) && @params["pSupplierType"] != "TA" && @params["pSupplierType"] != "HO") {
                msg = "The param of {pSupplierType} is invalid.";
            } else if (@params.AllKeys.Contains("pSupplier") && !string.IsNullOrWhiteSpace(@params["pSupplier"]) && !@params["pSupplier"].IsNumber()) {
                msg = "The param of {pSupplier} is invalid.";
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
                string pDebitCounter = @params["pDebitCounter"];
                //要求服務櫃檯
                string pRequestCounter = @params["pRequestCounter"];
                //扣數日期開始
                DateTime pFDate = DateTime.Parse(@params["pFDate"]).Date;
                //扣數日期結束
                DateTime pTDate = DateTime.Parse(@params["pTDate"]).Date.AddDays(1);
                //供應商類型
                string pSupplierType = @params.AllKeys.Contains("pSupplierType") ? @params["pSupplierType"] : null;
                //供應商
                long? pSupplierId = @params.AllKeys.Contains("pSupplier") && !string.IsNullOrWhiteSpace(@params["pSupplier"]) ? long.Parse(@params["pSupplier"]) : default(long?);

                //扣數日期開始不能大於扣數日期結束
                if (pTDate.Subtract(pFDate).TotalDays < 0) {
                    msg = "The {pTDate} must equal or greater than {pFDate}.";
                } else {
                    buffer = this.Export(pReport, pCompMainNo, pAgentCodeIn, pDebitCounter, pRequestCounter, pFDate, pTDate, pLangCode, pSupplierType, pSupplierId, ref msg);
                }
            }

            return new Tuple<string, byte[]>(msg, buffer);
        }

        private byte[] Export(string pReport, int pCompMainNo, string pAgentCodeIn, string pDebitCounter, string pRequestCounter, DateTime pFDate, DateTime pTDate, string pLangCode, string pSupplierType, long? pSupplierRid, ref string msg) {
            var pRt = new GetRptBookingPrivatePlaneRt {
                pAgentCodeIn = pAgentCodeIn,
                pDebitCounter = pDebitCounter,
                pRequestCounter = pRequestCounter,
                pFDate = pFDate,
                pTDate = pTDate,
                pSupplierType = pSupplierType,
                pSupplierRid = pSupplierRid,
                pLangCode = pLangCode
            };
            var info = new ExcelReportInfo();
            var list = info.GetRptBookingPrivatePlane(pRt, ref msg);
            if (msg == "OK" && list?.Any() == true) {
                return this.Export(pReport, list, ref msg);
            }

            return null;
        }

        private byte[] Export(string pReport, GetRptBookingPrivatePlaneResult[] list, ref string msg) {
            string templateXlsx = "BookingPrivatePlaneRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null)
                msg = $"The template file {{{templateXlsx}}} doesn't find.";
            else {
                var sheet = excel.Worksheets[0];
                sheet.Cells["B2"].Value = DateTime.Now.ToString("yyyy/MM/dd HH:mm:ss");

                var ws = excel.Worksheets.AddCopy(pReport, sheet);

                for (int i = 0; i < list.Length; i++) {
                    var item = list[i];
                    var row = i + 3;

                    //訂單編號
                    ws.Cells[row, 0].Value = item.BookingRefNo;
                    //扣數日期
                    ws.Cells[row, 1].Value = item.DebitDate?.ToString("yyyy/MM/dd HH:mm");
                    //扣數櫃檯
                    ws.Cells[row, 2].Value = item.DebitCounterName;
                    //要求櫃檯
                    ws.Cells[row, 3].Value = item.ReqCounterName;
                    //扣數戶口
                    ws.Cells[row, 4].Value = item.DebitAgentName;
                    //使用戶口
                    ws.Cells[row, 5].Value = item.CustomAgentName;
                    //要求部門
                    ws.Cells[row, 6].Value = item.ReqDeptName;
                    //要求同事
                    ws.Cells[row, 7].Value = item.ReqUsrName;
                    //跟進部門
                    ws.Cells[row, 8].Value = item.FollowDeptName;
                    //跟進同事
                    ws.Cells[row, 9].Value = item.FollowUsrName;
                    //代訂人
                    ws.Cells[row, 10].Value = item.AssistantBooker;
                    //代訂人電話
                    ws.Cells[row, 11].Value = item.AssistantBookerPhone;
                    //活動代碼
                    ws.Cells[row, 12].Value = item.EventCode;
                    //預訂類型
                    ws.Cells[row, 13].Value = item.BookingType;
                    //供應商
                    ws.Cells[row, 14].Value = item.SupplierName;
                    //單號/確認號
                    ws.Cells[row, 15].Value = item.OrderNo;
                    //航班時間
                    ws.Cells[row, 16].Value = item.DepartureDateTime.ToString("yyyy/MM/dd HH:mm");
                    //出發地點
                    ws.Cells[row, 17].Value = item.DepartureCity;
                    //目的地點
                    ws.Cells[row, 18].Value = item.ArrivalCity;
                    //確認人數
                    ws.Cells[row, 19].Value = item.PassengerQuantity;
                    //總值
                    ws.Cells[row, 20].Value = item.TotalAmount;
                    //消費額
                    ws.Cells[row, 21].Value = item.ExpAmount;
                    //付款方式
                    ws.Cells[row, 22].Value = item.PayName;
                    //現金單號
                    ws.Cells[row, 23].Value = item.ReceiptNo;
                    //備註
                    ws.Cells[row, 24].Value = item.Remark;
                    //相關套票編號
                    ws.Cells[row, 25].Value = item.TravePkgRefNo;
                    //訂單狀態
                    ws.Cells[row, 26].Value = item.BookingStatus;
                }

                if (excel.Worksheets.Count > 1)
                    excel.Worksheets[0].Delete();

                return ExportExcelStream(excel);
            }

            return null;
        }
    }
}
