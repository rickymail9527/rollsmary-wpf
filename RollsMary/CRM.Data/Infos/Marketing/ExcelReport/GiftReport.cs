using CRM.Data.DataContext.MarketingDataContext;
using GemBox.Spreadsheet;
using System;
using System.IO;

namespace CRM.Data.Infos.Marketing {
    internal class GiftReport {
        protected string currDirectory;
        protected ExcelFile excel;

        public GiftReport() {
            //SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");3.7
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT"); //4.2
            this.currDirectory = AppDomain.CurrentDomain.BaseDirectory;
            this.excel = new ExcelFile();
            this.excel.GroupMethodsAffectedCellsLimit = 50000;
        }

        public byte[] Export(GetRptGiftResult[] list, ref string msg) {
            string templateXlsx = "GiftRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null)
                msg = $"The template file {{{templateXlsx}}} doesn't find.";
            else {
                var sheet = excel.Worksheets[0];
                sheet.Cells["B2"].Value = DateTime.Now.ToString("yyyy/MM/dd HH:mm:ss");

                var ws = excel.Worksheets[0];

                var row = 2;
                foreach (var item in list) {
                    row++;

                    //服務櫃檯
                    ws.Cells[row, 0].Value = item.wDebitCounterName;
                    //日期
                    ws.Cells[row, 1].Value = item.wDate.ToString("yyyy/MM/dd HH:mm:ss");
                    //戶口
                    ws.Cells[row, 2].Value = item.wAgentCode_Display;
                    //部門
                    ws.Cells[row, 3].Value = item.wReqDeptName;
                    //員工名稱
                    ws.Cells[row, 4].Value = item.wStaffName;
                    //收禮人
                    ws.Cells[row, 5].Value = item.wRecipient;
                    //類型
                    ws.Cells[row, 6].Value = item.wTypeName;
                    //副類型
                    ws.Cells[row, 7].Value = item.wSubTypeName;
                    //貨幣
                    ws.Cells[row, 8].Value = item.wCurrCode;
                    //金額
                    ws.Cells[row, 9].Value = item.wAmount;
                    //成本
                    ws.Cells[row, 10].Value = item.wCost;
                    //送客原因
                    ws.Cells[row, 11].Value = item.wReasonName;
                    //活動代碼
                    ws.Cells[row, 12].Value = item.wEventCodeName;
                    //已接收
                    ws.Cells[row, 13].Value = item.wIsReceived;
                    //狀態
                    ws.Cells[row, 14].Value = item.wStatus;
                    //備註
                    ws.Cells[row, 15].Value = item.wRemark;
                    //更新時間
                    ws.Cells[row, 16].Value = item.wUpdDt.ToString("yyyy/MM/dd HH:mm:ss");
                    //經手人
                    ws.Cells[row, 17].Value = item.wUpdByName;


                    ws.Rows[row].Style.WrapText = true; // 自動換行
                }

                return ExportExcelStream(excel);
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
