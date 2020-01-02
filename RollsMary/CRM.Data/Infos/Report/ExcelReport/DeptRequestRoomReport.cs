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

                if (msg == "OK") {
                    if (_repLst != null) {
                        // 通過Main Record補填Sub Record的戶口身份（Sub Record不需要重複取，它們都是一樣的）
                        foreach (var item in _repLst) {
                            item.wAgentIdentity = _reqLst.FirstOrDefault(x => x.wAgentCodeIn == item.wAgentCodeIn).wAgentIdentity;
                        }
                    }

                    return this.Export(pDate, pRptName, pCompanyName, _reqLst, _repLst, ref msg);
                }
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
                ws.Cells["B2"].Value = pDate.ToString("yyyy/MM/dd");
                ws.Cells["E2"].Value = pCompanyName;
                ws.Cells["H2"].Value = DateTime.Now.ToString("yyyy/MM/dd HH:mm:ss");

                this.WriteExcel(excel.Worksheets[0], reqLst, repLst);
                this.WriteExcel(excel.Worksheets[1], reqLst);
                this.WriteExcel(excel.Worksheets[2], repLst);

                return ExportExcelStream(excel);
            }

            return null;
        }

        private void WriteExcel(ExcelWorksheet sheet, GetRptDeptRequestRoomResult[] reqLst, GetRptDeptResponseRoomResult[] repLst) {
            var _mainHeaderRow = 3;
            var _mainRow = 4;
            var _subHeaderRow = 5;
            var _subRow = 6;

            if (repLst?.Length > 0) {
                // 從邊一行開始寫數據（Excel模板Header行數）
                var _row = 7;
                var _ws = sheet;

                foreach (var req in reqLst) {
                    // main record header
                    //_ws.Rows.InsertCopy(_row++, _ws.Rows[_mainHeaderRow]);
                    this.InsertCopy(_ws, _mainHeaderRow, _row, 0, 27);
                    // 合併【狀態】單元格
                    _ws.Cells.GetSubrangeAbsolute(_row, 19, _row, 20).Merged = true;

                    _row++;
                    // main record
                    this.InsertCopy(_ws, _mainRow, _row, 0, 27);

                    // 戶口號碼
                    _ws.Cells[_row, 0].Value = req.wAgentCode_Display;
                    // 戶口名稱
                    _ws.Cells[_row, 1].Value = req.wAgentCodeName;
                    // 戶口身份
                    _ws.Cells[_row, 2].Value = req.wAgentIdentity;
                    // 需求編號
                    _ws.Cells[_row, 3].Value = req.wRequestNo;
                    // 酒店名稱
                    _ws.Cells[_row, 4].Value = req.wHotelName;
                    // 房間類型
                    _ws.Cells[_row, 5].Value = req.wRoomName;
                    // 大床房型數量
                    _ws.Cells[_row, 6].Value = req.wBigBedQty;
                    // 雙床房型
                    _ws.Cells[_row, 7].Value = req.wTwinBedQty;
                    // 套房1數量
                    _ws.Cells[_row, 8].Value = req.wSuiteRoom1Qty;
                    // 套房2數量
                    _ws.Cells[_row, 9].Value = req.wSuiteRoom2Qty;
                    // 套房3數量
                    _ws.Cells[_row, 10].Value = req.wSuiteRoom3Qty;
                    // 房間數量
                    _ws.Cells[_row, 11].Value = req.wBigBedQty + req.wTwinBedQty + req.wSuiteRoom1Qty + req.wSuiteRoom2Qty + req.wSuiteRoom3Qty;
                    // 入住天數
                    _ws.Cells[_row, 12].Value = req.wDayOfStay;
                    // 入住日期
                    _ws.Cells[_row, 13].Value = req.wStartDate.ToString("yyyy-MM-dd");
                    // 退房日期
                    _ws.Cells[_row, 14].Value = req.wEndDate.ToString("yyyy-MM-dd");
                    // 備註
                    _ws.Cells[_row, 15].Value = req.wRemark;
                    _ws.Cells[_row, 15].Style.WrapText = true;
                    // 跟進部門
                    _ws.Cells[_row, 16].Value = req.wFollowedDept;
                    // 跟進人
                    _ws.Cells[_row, 17].Value = req.wFollowedUser;
                    // 跟進人電話
                    // _ws.Cells[_row, 18].Value = req.wFollowedUserTel;
                    // 要求人
                    _ws.Cells[_row, 18].Value = req.wApplyUser;
                    // 要求人電話
                    // _ws.Cells[_row, 20].Value = req.wApplyUserTel;
                    // 狀態
                    _ws.Cells[_row, 19].Value = req.wReqStatus;
                    // 完成/批核/需求數量
                    _ws.Cells[_row, 20].Value = $"{req.wUnCompletedRoomQty}/{req.wCancelledRoomQty}/{req.wCompletedNotReqRoomQty}/{req.wCompletedReqRoomQty}/{req.wCompletedRoomQty}";
                    // 金額
                    _ws.Cells[_row, 21].Value = req.wTotalAmt.ToString("#,##0.##");
                    // 最後修改人
                    _ws.Cells[_row, 22].Value = req.wUpdUser;
                    // 最後修改日期
                    _ws.Cells[_row, 23].Value = req.wUpdDt.ToString("yyyy-MM-dd HH:mm:ss");
                    // 訂房對話
                    _ws.Cells[_row, 24].Value = req.wChatMessage;
                    _ws.Cells[_row, 24].Style.WrapText = true;

                    _row++;

                    // sub record
                    if (repLst?.Any(rep => rep.wRequestNo == req.wRequestNo) == true) {
                        // sub record header
                        this.InsertCopy(_ws, _subHeaderRow, _row, 4, 26);
                        _ws.Cells.GetSubrangeAbsolute(_row, 19, _row, 20).Merged = true;

                        _row++;

                        foreach (var rep in repLst.Where(rep => rep.wRequestNo == req.wRequestNo)) {
                            // main record
                            this.InsertCopy(_ws, _subRow, _row, 4, 26);
                            _ws.Cells.GetSubrangeAbsolute(_row, 19, _row, 20).Merged = true;

                            // 酒店名稱
                            _ws.Cells[_row, 4].Value = rep.wHotelName;
                            // 房間類型
                            _ws.Cells[_row, 5].Value = rep.wRoomName;
                            // 大床房數量
                            _ws.Cells[_row, 6].Value = rep.wBigBedQty;
                            // 雙床房數量
                            _ws.Cells[_row, 7].Value = rep.wTwinBedQty;
                            // 套房1數量
                            _ws.Cells[_row, 8].Value = rep.wSuiteRoom1Qty;
                            // 套房2數量
                            _ws.Cells[_row, 9].Value = rep.wSuiteRoom2Qty;
                            // 套房3數量
                            _ws.Cells[_row, 10].Value = rep.wSuiteRoom3Qty;
                            // 房間數量
                            _ws.Cells[_row, 11].Value = rep.wBigBedQty + rep.wTwinBedQty + rep.wSuiteRoom1Qty + rep.wSuiteRoom2Qty + rep.wSuiteRoom3Qty;
                            // 入住天數
                            _ws.Cells[_row, 12].Value = rep.wDayOfStay;
                            // 入住日期
                            _ws.Cells[_row, 13].Value = rep.wStartDate.ToString("yyyy-MM-dd");
                            // 退房日期
                            _ws.Cells[_row, 14].Value = rep.wEndDate.ToString("yyyy-MM-dd");
                            // 備註
                            _ws.Cells[_row, 15].Value = rep.wRemark;
                            _ws.Cells[_row, 15].Style.WrapText = true;
                            // 跟進部門
                            _ws.Cells[_row, 16].Value = rep.wFollowedDept;
                            // 跟進人
                            _ws.Cells[_row, 17].Value = rep.wFollowedUser;
                            // 跟進人電話
                            // _ws.Cells[_row, 18].Value = rep.wFollowedUserTel;
                            // 要求人
                            _ws.Cells[_row, 18].Value = rep.wApplyUser;
                            // 要求人電話
                            // _ws.Cells[_row, 20].Value = rep.wApplyUserTel;
                            // 狀態
                            _ws.Cells[_row, 19].Value = rep.wRepStatus;
                            // 金額
                            _ws.Cells[_row, 21].Value = rep.wTotalAmount.ToString("#,##0.##");
                            // 已批核
                            _ws.Cells[_row, 22].Value = rep.wIsApproved;
                            // 部門狀態
                            _ws.Cells[_row, 23].Value = rep.wDeptStatus;

                            _row++;
                        }
                    }

                    _row++;
                }
            }

            sheet.Rows.Remove(_mainHeaderRow, 4);
        }

        private void WriteExcel(ExcelWorksheet sheet, GetRptDeptRequestRoomResult[] reqLst) {
            if (reqLst?.Length > 0) {
                // 從邊一行開始寫數據（Excel模板Header行數）
                var _row = 1;
                var _ws = sheet;

                foreach (var item in reqLst) {
                    // 戶口號碼
                    _ws.Cells[_row, 0].Value = item.wAgentCode_Display;
                    // 戶口姓名
                    _ws.Cells[_row, 1].Value = item.wAgentCodeName;
                    // 戶口身份
                    _ws.Cells[_row, 2].Value = item.wAgentIdentity;
                    // 需求編號
                    _ws.Cells[_row, 3].Value = item.wRequestNo;
                    // 酒店名稱
                    _ws.Cells[_row, 4].Value = item.wHotelName;
                    // 房間類型
                    _ws.Cells[_row, 5].Value = item.wRoomName;
                    // 大床房數量
                    _ws.Cells[_row, 6].Value = item.wBigBedQty;
                    // 雙床房數量
                    _ws.Cells[_row, 7].Value = item.wTwinBedQty;
                    // 套房1數量
                    _ws.Cells[_row, 8].Value = item.wSuiteRoom1Qty;
                    // 套房2數量
                    _ws.Cells[_row, 9].Value = item.wSuiteRoom2Qty;
                    // 套房3數量
                    _ws.Cells[_row, 10].Value = item.wSuiteRoom3Qty;
                    // 房間數量
                    _ws.Cells[_row, 11].Value = item.wBigBedQty + item.wTwinBedQty + item.wSuiteRoom1Qty + item.wSuiteRoom2Qty + item.wSuiteRoom3Qty;
                    // 入住天數
                    _ws.Cells[_row, 12].Value = item.wDayOfStay;
                    // 入住日期
                    _ws.Cells[_row, 13].Value = item.wStartDate.ToString("yyyy-MM-dd");
                    // 退房日期
                    _ws.Cells[_row, 14].Value = item.wEndDate.ToString("yyyy-MM-dd");
                    //建立時間
                    _ws.Cells[_row, 15].Value = item.wCrtDt.ToString("yyyy-MM-dd HH:mm:ss");
                    // 備註
                    _ws.Cells[_row, 16].Value = item.wRemark;
                    // 跟進部門
                    _ws.Cells[_row, 17].Value = item.wFollowedDept;
                    // 跟進人
                    _ws.Cells[_row, 18].Value = item.wFollowedUser;
                    // 跟進人電話
                    // _ws.Cells[_row, 19].Value = item.wFollowedUserTel;
                    // 要求人
                    _ws.Cells[_row, 19].Value = item.wApplyUser;
                    // 要求電話
                    // _ws.Cells[_row, 21].Value = item.wApplyUserTel;
                    // 狀態
                    _ws.Cells[_row, 20].Value = item.wReqStatus;
                    // 完成/批核/需求數量
                    _ws.Cells[_row, 21].Value = $"{item.wUnCompletedRoomQty}/{item.wCancelledRoomQty}/{item.wCompletedNotReqRoomQty}/{item.wCompletedReqRoomQty}/{item.wRequestRoomQty}";
                    // 金額
                    _ws.Cells[_row, 22].Value = item.wTotalAmt.ToString("#,##0.##");
                    // 最後修改人
                    _ws.Cells[_row, 23].Value = item.wUpdUser;
                    // 最後修改日期
                    _ws.Cells[_row, 24].Value = item.wUpdDt.ToString("yyyy-MM-dd HH:mm:ss");

                    _row++;
                }
            }
        }

        private void WriteExcel(ExcelWorksheet sheet, GetRptDeptResponseRoomResult[] repLst) {
            if (repLst?.Length > 0) {
                // 從邊一行開始寫數據（Excel模板Header行數）
                var _row = 1;
                var _ws = sheet;

                foreach (var item in repLst) {
                    // 戶口號碼
                    _ws.Cells[_row, 0].Value = item.wAgentCode_Display;
                    // 戶口姓名
                    _ws.Cells[_row, 1].Value = item.wAgentCodeName;
                    // 戶口身份
                    _ws.Cells[_row, 2].Value = item.wAgentIdentity;
                    // 需求編號
                    _ws.Cells[_row, 3].Value = item.wRequestNo;
                    //建立時間
                    _ws.Cells[_row, 4].Value = item.wCrtDt.ToString("yyyy-MM-dd HH:mm:ss");
                    // 酒店名稱
                    _ws.Cells[_row, 5].Value = item.wHotelName;
                    // 房間類型
                    _ws.Cells[_row, 6].Value = item.wRoomName;
                    // 大床房數量
                    _ws.Cells[_row, 7].Value = item.wBigBedQty;
                    // 雙床房數量
                    _ws.Cells[_row, 8].Value = item.wTwinBedQty;
                    // 套房1數量
                    _ws.Cells[_row, 9].Value = item.wSuiteRoom1Qty;
                    // 套房2數量
                    _ws.Cells[_row, 10].Value = item.wSuiteRoom2Qty;
                    // 套房3數量
                    _ws.Cells[_row, 11].Value = item.wSuiteRoom3Qty;
                    // 房間數量
                    _ws.Cells[_row, 12].Value = item.wBigBedQty + item.wTwinBedQty + item.wSuiteRoom1Qty + item.wSuiteRoom2Qty + item.wSuiteRoom3Qty;
                    // 入住天數
                    _ws.Cells[_row, 13].Value = item.wDayOfStay;
                    // 入住日期
                    _ws.Cells[_row, 14].Value = item.wStartDate.ToString("yyyy-MM-dd");
                    // 退房日期
                    _ws.Cells[_row, 15].Value = item.wEndDate.ToString("yyyy-MM-dd");
                    // 備註
                    _ws.Cells[_row, 16].Value = item.wRemark;
                    // 跟進部門
                    _ws.Cells[_row, 17].Value = item.wFollowedDept;
                    // 跟進人
                    _ws.Cells[_row, 18].Value = item.wFollowedUser;
                    // 跟進人電話
                    // _ws.Cells[_row, 19].Value = item.wFollowedUserTel;
                    // 要求人
                    _ws.Cells[_row, 19].Value = item.wApplyUser;
                    // 要求人電話
                    // _ws.Cells[_row, 21].Value = item.wApplyUserTel;
                    // 狀態
                    _ws.Cells[_row, 20].Value = item.wRepStatus;
                    // 金額
                    _ws.Cells[_row, 21].Value = item.wTotalAmount.ToString("#,##0.##");
                    // 已批核
                    _ws.Cells[_row, 22].Value = item.wIsApproved;
                    // 部門狀態
                    _ws.Cells[_row, 23].Value = item.wDeptStatus;
                    //最後修改時間
                    _ws.Cells[_row, 24].Value = item.wUpdDt.ToString("yyyy-MM-dd HH:mm:ss");

                    _row++;
                }
            }
        }

        private void InsertCopy(ExcelWorksheet sheet, int copyRow, int row, int startColumn, int endColumn) {
            var _ws = sheet;

            for (int i = startColumn; i < endColumn; i++) {
                _ws.Cells[row, i].Value = _ws.Cells[copyRow, i].Value; // 文字
                _ws.Cells[row, i].Style.Font = _ws.Cells[copyRow, i].Style.Font; // 字體
                _ws.Cells[row, i].Style.FillPattern = _ws.Cells[copyRow, i].Style.FillPattern; // 背景色
                _ws.Cells[row, i].Style.HorizontalAlignment = _ws.Cells[copyRow, i].Style.HorizontalAlignment; // 水平居中
                _ws.Cells[row, i].Style.VerticalAlignment = _ws.Cells[copyRow, i].Style.VerticalAlignment; // 垂直居中
            }
        }
    }
}
