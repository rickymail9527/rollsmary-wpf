using CRM.Data.DataContext.ReportDataContext;
using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public class StockAdjustmentReport : ExcelReport, IExcelReport {
        public StockAdjustmentReport(NameValueCollection valueCollection) : base(valueCollection) {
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
            var _lst = _info.GetRptStockAdjustment(pXMLFilter, pLangCd, ref pMsg);

            if (pMsg == "OK" && _lst?.Length > 0) {
                return this.Export(_lst, ref pMsg);
            }

            return null;
        }

        private byte[] Export(GetRptStockAdjustmentResult[] lst, ref string pMsg) {
            string templateXlsx = "StockAdjustmentRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null)
                pMsg = $"The template file {{{templateXlsx}}} doesn't find.";
            else {
                var ws = excel.Worksheets[0];

                if (lst?.Length > 0) {
                    int _row = 1;

                    foreach (var group in lst.GroupBy(x => new { x.wAdjustDt, x.wWarehouseName, x.wApproval, x.wAdjustmentRemark, x.wAdjustmentStatus, x.wCrtDt, x.wUpdDt, x.wStatus }).OrderByDescending(x => x.Key.wCrtDt)) {
                        // 調整時間
                        ws.Cells[_row, 0].Value = group.Key.wAdjustDt?.ToString("yyyy-MM-dd HH:mm:ss");
                        ws.Cells[_row, 0].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Cells[_row, 0].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells.GetSubrangeAbsolute(_row, 0, _row + group.Count() - 1, 0).Merged = true;
                        // 倉庫
                        ws.Cells[_row, 1].Value = group.Key.wWarehouseName;
                        ws.Cells[_row, 1].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Cells[_row, 1].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells.GetSubrangeAbsolute(_row, 1, _row + group.Count() - 1, 1).Merged = true;
                        // 成本
                        ws.Cells[_row, 11].Value = group.Sum(item => item.wQuantity * item.wUnitCost);
                        ws.Cells[_row, 11].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Cells[_row, 11].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells.GetSubrangeAbsolute(_row, 11, _row + group.Count() - 1, 11).Merged = true;
                        // 批核人
                        ws.Cells[_row, 12].Value = group.Key.wApproval;
                        ws.Cells[_row, 12].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Cells[_row, 12].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells.GetSubrangeAbsolute(_row, 12, _row + group.Count() - 1, 12).Merged = true;
                        // 備註
                        ws.Cells[_row, 13].Value = group.Key.wAdjustmentRemark;
                        ws.Cells[_row, 13].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Cells[_row, 13].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells.GetSubrangeAbsolute(_row, 13, _row + group.Count() - 1, 13).Merged = true;
                        // 調整狀態
                        ws.Cells[_row, 14].Value = group.Key.wAdjustmentStatus;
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
                        ws.Cells[_row, 17].Value = group.Key.wStatus;
                        ws.Cells[_row, 17].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        ws.Cells[_row, 17].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        ws.Cells.GetSubrangeAbsolute(_row, 17, _row + group.Count() - 1, 17).Merged = true;

                        foreach (var item in group) {
                            // 訂貨戶口
                            ws.Cells[_row, 2].Value = item.wOrderAgentCodeIn_Display;
                            // 批次號碼
                            ws.Cells[_row, 3].Value = item.wLotNo;
                            // 類型
                            ws.Cells[_row, 4].Value = item.wPurchaseType;
                            // 類別
                            ws.Cells[_row, 5].Value = item.wItemType;
                            // 產品名稱
                            ws.Cells[_row, 6].Value = item.wItemName;
                            // 有效期
                            ws.Cells[_row, 7].Value = item.wValidDate?.ToString("yyyy-MM-dd");
                            // 數量
                            ws.Cells[_row, 8].Value = item.wQuantity;
                            // 貨幣
                            ws.Cells[_row, 9].Value = item.wCurrency;
                            // 每件成本
                            ws.Cells[_row, 10].Value = item.wUnitCost;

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
