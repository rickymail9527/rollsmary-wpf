using CRM.Data.DataContext.ReportDataContext;
using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public class PurchaseReport : ExcelReport, IExcelReport {
        public PurchaseReport(NameValueCollection valueCollection) : base(valueCollection) {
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
            var _lst = _info.GetRptPurchase(pXMLFilter, pLangCd, ref pMsg);

            if (pMsg == "OK" && _lst?.Length > 0) {
                return this.Export(_lst, ref pMsg);
            }

            return null;
        }

        private byte[] Export(GetRptPurchaseResult[] lst, ref string pMsg) {
            string templateXlsx = "PurchaseRpt.xlsx";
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

                return ExportExcelStream(excel);
            }

            return null;
        }

        private void WriteExcel_Normal(ExcelWorksheet sheet, GetRptPurchaseResult[] lst) {
            if (lst?.Length > 0) {
                int _row = 1;
                var ws = sheet;

                foreach (var item in lst.OrderByDescending(item => item.wCrtDt)) {
                    // 採購單Rowid(ePurchaseDtl.RowID)
                    ws.Cells[_row, 0].Value = item.wPurchaseDtlRid?.ToString();
                    // 批次號碼
                    ws.Cells[_row, 1].Value = item.wLotNo;
                    // 客人訂貨
                    ws.Cells[_row, 2].Value = item.wIsCustomerOrder;
                    // 訂貨戶口
                    ws.Cells[_row, 3].Value = item.wOrderAgentCodeIn_Display;
                    // 送客戶口
                    ws.Cells[_row, 4].Value = item.wGustAgentCodeIn_Display;
                    // 供應商
                    ws.Cells[_row, 5].Value = item.wVendorName;
                    // 采购種類
                    ws.Cells[_row, 6].Value = item.wPurchaseTypeName;
                    // 货品類型
                    ws.Cells[_row, 7].Value = item.wItemType;
                    // 產品名稱
                    ws.Cells[_row, 8].Value = item.wItemName;
                    // 有效期
                    ws.Cells[_row, 9].Value = item.wValidDate?.ToString("yyyy-MM-dd");
                    // 數量
                    ws.Cells[_row, 10].Value = item.wQuantity;
                    // 貨幣
                    ws.Cells[_row, 11].Value = item.wCurrency;
                    // 每件成本
                    ws.Cells[_row, 12].Value = item.wUnitCost;
                    // 總成本
                    ws.Cells[_row, 13].Value = item.wTotalCost;
                    // 採購狀態
                    ws.Cells[_row, 14].Value = item.wPurchaseStatus;
                    // 收貨日期
                    ws.Cells[_row, 15].Value = item.wReceiptDate?.ToString("yyyy-MM-dd");
                    // 落單服務櫃台
                    ws.Cells[_row, 16].Value = item.wPurchaseCounter;
                    // 入貨倉庫
                    ws.Cells[_row, 17].Value = item.wWarehouseName;
                    // 現存倉庫
                    ws.Cells[_row, 18].Value = item.wStoreWarehouse;
                    // 存放位置
                    ws.Cells[_row, 19].Value = item.wStoreLocation;
                    // 到期日
                    ws.Cells[_row, 20].Value = item.wMaturityDate?.ToString("yyyy-MM-dd");
                    // 存貨狀態
                    ws.Cells[_row, 21].Value = item.wStockStatus;
                    // 通知狀態
                    ws.Cells[_row, 22].Value = item.wNoticeRecord;
                    // 備註
                    ws.Cells[_row, 23].Value = item.wPurchaseRemark;
                    // 處理備註
                    ws.Cells[_row, 24].Value = item.wPurchaseDtlRemark;
                    // 貨品狀態
                    ws.Cells[_row, 25].Value = item.wItemStatus;
                    // 未到貨
                    ws.Cells[_row, 26].Value = item.wBalanceQuantity;
                    // 在庫
                    ws.Cells[_row, 27].Value = item.wStockQuantity;
                    // 已調整
                    ws.Cells[_row, 28].Value = item.wAjustQuantity;
                    // 已銷售
                    ws.Cells[_row, 29].Value = item.wSaledQuantity;
                    // 建立日期
                    ws.Cells[_row, 30].Value = item.wCrtDt?.ToString("yyyy-MM-dd HH:mm:ss");
                    // 修改日期
                    ws.Cells[_row, 31].Value = item.wUpdDt?.ToString("yyyy-MM-dd HH:mm:ss");
                    // 狀態
                    ws.Cells[_row, 32].Value = item.wStatus;

                    _row++;
                }
            }
        }

        private void WriteExcel_BTM(ExcelWorksheet sheet, GetRptPurchaseResult[] lst) {
            if (lst?.Length > 0) {
                int _row = 1;
                int _rowSpan = 1;
                var ws = sheet;

                var _groupLst = lst.OrderByDescending(item => item.wCrtDt).GroupBy(item => new {
                    item.wLotNo,
                    item.wIsCustomerOrder,
                    item.wOrderAgentCodeIn_Display,
                    item.wGustAgentCodeIn_Display,
                    item.wVendorName,
                    item.wPurchaseTypeName,
                    item.wReceiptDate,
                    item.wPurchaseCounter,
                    item.wWarehouseName,
                    item.wStoreWarehouse,
                    item.wStoreLocation,
                    item.wMaturityDate,
                    item.wStockStatus,
                    item.wNoticeRecord,
                    item.wPurchaseRemark
                });
                foreach (var group in _groupLst) {
                    _rowSpan = group.Count();

                    // 批次號碼
                    ws.Cells.GetSubrangeAbsolute(_row, 1, _row + _rowSpan - 1, 1).Merged = true;
                    ws.Cells[_row, 1].Value = group.Key.wLotNo;
                    // 客人訂貨
                    ws.Cells.GetSubrangeAbsolute(_row, 2, _row + _rowSpan - 1, 2).Merged = true;
                    ws.Cells[_row, 2].Value = group.Key.wIsCustomerOrder;
                    // 訂貨戶口
                    ws.Cells.GetSubrangeAbsolute(_row, 3, _row + _rowSpan - 1, 3).Merged = true;
                    ws.Cells[_row, 3].Value = group.Key.wOrderAgentCodeIn_Display;
                    // 送客戶口
                    ws.Cells.GetSubrangeAbsolute(_row, 4, _row + _rowSpan - 1, 4).Merged = true;
                    ws.Cells[_row, 4].Value = group.Key.wGustAgentCodeIn_Display;
                    // 供應商
                    ws.Cells.GetSubrangeAbsolute(_row, 5, _row + _rowSpan - 1, 5).Merged = true;
                    ws.Cells[_row, 5].Value = group.Key.wVendorName;
                    // 采购種類
                    ws.Cells.GetSubrangeAbsolute(_row, 6, _row + _rowSpan - 1, 6).Merged = true;
                    ws.Cells[_row, 6].Value = group.Key.wPurchaseTypeName;
                    // 總成本
                    ws.Cells.GetSubrangeAbsolute(_row, 13, _row + _rowSpan - 1, 13).Merged = true;
                    ws.Cells[_row, 13].Value = group.Sum(item => item.wTotalCost ?? 0);
                    // 收貨日期
                    ws.Cells.GetSubrangeAbsolute(_row, 15, _row + _rowSpan - 1, 15).Merged = true;
                    ws.Cells[_row, 15].Value = group.Key.wReceiptDate?.ToString("yyyy-MM-dd");
                    // 落單服務櫃台
                    ws.Cells.GetSubrangeAbsolute(_row, 16, _row + _rowSpan - 1, 16).Merged = true;
                    ws.Cells[_row, 16].Value = group.Key.wPurchaseCounter;
                    // 入貨倉庫
                    ws.Cells.GetSubrangeAbsolute(_row, 17, _row + _rowSpan - 1, 17).Merged = true;
                    ws.Cells[_row, 17].Value = group.Key.wWarehouseName;
                    // 現存倉庫
                    ws.Cells.GetSubrangeAbsolute(_row, 18, _row + _rowSpan - 1, 18).Merged = true;
                    ws.Cells[_row, 18].Value = group.Key.wStoreWarehouse;
                    // 存放位置
                    ws.Cells.GetSubrangeAbsolute(_row, 19, _row + _rowSpan - 1, 19).Merged = true;
                    ws.Cells[_row, 19].Value = group.Key.wStoreLocation;
                    // 到期日
                    ws.Cells.GetSubrangeAbsolute(_row, 20, _row + _rowSpan - 1, 20).Merged = true;
                    ws.Cells[_row, 20].Value = group.Key.wMaturityDate?.ToString("yyyy-MM-dd");
                    // 存貨狀態
                    ws.Cells.GetSubrangeAbsolute(_row, 21, _row + _rowSpan - 1, 21).Merged = true;
                    ws.Cells[_row, 21].Value = group.Key.wStockStatus;
                    // 通知狀態
                    ws.Cells.GetSubrangeAbsolute(_row, 22, _row + _rowSpan - 1, 22).Merged = true;
                    ws.Cells[_row, 22].Value = group.Key.wNoticeRecord;
                    // 備註
                    ws.Cells.GetSubrangeAbsolute(_row, 23, _row + _rowSpan - 1, 23).Merged = true;
                    ws.Cells[_row, 23].Value = group.Key.wPurchaseRemark;

                    // 貨品
                    foreach (var item in group) {
                        // 採購單Rowid(ePurchaseDtl.RowID)
                        ws.Cells[_row, 0].Value = item.wPurchaseDtlRid?.ToString();
                        // 货品類型
                        ws.Cells[_row, 7].Value = item.wItemType;
                        // 產品名稱
                        ws.Cells[_row, 8].Value = item.wItemName;
                        // 有效期
                        ws.Cells[_row, 9].Value = item.wValidDate?.ToString("yyyy-MM-dd");
                        // 數量
                        ws.Cells[_row, 10].Value = item.wQuantity;
                        // 貨幣
                        ws.Cells[_row, 11].Value = item.wCurrency;
                        // 每件成本
                        ws.Cells[_row, 12].Value = item.wUnitCost;
                        // 採購狀態
                        ws.Cells[_row, 14].Value = item.wPurchaseStatus;
                        // 處理備註
                        ws.Cells[_row, 24].Value = item.wPurchaseDtlRemark;
                        // 貨品狀態
                        ws.Cells[_row, 25].Value = item.wItemStatus;
                        // 未到貨
                        ws.Cells[_row, 26].Value = item.wBalanceQuantity;
                        // 在庫
                        ws.Cells[_row, 27].Value = item.wStockQuantity;
                        // 已調整
                        ws.Cells[_row, 28].Value = item.wAjustQuantity;
                        // 已銷售
                        ws.Cells[_row, 29].Value = item.wSaledQuantity;
                        // 建立日期
                        ws.Cells[_row, 30].Value = item.wCrtDt?.ToString("yyyy-MM-dd HH:mm:ss");
                        // 修改日期
                        ws.Cells[_row, 31].Value = item.wUpdDt?.ToString("yyyy-MM-dd HH:mm:ss");
                        // 狀態
                        ws.Cells[_row, 32].Value = item.wStatus;

                        _row++;
                    }
                }
            }
        }
    }
}
