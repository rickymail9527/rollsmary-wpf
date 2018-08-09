using CRM.Data.DataContext.ReportDataContext;
using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public class DeptRequestRoomReport : ExcelReport, IExcelReport {
        public DeptRequestRoomReport(NameValueCollection valueCollection) : base(valueCollection) {
        }

        public Tuple<string, byte[]> Export() {
            var @params = this.ValueCollection;

            var _date = DateTime.Parse(@params["pDate"]);
            var _rptName = @params["pRptName"];
            var _companyName = @params["pCompanyName"];
            var _xmlFilter = @params["pXMLFilter"];
            var _lang = @params["pLangCd"];

            var _msg = "OK";
            var _buffer = this.Export(_date, _rptName, _companyName, _xmlFilter, _lang, ref _msg);

            return new Tuple<string, byte[]>(_msg, _buffer);
        }

        private byte[] Export(DateTime pDate, string pRptName, string pCompanyName, string pXMLFilter, string pLangCd, ref string msg) {
            var _info = new ExcelReportInfo();
            var _reqLst = _info.GetRptDeptRequestRoom(pXMLFilter, pLangCd, ref msg);
            if (msg == "OK" && _reqLst?.Length > 0) {
                var _repLst = _info.GetRptDeptResponseRoom(_reqLst.Select(item => item.RowID).ToArray(), pLangCd, ref msg);

                if (msg == "OK")
                    return this.Export(pDate, pRptName, pCompanyName, _reqLst, _repLst, ref msg);
            }

            return null;
        }

        private byte[] Export(DateTime pDate, string pRptName, string pCompanyName, GetRptDeptRequestRoomResult[] reqLst, GetRptDeptResponseRoomResult[] repLst, ref string msg) {
            string templateXlsx = "DeptRequestRoomRpt.xlsx";
            string tempPath = Path.Combine(currDirectory, "ExcelTemplate", templateXlsx);
            var excel = ExcelFile.Load(tempPath);
            if (excel == null)
                msg = $"The template file {{{templateXlsx}}} doesn't find.";
            else {
                var ws = excel.Worksheets[0];
                ws.Cells["B2"].Value = pDate.ToString("yyyyMMdd");
                ws.Cells["E2"].Value = pCompanyName;
                ws.Cells["H2"].Value = DateTime.Now.ToString("yyyy/MM/dd HH:mm:ss");

                this.WriteToExcel(excel, reqLst);
                this.WriteToExcel(excel, repLst);

                return ExportExcelStream(excel);
            }

            return null;
        }

        private void WriteToExcel(ExcelFile excel, GetRptDeptRequestRoomResult[] reqLst) {
            if (reqLst?.Length > 0) {
                // 從邊一行開始寫數據（Excel模板Header行數）
                var _row = 4;
                var _ws = excel.Worksheets[0];
                var _borders = _ws.Cells[_row, 0].Style.Borders;
                var _Font = _ws.Cells[_row, 0].Style.Font;
                var _fillPattern = _ws.Cells[_row, 0].Style.FillPattern;

                foreach (var item in reqLst) {
                    // 戶口號碼
                    _ws.Cells[_row, 0].Style.Borders = _borders;
                    _ws.Cells[_row, 0].Style.Font = _Font;
                    _ws.Cells[_row, 0].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 0].Value = item.wAgentCode_Display;
                    // 戶口姓名
                    _ws.Cells[_row, 1].Style.Borders = _borders;
                    _ws.Cells[_row, 1].Style.Font = _Font;
                    _ws.Cells[_row, 1].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 1].Value = item.wAgentCodeName;
                    // 戶口身份
                    _ws.Cells[_row, 2].Style.Borders = _borders;
                    _ws.Cells[_row, 2].Style.Font = _Font;
                    _ws.Cells[_row, 2].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 2].Value = item.wAgentIdentity;
                    // 需求編號
                    _ws.Cells[_row, 3].Style.Borders = _borders;
                    _ws.Cells[_row, 3].Style.Font = _Font;
                    _ws.Cells[_row, 3].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 3].Value = item.wRequestNo;
                    // 酒店名稱
                    _ws.Cells[_row, 4].Style.Borders = _borders;
                    _ws.Cells[_row, 4].Style.Font = _Font;
                    _ws.Cells[_row, 4].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 4].Value = item.wHotelName;
                    // 房間類型
                    _ws.Cells[_row, 5].Style.Borders = _borders;
                    _ws.Cells[_row, 5].Style.Font = _Font;
                    _ws.Cells[_row, 5].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 5].Value = item.wRoomName;
                    // 大床房數量
                    _ws.Cells[_row, 6].Style.Borders = _borders;
                    _ws.Cells[_row, 6].Style.Font = _Font;
                    _ws.Cells[_row, 6].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 6].Value = item.wBigBedCount;
                    // 雙床房數量
                    _ws.Cells[_row, 7].Style.Borders = _borders;
                    _ws.Cells[_row, 7].Style.Font = _Font;
                    _ws.Cells[_row, 7].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 7].Value = item.wTwinBedCount;
                    // 套房數量
                    _ws.Cells[_row, 8].Style.Borders = _borders;
                    _ws.Cells[_row, 8].Style.Font = _Font;
                    _ws.Cells[_row, 8].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 8].Value = item.wSetRoomCount;
                    // 房間數量
                    _ws.Cells[_row, 9].Style.Borders = _borders;
                    _ws.Cells[_row, 9].Style.Font = _Font;
                    _ws.Cells[_row, 9].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 9].Value = item.wBigBedCount + item.wTwinBedCount + item.wSetRoomCount;
                    // 入住天數
                    _ws.Cells[_row, 10].Style.Borders = _borders;
                    _ws.Cells[_row, 10].Style.Font = _Font;
                    _ws.Cells[_row, 10].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 10].Value = item.wDayOfStay;
                    // 入住日期
                    _ws.Cells[_row, 11].Style.Borders = _borders;
                    _ws.Cells[_row, 11].Style.Font = _Font;
                    _ws.Cells[_row, 11].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 11].Value = item.wStartDate.ToString("yyyy-MM-dd");
                    // 退房日期
                    _ws.Cells[_row, 12].Style.Borders = _borders;
                    _ws.Cells[_row, 12].Style.Font = _Font;
                    _ws.Cells[_row, 12].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 12].Value = item.wEndDate.ToString("yyyy-MM-dd");
                    // 備註
                    _ws.Cells[_row, 13].Style.Borders = _borders;
                    _ws.Cells[_row, 13].Style.Font = _Font;
                    _ws.Cells[_row, 13].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 13].Value = item.wRemark;
                    // 跟進部門
                    _ws.Cells[_row, 14].Style.Borders = _borders;
                    _ws.Cells[_row, 14].Style.Font = _Font;
                    _ws.Cells[_row, 14].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 14].Value = item.wFollowedDept;
                    // 跟進人
                    _ws.Cells[_row, 15].Style.Borders = _borders;
                    _ws.Cells[_row, 15].Style.Font = _Font;
                    _ws.Cells[_row, 15].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 15].Value = item.wFollowedUser;
                    // 狀態
                    _ws.Cells[_row, 16].Style.Borders = _borders;
                    _ws.Cells[_row, 16].Style.Font = _Font;
                    _ws.Cells[_row, 16].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 16].Value = item.wReqStatus;
                    // 完成/批核/需求數量
                    _ws.Cells[_row, 17].Style.Borders = _borders;
                    _ws.Cells[_row, 17].Style.Font = _Font;
                    _ws.Cells[_row, 17].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 17].Value = $"{item.wCompleteRoomAmt}/{item.wApprovedRoomAmt}/{item.wRequestRoomAmt}";
                    // 最後修改人
                    _ws.Cells[_row, 18].Style.Borders = _borders;
                    _ws.Cells[_row, 18].Style.Font = _Font;
                    _ws.Cells[_row, 18].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 18].Value = item.wUpdUser;
                    // 最後修改日期
                    _ws.Cells[_row, 19].Style.Borders = _borders;
                    _ws.Cells[_row, 19].Style.Font = _Font;
                    _ws.Cells[_row, 19].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 19].Value = item.wUpdDt.ToString("yyyy-MM-dd HH:mm");

                    _row++;
                    //第一行雙線，其他行單線
                    _borders[IndividualBorder.Top].LineStyle = LineStyle.Thin;
                }

                // 恢復第一個單元格邊框
                _borders[IndividualBorder.Top].LineStyle = LineStyle.Double;
            }
        }

        private void WriteToExcel(ExcelFile excel, GetRptDeptResponseRoomResult[] repLst) {
            if (repLst?.Length > 0) {
                // 從邊一行開始寫數據（Excel模板Header行數）
                var _row = 1;
                var _ws = excel.Worksheets[1];
                var _borders = _ws.Cells[_row, 0].Style.Borders;
                var _Font = _ws.Cells[_row, 0].Style.Font;
                var _fillPattern = _ws.Cells[_row, 0].Style.FillPattern;

                foreach (var item in repLst) {
                    // 戶口號碼
                    _ws.Cells[_row, 0].Style.Borders = _borders;
                    _ws.Cells[_row, 0].Style.Font = _Font;
                    _ws.Cells[_row, 0].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 0].Value = item.wAgentCode_Display;
                    // 戶口姓名
                    _ws.Cells[_row, 1].Style.Borders = _borders;
                    _ws.Cells[_row, 1].Style.Font = _Font;
                    _ws.Cells[_row, 1].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 1].Value = item.wAgentCodeName;
                    // 戶口身份
                    _ws.Cells[_row, 2].Style.Borders = _borders;
                    _ws.Cells[_row, 2].Style.Font = _Font;
                    _ws.Cells[_row, 2].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 2].Value = item.wAgentIdentity;
                    // 需求編號
                    _ws.Cells[_row, 3].Style.Borders = _borders;
                    _ws.Cells[_row, 3].Style.Font = _Font;
                    _ws.Cells[_row, 3].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 3].Value = item.wRequestNo;
                    // 酒店名稱
                    _ws.Cells[_row, 4].Style.Borders = _borders;
                    _ws.Cells[_row, 4].Style.Font = _Font;
                    _ws.Cells[_row, 4].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 4].Value = item.wHotelName;
                    // 房間類型
                    _ws.Cells[_row, 5].Style.Borders = _borders;
                    _ws.Cells[_row, 5].Style.Font = _Font;
                    _ws.Cells[_row, 5].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 5].Value = item.wRoomName;
                    // 大床房數量
                    _ws.Cells[_row, 6].Style.Borders = _borders;
                    _ws.Cells[_row, 6].Style.Font = _Font;
                    _ws.Cells[_row, 6].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 6].Value = item.wBigBedCount;
                    // 雙床房數量
                    _ws.Cells[_row, 7].Style.Borders = _borders;
                    _ws.Cells[_row, 7].Style.Font = _Font;
                    _ws.Cells[_row, 7].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 7].Value = item.wTwinBedCount;
                    // 套房數量
                    _ws.Cells[_row, 8].Style.Borders = _borders;
                    _ws.Cells[_row, 8].Style.Font = _Font;
                    _ws.Cells[_row, 8].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 8].Value = item.wSetRoomCount;
                    // 房間數量
                    _ws.Cells[_row, 9].Style.Borders = _borders;
                    _ws.Cells[_row, 9].Style.Font = _Font;
                    _ws.Cells[_row, 9].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 9].Value = item.wBigBedCount + item.wTwinBedCount + item.wSetRoomCount;
                    // 入住天數
                    _ws.Cells[_row, 10].Style.Borders = _borders;
                    _ws.Cells[_row, 10].Style.Font = _Font;
                    _ws.Cells[_row, 10].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 10].Value = item.wDayOfStay;
                    // 入住日期
                    _ws.Cells[_row, 11].Style.Borders = _borders;
                    _ws.Cells[_row, 11].Style.Font = _Font;
                    _ws.Cells[_row, 11].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 11].Value = item.wStartDate.ToString("yyyy-MM-dd");
                    // 退房日期
                    _ws.Cells[_row, 12].Style.Borders = _borders;
                    _ws.Cells[_row, 12].Style.Font = _Font;
                    _ws.Cells[_row, 12].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 12].Value = item.wEndDate.ToString("yyyy-MM-dd");
                    // 備註
                    _ws.Cells[_row, 13].Style.Borders = _borders;
                    _ws.Cells[_row, 13].Style.Font = _Font;
                    _ws.Cells[_row, 13].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 13].Value = item.wRemark;
                    // 金額
                    _ws.Cells[_row, 14].Style.Borders = _borders;
                    _ws.Cells[_row, 14].Style.Font = _Font;
                    _ws.Cells[_row, 14].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 14].Value = item.wTotalAmount.ToString("#,##0.##");
                    // 已批核
                    _ws.Cells[_row, 15].Style.Borders = _borders;
                    _ws.Cells[_row, 15].Style.Font = _Font;
                    _ws.Cells[_row, 15].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 15].Value = item.wIsApproved;
                    // 跟進部門
                    _ws.Cells[_row, 16].Style.Borders = _borders;
                    _ws.Cells[_row, 16].Style.Font = _Font;
                    _ws.Cells[_row, 16].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 16].Value = $"{item.wFollowedDept} - {item.wFollowedUser}";
                    // 狀態
                    _ws.Cells[_row, 17].Style.Borders = _borders;
                    _ws.Cells[_row, 17].Style.Font = _Font;
                    _ws.Cells[_row, 17].Style.FillPattern = _fillPattern;
                    _ws.Cells[_row, 17].Value = item.wRepStatus;

                    _row++;
                    //第一行雙線，其他行單線
                    _borders[IndividualBorder.Top].LineStyle = LineStyle.Thin;
                }

                // 恢復第一個單元格邊框
                _borders[IndividualBorder.Top].LineStyle = LineStyle.Double;
            }
        }
    }
}
