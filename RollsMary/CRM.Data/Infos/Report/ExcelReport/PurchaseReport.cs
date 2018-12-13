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

                        foreach (var item in group.OrderBy(item => item.wPurchaseDtlRid)) {
                            // 採購單Rowid(ePurchase.RowID)
                            ws.Cells[_row, 0].Value = item.wPurchaseDtlRid?.ToString();
                            // 客人訂貨
                            ws.Cells[_row, 2].Value = item.wIsCustomerOrder;
                            // 訂貨戶口
                            ws.Cells[_row, 3].Value = item.wOrderAgentCodeIn_Display;
                            // 送客戶口
                            ws.Cells[_row, 4].Value = item.wGustAgentCodeIn_Display;
                            // 供應商
                            ws.Cells[_row, 5].Value = item.wVendorName;
                            // 采购種類
                            ws.Cells[_row, 6].Value = item.wPurchaseType;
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

                return ExportExcelStream(excel);
            }

            return null;
        }
    }
}
