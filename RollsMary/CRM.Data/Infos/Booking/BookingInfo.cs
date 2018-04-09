using AcsFabric.Data.Helper;
using CRM.Data.DataContext.BookingDataContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.Booking;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;
using System.Xml;
using System.Xml.Linq;

namespace CRM.Data.Infos.Booking {
    public class BookingInfo {

        private string connectionString = CRM.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string crmConnectionString = CRM.Data.Properties.Settings.Default.CRMConnectionString;
        private string crmdocConnectionString = CRM.Data.Properties.Settings.Default.CRM_DocConnectionString;

        #region Shop
        public List<GetShopResult> GetShop(GetShopRt pRt, ref string pMsg) {
            List<GetShopResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShop(pRt.pRowID, pRt.pType, pRt.pName, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetShop", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetShopResult> SetShop(SetShopRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetShopResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetShopResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetShop(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region 訊息及訂務管理  

        public List<SetAgentSMSResult> SetAgentSMS(SetAgentSMSRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetAgentSMSResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetAgentSMSResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAgentSMS(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region 消費類型管理 & 消費副類型管理       
        public List<SetExpenseResult> SetExpense(SetExpenseRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetExpenseResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetExpenseResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetExpense(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetExpenseDtlResult> SetExpenseDtl(SetExpenseDtlRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetExpenseDtlResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetExpenseDtlResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetExpenseDtl(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region 送禮/特批類型 & 副類型管理        
        public List<SetGiftResult> SetGift(SetGiftRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetGiftResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetGiftResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetGift(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetGiftDtlResult> SetGiftDtl(SetGiftDtlRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetGiftDtlResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetGiftDtlResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetGiftDtl(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIsExistsByRowIDResult> GetIsExistsByRowID(GetIsExistsByRowIDRt pRt, ref string pMsg) {
            List<GetIsExistsByRowIDResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIsExistsByRowID(pRt.pTableName, pRt.pKeyRID, pRt.pKeyDtlRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIsExistsByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region 取票地點管理
        public List<SetPickUpPlaceResult> SetPickUpPlace(SetPickUpPlaceRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetPickUpPlaceResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetPickUpPlaceResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetPickUpPlace(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region 船票航線地點管理
        public List<SetPierResult> SetPier(SetPierRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetPierResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetPierResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetPier(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region  船票航線管理        
        public List<SetTransportResult> SetTransport(SetTransportRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetTransportResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetTransportResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTransport(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion       

        #region  船票紀錄       
        public List<SetTicket_GenerateResult> SetTicket_Generate(SetTicket_GenerateRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetTicket_GenerateResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetTicket_GenerateResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTicket_Generate(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetTicketResult> SetTicket(SetTicketRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetTicketResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetTicketResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTicket(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion   

        #region 旅行社管理
        public List<SetTravelAgencyResult> SetTravelAgency(RequestModels.Booking.SetTravelAgencyRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetTravelAgencyResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetTravelAgencyResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTravelAgency(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Activity Log

        public List<GetActivityLogResult> GetActivityLog(GetActivityLogRt pRt, ref string pMsg) {
            List<GetActivityLogResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetActivityLog(pRt.pwBookingID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetActivityLog", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region Additional Expenses
        public List<ActionBookingAdditionalExpensesResult> ActionBookingAdditionalExpenses(ActionBookingAdditionalExpensesRt pRt, ActionType pType, ref long? pBookingRid, ref int? pErrCode, ref string pMsg) {
            List<ActionBookingAdditionalExpensesResult> result = null;
            try {
                using (var _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXMLBooking = null;
                    XElement pXMLBookingAdditionalExpense = null;
                    XElement pXMLVoucher = null;

                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDebitDate)) {
                        pRt.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDate)) {
                        pRt.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDebitDate)) {
                        pRt.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDepositDebitDate)) {
                        pRt.pBookingResult.wDepositDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDepositDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wExpDateTime)) {
                        pRt.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pBookingResult.wExpDateTime);
                    }

                    var propertyLst = pRt.GetType().GetProperties().Where(ps => ps.CanWrite);
                    foreach (var property in propertyLst) {

                        if (property.GetValue(pRt, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is GetAdditionalExpenseResult) {
                            pXMLBookingAdditionalExpense = GetXmlForAdditionalExpensesResult((GetAdditionalExpenseResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SeteVoucherResult>) {
                            pXMLVoucher = GetXmlForeVoucherResult((List<SeteVoucherResult>)property.GetValue(pRt, null));
                            continue;
                        }

                    }

                    result = _dc.ActionBookingAdditionalExpenses(pXMLBooking, pXMLBookingAdditionalExpense, pXMLVoucher, Utils.ParseActionType(pType), pRt.bMainCompNo, pRt.bNonceToken, ref pBookingRid, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.ActionBookingAdditionalExpenses", e);
                throw e;
            }
        }

        public List<GetAdditionalExpenseByBookingRefRidResult> GetAdditionalExpenseByBookingRefRid(GetAdditionalExpenseByBookingRefRidRt pRt, ref string pMsg) {
            List<GetAdditionalExpenseByBookingRefRidResult> _rtnList = null;
            try {
                using (var _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAdditionalExpenseByBookingRefRid(pRt.pBookingRefRid, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetAdditionalExpenseByBookingRefRid", e);
                throw e;
            }
        }

        public List<GetAdditionalExpenseByBookingRidResult> GetAdditionalExpenseByBookingRid(GetAdditionalExpenseByBookingRidRt pRt, ref string pMsg) {
            List<GetAdditionalExpenseByBookingRidResult> _rtnList = null;
            try {
                using (var _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAdditionalExpenseByBookingRid(pRt.pBookingRid, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetAdditionalExpenseByBookingRid", e);
                throw new Exception(e.Message);
            }
        }

        public List<GetAdditionalExpenseByTravelPkgRidResult> GetAdditionalExpenseByTravelPkgRid(GetAdditionalExpenseByTravelPkgRidRt pRt, ref string pMsg) {
            List<GetAdditionalExpenseByTravelPkgRidResult> _rtnList = null;
            try {
                using (var _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAdditionalExpenseByTravelPkgRid(pRt.pTravelPkgRid, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetAdditionalExpenseByTravelPkgRid", e);
                throw new Exception(e.Message);
            }
        }

        public List<GetAdditionalExpenseLstResult> GetAdditionalExpenseLst(GetAdditionalExpenseLstRt pRt, ref string pMsg) {
            List<GetAdditionalExpenseLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;
                    if (!string.IsNullOrEmpty(pRt.pFromDt))
                        pRt.pFromDebitDt = Convert.ToDateTime(pRt.pFromDt);
                    if (!string.IsNullOrEmpty(pRt.pToDt))
                        pRt.pToDebitDt = Convert.ToDateTime(pRt.pToDt);

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _bookingStatusXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetAdditionalExpenseLst(pRt.pOrderNo, pRt.pFromDebitDt, pRt.pToDebitDt, pRt.pDebitAgentCodeIn, _debitCounterRidXML, pRt.pReqDeptCd, pRt.pFollowUpDeptCd,
                    pRt.pExpenseType, pRt.pExpenseSubType, pRt.pRefNo, pRt.pReqAgentCodeIn, _bookingStatusXML, pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAdditionalExpensesResult", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Room Additional Expenses
        public List<GetRoomExpensesByRoomBookingIdResult> GetRoomExpensesByRoomBookingId(GetRoomExpensesByRoomBookingIdRt pRt, ref string pMsg) {
            List<GetRoomExpensesByRoomBookingIdResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoomExpensesByRoomBookingId(pRt.pwBookingId, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRoomExpensesByRoomBookingId", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region mUSER
        public List<GetMUsr_ById_BookingResult> GetMUsr_ById(GetMUsr_ByIdRt pRt, ref string pMsg) {
            List<GetMUsr_ById_BookingResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    list = dc.GetMUsr_ById_Booking(pRt.pRowId, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetMUsr_ById", e);
                throw new Exception(e.Message);
            }
        }
        #endregion

        #region Get Agent/Auth List

        public List<CRM_GetAgentAuthList_ByAgentCode_BookingResult> CRM_GetAgentAuthList_ByAgentCode(CRM_GetAgentAuthList_ByAgentCodeRt pRt, ref string pMsg) {
            List<CRM_GetAgentAuthList_ByAgentCode_BookingResult> list = null;
            try {

                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    list = dc.CRM_GetAgentAuthList_ByAgentCode_Booking(pRt.pAgentCode, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRM_GetAgentAuthList_ByAgentCodeResult", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentAuthList_ByAgentCodeInForPassenger_BookingResult> GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt, ref string pMsg) {
            List<GetAgentAuthList_ByAgentCodeInForPassenger_BookingResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    list = dc.GetAgentAuthList_ByAgentCodeInForPassenger_Booking(pRt.pAgentCodeIn, pRt.pwType, pRt.pwStatus, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthList_ByAgentCodeInForPassenger", _ex);
                throw new Exception(_ex.Message);
            }
        }


        #endregion

        public List<GetAirportListForBookingResult> GetAirportListForBooking(GetAirportListForBookingRt pRt, ref string pMsg) {
            List<GetAirportListForBookingResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAirportListForBooking(pRt.pwName, pRt.pwCode, pRt.pwCity).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAirportListForBooking", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTravelAgencyList_BookingResult> GetTravelAgencyList(GetTravelAgencyListRt pRt, ref string pMsg) {
            List<GetTravelAgencyList_BookingResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTravelAgencyList_Booking(pRt.pwCode, pRt.pName, pRt.pStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTravelAgency", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCasinoByPersonResult> GetCasinoByPerson(GetCasinoByPersonRt pRt, ref string pMsg) {
            List<GetCasinoByPersonResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCasinoByPerson(pRt.pPersonRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAirport", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region Document
        public List<SetDocumentResult> CRMSetDocument(SetDocumentRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDocumentResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmdocConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pDocumentModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetDocument(pXML, pRt.bActionType, pRt.bMainCompNo, new System.Data.Linq.Binary(pRt.pByteFile), pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentByRowIDResult> GetCRMDocumentByRowID(GetDocumentByRowIDRt pRt, ref string pMsg) {
            List<GetDocumentByRowIDResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmdocConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetDocumentByRowID(pRt.pAgentCodeIn, pRt.pRowID, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDocumentByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Passenger Details Common      

        public List<SetPassengerDetailsResult> SetPassengerDetails(SetPassengerDetailsRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetPassengerDetailsResult> _rtnLst = null;
            long? pPersonId = 0;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = ToXMLForPassengerDetails(pRt.pLst[0]).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetPassengerDetails(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', pRt.pLst[0].wBookingRid, false, ref pPersonId, ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPassengerDetails", _ex);
                throw;
            }
        }

        public List<GetPassengerDetailsByBookingId_BookingResult> GetPassengerDetailsByBookingId(GetPassengerDetailsByBookingIdRt pRt, ref string pMsg) {
            List<GetPassengerDetailsByBookingId_BookingResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPassengerDetailsByBookingId_Booking(pRt.pBookingRid, pRt.pwType, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();

                    _rtnList?.ForEach(item => item.wTakeOffDtStr = item.wTakeOffDt.ToDateTimeString());
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPassengerDetailsByBookingId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPassengerDetailListByType_BookingResult> GetPassengerDetailListByType(GetPassengerDetailListByTypeRt pRt, ref string pMsg) {
            List<GetPassengerDetailListByType_BookingResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPassengerDetailListByType_Booking(pRt.pwType, pRt.pwStatus, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPassengerDetailListByType", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public static XmlDocument ToXMLForPassengerDetails(SetPassengerDetailsResult pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<SetPassengerDetailsResult>(pTransferModel, "SetPassengerDetailsResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        #endregion

        #region Person Travel Doc
        public List<GetPersonTravelDocListResult> GetPersonTravelDocList(GetPersonTravelDocListRt pRt, ref string pMsg) {
            List<GetPersonTravelDocListResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPersonTravelDocList(pRt.pPersonRid, pRt.pPassengerRid, pRt.pStatus, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPersonTravelDocList", _ex);
                throw;
            }
        }

        public List<SetPersonTravelDocResult> SetPersonTravelDoc(RequestModels.Booking.SetPersonTravelDocRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetPersonTravelDocResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetPersonTravelDocResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetPersonTravelDoc(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPersonTravelDoc", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region Air Ticket Booking

        /// <summary>
        /// Get air ticket routes
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetAirTicketRouteLstResult> GetAirTicketRouteLst(GetAirTicketRouteLstRt pRt, ref string pMsg) {
            List<GetAirTicketRouteLstResult> _rtnList = new List<GetAirTicketRouteLstResult>();
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAirTicketRouteLst(pRt.pType, pRt.pTypeRid, pRt.pBookingRid, pRt.pStatus, pRt.bLangCd).ToList();
                }
                foreach (var item in _rtnList) {
                    item.wTakeOffDateTime = item.wTakeOffDt.ToDateTimeString();
                    item.wArrivalDateTime = item.wArrivalDt.ToDateTimeString();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAirTicketRouteLst", _ex);
                throw;
            }
        }

        /// <summary>
        /// Get passenger duplicate values
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetPassengerDuplicateValuesResult> GetPassengerDuplicateValues(GetPassengerDuplicateValuesRt pRt, ref string pMsg) {
            List<GetPassengerDuplicateValuesResult> _rtnList = new List<GetPassengerDuplicateValuesResult>();
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPassengerDuplicateValues(pRt.pPassengerRid, pRt.pBookingType, pRt.pColumnName, pRt.pValue).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPassengerDuplicateValues", _ex);
                throw;
            }
        }

        public List<GetPassengerTravelDocsResult> GetPassengerTravelDocs(GetPassengerTravelDocRt pRt, ref string pMsg) {
            List<GetPassengerTravelDocsResult> _rtnList = new List<GetPassengerTravelDocsResult>();
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPassengerTravelDocs(pRt.pBookingRid, pRt.pPassengerRid, pRt.pRoomBookingRid, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPassengerTravelDocs", _ex);
                throw;
            }
        }

        public List<GetPassengerDetailsByAirTicketNoResult> GetPassengerDetailsByAirTicketNo(GetPassengerDetailsByAirTicketNoRt pRt, ref string pMsg) {
            List<GetPassengerDetailsByAirTicketNoResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPassengerDetailsByAirTicketNo(pRt.pwStatus, pRt.TicketNo, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPassengerDetailsByAirTicketNo", _ex);
                throw;
            }
        }

        /// <summary>
        /// Get booking airticket
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetBookingAirTicketResult> GetBookingAirTicket(GetBookingAirTicketRt pRt, ref string pMsg) {
            List<GetBookingAirTicketResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingAirTicket(pRt.pBookingRid, pRt.pTravePkgRid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingAirTicket", _ex);
                throw;
            }
        }

        /// <summary>
        /// Get booking airticket list
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetBookingAirTicketLstResult> GetBookingAirTicketLst(GetBookingAirTicketLstRt pRt, ref string pMsg) {
            List<GetBookingAirTicketLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pFromDebitDate))
                        pRt.pFromDebitDt = Convert.ToDateTime(pRt.pFromDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pToDebitDate))
                        pRt.pToDebitDt = Convert.ToDateTime(pRt.pToDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pTakeOffDate))
                        pRt.pTakeOffDt = Convert.ToDateTime(pRt.pTakeOffDate);
                    if (!string.IsNullOrEmpty(pRt.pArrivalDate))
                        pRt.pArrivalDt = Convert.ToDateTime(pRt.pArrivalDate);

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _ticketCollectionCdXML = null;
                    if (pRt.pTicketCollectionCdXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pTicketCollectionCdXML).InnerXml;
                        _ticketCollectionCdXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _bookingStatusXML = null;
                    if (pRt.pBookingStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetBookingAirTicketLst(pRt.pRefNo, pRt.pFromDebitDt, pRt.pToDebitDt, _debitCounterRidXML, pRt.pReqDeptCode, pRt.pFollowUpDeptCode, pRt.pDebitAgentCodeIn, pRt.pReqAgentCodeIn,
                                                          pRt.pTravelAgencyRid, pRt.pOrderNo, pRt.pFlightType, pRt.pDepartureAirportRid, pRt.pTakeOffDt, pRt.pArrivalAirportRid, pRt.pArrivalDt, _ticketCollectionCdXML,
                                                          pRt.pPaymentMethod, pRt.pIsTicketCollected, _bookingStatusXML, pRt.pSort, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingAirTicketLst", _ex);
                throw;
            }
        }

        /// <summary>
        /// Get airticket passenger list
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetAirTicketPassengerLstResult> GetAirTicketPassengerLst(GetAirTicketPassengerLstRt pRt, ref string pMsg) {
            List<GetAirTicketPassengerLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pFromDebitDate))
                        pRt.pFromDebitDt = Convert.ToDateTime(pRt.pFromDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pToDebitDate))
                        pRt.pToDebitDt = Convert.ToDateTime(pRt.pToDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pDebitDate))
                        pRt.pDebitDt = Convert.ToDateTime(pRt.pDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pTakeOffDate))
                        pRt.pTakeOffDt = Convert.ToDateTime(pRt.pTakeOffDate);
                    if (!string.IsNullOrEmpty(pRt.pArrivalnTakeOffDate))
                        pRt.pArrivalnTakeOffDt = Convert.ToDateTime(pRt.pArrivalnTakeOffDate);
                    if (!string.IsNullOrEmpty(pRt.pArrivalDate))
                        pRt.pArrivalDt = Convert.ToDateTime(pRt.pArrivalDate);

                    XElement _bookingStatusXML = null;
                    if (pRt.pBookingStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetAirTicketPassengerLst(pRt.pFromDebitDt, pRt.pToDebitDt, pRt.pDebitDt, pRt.pDebitAgentCodeIn, pRt.pReqAgentCodeIn, pRt.pRefNo, pRt.pSeqNo, pRt.pFlightType, pRt.pCName, pRt.pEName,
                                                            pRt.pEnglishPinyin, pRt.pIDType, pRt.pIDNo, pRt.pDepartureAirportRid, pRt.pTakeOffDt, pRt.pArrivalnDepartAirportRid, pRt.pArrivalnTakeOffDt, pRt.pArrivalAirportRid, pRt.pArrivalDt,
                                                            pRt.pDepartFlightNo, pRt.pClassCd, pRt.pIsCompAcc, _bookingStatusXML, pRt.pSort, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAirTicketPassengerLst", _ex);
                throw;
            }
        }


        /// <summary>
        /// Action booking air-ticket
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="type"></param>
        /// <param name="pBookingRid"></param>
        /// <param name="pErrCode"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<ActionBookingAirTicketResult> ActionBookingAirTicket(ActionBookingAirTicketRt pRt, ActionType pType, ref long? pBookingRid, ref int? pErrCode, ref string pMsg) {
            List<ActionBookingAirTicketResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    XElement pXMLBooking = null;
                    XElement pXMLBookingAirTicket = null;
                    XElement pXMLTicketCollection = null;
                    XElement pXMLPassengerDetailsForAir = null;
                    XElement pXMLAirTicketRouteDtl = null;
                    XElement pXMLPassengerTravelDoc = null;
                    XElement pXMLVoucher = null;
                    XElement pXMLAdditionalExpenses = null;

                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDebitDate)) {
                        pRt.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDate)) {
                        pRt.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDebitDate)) {
                        pRt.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDepositDebitDate)) {
                        pRt.pBookingResult.wDepositDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDepositDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt.pBookingAirTicketResult?.wExpiryDate)) {
                        pRt.pBookingAirTicketResult.wExpiryDt = Convert.ToDateTime(pRt.pBookingAirTicketResult.wExpiryDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wExpDateTime)) {
                        pRt.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pBookingResult.wExpDateTime);
                    }
                    if (pRt.pAirTicketRoutessResult?.Count > 0) {
                        foreach (var item in pRt.pAirTicketRoutessResult) {
                            item.wTakeOffDt = Convert.ToDateTime(item.wTakeOffDateTime);
                            item.wArrivalDt = Convert.ToDateTime(item.wArrivalDateTime);
                        }
                    }

                    string _pXMLStr = Transform.ToXML<GetAirTicketRouteLstResult>(pRt.pAirTicketRoutessResult).InnerXml.Replace("<Record ", "<GetAirTicketRouteLstResult ");
                    pXMLAirTicketRouteDtl = XElement.Parse(_pXMLStr);

                    var propertyList = from ps in pRt.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;
                    foreach (var property in propertyList) {
                        if (property.GetValue(pRt, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is GetBookingAirTicketResult) {
                            pXMLBookingAirTicket = GetXmlForBookingAirTicketResult((GetBookingAirTicketResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is SetTicketCollectionResult) {
                            pXMLTicketCollection = GetXmlForTicketCollectionResult((SetTicketCollectionResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerDetailsResult>) {
                            pXMLPassengerDetailsForAir = GetXmlForPassengerDetailsResult((List<SetPassengerDetailsResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SeteVoucherResult>) {
                            pXMLVoucher = GetXmlForeVoucherResult((List<SeteVoucherResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerTravelDocResult>) {
                            pXMLPassengerTravelDoc = GetXmlForPassengerTravelDocResult((List<SetPassengerTravelDocResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<AdditionalExpensesResult>) {
                            pXMLAdditionalExpenses = GetXmlForAdditionalExpensesResult((List<AdditionalExpensesResult>)property.GetValue(pRt, null));
                            continue;
                        }
                    }

                    result = _dc.ActionBookingAirTicket(pXMLBooking, pXMLBookingAirTicket, pXMLTicketCollection, pXMLPassengerDetailsForAir, pXMLAirTicketRouteDtl, pXMLPassengerTravelDoc, pXMLVoucher, pXMLAdditionalExpenses, Utils.ParseActionType(pType), pRt.bMainCompNo, pRt.bNonceToken, ref pBookingRid, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionBookingAirTicket", _ex);
                throw;
            }
        }

        public static XmlDocument ToXMLForAirBooking(ActionBookingAirTicketRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionBookingAirTicketRt>(pTransferModel, "ActionBookingAirTicketRt", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch {
                throw;
            }
        }

        #endregion

        #region Check In Services

        #region Public Methods

        public static XmlDocument ToXMLForCheckInServiceAirTicket(ActionCheckInServiceRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionCheckInServiceRt>(pTransferModel, "ActionCheckInServiceRt", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch {
                throw;
            }
        }

        public static XmlDocument ToXMLForActionPassengerDetails(ActionPassengerRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute(pTransferModel, "ActionPassengerRt", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch {
                throw;
            }
        }

        public List<ActionCheckInServiceResult> ActionCheckInService(ActionCheckInServiceRt pRt, ActionType pType, long? pBookingId, ref int? pErrCode, ref string pMsg, ref long? pBookingRID, ref long? pTicketCollRId, ref long? pCheckinServiceRid) {
            List<ActionCheckInServiceResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXMLBooking = null;
                    XElement pXMLVoucher = null;
                    XElement pXMLTicketCollection = null;
                    XElement pXMLCheckInService = null;
                    XElement pXMLPassengerDetailsCheckInServices = null;
                    XElement pXMLPassengerTravelDocCheckInServices = null;





                    var propertyList = from ps in pRt.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;

                    pRt.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wCancelDate))
                        pRt.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wCancelDebitDate))
                        pRt.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wExpDateTime))
                        pRt.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pBookingResult.wExpDateTime);
                    pRt.pBookingResult.wDepositDebitDt = !string.IsNullOrEmpty(pRt.pBookingResult.wDepositDebitDate) ? Convert.ToDateTime(pRt.pBookingResult.wDepositDebitDate) : DateTime.Today;
                    if (!string.IsNullOrEmpty(pRt.pGetCheckInServiceResult?.wArrivalDateTime))
                        pRt.pGetCheckInServiceResult.wArrivalDt = Convert.ToDateTime(pRt.pGetCheckInServiceResult.wArrivalDateTime);
                    if (!string.IsNullOrEmpty(pRt.pGetCheckInServiceResult?.wDepartDateTime))
                        pRt.pGetCheckInServiceResult.wDepartDt = Convert.ToDateTime(pRt.pGetCheckInServiceResult.wDepartDateTime);
                    if (!string.IsNullOrEmpty(pRt.pGetCheckInServiceResult?.wArrivalDateTimeToG15nG16))
                        pRt.pGetCheckInServiceResult.wArrivalTimeToG15nG16 = Convert.ToDateTime(pRt.pGetCheckInServiceResult.wArrivalDateTimeToG15nG16);
                    if (!string.IsNullOrEmpty(pRt.pTicketCollectionResult?.wCollDateTime))
                        pRt.pTicketCollectionResult.wCollDate = Convert.ToDateTime(pRt.pTicketCollectionResult.wCollDateTime);

                    foreach (var property in propertyList) {

                        if (property.GetValue(pRt, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is SetTicketCollectionResult) {
                            pXMLTicketCollection = GetXmlForTicketCollectionResult((SetTicketCollectionResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is GetCheckInServiceResult) {
                            pXMLCheckInService = GetXmlForCheckInServiceResult((GetCheckInServiceResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SeteVoucherResult>) {
                            pXMLVoucher = GetXmlForeVoucherResult((List<SeteVoucherResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerDetailsResult>) {
                            pXMLPassengerDetailsCheckInServices = GetXmlForPassengerDetailsResult((List<SetPassengerDetailsResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerTravelDocResult>) {
                            pXMLPassengerTravelDocCheckInServices = GetXmlForPassengerTravelDocResult((List<SetPassengerTravelDocResult>)property.GetValue(pRt, null));
                            continue;
                        }

                    }

                    var actionResult = _dc.ActionCheckInService(pXMLBooking, pXMLVoucher, pXMLTicketCollection, pXMLCheckInService, pXMLPassengerDetailsCheckInServices, pXMLPassengerTravelDocCheckInServices, Utils.ParseActionType(pType), pRt.bMainCompNo, pRt.bNonceToken, pBookingId, ref pBookingRID, ref pTicketCollRId, ref pCheckinServiceRid, ref pErrCode, ref pMsg);
                    if (actionResult != null) {
                        result = actionResult.ToList();
                    }

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionCheckInService", _ex);
                throw;
            }
        }

        public List<ActionPassengerDetailsResult> ActionPassengerDetails(ActionPassengerDetailsRt pRt, ActionType type, long? pBookingId, ref int? pErrCode, ref string pMsg) {
            List<ActionPassengerDetailsResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = ToXMLForActionPassengerDetails(pRt.pResult).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    var actionResult = _dc.ActionPassengerDetails(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, pBookingId, pRt.pBookingType, ref pErrCode, ref pMsg);
                    if (actionResult != null) {
                        result = actionResult.ToList();
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionPassengerDetails", _ex);
                throw;
            }
        }


        public List<GetCheckInPassengerDetailListResult> GetCheckInPassengerDetailList(GetCheckInPassengerDetailListRt pRt, ref string pMsg) {
            List<GetCheckInPassengerDetailListResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCheckInPassengerDetailList(pRt.pwType, pRt.pwStatus, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCheckInPassengerDetailList", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public List<GetCheckInServiceResult> GetCheckInService(GetCheckInServiceRt pRt, ref string pMsg) {
            List<GetCheckInServiceResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCheckInService(pRt.pBookingRid, pRt.pLangCd, pRt.pPackageId).ToList();
                }
                foreach (var item in _rtnList) {
                    item.wArrivalDateTime = item.wArrivalDt.ToDateTimeString();
                    item.wDepartDateTime = item.wDepartDt.ToDateTimeString();
                    item.wArrivalDateTimeToG15nG16 = item.wArrivalTimeToG15nG16.ToDateTimeString();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCheckInService", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCheckInServiceLstResult> GetCheckInServiceLst(GetCheckInServiceLstRt pRt, ref string pMsg) {
            List<GetCheckInServiceLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pFromDebitDate))
                        pRt.pFromDebitDt = Convert.ToDateTime(pRt.pFromDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pToDebitDate))
                        pRt.pToDebitDt = Convert.ToDateTime(pRt.pToDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pDepartDate))
                        pRt.pDepartDt = Convert.ToDateTime(pRt.pDepartDate);
                    if (!string.IsNullOrEmpty(pRt.pArrivalTimeToG15nG16Date))
                        pRt.pArrivalTimeToG15nG16 = Convert.ToDateTime(pRt.pArrivalTimeToG15nG16Date);

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _bookingStatusXML = null;
                    if (pRt.pBookingStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetCheckInServiceLst(pRt.pRefNo, pRt.pFromDebitDt, pRt.pToDebitDt, _debitCounterRidXML, pRt.pReqDeptCode, pRt.pFollowUpDeptCode, pRt.pDebitAgentCodeIn, pRt.pReqAgentCodeIn,
                                                        pRt.pSupplier, pRt.pFlightNo, pRt.pDepartDt, pRt.pArrivalTimeToG15nG16, pRt.pOrderNo, pRt.pVIPRoom, pRt.pPaymentMethod, _bookingStatusXML, pRt.pSort,
                                                        pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCheckInServiceLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region Private Methods





        private static XmlAttribute Get_AttributeCheckInServices(XmlDocument _xdoc, object _rec, System.Reflection.PropertyInfo _fld) {
            XmlAttribute _attribute = _xdoc.CreateAttribute(_fld.Name);

            if (_fld.GetValue(_rec, null) is DateTime)
                _attribute.Value = ((DateTime)_fld.GetValue(_rec, null)).ToString(ConstantString.STR_DATETIME_LONG);
            else if (_fld.GetValue(_rec, null) is Byte[])
                _attribute.Value = (_fld.GetValue(_rec, null) as Byte[] == null) ? null : Convert.ToBase64String(_fld.GetValue(_rec, null) as Byte[]);
            else
                _attribute.Value = _fld.GetValue(_rec, null).ToString();

            return _attribute;
        }

        #endregion

        #endregion

        #region Booking

        public List<SetBookingResult> SetBooking(SetBookingRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetBookingResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetBookingResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    //_rtnLst = _dc.SetBooking(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetBooking", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region Leading Services

        public List<GetBookingLeadingLstResult> GetBookingLeadingLst(GetBookingLeadingLstRt pRt, ref string pMsg) {
            List<GetBookingLeadingLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pFromDebitDate))
                        pRt.pFromDebitDt = Convert.ToDateTime(pRt.pFromDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pToDebitDate))
                        pRt.pToDebitDt = Convert.ToDateTime(pRt.pToDebitDate);

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _bookingStatusXML = null;
                    if (pRt.pBookingStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetBookingLeadingLst(pRt.pRefNo, pRt.pFromDebitDt, pRt.pToDebitDt, _debitCounterRidXML, pRt.pReqDeptCode, pRt.pFollowUpDeptCode, pRt.pDebitAgentCodeIn, pRt.pReqAgentCodeIn, pRt.pTravelAgencyRid,
                                                       pRt.pOrderNo, pRt.pPaymentMethod, _bookingStatusXML, pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingLeadings", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBookingLeadingResult> GetBookingLeading(GetBookingLeadingRt pRt, ref string pMsg) {
            List<GetBookingLeadingResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingLeading(pRt.pBookingRid, pRt.pTravelPackageRid, pRt.bLangCd).ToList();
                }
                foreach (var item in _rtnList) {
                    item.wStartDateTime = item.wStartDt.ToDateTimeString();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingLeadings", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<ActionBookingLeadingResult> ActionBookingLeading(ActionBookingLeadingRt pRt, ActionType type, ref int? pErrCode, ref string pMsg, ref long? wBookingRid, ref long? wBookingShowRid) {
            List<ActionBookingLeadingResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXMLBooking = null;
                    XElement pXMLBookingLeading = null;
                    XElement pXMLVoucher = null;


                    var propertyList = from ps in pRt.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;

                    pRt.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wCancelDate))
                        pRt.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wCancelDebitDate))
                        pRt.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDebitDate);
                    pRt.pBookingResult.wDepositDebitDt = !string.IsNullOrEmpty(pRt.pBookingResult.wDepositDebitDate) ? Convert.ToDateTime(pRt.pBookingResult.wDepositDebitDate) : DateTime.Today;
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wExpDateTime))
                        pRt.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pBookingResult.wExpDateTime);
                    if (!string.IsNullOrEmpty(pRt.pBookingLeadingResult.wStartDateTime))
                        pRt.pBookingLeadingResult.wStartDt = Convert.ToDateTime(pRt.pBookingLeadingResult.wStartDateTime);

                    foreach (var property in propertyList) {
                        if (property.GetValue(pRt, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is GetBookingLeadingResult) {
                            pXMLBookingLeading = GetXmlForGetBookingLeadingResult((GetBookingLeadingResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SeteVoucherResult>) {
                            pXMLVoucher = GetXmlForeVoucherResult((List<SeteVoucherResult>)property.GetValue(pRt, null));
                            continue;
                        }

                    }

                    result = _dc.ActionBookingLeading(pXMLBooking, pXMLBookingLeading, pXMLVoucher, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref wBookingRid, ref wBookingShowRid, ref pErrCode, ref pMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionBookingLeading", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public static XmlDocument ToXMLForBookingLeading(ActionBookingLeadingRt pTransferModel) {
            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute(pTransferModel, "ActionBookingLeadingResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception) {
                throw;
            }
        }

        #endregion

        #region Show Ticket

        public List<GetBookingShowTicketResult> GetBookingShowTicket(GetBookingShowTicketRt pRt, ref string pMsg) {
            List<GetBookingShowTicketResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingShowTicket(pRt.pLangCd, pRt.pBookingRid, pRt.pTravelPkgRid).ToList();
                }
                foreach (var item in _rtnList) {
                    item.wGetTicketDateTime = item.wGetTicketTime.ToDateTimeString();
                    item.wShowDateTime = item.wShowDt.ToDateTimeString();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingShowTicket", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBookingShowTicketLstResult> GetBookingShowTicketLst(GetBookingShowTicketLstRt pRt, ref string pMsg) {
            List<GetBookingShowTicketLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pFromDebitDate))
                        pRt.pFromDebitDt = Convert.ToDateTime(pRt.pFromDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pToDebitDate))
                        pRt.pToDebitDt = Convert.ToDateTime(pRt.pToDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pFromShowDate))
                        pRt.pFromShowDt = Convert.ToDateTime(pRt.pFromShowDate);
                    if (!string.IsNullOrEmpty(pRt.pToShowDate))
                        pRt.pToShowDt = Convert.ToDateTime(pRt.pToShowDate);

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _ticketCollectionCdXML = null;
                    if (pRt.pTicketCollectionCdXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pTicketCollectionCdXML).InnerXml;
                        _ticketCollectionCdXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _bookingStatusXML = null;
                    if (pRt.pTicketCollectionCdXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetBookingShowTicketLst(pRt.pRefNo, pRt.pHaveTicket, pRt.pFromDebitDt, pRt.pToDebitDt, pRt.pFromShowDt, pRt.pToShowDt, _ticketCollectionCdXML, pRt.pShowRid, pRt.pReqAgentCodeIn,
                        pRt.pDebitAgentCodeIn, _debitCounterRidXML, pRt.pReqDeptCode, pRt.pFollowUpDeptCode, pRt.pIsTicketCollected, _bookingStatusXML, pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingShowTicketLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<ActionBookingShowTicketResult> ActionBookingShowTicket(ActionBookingShowTicketRt pRt, ActionType type, long pBookingRid, ref int? pErrCode, ref string pMsg, ref long? wBookingRid, ref long? wBookingShowRid) {
            List<ActionBookingShowTicketResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXMLBooking = null;
                    XElement pXMLShowTicketBooking = null;
                    XElement pXMLBookingShowTicket = null;
                    XElement pXMLTicketCollection = null;
                    XElement pXMLVoucher = null;

                    if (!string.IsNullOrEmpty(pRt?.pResult?.pBookingResult?.wDebitDate)) {
                        pRt.pResult.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pResult.pBookingResult.wDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pResult?.pBookingResult?.wCancelDate)) {
                        pRt.pResult.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pResult.pBookingResult.wCancelDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pResult?.pBookingResult?.wCancelDebitDate)) {
                        pRt.pResult.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pResult.pBookingResult.wCancelDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pResult?.pBookingResult?.wDepositDebitDate)) {
                        pRt.pResult.pBookingResult.wDepositDebitDt = Convert.ToDateTime(pRt.pResult.pBookingResult.wDepositDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pResult?.pBookingResult?.wExpDateTime)) {
                        pRt.pResult.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pResult.pBookingResult.wExpDateTime);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pResult?.pBookingShowTicketResult?.wGetTicketDateTime)) {
                        pRt.pResult.pBookingShowTicketResult.wGetTicketTime = Convert.ToDateTime(pRt.pResult.pBookingShowTicketResult.wGetTicketDateTime);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pResult?.pBookingShowTicketResult?.wShowDateTime)) {
                        pRt.pResult.pBookingShowTicketResult.wShowDt = Convert.ToDateTime(pRt.pResult.pBookingShowTicketResult.wShowDateTime);
                    }
                    if (!string.IsNullOrEmpty(pRt.pResult.pTicketCollectionResult?.wCollDateTime)) {
                        pRt.pResult.pTicketCollectionResult.wCollDate = Convert.ToDateTime(pRt.pResult.pTicketCollectionResult.wCollDateTime);
                    }

                    var propertyList = from ps in pRt.pResult.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;
                    foreach (var property in propertyList) {

                        if (property.GetValue(pRt.pResult, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt.pResult, null));
                            continue;
                        }

                        if (property.GetValue(pRt.pResult, null) is GetBookingShowTicketResult) {
                            pXMLShowTicketBooking = GetXmlForShowTicketBookingResult((GetBookingShowTicketResult)property.GetValue(pRt.pResult, null));
                            continue;
                        }

                        //if (property.GetValue(pRt.pResult, null) is List<GetBookingShowTicketResult>) {
                        //    pXMLBookingShowTicket = GetXmlForBookingShowTicketResult((List<GetBookingShowTicketResult>)property.GetValue(pRt.pResult, null));
                        //    continue;
                        //}
                        if (property.GetValue(pRt.pResult, null) is IEnumerable<GetShowTicketPriceByBookingShowIdResult>) {
                            string _pXMLStr = Transform.ToXML<GetShowTicketPriceByBookingShowIdResult>(pRt.pResult.pShowTicketPriceLstResult).InnerXml;
                            pXMLBookingShowTicket = XElement.Parse(_pXMLStr);
                        }

                        if (property.GetValue(pRt.pResult, null) is SetTicketCollectionResult) {
                            pXMLTicketCollection = GetXmlForTicketCollectionResult((SetTicketCollectionResult)property.GetValue(pRt.pResult, null));
                            continue;
                        }

                        if (property.GetValue(pRt.pResult, null) is List<SeteVoucherResult>) {
                            pXMLVoucher = GetXmlForeVoucherResult((List<SeteVoucherResult>)property.GetValue(pRt.pResult, null));
                            continue;
                        }
                    }

                    result = _dc.ActionBookingShowTicket(pXMLBooking, pXMLShowTicketBooking, pXMLBookingShowTicket, pXMLTicketCollection, pXMLVoucher, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, pBookingRid, ref wBookingRid, ref wBookingShowRid, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionBookingShowTicket", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetShowTicketPriceByBookingShowIdResult> GetShowTicketPriceByBookingShowId(GetShowTicketPriceByBookingShowIdRt pRt, ref string pMsg) {
            List<GetShowTicketPriceByBookingShowIdResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShowTicketPriceByBookingShowId(pRt.ShowId, pRt.BookingShowId).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetShowTicketPriceByShowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private static XmlDocument ToXMLForShowBooking(RequestModels.Booking.ActionBookingShowTicketRt pTransferModel) {
            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute(pTransferModel, "ActionBookingShowTicketResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        #endregion

        #region Pick Up Service

        /// <summary>
        /// Action booking Pick Up Service.
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<ActionBookingPickUpResult> ActionBookingPickUp(ActionBookingPickUpRt pRt, ActionType type, ref int? pErrCode, ref string pMsg, ref long? wBookingRid, ref long? wBookingPickUpRid) {
            List<ActionBookingPickUpResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXMLBooking = null;
                    XElement pXMLBookingPickUp = null;
                    XElement pXMLPassengerDetail = null;
                    XElement pXMLPassengerTravelDoc = null;
                    XElement pXMLVoucher = null;


                    var propertyList = from ps in pRt.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;

                    pRt.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wCancelDate))
                        pRt.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wCancelDebitDate))
                        pRt.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wExpDateTime))
                        pRt.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pBookingResult.wExpDateTime);
                    pRt.pBookingResult.wDepositDebitDt = !string.IsNullOrEmpty(pRt.pBookingResult.wDepositDebitDate) ? Convert.ToDateTime(pRt.pBookingResult.wDepositDebitDate) : DateTime.Today;
                    if (!string.IsNullOrEmpty(pRt.pBookingPickUpResult?.wApplyDateTime))
                        pRt.pBookingPickUpResult.wApplyDt = Convert.ToDateTime(pRt.pBookingPickUpResult.wApplyDateTime);
                    if (!string.IsNullOrEmpty(pRt.pBookingPickUpResult?.wDepartDateTime))
                        pRt.pBookingPickUpResult.wDepartDt = Convert.ToDateTime(pRt.pBookingPickUpResult.wDepartDateTime);
                    if (!string.IsNullOrEmpty(pRt.pBookingPickUpResult?.wArrivalDateTime))
                        pRt.pBookingPickUpResult.wArrivalDt = Convert.ToDateTime(pRt.pBookingPickUpResult.wArrivalDateTime);

                    foreach (var property in propertyList) {

                        if (property.GetValue(pRt, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is GetBookingPickUpResult) {
                            pXMLBookingPickUp = GetXmlForGetBookingPickUpResult((GetBookingPickUpResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerDetailsResult>) {
                            pXMLPassengerDetail = GetXmlForPassengerDetailsResult((List<SetPassengerDetailsResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerTravelDocResult>) {
                            pXMLPassengerTravelDoc = GetXmlForPassengerTravelDocResult((List<SetPassengerTravelDocResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SeteVoucherResult>) {
                            pXMLVoucher = GetXmlForeVoucherResult((List<SeteVoucherResult>)property.GetValue(pRt, null));
                            continue;
                        }
                    }

                    result = _dc.ActionBookingPickUp(pXMLBooking, pXMLBookingPickUp, pXMLPassengerDetail, pXMLPassengerTravelDoc, pXMLVoucher, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref wBookingRid, ref wBookingPickUpRid, ref pErrCode, ref pMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionBookingPickUp", _ex);
                throw new Exception(_ex.Message);
            }
        }


        /// <summary>
        /// Get booking Pick Up Service.
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetBookingPickUpResult> GetBookingPickUp(GetBookingPickUpRt pRt, ref string pMsg) {
            List<GetBookingPickUpResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingPickUp(pRt.pBookingRid, pRt.pTravelPackageRid, pRt.bLangCd).ToList();
                }
                foreach (var item in _rtnList) {
                    item.wArrivalDateTime = item.wArrivalDt.ToDateTimeString();
                    item.wDepartDateTime = item.wDepartDt.ToDateTimeString();
                    item.wApplyDateTime = item.wApplyDt.ToDateTimeString();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingPickUp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// Get booking Pick Up Service list.
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetBookingPickUpLstResult> GetBookingPickUpLst(GetBookingPickUpLstRt pRt, ref string pMsg) {
            List<GetBookingPickUpLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pFromDebitDate))
                        pRt.pFromDebitDt = Convert.ToDateTime(pRt.pFromDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pToDebitDate))
                        pRt.pToDebitDt = Convert.ToDateTime(pRt.pToDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pApplyDate))
                        pRt.pApplyDt = Convert.ToDateTime(pRt.pApplyDate);

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _bookingStatusXML = null;
                    if (pRt.pBookingStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetBookingPickUpLst(pRt.pRefNo, pRt.pFromDebitDt, pRt.pToDebitDt, _debitCounterRidXML, pRt.pReqDeptCode, pRt.pFollowUpDeptCode, pRt.pDebitAgentCodeIn, pRt.pReqAgentCodeIn, pRt.pTravelAgencyRid,
                                                       pRt.pOrderNo, pRt.pApplyDt, pRt.pServiceType, pRt.pPaymentMethod, _bookingStatusXML, pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingPickUpLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public static XmlDocument ToXMLForPickUpBooking(ActionBookingPickUpRt pTransferModel) {
            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute(pTransferModel, "ActionBookingPickUpResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }


        #endregion

        #region Ferry

        #region Allotment of Ferry Record

        public List<GetAllotmentsofFerryRecordResult> GetAllotmentsofFerryRecord(GetAllotmentsofFerryRecordRt pRt, ref string pMsg) {
            List<GetAllotmentsofFerryRecordResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    XElement _counterRidXML = null;
                    if (pRt.pCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pCounterRidXML).InnerXml;
                        _counterRidXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetAllotmentsofFerryRecord(pRt.pRouteRid, pRt.pTicketType, pRt.pStatus, pRt.pIsVisibleCnt, _counterRidXML, pRt.pTicketNo, pRt.pInitialsTkt, pRt.pSort, pRt.pLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAllotmentofFerryRecord", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetAllotmentsofFerryRecordResult> SetAllotmentsofFerryRecord(SetAllotmentsofFerryRecordRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetAllotmentsofFerryRecordResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetAllotmentsofFerryRecordResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAllotmentsofFerryRecord(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAllotmentsofFerryRecord", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Booking Ferry
        public List<ActionBookingFerryResult> ActionBookingFerry(ActionBookingFerryRt pRt, ActionType pType, ref long? pBookingRid, ref int? pErrCode, ref string pMsg) {
            try {
                List<ActionBookingFerryResult> _rtnLst = null;

                using (var _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXMLBooking = null;
                    XElement pXMLBookingFerry = null;
                    XElement pXMLAllotmentTicket = null;
                    XElement pXMLTicketCollection = null;
                    XElement pXMLVoucher = null;
                    XElement pXMLAdditionalExpenses = null;
                    XElement pXMLPassengerDetailsCheckInServices = null;
                    XElement pXMLPassengerTravelDocCheckInServices = null;

                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDebitDate)) {
                        pRt.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDate)) {
                        pRt.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDebitDate)) {
                        pRt.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDepositDebitDate)) {
                        pRt.pBookingResult.wDepositDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDepositDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wExpDateTime)) {
                        pRt.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pBookingResult.wExpDateTime);
                    }
                    if (!string.IsNullOrEmpty(pRt.pBookingFerryResult?.wDepartDtStr)) {
                        pRt.pBookingFerryResult.wDepartDt = Convert.ToDateTime(pRt.pBookingFerryResult.wDepartDtStr);
                    }
                    if (!string.IsNullOrEmpty(pRt.pTicketCollectionResult?.wCollDateTime)) {
                        pRt.pTicketCollectionResult.wCollDate = Convert.ToDateTime(pRt.pTicketCollectionResult.wCollDateTime);
                    }

                    var propertyLst = pRt.GetType().GetProperties().Where(ps => ps.CanWrite);
                    foreach (var property in propertyLst) {

                        if (property.GetValue(pRt, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is GetBookingFerryResult) {
                            pXMLBookingFerry = GetXmlForBookingFerryResult((GetBookingFerryResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetAllotmentTicketResult>) {
                            pXMLAllotmentTicket = GetXmlForAllotmentTicketResult((List<SetAllotmentTicketResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is SetTicketCollectionResult) {
                            pXMLTicketCollection = GetXmlForTicketCollectionResult((SetTicketCollectionResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SeteVoucherResult>) {
                            pXMLVoucher = GetXmlForeVoucherResult((List<SeteVoucherResult>)property.GetValue(pRt, null));
                            List<SeteVoucherResult> objectList = property.GetValue(pRt, null) as List<SeteVoucherResult>;
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerDetailsResult>) {
                            pXMLPassengerDetailsCheckInServices = GetXmlForPassengerDetailsResult((List<SetPassengerDetailsResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerTravelDocResult>) {
                            pXMLPassengerTravelDocCheckInServices = GetXmlForPassengerTravelDocResult((List<SetPassengerTravelDocResult>)property.GetValue(pRt, null));
                            continue;
                        }

                    }

                    _rtnLst = _dc.ActionBookingFerry(pXMLBooking, pXMLBookingFerry, pXMLAllotmentTicket, pXMLTicketCollection, pXMLVoucher, pXMLAdditionalExpenses, pXMLPassengerDetailsCheckInServices, pXMLPassengerTravelDocCheckInServices, Utils.ParseActionType(pType), pRt.bMainCompNo, pRt.bNonceToken, ref pBookingRid, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.ActionBookingFerry", e);
                throw e;
            }
        }

        public List<GetBookingFerryByBookingRidResult> GetBookingFerryByBookingRid(GetBookingFerryByBookingRidRt pRt, ref string pMsg) {
            try {
                List<GetBookingFerryByBookingRidResult> _rtnList = null;
                using (var _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingFerryByBookingRid(pRt.pBookingRid, pRt.pLangCd).ToList();
                }

                // 把日期/时间转换成字符串，否则会出现时区问题
                _rtnList.ForEach(item => {
                    item.wDepartDtStr = item.wDepartDt?.ToDateTimeString();
                });

                pMsg = "OK";
                return _rtnList;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetBookingFerryByBookingRid", e);
                throw e;
            }
        }

        public List<GetBookingFerryByTravelPkgRidResult> GetBookingFerryByTravelPkgRid(GetBookingFerryByTravelPkgRidRt pRt, ref string pMsg) {
            try {
                List<GetBookingFerryByTravelPkgRidResult> _rtnLst = null;

                using (var _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetBookingFerryByTravelPkgRid(pRt.pTravelPkgRid, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetBookingFerryByTravelPkgRid", e);
                throw e;
            }
        }

        public List<GetBookingFerryLstResult> GetBookingFerryLst(GetBookingFerryLstRt pRt, ref string pMsg) {
            try {
                List<GetBookingFerryLstResult> _rtnLst = null;

                using (var _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    if (!string.IsNullOrEmpty(pRt.pFromDebitDate))
                        pRt.pFromDebitDt = Convert.ToDateTime(pRt.pFromDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pToDebitDate))
                        pRt.pToDebitDt = Convert.ToDateTime(pRt.pToDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pFromDepartureDate))
                        pRt.pFromDepartureDt = Convert.ToDateTime(pRt.pFromDepartureDate);
                    if (!string.IsNullOrEmpty(pRt.pToDepartureDate))
                        pRt.pToDepartureDt = Convert.ToDateTime(pRt.pToDepartureDate);
                    if (!string.IsNullOrEmpty(pRt.pDebitDate))
                        pRt.pDebitDt = Convert.ToDateTime(pRt.pDebitDate);

                    string _xmlStr;
                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _xmlStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_xmlStr);
                    }

                    XElement _ticketCollectionCdXML = null;
                    if (pRt.pTicketCollectionCdXML != null) {
                        _xmlStr = Transform.ToXML(pRt.pTicketCollectionCdXML).InnerXml;
                        _ticketCollectionCdXML = XElement.Parse(_xmlStr);
                    }

                    XElement _ticketTypeXML = null;
                    if (pRt.pTicketTypeXML != null) {
                        _xmlStr = Transform.ToXML(pRt.pTicketTypeXML).InnerXml;
                        _ticketTypeXML = XElement.Parse(_xmlStr);
                    }

                    XElement _bookingStatusXML = null;
                    if (pRt.pTicketTypeXML != null) {
                        _xmlStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_xmlStr);
                    }

                    _rtnLst = _dc.GetBookingFerryLst(
                        pRt.pOrderNo,
                        pRt.pFromDebitDt,
                        pRt.pToDebitDt,
                        pRt.pFromDepartureDt,
                        pRt.pToDepartureDt,
                        pRt.pRouteRid,
                        pRt.pDebitDt,
                        pRt.pDebitAgentCodeIn,
                        _debitCounterRidXML,
                        pRt.pReqDeptCode,
                        pRt.pFollowUpDeptCode,
                        pRt.pClassCd,
                        _ticketCollectionCdXML,
                        pRt.pIsTicketCollected,
                        pRt.pWaived, pRt.pRefNo,
                        pRt.pReqAgentCodeIn,
                        pRt.pTravelAgencyRid,
                        _ticketTypeXML,
                        pRt.pBookingRid,
                        pRt.pSort,
                        _bookingStatusXML,
                        pRt.bLangCd,
                        pRt.bPageNum,
                        pRt.bPageSize
                    ).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetBookingFerryLst", e);
                throw e;
            }
        }

        public List<GetBookingFerryTicketsAllotmentLstResult> GetBookingFerryTicketsAllotmentLst(GetBookingFerryTicketsAllotmentLstRt pRt, ref string pMsg) {
            List<GetBookingFerryTicketsAllotmentLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingFerryTicketsAllotmentLst(pRt.pRouteRid, pRt.pCounterRid, pRt.pFromTicketNo, pRt.pToTicketNo, pRt.pTicketType, pRt.pLangCd, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingFerryTicketsAllotmentLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region BookingHeli

        /// <summary>
        /// Add/Update Action Booking Result
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="type"></param>
        /// <param name="pBookingId"></param>
        /// <param name="pErrCode"></param>
        /// <param name="pMsg"></param>
        /// <returns>List<ActionBookingHeliResult></returns>
        public List<ActionBookingHeliResult> ActionBookingHeli(ActionBookingHeliRt pRt, ActionType pType, ref long? pBookingId, ref int? pErrCode, ref string pMsg) {
            List<ActionBookingHeliResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXMLBooking = null;
                    XElement pXMLBookingHeli = null;
                    XElement pXMLPassengerDetailsCheckInService = null;
                    XElement pXMLPassengerTravelDocCheckInService = null;
                    XElement pXMLAdditionalExpense = null;
                    XElement pXMLVoucher = null;

                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDebitDate)) {
                        pRt.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDate)) {
                        pRt.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDebitDate)) {
                        pRt.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDepositDebitDate)) {
                        pRt.pBookingResult.wDepositDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDepositDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wExpDateTime)) {
                        pRt.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pBookingResult.wExpDateTime);
                    }
                    if (!string.IsNullOrEmpty(pRt.pBookingHeliResult?.wDepartDateTime)) {
                        pRt.pBookingHeliResult.wDepartDt = Convert.ToDateTime(pRt.pBookingHeliResult.wDepartDateTime);
                    }

                    var propertyList = from ps in pRt.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;
                    foreach (var property in propertyList) {

                        if (property.GetValue(pRt, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is GetBookingHeliResult) {
                            pXMLBookingHeli = GetXmlForBookingHeliResult((GetBookingHeliResult)property.GetValue(pRt, null));
                            continue;

                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerDetailsResult>) {
                            pXMLPassengerDetailsCheckInService = GetXmlForPassengerDetailsResult((List<SetPassengerDetailsResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerTravelDocResult>) {
                            pXMLPassengerTravelDocCheckInService = GetXmlForPassengerTravelDocResult((List<SetPassengerTravelDocResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<AdditionalExpensesResult>) {
                            pXMLAdditionalExpense = GetXmlForAdditionalExpensesResult((List<AdditionalExpensesResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SeteVoucherResult>) {
                            pXMLVoucher = GetXmlForeVoucherResult((List<SeteVoucherResult>)property.GetValue(pRt, null));
                        }
                    }

                    result = _dc.ActionBookingHeli(pXMLBooking, pXMLBookingHeli, pXMLPassengerDetailsCheckInService, pXMLPassengerTravelDocCheckInService, pXMLAdditionalExpense, pXMLVoucher, Utils.ParseActionType(pType), pRt.bMainCompNo, pRt.bNonceToken, ref pBookingId, ref pErrCode, ref pMsg).ToList();

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return result;
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionBookingHeli", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region AllotmentTicket

        public List<GetAllotmentTicketResult> GetAllotmentTicket(GetAllotmentTicketRt pRt, ref string pMsg) {
            List<GetAllotmentTicketResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAllotmentTicket(pRt.pwBookingRid, pRt.pwLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAllotmentTicket", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<SetAllotmentTicketResult> SetAllotmentTicket(SetAllotmentTicketRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetAllotmentTicketResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetAllotmentTicketResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    //_rtnLst = _dc.SetAllotmentTicket(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAllotmentTicket", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region Booking

        public List<GetBookingResult> GetBooking(GetBookingRt pRt, ref string pMsg) {
            List<GetBookingResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBooking(pRt.pBookingId).ToList();
                }
                foreach (var item in _rtnList) {
                    item.wExpDateTime = item.wExpDt.ToDateTimeString();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBooking", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Voucher

        public List<GeteVoucherResult> GeteVoucher(GeteVoucherRt pRt, ref string pMsg) {
            List<GeteVoucherResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GeteVoucher(pRt.pwBookingRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GeteVoucher", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<SeteVoucherResult> SeteVoucher(SeteVoucherRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SeteVoucherResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SeteVoucherResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    //_rtnLst = _dc.SeteVoucher(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SeteVoucher", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region TicketCollection

        public List<GetTicketCollectionResult> GetTicketCollection(GetTicketCollectionRt pRt, ref string pMsg) {
            List<GetTicketCollectionResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTicketCollection(pRt.pwBookingRid).ToList();
                }
                foreach (var item in _rtnList) {
                    item.wCollDateTime = item.wCollDate?.ToDateTimeString();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTicketCollection", _ex);
                throw new Exception(_ex.Message);
            }
        }



        #endregion

        #region Ferry Ticket Pricing

        public List<GetTicketPricingResult> GetTicketPricing(GetTicketPricingRt pRt, ref string pMsg) {
            List<GetTicketPricingResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTicketPricing(pRt.pStartDate, pRt.pEndDate, pRt.pIsSpecialPeriod, pRt.pRouteId, pRt.pTicketType, pRt.pClassCd, pRt.pVehicleType, pRt.pStatus, pRt.pSort, pRt.bPageSize, pRt.bPageNum, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTicketPricing", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetTicketPricingResult> SetTicketPricing(SetTicketPricingRt pRt, ActionType type, ref int? pErrCode, ref string pMsg, ref Int64? rowId) {
            List<SetTicketPricingResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetTicketPricingResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTicketPricing(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref rowId, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTicketPricing", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetUnitPriceAndCostByRowIdResult> SetUnitPriceAndCostByRowId(SetUnitPriceAndCostByRowIdRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetUnitPriceAndCostByRowIdResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.SetUnitPriceAndCostByRowId(pRt.bMainCompNo, pRt.pRowId, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetUnitPriceAndCostByRowId", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region GetUpdateFerryHelicopterTicketsCost
        public List<GetUpdateFerryHelicopterTicketsCostResult> GetUpdateFerryHelicopterTicketsCost(GetUpdateFerryHelicopterTicketsCostRt pRt, ref string pMsg) {
            List<GetUpdateFerryHelicopterTicketsCostResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUpdateFerryHelicopterTicketsCost(pRt.pTicketType, pRt.pStartDate, pRt.pEndDate, pRt.pRoute, pRt.pClassCd, pRt.pStatus, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUpdateFerryHelicopterTicketsCost", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetUpdateFerryHelicopterTicketsCostResult> SetUpdateFerryHelicopterTicketsCost(SetUpdateFerryHelicopterTicketsCostRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetUpdateFerryHelicopterTicketsCostResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetUpdateFerryHelicopterTicketsCostResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetUpdateFerryHelicopterTicketsCost(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetUpdateFerryHelicopterTicketsCost", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region RouteWithAvailbleTickets

        public List<GetRouteWithAvailbleTicketsResult> GetRouteWithAvailbleTickets(GetRouteWithAvailbleTicketsRt pRt, ref string pMsg) {
            List<GetRouteWithAvailbleTicketsResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRouteWithAvailbleTickets().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRouteWithAvailbleTickets", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region BookingHeli

        /// <summary>
        /// Get Helicopter 
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetBookingHeliResult> GetBookingHeli(GetBookingHeliRt pRt, ref string pMsg) {
            List<GetBookingHeliResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingHeli(pRt.pBookingRefRid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingHeli", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// Get list of Helicopter
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetBookingHeliLstResult> GetBookingHeliLst(GetBookingHeliRt pRt, ref string pMsg) {
            List<GetBookingHeliLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pFromDebitDate))
                        pRt.pFromDebitDt = Convert.ToDateTime(pRt.pFromDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pToDebitDate))
                        pRt.pToDebitDt = Convert.ToDateTime(pRt.pToDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pFromDepartureDate))
                        pRt.pFromDepartureDt = Convert.ToDateTime(pRt.pFromDepartureDate);
                    if (!string.IsNullOrEmpty(pRt.pToDepartureDate))
                        pRt.pToDepartureDt = Convert.ToDateTime(pRt.pToDepartureDate);
                    if (!string.IsNullOrEmpty(pRt.pDebitDate))
                        pRt.pDebitDt = Convert.ToDateTime(pRt.pDebitDate);

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _bookingStatusXML = null;
                    if (pRt.pBookingStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetBookingHeliLst(pRt.pOrderNo, pRt.pFromDebitDt, pRt.pToDebitDt, pRt.pFromDepartureDt,
                        pRt.pToDepartureDt, pRt.pRouteRid, pRt.pDebitDt, pRt.pDebitAgentCodeIn, _debitCounterRidXML, pRt.pReqDeptCd, pRt.pFollowUpDeptCd,
                        pRt.pRefNo, pRt.pReqAgentCodeIn, pRt.pBookingLocation, _bookingStatusXML, pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum, pRt.pBookingRefRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingHeliLstResult", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        public static XmlDocument ToXMLForHeliBooking(ActionBookingHeliRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionBookingHeliRt>(pTransferModel, "ActionBookingHeliResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        public static XmlDocument ToXML(ActionBookingFerryRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                //Set_SubAttribute<TransferModel>(new List<TransferModel>() { pTransferModel }, "TransferModel", _xdoc, _rootNode);
                Set_SubAttribute<ActionBookingFerryRt>(pTransferModel, "ActionBookingFerryResult", _xdoc, _rootNode);

                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        #endregion

        #region Restaurant

        #region RestaurantInfosetting

        public List<GetRestaurantSettings_BookingResult> GetRestaurantSettings(GetRestaurantSettingsRt pRt, ref string pMsg) {
            List<GetRestaurantSettings_BookingResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRestaurantSettings_Booking(pRt.pStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRestaurantSettings", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region BookingRestaurant
        public List<GetBookingRestaurantResult> GetBookingRestaurant(GetBookingRestaurantRt pRt, ref string pMsg) {
            List<GetBookingRestaurantResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingRestaurant(pRt.pBookingStatus, pRt.bLangCd, pRt.pTravelPackageRid, pRt.pTravelPackageStatus, pRt.pBookingRid).ToList();
                }
                foreach (var item in _rtnList) {
                    item.wBookingDateTime = item.wBookingDt.ToDateTimeString();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GeBookingtRestaurant", _ex);
                throw;
            }
        }

        public List<GetBookingRestaurantLstResult> GetBookingRestaurantLst(GetBookingRestaurantRt pRt, ref string pMsg) {
            List<GetBookingRestaurantLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pFromDate))
                        pRt.pFromDt = Convert.ToDateTime(pRt.pFromDate);
                    if (!string.IsNullOrEmpty(pRt.pToDate))
                        pRt.pToDt = Convert.ToDateTime(pRt.pToDate);
                    if (!string.IsNullOrEmpty(pRt.pDebitDate))
                        pRt.pDebitDt = Convert.ToDateTime(pRt.pDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingDate))
                        pRt.pBookingDt = Convert.ToDateTime(pRt.pBookingDate);

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _bookingStatusXML = null;
                    if (pRt.pBookingStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetBookingRestaurantLst(pRt.pRefNo, pRt.pFromDt, pRt.pToDt, _debitCounterRidXML, pRt.pDebitAgentCodeIn, pRt.pDebitDt, pRt.pReqDeptCd, pRt.pFollowUpDeptCd,
                        pRt.pBookingRid, pRt.pReqAgentCodeIn, pRt.pBookingDt, _bookingStatusXML, pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingRestaurantLst", _ex);
                throw;
            }
        }

        public List<ActionBookingRestaurantResult> ActionBookingRestaurant(ActionBookingRestaurantRt pRt, ActionType pType, long pBookingId, ref int? pErrCode, ref string pMsg, ref long? pBookingRID, ref long? pBookingRestaurantID, ref string pRefNo) {
            List<ActionBookingRestaurantResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXMLBooking = null;
                    XElement pXMLBookingRestaurant = null;

                    if (!string.IsNullOrEmpty(pRt.pResult?.pBookingResult?.wDebitDate)) {
                        pRt.pResult.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pResult.pBookingResult.wDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt.pResult?.pBookingResult?.wCancelDate)) {
                        pRt.pResult.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pResult.pBookingResult.wCancelDate);
                    }
                    if (!string.IsNullOrEmpty(pRt.pResult?.pBookingResult?.wCancelDebitDate)) {
                        pRt.pResult.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pResult.pBookingResult.wCancelDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt.pResult?.pBookingResult?.wDepositDebitDate)) {
                        pRt.pResult.pBookingResult.wDepositDebitDt = Convert.ToDateTime(pRt.pResult.pBookingResult.wDepositDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt.pResult?.pBookingResult?.wExpDateTime)) {
                        pRt.pResult.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pResult.pBookingResult.wExpDateTime);
                    }
                    if (!string.IsNullOrEmpty(pRt.pResult?.pSetBookingRestaurantResult?.wBookingDateTime))
                        pRt.pResult.pSetBookingRestaurantResult.wBookingDt = Convert.ToDateTime(pRt.pResult.pSetBookingRestaurantResult.wBookingDateTime);

                    var propertyList = from ps in pRt.pResult.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;
                    foreach (var property in propertyList) {

                        if (property.GetValue(pRt.pResult, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt.pResult, null));
                            continue;
                        }

                        if (property.GetValue(pRt.pResult, null) is GetBookingRestaurantResult) {
                            pXMLBookingRestaurant = GetXmlForBookingRestaurantResult((GetBookingRestaurantResult)property.GetValue(pRt.pResult, null));
                            continue;
                        }

                    }

                    var actionResult = _dc.ActionBookingRestaurant(pXMLBooking, pXMLBookingRestaurant, Utils.ParseActionType(pType), pRt.bMainCompNo, pRt.bNonceToken, pBookingId, ref pBookingRID, ref pBookingRestaurantID, ref pRefNo, ref pErrCode, ref pMsg);
                    if (actionResult != null) {
                        result = actionResult.ToList();
                    }

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionBookingRestaurant", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRestaurantSettingByName_BookingResult> GetRestaurantSettingByName(GetRestaurantSettingByNameRt pRt, ref string pMsg) {
            List<GetRestaurantSettingByName_BookingResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRestaurantSettingByName_Booking(pRt.pRestaurantName, pRt.pRowId, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRestaurantSettingByName", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public static XmlDocument ToXMLRestaurantSetting(ActionBookingRestaurantSubRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionBookingRestaurantSubRt>(pTransferModel, "ActionBookingRestaurantResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        #endregion

        #endregion

        #region Travel package

        #region Travel Package 

        /// <summary>
        /// Get travel package detail.
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetBookingTravelPackageResult> GetBookingTravelPackage(GetBookingTravelPackageRt pRt, ref string pMsg) {
            List<GetBookingTravelPackageResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingTravelPackage(pRt.pwBookingId, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingTravelPackage", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// Get travel package list.
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetBookingTravelPackageLstResult> GetBookingTravelPackageLst(GetBookingTravelPackageRt pRt, ref string pMsg) {
            List<GetBookingTravelPackageLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pFromDebitDate))
                        pRt.pFromDebitDt = Convert.ToDateTime(pRt.pFromDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pToDebitDate))
                        pRt.pToDebitDt = Convert.ToDateTime(pRt.pToDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pStartDate))
                        pRt.pStartDt = Convert.ToDateTime(pRt.pStartDate);
                    if (!string.IsNullOrEmpty(pRt.pEndDate))
                        pRt.pEndDt = Convert.ToDateTime(pRt.pEndDate);

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _bookingStatusXML = null;
                    if (pRt.pBookingStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetBookingTravelPackageLst(pRt.pRefNo, pRt.pFromDebitDt, pRt.pToDebitDt, _debitCounterRidXML, pRt.pReqDeptCode, pRt.pFollowUpDeptCode, pRt.pDebitAgentCodeIn, pRt.pReqAgentCodeIn, pRt.pTravelAgencyRid,
                                                              pRt.pDeptCd, pRt.pPaymentMethod, pRt.pStartDt, pRt.pEndDt, pRt.pDestCd, pRt.pPkgTypeCd, _bookingStatusXML, pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingTravelPackage", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBookingTourDetailsByPackageIdResult> GetBookingTourDetailsByPackageId(GetBookingTourDetailsByPackageIdRt pRt, ref string pMsg) {
            List<GetBookingTourDetailsByPackageIdResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingTourDetailsByPackageId(pRt.pwStatus, pRt.pwBookingStatus, pRt.pwTravelPackageId, pRt.pwTravelPackageStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum, pRt.pwBookingRefRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingTourDetailsByPackageId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetHeliDetailsByPackageIdResult> GetHeliDetailsByPackageId(GetHeliDetailsByPackageIdRt pRt, ref string pMsg) {
            List<GetHeliDetailsByPackageIdResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHeliDetailsByPackageId(pRt.pwHeliStatus, pRt.pwTravelPackageId, pRt.pwTravelPackageStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHeliDetailsByPackageId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPriceCostAndHandlingFeeResult> GetPriceCostAndHandlingFee(GetPriceCostAndHandlingFeeRt pRt, ref string pMsg) {
            List<GetPriceCostAndHandlingFeeResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPriceCostAndHandlingFee(pRt.pRouteRid, pRt.pDepartureDate).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPriceCostAndHandlingFee", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetHotelBookingsByRequestRidResult> GetHotelBookingsByRequestRid(GetHotelBookingsByRequestRidRt pRt, ref string pMsg) {
            List<GetHotelBookingsByRequestRidResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHotelBookingsByRequestRid(pRt.pRequestRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelBookingsByRequestRid", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetAirTicketDetailsByPackageIdResult> GetAirTicketDetailsByPackageId(GetAirTicketDetailsByPackageIdRt pRt, ref string pMsg) {
            List<GetAirTicketDetailsByPackageIdResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAirTicketDetailsByPackageId(pRt.pBookingStatus, pRt.pwTravelPackageId, pRt.pwTravelPackageStatus, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAirTicketDetailsByPackageId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetShowTicketBookingDetailsByPkgIdResult> GetShowTicketBookingDetailsByPkgId(GetShowTicketBookingDetailsByPkgIdRt pRt, ref string pMsg) {
            List<GetShowTicketBookingDetailsByPkgIdResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShowTicketBookingDetailsByPkgId(pRt.pwBookingStatus, pRt.pwTravelPackageId, pRt.pwTravelPackageStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetShowTicketBookingDetailsByPkgId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetHotelBookingRequestDetailsByPkgIdResult> GetHotelBookingRequestDetailsByPkgId(GetHotelBookingRequestDetailsByPkgIdRt pRt, ref string pMsg) {
            List<GetHotelBookingRequestDetailsByPkgIdResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHotelBookingRequestDetailsByPkgId(pRt.pwCounterRid, pRt.pwTravelPackageId, pRt.pwTravelPackageStatus, pRt.pwHotelStatus, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelBookingRequestDetailsByPkgId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region ActionTravel Package
        public List<ActionBookingTravelPackageResult> ActionBookingTravelPackage(ActionBookingTravelPackageRt pRt, ActionType type, ref long? pBookingRid, ref long? pTravelPackageRowID, ref int? pErrCode, ref string pMsg) {
            List<ActionBookingTravelPackageResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXMLBooking = null;
                    XElement pXMLBookingTravelPackage = null;
                    XElement pXMLPassengerDetailsCheckInServices = null;
                    XElement pXMLPassengerTravelDocCheckInServices = null;
                    XElement pXMLVoucher = null;

                    var propertyList = from ps in pRt.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;

                    pRt.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wCancelDate))
                        pRt.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wCancelDebitDate))
                        pRt.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDebitDate);
                    pRt.pBookingResult.wDepositDebitDt = !string.IsNullOrEmpty(pRt.pBookingResult.wDepositDebitDate) ? Convert.ToDateTime(pRt.pBookingResult.wDepositDebitDate) : DateTime.Today;
                    if (!string.IsNullOrEmpty(pRt.pBookingTravelPackageResult.wStartDate) && Convert.ToDateTime(pRt.pBookingTravelPackageResult.wStartDate) != DateTime.MinValue)
                        pRt.pBookingTravelPackageResult.wStartDt = Convert.ToDateTime(pRt.pBookingTravelPackageResult.wStartDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingTravelPackageResult.wEndDate) && Convert.ToDateTime(pRt.pBookingTravelPackageResult.wEndDate) != DateTime.MinValue)
                        pRt.pBookingTravelPackageResult.wEndDt = Convert.ToDateTime(pRt.pBookingTravelPackageResult.wEndDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wExpDateTime))
                        pRt.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pBookingResult.wExpDateTime);

                    foreach (var property in propertyList) {

                        if (property.GetValue(pRt, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is GetBookingTravelPackageResult) {
                            pXMLBookingTravelPackage = GetXmlForSetBookingTravelPackageResult((GetBookingTravelPackageResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerDetailsResult>) {
                            pXMLPassengerDetailsCheckInServices = GetXmlForPassengerDetailsResult((List<SetPassengerDetailsResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerTravelDocResult>) {
                            pXMLPassengerTravelDocCheckInServices = GetXmlForPassengerTravelDocResult((List<SetPassengerTravelDocResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SeteVoucherResult>) {
                            pXMLVoucher = GetXmlForeVoucherResult((List<SeteVoucherResult>)property.GetValue(pRt, null));
                            continue;
                        }

                    }

                    result = _dc.ActionBookingTravelPackage(pXMLBooking, pXMLBookingTravelPackage, pXMLPassengerDetailsCheckInServices, pXMLPassengerTravelDocCheckInServices, pXMLVoucher, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pBookingRid, ref pTravelPackageRowID, ref pErrCode, ref pMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionBookingTravelPackageResult", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public static XmlDocument ToXMLForTravelPackage(ActionBookingTravelPackageRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionBookingTravelPackageRt>(pTransferModel, "ActionBookingTravelPackageResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        #endregion

        #endregion

        #region Tour
        /// <summary>
        /// Action booking TourGuide list.
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<ActionBookingTourResult> ActionBookingTour(ActionBookingTourRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg, ref long? wBookingRid, ref long? wBookingTourRid) {
            List<ActionBookingTourResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXMLBooking = null;
                    XElement pXMLBookingTour = null;
                    XElement pXMLPassengerDetails = null;
                    XElement pXMLPassengerTravelDoc = null;
                    XElement pXMLVoucher = null;

                    var propertyList = from ps in pRt.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;

                    pRt.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wCancelDate))
                        pRt.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wCancelDebitDate))
                        pRt.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDebitDate);
                    pRt.pBookingResult.wDepositDebitDt = !string.IsNullOrEmpty(pRt.pBookingResult.wDepositDebitDate) ? Convert.ToDateTime(pRt.pBookingResult.wDepositDebitDate) : DateTime.Today;
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wExpDateTime))
                        pRt.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pBookingResult.wExpDateTime);
                    if (!string.IsNullOrEmpty(pRt.pBookingTourResult?.wStartDateTime))
                        pRt.pBookingTourResult.wStartDt = Convert.ToDateTime(pRt.pBookingTourResult.wStartDateTime);
                    if (!string.IsNullOrEmpty(pRt.pBookingTourResult?.wEndtDateTime))
                        pRt.pBookingTourResult.wEndtDt = Convert.ToDateTime(pRt.pBookingTourResult.wEndtDateTime);

                    foreach (var property in propertyList) {

                        if (property.GetValue(pRt, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is GetBookingTourGuideResult) {
                            pXMLBookingTour = GetXmlForGetBookingTourGuideResult((GetBookingTourGuideResult)property.GetValue(pRt, null));
                            continue;
                        }


                        if (property.GetValue(pRt, null) is List<SetPassengerDetailsResult>) {
                            pXMLPassengerDetails = GetXmlForPassengerDetailsResult((List<SetPassengerDetailsResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerTravelDocResult>) {
                            pXMLPassengerTravelDoc = GetXmlForPassengerTravelDocResult((List<SetPassengerTravelDocResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SeteVoucherResult>) {
                            pXMLVoucher = GetXmlForeVoucherResult((List<SeteVoucherResult>)property.GetValue(pRt, null));
                            continue;
                        }

                    }

                    result = _dc.ActionBookingTour(pXMLBooking, pXMLBookingTour, pXMLPassengerDetails, pXMLPassengerTravelDoc, pXMLVoucher, Utils.ParseActionType(pType), pRt.bMainCompNo, pRt.bNonceToken, ref wBookingRid, ref wBookingTourRid, ref pErrCode, ref pMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionBookingTour", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// Get booking TourGuide list.
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetBookingTourGuideLstResult> GetBookingTourGuideLst(GetBookingTourGuideLstRt pRt, ref string pMsg) {
            List<GetBookingTourGuideLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pFromDebitDate))
                        pRt.pFromDebitDt = Convert.ToDateTime(pRt.pFromDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pToDebitDate))
                        pRt.pToDebitDt = Convert.ToDateTime(pRt.pToDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pStartDate))
                        pRt.pStartDt = Convert.ToDateTime(pRt.pStartDate);
                    if (!string.IsNullOrEmpty(pRt.pEndtDate))
                        pRt.pEndtDt = Convert.ToDateTime(pRt.pEndtDate);

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _bookingStatusXML = null;
                    if (pRt.pBookingStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetBookingTourGuideLst(pRt.pRefNo, pRt.pFromDebitDt, pRt.pToDebitDt, _debitCounterRidXML, pRt.pReqDeptCode, pRt.pFollowUpDeptCode, pRt.pDebitAgentCodeIn, pRt.pReqAgentCodeIn, pRt.pTravelAgencyRid,
                                                          pRt.pRegion, pRt.pStartDt, pRt.pEndtDt, pRt.pOrderNo, pRt.pPaymentMethod, _bookingStatusXML, pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingTourGuideLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// Get booking TourGuide.
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetBookingTourGuideResult> GetBookingTour(GetBookingTourGuideRt pRt, ref string pMsg) {
            List<GetBookingTourGuideResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingTourGuide(pRt.pBookingRid, pRt.pTravelPackageRid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingTour", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public static XmlDocument ToXMLForTourBooking(ActionBookingTourRt pTransferModel) {
            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute(pTransferModel, "ActionBookingTourResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        #endregion

        #region Visa Booking

        public List<GetBookingVisaResult> GetBookingVisa(GetBookingVisaRt pRt, ref string pMsg) {
            List<GetBookingVisaResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingVisa(pRt.pBookingStatus, pRt.bLangCd, pRt.pBookingRid, pRt.pTravelPackageRid, pRt.pTravelPackageStatus).ToList();
                }
                foreach (var item in _rtnList) {
                    item.wApplyDateTime = item.wApplyDt.ToDateTimeString();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GeteBookingVisa", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBookingVisaLstResult> GetBookingVisaLst(GetBookingVisaLstRt pRt, ref string pMsg) {
            List<GetBookingVisaLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pFromDebitDate))
                        pRt.pFromDebitDt = Convert.ToDateTime(pRt.pFromDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pToDebitDate))
                        pRt.pToDebitDt = Convert.ToDateTime(pRt.pToDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pApplyDate))
                        pRt.pApplyDt = Convert.ToDateTime(pRt.pApplyDate);

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _ticketCollectionCdXML = null;
                    if (pRt.pTicketCollectionCdXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pTicketCollectionCdXML).InnerXml;
                        _ticketCollectionCdXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _bookingStatusXML = null;
                    if (pRt.pBookingStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetBookingVisaLst(pRt.pRefNo, pRt.pFromDebitDt, pRt.pToDebitDt, _debitCounterRidXML, pRt.pReqDeptCode, pRt.pFollowUpDeptCode, pRt.pDebitAgentCodeIn, pRt.pReqAgentCodeIn, pRt.pTravelAgencyRid,
                                                     pRt.pApplyDt, pRt.pPlaceOfIssue, pRt.pPaymentMethod, _ticketCollectionCdXML, pRt.pIsTicketCollected, _bookingStatusXML, pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum,
                                                     pRt.pBookingRid, pRt.pTravelPackageRid, pRt.pTravelPackageStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GeteBookingVisa", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<ActionBookingVisaResult> ActionBookingVisa(ActionBookingVisaRt pRt, ActionType type, long pBookingId, ref int? pErrCode, ref string pMsg, ref long? pBookingRID, ref long? pVisaInfoRId) {
            List<ActionBookingVisaResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXMLBooking = null;
                    XElement pXMLBookingVisa = null;
                    XElement pXMLVisaCollection = null;
                    XElement pXMLPassengerDetailsCheckInServices = null;
                    XElement pXMLPassengerTravelDocCheckInServices = null;
                    XElement pXMLVoucher = null;
                    var propertyList = from ps in pRt.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;

                    pRt.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wCancelDate))
                        pRt.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDate);
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wCancelDebitDate))
                        pRt.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDebitDate);
                    pRt.pBookingResult.wDepositDebitDt = !string.IsNullOrEmpty(pRt.pBookingResult.wDepositDebitDate) ? Convert.ToDateTime(pRt.pBookingResult.wDepositDebitDate) : DateTime.Today;
                    if (!string.IsNullOrEmpty(pRt.pBookingResult.wExpDateTime))
                        pRt.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pBookingResult.wExpDateTime);
                    if (!string.IsNullOrEmpty(pRt.pBookingVisaResult?.wApplyDateTime))
                        pRt.pBookingVisaResult.wApplyDt = Convert.ToDateTime(pRt.pBookingVisaResult.wApplyDateTime);
                    if (!string.IsNullOrEmpty(pRt.pVisaCollectionResult?.wCollDateTime))
                        pRt.pVisaCollectionResult.wCollDate = Convert.ToDateTime(pRt.pVisaCollectionResult.wCollDateTime);

                    foreach (var property in propertyList) {

                        if (property.GetValue(pRt, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is GetBookingVisaResult) {
                            pXMLBookingVisa = GetXmlForGetBookingVisaResult((GetBookingVisaResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is SetVisaCollectionResult) {
                            pXMLVisaCollection = GetXmlForSetVisaCollectionResult((SetVisaCollectionResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerDetailsResult>) {
                            pXMLPassengerDetailsCheckInServices = GetXmlForPassengerDetailsResult((List<SetPassengerDetailsResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerTravelDocResult>) {
                            pXMLPassengerTravelDocCheckInServices = GetXmlForPassengerTravelDocResult((List<SetPassengerTravelDocResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SeteVoucherResult>) {
                            pXMLVoucher = GetXmlForeVoucherResult((List<SeteVoucherResult>)property.GetValue(pRt, null));
                            continue;
                        }

                    }

                    var actionResult = _dc.ActionBookingVisa(pXMLBooking, pXMLBookingVisa, pXMLVisaCollection, pXMLPassengerDetailsCheckInServices, pXMLPassengerTravelDocCheckInServices, pXMLVoucher, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, pBookingId, ref pBookingRID, ref pVisaInfoRId, ref pErrCode, ref pMsg);
                    if (actionResult != null) {
                        result = actionResult.ToList();
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionBookingVisa", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVisaCollectionResult> GetVisaCollection(GetVisaCollectionRt pRt, ref string pMsg) {
            List<GetVisaCollectionResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVisaCollection(pRt.pwBookingRid).ToList();
                }
                foreach (var item in _rtnList) {
                    item.wCollDateTime = item.wCollDate?.ToDateTimeString();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVisaCollection", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetVisaCollectionResult> SetVisaCollection(SetVisaCollectionRt pRt, ActionType type, ref int? pErrCode, ref string pMsg, long? pBookingRId) {
            List<SetVisaCollectionResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetVisaCollectionResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetVisaCollection(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', pBookingRId, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetVisaCollection", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public static XmlDocument ToXMLForVisaBooking(ActionBookingVisaRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionBookingVisaRt>(pTransferModel, "ActionBookingVisaResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        #endregion

        #region Private Plane

        #region BookingPrivatePlane

        public List<GetBookingPrivatePlaneResult> GetBookingPrivatePlane(GetBookingPrivatePlaneRt pRt, ref string pMsg) {
            List<GetBookingPrivatePlaneResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingPrivatePlane(pRt.pLangCd, pRt.pBookingRid, pRt.pTravelPackageRid, pRt.pBookingPrivatePlaneRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingPrivatePlane", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBookingPrivatePlaneLstResult> GetBookingPrivatePlaneLst(GetBookingPrivatePlaneLstRt pRt, ref string pMsg) {
            List<GetBookingPrivatePlaneLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pFromDebitDate))
                        pRt.pFromDebitDt = Convert.ToDateTime(pRt.pFromDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pToDebitDate))
                        pRt.pToDebitDt = Convert.ToDateTime(pRt.pToDebitDate);
                    if (!string.IsNullOrEmpty(pRt.pTakeOffDate))
                        pRt.pTakeOffDt = Convert.ToDateTime(pRt.pTakeOffDate);
                    if (!string.IsNullOrEmpty(pRt.pArrivalDate))
                        pRt.pArrivalDt = Convert.ToDateTime(pRt.pArrivalDate);

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _bookingStatusXML = null;
                    if (pRt.pBookingStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetBookingPrivatePlaneLst(pRt.pRefNo, pRt.pFromDebitDt, pRt.pToDebitDt, _debitCounterRidXML, pRt.pReqDeptCode, pRt.pFollowUpDeptCode, pRt.pDebitAgentCodeIn, pRt.pReqAgentCodeIn,
                                                             pRt.pSupplier, pRt.pDepartureAirportRid, pRt.pTakeOffDt, pRt.pArrivalAirportRid, pRt.pArrivalDt, pRt.pPaymentMethod, pRt.pOrderNo, _bookingStatusXML,
                                                             pRt.pSort, pRt.pLangCd, pRt.bPageSize, pRt.bPageNum, pRt.pTravelPackageRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingPrivatePlane", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<ActionBookingPrivatePlaneResult> ActionBookingPrivatePlane(ActionBookingPrivatePlaneRt pRt, ActionType pType, long pBookingId, ref int? pErrCode, ref string pMsg, ref long? pBookingRID, ref long? pBookingPrivatePlaneRid) {
            List<ActionBookingPrivatePlaneResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXMLBooking = null;
                    XElement pXMLPrivatePlane = null;
                    XElement pXMLPrivatePlaneRouteDtl = null;
                    XElement pXMLPassengerDetailsCheckInServices = null;
                    XElement pXMLPassengerTravelDocCheckInServices = null;
                    XElement pXMLAdditionalExpenses = null;
                    XElement pXMLVoucher = null;

                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDebitDate)) {
                        pRt.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDate)) {
                        pRt.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDebitDate)) {
                        pRt.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDepositDebitDate)) {
                        pRt.pBookingResult.wDepositDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDepositDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wExpDateTime)) {
                        pRt.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pBookingResult.wExpDateTime);
                    }
                    if (pRt.pSetPrivatePlaneRouteDtlResult != null) {
                        foreach (var item in pRt.pSetPrivatePlaneRouteDtlResult) {
                            item.wTakeOffDt = Convert.ToDateTime(item.DepartureDateTime);
                            item.wArrivalDt = Convert.ToDateTime(item.ArrivalDateTime);
                        }
                    }


                    var propertyList = from ps in pRt.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;
                    foreach (var property in propertyList) {
                        if (property.GetValue(pRt, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is GetBookingPrivatePlaneResult) {
                            pXMLPrivatePlane = GetXmlForBookingPrivatePlaneResult((GetBookingPrivatePlaneResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPrivatePlaneRouteDtlResult>) {
                            pXMLPrivatePlaneRouteDtl = GetXmlForPrivatePlaneRouteDtlResult((List<SetPrivatePlaneRouteDtlResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerDetailsResult>) {
                            pXMLPassengerDetailsCheckInServices = GetXmlForPassengerDetailsResult((List<SetPassengerDetailsResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerTravelDocResult>) {
                            pXMLPassengerTravelDocCheckInServices = GetXmlForPassengerTravelDocResult((List<SetPassengerTravelDocResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is SetAdditionalExpensesResult) {
                            pXMLAdditionalExpenses = GetXmlForAdditionalExpensesResult((SetAdditionalExpensesResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SeteVoucherResult>) {
                            pXMLVoucher = GetXmlForeVoucherResult((List<SeteVoucherResult>)property.GetValue(pRt, null));
                        }

                    }

                    var actionResult = _dc.ActionBookingPrivatePlane(pXMLBooking, pXMLPrivatePlane, pXMLPrivatePlaneRouteDtl, pXMLPassengerDetailsCheckInServices, pXMLPassengerTravelDocCheckInServices, pXMLAdditionalExpenses, pXMLVoucher, Utils.ParseActionType(pType), pRt.bMainCompNo, pRt.bNonceToken, pBookingId, ref pBookingRID, ref pBookingPrivatePlaneRid, ref pErrCode, ref pMsg);

                    if (actionResult != null) {
                        result = actionResult.ToList();
                    }


                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionBookingPrivatePlane", _ex);
                throw;
            }
        }

        public List<GetPrivatePlaneRouteDtlLstResult> GetPrivatePlaneRouteDtlLst(GetPrivatePlaneRouteDtlLstRt pRt, ref string pMsg) {
            List<GetPrivatePlaneRouteDtlLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPrivatePlaneRouteDtlLst(pRt.pBookingPrivatePlaneRid, pRt.pStatus, pRt.bLangCd).ToList();
                }
                foreach (var item in _rtnList) {
                    item.ArrivalDateTime = item.wArrivalDt.ToDateTimeString();
                    item.DepartureDateTime = item.wTakeOffDt.ToDateTimeString();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPrivatePlaneRouteDtlLst", _ex);
                throw;
            }
        }

        public List<GetBookingPrivatePlaneResult> SetBookingPrivatePlane(GetBookingPrivatePlaneRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<GetBookingPrivatePlaneResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetBookingPrivatePlaneResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetBookingPrivatePlane", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region BookingPrivatePlanePassengerInfo    

        public static XmlDocument ToXMLForPrivatePlaneBooking(ActionBookingPrivatePlaneRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionBookingPrivatePlaneRt>(pTransferModel, "ActionBookingPrivatePlaneResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        #endregion

        #endregion

        #region Hotel Booking
        public List<GetBookingHotelByBookingRidResult> GetBookingHotelByBookingRid(GetBookingHotelByBookingRidRt pRt, ref string pMsg) {
            List<GetBookingHotelByBookingRidResult> list = null;
            try {
                using (BookingDataContext dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetBookingHotelByBookingRid(pRt.pBookingRid, pRt.pBookingHotelRid, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetBookingHotelByBookingRid", e);
            }
            return list;
        }

        #region Hotel

        public List<GetHotelListResult> GetHotelList(GetHotelListRt pRt, ref string pMsg) {
            List<GetHotelListResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHotelList(pRt.pIsLoadBaseHotel, pRt.pHotelRequestRid, pRt.pBookingRid, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelList", _ex);
                throw;
            }
        }

        #endregion     

        #region ActionHotelBookingRequest

        public List<ActionHotelBookingRequestResult> ActionHotelBookingRequest(ActionHotelBookingRequestRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<ActionHotelBookingRequestResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXMLHotelBookingRequest = null;
                    XElement pXMLHotelBookingRequestDtl = null;

                    if (!string.IsNullOrEmpty(pRt?.pResult?.pSetHotelBookingRequestResult?.wStartDt)) {
                        pRt.pResult.pSetHotelBookingRequestResult.wStartDate = Convert.ToDateTime(pRt.pResult.pSetHotelBookingRequestResult.wStartDt);
                    }

                    if (!string.IsNullOrEmpty(pRt?.pResult?.pSetHotelBookingRequestResult?.wEndDt)) {
                        pRt.pResult.pSetHotelBookingRequestResult.wEndDate = Convert.ToDateTime(pRt.pResult.pSetHotelBookingRequestResult.wEndDt);
                    }

                    var propertyList = from ps in pRt.pResult.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;
                    foreach (var property in propertyList) {

                        if (property.GetValue(pRt.pResult, null) is SetHotelBookingRequestResult) {
                            pXMLHotelBookingRequest = GetXmlForSetHotelBookingRequestResult((SetHotelBookingRequestResult)property.GetValue(pRt.pResult, null));
                            continue;
                        }

                        if (property.GetValue(pRt.pResult, null) is List<SetHotelBookingRequestDtlResult>) {
                            pXMLHotelBookingRequestDtl = GetXmlForHotelBookingRequestDtlResult((List<SetHotelBookingRequestDtlResult>)property.GetValue(pRt.pResult, null));
                            continue;
                        }

                    }

                    result = _dc.ActionHotelBookingRequest(pXMLHotelBookingRequest, pXMLHotelBookingRequestDtl, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();


                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionHotelBookingRequest", _ex);
                throw;
            }
        }

        public static XmlDocument ToXML(ActionHotelRequestRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionHotelRequestRt>(pTransferModel, "ActionHotelRequestResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        #endregion

        #region ActionRoomBookingDetails

        public List<ActionRoomBookingDetailsResult> ActionRoomBookingDetails(ActionRoomBookingDetailsRt pRt, long pRoomBookingRid, ActionType pType, ref int? pErrCode, ref string pMsg, ref long? pBookingRoomRid, ref long? pBookingRid, ref int? seqNo) {
            List<ActionRoomBookingDetailsResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXMLBooking = null;
                    XElement pXMLRoomBookingDetail = null;
                    XElement pXMLAdditionalExpense = null;
                    XElement pXMLPassengerDetail = null;
                    XElement pXMLPassengerTravelDoc = null;
                    XElement pXMLHotelCheckIn = null;

                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDebitDate)) {
                        pRt.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDate)) {
                        pRt.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDebitDate)) {
                        pRt.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDepositDebitDate)) {
                        pRt.pBookingResult.wDepositDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDepositDebitDate);
                    }

                    if (!string.IsNullOrEmpty(pRt?.pSetRoomBookingDetailsResult?.wStartDt)) {
                        pRt.pSetRoomBookingDetailsResult.wStartDate = Convert.ToDateTime(pRt.pSetRoomBookingDetailsResult.wStartDt);
                    }

                    if (!string.IsNullOrEmpty(pRt?.pSetRoomBookingDetailsResult?.wEndDt)) {
                        pRt.pSetRoomBookingDetailsResult.wEndtDate = Convert.ToDateTime(pRt.pSetRoomBookingDetailsResult.wEndDt);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wExpDateTime)) {
                        pRt.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pBookingResult.wExpDateTime);
                    }

                    var propertyList = from ps in pRt.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;
                    foreach (var property in propertyList) {

                        if (property.GetValue(pRt, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is GetBookingRoomResult) {
                            pXMLRoomBookingDetail = GetXmlForRoomBookingDetailsResult((GetBookingRoomResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<AdditionalExpensesResult>) {
                            pXMLAdditionalExpense = GetXmlForAdditionalExpensesResult((List<AdditionalExpensesResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerDetailsResult>) {
                            pXMLPassengerDetail = GetXmlForPassengerDetailsResult((List<SetPassengerDetailsResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetPassengerTravelDocResult>) {
                            pXMLPassengerTravelDoc = GetXmlForPassengerTravelDocResult((List<SetPassengerTravelDocResult>)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<GetHotelDailyCheckInRecordByRoombookingIdResult>) {
                            pXMLHotelCheckIn = GetXmlForHotelDailyCheckin((List<GetHotelDailyCheckInRecordByRoombookingIdResult>)property.GetValue(pRt, null));
                            continue;
                        }

                    }

                    result = _dc.ActionRoomBookingDetails(pXMLBooking, pXMLRoomBookingDetail, pXMLAdditionalExpense, pXMLPassengerDetail, pXMLPassengerTravelDoc, pXMLHotelCheckIn, Utils.ParseActionType(pType), pRt.bMainCompNo, pRt.bNonceToken, pRoomBookingRid, ref pBookingRoomRid, ref pBookingRid, ref seqNo, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionRoomBookingDetails", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public static XmlDocument ToXMLForRoom(ActionRoomBookingDetailsRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionRoomBookingDetailsRt>(pTransferModel, "ActionRoomBookingDetailResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        public static XmlDocument ToXMLForHotelChange(ActionHotelChangeCheckInRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionHotelChangeCheckInRt>(pTransferModel, "ActionHotelChangeCheckInResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        #endregion

        #region Hotel Booking Request
        public List<GetHotelBookingRequestResult> GetHotelBookingRequest(GetHotelBookingRequestDtlRt pRt, ref string pMsg) {
            List<GetHotelBookingRequestResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pCrtDate))
                        pRt.pCrtDt = Convert.ToDateTime(pRt.pCrtDate);
                    if (!string.IsNullOrEmpty(pRt.pStartDt))
                        pRt.pStartDate = Convert.ToDateTime(pRt.pStartDt);
                    if (!string.IsNullOrEmpty(pRt.pFromStartDt))
                        pRt.pFromStartDate = Convert.ToDateTime(pRt.pFromStartDt);
                    if (!string.IsNullOrEmpty(pRt.pToStartDt))
                        pRt.pToStartDate = Convert.ToDateTime(pRt.pToStartDt);

                    XElement _reqCounterRidXML = null;
                    if (pRt.pReqCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pReqCounterRidXML).InnerXml;
                        _reqCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _statusXML = null;
                    if (pRt.pStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pStatusXML).InnerXml;
                        _statusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetHotelBookingRequest(pRt.pCrtDt, _reqCounterRidXML, pRt.pReqAgentCodeIn, pRt.pRegion, pRt.pIsRejected, pRt.pHotelRequest, pRt.pHotelRequestRid, pRt.pNumberOfRoom, pRt.pStartDate,
                                                          pRt.pFromStartDate, pRt.pToStartDate, pRt.pCounterRid, pRt.pIsAgentHotel, _statusXML, pRt.pSort, pRt.bPageSize, pRt.pTaskType, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelBookingRequest", _ex);
                throw;
            }
        }

        public List<GetServiceCoutnerListByHotelResult> GetServiceCoutnerListByHotel(GetServiceCoutnerListByHotelRt pRt, ref string pMsg) {
            List<GetServiceCoutnerListByHotelResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetServiceCoutnerListByHotel(pRt.pHotelCodes).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelBookingRequestInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region Room allotment daily record
        public List<GetRoomAllotmentDailyRecordResult> GetRoomAllotmentDailyRecord(GetRoomAllotmentDailyRecordRt pRt, ref string pMsg) {
            List<GetRoomAllotmentDailyRecordResult> _rtnList = null;
            try {
                if (!string.IsNullOrEmpty(pRt.pwFromDt))
                    pRt.pwFromDate = Convert.ToDateTime(pRt.pwFromDt);
                if (!string.IsNullOrEmpty(pRt.pwToDt))
                    pRt.pwToDate = Convert.ToDateTime(pRt.pwToDt);

                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoomAllotmentDailyRecord(pRt.pwHotelRid, pRt.pwFromDate, pRt.pwToDate, pRt.pwRoomRid, pRt.pwAllotmentGroupRid, pRt.pwServiceCounterRid, pRt.pwStatus, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRoomAllotmentDailyRecord", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetRoomAllotmentDailyRecordResult> SetRoomAllotmentDailyRecord(SetRoomAllotmentDailyRecordRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetRoomAllotmentDailyRecordResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetRoomAllotmentDailyRecordResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetRoomAllotmentDailyRecord(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRoomAllotmentDailyRecordResult", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetHotelAllotmentDailyRecordResult> GetHotelAllotmentDailyRecord(GetHotelAllotmentDailyRecordRt pRt, ref string pMsg) {
            List<GetHotelAllotmentDailyRecordResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHotelAllotmentDailyRecord(pRt.pStatus, pRt.bPageSize, pRt.bPageNum, pRt.pwLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelAllotmentDailyRecord", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Booking Hotel

        /// <summary>
        /// Action hotel booking
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="type"></param>
        /// <param name="pErrCode"></param>
        /// <param name="pMsg"></param>
        /// <param name="pBookingId"></param>
        /// <returns>List<ActionBookingHotelResult> </returns>
        public List<ActionBookingHotelResult> ActionBookingHotel(ActionBookingHotelRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg, ref long? pBookingId) {
            List<ActionBookingHotelResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXMLBooking = null;
                    XElement pXMLBookingHotel = null;

                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDebitDate)) {
                        pRt.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDate)) {
                        pRt.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDebitDate)) {
                        pRt.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDepositDebitDate)) {
                        pRt.pBookingResult.wDepositDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDepositDebitDate);
                    }

                    if (!string.IsNullOrEmpty(pRt?.pBookingHotelResult?.wStartDt)) {
                        pRt.pBookingHotelResult.wStartDate = Convert.ToDateTime(pRt.pBookingHotelResult.wStartDt);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingHotelResult?.wEndDt)) {
                        pRt.pBookingHotelResult.wEndDate = Convert.ToDateTime(pRt.pBookingHotelResult.wEndDt);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wExpDateTime)) {
                        pRt.pBookingResult.wExpDt = Convert.ToDateTime(pRt.pBookingResult.wExpDateTime);
                    }

                    var propertyList = from ps in pRt.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;
                    foreach (var property in propertyList) {

                        if (property.GetValue(pRt, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is GetBookingHotelResult) {
                            pXMLBookingHotel = GetXmlForBookingHotelResult((GetBookingHotelResult)property.GetValue(pRt, null));
                            continue;
                        }
                    }

                    result = _dc.ActionBookingHotel(pXMLBooking, pXMLBookingHotel, Utils.ParseActionType(pType), pRt.bMainCompNo, pRt.bNonceToken, ref pBookingId, ref pErrCode, ref pMsg).ToList();


                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionBookingHotel", _ex);
                throw;
            }
        }

        /// <summary>
        /// Get hotel booking record
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetBookingHotelResult> GetBookingHotel(GetBookingHotelRt pRt, ref string pMsg) {
            List<GetBookingHotelResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingHotel(pRt.pBookingHotelRid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingHotel", _ex);
                throw;
            }
        }

        //Get hotel booking list
        public List<GetBookingHotelLstResult> GetBookingHotelLst(GetBookingHotelLstRt pRt, ref string pMsg) {
            List<GetBookingHotelLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pFromStartDt))
                        pRt.pFromStartDate = Convert.ToDateTime(pRt.pFromStartDt);
                    if (!string.IsNullOrEmpty(pRt.pToStartDt))
                        pRt.pToStartDate = Convert.ToDateTime(pRt.pToStartDt);
                    if (!string.IsNullOrEmpty(pRt.pFromEndDt))
                        pRt.pFromEndDate = Convert.ToDateTime(pRt.pFromEndDt);
                    if (!string.IsNullOrEmpty(pRt.pToEndDt))
                        pRt.pToEndDate = Convert.ToDateTime(pRt.pToEndDt);

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetBookingHotelLst(pRt.pRefNo, pRt.pRegion, _debitCounterRidXML, pRt.pDebitAgentCodeIn, pRt.pFromStartDate, pRt.pToStartDate,
                                                      pRt.pFromEndDate, pRt.pToEndDate, pRt.pBookingStatus, pRt.pSort, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingHotelLst", _ex);
                throw;
            }
        }

        /// <summary>
        /// Get hotels with priority
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetHotelRequestPriorityHotelsResult> GetHotelRequestPriorityHotels(GetHotelRequestPriorityHotelsRt pRt, ref string pMsg) {
            List<GetHotelRequestPriorityHotelsResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHotelRequestPriorityHotels(pRt.pLangCd, pRt.pHotelRequestRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelRequestPriorityHotels", _ex);
                throw;
            }
        }

        public List<GetAssignedHotelBookingDetailsResult> GetAssignedHotelBookingDetails(GetAssignedHotelBookingDetailsRt pRt, ref string pMsg) {
            List<GetAssignedHotelBookingDetailsResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAssignedHotelBookingDetails(pRt.pHotelRequestId > 0 ? pRt.pHotelRequestId : null, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingHotel", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion   

        #region Action XML

        private static XmlDocument ToXMLForHotelBooking(ActionBookingHotelRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionBookingHotelRt>(pTransferModel, "ActionBookingHotelRt", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        #endregion

        #region Hotel Daily Check In Records

        public List<GetHotelDailyCheckInRecordResult> GetHotelDailyCheckInRecord(GetHotelDailyCheckInRecordListRt pRt, ref string pMsg) {
            List<GetHotelDailyCheckInRecordResult> _rtnList = new List<GetHotelDailyCheckInRecordResult>();
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pRoomStartDt))
                        pRt.pRoomStartDate = Convert.ToDateTime(pRt.pRoomStartDt);
                    if (!string.IsNullOrEmpty(pRt.pRoomEndDt))
                        pRt.pRoomEndDate = Convert.ToDateTime(pRt.pRoomEndDt);

                    XElement _debitCounterRegionXML = null;
                    if (pRt.pDebitCounterRegionXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRegionXML).InnerXml;
                        _debitCounterRegionXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetHotelDailyCheckInRecord(pRt.pHotelRid, pRt.pRoomRid, pRt.pAllotmentGroupRid, pRt.pRoomStartDate, pRt.pRoomEndDate, _debitCounterRegionXML,
                                                            _debitCounterRidXML, pRt.pHotelRegion, pRt.pAgencyRoom, pRt.pStatus, pRt.pSort, pRt.pLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelDailyCheckInRecord", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetHotelDailyCheckInRecordResult> SetHotelDailyCheckInRecord(SetHotelDailyCheckInRecordRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetHotelDailyCheckInRecordResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetHotelDailyCheckInRecordResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetHotelDailyCheckInRecord(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region Hotel Request

        public List<GetHotelRequestDtlResult> GetHotelRequestDtl(GetHotelRequestDtlRt pRt, ref string pMsg) {
            List<GetHotelRequestDtlResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHotelRequestDtl(pRt.pwHotelRequestID, pRt.pwCodes, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelRequestDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetHotelRequestDtlLstResult> GetHotelRequestDtlLst(GetHotelRequestDtlLstRt pRt, ref string pMsg) {
            List<GetHotelRequestDtlLstResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetHotelRequestDtlLst(pRt.pHotelRequestRids, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetHotelRequestDtl", e);
            }

            return list;
        }

        public List<GetLockServiceCounterForHotelRequestResult> GetLockServiceCounterForHotelRequest(GetLockServiceCounterForHotelRequestRt pRt, ref string pMsg) {
            List<GetLockServiceCounterForHotelRequestResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetLockServiceCounterForHotelRequest(pRt.wHotelRequestRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelRequestDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetLockServiceCounterForHotelRequestResult> SetLockServiceCounterForHotelRequest(SetLockServiceCounterForHotelRequestRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetLockServiceCounterForHotelRequestResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetLockServiceCounterForHotelRequestResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetLockServiceCounterForHotelRequest(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetLockServiceCounterForHotelRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetHotelRequestDtlResult> SetHotelRequestDtl(SetHotelRequestDtlRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetHotelRequestDtlResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetHotelRequestDtlResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetHotelRequestDtl(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetHotelRequestDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetHotelRequestResult> SetHotelRequest(SetHotelRequestRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetHotelRequestResult> _rtnLst = null;
            try {
                if (pRt.pLst?.Count > 0) {
                    foreach (var item in pRt.pLst) {
                        if (!string.IsNullOrEmpty(item.wStartDt))
                            item.wStartDate = Convert.ToDateTime(item.wStartDt);
                        if (!string.IsNullOrEmpty(item.wEndDt))
                            item.wEndDate = Convert.ToDateTime(item.wEndDt);
                        if (!string.IsNullOrEmpty(item.wCancelDate))
                            item.wCancelDt = Convert.ToDateTime(item.wCancelDate);

                    }
                }

                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetHotelRequestResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetHotelRequest(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetHotelRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region Travel Agency Invoice
        public List<GetTravelInvoiceByBookingIdResult> GetTravelInvoiceByBookingId(GetTravelInvoiceByBookingIdRt pRt, ref string pMsg) {
            List<GetTravelInvoiceByBookingIdResult> _rtnList = new List<GetTravelInvoiceByBookingIdResult>();
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTravelInvoiceByBookingId(pRt.pBookingRid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTravelInvoiceByBookingId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetTravelAgencyInvoiceResult> SetTravelAgencyInvoice(SetTravelAgencyInvoiceRt pRt, ActionType type, ref long? pTravelAgencyRid, ref int? pErrCode, ref string pMsg) {
            List<SetTravelAgencyInvoiceResult> _rtnLst = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;

                    if (pRt.pLst != null) {
                        foreach (var item in pRt.pLst) {
                            if (!string.IsNullOrEmpty(item.wStartDt)) {
                                item.wStartDate = Convert.ToDateTime(item.wStartDt);
                            }
                            if (!string.IsNullOrEmpty(item.wEndDt)) {
                                item.wEndDate = Convert.ToDateTime(item.wEndDt);
                            }
                        }
                    }

                    string _pXMLStr = Transform.ToXML<SetTravelAgencyInvoiceResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTravelAgencyInvoice(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pTravelAgencyRid, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTravelAgencyInvoice", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTravelAgencyInvoiceResult> GetTravelAgencyInvoice(GetTravelAgencyInvoiceRt pRt, ref string pMsg) {
            List<GetTravelAgencyInvoiceResult> _rtnList = new List<GetTravelAgencyInvoiceResult>();
            try {
                if (!string.IsNullOrEmpty(pRt.pStartDate))
                    pRt.pStartDateFrom = Convert.ToDateTime(pRt.pStartDate);
                if (!string.IsNullOrEmpty(pRt.pEndDate))
                    pRt.pEndDateFrom = Convert.ToDateTime(pRt.pEndDate);

                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTravelAgencyInvoice(pRt.pAgentCodeIn, pRt.pStatus, pRt.pHotelRid, pRt.pTravelAgencyInvoiceRefNo, pRt.pHotelBookingRid, pRt.pTravelAgencyInvoiceRid, pRt.pStartDateFrom, pRt.pEndDateFrom, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTravelAgencyInvoice", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region Hotel Change Records
        public List<GetHotelChangeResult> GetHotelChange(GetHotelChangeRt pRt, ref string pMsg) {
            List<GetHotelChangeResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    list = dc.GetHotelChange(pRt.RowId).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetHotelChange", e);
            }

            return list;
        }

        public List<GetHotelChangeDateCheckInByBookingRoomIdResult> GetHotelChangeDateCheckInByBookingRoomId(GetHotelChangeByBookingRoomIdRt pRt, ref string pMsg) {
            List<GetHotelChangeDateCheckInByBookingRoomIdResult> _rtnList = new List<GetHotelChangeDateCheckInByBookingRoomIdResult>();
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetHotelChangeDateCheckInByBookingRoomId(pRt.pBookingRoomRid, pRt.pHotelChangeRid, pRt.bLangCd, pRt.pIsForChangeCheckIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelChangeDateCheckInByBookingRoomId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public ActionHotelChangeCheckInResult ActionHotelChangeCheckIn(ActionHotelChangeCheckInRt pRt, ref int? pErrCode, ref string pMsg, ref long? pRoomBookingRid) {
            List<ActionHotelChangeCheckInResult> rtnList = new List<ActionHotelChangeCheckInResult>();
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    XElement pXMLBooking = null;

                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDebitDate)) {
                        pRt.pBookingResult.wDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDate)) {
                        pRt.pBookingResult.wCancelDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wCancelDebitDate)) {
                        pRt.pBookingResult.wCancelDebitDt = Convert.ToDateTime(pRt.pBookingResult.wCancelDebitDate);
                    }
                    if (!string.IsNullOrEmpty(pRt?.pBookingResult?.wDepositDebitDate)) {
                        pRt.pBookingResult.wDepositDebitDt = Convert.ToDateTime(pRt.pBookingResult.wDepositDebitDate);
                    }
                    if (pRt.pHotelChangeLst != null) {
                        foreach (var item in pRt.pHotelChangeLst) {
                            if (!string.IsNullOrEmpty(item.wDebitDate)) {
                                item.wDebitDt = Convert.ToDateTime(item.wDebitDate);
                            }
                            if (!string.IsNullOrEmpty(item.wOriStartDt)) {
                                item.wOriStartDate = Convert.ToDateTime(item.wOriStartDt);
                            }
                            if (!string.IsNullOrEmpty(item.wOriEndDt)) {
                                item.wOriEndDate = Convert.ToDateTime(item.wOriEndDt);
                            }
                            if (!string.IsNullOrEmpty(item.wNewStartDt)) {
                                item.wNewStartDate = Convert.ToDateTime(item.wNewStartDt);
                            }
                            if (!string.IsNullOrEmpty(item.wNewEndDt)) {
                                item.wNewEndDate = Convert.ToDateTime(item.wNewEndDt);
                            }
                        }
                    }

                    string _pXMLStr = ToXMLForHotelChange(pRt).InnerXml;

                    var propertyList = from ps in pRt.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;
                    foreach (var property in propertyList) {
                        if (property.GetValue(pRt, null) is SetBookingResult) {
                            pXMLBooking = GetXmlForBookingResult((SetBookingResult)property.GetValue(pRt, null));
                            continue;
                        }
                    }

                    pXML = XElement.Parse(_pXMLStr);
                    var result = _dc.ActionHotelChangeCheckIn(pXMLBooking, pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, pRt.pIsUpdateChangeCheckIn, ref pRoomBookingRid, ref pErrCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                        rtnList = result.ToList();
                        return rtnList.FirstOrDefault();
                    }
                }

                return null;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionHotelChangeCheckIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region RoomBookingDetails
        public List<GetRoomBookingDetailsResult> GetRoomBookingDetails(GetRoomBookingDetailsRt pRt, ref string pMsg) {
            List<GetRoomBookingDetailsResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetRoomBookingDetails(pRt.pBookingRid, pRt.pRoomBookingRID, pRt.pCounterRid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRoomBookingDetails", _ex);
                throw;
            }
        }

        public List<GetHotelDailyCheckInRecordByRoombookingIdResult> GetHotelDailyCheckInRecordByRoombookingId(GetHotelDailyCheckInRecordByRoombookingIdRt pRt, ref string pMsg) {
            List<GetHotelDailyCheckInRecordByRoombookingIdResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHotelDailyCheckInRecordByRoombookingId(pRt.pBookingRoomRId, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelDailyCheckInRecordByRoombookingId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetHotelChangeCheckInListByRoomBookingRIdResult> GetHotelChangeCheckInListByRoomBookingRId(GetChangeCheckInListByRoomBookingRIdRt pRt, ref string pMsg) {
            List<GetHotelChangeCheckInListByRoomBookingRIdResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHotelChangeCheckInListByRoomBookingRId(pRt.pRoombookingRid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelChangeCheckInListByRoomBookingRId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetHotelChangeCheckInListResult> GetHotelChangeCheckInList(GetHotelChangeCheckInListRt pRt, ref string pMsg) {
            List<GetHotelChangeCheckInListResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHotelChangeCheckInList(pRt.pAction, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelChangeCheckInList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoomPricingDetailsByRoomIdAllotmentIdResult> GetRoomPricingDetailsByRoomIdAllotmentId(GetRoomPricingDetailsByRoomIdAllotmentIdRt pRt, ref string pMsg) {
            List<GetRoomPricingDetailsByRoomIdAllotmentIdResult> _rtnList = new List<GetRoomPricingDetailsByRoomIdAllotmentIdResult>();
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoomPricingDetailsByRoomIdAllotmentId(pRt.pwRoomRid, pRt.pwAllotmentGroupId, pRt.pwStartDate, pRt.pwEndDate).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRoomPricingDetailsByRoomIdAllotmentId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAssignedRoomBookingDetailsResult> GetAssignedRoomBookingDetails(GetAssignedRoomBookingDetailsRt pRt, ref string pMsg) {
            List<GetAssignedRoomBookingDetailsResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAssignedRoomBookingDetails(pRt.pHotelRequestId > 0 ? pRt.pHotelRequestId : null).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAssignedRoomBookingDetails", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRoomBookingLstResult> GetRoomBookingLst(GetRoomBookingLstRt pRt, ref string pMsg) {
            List<GetRoomBookingLstResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    if (!string.IsNullOrEmpty(pRt.pFromDate))
                        pRt.pFromDt = Convert.ToDateTime(pRt.pFromDate);
                    if (!string.IsNullOrEmpty(pRt.pToDate))
                        pRt.pToDt = Convert.ToDateTime(pRt.pToDate);
                    if (!string.IsNullOrEmpty(pRt.pCheckOutDate))
                        pRt.pCheckOutDt = Convert.ToDateTime(pRt.pCheckOutDate);

                    XElement _debitCounterRidXML = null;
                    if (pRt.pDebitCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml;
                        _debitCounterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _bookingStatusXML = null;
                    if (pRt.pBookingStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pBookingStatusXML).InnerXml;
                        _bookingStatusXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetRoomBookingLst(pRt.pRefNo, pRt.pFromDt, pRt.pToDt, pRt.pCheckOutDt, _debitCounterRidXML, pRt.pHotelRid, pRt.pReqAgentCodeIn, pRt.pDebitAgentCodeIn, pRt.pReqDeptCode, pRt.pFollowUpDeptCode,
                        pRt.pAssBookerTel, pRt.pRoomRid, pRt.pOrderNo, pRt.pConfirmationNo, pRt.pRoomNo, pRt.pGetKeyPasscode, pRt.pGetKeyMethod, pRt.pHasStaffGetKey, pRt.pHasClientGetKey, pRt.pIsExtension, pRt.pIsConsigned,
                        pRt.pCallCustomer, pRt.pQuickCollectKey, pRt.pIsCleaning, pRt.pNoteRemark, pRt.pWarmReminderSMS, pRt.pIsConnectedRoom, pRt.pRoomSMSSent, pRt.pSameFloor, _bookingStatusXML,
                        pRt.pCounterRid, pRt.pTravelPkgRid, pRt.pRoomBookingRID, pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRoomBookingLst", _ex);
                throw;
            }
        }
        public List<GetRoomBookingLstByHotelRidResult> GetRoomBookingLstByHotelRid(GetRoomBookingLstByHotelRidRt pRt, ref string pMsg) {
            List<GetRoomBookingLstByHotelRidResult> _rtnList = null;

            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoomBookingLstByHotelRid(pRt.pBookingHotelRid, pRt.pBookingRid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetRoomBookingLstByHotelRid", e);
            }

            return _rtnList;
        }
        #endregion

        public List<GetAllotmentHotelDtl_BookingResult> GetAllotmentHotelDtl(GetAllotmentHotelDtlRt pRt, ref string pMsg) {
            List<GetAllotmentHotelDtl_BookingResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAllotmentHotelDtl_Booking(pRt.pwAllotmentHotelRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAllotmentHotelDtl_BookingResult", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void CheckRoomKeyPasscode(ref string _pKeyPasscode) {
            _pKeyPasscode = string.Empty;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _dc.GetRoomKeyPasscode(ref _pKeyPasscode).ToString();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRoomKeyPasscode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region Airticket by order no
        public List<GetAirticketDetailsByOrderNoResult> GetAirticketDetailsByOrderNo(GetAirTicketDetailsByOrderNoRt pRt, ref string pMsg) {
            List<GetAirticketDetailsByOrderNoResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAirticketDetailsByOrderNo(pRt.pOrderNo, pRt.bLangCd).ToList();
                }
                foreach (var item in _rtnList) {
                    item.wArrivalDt = item.wArrivalDateTime?.ToDateTimeString();
                    item.wDepartDt = item.wDepartureDateTime?.ToDateTimeString();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAirticketDetailsByOrderNo", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Common methods

        private static void Set_SubAttribute<T>(T _rec, string pElementName, XmlDocument _xdoc, XmlNode _rootNode) where T : class {
            T _t = (T)Activator.CreateInstance(typeof(T));
            var _tp = from ps in _t.GetType().GetProperties()
                      where ps.CanWrite
                      select ps;
            XmlNode _recNode = _xdoc.CreateElement(pElementName);
            foreach (var _fld in _tp) {
                if (_fld.GetValue(_rec, null) != null) {
                    // Model in TransferModel
                    if (_fld.GetValue(_rec, null) is SetBookingResult) {
                        Set_SubAttribute((SetBookingResult)_fld.GetValue(_rec, null), "SetBookingResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetCheckInServiceResult) {
                        Set_SubAttribute((GetCheckInServiceResult)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<AdditionalExpensesServiceCounterRt>) {
                        Set_SubAttribute((List<AdditionalExpensesServiceCounterRt>)_fld.GetValue(_rec, null), "AdditionalExpensesServiceCounter", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingLeadingResult) {
                        Set_SubAttribute((GetBookingLeadingResult)_fld.GetValue(_rec, null), "GetBookingLeadingResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetPassengerDetailsResult) {
                        Set_SubAttribute((SetPassengerDetailsResult)_fld.GetValue(_rec, null), "SetPassengerDetailsResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetPassengerDetailsResult>) {
                        Set_SubAttribute((List<SetPassengerDetailsResult>)_fld.GetValue(_rec, null), "SetPassengerDetailsResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetPassengerTravelDocResult) {
                        Set_SubAttribute((SetPassengerTravelDocResult)_fld.GetValue(_rec, null), "SetPassengerTravelDocResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetPassengerTravelDocResult>) {
                        Set_SubAttribute((List<SetPassengerTravelDocResult>)_fld.GetValue(_rec, null), "SetPassengerTravelDocResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetTicketCollectionResult) {
                        Set_SubAttribute((SetTicketCollectionResult)_fld.GetValue(_rec, null), "SetTicketCollectionResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SeteVoucherResult>) {
                        Set_SubAttribute((List<SeteVoucherResult>)_fld.GetValue(_rec, null), "SeteVoucherResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingAirTicketResult) {
                        Set_SubAttribute((GetBookingAirTicketResult)_fld.GetValue(_rec, null), "GetBookingAirTicketResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<AdditionalExpensesResult>) {
                        Set_SubAttribute((List<AdditionalExpensesResult>)_fld.GetValue(_rec, null), "AdditionalExpensesResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<GetAirTicketRouteLstResult>) {
                        Set_SubAttribute((List<GetAirTicketRouteLstResult>)_fld.GetValue(_rec, null), "GetAirTicketRouteLstResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingShowTicketResult) {
                        Set_SubAttribute((GetBookingShowTicketResult)_fld.GetValue(_rec, null), "SetShowTicketBookingResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetAdditionalExpensesResult) {
                        Set_SubAttribute((SetAdditionalExpensesResult)_fld.GetValue(_rec, null), "SetAdditionalExpensesResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<GetBookingShowTicketResult>) {
                        Set_SubAttribute((List<GetBookingShowTicketResult>)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingPickUpResult) {
                        Set_SubAttribute((GetBookingPickUpResult)_fld.GetValue(_rec, null), "GetBookingPickUpResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingTourGuideResult) {
                        Set_SubAttribute((GetBookingTourGuideResult)_fld.GetValue(_rec, null), "GetBookingTourGuideResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingFerryByBookingRidResult) {
                        Set_SubAttribute((GetBookingFerryByBookingRidResult)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetAllotmentTicketResult>) {
                        Set_SubAttribute((List<SetAllotmentTicketResult>)_fld.GetValue(_rec, null), "SetAllotmentTicketResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingHeliResult) {
                        Set_SubAttribute((GetBookingHeliResult)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<ActionHeliPassengerInfoRt>) {
                        Set_SubAttribute((List<ActionHeliPassengerInfoRt>)_fld.GetValue(_rec, null), "ActionHeliPassengerInfoResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<ActionClientFerryBookingRt>) {
                        Set_SubAttribute((List<ActionClientFerryBookingRt>)_fld.GetValue(_rec, null), "ActionClientFerryBooking", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingRestaurantResult) {
                        Set_SubAttribute((GetBookingRestaurantResult)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingTravelPackageResult) {
                        Set_SubAttribute((GetBookingTravelPackageResult)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<ActionClientTravelPackageRt>) {
                        Set_SubAttribute((List<ActionClientTravelPackageRt>)_fld.GetValue(_rec, null), "ActionClientTravelPackageResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetAdditionalExpenseResult) {
                        Set_SubAttribute((GetAdditionalExpenseResult)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingVisaResult) {
                        Set_SubAttribute((GetBookingVisaResult)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetVisaCollectionResult) {
                        Set_SubAttribute((SetVisaCollectionResult)_fld.GetValue(_rec, null), "SetVisaCollectionResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is AdditionalExpensesServiceCounterRt) {
                        Set_SubAttribute((AdditionalExpensesServiceCounterRt)_fld.GetValue(_rec, null), "AdditionalExpensesServiceCounterResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingPrivatePlaneResult) {
                        Set_SubAttribute((GetBookingPrivatePlaneResult)_fld.GetValue(_rec, null), "SetBookingPrivatePlaneResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetHotelBookingRequestResult) {
                        Set_SubAttribute((SetHotelBookingRequestResult)_fld.GetValue(_rec, null), "SetHotelBookingRequestResult", _xdoc, _rootNode);
                    }
                    //else if (_fld.GetValue(_rec, null) is SetRoomBookingDetailsResult) {
                    //    Set_SubAttribute((SetRoomBookingDetailsResult)_fld.GetValue(_rec, null), "SetRoomBookingDetailsResult", _xdoc, _rootNode);
                    //} 
                    else if (_fld.GetValue(_rec, null) is List<SetHotelBookingRequestDtlResult>) {
                        Set_SubAttribute((List<SetHotelBookingRequestDtlResult>)_fld.GetValue(_rec, null), "SetHotelBookingRequestDtlResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<GetBookingHotelResult>) {
                        Set_SubAttribute((List<GetBookingHotelResult>)_fld.GetValue(_rec, null), "GetBookingHotelResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingHotelResult) {
                        Set_SubAttribute((GetBookingHotelResult)_fld.GetValue(_rec, null), "GetBookingHotelResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<GetHotelDailyCheckInRecordByRoombookingIdResult>) {
                        Set_SubAttribute((List<GetHotelDailyCheckInRecordByRoombookingIdResult>)_fld.GetValue(_rec, null), "GetHotelDailyCheckInRecordByRoombookingIdResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<GetHotelChangeDateCheckInByBookingRoomIdResult>) {
                        Set_SubAttribute((List<GetHotelChangeDateCheckInByBookingRoomIdResult>)_fld.GetValue(_rec, null), "GetHotelChangeDateCheckInByBookingRoomIdResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetPrivatePlaneRouteDtlResult>) {
                        Set_SubAttribute((List<SetPrivatePlaneRouteDtlResult>)_fld.GetValue(_rec, null), "SetPrivatePlaneRouteDtlResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<RequestModels.Booking.ActionBookingShowTicketRt>) {
                        Set_SubAttribute((List<RequestModels.Booking.ActionBookingShowTicketRt>)_fld.GetValue(_rec, null), "ActionBookingShowTicketResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<GetShowTicketPriceByBookingShowIdResult>) {
                        Set_SubAttribute((List<GetShowTicketPriceByBookingShowIdResult>)_fld.GetValue(_rec, null), "GetShowTicketPriceByBookingShowIdResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<GetHotelChangeResult>) {
                        Set_SubAttribute((List<GetHotelChangeResult>)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else
                        _recNode.Attributes.Append(Get_Attribute(_xdoc, _rec, _fld));
                }
            }
            _rootNode.AppendChild(_recNode);
        }

        private static void Set_SubAttribute<T>(List<T> pList, string pElementName, XmlDocument _xdoc, XmlNode _rootNode) where T : class {
            T _t = (T)Activator.CreateInstance(typeof(T));
            var _tp = from ps in _t.GetType().GetProperties()
                      where ps.CanWrite
                      select ps;

            foreach (var _rec in pList) {
                XmlNode _recNode = _xdoc.CreateElement(pElementName);
                foreach (var _fld in _tp) {
                    if (_fld.GetValue(_rec, null) != null) {
                        if (_fld.GetValue(_rec, null) is SetPersonInfoResult) {
                            Set_SubAttribute((SetPersonInfoResult)_fld.GetValue(_rec, null), "pPersonInfoResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SeteVoucherResult) {
                            Set_SubAttribute((SeteVoucherResult)_fld.GetValue(_rec, null), "SeteVoucherResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetPersonTravelDocInfoResult) {
                            Set_SubAttribute((SetPersonTravelDocInfoResult)_fld.GetValue(_rec, null), "pPersonTravelDocInfoResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetTicketCollectionResult) {
                            Set_SubAttribute((SetTicketCollectionResult)_fld.GetValue(_rec, null), "SetTicketCollectionResult", _xdoc, _rootNode);
                            //} else if (_fld.GetValue(_rec, null) is SetClientDetailsResult) {
                            //    Set_SubAttribute((SetClientDetailsResult)_fld.GetValue(_rec, null), "SetClientDetailsResult", _xdoc, _rootNode);                      
                        } else if (_fld.GetValue(_rec, null) is List<SetAdditionalExpensesResult>) {
                            Set_SubAttribute((List<SetAdditionalExpensesResult>)_fld.GetValue(_rec, null), "SetAdditionalExpensesResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetPersonTravelDocInfoResult) {
                            Set_SubAttribute((SetPersonTravelDocInfoResult)_fld.GetValue(_rec, null), "pPersonTravelDocInfoResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetAdditionalExpensesResult) {
                            Set_SubAttribute((SetAdditionalExpensesResult)_fld.GetValue(_rec, null), "SetAdditionalExpensesResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetPassengerDetailsResult) {
                            Set_SubAttribute((SetPassengerDetailsResult)_fld.GetValue(_rec, null), "SetPassengerDetailsResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetBookingResult) {
                            Set_SubAttribute((SetBookingResult)_fld.GetValue(_rec, null), "SetAdditionalExpBookingResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is List<SeteVoucherResult>) {
                            Set_SubAttribute((List<SeteVoucherResult>)_fld.GetValue(_rec, null), "SetAdditionalExpVoucherResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is List<SetPassengerTravelDocResult>) {
                            Set_SubAttribute((List<SetPassengerTravelDocResult>)_fld.GetValue(_rec, null), "SetPassengerTravelDocResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is GetBookingTourGuideResult) {
                            Set_SubAttribute((GetBookingTourGuideResult)_fld.GetValue(_rec, null), "GetBookingTourGuideResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetVisaCollectionResult) {
                            Set_SubAttribute((SetVisaCollectionResult)_fld.GetValue(_rec, null), "SetVisaCollectionResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is GetAirTicketRouteLstResult) {
                            Set_SubAttribute((GetAirTicketRouteLstResult)_fld.GetValue(_rec, null), "GetAirTicketRouteLstResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is List<GetAirTicketRouteLstResult>) {
                            Set_SubAttribute((List<GetAirTicketRouteLstResult>)_fld.GetValue(_rec, null), "GetAirTicketRouteLstResult", _xdoc, _rootNode);
                        } else {
                            _recNode.Attributes.Append(Get_Attribute(_xdoc, _rec, _fld));
                        }

                    }
                }
                _rootNode.AppendChild(_recNode);
            }
        }

        private static XmlAttribute Get_Attribute(XmlDocument _xdoc, object _rec, System.Reflection.PropertyInfo _fld) {
            XmlAttribute _attribute = _xdoc.CreateAttribute(_fld.Name);
            if (_fld.GetValue(_rec, null) is DateTime)
                _attribute.Value = ((DateTime)_fld.GetValue(_rec, null)).ToString(ConstantString.STR_DATETIME_LONG);
            else if (_fld.GetValue(_rec, null) is Byte[])
                _attribute.Value = (_fld.GetValue(_rec, null) as Byte[] == null) ? null : Convert.ToBase64String(_fld.GetValue(_rec, null) as Byte[]);
            else if (_fld.GetValue(_rec, null) is char)
                _attribute.Value = Regex.IsMatch(_fld.GetValue(_rec, null).ToString(), "[0-9A-Za-z]") ? _fld.GetValue(_rec, null).ToString() : null;
            else
                _attribute.Value = _fld.GetValue(_rec, null).ToString();

            return _attribute;
        }

        #region GetXmlFor

        /// <summary>
        /// Get XML Element for eBooking to pass Action SP's
        /// </summary>
        /// <param name="pSetBookingResult"></param>
        /// <returns>XElement</returns>
        private XElement GetXmlForBookingResult(SetBookingResult pSetBookingResult) {
            if (pSetBookingResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pSetBookingResult, "SetBookingResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;

        }

        /// <summary>
        /// Get XML Element for eBookingFerry to pass Action SP's
        /// </summary>
        /// <param name="pSetBookingResult"></param>
        /// <returns>XElement</returns>
        private XElement GetXmlForBookingFerryResult(GetBookingFerryResult pGetBookingFerryResult) {
            if (pGetBookingFerryResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pGetBookingFerryResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForBookingFerryResult(List<GetBookingFerryByBookingRidResult> pLstGetBookingFerryResult) {
            if (pLstGetBookingFerryResult != null && pLstGetBookingFerryResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstGetBookingFerryResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;

        }


        private XElement GetXmlForAllotmentTicketResult(SetAllotmentTicketResult pSetAllotmentTicketResult) {
            if (pSetAllotmentTicketResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pSetAllotmentTicketResult, "SetAllotmentTicketResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }


        /// <summary>
        /// Get XML element for list of AllotmentTicketResult
        /// </summary>
        /// <param name="pLstSetAllotmentTicketResult"></param>
        /// <returns>XElement</returns>
        private XElement GetXmlForAllotmentTicketResult(List<SetAllotmentTicketResult> pLstSetAllotmentTicketResult) {
            if (pLstSetAllotmentTicketResult != null && pLstSetAllotmentTicketResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstSetAllotmentTicketResult, "SetAllotmentTicketResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        /// <summary>
        /// Get XML element for TicketCollectionResult
        /// </summary>
        /// <param name="pTicketCollectionResult"></param>
        /// <returns>XElement</returns>
        private XElement GetXmlForTicketCollectionResult(SetTicketCollectionResult pTicketCollectionResult) {
            if (pTicketCollectionResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pTicketCollectionResult, "SetTicketCollectionResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForTicketCollectionResult(List<SetTicketCollectionResult> pLstTicketCollectionResult) {
            if (pLstTicketCollectionResult != null && pLstTicketCollectionResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstTicketCollectionResult, "SetTicketCollectionResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }


        private XElement GetXmlForeVoucherResult(SeteVoucherResult pSeteVoucherResult) {
            if (pSeteVoucherResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pSeteVoucherResult, "SeteVoucherResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForeVoucherResult(List<SeteVoucherResult> pLstSeteVoucherResult) {
            if (pLstSeteVoucherResult != null && pLstSeteVoucherResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstSeteVoucherResult, "SeteVoucherResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForPassengerDetailsResult(SetPassengerDetailsResult pPassengerDetailsResult) {
            if (pPassengerDetailsResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pPassengerDetailsResult, "SetPassengerDetailsResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForPassengerDetailsResult(List<SetPassengerDetailsResult> pLstPassengerDetailsResult) {
            if (pLstPassengerDetailsResult != null && pLstPassengerDetailsResult.Count > 0) {
                foreach (var item in pLstPassengerDetailsResult) {
                    DateTime wTakeOffDt;
                    if (DateTime.TryParse(item.wTakeOffDtStr, out wTakeOffDt))
                        item.wTakeOffDt = wTakeOffDt;
                }

                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstPassengerDetailsResult, "SetPassengerDetailsResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForPassengerTravelDocResult(SetPassengerTravelDocResult pPassengerTravelDocResult) {
            if (pPassengerTravelDocResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pPassengerTravelDocResult, "SetPassengerTravelDocResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForPassengerTravelDocResult(List<SetPassengerTravelDocResult> pLstPassengerTravelDocResult) {
            if (pLstPassengerTravelDocResult != null && pLstPassengerTravelDocResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstPassengerTravelDocResult, "SetPassengerTravelDocResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }


        private XElement GetXmlForBookingHeliResult(GetBookingHeliResult pGetBookingHeliResult) {
            if (pGetBookingHeliResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pGetBookingHeliResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForBookingHeliResult(List<GetBookingHeliResult> pLstGetBookingHeliResult) {
            if (pLstGetBookingHeliResult != null && pLstGetBookingHeliResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstGetBookingHeliResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForAdditionalExpensesResult(SetAdditionalExpensesResult pAdditionalExpensesResult) {
            if (pAdditionalExpensesResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pAdditionalExpensesResult, "SetAdditionalExpensesResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForAdditionalExpensesResult(List<SetAdditionalExpensesResult> pLstAdditionalExpensesResult) {
            if (pLstAdditionalExpensesResult != null && pLstAdditionalExpensesResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstAdditionalExpensesResult, "SetAdditionalExpensesResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }


        private XElement GetXmlForAdditionalExpensesResult(GetAdditionalExpenseResult pGetAdditionalExpenseResult) {
            if (pGetAdditionalExpenseResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pGetAdditionalExpenseResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }


        private XElement GetXmlForAdditionalExpensesResult(AdditionalExpensesResult pAdditionalExpensesResult) {
            if (pAdditionalExpensesResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pAdditionalExpensesResult, "AdditionalExpensesResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForAdditionalExpensesResult(List<AdditionalExpensesResult> pLstAdditionalExpensesResult) {
            if (pLstAdditionalExpensesResult != null && pLstAdditionalExpensesResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstAdditionalExpensesResult, "AdditionalExpensesResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForAirTicketRouteLstResult(GetAirTicketRouteLstResult pGetAirTicketRouteLstResult) {
            if (pGetAirTicketRouteLstResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pGetAirTicketRouteLstResult, "GetAirTicketRouteLstResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForAirTicketRouteLstResult(List<GetAirTicketRouteLstResult> pLstGetAirTicketRouteLstResult) {
            if (pLstGetAirTicketRouteLstResult != null && pLstGetAirTicketRouteLstResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstGetAirTicketRouteLstResult, "GetAirTicketRouteLstResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForBookingAirTicketResult(GetBookingAirTicketResult pGetBookingAirTicketResult) {
            if (pGetBookingAirTicketResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pGetBookingAirTicketResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForBookingAirTicketResult(List<GetBookingAirTicketResult> pLstGetBookingAirTicketResult) {
            if (pLstGetBookingAirTicketResult != null && pLstGetBookingAirTicketResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstGetBookingAirTicketResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }


        private XElement GetXmlForBookingPrivatePlaneResult(GetBookingPrivatePlaneResult pGetBookingPrivatePlaneResult) {
            if (pGetBookingPrivatePlaneResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pGetBookingPrivatePlaneResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForBookingPrivatePlaneResult(List<GetBookingPrivatePlaneResult> pLstGetBookingPrivatePlaneResult) {
            if (pLstGetBookingPrivatePlaneResult != null && pLstGetBookingPrivatePlaneResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstGetBookingPrivatePlaneResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForPrivatePlaneRouteDtlResult(SetPrivatePlaneRouteDtlResult pSetPrivatePlaneRouteDtlResult) {
            if (pSetPrivatePlaneRouteDtlResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pSetPrivatePlaneRouteDtlResult, "SetPrivatePlaneRouteDtlResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForPrivatePlaneRouteDtlResult(List<SetPrivatePlaneRouteDtlResult> pLstSetPrivatePlaneRouteDtlResult) {
            if (pLstSetPrivatePlaneRouteDtlResult != null && pLstSetPrivatePlaneRouteDtlResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstSetPrivatePlaneRouteDtlResult, "SetPrivatePlaneRouteDtlResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }


        private XElement GetXmlForCheckInServiceResult(GetCheckInServiceResult pSetCheckInServiceResult) {
            if (pSetCheckInServiceResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pSetCheckInServiceResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForCheckInServiceResult(List<GetCheckInServiceResult> pLstSetCheckInServiceResult) {
            if (pLstSetCheckInServiceResult != null && pLstSetCheckInServiceResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstSetCheckInServiceResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForBookingHotelResult(GetBookingHotelResult pGetBookingHotelResult) {
            if (pGetBookingHotelResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pGetBookingHotelResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }


        private XElement GetXmlForBookingHotelResult(List<GetBookingHotelResult> pLstGetBookingHotelResult) {
            if (pLstGetBookingHotelResult != null && pLstGetBookingHotelResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstGetBookingHotelResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;

        }


        private XElement GetXmlForShowTicketBookingResult(GetBookingShowTicketResult pGetBookingShowTicketResult) {
            if (pGetBookingShowTicketResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pGetBookingShowTicketResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }


        private XElement GetXmlForShowTicketBookingResult(List<GetBookingShowTicketResult> pLstGetBookingShowTicketResult) {
            if (pLstGetBookingShowTicketResult != null && pLstGetBookingShowTicketResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstGetBookingShowTicketResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;

        }

        private XElement GetXmlForBookingShowTicketResult(GetBookingShowTicketResult pSetBookingShowTicketResult) {
            if (pSetBookingShowTicketResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pSetBookingShowTicketResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForBookingShowTicketResult(List<GetBookingShowTicketResult> pLstSetBookingShowTicketResult) {
            if (pLstSetBookingShowTicketResult != null && pLstSetBookingShowTicketResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstSetBookingShowTicketResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;

        }

        private XElement GetXmlForBookingRestaurantResult(GetBookingRestaurantResult pGetBookingRestaurantResult) {
            if (pGetBookingRestaurantResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pGetBookingRestaurantResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForBookingRestaurantResult(List<GetBookingRestaurantResult> pLstGetBookingRestaurantResult) {
            if (pLstGetBookingRestaurantResult != null && pLstGetBookingRestaurantResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstGetBookingRestaurantResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;

        }

        private XElement GetXmlForGetBookingVisaResult(GetBookingVisaResult pGetBookingVisaResult) {
            if (pGetBookingVisaResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pGetBookingVisaResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForGetBookingVisaResult(List<GetBookingVisaResult> pLstGetBookingVisaResult) {
            if (pLstGetBookingVisaResult != null && pLstGetBookingVisaResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstGetBookingVisaResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;

        }

        private XElement GetXmlForSetVisaCollectionResult(SetVisaCollectionResult pSetVisaCollectionResult) {
            if (pSetVisaCollectionResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pSetVisaCollectionResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }


        private XElement GetXmlForSetBookingTravelPackageResult(List<GetBookingTravelPackageResult> pLstSetBookingTravelPackageResult) {
            if (pLstSetBookingTravelPackageResult != null && pLstSetBookingTravelPackageResult.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLstSetBookingTravelPackageResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;

        }

        private XElement GetXmlForSetBookingTravelPackageResult(GetBookingTravelPackageResult pSetBookingTravelPackageResult) {
            if (pSetBookingTravelPackageResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pSetBookingTravelPackageResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForGetBookingTourGuideResult(GetBookingTourGuideResult pGetBookingTourGuideResult) {
            if (pGetBookingTourGuideResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pGetBookingTourGuideResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForGetBookingPickUpResult(GetBookingPickUpResult pGetBookingPickUpResult) {
            if (pGetBookingPickUpResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pGetBookingPickUpResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }
        private XElement GetXmlForGetBookingLeadingResult(GetBookingLeadingResult pGetBookingLeadingResult) {
            if (pGetBookingLeadingResult != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pGetBookingLeadingResult, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForSetHotelBookingRequestResult(SetHotelBookingRequestResult pRecord) {
            if (pRecord != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pRecord, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForHotelBookingRequestDtlResult(List<SetHotelBookingRequestDtlResult> pLst) {
            if (pLst != null && pLst.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLst, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForHotelDailyCheckin(List<GetHotelDailyCheckInRecordByRoombookingIdResult> pLst) {
            if (pLst != null && pLst.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pLst, "GetHotelDailyCheckInRecordByRoombookingIdResult", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXmlForRoomBookingDetailsResult(GetBookingRoomResult pRecord) {
            if (pRecord != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pRecord, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else return null;
        }

        private XElement GetXmlForCashTransfer(SetCashTransferResult pRecord) {
            if (pRecord != null) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pRecord, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        private XElement GetXMLForCashTransferDtl(List<SetCashTransferDtlResult> pRecord) {
            if (pRecord != null && pRecord.Count > 0) {
                XmlDocument xmlDocument = new XmlDocument();
                XmlNode xmlRootNode = xmlDocument.CreateElement("DataSet");
                xmlDocument.AppendChild(xmlRootNode);
                Set_SubAttribute(pRecord, "Record", xmlDocument, xmlRootNode);
                return XElement.Parse(xmlDocument.InnerXml);
            } else
                return null;
        }

        #endregion GetXmlFor

        #endregion

        #region Hotel
        public List<GetHotel_BookingResult> GetHotel(GetHotelRt pRt, ref string pMsg) {
            List<GetHotel_BookingResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetHotel_Booking(pRt.pStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetHotel", e);
                throw new Exception(e.Message);
            }
        }

        public List<GetHotelRoom_BookingResult> GetHotelRoom(GetHotelRoomRt pRt, ref string pMsg) {
            List<GetHotelRoom_BookingResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetHotelRoom_Booking(pRt.pStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetHotelRoom", e);
                throw new Exception(e.Message);
            }
        }

        public List<GetRoomAllotment_BookingResult> GetRoomAllotment(GetRoomAllotmentRt pRt, ref string pMsg) {
            List<GetRoomAllotment_BookingResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRoomAllotment_Booking(pRt.pStatus, pRt.pwServiceCounterRid, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum, pRt.pwHotelRid).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (System.Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetRoomAllotment", e);
                throw new Exception(e.Message);
            }
        }
        public List<GetRoomAllotmentNotServiceCounter_BookingResult> GetRoomAllotmentNoServiceCounter(GetRoomAllotmentRt pRt, ref string pMsg) {
            List<GetRoomAllotmentNotServiceCounter_BookingResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRoomAllotmentNotServiceCounter_Booking(pRt.pStatus, pRt.pwServiceCounterRid, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum, pRt.pwHotelRid).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (System.Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetRoomAllotment", e);
                throw new Exception(e.Message);
            }
        }
        #endregion

        #region Check is RoomNumber existing 
        public List<GetRoomNoResult> CheckRoomNo(GetRoomNoRt pRt, ref string pMsg) {
            List<GetRoomNoResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    list = dc.GetRoomNo(pRt.pFromDt, pRt.pToDt, pRt.pHotelRid, pRt.pRoomNo, pRt.pBookingRoomId).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetPerson", e);
                throw new Exception(e.Message);
            }
        }
        #endregion

        public List<GetPerson_BookingResult> GetPerson(GetPersonRt pRt, ref string pMsg) {
            List<GetPerson_BookingResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetPerson_Booking(pRt.pAgentCodeIn, pRt.pAgentCode, pRt.pCName, pRt.pRole, pRt.pStatus, pRt.bLangCd, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetPerson", e);
                throw new Exception(e.Message);
            }
        }

        public List<GetPersonAuth_BookingResult> GetPersonAuth(GetPersonAuthRt pRt, ref string msg) {
            List<GetPersonAuth_BookingResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetPersonAuth_Booking(pRt.pAgentCodeIn, pRt.pAgentCode, pRt.pCName, pRt.pRole, pRt.pStatus, pRt.bLangCd, pRt.bPageNum, pRt.bPageSize).ToList();
                    msg = "OK";
                }
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetPersonAuth", e);
                msg = e.Message;
            }

            return list;
        }

        public List<GetPersonList_BookingResult> GetPersonList(ref string pMsg) {
            List<GetPersonList_BookingResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    list = dc.GetPersonList_Booking().ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetPersonList", e);
                throw new Exception(e.Message);
            }
        }

        public List<GetTicketCollectionPoint_BookingResult> GetTicketCollectionPoint(GetTicketCollectionPointRt pRt, ref string pMsg) {
            List<GetTicketCollectionPoint_BookingResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetTicketCollectionPoint_Booking(pRt.pwCode, pRt.pName, pRt.pStatus, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd, pRt.pBookingType).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetTicketCollectionPoint", e);
                throw new Exception(e.Message);
            }
        }

        public List<GetRoute_BookingResult> GetRoute(GetRouteRt pRt, ref string pMsg) {
            List<GetRoute_BookingResult> list = null;
            try {
                using (var DC = new BookingDataContext(crmConnectionString)) {
                    DC.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = DC.GetRoute_Booking(pRt.pwRouteFrom, pRt.pwRouteTo, pRt.pwVehicle, pRt.pwStatus, pRt.bPageSize, pRt.bPageNum, pRt.pwLangCd).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetRoute", e);
                throw new Exception(e.Message);
            }
        }

        public List<GetExpenseType_BookingResult> GetExpenseType(GetExpenseTypeRt pRt, ref string pMsg) {
            List<GetExpenseType_BookingResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetExpenseType_Booking(pRt.pwExpenseCategory, pRt.pwCode, pRt.pName, pRt.pStatus, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetExpenseType", e);
                throw new Exception(e.Message);
            }
        }

        public List<GetExpenseSubtype_BookingResult> GetExpenseSubtype(GetExpenseSubtypeRt pRt, ref string pMsg) {
            List<GetExpenseSubtype_BookingResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetExpenseSubtype_Booking(pRt.wExpenseTypeId.ToString(), pRt.pCode, pRt.pName, pRt.pStatus, pRt.pLangcd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetExpenseSubtype", e);
                throw new Exception(e.Message);
            }
        }

        public List<GetVoucher_BookingResult> GetVoucher(GetVoucherRt pRt, ref string pMsg) {
            List<GetVoucher_BookingResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetVoucher_Booking(pRt.pCounterRID, pRt.pCorpordateRID, pRt.pVoucherRefNo, pRt.pVoucherType, pRt.pStatus, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd, pRt.pFromVoucherRefNo, pRt.pToVoucherRefNo).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetVoucher", e);
                throw new Exception(e.Message);
            }
        }

        public List<GetShow_BookingResult> GetShow(GetShowRt pRt, ref string pMsg) {
            List<GetShow_BookingResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetShow_Booking(pRt.pwName, pRt.pwStatus, pRt.bPageSize, pRt.bPageNum, pRt.pLangcd).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetShow", e);
                throw new Exception(e.Message);
            }
        }

        public List<SetDocumentResult> SetDocument(SetDocumentRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDocumentResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmdocConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pDocumentModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    list = dc.SetDocument(pXML, pRt.bActionType, pRt.bMainCompNo, new System.Data.Linq.Binary(pRt.pByteFile), pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("SetDocument", e);
            }

            return list;

        }

        public List<GetDocumentByRowIDResult> GetDocumentByRowID(GetDocumentByRowIDRt pRt, ref string pMsg) {
            List<GetDocumentByRowIDResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmdocConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetDocumentByRowID(pRt.pAgentCodeIn, pRt.pRowID, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetDocumentByRowID", e);
            }

            return list;
        }

        public List<GetServiceCounter_BookingResult> GetServiceCounter(GetServiceCounterRt pRt, string pwLangCd, ref string pMsg) {
            List<GetServiceCounter_BookingResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetServiceCounter_Booking(pRt.pDefaultHotelCode, pRt.pRegion, pRt.pName, pRt.pStatus, pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetServiceCounter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAssignedRoomTaskSheetLstResult> GetAssignedRoomTaskSheetLst(GetAssignedRoomTaskSheetLstRt pRt, ref string pMsg) {
            List<GetAssignedRoomTaskSheetLstResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetAssignedRoomTaskSheetLst(pRt.bMainCompNo, pRt.pHotelRequestRid, pRt.pRelatedType, pRt.pStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetTaskSheetLst_Base", e);
            }

            return list;
        }

        public List<GetHotelCheckInLstByHotelChangeRidResult> GetHotelCheckInLstByHotelChangeRid(GetHotelCheckInLstByHotelChangeRidRt pRt, ref string pMsg) {
            List<GetHotelCheckInLstByHotelChangeRidResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetHotelCheckInLstByHotelChangeRid(pRt.pHotelChangeRid, pRt.pRoomBookingRid, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetHotelCheckInLstByHotelChangeRid", e);
            }

            return list;
        }

        #region Cash Transfer
        public List<GetCashTransferResult> GetCashTransfer(GetCashTransferRt pRt, ref string pMsg) {
            List<GetCashTransferResult> _rtnLst = null;

            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCashTransfer(pRt.pRowID, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCashTransfer", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCashTransferLstResult> GetCashTransferLst(GetCashTransferLstRt pRt, ref string pMsg) {
            List<GetCashTransferLstResult> _rtnLst = null;

            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCashTransferLst(pRt.pRefNo, pRt.pInAgentCodeIn, pRt.pCashTransferStatus, pRt.pLangCd, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCashTransferLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCashTransferResult> SetCashTransfer(SetCashTransferRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCashTransferResult> _rtnLst = null;
            long? _cashTransferRid = 0;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    XElement _xml = null;
                    string _xmlStr = Transform.ToXML<SetCashTransferResult>(pRt.pLst).InnerXml;
                    _xml = XElement.Parse(_xmlStr);

                    _rtnLst = _dc.SetCashTransfer(_xml, null, pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRt.pCompNo, pRt.bCageCodeIn, pRt.pAuthBy, pRt.pType, pRt.pRemark,
                                                  0, pRt.bNonceToken, 'Y', ref _cashTransferRid, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCashTransfer", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCashTransferDtlResult> GetCashTransferDtl(GetCashTransferDtlRt pRt, ref string pMsg) {
            List<GetCashTransferDtlResult> _rtnLst = null;

            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCashTransferDtl(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCashTransferDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCashTransferDtlLstResult> GetCashTransferDtlLst(GetCashTransferDtlLstRt pRt, ref string pMsg) {
            List<GetCashTransferDtlLstResult> _rtnLst = null;

            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCashTransferDtlLst(pRt.pCashTransferRid, pRt.pBookingRid, pRt.pStatus, pRt.pLangCd, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCashTransferDtlLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCashTransferDtlResult> SetCashTransferDtl(SetCashTransferDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCashTransferDtlResult> _rtnLst = null;
            long? _cashTransferRid = pRt.pCashTransferRid;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    XElement _xml = null;
                    string _xmlStr = Transform.ToXML<SetCashTransferDtlResult>(pRt.pLst).InnerXml;
                    _xml = XElement.Parse(_xmlStr);
                    _rtnLst = _dc.SetCashTransferDtl(_xml, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref _cashTransferRid, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCashTransferDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBookingByCashTransferResult> GetBookingByCashTransfer(GetBookingByCashTransferRt pRt, ref string pMsg) {
            List<GetBookingByCashTransferResult> _rtnLst = null;

            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetBookingByCashTransfer(pRt.pCrtDt, pRt.pDebitAgentCodeIn, pRt.pLangCd, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingByCashTransfer", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<ActionCashTransferResult> ActionCashTransfer(ActionCashTransferRt pRt, ref long? pCashTransferRid, ref int? pErrCode, ref string pMsg) {
            List<ActionCashTransferResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXMLCashTransfer = null;
                    XElement pXMLCashTransferDtl = null;
                    XElement pXMLTransferCentre = null;
                    var propertyList = from ps in pRt.GetType().GetProperties()
                                       where ps.CanWrite
                                       select ps;

                    foreach (var property in propertyList) {
                        if (property.GetValue(pRt, null) is SetCashTransferResult) {
                            pXMLCashTransfer = GetXmlForCashTransfer((SetCashTransferResult)property.GetValue(pRt, null));
                            continue;
                        }

                        if (property.GetValue(pRt, null) is List<SetCashTransferDtlResult>) {
                            pXMLCashTransferDtl = GetXMLForCashTransferDtl((List<SetCashTransferDtlResult>)property.GetValue(pRt, null));
                            continue;
                        }
                    }

                    string _pXMLStr = AcsUtils.TransferCentre_ToXML(pRt.pTransferModel).InnerXml;
                    pXMLTransferCentre = XElement.Parse(_pXMLStr);
                    result = _dc.ActionCashTransfer(pXMLCashTransfer, pXMLCashTransferDtl, pXMLTransferCentre, pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRt.pCompNo, pRt.bCageCodeIn, pRt.pAuthBy, pRt.pType, pRt.pRemark,
                                                    pRt.bNonceToken, ref pCashTransferRid, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionCashTransfer", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAgentChipsByCage_CRMResult> GetAgentChipsByCage_CRM(GetAgentChipsByCage_CRMRt pRt, ref int? pErrCode, ref string pMsg) {
            List<GetAgentChipsByCage_CRMResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    result = _dc.GetAgentChipsByCage_CRM(pRt.pAgentCodeIn, pRt.pLocationGrp, pRt.pCurrCode, pRt.puserRid.ToString(), ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentChipsByCage_CRM", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAgentHoldAmount_ByCurrCode_CRMResult> GetAgentHoldAmount_ByCurrCode_CRM(GetAgentHoldAmount_ByCurrCode_CRMRt pRt, ref int? pErrCode, ref string pMsg) {
            List<GetAgentHoldAmount_ByCurrCode_CRMResult> result = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);


                    result = _dc.GetAgentHoldAmount_ByCurrCode_CRM(pRt.pAgentCodeIn, pRt.pCurrCode, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentHoldAmount_ByCurrCode_CRM", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCashTransferLst_UserControlResult> GetCashTransferLst_UserControl(GetCashTransferLst_UserControlRt pRt, ref string pMsg) {
            List<GetCashTransferLst_UserControlResult> _rtnLst = null;

            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCashTransferLst_UserControl(pRt.pBookingRid, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCashTransferLst_UserControl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCashTransferByBookingResult> GetCashTransferByBooking(GetCashTransferByBookingRt pRt, ref string pMsg) {
            List<GetCashTransferByBookingResult> _rtnLst = null;

            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCashTransferByBooking(pRt.pOutAgentCodeIn, pRt.pCrtDt, pRt.pLangCd, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCashTransferByBooking", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCashTransferCageDtlResult> GetCashTransferCageDtl(GetCashTransferCageDtlRt pRt, ref string pMsg) {
            List<GetCashTransferCageDtlResult> _rtnLst = null;

            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCashTransferCageDtl(pRt.pCashTranID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCashTransferCageDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCashTransferInAgentLstResult> GetCashTransferInAgentLst(ref string pMsg) {
            List<GetCashTransferInAgentLstResult> _rtnLst = null;

            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCashTransferInAgentLst().ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCashTransferInAgentLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region
        public List<GetTravelPackageTypeLstResult> GetTravelPackageTypeLst(GetTravelPackageTypeLstRt pRt, ref string pMsg) {
            List<GetTravelPackageTypeLstResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    list = dc.GetTravelPackageTypeLst(pRt.pStatus, pRt.pLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return list;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetTravelPackageTypeLst", e);
                throw new Exception(e.Message);
            }
        }
        #endregion

        #region Spa

        public List<GetSpaListResult> GetSpaList(GetSpaListRt pRt, ref string pMsg) {
            List<GetSpaListResult> _rtnList = null;
            try {
                using (BookingDataContext _dc = new BookingDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSpaList(pRt.pStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpaList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region 部門酒店訂房管理
        public List<GetDeptRoomRequestHotelLstResult> GetDeptRoomRequestHotelLst(GetDeptRoomRequestHotelLstRt pRt, ref string pMsg) {
            List<GetDeptRoomRequestHotelLstResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetDeptRoomRequestHotelLst(pRt.pDeptCd, pRt.pRegionCd, pRt.pHotelType, pRt.pDate, pRt.pStatus, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetDeptRoomRequestHotelLst", e);
            }

            return list;
        }

        public List<GetDeptRoomRequestSummaryLstResult> GetDeptRoomRequestSummaryLst(GetDeptRoomRequestSummaryLstRt pRt, ref string pMsg) {
            List<GetDeptRoomRequestSummaryLstResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetDeptRoomRequestSummaryLst(pRt.pDeptCd, pRt.pRegionCd, pRt.pHotelType, pRt.pHotelRid, pRt.pDate, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetDeptRoomRequestSummaryLst", e);
            }

            return list;
        }

        public List<SetDeptRequsetRoomResult> SetDeptRequsetRoom(SetDeptRequsetRoomRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDeptRequsetRoomResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pSetDeptReqRoomModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    list = dc.SetDeptRequsetRoom(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.pReturnResultSet, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.SetDeptRequsetRoom", e);
            }

            return list;

        }

        public List<SetDeptResponseRoomResult> SetDeptResponseRoom(SetDeptResponseRoomRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDeptResponseRoomResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pDeptRespRoomLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    list = dc.SetDeptResponseRoom(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.pReturnResult, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.SetDeptResponseRoom", e);
            }

            return list;

        }

        public List<GetDeptRequestRoomLstResult> GetDeptRequestRoomLst(GetDeptRequestRoomLstRt pRt, ref string pMsg) {
            List<GetDeptRequestRoomLstResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetDeptRequestRoomLst(XElement.Parse(pRt.pFilterXML), pRt.bSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetDeptRequestRoomLst", e);
            }

            return list;
        }

        public List<GetDeptResponseRoomLstResult> GetDeptResponseRoomLst(GetDeptResponseRoomLstRt pRt, ref string pMsg) {
            List<GetDeptResponseRoomLstResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetDeptResponseRoomLst(pRt.pDeptReqRoomRid).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetDeptResponseRoomLst", e);
            }

            return list;
        }

        public List<GetRollingAndWinLossForThreeMonthResult> GetRollingAndWinLossForThreeMonth(GetRollingAndWinLossForThreeMonthRt pRt, ref string pMsg) {
            List<GetRollingAndWinLossForThreeMonthResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRollingAndWinLossForThreeMonth(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetRollingAndWinLossForThreeMonth", e);
            }

            return list;
        }

        public List<GetDeptRoomCalendarSummaryResult> GetDeptRoomCalendarSummary(GetDeptRoomCalendarSummaryRt pRt, ref string pMsg) {
            List<GetDeptRoomCalendarSummaryResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetDeptRoomCalendarSummary(pRt.pDeptCd, pRt.pRegionCd, pRt.pHotelType, pRt.pHotelRid, pRt.pRoomRid, pRt.pStartDate, pRt.pEndDate).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetDeptRoomCalendarSummary", e);
            }

            return list;
        }

        public List<GetEventCalendarSummaryResult> GetEventCalendarSummary(GetEventCalendarSummaryRt pRt, ref string pMsg) {
            List<GetEventCalendarSummaryResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetEventCalendarSummary(pRt.pDeptCd, pRt.pStartDate, pRt.pEndDate, pRt.pType).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetDeptRoomCalendarSummary", e);
            }

            return list;
        }

        public List<GetAgentIdentityResult> GetAgentIdentity(GetAgentIdentityRt pRt, ref string pMsg) {
            List<GetAgentIdentityResult> list = null;
            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetAgentIdentity(pRt.pAgentCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetAgentIdentity", e);
            }

            return list;
        }


        public List<GetDeptRequestRoomByRowIdResult> GetDeptRequestRoomByRowId(GetDeptRequestRoomByRowIdRt pRt, ref string pMsg) {
            List<GetDeptRequestRoomByRowIdResult> list = null;

            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetDeptRequestRoomByRowId(pRt.pRowId).ToList();
                    pMsg = "OK";
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetDeptRequestRoomByRowId", e);
            }

            return list;
        }

        public List<GetDeptReqRoomHotelDailyLstResult> GetDeptReqRoomHotelDailyLst(GetDeptReqRoomHotelDailyLstRt pRt, ref string pMsg) {
            List<GetDeptReqRoomHotelDailyLstResult> list = null;

            try {
                using (var dc = new BookingDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetDeptReqRoomHotelDailyLst(pRt.pHotemRoomRid, pRt.pStartDate, pRt.pEndDate).ToList();
                    pMsg = "OK";
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("BookingInfo.GetDeptReqRoomHotelDailyLst", e);
            }

            return list;
        }
        #endregion
    }
}

