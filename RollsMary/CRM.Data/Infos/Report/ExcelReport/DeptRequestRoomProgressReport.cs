using CRM.Data.DataContext.ReportDataContext;
using GemBox.Spreadsheet;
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
            _filter.Add("wAgentCodeIn", @params["pAgentCodeIn"]);
            _filter.Add("wAccountType", @params["pAccountType"]);
            _filter.Add("wDeptCode", @params["pDeptCode"]);
            var _filterXML = $"<Filter {string.Join(" ", _filter.Select(item => $"{item.Key}=\"{item.Value}\""))} />";

            var _msg = "OK";
            var _buffer = this.Export(_filterXML, @params["pLangCode"], @params["pCompCName"], ref _msg);

            return new Tuple<string, byte[]>(_msg, _buffer);

        }

        private byte[] Export(string pFilterXML, string pLangCd, string pCompName, ref string pMsg) {
            var _info = new ExcelReportInfo();
            var _lst = _info.GetRptDeptRequestRoomProgress(pFilterXML, pLangCd, ref pMsg);

            if (pMsg == "OK" && _lst?.Length > 0) {
                return this.Export(_lst, pCompName, ref pMsg);
            }

            return null;
        }

        private byte[] Export(GetRptDeptRequestRoomProgressResult[] lst, string pCompName, ref string msg) {
            string templateXlsx = "DeptRequestRoomProgressRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null) {
                msg = $"The template file {{{templateXlsx}}} doesn't find.";
            } else {
                var ws = excel.Worksheets[0];

                ws.Cells["B2"].Value = pCompName;
                ws.Cells["D2"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"); ;

                var _row = 2;

                foreach (var item in lst) {
                    _row++;

                    //戶口號碼
                    ws.Cells[_row, 0].Value = item.wAgentCode_Display;
                    //戶口姓名
                    ws.Cells[_row, 1].Value = item.wAgentCodeName;
                    //身份
                    ws.Cells[_row, 2].Value = item.wAgentAccountType;
                    //訂單號
                    ws.Cells[_row, 3].Value = item.wRequestNo;
                    //原需求酒店名稱
                    ws.Cells[_row, 4].Value = item.wReqHotelName;
                    //原需求房型
                    ws.Cells[_row, 5].Value = item.wReqRoom;
                    //原需求數量
                    ws.Cells[_row, 6].Value = item.wReqRoomQty;
                    //落實酒店
                    ws.Cells[_row, 7].Value = item.wRespHotelName;
                    //落實床型數量
                    ws.Cells[_row, 8].Value = item.wRespRoom;
                    //落實需求數量
                    ws.Cells[_row, 9].Value = item.wRespRoomQty;
                    //續房
                    ws.Cells[_row, 10].Value = item.wIsExtRoom;
                    //訂單建立日期
                    ws.Cells[_row, 11].Value = item.wCrtDT;
                    //場館需求時間
                    ws.Cells[_row, 12].Value = item.wPActionDT;
                    //排隊時間
                    ws.Cells[_row, 13].Value = item.wCS_RQActionDT;
                    //CS確認時間
                    ws.Cells[_row, 14].Value = item.wCS_RCActionDT;
                    //CS更正時間
                    ws.Cells[_row, 15].Value = item.wCS_RUActionDT;
                    //訂單完成日期
                    ws.Cells[_row, 16].Value = item.wCompleteDT;
                    //回覆需時
                    ws.Cells[_row, 17].Value = item.wConfirmInterval;
                    //完成需時
                    ws.Cells[_row, 18].Value = item.wCompleteInterval;
                    //五粒數
                    ws.Cells[_row, 19].Value = item.wReqRoomStatusQty;

                    if (!item.wReqRoom.Contains("\n") && !item.wReqRoom.Contains("\n"))
                        ws.Rows[_row].SetHeight(8, LengthUnit.Millimeter);
                }

                return ExportExcelStream(excel);
            }

            return null;
        }

    }
}
