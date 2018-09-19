using CRM.Data.DataContext.ReportDataContext;
using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;
using System.IO;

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
            var _saleLst = _info.GetRptStockSales(pXMLFilter, pLangCd, ref pMsg);

            if (pMsg == "OK" && _saleLst?.Length > 0) {
                var _saleDtlLst = _info.GetRptStockSalesDtl(pXMLFilter, pLangCd, ref pMsg);
                if (pMsg == "OK")
                    return this.Export(_saleLst, _saleDtlLst, ref pMsg);
            }

            return null;
        }

        private byte[] Export(GetRptStockSalesResult[] pSaleLst, GetRptStockSalesDtlResult[] pSaleDtlLst, ref string pMsg) {
            string templateXlsx = "StockSalesRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null) {
                pMsg = $"The template file {{{templateXlsx}}} doesn't find.";
            } else {
                this.WriteExcel(excel.Worksheets[0], pSaleLst);
                this.WriteExcel(excel.Worksheets[1], pSaleDtlLst);

                return this.ExportExcelStream(excel);
            }
            return null;
        }

        private void WriteExcel(ExcelWorksheet sheet, GetRptStockSalesResult[] lst) {
            if (lst?.Length > 0) {
                var _row = 0;
                var _ws = sheet;

                foreach (var item in lst) {
                    _row++;

                    //銷售單號
                    _ws.Cells[_row, 0].Value = item.wRefNo;
                    // 出貨倉庫
                    _ws.Cells[_row, 1].Value = item.wOutWarehouseName;
                    //扣數服務櫃臺
                    _ws.Cells[_row, 2].Value = item.wDebitSerCounterName;
                    //提貨/一般銷售
                    _ws.Cells[_row, 3].Value = item.wSalesType;
                    //提貨戶口
                    _ws.Cells[_row, 4].Value = item.wRecipientAgentCode;
                    //扣數戶口
                    _ws.Cells[_row, 5].Value = item.wDebitAgentCode;
                    //借貨記錄
                    _ws.Cells[_row, 6].Value = item.wIsBorrowGoods;
                    //借貨備註
                    _ws.Cells[_row, 7].Value = item.wRemark;
                    // 付款方式
                    _ws.Cells[_row, 8].Value = item.wPaymentMethodName;
                    //銷售時間
                    _ws.Cells[_row, 9].Value = item.wSalesDt.ToString("yyyy-MM-dd HH:mm:ss");
                    //銷售同事
                    _ws.Cells[_row, 10].Value = item.wSalesmanName;
                    //銷售狀態
                    _ws.Cells[_row, 11].Value = item.wSalesStatusName;
                    //貨幣
                    _ws.Cells[_row, 12].Value = item.wCurrCode;
                    //總成本
                    _ws.Cells[_row, 13].Value = item.wTotalCost.ToString();
                    //總值
                    _ws.Cells[_row, 14].Value = item.wSalesTotalPrice.ToString();
                    //消費額
                    _ws.Cells[_row, 15].Value = item.wExpenseAmount.ToString();
                    //狀態
                    _ws.Cells[_row, 16].Value = item.wStatusName;
                    //建立日期
                    _ws.Cells[_row, 17].Value = item.wCrtDt.ToString("yyyy-MM-dd HH:mm:ss");
                    //修改日期
                    _ws.Cells[_row, 18].Value = item.wUpdDt.ToString("yyyy-MM-dd HH:mm:ss");

                    _ws.Rows[_row].Style.WrapText = true;//自動換行
                }
            }
        }

        private void WriteExcel(ExcelWorksheet sheet, GetRptStockSalesDtlResult[] lst) {
            if (lst?.Length > 0) {
                var _row = 0;
                var _ws = sheet;

                foreach (var item in lst) {
                    _row++;

                    //銷售單號
                    _ws.Cells[_row, 0].Value = item.wRefNo;
                    //類別
                    _ws.Cells[_row, 1].Value = item.wCategoryName;
                    //產品名稱
                    _ws.Cells[_row, 2].Value = item.wItemName;
                    //數量
                    _ws.Cells[_row, 3].Value = item.wQty.ToString();
                    //單價
                    _ws.Cells[_row, 4].Value = item.wUnitPriceHKD.ToString();
                    //總成本
                    _ws.Cells[_row, 5].Value = item.wTotalCostHKD.ToString();
                    //總值
                    _ws.Cells[_row, 6].Value = item.wTotalPriceHKD.ToString();

                    _ws.Rows[_row].Style.WrapText = true;//自動換行
                }
            }
        }
    }
}
