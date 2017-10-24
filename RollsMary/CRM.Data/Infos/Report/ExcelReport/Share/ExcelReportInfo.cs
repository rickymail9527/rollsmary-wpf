using CRM.Data.DataContext.ReportDataContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.Report;
using System;
using System.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    class ExcelReportInfo {
        private string crmConnectionString = Properties.Settings.Default.CRMConnectionString;
        private ReportDataContext ReportDataContext => new ReportDataContext(crmConnectionString);

        public GetRptAdditionalExpensesResult[] GetRptAdditionalExpenses(GetRptAdditionalExpensesRt pRt, ref string pMsg) {
            GetRptAdditionalExpensesResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptAdditionalExpenses(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pRequestCounter, pRt.pExpenseType, pRt.pFDate, pRt.pTDate, pRt.pLangCode, ref pMsg).ToArray();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptAdditionalExpenses", e);
            }

            return list;
        }

        public GetRptBookingFerryResult[] GetRptBookingFerry(GetRptBookingFerryRt pRt, ref string pMsg) {
            GetRptBookingFerryResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptBookingFerry(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pRequestCounter, pRt.pFDate, pRt.pTDate, pRt.pTicketType, pRt.pRouteRid, pRt.pLangCode, ref pMsg).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptBookingFerry", e);
            }

            return list;
        }

        public GetRptBookingHeliResult[] GetRptBookingHeli(GetRptBookingHeliRt pRt, ref string pMsg) {
            GetRptBookingHeliResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptBookingHeli(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pRequestCounter, pRt.pFDate, pRt.pTDate, pRt.pSupplier, pRt.pRouteRid, pRt.pLangCode, ref pMsg).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptBookingHeli", e);
            }

            return list;
        }

        public GetRptBookingShowTicketResult[] GetRptBookingShowTicket(GetRptBookingShowTicketRt pRt, ref string pMsg) {
            GetRptBookingShowTicketResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptBookingShowTicket(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pRequestCounter, pRt.pFDate, pRt.pTDate, pRt.pTicketType, pRt.pSupplierRid, pRt.pLangCode, ref pMsg).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptBookingShowTicket", e);
            }

            return list;
        }

        public GetRptBookingAirTicketResult[] GetRptBookingAirTicket(GetRptBookingAirTicketRt pRt, ref string pMsg) {
            GetRptBookingAirTicketResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptBookingAirTicket(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pRequestCounter, pRt.pFDate, pRt.pTDate, pRt.pSupplierRid, pRt.pLangCode, ref pMsg).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptBookingShowTicket", e);
            }

            return list;
        }

        public GetRptBookingPrivatePlaneResult[] GetRptBookingPrivatePlane(GetRptBookingPrivatePlaneRt pRt, ref string pMsg) {
            GetRptBookingPrivatePlaneResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptBookingPrivatePlane(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pRequestCounter, pRt.pFDate, pRt.pTDate, pRt.pSupplierType, pRt.pSupplierRid, pRt.pLangCode, ref pMsg).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptBookingPrivatePlane", e);
            }

            return list;
        }

        public GetRptBookingPickupResult[] GetRptBookingPickup(GetRptBookingPickupRt pRt, ref string pMsg) {
            GetRptBookingPickupResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptBookingPickup(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pRequestCounter, pRt.pFDate, pRt.pTDate, pRt.pLangCode, ref pMsg).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptBookingPickup", e);
            }

            return list;
        }

        public GetRptBookingCheckInServiceResult[] GetRptBookingCheckInService(GetRptBookingCheckInServiceRt pRt, ref string pMsg) {
            GetRptBookingCheckInServiceResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptBookingCheckInService(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pRequestCounter, pRt.pFDate, pRt.pTDate, pRt.pLangCode, ref pMsg).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptBookingCheckInService", e);
            }

            return list;
        }

        public GetRptCheckBookingExpenseResult[] GetRptCheckBookingExpense(GetRptCheckBookingExpenseRt pRt, ref string pMsg) {
            GetRptCheckBookingExpenseResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //list = dc.GetRptCheckBookingExpense(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pFDate, pRt.pTDate, pRt.pLangCode, ref pMsg).ToArray();
                    // 暫時用住 distinct 先, 飛機, 直昇機要諗下個結構實質上要點做
                    list = dc.GetRptCheckBookingExpense(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pBookingType, pRt.pFDate, pRt.pTDate, pRt.pLangCode, ref pMsg).Distinct().ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptCheckBookingExpense", e);
            }

            return list;
        }
    }
}
