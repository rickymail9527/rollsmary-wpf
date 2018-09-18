using CRM.Data.DataContext.InventoryDataContext;
using GemBox.Spreadsheet;
using System;
using System.IO;

namespace CRM.Data.Infos.Report.ExcelReport {
    internal class PurchaseReport {
        protected string currDirectory;
        protected ExcelFile excel;

        public PurchaseReport() {
            //SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");3.7
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT"); //4.2
            this.currDirectory = AppDomain.CurrentDomain.BaseDirectory;
            this.excel = new ExcelFile();
            this.excel.GroupMethodsAffectedCellsLimit = 500000;
        }

        public byte[] Export(GetRptPurchaseResult[] list, GetRptPurchaseDtlResult[] itemList, ref string msg) {
            string templateXlsx = "PurchaseRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null) {
                msg = $"The template file{{{templateXlsx}}} doesn't find.";
            } else {
                var sheet = excel.Worksheets[0];
                var itemsheet = excel.Worksheets[1];

                var _lstRow = 0;
                var _itemlstRow = 0;

                foreach (var item in list) {
                    _lstRow++;

                    //採購單RowID
                    sheet.Cells[_lstRow, 0].Value = item.RowID.ToString();
                    //批次號碼
                    sheet.Cells[_lstRow, 1].Value = item.wLotNo;
                    //批量號碼
                    sheet.Cells[_lstRow, 2].Value = item.wBatchNo;
                    //供應商
                    sheet.Cells[_lstRow, 3].Value = item.wVendorName;
                    //客人訂貨
                    sheet.Cells[_lstRow, 4].Value = item.wIsAgent;
                    //訂貨戶口
                    sheet.Cells[_lstRow, 5].Value = item.wAgentName;
                    //送客戶口
                    sheet.Cells[_lstRow, 6].Value = item.GusetName;
                    //入貨倉庫
                    sheet.Cells[_lstRow, 7].Value = item.wWarehouseName;
                    //貨幣
                    sheet.Cells[_lstRow, 8].Value = item.wCurrCode;
                    //成本
                    sheet.Cells[_lstRow, 9].Value = item.wCost.ToString();
                    //類型
                    sheet.Cells[_lstRow, 10].Value = item.wTitle;
                    //採購狀態
                    sheet.Cells[_lstRow, 11].Value = item.wPurchaseStatus;
                    //狀態
                    sheet.Cells[_lstRow, 12].Value = item.wStatus;
                    //建立日期
                    sheet.Cells[_lstRow, 13].Value = item.wCrtDt.ToString("yyyy-MM-dd HH:mm:ss");
                    //修改日期
                    sheet.Cells[_lstRow, 14].Value = item.wUpdDt.ToString("yyyy-MM-dd HH:mm:ss");
                    //存貨狀態
                    sheet.Cells[_lstRow, 15].Value = item.wStockStatus;
                    //到期日
                    sheet.Cells[_lstRow, 16].Value = item.wMaturityDate?.ToString("yyyy-MM-dd");
                    //存放位置
                    sheet.Cells[_lstRow, 17].Value = item.wStoreLocation;
                    //通知記錄
                    sheet.Cells[_lstRow, 18].Value = item.wNoticeRecord;
                    //備註
                    sheet.Cells[_lstRow, 19].Value = item.wRemarks;

                    sheet.Rows[_lstRow].Style.WrapText = true;//自動換行
                }

                foreach (var item in itemList) {
                    _itemlstRow++;

                    //採購單RowID
                    itemsheet.Cells[_itemlstRow, 0].Value = item.RowId.ToString();
                    //類別
                    itemsheet.Cells[_itemlstRow, 1].Value = item.wCategoryName;
                    //產品名稱
                    itemsheet.Cells[_itemlstRow, 2].Value = item.wItemName;
                    //成本
                    itemsheet.Cells[_itemlstRow, 3].Value = item.wUnitCost.ToString();
                    // 數量
                    itemsheet.Cells[_itemlstRow, 4].Value = item.wQty.ToString();
                    //總成本
                    itemsheet.Cells[_itemlstRow, 5].Value = item.wCost?.ToString();
                    //有效期
                    itemsheet.Cells[_itemlstRow, 6].Value = item.wValidDate?.ToString("yyyy-MM-dd");
                    // 處理狀態
                    itemsheet.Cells[_itemlstRow, 7].Value = item.wHandleStatusName;
                    // 處理備註
                    itemsheet.Cells[_itemlstRow, 8].Value = item.wHandleRemark;
                    //狀態
                    itemsheet.Cells[_itemlstRow, 9].Value = item.wStatusName;

                    sheet.Rows[_itemlstRow].Style.WrapText = true;//自動換行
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
