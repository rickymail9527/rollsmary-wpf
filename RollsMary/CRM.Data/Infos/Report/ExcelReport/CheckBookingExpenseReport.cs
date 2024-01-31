using System;
using System.Collections.Specialized;
using System.Diagnostics;
using System.IO;
using System.Linq;
using CRM.Data.DataContext.ReportDataContext;
using CRM.Data.RequestModels.Report;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;

namespace CRM.Data.Infos.Report.ExcelReport {
    public sealed class CheckBookingExpenseReport : ExcelReport, IExcelReport {
        public CheckBookingExpenseReport(NameValueCollection valueCollection) : base(valueCollection) {
        }

        public Tuple<string, byte[]> Export() {
            string msg = "OK";
            byte[] buffer = null;
            var @params = this.ValueCollection;
            if (@params?.AllKeys.Any() != true) {
                msg = "There is no params.";
            } else if (!@params.AllKeys.Contains("pReport") || string.IsNullOrWhiteSpace(@params["pReport"])) {
                msg = "The param of {pReport} is required.";
            } else if (!@params.AllKeys.Contains("pLangCode") || string.IsNullOrWhiteSpace(@params["pLangCode"])) {
                msg = "The param of {pLangCode} is required.";
            } else if (!@params.AllKeys.Contains("pCompMainNo") || !@params["pCompMainNo"].IsNumber()) {
                msg = "The param of {pCompMainNo} is empty or invalid";
            } else if (!@params.AllKeys.Contains("pFDate") || !@params["pFDate"].IsDateTime()) {
                msg = "The param of {pFDate} is empty or invalid";
            } else if (!@params.AllKeys.Contains("pTDate") || !@params["pTDate"].IsDateTime()) {
                msg = "The param of {pTDate} is empty or invalid";
            } else if (!@params.AllKeys.Contains("pDebitCounter") || string.IsNullOrWhiteSpace(@params["pDebitCounter"])) {
                msg = Lang.msgOneOrMoreDebitCounterRequest;
            } else if (!@params.AllKeys.Contains("pBookingType") || string.IsNullOrWhiteSpace(@params["pBookingType"])) {
                msg = Lang.msgOneOrMoreBookingTypeRequest;
            } else {
                //報表類型
                string pReport = @params["pReport"];
                //語言
                string pLangCode = @params["pLangCode"];
                //場館
                int pCompMainNo = int.Parse(@params["pCompMainNo"]);
                //戶口
                string pAgentCodeIn = @params.AllKeys.Contains("pAgentCodeIn") ? @params["pAgentCodeIn"] : null;
                //使用戶口
                string pReqAgentCodeIn = @params.AllKeys.Contains("pReqAgentCodeIn") ? @params["pReqAgentCodeIn"] : null;
                //扣數櫃檯
                string pDebitCounter = @params["pDebitCounter"];
                //預訂類型
                string pBookingType = @params["pBookingType"];
                //扣數日期開始
                DateTime pFDate = DateTime.Parse(@params["pFDate"]).Date;
                //扣數日期結束
                DateTime pTDate = DateTime.Parse(@params["pTDate"]).Date;

                //扣數日期開始不能大於扣數日期結束
                if (pTDate.Subtract(pFDate).TotalDays < 0) {
                    msg = "The {pTDate} must equal or greater than {pFDate}.";
                } else {
                    buffer = this.Export(pReport, pCompMainNo, pAgentCodeIn, pReqAgentCodeIn, pDebitCounter, pBookingType, pFDate, pTDate, pLangCode, ref msg);
                }
            }

            return new Tuple<string, byte[]>(msg, buffer);
        }

        private byte[] Export(string pReport, int pCompMainNo, string pAgentCodeIn, string pReqAgentCodeIn, string pDebitCounter, string pBookingType, DateTime pFDate, DateTime pTDate, string pLangCode, ref string msg) {
            var pRt = new GetRptCheckBookingExpenseRt {
                pAgentCodeIn = pAgentCodeIn,
                pReqAgentCodeIn = pReqAgentCodeIn,
                pDebitCounter = pDebitCounter,
                pBookingType = pBookingType,
                pFDate = pFDate,
                pTDate = pTDate,
                pLangCd = pLangCode,
                bDelayTime = (int)TimeSpan.FromMinutes(5).TotalMilliseconds
            };

            var _sw = new Stopwatch();
            var _time = new TimeSpan();
            _sw.Start();
            var list = new ExcelReportInfo().GetRptCheckBookingExpense(pRt, ref msg);
            _time = _sw.Elapsed;
            _sw.Restart();
            byte[] buffer = (msg == "OK" && list?.Any() == true) ? this.GemboxExport(pReport, list, ref msg) : null;
            _time = _sw.Elapsed;
            _sw.Stop();

            return buffer;
        }

