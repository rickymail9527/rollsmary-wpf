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
                    list = dc.GetHotel_Report(pRt.pLangCd).ToList();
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

        public List<GetCompanyLstForReportResult> GetCompanyLst(GetCompanyLstRt pRt, ref string pMsg) {
            List<GetCompanyLstForReportResult> list = null;
            try {
                using (var dc = new ReportDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetCompanyLstForReport().ToList();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ReportInfo.GetCompanyLst", e);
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

            var result = this.ExportToExcel<DeptRequestRoomReport>(@params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetPurchaseReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel<PurchaseReport>(@params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetStockAdjustmentReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel<StockAdjustmentReport>(@params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetStockSalesReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel<StockSalesReport>(@params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetStockMovementReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel<StockMovementReport>(@params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetTaskSheetReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel<TaskSheetReport>(@params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetGiftReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel<GiftReport>(@params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetComplaintReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel<ComplaintReport>(@params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetAdvicetReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel<AdviceReport>(@params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetPointsTradingReport(string pXMLFilter, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel<PointsTrandingReport>(@params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetCorpEventReport(string @pXMLFilter, string @pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pXMLFilter", $"{pXMLFilter}");
            @params.Add("pLangCd", $"{pLangCd}");

            var result = this.ExportToExcel<CorpEventReport>(@params);
            pMsg = result.Item1;
            return result.Item2;
        }

        public byte[] GetDeptRequestRoomProgressReport(DateTime pDate, string pLangCd, ref string pMsg) {
            var @params = new NameValueCollection();
            @params.Add("pDate", $"{pDate}");
            @params.Add("pLangCd", $"{pLangCd}");
            var result = this.ExportToExcel<DeptRequestRoomReport>(@params);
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
            switch (pReportName?.Trim().ToUpper()) {
                case "ADDITIONALEXPENSESRPT":
                    return this.ExportToExcel<AdditionalExpensesReport>(@params);
                case "FERRYTICKETRPT":
                    return this.ExportToExcel<BookingFerryReport>(@params);
                case "HELIRPT":
                    return this.ExportToExcel<BookingHeliReport>(@params);
                case "SHOWTICKETRPT":
                    return this.ExportToExcel<BookingShowTicketReport>(@params);
                case "AIRTICKETRPT":
                    return this.ExportToExcel<BookingAirTicketReport>(@params);
                case "PRIVATEPLANERPT":
                    return this.ExportToExcel<BookingPrivatePlaneReport>(@params);
                case "PICKUPSERVICERPT":
                    return this.ExportToExcel<BookingPickupReport>(@params);
                case "CHECKINSERVICERPT":
                    return this.ExportToExcel<BookingCheckInServiceReport>(@params);
                case "CHECKBOOKINGEXPENSERPT":
                    return this.ExportToExcel<CheckBookingExpenseReport>(@params);
                case "CHECKFLIGHTBOOKINGEXPENSERPT":
                    return this.ExportToExcel<CheckFlightBookingExpenseReport>(@params);
                case "HOTELCHECKINRPT":
                    return this.ExportToExcel<HotelCheckInReport>(@params);
                case "VOUCHERRPT":
                    return this.ExportToExcel<VoucherReport>(@params);
                case "FERRYALLOTMENTTICKETRPT":
                    return this.ExportToExcel<FerryAllotmentTicketReport>(@params);
                case "SERVERCOUNTERLOGRPT":
                    return this.ExportToExcel<ServiceCounterLogReport>(@params);
                case "DEPTREQUESTROOMSUMMARYRPT":
                    return this.ExportToExcel<DeptRequestRoomSummaryReport>(@params);
                case "DEPTREQUESTROOMROLLINGRPT":
                    return this.ExportToExcel<DeptRequestRoomRollingReport>(@params);
                case "SUNCRM_GETDEPTROOMSUMMARYRPT":
                    return this.ExportToExcel<SUNCRM_DeptRoomSummaryReport>(@params);
                case "DEPTREQUESTROOMPROGRESSRPT":
                    return this.ExportToExcel<DeptRequestRoomProgressReport>(@params);
                case "HOTELROOMPRICERPT":
                    return this.ExportToExcel<HotelRoomPriceReport>(@params);
                default:
                    return new Tuple<string, byte[]>($"Invalid Report Type \'{pReportName}\'", null);
            }
        }

        /// <summary>
        /// try to export to excel
        /// </summary>
        /// <param name="pReportName">report type</param>
        /// <param name="params">report params</param>
        /// <returns>item1-->report message, item2 -->excel report data</returns>
        private Tuple<string, byte[]> ExportToExcel<T>(NameValueCollection @params) where T : ExcelReport.ExcelReport, IExcelReport {
            var report = Activator.CreateInstance(typeof(T), @params) as IExcelReport;

            return report.Export();
        }
    }
}
