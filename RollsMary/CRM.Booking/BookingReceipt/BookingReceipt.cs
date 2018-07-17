using CRM.Share.Helper;
using GemBox.Spreadsheet;
using RollsMary.Share.Helper;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Booking.BookingReceipt {

    public sealed class BookingReceipt {
        private readonly string currDirectory = PathUtils.CurrentPath();

        public BookingReceipt() {
            //SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");3.7
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT"); //4.2
        }

        public async Task<GetBookingReceiptRp> GetExcelReceipt(GetBookingReceiptRt pRt) {
            var response = new GetBookingReceiptRp();
            string msg = null;
            if (pRt.IsValid(out msg)) {
                var result = await Task.Factory.StartNew<byte[]>(() => this.PrintToExcel(pRt, ref msg));
                response.Msg = msg;
                response.Data = result;
            } else {
                response.Msg = msg;
            }

            return response;
        }

        private byte[] PrintToExcel(GetBookingReceiptRt pRt, ref string msg) {
            string templateXlsx = "BookingReceiptTemplate.xlsx";
            string tempPath = Path.Combine(currDirectory, "BookingReceipt", templateXlsx);
            if (!File.Exists(tempPath)) {
                msg = $"The template file {{{templateXlsx}}} doesn't find.";
            } else {
                var fileItems = new Dictionary<string, string>() {
                    { "[Guest Name]", pRt.CustomerName },
                    { "[Guest Phone]", pRt.CustomerPhone },
                    { "[Print Date]", DateTime.Now.ToString("yyyy-M-d") },
                    { "[Receipt No]", pRt.ReceitNo },
                    { "[Currency Type]", pRt.CurrencyType },
                    { "[Create User]", pRt.CreateUsrName },
                    { "[Update User]", pRt.UpdateUsrName },
                    { "[Pay Method]", pRt.PayMethod },
                    { "[Total Amount]", pRt.Bookings?.Sum(booking => booking.UnitPrice.GetValueOrDefault(0) * booking.Quantity.GetValueOrDefault(0)).ToString("0.#######")}
                };

                return this.PrintToExcel(pRt.FunctionCd, fileItems, pRt.Bookings, tempPath, ref msg);
            }

            return null;
        }

        private byte[] PrintToExcel(string receiptName, Dictionary<string, string> fillItems, BookingRt[] bookings, string templateXlsx, ref string msg) {
            Stream _ms = GetType().Assembly.GetManifestResourceStream("CRM.Booking.BookingReceipt.BookingReceiptTemplate.xlsx");

            var excel = ExcelFile.Load(_ms, LoadOptions.XlsxDefault);
            var sheet = excel.Worksheets[0];

            var ws = excel.Worksheets.AddCopy(receiptName, sheet);
            excel.Worksheets[0].Delete();

            var templateRow = ws.Rows[18];
            int row = 0;
            int column = 0;

            //填充收據頭尾
            foreach (var item in fillItems) {
                while (ws.Cells.FindText(item.Key, true, false, out row, out column)) {
                    ws.Cells[row, column].Value = ws.Cells[row, column].Value?.ToString().Replace(item.Key, item.Value);
                }
            }

            row = 19;

            if (bookings?.Length > 0) {
                foreach (var booking in bookings) {
                    ws.Rows[row].InsertCopy(1, templateRow);
                    ws.Cells[row, 2].Value = booking.DebitDate?.ToString("yyyy-M-d");
                    ws.Cells[row, 5].Value = booking.BookingType;
                    ws.Cells[row, 8].Value = booking.BookingRefNo;
                    ws.Cells[row, 20].Value = booking.Quantity ?? 0;
                    ws.Cells[row, 22].Value = booking.UnitPrice ?? 0;
                    ws.Cells[row, 24].Value = (booking.UnitPrice ?? 0) * (booking.Quantity ?? 0);

                    for (int i = 0; i < booking.Contents.Length; i++) {
                        var strs = booking.Contents[i].ToString().Split(new string[] { "\r\n" }, StringSplitOptions.None);
                        ws.Rows[row + 1].InsertCopy(i == 0 ? strs.Length - 1 : strs.Length + 1, templateRow);
                        foreach (var str in strs) {
                            ws.Cells[row++, 11].Value = str;
                        }
                        row++;
                    }

                    ws.Rows[row].InsertCopy(1, templateRow);
                }
                ws.Rows[row].Delete();
            }

            msg = "OK";
            return this.PrintToExcelStream(excel);
        }

        private byte[] PrintToExcelStream(ExcelFile excelFile) {
            MemoryStream ms = new MemoryStream();
            excelFile.Save(ms, new XlsxSaveOptions { Type = XlsxType.Xlsx });
            return ms.ToArray();
        }
    }
}