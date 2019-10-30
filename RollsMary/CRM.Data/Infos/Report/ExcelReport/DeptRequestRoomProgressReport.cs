using CRM.Data.DataContext.ReportDataContext;
using GemBox.Spreadsheet;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.IO;
using System.Linq;


namespace CRM.Data.Infos.Report.ExcelReport {
    public class DeptRequestRoomProgressReport : ExcelReport, IExcelReport {
        public DeptRequestRoomProgressReport(NameValueCollection valueCollection) : base(valueCollection) {

        }

        public Tuple<string, byte[]> Export() {
            var @params = this.ValueCollection;
            var _filter = new Dictionary<string, string>();
            _filter.Add("wStartDate", @params["pFDate"]);
            _filter.Add("wEndDate", @params["pTDate"]);
            var _filterXML = $"<Filter {string.Join(" ", _filter.Select(item => $"{item.Key}=\"{item.Value}\""))} />";
            var _lang = @params["pLangCode"];

            var _msg = "OK";
            var _buffer = this.Export(_filterXML, @params["pFDate"], @params["pTDate"], _lang, ref _msg);

            return new Tuple<string, byte[]>(_msg, _buffer);

        }

        private byte[] Export(string pFilterXML, string pFromDate, string pToDate, string pLangCd, ref string pMsg) {
            var _info = new ExcelReportInfo();
            var _lst = _info.GetRptDeptRequestRoomProgress(pFilterXML, pLangCd, ref pMsg);

            if (pMsg == "OK" && _lst?.Length > 0) {
                return this.Export(_lst, pFromDate, pToDate, ref pMsg);
            }

            return null;
        }

        private byte[] Export(GetRptDeptRequestRoomProgressResult[] lst, string pFromDate, string pToDate, ref string msg) {
            string templateXlsx = "DeptRequestRoomProgressRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null) {
                msg = $"The template file {{{templateXlsx}}} doesn't find.";
            } else {
                var ws = excel.Worksheets[0];
                ws.Cells["B2"].Value = LoginInfo.wCompCName;
                ws.Cells["D2"].Value = DateTime.Now.ToString("yyyy/MM/dd HH:mm tt"); ;

                for (int i = 0; i < lst.Length; i++) {
                    var item = lst[i];
                    var row = i + 3;

                    //戶口號碼
                    ws.Cells[row, 0].Value = item.wAgentCodeIn;
                    //戶口姓名
                    ws.Cells[row, 1].Value = item.wAgentCode_Display;
                    //身份
                    ws.Cells[row, 2].Value = item.wAgentAccountType;
                    //訂單號
                    ws.Cells[row, 3].Value = item.wRequestNo;
                    //原需求酒店名稱
                    ws.Cells[row, 4].Value = item.wReqHotelName;
                    //原需求房型
                    ws.Cells[row, 5].Value = item.wReqRoom;
                    //原需求數量
                    ws.Cells[row, 6].Value = item.wReqRoomQty;
                    //落實酒店
                    ws.Cells[row, 7].Value = item.wRespHotelName;
                    //落實床型數量
                    ws.Cells[row, 8].Value = item.wRespRoom;
                    //落實需求數量
                    ws.Cells[row, 9].Value = item.wRespRoomQty;
                    //訂單建立日期
                    ws.Cells[row, 10].Value = item.wCrtDT;
                    //訂單回覆日期
                    ws.Cells[row, 11].Value = item.wConfirmDT;
                    //訂單完成日期
                    ws.Cells[row, 12].Value = item.wCompleteDT;
                    //回覆需時
                    ws.Cells[row, 13].Value = item.wConfirmInterval;
                    //完成需時
                    ws.Cells[row, 14].Value = item.wCompleteInterval;
                    //五粒數
                    ws.Cells[row, 15].Value = item.wReqRoomStatusQty;

                }
                return ExportExcelStream(excel);
            }

            return null;
        }

    }
}
