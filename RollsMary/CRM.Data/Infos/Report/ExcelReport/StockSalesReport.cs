using CRM.Data.DataContext.InventoryDataContext;
using GemBox.Spreadsheet;
using System;
using System.IO;

namespace CRM.Data.Infos.Report.ExcelReport {
    internal class StockSalesReport {
        protected string currDirectory;
        protected ExcelFile excel;

        public StockSalesReport() {
            //SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");3.7
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT"); //4.2
            this.currDirectory = AppDomain.CurrentDomain.BaseDirectory;
            this.excel = new ExcelFile();
            this.excel.GroupMethodsAffectedCellsLimit = 50000;
        }

        public byte[] Export(GetRptStockSalesResult[] list, GetRptStockSalesDtlResult[] itemlist, ref string pMsg) {
            string templateXlsx = "StockSalesRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);

            if (excel == null) {
                pMsg = $"The template file{{{templateXlsx}}} doesn't find";
            } else {
                var sheet = excel.Worksheets[0];
                var itemsheet = excel.Worksheets[1];

                var _lstRow = 0;
                var _itemlstRow = 0;

                foreach (var item in list) {
                    _lstRow++;

                    //銷售單號
                    sheet.Cells[_lstRow, 0].Value = item.wRefNo;
                    // 出貨倉庫
                    sheet.Cells[_lstRow, 1].Value = item.wOutWarehouseName;
                    //扣數服務櫃臺
                    sheet.Cells[_lstRow, 2].Value = item.wDebitSerCounterName;
                    //提貨/一般銷售
                    sheet.Cells[_lstRow, 3].Value = item.wSalesType;
                    //提貨戶口
                    sheet.Cells[_lstRow, 4].Value = item.wRecipientAgentCode;
                    //扣數戶口
                    sheet.Cells[_lstRow, 5].Value = item.wDebitAgentCode;
                    //借貨記錄
                    sheet.Cells[_lstRow, 6].Value = item.wIsBorrowGoods;
                    //借貨備註
                    sheet.Cells[_lstRow, 7].Value = item.wRemark;
                    // 付款方式
                    sheet.Cells[_lstRow, 8].Value = item.wPaymentMethodName;
                    //銷售時間
                    sheet.Cells[_lstRow, 9].Value = item.wSalesDt.ToString("yyyy-MM-dd HH:mm:ss");
                    //銷售同事
                    sheet.Cells[_lstRow, 10].Value = item.wSalesmanName;
                    //銷售狀態
                    sheet.Cells[_lstRow, 11].Value = item.wSalesStatusName;
                    //貨幣
                    sheet.Cells[_lstRow, 12].Value = item.wCurrCode;
                    //總成本
                    sheet.Cells[_lstRow, 13].Value = item.wTotalCost.ToString();
                    //總值
                    sheet.Cells[_lstRow, 14].Value = item.wSalesTotalPrice.ToString();
                    //消費額
                    sheet.Cells[_lstRow, 15].Value = item.wExpenseAmount.ToString();
                    //狀態
                    sheet.Cells[_lstRow, 16].Value = item.wStatusName;
                    //建立日期
                    sheet.Cells[_lstRow, 17].Value = item.wCrtDt.ToString("yyyy-MM-dd HH:mm:ss");
                    //修改日期
                    sheet.Cells[_lstRow, 18].Value = item.wUpdDt.ToString("yyyy-MM-dd HH:mm:ss");

                    sheet.Rows[_itemlstRow].Style.WrapText = true;//自動換行
                }

                foreach (var item in itemlist) {
                    _itemlstRow++;

                    //銷售單號
                    itemsheet.Cells[_itemlstRow, 0].Value = item.wRefNo;
                    //類別
                    itemsheet.Cells[_itemlstRow, 1].Value = item.wCategoryName;
                    //產品名稱
                    itemsheet.Cells[_itemlstRow, 2].Value = item.wItemName;
                    //數量
                    itemsheet.Cells[_itemlstRow, 3].Value = item.wQty.ToString();
                    //單價
                    itemsheet.Cells[_itemlstRow, 4].Value = item.wUnitPriceHKD.ToString();
                    //總成本
                    itemsheet.Cells[_itemlstRow, 5].Value = item.wTotalCostHKD.ToString();
                    //總值
                    itemsheet.Cells[_itemlstRow, 6].Value = item.wTotalPriceHKD.ToString();

                    itemsheet.Rows[_itemlstRow].Style.WrapText = true;//自動換行
                }
                return this.ExportExcelStream(excel);
            }
            return null;
        }

        private byte[] ExportExcelStream(ExcelFile excelFile) {
            MemoryStream ms = new MemoryStream();
            excelFile.SaveXlsx(ms);
            return ms.ToArray();
        }
    }
}
