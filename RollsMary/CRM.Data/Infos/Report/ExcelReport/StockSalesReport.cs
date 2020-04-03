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

                if (lst?.Length > 0) {
                    // 一般銷售
                    this.WriteExcel_Normal(excel.Worksheets[0], lst.Where(item => item.wPurchaseType != "BTM").ToArray());
                    // 提貨
                    this.WriteExcel_BTM(excel.Worksheets[1], lst.Where(item => item.wPurchaseType == "BTM").ToArray());
                }

                return this.ExportExcelStream(excel);
            }

            return null;
        }

        private void WriteExcel_Normal(ExcelWorksheet sheet, GetRptStockSalesResult[] lst) {
            if (lst?.Length > 0) {
                int _row = 1;
                var ws = sheet;

                foreach (var item in lst.OrderByDescending(item => item.wCrtDt)) {
                    // 銷售單號
                    ws.Cells[_row, 0].Value = item.wStockSalesRefNo;
                    // 批次號碼
                    ws.Cells[_row, 1].Value = item.wLotNo;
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
                    ws.Cells[_row, 10].Value = item.wPurchaseTypeName;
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
                    // 送客原因
                    ws.Cells[_row, 24].Value = item.wGiftReason;

                    _row++;
                }
            }
        }

        private void WriteExcel_BTM(ExcelWorksheet sheet, GetRptStockSalesResult[] lst) {
            if (lst?.Length > 0) {
                int _row = 1;
                int _rowSpan = 1;
                var ws = sheet;

                var _groupLst = lst.GroupBy(item => new {
                    item.wStockSalesRefNo,
                    item.wLotNo,
                    item.wWarehouseName,
                    item.wDebitCounterName,
                    item.wSalesType,
                    item.wIsBorrowGoods,
                    item.wRemark,
                    item.wRecipientAgentCodeIn_Display,
                    item.wDebitAgentCodeIn_Display,
                    item.wPaymentMethod,
                    item.wPurchaseTypeName,
                    item.wSaleStaff,
                    item.wSaleDateTime,
                    item.wSaleStatus,
                    item.wCrtDt,
                    item.wUpdDt,
                    item.wStatus
                });
                foreach (var group in _groupLst.OrderByDescending(group => group.Key.wCrtDt)) {
                    _rowSpan = group.Count();

                    // 銷售單號
                    ws.Cells.GetSubrangeAbsolute(_row, 0, _row + _rowSpan - 1, 0).Merged = true;
                    ws.Cells[_row, 0].Value = group.Key.wStockSalesRefNo;
                    // 批次號碼
                    ws.Cells.GetSubrangeAbsolute(_row, 1, _row + _rowSpan - 1, 1).Merged = true;
                    ws.Cells[_row, 1].Value = group.Key.wLotNo;
                    // 出貨倉庫
                    ws.Cells.GetSubrangeAbsolute(_row, 2, _row + _rowSpan - 1, 2).Merged = true;
                    ws.Cells[_row, 2].Value = group.Key.wWarehouseName;
                    // 扣數服務櫃台
                    ws.Cells.GetSubrangeAbsolute(_row, 3, _row + _rowSpan - 1, 3).Merged = true;
                    ws.Cells[_row, 3].Value = group.Key.wDebitCounterName;
                    // 提貨/一般銷售
                    ws.Cells.GetSubrangeAbsolute(_row, 4, _row + _rowSpan - 1, 4).Merged = true;
                    ws.Cells[_row, 4].Value = group.Key.wSalesType;
                    // 借貨記錄
                    ws.Cells.GetSubrangeAbsolute(_row, 5, _row + _rowSpan - 1, 5).Merged = true;
                    ws.Cells[_row, 5].Value = group.Key.wIsBorrowGoods;
                    // 借貨備註
                    ws.Cells.GetSubrangeAbsolute(_row, 6, _row + _rowSpan - 1, 6).Merged = true;
                    ws.Cells[_row, 6].Value = group.Key.wRemark;
                    // 提貨戶口
                    ws.Cells.GetSubrangeAbsolute(_row, 7, _row + _rowSpan - 1, 7).Merged = true;
                    ws.Cells[_row, 7].Value = group.Key.wRecipientAgentCodeIn_Display;
                    // 扣數戶口
                    ws.Cells.GetSubrangeAbsolute(_row, 8, _row + _rowSpan - 1, 8).Merged = true;
                    ws.Cells[_row, 8].Value = group.Key.wDebitAgentCodeIn_Display;
                    // 付款方式
                    ws.Cells.GetSubrangeAbsolute(_row, 9, _row + _rowSpan - 1, 9).Merged = true;
                    ws.Cells[_row, 9].Value = group.Key.wPaymentMethod;
                    // 類別
                    ws.Cells.GetSubrangeAbsolute(_row, 10, _row + _rowSpan - 1, 10).Merged = true;
                    ws.Cells[_row, 10].Value = group.Key.wPurchaseTypeName;
                    // 總成本
                    ws.Cells.GetSubrangeAbsolute(_row, 15, _row + _rowSpan - 1, 15).Merged = true;
                    ws.Cells[_row, 15].Value = group.Sum(item => item.wTotalCost ?? 0).ToString("#,##0.##");
                    // 總值
                    ws.Cells.GetSubrangeAbsolute(_row, 17, _row + _rowSpan - 1, 17).Merged = true;
                    ws.Cells[_row, 17].Value = group.Sum(item => item.wTotalAmt ?? 0).ToString("#,##0.##");
                    // 銷售同事
                    ws.Cells.GetSubrangeAbsolute(_row, 18, _row + _rowSpan - 1, 18).Merged = true;
                    ws.Cells[_row, 18].Value = group.Key.wSaleStaff;
                    // 銷售時間
                    ws.Cells.GetSubrangeAbsolute(_row, 19, _row + _rowSpan - 1, 19).Merged = true;
                    ws.Cells[_row, 19].Value = group.Key.wSaleDateTime?.ToString("yyyy-MM-dd HH:mm:ss");
                    // 銷售狀態
                    ws.Cells.GetSubrangeAbsolute(_row, 20, _row + _rowSpan - 1, 20).Merged = true;
                    ws.Cells[_row, 20].Value = group.Key.wSaleStatus;
                    // 建立日期
                    ws.Cells.GetSubrangeAbsolute(_row, 21, _row + _rowSpan - 1, 21).Merged = true;
                    ws.Cells[_row, 21].Value = group.Key.wCrtDt?.ToString("yyyy-MM-dd HH:mm:ss");
                    // 修改日期
                    ws.Cells.GetSubrangeAbsolute(_row, 22, _row + _rowSpan - 1, 22).Merged = true;
                    ws.Cells[_row, 22].Value = group.Key.wUpdDt?.ToString("yyyy-MM-dd HH:mm:ss");
                    // 狀態
                    ws.Cells.GetSubrangeAbsolute(_row, 23, _row + _rowSpan - 1, 23).Merged = true;
                    ws.Cells[_row, 23].Value = group.Key.wStatus;

                    // 貨品
                    foreach (var item in group) {
                        // 產品名稱
                        ws.Cells[_row, 11].Value = item.wItemName;
                        // 數量
                        ws.Cells[_row, 12].Value = item.wSaledQuantity?.ToString();
                        // 貨幣
                        ws.Cells[_row, 13].Value = item.wCurrency;
                        // 成本
                        ws.Cells[_row, 14].Value = item.wUnitCost?.ToString("#,##0.##");
                        // 單價
                        ws.Cells[_row, 16].Value = item.wUnitPrice?.ToString("#,##0.##");

                        _row++;
                    }
                }
            }
        }
    }
}
