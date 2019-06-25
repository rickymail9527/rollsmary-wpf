using CRM.Data.DataContext.ReportDataContext;
using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public class StockMovementReport : ExcelReport, IExcelReport {
        public StockMovementReport(NameValueCollection valueCollection) : base(valueCollection) {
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
            var _lst = _info.GetRptStockMovement(pXMLFilter, pLangCd, ref pMsg);

            if (pMsg == "OK" && _lst?.Length > 0) {
                return this.Export(_lst, ref pMsg);
            }

            return null;
        }

        private byte[] Export(GetRptStockMovementResult[] lst, ref string pMsg) {
            string templateXlsx = "StockMovementRpt.xlsx";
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

        private void WriteExcel_Normal(ExcelWorksheet sheet, GetRptStockMovementResult[] lst) {
            if (lst?.Length > 0) {
                int _row = 1;
                var ws = sheet;

                foreach (var item in lst.OrderByDescending(item => item.wCrtDt)) {
                    // Rowid
                    ws.Cells[_row, 0].Value = item.wStockMovementItemRid?.ToString();
                    // 出貨倉庫
                    ws.Cells[_row, 1].Value = item.wOutWarehouseName;
                    // 入貨倉庫
                    ws.Cells[_row, 2].Value = item.wInWarehouseName;
                    // 訂貨戶口
                    ws.Cells[_row, 3].Value = item.wAgentCode_Display;
                    // 批次號碼
                    ws.Cells[_row, 4].Value = item.wLotNo;
                    // 批量號
                    ws.Cells[_row, 5].Value = item.wBatchNo;
                    // 類型
                    ws.Cells[_row, 6].Value = item.wPurchaseTypeName;
                    // 類別
                    ws.Cells[_row, 7].Value = item.wCategoryName;
                    // 產品名稱
                    ws.Cells[_row, 8].Value = item.wItemName;
                    // 有效期
                    ws.Cells[_row, 9].Value = item.wValidDate?.ToString("yyyy-MM-dd");
                    // 數量
                    ws.Cells[_row, 10].Value = item.wQty;
                    // 貨幣
                    ws.Cells[_row, 11].Value = item.wCurrCode;
                    // 每件成本
                    ws.Cells[_row, 12].Value = item.wUnitCostHKD;
                    // 成本
                    ws.Cells[_row, 13].Value = item.wQty * item.wUnitCostHKD;
                    // 備註
                    ws.Cells[_row, 14].Value = item.wRemarks;
                    // 轉倉狀態
                    ws.Cells[_row, 15].Value = item.wMovementStatusName;
                    // 建立日期
                    ws.Cells[_row, 16].Value = item.wCrtDt?.ToString("yyyy-MM-dd HH:mm:ss");
                    // 修改日期
                    ws.Cells[_row, 17].Value = item.wUpdDt?.ToString("yyyy-MM-dd HH:mm:ss");
                    // 狀態
                    ws.Cells[_row, 18].Value = item.wStatusName;

                    _row++;
                }
            }
        }

        private void WriteExcel_BTM(ExcelWorksheet sheet, GetRptStockMovementResult[] lst) {
            if (lst?.Length > 0) {
                int _row = 1;
                int _rowSpan = 1;
                var ws = sheet;

                var _groupLst = lst.GroupBy(item => new {
                    item.wOutWarehouseName,
                    item.wInWarehouseName,
                    item.wAgentCode_Display,
                    item.wLotNo,
                    item.wPurchaseTypeName,
                    item.wRemarks,
                    item.wMovementStatusName,
                    item.wCrtDt,
                    item.wUpdDt,
                    item.wStatusName
                });
                foreach (var group in _groupLst.OrderByDescending(group => group.Key.wCrtDt)) {
                    _rowSpan = group.Count();

                    // 出貨倉庫
                    ws.Cells.GetSubrangeAbsolute(_row, 1, _row + _rowSpan - 1, 1).Merged = true;
                    ws.Cells[_row, 1].Value = group.Key.wOutWarehouseName;
                    // 入貨倉庫
                    ws.Cells.GetSubrangeAbsolute(_row, 2, _row + _rowSpan - 1, 2).Merged = true;
                    ws.Cells[_row, 2].Value = group.Key.wInWarehouseName;
                    // 訂貨戶口
                    ws.Cells.GetSubrangeAbsolute(_row, 3, _row + _rowSpan - 1, 3).Merged = true;
                    ws.Cells[_row, 3].Value = group.Key.wAgentCode_Display;
                    // 批次號碼
                    ws.Cells.GetSubrangeAbsolute(_row, 4, _row + _rowSpan - 1, 4).Merged = true;
                    ws.Cells[_row, 4].Value = group.Key.wLotNo;
                    // 採購類型
                    ws.Cells.GetSubrangeAbsolute(_row, 6, _row + _rowSpan - 1, 6).Merged = true;
                    ws.Cells[_row, 6].Value = group.Key.wPurchaseTypeName;
                    // 備註
                    ws.Cells.GetSubrangeAbsolute(_row, 14, _row + _rowSpan - 1, 14).Merged = true;
                    ws.Cells[_row, 14].Value = group.Key.wRemarks;
                    // 轉倉狀態
                    ws.Cells.GetSubrangeAbsolute(_row, 15, _row + _rowSpan - 1, 15).Merged = true;
                    ws.Cells[_row, 15].Value = group.Key.wMovementStatusName;
                    // 建立日期
                    ws.Cells.GetSubrangeAbsolute(_row, 16, _row + _rowSpan - 1, 16).Merged = true;
                    ws.Cells[_row, 16].Value = group.Key.wCrtDt?.ToString("yyyy-MM-dd HH:mm:ss");
                    // 修改日期
                    ws.Cells.GetSubrangeAbsolute(_row, 17, _row + _rowSpan - 1, 17).Merged = true;
                    ws.Cells[_row, 17].Value = group.Key.wUpdDt?.ToString("yyyy-MM-dd HH:mm:ss");
                    // 狀態
                    ws.Cells.GetSubrangeAbsolute(_row, 18, _row + _rowSpan - 1, 18).Merged = true;
                    ws.Cells[_row, 18].Value = group.Key.wStatusName;

                    // 貨品
                    foreach (var item in group) {
                        // Rowid
                        ws.Cells[_row, 0].Value = item.wStockMovementItemRid?.ToString();
                        // 批量號
                        ws.Cells[_row, 5].Value = item.wBatchNo;
                        // 類別
                        ws.Cells[_row, 7].Value = item.wCategoryName;
                        // 產品名稱
                        ws.Cells[_row, 8].Value = item.wItemName;
                        // 有效期
                        ws.Cells[_row, 9].Value = item.wValidDate?.ToString("yyyy-MM-dd");
                        // 數量
                        ws.Cells[_row, 10].Value = item.wQty;
                        // 貨幣
                        ws.Cells[_row, 11].Value = item.wCurrCode;
                        // 每件成本
                        ws.Cells[_row, 12].Value = item.wUnitCostHKD;
                        // 成本
                        ws.Cells[_row, 13].Value = item.wQty * item.wUnitCostHKD;

                        _row++;
                    }
                }
            }
        }
    }
}
