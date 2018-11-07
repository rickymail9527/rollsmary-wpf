using CRM.Data.DataContext.ReportDataContext;
using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public class StockSalesReport : ExcelReport, IExcelReport {
        public StockSalesReport(NameValueCollection valueCollection) : base(valueCollection) {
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
            var _lst = _info.GetRptStockSales(pXMLFilter, pLangCd, ref pMsg);

            if (pMsg == "OK" && _lst?.Length > 0) {
                return this.Export(_lst, ref pMsg);
            }

            return null;
        }

        private byte[] Export(GetRptStockSalesResult[] lst, ref string pMsg) {
            string templateXlsx = "StockSalesRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null)
                pMsg = $"The template file {{{templateXlsx}}} doesn't find.";
            else {
                var ws = excel.Worksheets[0];

                if (lst?.Length > 0) {
                    int _row = 1;

                    foreach (var group in lst.GroupBy(item => item.wLotNo).OrderBy(group => group.Key)) {
                        // 合并批次號碼单元格
                        ws.Cells.GetSubrangeAbsolute(_row, 1, _row + group.Count() - 1, 1).Merged = true;
                        // 批次號碼
                        ws.Cells[_row, 1].Value = group.Key;
                        ws.Cells[_row, 1].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Cells[_row, 1].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;

                        foreach (var item in group.OrderBy(item => item.wStockSalesRefNo)) {
                            // 銷售單號
                            ws.Cells[_row, 0].Value = item.wStockSalesRefNo;
                            // 出貨倉庫
                            ws.Cells[_row, 2].Value = item.wWarehouseName;
                            // 扣數服務櫃台
                            ws.Cells[_row, 3].Value = item.wDebitCounterName;
                            // 提貨/一般銷售
                            ws.Cells[_row, 4].Value = item.wSalesType;
                            // 借貨記錄
                            ws.Cells[_row, 5].Value = item.wIsBorrowGoods;
                            // 借貨備註
                            ws.Cells[_row, 6].Value = item.wRemark;
                            // 提貨戶口
                            ws.Cells[_row, 7].Value = item.wRecipientAgentCodeIn_Display;
                            // 扣數戶口
                            ws.Cells[_row, 8].Value = item.wDebitAgentCodeIn_Display;
                            // 付款方式
                            ws.Cells[_row, 9].Value = item.wPaymentMethod;
                            // 類別
                            ws.Cells[_row, 10].Value = item.wPurchaseType;
                            // 產品名稱
                            ws.Cells[_row, 11].Value = item.wItemName;
                            // 數量
                            ws.Cells[_row, 12].Value = item.wSaledQuantity?.ToString();
                            // 貨幣
                            ws.Cells[_row, 13].Value = item.wCurrency;
                            // 成本
                            ws.Cells[_row, 14].Value = item.wUnitCost?.ToString("#,##0.##");
                            // 總成本
                            ws.Cells[_row, 15].Value = item.wTotalCost?.ToString("#,##0.##");
                            // 單價
                            ws.Cells[_row, 16].Value = item.wUnitPrice?.ToString("#,##0.##");
                            // 總值
                            ws.Cells[_row, 17].Value = item.wTotalAmt?.ToString("#,##0.##");
                            // 銷售同事
                            ws.Cells[_row, 18].Value = item.wSaleStaff;
                            // 銷售時間
                            ws.Cells[_row, 19].Value = item.wSaleDateTime?.ToString("yyyy-MM-dd HH:mm:ss");
                            // 銷售狀態
                            ws.Cells[_row, 20].Value = item.wSaleStatus;
                            // 建立日期
                            ws.Cells[_row, 21].Value = item.wCrtDt?.ToString("yyyy-MM-dd HH:mm:ss");
                            // 修改日期
                            ws.Cells[_row, 22].Value = item.wUpdDt?.ToString("yyyy-MM-dd HH:mm:ss");
                            // 狀態
                            ws.Cells[_row, 23].Value = item.wStatus;

                            _row++;
                        }
                    }
                }

                return this.ExportExcelStream(excel);
            }

            return null;
        }
    }
}
