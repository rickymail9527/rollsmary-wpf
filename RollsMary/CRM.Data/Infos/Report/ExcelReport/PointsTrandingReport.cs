using CRM.Data.DataContext.ReportDataContext;
using GemBox.Spreadsheet;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Specialized;
using System.IO;

namespace CRM.Data.Infos.Report.ExcelReport {
    public class PointsTrandingReport : ExcelReport, IExcelReport {
        public PointsTrandingReport(NameValueCollection valueCollection) : base(valueCollection) {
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
            var _ptLst = _info.GetRptPointsTrading(pXMLFilter, pLangCd, ref pMsg);
            var _pthLst = _info.GetRptPointsTradingHistory(pXMLFilter, pLangCd, ref pMsg);

            if (pMsg == "OK" && _ptLst != null && _pthLst != null) {
                return this.Export(_ptLst, _pthLst, ref pMsg);
            }

            return null;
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

                    //要求日期
                    sheet.Cells[LstRow, 0].Value = item.wRequestDt.ToString("yyyy-MM-dd");
                    //戶口
                    sheet.Cells[LstRow, 1].Value = item.wAgentCode_Display;
                    //戶口名稱
                    sheet.Cells[LstRow, 2].Value = item.wCName;
                    //交易類型
                    sheet.Cells[LstRow, 3].Value = item.wTradingTypeName;
                    //積分類型
                    sheet.Cells[LstRow, 4].Value = item.wPointsTypeName;
                    //要求折讓(%)
                    sheet.Cells[LstRow, 5].Value = item.wTargetDiscountRatio.ToString(ConstantString.STR_AMT_FORMAT_SHORT);
                    //目標數
                    sheet.Cells[LstRow, 6].Value = decimal.ToInt32(item.wTargetAmt).ToString();
                    //已成交量
                    sheet.Cells[LstRow, 7].Value = decimal.ToInt32(item.wAmtDone).ToString();
                    //餘額
                    sheet.Cells[LstRow, 8].Value = item.wOutstandAmt?.ToString(ConstantString.STR_AMT_FORMAT_SHORT) ?? "0";
                    //要求期限
                    sheet.Cells[LstRow, 9].Value = item.wTargetExpiryDate.ToString("yyyy-MM-dd");
                    //備註
                    sheet.Cells[LstRow, 10].Value = item.wRemark;
                    //跟單員工
                    sheet.Cells[LstRow, 11].Value = item.wFollowStaffName;
                    //交易狀態
                    sheet.Cells[LstRow, 12].Value = item.wTradingStatusName;
                    //積分買賣記錄RowID
                    sheet.Cells[LstRow, 13].Value = item.RowID.ToString();

                    sheet.Rows[LstRow].Style.WrapText = true;//自動換行
                }

                foreach (var item in itemList) {
                    iteLstmRow++;

                    //交易時間
                    itemsheet.Cells[iteLstmRow, 0].Value = item.wCrtDt.ToString("yyyy-MM-dd HH:mm:ss");
                    //交易類型
                    itemsheet.Cells[iteLstmRow, 1].Value = item.wTradingTypeName;
                    //賣出戶口
                    itemsheet.Cells[iteLstmRow, 2].Value = item.wOutAgentCode_Display;
                    //戶口名稱
                    itemsheet.Cells[iteLstmRow, 3].Value = item.wOutCName;
                    //買入戶口
                    itemsheet.Cells[iteLstmRow, 4].Value = item.wInAgentCode_Display;
                    //戶口名稱
                    itemsheet.Cells[iteLstmRow, 5].Value = item.wInCName;
                    //積分類型
                    itemsheet.Cells[iteLstmRow, 6].Value = item.wPointsTypeName;
                    //貨幣
                    itemsheet.Cells[iteLstmRow, 7].Value = item.wCurrCode;
                    //交易數量
                    itemsheet.Cells[iteLstmRow, 8].Value = decimal.ToInt32(item.wPoint).ToString();
                    //要求折讓(%)
                    itemsheet.Cells[iteLstmRow, 9].Value = item.wDiscountRatio.ToString(ConstantString.STR_AMT_FORMAT_SHORT);
                    //交易金額
                    itemsheet.Cells[iteLstmRow, 10].Value = item.wMoneyAmt.ToString(ConstantString.STR_AMT_FORMAT_SHORT);
                    //收益
                    itemsheet.Cells[iteLstmRow, 11].Value = item.wProfit.ToString(ConstantString.STR_AMT_FORMAT_SHORT);
                    //付款狀態
                    itemsheet.Cells[iteLstmRow, 12].Value = item.wPaymentStatusName;
                    //付款時間
                    itemsheet.Cells[iteLstmRow, 13].Value = item.wPaymentTime?.ToString("yyyy-MM-dd HH:mm:ss") ?? "";
                    //備註
                    itemsheet.Cells[iteLstmRow, 14].Value = item.wRemark;
                    //負責人
                    itemsheet.Cells[iteLstmRow, 15].Value = item.wUpdByName;
                    //成交狀態
                    itemsheet.Cells[iteLstmRow, 16].Value = item.wStatusName;
                    //積分買賣記錄ID
                    itemsheet.Cells[iteLstmRow, 17].Value = item.wPointsTradingRid.ToString();

                    itemsheet.Rows[iteLstmRow].Style.WrapText = true;//自動換行
                }

                return ExportExcelStream(excel);

            }

            return null;
        }
    }
}
