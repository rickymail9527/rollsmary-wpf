using CRM.Data.DataContext.OtherDataContext;
using GemBox.Spreadsheet;
using System;
using System.IO;

namespace CRM.Data.Infos.Other {
    internal class ComplaintReport {
        protected string currDirectory;
        protected ExcelFile excel;

        public ComplaintReport() {
            //SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");3.7
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT"); //4.2
            this.currDirectory = AppDomain.CurrentDomain.BaseDirectory;
            this.excel = new ExcelFile();
            this.excel.GroupMethodsAffectedCellsLimit = 50000;
        }

        public byte[] Export(GetRptComplaintResult[] list, ref string msg) {
            string templateXlsx = "ComplaintRpt.xlsx";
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

                    //日期
                    ws.Cells[row, 0].Value = item.wTranDt.ToString("yyyy-MM-dd HH:mm:ss");
                    //編號
                    ws.Cells[row, 1].Value = item.wRefNo;
                    //戶口號碼
                    ws.Cells[row, 2].Value = item.wAgentCode_Old;
                    //戶口
                    ws.Cells[row, 3].Value = item.wAgentCode_Display;
                    //接收投訴部門名稱
                    ws.Cells[row, 4].Value = item.wReceivedDept;
                    //接收投訴人
                    ws.Cells[row, 5].Value = item.wReceivedUsr;
                    //接收地點
                    ws.Cells[row, 6].Value = item.wReceivedLocation;
                    //種類
                    ws.Cells[row, 7].Value = item.wComplaintType;
                    //來源
                    ws.Cells[row, 8].Value = item.wComplaintFrom;
                    //投訴部門
                    ws.Cells[row, 9].Value = item.wComplaintDept;
                    //投訴人
                    ws.Cells[row, 10].Value = item.wComplaintUsr;
                    //投訴場館
                    ws.Cells[row, 11].Value = item.wComplainCompNo;
                    //投訴詳情
                    ws.Cells[row, 12].Value = item.wComplaintContent;
                    //投訴狀態
                    ws.Cells[row, 13].Value = item.wComplaintStatus;
                    //跟進員工
                    ws.Cells[row, 14].Value = item.wUserName;
                    //跟進員工編號
                    ws.Cells[row, 15].Value = item.wUserNo;
                    //更新時間
                    ws.Cells[row, 16].Value = item.wUpdDt.ToString("yyyy-MM-dd HH:mm:ss");
                    //經手人
                    ws.Cells[row, 17].Value = item.wUpdBy;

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