        private byte[] GemboxExport(string pReport, GetRptCheckBookingExpenseResult[] list, ref string msg) {
            var _xlsx = "CheckBookingExpenseRpt.xlsx";
            var _xlsxPath = Path.Combine(currDirectory, "ExcelTemplate", _xlsx);
            if (!File.Exists(_xlsxPath)) {
                msg = $"The template file {{{_xlsx}}} doesn't find.";
                return null;
            } else {
                var now = DateTime.Now.ToString("yyyy/MM/dd HH:mm:ss");
                using (var _ms = new MemoryStream(File.ReadAllBytes(_xlsxPath))) {
                    var excel = ExcelFile.Load(_ms, LoadOptions.XlsxDefault);

                    //int i = 0;
                    //int pageSize = 35000;

                    //while (++i <= Math.Ceiling(list.Length * 1.0 / pageSize)) {
                    //    var ws = excel.Worksheets.AddCopy($"{excel.Worksheets[0].Name}{i}", excel.Worksheets[0]);
                    //    ws.Cells["B2"].Value = now;
                    //}

                    //excel.Worksheets.Remove(0);

                    //i = 0;
                    //while (i < excel.Worksheets.Count) {
                    //    var ws = excel.Worksheets[i++];

                    var row = 2;
                    var ws = excel.Worksheets[0];
                    ws.Cells["B2"].Value = now;

                    foreach (var item in list) {
                        row++;

                        //預訂類型
                        ws.Cells[row, 0].Value = item.wBookingType;
                        //訂單編號
                        ws.Cells[row, 1].Value = item.wRefNo;
                        //扣數日期
                        ws.Cells[row, 2].Value = item.wDebitDt?.ToString("yyyy-MM-dd");
                        //扣數場館
                        ws.Cells[row, 3].Value = item.wDebitCounterName;
                        //要求場館
                        ws.Cells[row, 4].Value = item.wReqCounterName;
                        //扣數戶口
                        ws.Cells[row, 5].Value = item.wDebitAgentCode;
                        //扣數戶口名稱
                        ws.Cells[row, 6].Value = item.wDebitAgentName;
                        //使用戶口
                        ws.Cells[row, 7].Value = item.wReqAgentCode;
                        //使用戶口名稱
                        ws.Cells[row, 8].Value = item.wReqAgentName;
                        //供應商
                        ws.Cells[row, 9].Value = item.wTranvalAgencyName;
                        //付款方式
                        ws.Cells[row, 10].Value = item.wPayMethod;
                        //單號
                        ws.Cells[row, 11].Value = item.wOrderNo;
                        //現金單號
                        ws.Cells[row, 12].Value = item.wReceiptNo;
                        //總值
                        ws.Cells[row, 13].Value = item.wAmountActual_CRM;
                        //消費額
                        ws.Cells[row, 14].Value = item.wAmount;
                        //總成本
                        ws.Cells[row, 15].Value = item.wTotalCost;
                        //日期(自動換行)
                        ws.Cells[row, 16].Value = item.wDateString;
                        ws.Cells[row, 16].Style.WrapText = true;
                        //數量
                        ws.Cells[row, 17].Value = item.wQuantity;
                        //航線(自動換行)
                        ws.Cells[row, 18].Value = item.wRouteString;
                        ws.Cells[row, 18].Style.WrapText = true;
                        //船票類型
                        ws.Cells[row, 19].Value = item.wTicketType;
                        //酒店
                        ws.Cells[row, 20].Value = item.wHotel;
                        // OP#1049 人數
                        ws.Cells[row, 21].Value = (item.wOccupancy is null) ? 0 : item.wOccupancy;
                        //明細(自動換行)
                        ws.Cells[row, 22].Value = item.wDetail;
                        ws.Cells[row, 22].Style.WrapText = true;
                        //客人(自動換行)
                        ws.Cells[row, 23].Value = item.wCustomer;
                        ws.Cells[row, 23].Style.WrapText = true;
                        //客人(英文)(自動換行)
                        ws.Cells[row, 24].Value = item.wCustomerEName;
                        ws.Cells[row, 24].Style.WrapText = true;
                        //訂單狀態
                        ws.Cells[row, 25].Value = item.wBookingStatus;
                        //備註(自動換行)
                        ws.Cells[row, 26].Value = item.wRemark;
                        ws.Cells[row, 26].Style.WrapText = true;
                        //相關訂務
                        ws.Cells[row, 27].Value = item.wRelatedBookingRefNo;
                        //取消原因
                        ws.Cells[row, 28].Value = item.wCancelReason;
                        //跟進部門
                        ws.Cells[row, 29].Value = item.wFollowedDeptName;
                        //跟進同事
                        ws.Cells[row, 30].Value = item.wFollowedStaffName;
                        //代訂人
                        ws.Cells[row, 31].Value = item.wAsstBooker;
                        //確認戶主/授權人
                        ws.Cells[row, 32].Value = item.wApprovalAgentName;
                        //活動代碼
                        ws.Cells[row, 33].Value = item.wEventCode;
                        //要求部門
                        ws.Cells[row, 34].Value = item.wReqDeptName;
                        //要求同事
                        ws.Cells[row, 35].Value = item.wReqStaffName;
                        // 要求同事ID
                        ws.Cells[row, 36].Value = item.wReqStaffID;
                        //黑卡
                        ws.Cells[row, 37].Value = item.wUseBlackCard;
                        //旅遊套票
                        ws.Cells[row, 38].Value = item.wTravelPkgRefNo;
                        //消費分類
                        ws.Cells[row, 39].Value = item.wExpCategory;
                        //ORDER數
                        ws.Cells[row, 40].Value = item.wSameDebitDtCnt;
                        //按金
                        ws.Cells[row, 41].Value = item.wIsDeposit;
                        //創建日期
                        ws.Cells[row, 42].Value = item.wCrtDt?.ToString("yyyy-MM-dd HH:mm:ss");
                        
                    }

                    return ExportExcelStream(excel);
                }
                //}
            }
        }
    }
}
