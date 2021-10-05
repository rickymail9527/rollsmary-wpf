using CRM.Data.DataContext.ReportDataContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.Report;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Xml.Linq;

namespace CRM.Data.Infos.Report.ExcelReport {
    public class ExcelReportInfo {
        private string crmRptConnectionString = Properties.Settings.Default.CRMRptConnectionString;
        private string imRptConnectionString = Properties.Settings.Default.IMConnectionString;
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
                        list.Add(_dc.GetRptCheckBookingExpense(pRt.pAgentCodeIn, pRt.pReqAgentCodeIn, pRt.pDebitCounter, pRt.pBookingType, pRt.pFDate, pRt.pTDate, pRt.pLangCd).ToArray());
                    }
                } else {
                    // 多線程分開匯出指定預訂
                    Parallel.Invoke(pRt.pBookingType.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries).Select(bookingType => new Action(() => {
                        using (var _dc = this.ReportDataContext) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            list.Add(_dc.GetRptCheckBookingExpense(pRt.pAgentCodeIn, pRt.pReqAgentCodeIn, pRt.pDebitCounter, bookingType, pRt.pFDate, pRt.pTDate, pRt.pLangCd).ToArray());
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
            GetRptDeptRequestRoomChatMessageResult[] msgLst = null;
            try {
                using (var dc = this.ReportDataContext) {
                    list = dc.GetRptDeptRequestRoom(XElement.Parse(pXMLFilter), pLangCd).ToArray();
                }

                if (list?.Length > 0) {
                    var _xmlDeptReqRoom = $"<DataSet>{string.Join("", list.Select(item => $"<DeptReqRoom RowID=\"{item.RowID}\" wRequestNo=\"{item.wRequestNo}\"/>"))}</DataSet>";

                    using (var dc = new ReportDataContext(imRptConnectionString)) {
                        msgLst = dc.GetRptDeptRequestRoomChatMessage(XElement.Parse(_xmlDeptReqRoom)).ToArray();
                    }
                }

                // 2019-01-02： CRM_IM的db部署在另外一台服務器，不可以直接這樣取數據，要在code再call CRM_IM的sp取數據
                if (list?.Length > 0 && msgLst?.Length > 0) {
                    foreach (var item in list) {
                        item.wChatMessage = msgLst.FirstOrDefault(x => x.RowID == item.RowID)?.wChatMessage ?? string.Empty;
                    }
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

        /// <summary>
        /// 特別事件派房報表
        /// </summary>
        /// <param name="pEventRid"></param>
        /// <param name="pLangCd"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public GetRptDeptRequestRoomSummaryResult[] GetRptDeptRequestRoomSummary(long? pEventRid, string pLangCd, ref string pMsg) {
            GetRptDeptRequestRoomSummaryResult[] _lst = null;

            try {
                var _errCode = default(int?);
                var _errMsg = string.Empty;

                using (var dc = this.ReportDataContext) {
                    _lst = dc.GetRptDeptRequestRoomSummary(pEventRid, pLangCd, ref _errCode, ref _errMsg).ToArray();
                }

                pMsg = _errMsg ?? "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptDeptRequestRoomSummary", e);
            }

            return _lst;
        }

        /// <summary>
        /// 部門酒店訂房入住期間轉碼報表
        /// </summary>
        /// <param name="pFilterXML"></param>
        /// <param name="pLangCd"></param>
        /// <param name="pErrMsg"></param>
        /// <returns></returns>
        public GetRptDeptRequestRoomRollingResult[] GetRptDeptRequestRoomRolling(string pFilterXML, string pLangCd, ref string pErrMsg) {
            GetRptDeptRequestRoomRollingResult[] list = null;
            try {
                var _errCode = default(int?);
                var _errMsg = string.Empty;

                using (var dc = this.ReportDataContext) {
                    list = dc.GetRptDeptRequestRoomRolling(XElement.Parse(pFilterXML), pLangCd, ref _errCode, ref _errMsg).ToArray();
                }

                pErrMsg = string.IsNullOrWhiteSpace(_errMsg) ? "OK" : _errMsg;
            } catch (Exception e) {
                pErrMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptDeptRequestRoomRolling", e);
            }

            return list;
        }

        /// <summary>
        /// OP#32072，部门酒店房額報表
        /// </summary>
        /// <param name="pFilterXML"></param>
        /// <param name="pLangCd"></param>
        /// <param name="pErrMsg"></param>
        /// <returns></returns>
        public SUNCRM_GetRptDeptRoomSummaryResult[] SUNCRM_GetRptDeptRoomSummary(string pFilterXML, string pLangCd, ref string pErrMsg) {
            SUNCRM_GetRptDeptRoomSummaryResult[] _lst = null;

            try {
                var _errCode = default(int?);
                var _errMsg = string.Empty;

                using (var dc = this.ReportDataContext) {
                    _lst = dc.SUNCRM_GetRptDeptRoomSummary(XElement.Parse(pFilterXML), pLangCd, ref _errCode, ref _errMsg).ToArray();
                }

                pErrMsg = string.IsNullOrWhiteSpace(_errMsg) ? "OK" : _errMsg;
            } catch (Exception e) {
                pErrMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.SUNCRM_GetRptDeptRoomSummary", e);
            }

            return _lst;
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

        public GetRptStockMovementResult[] GetRptStockMovement(string pXMLFilter, string pLangCd, ref string pMsg) {
            GetRptStockMovementResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    list = dc.GetRptStockMovement(XElement.Parse(pXMLFilter), pLangCd).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptStockMovement", e);
            }

            return list;
        }

        public GetRptTaskSheetResult[] GetRptTaskSheet(string pXMLFilter, string pLangCd, ref string pMsg) {
            GetRptTaskSheetResult[] _lst = null;
            try {
                var _xmlFilter = XElement.Parse(pXMLFilter);

                var pAgentCodeIn = _xmlFilter.Attribute("pAgentCodeIn").Value;
                var pDeptCd = _xmlFilter.Attribute("pDeptCd").Value;
                var pCounterRid = _xmlFilter.Attribute("pCounterRid").Value;
                var pFromDate = _xmlFilter.Attribute("pFromDate").Value;
                var pToDate = _xmlFilter.Attribute("pToDate").Value;
                var pTaskSheetStatus = _xmlFilter.Attribute("pTaskSheetStatus").Value;

                using (var dc = this.ReportDataContext) {
                    _lst = dc.GetRptTaskSheet(
                        pAgentCodeIn,
                        pDeptCd,
                        pCounterRid,
                        pFromDate.TryParse(default(DateTime?)),
                        pToDate.TryParse(default(DateTime?)),
                        pTaskSheetStatus,
                        pLangCd
                    ).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptTaskSheet", e);
            }

            return _lst;
        }

        public GetRptGiftResult[] GetRptGift(string pXMLFilter, string pLangCd, ref string pMsg) {
            GetRptGiftResult[] _lst = null;

            try {
                var _xmlFilter = XElement.Parse(pXMLFilter);

                var pAgentCodeIn = _xmlFilter.Attribute("pAgentCodeIn").Value;
                var pDateFrom = _xmlFilter.Attribute("pDateFrom").Value;
                var pDateTo = _xmlFilter.Attribute("pDateTo").Value;
                var pReqCounterRid = _xmlFilter.Attribute("pReqCounterRid").Value;
                var pType = _xmlFilter.Attribute("pType").Value;
                var pDeptCd = _xmlFilter.Attribute("pDeptCd").Value;
                var pReasonCd = _xmlFilter.Attribute("pReasonCd").Value;
                var pIsReceived = _xmlFilter.Attribute("pIsReceived").Value;
                var pStatus = _xmlFilter.Attribute("pStatus").Value;

                using (var dc = this.ReportDataContext) {
                    _lst = dc.GetRptGift(
                        pAgentCodeIn,
                        pDateFrom.TryParse(default(DateTime?)),
                        pDateTo.TryParse(default(DateTime?)),
                        pReqCounterRid.TryParse(default(long?)),
                        pType,
                        pDeptCd,
                        pReasonCd,
                        pIsReceived?.FirstOrDefault(),
                        pStatus?.FirstOrDefault(),
                        pLangCd
                    ).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptGift", e);
            }

            return _lst;
        }

        public GetRptComplaintResult[] GetRptComplaint(string pXMLFilter, string pLangCd, ref string pMsg) {
            GetRptComplaintResult[] _lst = null;

            try {
                var _xmlFilter = XElement.Parse(pXMLFilter);

                var pRefNo = _xmlFilter.Attribute("pRefNo").Value;
                var pAgentCodeIn = _xmlFilter.Attribute("pAgentCodeIn").Value;
                var pFromDate = _xmlFilter.Attribute("pFromDate").Value;
                var pToDate = _xmlFilter.Attribute("pToDate").Value;
                var pComplaintStatus = _xmlFilter.Attribute("pComplaintStatus").Value;
                var pStatus = _xmlFilter.Attribute("pStatus").Value;

                using (var dc = this.ReportDataContext) {
                    _lst = dc.GetRptComplaint(
                        pRefNo,
                        pAgentCodeIn,
                        pFromDate.TryParse(default(DateTime?)),
                        pToDate.TryParse(default(DateTime?)),
                        pComplaintStatus,
                        pStatus?.FirstOrDefault(),
                        pLangCd
                    ).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptComplaint", e);
            }

            return _lst;
        }

        public GetRptAdviceResult[] GetRptAdvice(string pXMLFilter, string pLangCd, ref string pMsg) {
            GetRptAdviceResult[] _lst = null;

            try {
                var _xmlFilter = XElement.Parse(pXMLFilter);

                var pDeptCd = _xmlFilter.Attribute("pDeptCd").Value;
                var pFromDate = _xmlFilter.Attribute("pFromDate").Value;
                var pToDate = _xmlFilter.Attribute("pToDate").Value;
                var pAdviceStatus = _xmlFilter.Attribute("pAdviceStatus").Value;

                using (var dc = this.ReportDataContext) {
                    _lst = dc.GetRptAdvice(
                        pDeptCd,
                        pFromDate.TryParse(default(DateTime?)),
                        pToDate.TryParse(default(DateTime?)),
                        pAdviceStatus,
                        pLangCd
                    ).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptAdvice", e);
            }

            return _lst;
        }

        /// <summary>
        /// 積分買賣記錄
        /// </summary>
        /// <param name="pXMLFilter"></param>
        /// <param name="pLangCd"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public GetRptPointsTradingResult[] GetRptPointsTrading(string pXMLFilter, string pLangCd, ref string pMsg) {
            GetRptPointsTradingResult[] _lst = null;

            try {
                var _xmlFilter = XElement.Parse(pXMLFilter);

                var pAgentCodeIn = _xmlFilter.Attribute("pAgentCodeIn").Value;
                var pTradingStatus = _xmlFilter.Attribute("pTradingStatus").Value;
                var pTradingType = _xmlFilter.Attribute("pTradingType").Value;
                var pFromDateTime = _xmlFilter.Attribute("pFromDateTime").Value;
                var pToDateTime = _xmlFilter.Attribute("pToDateTime").Value;
                var pStatus = _xmlFilter.Attribute("pStatus").Value;
                var pPageSize = _xmlFilter.Attribute("pPageSize").Value;
                var pPageNum = _xmlFilter.Attribute("pPageNum").Value;

                using (var dc = this.ReportDataContext) {
                    _lst = dc.GetRptPointsTrading(
                        pAgentCodeIn,
                        pTradingStatus,
                        pTradingType,
                        pFromDateTime.TryParse(default(DateTime?)),
                        pToDateTime.TryParse(default(DateTime?)),
                        pLangCd,
                        pStatus?.FirstOrDefault(),
                        pPageSize.TryParse(default(int?)),
                        pPageNum.TryParse(default(int?))
                    ).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptPointsTrading", e);
                return null;
            }

            return _lst;
        }

        /// <summary>
        /// 成交記錄
        /// </summary>
        /// <param name="pXMLFilter"></param>
        /// <param name="pLangCd"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public GetRptPointsTradingHistoryResult[] GetRptPointsTradingHistory(string pXMLFilter, string pLangCd, ref string pMsg) {
            GetRptPointsTradingHistoryResult[] _lst = null;

            try {
                var _xmlFilter = XElement.Parse(pXMLFilter);

                var pAgentCodeIn = _xmlFilter.Attribute("pAgentCodeIn").Value;
                var pTradingStatus = _xmlFilter.Attribute("pTradingStatus").Value;
                var pTradingType = _xmlFilter.Attribute("pTradingType").Value;
                var pFromDateTime = _xmlFilter.Attribute("pFromDateTime").Value;
                var pToDateTime = _xmlFilter.Attribute("pToDateTime").Value;
                var pStatus = _xmlFilter.Attribute("pStatus").Value;
                var pPageSize = _xmlFilter.Attribute("pPageSize").Value;
                var pPageNum = _xmlFilter.Attribute("pPageNum").Value;

                using (var dc = this.ReportDataContext) {
                    _lst = dc.GetRptPointsTradingHistory(
                        pAgentCodeIn,
                        pTradingStatus,
                        pTradingType,
                        pFromDateTime.TryParse(default(DateTime?)),
                        pToDateTime.TryParse(default(DateTime?)),
                        pLangCd,
                        pStatus?.FirstOrDefault(),
                        pPageSize.TryParse(default(int?)),
                        pPageNum.TryParse(default(int?))
                    ).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptPointsTradingHistory", e);
            }

            return _lst;
        }

        /// <summary>
        /// 節目管理報表
        /// </summary>
        /// <param name="pXMLFilter"></param>
        /// <param name="pLangCd"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public GetRptCorpEventResult[] GetRptCorpEvent(string pXMLFilter, string pLangCd, ref string pMsg) {
            GetRptCorpEventResult[] list = null;
            try {
                using (var dc = this.ReportDataContext) {
                    list = dc.GetRptCorpEvent(XElement.Parse(pXMLFilter), pLangCd).ToArray();
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptCorpEvent", e);
            }

            return list;
        }

        /// <summary>
        /// 滿足度報表
        /// </summary>
        /// <param name="pFilterXML"></param>
        /// <param name="pLangCd"></param>
        /// <param name="pErrMsg"></param>
        /// <returns></returns>
        public GetRptDeptRequestRoomProgressResult[] GetRptDeptRequestRoomProgress(string pFilterXML, string pLangCd, ref string pErrMsg) {
            GetRptDeptRequestRoomProgressResult[] list = null;

            try {
                var _errCode = default(int?);
                var _errMsg = string.Empty;

                using (var dc = this.ReportDataContext) {
                    list = dc.GetRptDeptRequestRoomProgress(XElement.Parse(pFilterXML), pLangCd, ref _errCode, ref _errMsg).ToArray();
                }

                pErrMsg = string.IsNullOrWhiteSpace(_errMsg) ? "OK" : _errMsg;
            } catch (Exception e) {
                pErrMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptDeptRequestRoomProgress", e);
            }

            return list;
        }

        public GetRptHotelRoomPriceResult[] GetRptHotelRoomPrice(string pFilterXML, string pLangCd, ref string pErrMsg) {
            GetRptHotelRoomPriceResult[] _lst = null;

            try {
                var _errCode = default(int?);
                var _errMsg = string.Empty;

                using (var _dc = this.ReportDataContext) {
                    _lst = _dc.GetRptHotelRoomPrice(XElement.Parse(pFilterXML), pLangCd, ref _errCode, ref _errMsg).ToArray();
                }

                pErrMsg = string.IsNullOrWhiteSpace(_errMsg) ? "OK" : _errMsg;
            } catch (Exception e) {
                pErrMsg = e.Message;
                AcsUtils.WriteEvtLog("ExcelReportInfo.GetRptHotelRoomPrice", e);
            }

            return _lst;
        }
    }
}