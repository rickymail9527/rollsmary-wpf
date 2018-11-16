using CRM.Data.DataContext.ReportDataContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.Report;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Xml.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    class ExcelReportInfo {
        private string crmRptConnectionString = Properties.Settings.Default.CRMRptConnectionString;
        private ReportDataContext ReportDataContext => new ReportDataContext(crmRptConnectionString);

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
                    list = dc.GetRptBookingHeli(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pFDate, pRt.pTDate, pRt.pLangCode, ref pMsg).ToArray();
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
                    list = dc.GetRptBookingAirTicket(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pFDate, pRt.pTDate, pRt.pLangCode, ref pMsg).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptBookingAirTicket", e);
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
            var list = new List<GetRptCheckBookingExpenseResult[]>();
            try {
                // 匯出所有預訂
                if (string.IsNullOrWhiteSpace(pRt.pBookingType)) {
                    using (var _dc = this.ReportDataContext) {
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                        list.Add(_dc.GetRptCheckBookingExpense(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pBookingType, pRt.pFDate, pRt.pTDate, pRt.pLangCd).ToArray());
                    }
                } else {
                    // 多線程分開匯出指定預訂
                    Parallel.Invoke(pRt.pBookingType.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries).Select(bookingType => new Action(() => {
                        using (var _dc = this.ReportDataContext) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            list.Add(_dc.GetRptCheckBookingExpense(pRt.pAgentCodeIn, pRt.pDebitCounter, bookingType, pRt.pFDate, pRt.pTDate, pRt.pLangCd).ToArray());
                        }
                    })).ToArray());
                }

                //wBookingTypeCode, 
                //wRefNo, 
                //wDebitDt, 
                //wCurDateTime
                return list.SelectMany(lst => lst, (lst, item) => item).OrderBy(item => item.wRefNo).ThenBy(item => item.wDebitDt).ToArray();
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptCheckBookingExpense", e);
            }

            return null;
        }

        public GetRptCheckFlightBookingExpenseResult[] GetRptChecFlightkBookingExpense(GetRptCheckFlightBookingExpenseRt pRt, ref string pMsg) {
            GetRptCheckFlightBookingExpenseResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptCheckFlightBookingExpense(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pFDate, pRt.pTDate, pRt.pLangCd, ref pMsg).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptChecFlightkBookingExpense", e);
            }

            return list;
        }

        public GetRptFerryAllotmentTicketResult[] GetRptFerryAllotmentTicket(GetRptFerryAllotmentTicketRt pRt, ref string pMsg) {
            GetRptFerryAllotmentTicketResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptFerryAllotmentTicket(pRt.pAgentCodeIn, pRt.pTicketType, pRt.pTicketNo, pRt.pTicketClass, pRt.pTicketStaus, pRt.pFDate, pRt.pTDate, pRt.pLangCode, ref pMsg).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptFerryAllotmentTicket", e);
            }

            return list;
        }

        public GetRptHotelCheckInResult[] GetRptHotelCheckIn(GetRptHotelCheckInRt pRt, ref string pMsg) {
            GetRptHotelCheckInResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptHotelCheckIn(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pDebitCounterRegion, pRt.pHotelName, pRt.pAgencyRoom, pRt.pCheckInStatus, pRt.pFDate, pRt.pTDate, pRt.pLangCode, ref pMsg).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptHotelCheckIn", e);
            }

            return list;
        }

        public GetRptVoucherResult[] GetRptVoucher(GetRptVoucherRt pRt, ref string pMsg) {
            GetRptVoucherResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptVoucher(pRt.pAgentCodeIn, pRt.pDebitCounter, pRt.pVoucherType, pRt.pVoucherStatus, pRt.pVoucherNo, pRt.pFDate, pRt.pTDate, pRt.pLangCode, ref pMsg).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptVoucher", e);
            }

            return list;
        }

        public GetRptCounterLogResult[] GetRpteCounterLog(GetRptCounterLogRt pRt, ref string pMsg) {
            GetRptCounterLogResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRptCounterLog(pRt.pCounterRid, pRt.pFromDt, pRt.pToDt, pRt.pType, pRt.bLangCd).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptCounterLog", e);
            }

            return list;
        }

        public GetRptDeptRequestRoomResult[] GetRptDeptRequestRoom(string pXMLFilter, string pLangCd, ref string pMsg) {
            GetRptDeptRequestRoomResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    list = dc.GetRptDeptRequestRoom(XElement.Parse(pXMLFilter), pLangCd).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptDeptRequestRoom", e);
            }

            return list;
        }

        public GetRptDeptResponseRoomResult[] GetRptDeptResponseRoom(long[] pDeptReqRoomRidLst, string pLangCd, ref string pMsg) {
            GetRptDeptResponseRoomResult[] list = null;
            try {
                if (pDeptReqRoomRidLst?.Length > 0) {
                    var _xmlDeptReqRoom = $"<DataSet>{string.Join("", pDeptReqRoomRidLst.Select(rowid => $"<DeptReqRoom RowID=\"{rowid}\"/>"))}</DataSet>";

                    using (var dc = this.ReportDataContext) {
                        list = dc.GetRptDeptResponseRoom(XElement.Parse(_xmlDeptReqRoom), pLangCd).ToArray();
                    }
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptDeptResponseRoom", e);
            }

            return list;
        }

        public GetRptPurchaseResult[] GetRptPurchase(string pXMLFilter, string pLangCd, ref string pMsg) {
            GetRptPurchaseResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    list = dc.GetRptPurchase(XElement.Parse(pXMLFilter), pLangCd).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptPurchase", e);
            }

            return list;
        }

        public GetRptStockAdjustmentResult[] GetRptStockAdjustment(string pXMLFilter, string pLangCd, ref string pMsg) {
            GetRptStockAdjustmentResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    list = dc.GetRptStockAdjustment(XElement.Parse(pXMLFilter), pLangCd).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptStockAdjustment", e);
            }

            return list;
        }

        public GetRptStockSalesResult[] GetRptStockSales(string pXMLFilter, string pLangCd, ref string pMsg) {
            GetRptStockSalesResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    list = dc.GetRptStockSales(XElement.Parse(pXMLFilter), pLangCd).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptStockSales", e);
            }

            return list;
        }
    }
}
