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
                var ws = excel.Worksheets[0];

                if (lst?.Length > 0) {
                    int _row = 1;

                    foreach (var group in lst.GroupBy(x => new { x.wOutWarehouseName, x.wInWarehouseName, x.wRemarks, x.wMovementStatusName, x.wCrtDt, x.wUpdDt, x.wStatusName }).OrderByDescending(x => x.Key.wCrtDt)) {

                        // 出貨倉庫
                        ws.Cells[_row, 0].Value = group.Key.wOutWarehouseName;
                        ws.Cells[_row, 0].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Cells[_row, 0].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells.GetSubrangeAbsolute(_row, 0, _row + group.Count() - 1, 0).Merged = true;

                        // 入貨倉庫
                        ws.Cells[_row, 1].Value = group.Key.wInWarehouseName;
                        ws.Cells[_row, 1].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Cells[_row, 1].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells.GetSubrangeAbsolute(_row, 1, _row + group.Count() - 1, 1).Merged = true;

                        // 備註
                        ws.Cells[_row, 13].Value = group.Key.wRemarks;
                        ws.Cells[_row, 13].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Cells[_row, 13].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells.GetSubrangeAbsolute(_row, 13, _row + group.Count() - 1, 13).Merged = true;

                        // 轉倉狀態
                        ws.Cells[_row, 14].Value = group.Key.wMovementStatusName;
                        ws.Cells[_row, 14].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Cells[_row, 14].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells.GetSubrangeAbsolute(_row, 14, _row + group.Count() - 1, 14).Merged = true;

                        // 建立日期
                        ws.Cells[_row, 15].Value = group.Key.wCrtDt?.ToString("yyyy-MM-dd HH:mm:ss");
                        ws.Cells[_row, 15].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Cells[_row, 15].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells.GetSubrangeAbsolute(_row, 15, _row + group.Count() - 1, 15).Merged = true;

                        // 修改日期
                        ws.Cells[_row, 16].Value = group.Key.wUpdDt?.ToString("yyyy-MM-dd HH:mm:ss");
                        ws.Cells[_row, 16].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Cells[_row, 16].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells.GetSubrangeAbsolute(_row, 16, _row + group.Count() - 1, 16).Merged = true;

                        // 狀態
                        ws.Cells[_row, 17].Value = group.Key.wStatusName;
                        ws.Cells[_row, 17].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Cells[_row, 17].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells.GetSubrangeAbsolute(_row, 17, _row + group.Count() - 1, 17).Merged = true;

                        foreach (var item in group) {
                            // 訂貨戶口
                            ws.Cells[_row, 2].Value = item.wAgentCode_Display;
                            // 批次號碼
                            ws.Cells[_row, 3].Value = item.wLotNo;
                            // 批量號
                            ws.Cells[_row, 4].Value = item.wBatchNo;
                            // 類型
                            ws.Cells[_row, 5].Value = item.wTypeName;
                            // 類別
                            ws.Cells[_row, 6].Value = item.wCategoryName;
                            // 產品名稱
                            ws.Cells[_row, 7].Value = item.wItemName;
                            // 有效期
                            ws.Cells[_row, 8].Value = item.wValidDate?.ToString("yyyy-MM-dd");
                            // 數量
                            ws.Cells[_row, 9].Value = item.wQty;
                            // 貨幣
                            ws.Cells[_row, 10].Value = item.wCurrCode;
                            // 每件成本
                            ws.Cells[_row, 11].Value = item.wUnitCostHKD;
                            // 成本
                            ws.Cells[_row, 12].Value = item.wQty * item.wUnitCostHKD;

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
