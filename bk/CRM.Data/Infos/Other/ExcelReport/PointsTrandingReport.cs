using CRM.Data.DataContext.OtherDataContext;
using GemBox.Spreadsheet;
using RollsMary.Share.Global.Constants;
using System;
using System.IO;

namespace CRM.Data.Infos.Other.ExcelReport {
    internal class PointsTrandingReport {
        protected string currDirectory;
        protected ExcelFile excel;

        public PointsTrandingReport() {
            //SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");3.7
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT"); //4.2
            this.currDirectory = AppDomain.CurrentDomain.BaseDirectory;
            this.excel = new ExcelFile();
            this.excel.GroupMethodsAffectedCellsLimit = 50000;
        }

        public byte[] Export(GetRptPointsTradingResult[] list, GetRptPointsTradingHistoryResult[] itemList, ref string msg) {
            string templateXlsx = "PointsTrandingRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null) {
                msg = $"The template file {{{templateXlsx}}} doesn't find.";
            } else {
                var sheet = excel.Worksheets[0];
                var itemsheet = excel.Worksheets[1];
                sheet.Cells["B2"].Value = DateTime.Now.ToString("yyyy/MM/dd HH:mm:ss");
                itemsheet.Cells["B2"].Value = DateTime.Now.ToString("yyyy/MM/dd HH:mm:ss");
                //var ws = excel.Worksheets[0];

                var LstRow = 2;
                var iteLstmRow = 2;
                foreach (var item in list) {
                    LstRow++;

                    //積分買賣記錄RowID
                    sheet.Cells[LstRow, 0].Value = item.RowID.ToString();
                    //要求日期
                    sheet.Cells[LstRow, 1].Value = item.wRequestDt.ToString("yyyy-MM-dd");
                    //要求期限
                    sheet.Cells[LstRow, 2].Value = item.wTargetExpiryDate.ToString("yyyy-MM-dd");
                    //目標數
                    sheet.Cells[LstRow, 3].Value = decimal.ToInt32(item.wTargetAmt).ToString();
                    //已成交量
                    sheet.Cells[LstRow, 4].Value = decimal.ToInt32(item.wAmtDone).ToString();
                    //餘額
                    sheet.Cells[LstRow, 5].Value = item.wOutstandAmt?.ToString(ConstantString.STR_AMT_FORMAT_SHORT) ?? "0";
                    //戶口
                    sheet.Cells[LstRow, 6].Value = item.wAgentCode_Display;
                    //戶口名稱
                    sheet.Cells[LstRow, 7].Value = item.wCName;
                    //積分類型
                    sheet.Cells[LstRow, 8].Value = item.wPointsTypeName;
                    //交易類型
                    sheet.Cells[LstRow, 9].Value = item.wTradingTypeName;
                    //要求折讓(%)
                    sheet.Cells[LstRow, 10].Value = item.wTargetDiscountRatio.ToString(ConstantString.STR_AMT_FORMAT_SHORT);
                    //跟單員工
                    sheet.Cells[LstRow, 11].Value = item.wFollowStaffName;
                    //交易狀態
                    sheet.Cells[LstRow, 12].Value = item.wTradingStatusName;

                    sheet.Rows[LstRow].Style.WrapText = true;//自動換行
                }

                foreach (var item in itemList) {
                    iteLstmRow++;

                    //成交記錄RowID
                    itemsheet.Cells[iteLstmRow, 0].Value = item.RowID.ToString();
                    //交易類型
                    itemsheet.Cells[iteLstmRow, 1].Value = item.wTradingTypeName;
                    //要求折讓(%)
                    itemsheet.Cells[iteLstmRow, 2].Value = item.wDiscountRatio.ToString(ConstantString.STR_AMT_FORMAT_SHORT);
                    //交易數量
                    itemsheet.Cells[iteLstmRow, 3].Value = decimal.ToInt32(item.wPoint).ToString();
                    //交易時間
                    itemsheet.Cells[iteLstmRow, 4].Value = item.wCrtDt.ToString("yyyy-MM-dd HH:mm:ss");
                    //貨幣
                    itemsheet.Cells[iteLstmRow, 5].Value = item.wCurrCode;
                    //交易金額
                    itemsheet.Cells[iteLstmRow, 6].Value = item.wMoneyAmt.ToString(ConstantString.STR_AMT_FORMAT_SHORT);
                    //戶口
                    itemsheet.Cells[iteLstmRow, 7].Value = item.wAgentCode_Display;
                    //收益
                    itemsheet.Cells[iteLstmRow, 8].Value = item.wProfit.ToString(ConstantString.STR_AMT_FORMAT_SHORT);
                    //付款時間
                    itemsheet.Cells[iteLstmRow, 9].Value = item.wPaymentTime?.ToString("yyyy-MM-dd HH:mm:ss") ?? "";
                    //狀態
                    itemsheet.Cells[iteLstmRow, 10].Value = item.wPaymentStatusName;
                    //備註
                    itemsheet.Cells[iteLstmRow, 11].Value = item.wRemark;
                    //負責人
                    itemsheet.Cells[iteLstmRow, 12].Value = item.wUpdByName;
                    //交易狀態
                    itemsheet.Cells[iteLstmRow, 13].Value = item.wStatusName;

                    itemsheet.Rows[iteLstmRow].Style.WrapText = true;//自動換行
                }

                return ExportExcelStrean(excel);

            }

            return null;
        }

        private byte[] ExportExcelStrean(ExcelFile excelFile) {
            MemoryStream ms = new MemoryStream();
            excelFile.SaveXlsx(ms);
            return ms.ToArray();
        }
    }
}
