using CRM.Data.DataContext.MasterDataContext;
using GemBox.Spreadsheet;
using System;
using System.IO;

namespace CRM.Data.Infos.Master {
    internal class TaskSheetReport {
        protected string currDirectory;
        protected ExcelFile excel;

        public TaskSheetReport() {
            //SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");3.7
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT"); //4.2
            this.currDirectory = AppDomain.CurrentDomain.BaseDirectory;
            this.excel = new ExcelFile();
            this.excel.GroupMethodsAffectedCellsLimit = 50000;
        }

        public byte[] Export(GetRptTaskSheetResult[] list, ref string msg) {
            string templateXlsx = "TaskSheetRpt.xlsx";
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

                    //工作日誌編號
                    ws.Cells[row, 0].Value = item.wRefNo.ToString();
                    //日期
                    ws.Cells[row, 1].Value = item.wDate.ToString("yyyy-MM-dd");
                    //服務櫃檯
                    ws.Cells[row, 2].Value = item.wServiceCounter;
                    //部門
                    ws.Cells[row, 3].Value = item.wDepartment;
                    //員工名稱
                    ws.Cells[row, 4].Value = item.wUsrName;
                    //员工號碼
                    ws.Cells[row, 5].Value = item.wUsrNo;
                    //戶口號碼
                    ws.Cells[row, 6].Value = item.wAgentCode_Old;
                    //戶口
                    ws.Cells[row, 7].Value = item.wAgentCode_Display;
                    //場館
                    ws.Cells[row, 8].Value = item.wCompanyName;
                    //駐場
                    ws.Cells[row, 9].Value = item.wIsInhouse;
                    //類別
                    ws.Cells[row, 10].Value = item.wTaskType;
                    //副類別
                    ws.Cells[row, 11].Value = item.wSubTaskType;
                    //業務內容
                    ws.Cells[row, 12].Value = item.wTaskSheetContent;
                    //工作日誌狀態
                    ws.Cells[row, 13].Value = item.wTaskSheetStatus;
                    //相關人員名稱
                    ws.Cells[row, 14].Value = item.wRelatedUsrName;
                    //相關人員號碼
                    ws.Cells[row, 15].Value = item.wRelatedUsrNo;
                    //經手日期
                    ws.Cells[row, 16].Value = item.wUpdDt.ToString("yyyy-MM-dd HH:mm:ss");
                    //備註
                    ws.Cells[row, 17].Value = item.wRemark;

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
