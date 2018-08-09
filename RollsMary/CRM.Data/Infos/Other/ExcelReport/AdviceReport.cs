using CRM.Data.DataContext.OtherDataContext;
using GemBox.Spreadsheet;
using System;
using System.IO;

namespace CRM.Data.Infos.Other {
    internal class AdviceReport {
        protected string currDirectory;
        protected ExcelFile excel;

        public AdviceReport() {
            //SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");3.7
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT"); //4.2
            this.currDirectory = AppDomain.CurrentDomain.BaseDirectory;
            this.excel = new ExcelFile();
            this.excel.GroupMethodsAffectedCellsLimit = 50000;
        }

        public byte[] Export(GetRptAdviceResult[] list, ref string msg) {
            string templateXlsx = "AdviceRpt.xlsx";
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

                    //意見需求編號
                    ws.Cells[row, 0].Value = item.wRefNo.ToString();
                    //狀態
                    ws.Cells[row, 1].Value = item.wAdviceStatus;
                    //日期
                    ws.Cells[row, 2].Value = item.wDate.ToString("yyyy-MM-dd");
                    //主旨
                    ws.Cells[row, 3].Value = item.wAim;
                    //戶口號碼
                    ws.Cells[row, 4].Value = item.wAgentCode_Old;
                    //戶口
                    ws.Cells[row, 5].Value = item.wAgentCode_Display;
                    //類型
                    ws.Cells[row, 6].Value = item.wAdviceType;
                    //副類型
                    ws.Cells[row, 7].Value = item.wAdviceSubType;
                    //優先處理
                    ws.Cells[row, 8].Value = item.wIsHighPriority;
                    //內容
                    ws.Cells[row, 9].Value = item.wContent;
                    //收集部門
                    ws.Cells[row, 10].Value = item.wDepartment;
                    //收集員工
                    ws.Cells[row, 11].Value = item.wUsrName;
                    //最近跟進時間
                    ws.Cells[row, 12].Value = item.wLastFollowDt?.ToString("yyyy-MM-dd HH:mm:ss");
                    //跟進員工（跟工作日誌 --> 相關員工）
                    ws.Cells[row, 13].Value = item.wRelatedUsrName;
                    //跟進員工號碼
                    ws.Cells[row, 14].Value = item.wRelateUsrNo;
                    //收集時間
                    ws.Cells[row, 15].Value = item.wReceivedDt.ToString("yyyy-MM-dd HH:mm:ss");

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
