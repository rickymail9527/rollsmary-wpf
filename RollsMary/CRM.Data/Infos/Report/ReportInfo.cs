using CRM.Data.DataContext.ReportDataContext;
using CRM.Data.Helpers;
using CRM.Data.Infos.Report.ExcelReport;
using CRM.Data.RequestModels.Report;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Web;

namespace CRM.Data.Infos.Report {
    public class ReportInfo {
        private string rollsmaryConnectionString = Properties.Settings.Default.RollsMaryConnectionString;
        private string crmConnectionString = Properties.Settings.Default.CRMConnectionString;

        public List<GetTravelAgencyList_ReportResult> GetTravelAgencyList(GetTravelAgencyList_ReportRt pRt, ref string pMsg) {
            List<GetTravelAgencyList_ReportResult> list = null;
            try {
                using (var dc = new ReportDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetTravelAgencyList_Report(pRt.pwCode, pRt.pName, pRt.pStatus).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ReportInfo.GetTravelAgencyList", e);
            }

            return list;
        }

        public List<GetExpenseType_ReportResult> GetExpenseType(GetExpenseType_ReportRt pRt, ref string pMsg) {
            List<GetExpenseType_ReportResult> list = null;
            try {
                using (var dc = new ReportDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetExpenseType_Report(pRt.pwExpenseCategory, pRt.pwCode, pRt.pName, pRt.pStatus, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ReportInfo.GetExpenseType", _ex);
            }

            return list;
        }

        public List<GetHotel_ReportResult> GetHotel(GetHotel_ReportRt pRt, ref string pMsg) {
            List<GetHotel_ReportResult> list = null;
            try {
                using (var dc = new ReportDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetHotel_Report(pRt.pStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ReportInfo.GetHotel", e);
            }

            return list;
        }

        public List<GetRoute_ReportResult> GetRoute(GetRoute_ReportRt pRt, ref string pMsg) {
            List<GetRoute_ReportResult> list = null;
            try {
                using (var dc = new ReportDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRoute_Report(pRt.pwRouteFrom, pRt.pwRouteTo, pRt.pwVehicle, pRt.pwStatus, pRt.bPageSize, pRt.bPageNum, pRt.pwLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ReportInfo.GetRoute", e);
            }

            return list;
        }

        public List<GetCRMReportLstResult> GetCRMReportLst(GetCRMReportLstRt pRt, ref string pMsg) {
            List<GetCRMReportLstResult> list = null;
            try {
                using (var dc = new ReportDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetCRMReportLst(pRt.bUsrId, ref pMsg).ToList();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ReportInfo.GetCRMReportLst", e);
            }

            return list;
        }

        public List<GetParamListResult> GetFilterParamList(GetFilterParamLstRt pRt, ref string pMsg) {
            List<GetParamListResult> list = null;
            try {
                using (var dc = new ReportDataContext(rollsmaryConnectionString)) {
                    list = dc.GetParamList(pRt.pFunctionCd, ref pMsg).ToList();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ReportInfo.GetFilterParamList", e);
            }

            return list;
        }

        public List<GetServiceCounterResult> GetServiceCounter(GetServiceCounterRt pRt, ref string pMsg) {
            List<GetServiceCounterResult> list = null;
            try {
                using (var dc = new ReportDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetServiceCounter(pRt.pDefaultHotelCode, pRt.pRegion, pRt.pName, pRt.pStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ReportInfo.GetServiceCounter", e);
            }

            return list;
        }

        public List<GetEventLst_ReportResult> GetEventLst(GetEventLstRt pRt, ref string pMsg) {
            List<GetEventLst_ReportResult> list = null;
            try {
                using (var dc = new ReportDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetEventLst_Report(pRt.pLangCd).ToList();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ReportInfo.GetEventLst", e);
            }

            return list;
        }

        public string GetAccessToken(GetAccessTokenRt pRt, ref string pMsg) {
            string token = Guid.NewGuid().ToString();
            try {
                string msg = string.Empty;
                using (var dc = new ReportDataContext(rollsmaryConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    dc.SetTokenInsert(token, DateTime.UtcNow.AddHours(8), "Y", pRt.bUsrId, pRt.pParam, pRt.bIp, ref msg);
                }
                pMsg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ReportInfo.GetAccessToken", e);

                token = null;
            }

            return token;
        }

        private string UseAccessToken(string bToken, bool remove, out string pMsg) {
            string param = string.Empty;
            try {
                string msg = string.Empty;
                using (var dc = new ReportDataContext(rollsmaryConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    dc.GetUseAccessToken(bToken, remove ? "Y" : "N", DateTime.Now, string.Empty, string.Empty, ref param, ref msg);
                }
                pMsg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ReportInfo.UseAccessToken", _ex);
                param = null;
            }

            return param;
        }

        public byte[] GetExcelReport(string bToken, out string msg) {
            string param = this.UseAccessToken(bToken, true, out msg);
            if (msg == "OK" && !string.IsNullOrWhiteSpace(param)) {
                var @params = HttpUtility.ParseQueryString(param);
                var reportName = @params["pReport"] is string ? @params["pReport"].ToString() : null;
                var result = this.ExportToExcel(reportName, @params);
                msg = result.Item1;
                return result.Item2;
            }

            return null;
        }

        public byte[] GetDeptRequestRoomReport(DateTime pDate, string pRptName, string pCompanyName, string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pDate", $"{pDate}");
            @params.Add("pRptName", $"{pRptName}");
            @params.Add("pCompanyName", $"{pCompanyName}");
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel("DEPTREQROOM", @params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetPurchaseReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel("PURCHASE", @params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetStockAdjustmentReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel("STOCKADJUSTMENT", @params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetStockSalesReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel("STOCKSALES", @params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetStockMovementReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel("STOCKMOVEMENT", @params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetTaskSheetReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel("TASKSHEET", @params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetGiftReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel("GIFT", @params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetComplaintReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel("COMPLAINT", @params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetAdvicetReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel("ADVICE", @params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetPointsTradingReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel("POINTSTRADING", @params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetCorpEventReport(string @pXMLFilter, string @pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel("CORPEVENT", @params);
            pMsg = result.Item1;
            return result.Item2;
        }

        /// <summary>
        /// try to export to excel
        /// </summary>
        /// <param name="pReportName">report type</param>
        /// <param name="params">report params</param>
        /// <returns>item1-->report message, item2 -->excel report data</returns>
        private Tuple<string, byte[]> ExportToExcel(string pReportName, NameValueCollection @params) {
            IExcelReport report = null;
            switch (pReportName?.Trim().ToUpper()) {
                case "ADDITIONALEXPENSESRPT":
                    report = new AdditionalExpensesReport(@params);
                    break;
                case "FERRYTICKETRPT":
                    report = new BookingFerryReport(@params);
                    break;
                case "HELIRPT":
                    report = new BookingHeliReport(@params);
                    break;
                case "SHOWTICKETRPT":
                    report = new BookingShowTicketReport(@params);
                    break;
                case "AIRTICKETRPT":
                    report = new BookingAirTicketReport(@params);
                    break;
                case "PRIVATEPLANERPT":
                    report = new BookingPrivatePlaneReport(@params);
                    break;
                case "PICKUPSERVICERPT":
                    report = new BookingPickupReport(@params);
                    break;
                case "CHECKINSERVICERPT":
                    report = new BookingCheckInServiceReport(@params);
                    break;
                case "CHECKBOOKINGEXPENSERPT":
                    report = new CheckBookingExpenseReport(@params);
                    break;
                case "CHECKFLIGHTBOOKINGEXPENSERPT":
                    report = new CheckFlightBookingExpenseReport(@params);
                    break;
                case "HOTELCHECKINRPT":
                    report = new HotelCheckInReport(@params);
                    break;
                case "VOUCHERRPT":
                    report = new VoucherReport(@params);
                    break;
                case "FERRYALLOTMENTTICKETRPT":
                    report = new FerryAllotmentTicketReport(@params);
                    break;
                case "SERVERCOUNTERLOGRPT":
                    report = new ServiceCounterLogReport(@params);
                    break;
                case "DEPTREQROOM":
                    report = new DeptRequestRoomReport(@params);
                    break;
                case "DEPTREQUESTROOMSUMMARYRPT":
                    report = new DeptRequestRoomSummaryReport(@params);
                    break;
                case "PURCHASE":
                    report = new PurchaseReport(@params);
                    break;
                case "STOCKADJUSTMENT":
                    report = new StockAdjustmentReport(@params);
                    break;
                case "STOCKSALES":
                    report = new StockSalesReport(@params);
                    break;
                case "STOCKMOVEMENT":
                    report = new StockMovementReport(@params);
                    break;
                case "TASKSHEET":
                    report = new TaskSheetReport(@params);
                    break;
                case "GIFT":
                    report = new GiftReport(@params);
                    break;
                case "COMPLAINT":
                    report = new ComplaintReport(@params);
                    break;
                case "ADVICE":
                    report = new AdviceReport(@params);
                    break;
                case "POINTSTRADING":
                    report = new PointsTrandingReport(@params);
                    break;
                case "CORPEVENT":
                    report = new CorpEventReport(@params);
                    break;
                default:
                    break;
            }

            return report != null ? report.Export() : new Tuple<string, byte[]>($"Invalid Report Type \'{pReportName}\'", null);
        }
    }
}
