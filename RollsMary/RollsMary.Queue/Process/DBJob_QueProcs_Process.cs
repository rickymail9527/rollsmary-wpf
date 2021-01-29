using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Globalization;
using System.Linq;
using System.Web;
using System.Xml.Linq;
using Newtonsoft.Json;
using RollsMary.Data.Infos.Report;
using RollsMary.Data.Infos.SMS;
using RollsMary.Data.RequestModels.SMS;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Model;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Resources;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        private int __dalayTimeQueProcs = Share.Global.Params.DelayTimeQueProcs;
        public void ProcessQueProcs(long? pRowId, ref string pRtnBatchNo) {
            __info.ExecuteQueProcs(pRowId, ref pRtnBatchNo, __dalayTimeQueProcs);
        }

        public void ProcessIOUWarnSMS(DateTime pDate, string pMType, string pTel) {
            List<GetIOUWarnByDateResult> _rtnList = __info.GetIOUWarnByDate(pDate, pMType);
            SMSInfo _smsInfo = new SMSInfo();

            foreach (GetIOUWarnByDateResult _rtn in _rtnList) {
                string pMsg = "";
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.pRowID = _rtn.RowID;
                pRt.pSMSType = SMSTemplateType.SMS_IOUWARN;
                pRt.bMainCompNo = 10;
                pRt.pTelNo = pTel;
                pRt.pAgentCodeIn = _rtn.wAgentCodeIn;
                pRt.pData = _rtn;
                pRt.pCompNo = 95;
                pRt.pCageCodeIn = "9500000001";
                try {
                    __info.SetTransferSMS(pRt, ref pMsg);
                    if (pMsg == "OK") {
                        __info.SetIOUWarnSent(_rtn.RowID);
                    }
                } catch (Exception _ex) {
                    WriteEventLog(_ex.Message);
                }
            }
        }

        public void ProcessChipTranIntSMS(string pBatchNo) {
            List<GetChipTranInterestRowID_ByBatchNoResult> _rtnList = __info.GetChipTranInterestRowID_ByBatchNo(pBatchNo);
            SMSInfo _smsInfo = new SMSInfo();

            foreach (GetChipTranInterestRowID_ByBatchNoResult _rtn in _rtnList) {
                string pMsg = "";
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.pRowID = _rtn.RowID;
                pRt.pSMSType = SMSTemplateType.SMS_MONTHLYINT;
                pRt.bMainCompNo = 10;
                try {
                    __info.SetTransferSMS(pRt, ref pMsg);

                } catch (Exception _ex) {
                    WriteEventLog(_ex.Message);
                }
            }
        }


        public void ProcessEasyBetAgentDailySMS(string pAgentCodeIn, DateTime pDate) {
            SMSInfo _smsInfo = new SMSInfo();

            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pAgentCodeIn = pAgentCodeIn;
            pRt.pDate = pDate;
            pRt.pSMSType = SMSTemplateType.SMS_EASYBET_AGENTDAILY;
            pRt.bMainCompNo = 95;
            try {
                __info.SetTransferSMS(pRt, ref pMsg);

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessExpiredHoldSMS(long pRowID) {
            SMSInfo _smsInfo = new SMSInfo();

            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = pRowID;
            pRt.pSMSType = SMSTemplateType.SMS_ROLLTRAN_EXPIRED_HOLD;
            pRt.bMainCompNo = 95;
            try {
                List<GetSMSRollTranHoldExpiredResult> _rtnList = __info.GetSMSRollTranHoldExpired(pRowID);
                if (_rtnList.Count > 0) {
                    SMSRollTranExpiredHoldModel _SMSRollTranExpiredHoldModel = _rtnList.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSRollTranExpiredHoldModel>()).FirstOrDefault();
                    pRt.pData = _SMSRollTranExpiredHoldModel;
                    __info.SetTransferSMS(pRt, ref pMsg);
                }
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessAgentTranLogSMS(long pRowID) {
            SMSInfo _smsInfo = new SMSInfo();

            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = pRowID;
            pRt.pSMSType = SMSTemplateType.SMS_AGENTTRAN;
            pRt.bMainCompNo = 95;
            try {
                __info.SetTransferSMS(pRt, ref pMsg);

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessThumbnailPhoto(string pGuid) {
            SMSInfo _smsInfo = new SMSInfo();

            string pMsg = "";

            try {
                __info.ProcessThumbnailPhoto(pGuid, ref pMsg);

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }
        public void ProcessEasyBetDailySMS(DateTime pDate) {
            SMSInfo _smsInfo = new SMSInfo();

            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pDate = pDate;
            pRt.pSMSType = SMSTemplateType.SMS_EASYBET_SUNPEOPLEDAILY;
            pRt.bMainCompNo = 95;
            try {
                __info.SetTransferSMS(pRt, ref pMsg);

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }


        public void SetChipTranIntSMSRequest(string pYear, string pMonth) {
            string pMsg = "";
            try {
                __info.GetChipIntTmpBatchNo(pYear, pMonth, ref pMsg);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessExpDaily(DateTime pDate, string pSettleYearMth, string pAgentCodeIn) {
            try {
                __info.SetDailyExpRollingSMS(pDate, pSettleYearMth, pAgentCodeIn);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessExpDailyV3(DateTime pDate, string pSettleYearMth, string pAgentCodeIn) {
            try {
                __info.SetDailyExpPointSMSV3(pDate, pSettleYearMth, pAgentCodeIn);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessTelbAgentDailySum(string pAgentCodeIn, DateTime pDate) {
            try {
                __info.SetTelbAgentDailySumSMS(pAgentCodeIn, pDate);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessMonthlyInterestSMS(string Guid) {
            List<GetChipTran_ByGuid_QueueResult> _rtnList = __info.GetChipTran_ByGuid_Queue(Guid);
            SMSInfo _smsInfo = new SMSInfo();

            foreach (GetChipTran_ByGuid_QueueResult _rtn in _rtnList) {
                string pMsg = "";
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.pRowID = _rtn.RowID;
                pRt.pSMSType = SMSTemplateType.SMS_MTH_INTER_WORK;
                pRt.bMainCompNo = 10;
                //pRt.bActionType = 'I';
                try {
                    __info.SetTransferSMS(pRt, ref pMsg);

                } catch (Exception _ex) {
                    WriteEventLog(_ex.Message);
                }
            }
        }

        public void ProcessCheckInReminder(long pBookingRid, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = pBookingRid;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_CHECKINBOOKING_REMINDER;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;

            try {
                List<GetSMSCheckInBookingResult> _rtnList = __info.GetSMSCheckInBooking(pBookingRid, pGuid, pLangCd);
                SMSInfo _smsInfo = new SMSInfo();
                if (_rtnList != null) {
                    string _lang = pLangCd;  //SMSEngine.LanguageUtils.CountryCodeToLangCode(pLangCd);
                    GetSMSCheckInBookingResult _smsCheckInDataSet = _rtnList.FirstOrDefault();
                    GetAgent_ByKeyResult _agent = __info.GetAgent_ByKey(_smsCheckInDataSet.wApprovalAgentCodeIn);

                    pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                    pRt.bLang = SMSEngine.LanguageUtils.LangCodeToCountryCode(pLangCd);
                    pRt.pData = _smsCheckInDataSet;
                    pRt.pExtNo = _agent.wTelSMS;
                    __info.SetTransferSMS(pRt, ref pMsg);
                }
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                //throw;
            }

        }

        public void ProcessCustwinlossOpenSMSCRM(string pAgentCodeIn, string pCompNo, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = 0;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_INV_CUSTWINLOSS_OPEN;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;

            try {
                List<GetSMSCustwinlossOpenResult> _rtnList = __info.GetSMSCustwinlossOpen(pAgentCodeIn, pCompNo, pLangCd);
                SMSInfo _smsInfo = new SMSInfo();
                if (_rtnList != null) {
                    string _lang = pLangCd;  //SMSEngine.LanguageUtils.CountryCodeToLangCode(pLangCd);
                    GetSMSCustwinlossOpenResult _smsDataSet = _rtnList.FirstOrDefault();

                    pRt.pCompNo = Convert.ToInt16(pCompNo);
                    pRt.pAgentCodeIn = pAgentCodeIn;
                    pRt.bLang = SMSEngine.LanguageUtils.LangCodeToCountryCode(pLangCd);
                    pRt.pData = _smsDataSet;
                    __info.SetTransferSMS(pRt, ref pMsg);
                }
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                //throw;
            }

        }

        public void ProcessRoomBooking_ReminderSMSCRM(string pAgentCodeIn, string pBookingRoomRidXML, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = 0;     // pBookingRid;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_ROOMBOOKING_REMINDER;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;

            try {
                List<GetSMSRoomBooking_ReminderResult> _smsRoomDataList = __info.GetSMSRoomBooking_Reminder(pAgentCodeIn, pBookingRoomRidXML, pGuid, pLangCd);
                if (_smsRoomDataList != null) {
                    string _infoDtl = "";

                    GetSMSRoomBooking_ReminderResult _smsRoomDataSet = _smsRoomDataList.FirstOrDefault();


                    // Get Lookup
                    GetAgent_ByKeyResult _agent = __info.GetAgent_ByKey(_smsRoomDataSet.wAgentCodeIn);
                    string _lang = pLangCd;
                    //List<GetCRMDBLookupResult> _lookup = __info.GetCRMLookup(_lang);
                    _infoDtl = "";
                    foreach (GetSMSRoomBooking_ReminderResult _rec in _smsRoomDataList) {
                        _infoDtl += "\r\n" + _rec.wHotelName + " " + _rec.wNoOfRoom.ToString() + "<wtxtSubfixTrip>";
                    }
                    _smsRoomDataSet.wCheckInDateStr = ((DateTime)_smsRoomDataSet.wCheckInDate).ToString("yyyy-MM-dd");
                    _smsRoomDataSet.wBookingInfo = _infoDtl;

                    pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                    pRt.bLang = SMSEngine.LanguageUtils.LangCodeToCountryCode(pLangCd);
                    pRt.pData = _smsRoomDataSet;
                    pRt.pExtNo = _agent.wTelSMS;

                    __info.SetTransferSMS(pRt, ref pMsg);
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }
        public void ProcessRoomBookingAgency_ReminderSMSCRM(string pAgentCodeIn, string pBookingRoomRidXML, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = 0;     // pBookingRid;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_ROOMBOOKINGAGENCY_REMINDER;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;

            try {
                List<GetSMSRoomBookingAgency_ReminderResult> _smsRoomDataList = __info.GetSMSRoomBookingAgency_Reminder(pAgentCodeIn, pBookingRoomRidXML, pGuid, pLangCd);
                if (_smsRoomDataList != null) {
                    string _infoDtl = "";

                    GetSMSRoomBookingAgency_ReminderResult _smsRoomDataSet = _smsRoomDataList.FirstOrDefault();


                    // Get Lookup
                    GetAgent_ByKeyResult _agent = __info.GetAgent_ByKey(_smsRoomDataSet.wAgentCodeIn);
                    string _lang = pLangCd;
                    //List<GetCRMDBLookupResult> _lookup = __info.GetCRMLookup(_lang);
                    _infoDtl = "";
                    foreach (GetSMSRoomBookingAgency_ReminderResult _rec in _smsRoomDataList) {
                        _infoDtl += "\r\n<wtxtTravelAgency>" + _rec.wHotelName + " " + _rec.wNoOfRoom.ToString() + "<wtxtSubfixTrip>";
                    }
                    _smsRoomDataSet.wCheckInDateStr = ((DateTime)_smsRoomDataSet.wCheckInDate).ToString("yyyy-MM-dd");
                    _smsRoomDataSet.wBookingInfo = _infoDtl;

                    pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                    pRt.bLang = SMSEngine.LanguageUtils.LangCodeToCountryCode(pLangCd);
                    pRt.pData = _smsRoomDataSet;
                    pRt.pExtNo = _agent.wTelSMS;

                    __info.SetTransferSMS(pRt, ref pMsg);
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }
        public void ProcessAirTicketBooking_ReminderSMSCRM(string pAgentCodeIn, string pPassengerRidXML, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = 0;     // pBookingRid;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_REMINDER;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;

            try {
                List<GetSMSAirTicketBooking_ReminderResult> _smsAirTicketDataMainList = __info.GetSMSAirTicketBooking_Reminder(pAgentCodeIn, pPassengerRidXML, pGuid, pLangCd);
                if (_smsAirTicketDataMainList != null) {
                    string _smsTripInfo = "";
                    int _count = 1;
                    //int _grpcount = 1;

                    GetSMSAirTicketBooking_ReminderResult _smsAirTicketDataFinalSet = _smsAirTicketDataMainList.FirstOrDefault();

                    // Get Lookup
                    GetAgent_ByKeyResult _agent = __info.GetAgent_ByKey(_smsAirTicketDataFinalSet.wApprovalAgentCodeIn);
                    string _lang = pLangCd;
                    //List<GetCRMDBLookupResult> _lookup = __info.GetCRMLookup(_lang);

                    //var _subGrpList = _smsAirTicketDataMainList.GroupBy(g => new { g..wBookingRid }).Select(cl => new { cl.First().wBookingRid }).ToList();
                    //foreach (var grpLst in _subGrpList) {
                    List<GetSMSAirTicketBooking_ReminderResult> _smsAirTicketDataList = _smsAirTicketDataMainList.OrderBy(o => o.wLine).ToList();

                    GetSMSAirTicketBooking_ReminderResult _smsAirTicketDataSet = _smsAirTicketDataList.FirstOrDefault();

                    if (_smsAirTicketDataSet.wBookingFlightType.ToUpper() == "ONEWAY") {
                        _smsTripInfo += "<wtxtTrip>" + _smsAirTicketDataSet.wDepartureCityName + "<wtxtTo>" + _smsAirTicketDataSet.wArrivalCityName + "\r\n";
                        _smsTripInfo += "<wtxtDepartureDateTime>" + (_smsAirTicketDataSet.wIsWaiting == 'Y' ? "<wtxtNotConfirmDate>" : _smsAirTicketDataSet.wTakeOffDateTime.ToString("yyyy-MM-dd HH:mm"));

                    } else if (_smsAirTicketDataSet.wBookingFlightType.ToUpper() == "ROUND") {
                        GetSMSAirTicketBooking_ReminderResult _OutboundFlight = _smsAirTicketDataList.OrderBy(q => q.wTakeOffDateTime).FirstOrDefault();
                        GetSMSAirTicketBooking_ReminderResult _ReturnFlight = _smsAirTicketDataList.OrderByDescending(q => q.wTakeOffDateTime).FirstOrDefault();
                        _smsTripInfo += "<wtxtTrip>" + _OutboundFlight.wDepartureCityName + "<wtxtFromTo>" + _OutboundFlight.wArrivalCityName + "\r\n";
                        _smsTripInfo += "<wtxtOutboundDepartureDateTime>" + (_OutboundFlight.wIsWaiting == 'Y' ? "<wtxtNotConfirmDate>" : _OutboundFlight.wTakeOffDateTime.ToString("yyyy-MM-dd HH:mm")) + "\r\n";
                        _smsTripInfo += "<wtxtReturnDepartureDateTime>" + (_ReturnFlight.wIsWaiting == 'Y' ? "<wtxtNotConfirmDate>" : _ReturnFlight.wTakeOffDateTime.ToString("yyyy-MM-dd HH:mm"));

                    } else if (_smsAirTicketDataSet.wBookingFlightType.ToUpper() == "MULTI") {
                        _count = 1;
                        foreach (GetSMSAirTicketBooking_ReminderResult resultDtl in _smsAirTicketDataList.OrderBy(q => q.wLine)) {
                            // First Trip , Second Trip, 3th, 4th...... n Trip
                            _smsTripInfo += "<wtxtPrefixTrip>" + resultDtl.wLine.ToString() + "<wtxtSubfixTrip>";
                            _smsTripInfo += resultDtl.wDepartureCityName + "<wtxtTo>" + resultDtl.wArrivalCityName + "\r\n";
                            _smsTripInfo += "<wtxtDepartureDateTime>" + (resultDtl.wIsWaiting == 'Y' ? "<wtxtNotConfirmDate>" : resultDtl.wTakeOffDateTime.ToString("yyyy-MM-dd HH:mm"));
                            _count++;
                            if (_count <= _smsAirTicketDataList.Count())
                                _smsTripInfo += "\r\n";
                        }
                    }
                    _smsTripInfo += "\r\n";

                    _smsAirTicketDataFinalSet.wTripInfoDtl = _smsTripInfo;
                    pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                    pRt.bLang = SMSEngine.LanguageUtils.LangCodeToCountryCode(pLangCd);
                    pRt.pData = _smsAirTicketDataFinalSet;
                    pRt.pExtNo = _agent.wTelSMS;

                    __info.SetTransferSMS(pRt, ref pMsg);
                }


            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessAirTicketBookingWait_ReminderSMSCRM(string pAgentCodeIn, string pPassengerRidXML, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = 0;     // pBookingRid;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;

            try {
                List<GetSMSAirTicketBookingWait_ReminderResult> _smsAirTicketDataMainList = __info.GetSMSAirTicketBookingWait_Reminder(pAgentCodeIn, pPassengerRidXML, pGuid, pLangCd);
                if (_smsAirTicketDataMainList != null) {
                    string _smsTripInfo = "";
                    int _count = 1;
                    //int _grpcount = 1;

                    GetSMSAirTicketBookingWait_ReminderResult _smsAirTicketDataFinalSet = _smsAirTicketDataMainList.FirstOrDefault();

                    // Get Lookup
                    GetAgent_ByKeyResult _agent = __info.GetAgent_ByKey(_smsAirTicketDataFinalSet.wApprovalAgentCodeIn);
                    string _lang = pLangCd;
                    //List<GetCRMDBLookupResult> _lookup = __info.GetCRMLookup(_lang);

                    //var _subGrpList = _smsAirTicketDataMainList.GroupBy(g => new { g..wBookingRid }).Select(cl => new { cl.First().wBookingRid }).ToList();
                    //foreach (var grpLst in _subGrpList) {
                    List<GetSMSAirTicketBookingWait_ReminderResult> _smsAirTicketDataList = _smsAirTicketDataMainList.Where(q => q.wIsWaiting == 'Y').OrderBy(o => o.wLine).ToList();

                    GetSMSAirTicketBookingWait_ReminderResult _smsAirTicketDataSet = _smsAirTicketDataList.FirstOrDefault();

                    if (_smsAirTicketDataSet.wBookingFlightType.ToUpper() == "ONEWAY") {
                        _smsTripInfo += "<wtxtTrip>" + _smsAirTicketDataSet.wDepartureCityName + "<wtxtTo>" + _smsAirTicketDataSet.wArrivalCityName;
                        //_smsTripInfo += "<wtxtPassengerName>" + _smsAirTicketDataSet.wPassengerName;

                    } else if (_smsAirTicketDataSet.wBookingFlightType.ToUpper() == "ROUND") {
                        // Outbound Flight

                        GetSMSAirTicketBookingWait_ReminderResult _OutboundFlight = _smsAirTicketDataList.OrderBy(q => q.wTakeOffDateTime).FirstOrDefault();
                        _smsTripInfo += "<wtxtTrip>" + _OutboundFlight.wDepartureCityName + "<wtxtFromTo>" + _OutboundFlight.wArrivalCityName;
                        // _smsTripInfo += "<wtxtPassengerName>" + _OutboundFlight.wPassengerName;

                    } else if (_smsAirTicketDataSet.wBookingFlightType.ToUpper() == "MULTI") {
                        _count = 1;
                        foreach (GetSMSAirTicketBookingWait_ReminderResult resultDtl in _smsAirTicketDataList.OrderBy(q => q.wLine)) {
                            // First Trip , Second Trip, 3th, 4th...... n Trip
                            //_smsTripInfo += "<wtxtPrefixTrip>" + resultDtl.wLine.ToString() + "<wtxtSubfixTrip>";
                            _smsTripInfo += "<wtxtPrefixTrip>" + _count.ToString() + "<wtxtSubfixTrip>";
                            _smsTripInfo += resultDtl.wDepartureCityName + "<wtxtTo>" + resultDtl.wArrivalCityName;

                            _count++;
                            if (_count <= _smsAirTicketDataList.Count())
                                _smsTripInfo += "\r\n";
                        }
                        //_smsTripInfo += "<wtxtComma><wtxtPassengerName>" + _smsAirTicketDataList.FirstOrDefault().wPassengerName;
                    }

                    //  _grpcount++;
                    // if (_grpcount <= _subGrpList.Count())
                    _smsTripInfo += "\r\n";

                    //}

                    _smsAirTicketDataFinalSet.wTripInfoDtl = _smsTripInfo;
                    pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                    pRt.bLang = SMSEngine.LanguageUtils.LangCodeToCountryCode(pLangCd);
                    pRt.pData = _smsAirTicketDataFinalSet;
                    pRt.pExtNo = _agent.wTelSMS;

                    __info.SetTransferSMS(pRt, ref pMsg);
                }



            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessHeliBookingSMSCRM(long pBookingRid, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = pBookingRid;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_HELIBOOKING_REMINDER;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;

            try {
                GetSMSHeliBookingResult _smsHeliDataSet = __info.GetSMSHeliBooking(pBookingRid, pGuid, pLangCd);
                if (_smsHeliDataSet != null) {
                    string _routeFrom = "";
                    string _routeTo = "";

                    // Get Lookup
                    GetAgent_ByKeyResult _agent = __info.GetAgent_ByKey(_smsHeliDataSet.wApprovalAgentCodeIn);
                    //string _lang = SMSEngine.LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                    string _lang = pLangCd;  //SMSEngine.LanguageUtils.CountryCodeToLangCode(pLangCd);
                    List<GetCRMDBLookupResult> _lookup = __info.GetCRMLookup(_lang);

                    if (_lookup.Where(q => q.wType == "HELICOPTER_ROUTE_LOCATION" && q.wCode == _smsHeliDataSet.wRouteFrom).Any()) {
                        _routeFrom = _lookup.Where(q => q.wType == "HELICOPTER_ROUTE_LOCATION" && q.wCode == _smsHeliDataSet.wRouteFrom).FirstOrDefault().wTitle;
                    }
                    if (_lookup.Where(q => q.wType == "HELICOPTER_ROUTE_LOCATION" && q.wCode == _smsHeliDataSet.wRouteTo).Any()) {
                        _routeTo = _lookup.Where(q => q.wType == "HELICOPTER_ROUTE_LOCATION" && q.wCode == _smsHeliDataSet.wRouteTo).FirstOrDefault().wTitle;
                    }
                    _smsHeliDataSet.wRoute = _routeFrom + "<wtxtTo>" + _routeTo;

                    pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                    pRt.bLang = SMSEngine.LanguageUtils.LangCodeToCountryCode(pLangCd);
                    pRt.pData = _smsHeliDataSet;
                    pRt.pExtNo = _agent.wTelSMS;

                    __info.SetTransferSMS(pRt, ref pMsg);
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }
        public void ProcessShowBookingSMSCRM(long pBookingRid, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = pBookingRid;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_SHOWBOOKING_REMINDER;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;

            try {
                GetSMSShowBookingResult _smsShowDataSet = __info.GetSMSShowBooking(pBookingRid, pGuid, pLangCd);
                if (_smsShowDataSet != null) {
                    GetAgent_ByKeyResult _agent = __info.GetAgent_ByKey(_smsShowDataSet.wApprovalAgentCodeIn);
                    string _lang = pLangCd;  //SMSEngine.LanguageUtils.CountryCodeToLangCode(pLangCd);
                    pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                    pRt.bLang = SMSEngine.LanguageUtils.LangCodeToCountryCode(pLangCd);
                    pRt.pData = _smsShowDataSet;
                    pRt.pExtNo = _agent.wTelSMS;

                    __info.SetTransferSMS(pRt, ref pMsg);
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessPrivatePlaneBooking_ReminderSMSCRM(string pAgentCodeIn, string pBookingRidXML, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = 0;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_REMINDER;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;

            try {
                List<GetSMSPrivatePlaneBooking_ReminderResult> _smsPrivatePlaneDataMainList = __info.GetSMSPrivatePlaneBooking_Reminder(pAgentCodeIn, pBookingRidXML, pGuid, pLangCd);
                if (_smsPrivatePlaneDataMainList != null) {
                    string _smsTripInfo = "";
                    int _count = 1;
                    int _grpcount = 1;

                    GetSMSPrivatePlaneBooking_ReminderResult _smsPrivatePlaneDataFinalSet = _smsPrivatePlaneDataMainList.FirstOrDefault();

                    // Get Lookup
                    GetAgent_ByKeyResult _agent = __info.GetAgent_ByKey(_smsPrivatePlaneDataFinalSet.wApprovalAgentCodeIn);
                    string _lang = pLangCd;
                    //List<GetCRMDBLookupResult> _lookup = __info.GetCRMLookup(_lang);

                    var _subGrpList = _smsPrivatePlaneDataMainList.GroupBy(g => new { g.wBookingRid }).Select(cl => new { cl.First().wBookingRid }).ToList();
                    foreach (var grpLst in _subGrpList) {
                        List<GetSMSPrivatePlaneBooking_ReminderResult> _smsPrivatePlaneDataList = _smsPrivatePlaneDataMainList.Where(q => q.wBookingRid == grpLst.wBookingRid).ToList();

                        GetSMSPrivatePlaneBooking_ReminderResult _smsPrivatePlaneDataSet = _smsPrivatePlaneDataList.FirstOrDefault();

                        if (_smsPrivatePlaneDataList.Select(s => s.wFlightType).FirstOrDefault() == "ONEWAY") {
                            //行程
                            _smsTripInfo += "\r\n<wtxtTrip>" + _smsPrivatePlaneDataSet.wGoDepartureCityName + "<wtxtTo>" + _smsPrivatePlaneDataSet.wGoArrivalCityName;
                            //起飛時間
                            _smsTripInfo += "\r\n<wtxtDepartDt>" + (_smsPrivatePlaneDataSet.wGoDepartTime != null ? _smsPrivatePlaneDataSet.wGoDepartTime.Value.ToString("yyyy-MM-dd HH:mm") : "");
                            //乘客姓名
                            _smsTripInfo += "\r\n<wtxtPassengerName>" + _smsPrivatePlaneDataSet.wPassengerName;

                        } else if (_smsPrivatePlaneDataList.Select(s => s.wFlightType).FirstOrDefault() == "ROUND") {
                            // Outbound Flight
                            GetSMSPrivatePlaneBooking_ReminderResult _OutboundFlight = _smsPrivatePlaneDataList.OrderBy(q => q.wGoDepartTime).FirstOrDefault();
                            GetSMSPrivatePlaneBooking_ReminderResult _ReturnFlight = _smsPrivatePlaneDataList.OrderByDescending(q => q.wGoDepartTime).FirstOrDefault();

                            //行程：
                            _smsTripInfo += "\r\n<wtxtTrip>" + _OutboundFlight.wGoDepartureCityName + "<wtxtFromTo>" + _OutboundFlight.wGoArrivalCityName;
                            //去程起飛時間
                            _smsTripInfo += "\r\n<wtxtOutboundFlightDt>" + (_OutboundFlight.wGoDepartTime != null ? _OutboundFlight.wGoDepartTime.Value.ToString("yyyy-MM-dd HH:mm") : "");
                            //回程起飛時間
                            _smsTripInfo += "\r\n<wtxtReturnFlightDt>" + (_ReturnFlight.wGoDepartTime != null ? _ReturnFlight.wGoDepartTime.Value.ToString("yyyy-MM-dd HH:mm") : "");
                            //乘客姓名
                            _smsTripInfo += "\r\n<wtxtPassengerName>" + _OutboundFlight.wPassengerName;

                        } else if (_smsPrivatePlaneDataList.Select(s => s.wFlightType).FirstOrDefault() == "MULTI") {
                            _count = 1;
                            foreach (GetSMSPrivatePlaneBooking_ReminderResult resultDtl in _smsPrivatePlaneDataList.OrderBy(q => q.wLine)) {
                                // First Trip , Second Trip, 3th, 4th...... n Trip
                                _smsTripInfo += "\r\n<wtxtPrefixTrip>" + resultDtl.wLine.ToString() + "<wtxtSubfixTrip>" + resultDtl.wGoDepartureCityName + "<wtxtTo>" + resultDtl.wGoArrivalCityName;
                                //起飛時間
                                _smsTripInfo += "\r\n<wtxtDepartDt>" + (resultDtl.wGoDepartTime != null ? resultDtl.wGoDepartTime.Value.ToString("yyyy-MM-dd HH:mm") : "");

                                _count++;
                            }
                            _smsTripInfo += "\r\n<wtxtPassengerName>" + _smsPrivatePlaneDataList.FirstOrDefault().wPassengerName;
                        }
                        _grpcount++;
                        if (_grpcount <= _subGrpList.Count())
                            _smsTripInfo += "\r\n";
                    }

                    _smsPrivatePlaneDataFinalSet.wTripInfoDtl = _smsTripInfo;

                    pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                    pRt.bLang = SMSEngine.LanguageUtils.LangCodeToCountryCode(pLangCd);
                    pRt.pData = _smsPrivatePlaneDataFinalSet;
                    pRt.pExtNo = _agent.wTelSMS;

                    __info.SetTransferSMS(pRt, ref pMsg);
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessFerryBookingSMSCRM(long pBookingRid, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = pBookingRid;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_FERRYBOOKING_REMINDER;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;

            try {
                GetSMSFerryBookingResult _smsFerryDataSet = __info.GetSMSFerryBooking(pBookingRid, pGuid, pLangCd);
                if (_smsFerryDataSet != null) {
                    string _routeFrom = "";
                    string _routeTo = "";
                    string _fareClass = "";
                    // Get Lookup
                    GetAgent_ByKeyResult _agent = __info.GetAgent_ByKey(_smsFerryDataSet.wApprovalAgentCodeIn);
                    //string _lang = SMSEngine.LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                    string _lang = pLangCd;  //SMSEngine.LanguageUtils.CountryCodeToLangCode(pLangCd);

                    List<GetCRMDBLookupResult> _lookup = __info.GetCRMLookup(_lang);


                    if (_lookup.Where(q => q.wType == "FERRY_ROUTE_LOCATION" && q.wCode == _smsFerryDataSet.wRouteFrom).Any()) {
                        _routeFrom = _lookup.Where(q => q.wType == "FERRY_ROUTE_LOCATION" && q.wCode == _smsFerryDataSet.wRouteFrom).FirstOrDefault().wTitle;
                    }
                    if (_lookup.Where(q => q.wType == "FERRY_ROUTE_LOCATION" && q.wCode == _smsFerryDataSet.wRouteTo).Any()) {
                        _routeTo = _lookup.Where(q => q.wType == "FERRY_ROUTE_LOCATION" && q.wCode == _smsFerryDataSet.wRouteTo).FirstOrDefault().wTitle;
                    }
                    if (_lookup.Where(q => q.wType == "FERRY_CLASS" && q.wCode == _smsFerryDataSet.wClassCd).Any()) {
                        _fareClass = _lookup.Where(q => q.wType == "FERRY_CLASS" && q.wCode == _smsFerryDataSet.wClassCd).FirstOrDefault().wTitle;
                    }

                    //wRoute
                    _smsFerryDataSet.wRoute = _routeFrom + (_smsFerryDataSet.wIsTwoWay == 'Y' ? "<wtxtFromTo>" : " <wtxtTo>") + _routeTo;

                    //wClass
                    _smsFerryDataSet.wClass = _fareClass + _smsFerryDataSet.wQuantity.ToString() + ((_smsFerryDataSet.wClassCd == "E" || _smsFerryDataSet.wClassCd == "S" || _smsFerryDataSet.wClassCd == "P") ? "<wtxtUnit_PCS>" : "<wtxtUnit_SET>");

                    _smsFerryDataSet.wDepartDtStr = ((DateTime)_smsFerryDataSet.wDepartDt).ToString("yyyy-MM-dd HH:mm");

                    //-----------------------------------------------------------------------------------------------------------------------

                    pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                    pRt.bLang = SMSEngine.LanguageUtils.LangCodeToCountryCode(pLangCd);
                    pRt.pData = _smsFerryDataSet;
                    pRt.pExtNo = _agent.wTelSMS;

                    __info.SetTransferSMS(pRt, ref pMsg);
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessLeadingBookingSMSCRM(long pBookingRid, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = pBookingRid;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_LEADINGBOOKING_REMINDER;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;

            try {
                GetSMSLeadingBookingResult _smsLeadingDataSet = __info.GetSMSLeadingBooking(pBookingRid, pGuid, pLangCd);
                if (_smsLeadingDataSet != null) {
                    GetAgent_ByKeyResult _agent = __info.GetAgent_ByKey(_smsLeadingDataSet.wApprovalAgentCodeIn);
                    string _lang = pLangCd;  //SMSEngine.LanguageUtils.CountryCodeToLangCode(pLangCd);

                    pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                    pRt.bLang = SMSEngine.LanguageUtils.LangCodeToCountryCode(pLangCd);
                    pRt.pData = _smsLeadingDataSet;
                    pRt.pExtNo = _agent.wTelSMS;

                    __info.SetTransferSMS(pRt, ref pMsg);
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessPickupDropOffBookingSMSCRM(long pBookingRid, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = pBookingRid;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;

            try {
                GetSMSPickupDropOffBookingResult _smsPickupDropOffDataSet = __info.GetSMSPickupDropOffBooking(pBookingRid, pGuid, pLangCd);
                if (_smsPickupDropOffDataSet != null) {
                    GetAgent_ByKeyResult _agent = __info.GetAgent_ByKey(_smsPickupDropOffDataSet.wApprovalAgentCodeIn);
                    string _lang = pLangCd;  //SMSEngine.LanguageUtils.CountryCodeToLangCode(pLangCd);

                    // string _smsRegionName = "";
                    //string _smsCity = "";
                    //string _smsAirportName = "";
                    int _noOfClient = 0;

                    if (_smsPickupDropOffDataSet.wPassengerName != null) {
                        string[] _paxLst = _smsPickupDropOffDataSet.wPassengerName.Split(',');
                        _noOfClient = _paxLst.Count();
                    }
                    _smsPickupDropOffDataSet.wNoOfPeople = _noOfClient;

                    // Look Up
                    /*
                    List<GetCRMDBLookupResult> _lookup = __info.GetCRMLookup(_lang);

                    if (_smsPickupDropOffDataSet.wPickUpDropOff == "PU") {
                        _smsCity = _smsPickupDropOffDataSet.wDepartureCity;
                        _smsAirportName = _smsPickupDropOffDataSet.wDepartureAirportName;
                    } else {
                        _smsCity = _smsPickupDropOffDataSet.wArrivalCity;
                        _smsAirportName = _smsPickupDropOffDataSet.wArrivalAirportName;
                    }

                    if (_lookup.Where(q => q.wType == "CITY" && q.wCode == _smsCity).Any() && _smsCity != "")
                        _smsRegionName = _lookup.Where(q => q.wType == "CITY" && q.wCode == _smsCity).FirstOrDefault().wTitle;

                    _smsRegionName += _smsAirportName;

                    _smsPickupDropOffDataSet.wRegionName = _smsRegionName;
                    */
                    _smsPickupDropOffDataSet.wTripInfo = _smsPickupDropOffDataSet.wDepartureAirportName + "<wtxtTo>" + _smsPickupDropOffDataSet.wArrivalAirportName;


                    pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                    pRt.bLang = SMSEngine.LanguageUtils.LangCodeToCountryCode(pLangCd);
                    pRt.pData = _smsPickupDropOffDataSet;
                    pRt.pExtNo = _agent.wTelSMS;

                    __info.SetTransferSMS(pRt, ref pMsg);
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessTravelPackageBookingSMSCRM(long pBookingRid, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = pBookingRid;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;

            try {
                GetSMSTravelPackageBookingResult _smsTravelPackageDataSet = __info.GetSMSTravelPackageBooking(pBookingRid, pGuid, pLangCd);
                if (_smsTravelPackageDataSet != null) {
                    GetAgent_ByKeyResult _agent = __info.GetAgent_ByKey(_smsTravelPackageDataSet.wApprovalAgentCodeIn);
                    string _lang = pLangCd;

                    pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                    pRt.bLang = SMSEngine.LanguageUtils.LangCodeToCountryCode(pLangCd);
                    pRt.pData = _smsTravelPackageDataSet;
                    pRt.pExtNo = _agent.wTelSMS;

                    __info.SetTransferSMS(pRt, ref pMsg);
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessTourGuideBookingSMSCRM(long pBookingRid, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = pBookingRid;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING_REMINDER;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;

            try {
                GetSMSTourGuideBookingResult _smsTourGuideDataSet = __info.GetSMSTourGuideBooking(pBookingRid, pGuid, pLangCd);
                if (_smsTourGuideDataSet != null) {
                    GetAgent_ByKeyResult _agent = __info.GetAgent_ByKey(_smsTourGuideDataSet.wApprovalAgentCodeIn);
                    string _lang = pLangCd;

                    List<GetCRMDBLookupResult> _lookup = __info.GetCRMLookup(_lang);

                    // Look Up
                    if (_lookup.Where(q => q.wType == "REGION" && q.wCode == _smsTourGuideDataSet.wRegion).Any())
                        _smsTourGuideDataSet.wRegionName = _lookup.Where(q => q.wType == "REGION" && q.wCode == _smsTourGuideDataSet.wRegion).FirstOrDefault().wTitle;


                    pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                    pRt.bLang = SMSEngine.LanguageUtils.LangCodeToCountryCode(pLangCd);
                    pRt.pData = _smsTourGuideDataSet;
                    pRt.pExtNo = _agent.wTelSMS;

                    __info.SetTransferSMS(pRt, ref pMsg);
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public bool GenAgentSalaryPDF(string pYearMth, string pAgentCodeIn = "") {
            Helper.LogUtil.Log(Helper.LogType.Info, "Get in GenAgentSalaryPDF");

            List<string> _agentLst = new List<string>();
            NameValueCollection __valCollect = new NameValueCollection();
            AtRptSalaryStatement _rpt = null;
            byte[] file = null;
            string _queryStr = "";
            int? __errorCode = 0;
            string __errMsg = "";

            if (!string.IsNullOrEmpty(pAgentCodeIn)) {
                _agentLst.Add(pAgentCodeIn);
            } else {
                List<GetSettleTranForSalaryPDFResult> _lst = __info.GetSettleTranForSalaryPDF(pYearMth);

                _lst.ForEach(a => _agentLst.Add(a.wAgentCodeIn));
            }

            try {
                foreach (var _agentCodeIn in _agentLst) {
                    Helper.LogUtil.Log(Helper.LogType.Info, "IN GenAgentSalaryPDF Loop, _agentCodeIn = " + _agentCodeIn);

                    // Preview
                    _queryStr = "pReport=rSalaryStatement&pAgentCodeIns=" + _agentCodeIn + "&pYearMth=" + pYearMth + "&pCompNo=10&pLineGrp=&pUpdBy=1000000000&pUseOldFormat=N&pReprint=1&pPreview=1&pWatermark=PREVIEW&pLocationGrp=&pIsIncludeSummaryDownDtl=Y&pIsIncludeFoodDrinkBF=Y&pIsIncludeMarkerRpt=Y&pIsIncludeExpenseBF=Y&pIsIncludeMthEndExpense=Y&pLangCode=zh-TW&pLocationGrpDtl=&pTryRunMode=N";
                    __valCollect = HttpUtility.ParseQueryString(_queryStr);
                    _rpt = new AtRptSalaryStatement(__valCollect);
                    file = _rpt.ExportPDFReport();

                    Helper.LogUtil.Log(Helper.LogType.Info, "IN GenAgentSalaryPDF Loop, File length = " + file.Length.ToString());

                    _rpt.UploadToDocument(long.Parse(_agentCodeIn), pYearMth, file, FileType.SALARY_PREVIEW.ToString(), ref __errorCode, ref __errMsg);

                    //// Copy
                    //_queryStr = "pReport=rSalaryStatement&pAgentCodeIns=" + _agentCodeIn + "&pYearMth=" + pYearMth + "&pCompNo=10&pLineGrp=&pUpdBy=1000000000&pUseOldFormat=N&pReprint=1&pPreview=1&pWatermark=COPY&pLocationGrp=&pIsIncludeSummaryDownDtl=Y&pIsIncludeFoodDrinkBF=Y&pIsIncludeMarkerRpt=Y&pIsIncludeExpenseBF=Y&pIsIncludeMthEndExpense=Y&pLangCode=zh-TW&pLocationGrpDtl=&pTryRunMode=N";
                    //__valCollect = HttpUtility.ParseQueryString(_queryStr);
                    //_rpt = new AtRptSalaryStatement(__valCollect);
                    //file = _rpt.ExportPDFReport();

                    //_rpt.UploadToDocument(long.Parse(_agentCodeIn), pYearMth, file, FileType.SALARY_COPY.ToString(), ref __errorCode, ref __errMsg);

                    //// Original
                    //_queryStr = "pReport=rSalaryStatement&pAgentCodeIns=" + _agentCodeIn + "&pYearMth=" + pYearMth + "&pCompNo=10&pLineGrp=&pUpdBy=1000000000&pUseOldFormat=N&pReprint=0&pPreview=0&pWatermark=&pLocationGrp=&pIsIncludeSummaryDownDtl=Y&pIsIncludeFoodDrinkBF=Y&pIsIncludeMarkerRpt=Y&pIsIncludeExpenseBF=Y&pIsIncludeMthEndExpense=Y&pLangCode=zh-TW&pLocationGrpDtl=&pTryRunMode=N";
                    //__valCollect = HttpUtility.ParseQueryString(_queryStr);
                    //_rpt = new AtRptSalaryStatement(__valCollect);
                    //file = _rpt.ExportPDFReport();

                    //_rpt.UploadToDocument(long.Parse(_agentCodeIn), pYearMth, file, FileType.SALARY.ToString(), ref __errorCode, ref __errMsg);
                }
            } catch (Exception _ex) {
                __errorCode = 999;
                __errMsg = _ex.Message;
                WriteEventLog(_ex.Message + " | StackTrace = " + _ex.StackTrace);
            }

            return __errorCode == 0 ? true : false;

        }

        public void ProcessInactiveAgentMDFollowSMS(string pAgentCodeIn) {
            string _agentFollow = "";
            Dictionary<long, string> _ADAccounts = new Dictionary<long, string>();
            List<GetSMSAgentFollowResult> _lst = new List<GetSMSAgentFollowResult>();
            GetSMSAccountStructureResult _rtn = new GetSMSAccountStructureResult();
            SMSAgentFollowUpdModel _smsfollowUpd = new SMSAgentFollowUpdModel();

            try {
                _lst = __info.GetSMSAgentFollow("SMS_AGENT_FOLLOW_UPD", 0, pAgentCodeIn, "DEVELOP", "N");
                _rtn = __info.GetSMSAccountStructure(pAgentCodeIn);

                foreach (var s in _lst) {
                    _agentFollow += "<wtxtMDFollow>：" + s.wTeamName + "-" + s.wCName + Environment.NewLine;
                    _ADAccounts.Add(s.wUsrRid, s.wADAccount ?? "");
                }

                _smsfollowUpd = new SMSAgentFollowUpdModel() {
                    wAgentCodeIn = pAgentCodeIn,
                    wType = Lang.txtSMSAGENTFOLLOWUPD_DEL,
                    wContent = _rtn != null ? _rtn.wGroupName : "",
                    wAgentFollow = _agentFollow,
                    wADAccounts = _ADAccounts
                };

                SMSInfo _smsInfo = new SMSInfo();

                string pMsg = "";
                SetTransferSMSRt pRt = new SetTransferSMSRt();
                pRt.pAgentCodeIn = pAgentCodeIn;
                pRt.pSMSAgentFollowUpdModel = _smsfollowUpd;
                pRt.pSMSType = SMSTemplateType.SMS_AGENT_FOLLOW_UPD;
                pRt.bMainCompNo = 95;

                __info.SetTransferSMS(pRt, ref pMsg);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessIOUWarnOneDayToOverdueSMS(string pRefNo) {
            SMSInfo _smsInfo = new SMSInfo();

            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pExtNo = pRefNo;
            pRt.pSMSType = SMSTemplateType.SMS_IOUWARN_ONEDAYTOOVERDUE;
            pRt.bMainCompNo = 95;
            try {
                __info.SetTransferSMS(pRt, ref pMsg);

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessAccountTypeUpV2SMS(long pAgentAccountTypeTranV2Rid, string pAccountTypeSMS) {
            SMSInfo _smsInfo = new SMSInfo();

            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pSMSType = SMSTemplateType.SMS_ACCOUNTTYPE;
            pRt.pRowID = pAgentAccountTypeTranV2Rid;
            pRt.pResult = pAccountTypeSMS;
            pRt.bMainCompNo = 95;
            try {
                __info.SetTransferSMS(pRt, ref pMsg);

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessAccountTypeNearlyDownV2SMS(long pAgentAccountTypeTranV2Rid, string pAccountTypeSMS) {
            SMSInfo _smsInfo = new SMSInfo();

            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pSMSType = SMSTemplateType.SMS_ACCOUNTTYPE;
            pRt.pRowID = pAgentAccountTypeTranV2Rid;
            pRt.pResult = pAccountTypeSMS;
            pRt.bMainCompNo = 95;
            try {
                __info.SetTransferSMS(pRt, ref pMsg);

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessIntroduceFollowStaffSMS(string pAgentCodeIn, string pTemplateType) {
            SMSInfo _smsInfo = new SMSInfo();

            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pSMSType = SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF;
            pRt.pAgentCodeIn = pAgentCodeIn;
            pRt.pResult = pTemplateType;
            pRt.bMainCompNo = 95;
            try {
                __info.SetTransferSMS(pRt, ref pMsg);

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        //OP#16177 生日訊息
        public void ProcessBirthDayRemindSMS(string pAgentCodeIn, DateTime pSendDateTime, string pProcsType) {
            SMSInfo _smsInfo = new SMSInfo();

            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pAgentCodeIn = pAgentCodeIn;
            pRt.pActionDt = pSendDateTime;
            pRt.pTranType = pProcsType;
            pRt.pSMSType = SMSTemplateType.SMS_BIRTHDAY;
            try {
                __info.SetTransferSMS(pRt, ref pMsg);

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }



        }

        //OP#47843,Rollex Set到eQueProcs后要在RollsMary發開戶訊息，Logic用RollsMary的Logic
        public void ProcessRollexWelcomeSMS(string pAgentCodeIn) {
            SMSInfo _smsInfo = new SMSInfo();

            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pAgentCodeIn = pAgentCodeIn;
            pRt.bMainCompNo = 95;
            try {
                pRt.pSMSType = SMSTemplateType.SMS_WELCOME;
                __info.SetTransferSMS(pRt, ref pMsg);

                pRt.pSMSType = SMSTemplateType.SMS_WELCOME_UPAGENT_NOTICE;
                __info.SetTransferSMS(pRt, ref pMsg);

                if (__info.GetSysTableValue_ByItemCode("IS_ENABLE_SMS_WELCOME_LVL4TO9") == "Y") {
                    GetAgent_ByKeyResult _agentResult = __info.GetAgent_ByKey(pAgentCodeIn);
                    if (_agentResult != null && _agentResult.wAgentLevel >= 4 && _agentResult.wAgentLevel <= 9) {
                        pRt.pSMSType = SMSTemplateType.SMS_WELCOME_LVL4TO9;
                        __info.SetTransferSMS(pRt, ref pMsg);
                    }
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        //OP#19876,營運 (OP#19876, [OpsMAN] 營運管理層報數群訊息)
        public void ProcessOperateTableHisSMS(string pRefNo, string pIsShift) {
            try {
                __info.SetOperateTableHisSMS(pRefNo, pIsShift);

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }
        public void ProcessMDAgentFollowMovementSMS(long pRowID) {
            MDAgentFollowUpdModel model = new MDAgentFollowUpdModel();
            Dictionary<long, string> _ADAccounts = new Dictionary<long, string>();
            GetSMSMDAgentFollowMovementDtlResult _rtn = new GetSMSMDAgentFollowMovementDtlResult();
            SMSAgentFollowUpdModel _smsfollowUpd = new SMSAgentFollowUpdModel();
            bool isSetTransferSMS = true;


            try {
                _rtn = __info.GetSMSMDAgentFollowMovementDtl(pRowID);

                if (_rtn != null) {
                    model = _rtn.CastWithPropertyNames<MDAgentFollowUpdModel>();

                    if (model.wAction == 'I') {
                        if (!_ADAccounts.ContainsKey(model.wUsrRid ?? 0)) _ADAccounts.Add(model.wUsrRid ?? 0, model.wADAccount);

                        _smsfollowUpd = new SMSAgentFollowUpdModel() {
                            wAgentCodeIn = model.wAgentCodeIn,
                            wType = Lang.txtSMSAGENTFOLLOWUPD_NEW,
                            wDateTime = DateTime.UtcNow.AddHours(8),
                            wCompNo = 95,
                            wAgentFollow = string.Format("{0}", "<wtxtMDFollow>：" + model.wTeamName + "-" + model.wUsrName),
                            wADAccounts = _ADAccounts
                        };

                    } else if (model.wAction == 'D') {
                        if (!_ADAccounts.ContainsKey(model.wUsrRid_org ?? 0)) _ADAccounts.Add(model.wUsrRid_org ?? 0, model.wADAccount_org);

                        _smsfollowUpd = new SMSAgentFollowUpdModel() {
                            wAgentCodeIn = model.wAgentCodeIn,
                            wType = Lang.txtSMSAGENTFOLLOWUPD_DEL,
                            wContent = string.Empty,
                            wAgentFollow = string.Format("{0}", "<wtxtMDFollow>：" + model.wTeamName_org + "-" + model.wUsrName_org),
                            wADAccounts = _ADAccounts
                        };

                    } else if (model.wAction == 'U') {
                        string TeamUserName = model.wTeamName + "-" + model.wUsrName;
                        string TeamUserName_org = model.wTeamName_org + "-" + model.wUsrName_org;

                        if (!_ADAccounts.ContainsKey(model.wUsrRid ?? 0)) _ADAccounts.Add(model.wUsrRid ?? 0, model.wADAccount);
                        if (!_ADAccounts.ContainsKey(model.wUsrRid_org ?? 0)) _ADAccounts.Add(model.wUsrRid_org ?? 0, model.wADAccount_org);

                        if (TeamUserName.Equals(TeamUserName_org)) {
                            isSetTransferSMS = false;
                        }
                        _smsfollowUpd = new SMSAgentFollowUpdModel() {
                            wAgentCodeIn = model.wAgentCodeIn,
                            wType = Lang.txtSMSAGENTFOLLOWUPD_CHG,
                            wContent = string.Empty,
                            wAgentFollow = string.Format("{0}" + Environment.NewLine + "{1}",
                                "<wtxtNewMDFollow>:" + TeamUserName,
                                "<wtxtOrgMDFollow>:" + TeamUserName_org),
                            wADAccounts = _ADAccounts
                        };

                    }

                    SMSInfo _smsInfo = new SMSInfo();

                    string pMsg = "";
                    SetTransferSMSRt pRt = new SetTransferSMSRt();
                    pRt.pAgentCodeIn = model.wAgentCodeIn;
                    pRt.pSMSAgentFollowUpdModel = _smsfollowUpd;
                    pRt.pSMSType = SMSTemplateType.SMS_AGENT_FOLLOW_UPD;
                    pRt.bMainCompNo = 95;
                    if (isSetTransferSMS) {
                        __info.SetTransferSMS(pRt, ref pMsg);
                    }
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void MDAGENTIDENTITYBATCHUPDATESMS(long pRowID) {
            SMSAgentUpdateModel model = new SMSAgentUpdateModel();
            Dictionary<long, string> _ADAccounts = new Dictionary<long, string>();
            GetSMSAgentTypeImportResult _rtn = new GetSMSAgentTypeImportResult();
            SMSAgentUpdateModel _smsTmp = new SMSAgentUpdateModel();

            try {
                _rtn = __info.GetSMSAgentTypeImport(pRowID);

                if (_rtn != null) {
                    model = _rtn.CastWithPropertyNames<SMSAgentUpdateModel>();

                    string _contentChangeStr = "";
                    _contentChangeStr += Environment.NewLine + "<wtxtIdentity>： " + "<wtxtAgentType_" + _rtn.wAgentType_Org + ">" +
                   " -> " + "<wtxtAgentType_" + _rtn.wAgentType_New + ">" + Environment.NewLine;


                    _smsTmp.wAgentCode = _rtn.wAgentCode_Old;
                    _smsTmp.wAgentCName = _rtn.wCName;
                    // _smsTmp.wAgentEName = "test";
                    //_smsTmp.wType = "MANAGE";
                    _smsTmp.wChangedContent = _contentChangeStr;
                    //_smsTmp.wCageCName = "test";
                    //_smsTmp.wCageEName = "test";
                    _smsTmp.wCurDateTime = DateTime.UtcNow.AddHours(8);

                    string pMsg = "";
                    SetTransferSMSRt pRt = new SetTransferSMSRt();
                    pRt.pAgentCodeIn = _rtn.wAgentCodeIn;
                    pRt.pAgentUpdateModel = _smsTmp;
                    pRt.pSMSType = SMSTemplateType.SMS_AGENTTYPE;
                    pRt.pCompNo = 95;
                    pRt.pUpdBy = _rtn.wUpdBy;
                    pRt.pRowID = _rtn.RowID;
                    pRt.wActionType = 'I';
                    //pRt.pTelNo = "=bw53l";




                    __info.SetTransferSMS(pRt, ref pMsg);
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }


        //OP#20207   OPSMAN 營運總匯SMS 6/29
        public void ProcessOpsTotalWinLossRollingByDateSMS(OpsTotalWinLossRollingDateParamModel pDateParam) {
            try {
                __info.SetOpsTotalWinLossRollingByDateSMS(pDateParam);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }
        /// <summary>
        ///2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包  買點
        /// </summary>
        /// <param name="pRowID"></param>
        public void ProcessTelebetWalletAgentAssignPointSMS(long pRowID) {
            try {
                __info.SetTelebetWalletAgentAssignPointSMS(pRowID);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }
        /// <summary>
        ///   2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包  客人退點
        /// </summary>
        /// <param name="pRowID"></param>
        public void ProcessTelebetWalletCustFundOutSMS(long pRowID) {
            try {
                __info.SetTelebetWalletCustFundOutSMS(pRowID);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        //OP#20440,OPSMAN SMS 的發送次序調整
        public void ProcessReadyTo_OpsTotalWinLossRollingByDateSMS(long pRowID, ref string pIsBeginSMS) {
            try {
                __info.ReadyTo_OpsTotalWinLossRollingByDateSMS(pRowID, ref pIsBeginSMS);

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessAgentSpecialCreateSMS(string pAgentCodeIn) {
            SMSInfo _smsInfo = new SMSInfo();

            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pSMSType = SMSTemplateType.SMS_AGENT_SPECIALCREATE;
            pRt.pAgentCodeIn = pAgentCodeIn;
            pRt.bMainCompNo = 95;
            try {
                __info.SetTransferSMS(pRt, ref pMsg);

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessAgentSpecialCreateRemindSMS(string pAgentCodeIn, string pRemindAgentType, string pRemindType) {
            SMSInfo _smsInfo = new SMSInfo();

            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pSMSType = SMSTemplateType.SMS_AGENT_SPECIALCREATE_REMIND;
            pRt.pAgentCodeIn = pAgentCodeIn;
            pRt.pRemindAgentType = pRemindAgentType;
            pRt.pRemindType = pRemindType;
            pRt.bMainCompNo = 95;
            try {
                __info.SetTransferSMS(pRt, ref pMsg);

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessMDMonitorLstSMS(DateTime pDateTime) {
            try {
                List<GetSMSMDMonitorLstResult> _rtn = new List<GetSMSMDMonitorLstResult>();
                List<SMSMDMonitorLstModel> _smsLst = new List<SMSMDMonitorLstModel>();
                GetSMSMDMonitorLstResult _tmp = new GetSMSMDMonitorLstResult();

                SMSMDMonitorLstDinnerMeetingModel _AgentDinnerMeeting = new SMSMDMonitorLstDinnerMeetingModel();
                SMSMDMonitorLstDinnerMeetingModel _PlayerDinnerMeeting = new SMSMDMonitorLstDinnerMeetingModel();

                SMSMDMonitorLstNotStandardContactModel _AgentNotStandardContact = new SMSMDMonitorLstNotStandardContactModel();
                SMSMDMonitorLstNotStandardContactModel _PlayerNotStandardContact = new SMSMDMonitorLstNotStandardContactModel();

                _rtn = __info.GetSMSMDMonitorLst(pDateTime);

                if (_rtn != null && _rtn.Count > 0) {
                    // NOT STANDARD CONTACT - AGENT
                    _tmp = _rtn.Where(m => m.wGroupID == "AGENT" && m.wType == "NOTSTANDARDCONTACT").FirstOrDefault();
                    _AgentNotStandardContact = new SMSMDMonitorLstNotStandardContactModel() {
                        wSMSTemplateType = SMSTemplateType.SMS_MDMONITORLST_AGENT_NOTSTANDARDCONTACT,
                        wYearMthStr = _tmp.wYearMth.Substring(0, 4) + "-" + _tmp.wYearMth.Substring(4, 2),
                        wContactCnt = (int)_tmp.wContactCnt,
                        wTtlCnt = (int)_tmp.wTtlCnt,
                        wRatio = _tmp.wRatio
                    };
                    _smsLst.Add(_AgentNotStandardContact);

                    // // NOT STANDARD CONTACT - PLAYER
                    _tmp = _rtn.Where(m => m.wGroupID == "PLAYER" && m.wType == "NOTSTANDARDCONTACT").FirstOrDefault();
                    _PlayerNotStandardContact = new SMSMDMonitorLstNotStandardContactModel() {
                        wSMSTemplateType = SMSTemplateType.SMS_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT,
                        wYearMthStr = _tmp.wYearMth.Substring(0, 4) + "-" + _tmp.wYearMth.Substring(4, 2),
                        wContactCnt = (int)_tmp.wContactCnt,
                        wTtlCnt = (int)_tmp.wTtlCnt,
                        wRatio = _tmp.wRatio
                    };
                    _smsLst.Add(_PlayerNotStandardContact);

                    // DINNER MEETING - AGENT
                    _tmp = _rtn.Where(m => m.wGroupID == "AGENT" && m.wType == "DINNER").FirstOrDefault();
                    _AgentDinnerMeeting.wYearMthStr = _tmp.wYearMth.Substring(0, 4) + "-" + _tmp.wYearMth.Substring(4, 2);
                    _AgentDinnerMeeting.wContactCnt_Dinner = (int)_tmp.wContactCnt;
                    _AgentDinnerMeeting.wTtlCnt_Dinner = (int)_tmp.wTtlCnt;
                    _AgentDinnerMeeting.wRatio_Dinner = _tmp.wRatio;
                    _tmp = _rtn.Where(m => m.wGroupID == "AGENT" && m.wType == "MEETING").FirstOrDefault();
                    _AgentDinnerMeeting.wContactCnt_Meeting = (int)_tmp.wContactCnt;
                    _AgentDinnerMeeting.wTtlCnt_Meeting = (int)_tmp.wTtlCnt;
                    _AgentDinnerMeeting.wRatio_Meeting = _tmp.wRatio;
                    _AgentDinnerMeeting.wSMSTemplateType = SMSTemplateType.SMS_MDMONITORLST_AGENT_DINNERMEETING;
                    _smsLst.Add(_AgentDinnerMeeting);

                    // DINNER MEETING - PLAYER
                    _tmp = _rtn.Where(m => m.wGroupID == "PLAYER" && m.wType == "DINNER").FirstOrDefault();
                    _PlayerDinnerMeeting.wYearMthStr = _tmp.wYearMth.Substring(0, 4) + "-" + _tmp.wYearMth.Substring(4, 2);
                    _PlayerDinnerMeeting.wContactCnt_Dinner = (int)_tmp.wContactCnt;
                    _PlayerDinnerMeeting.wTtlCnt_Dinner = (int)_tmp.wTtlCnt;
                    _PlayerDinnerMeeting.wRatio_Dinner = _tmp.wRatio;
                    _tmp = _rtn.Where(m => m.wGroupID == "PLAYER" && m.wType == "MEETING").FirstOrDefault();
                    _PlayerDinnerMeeting.wContactCnt_Meeting = (int)_tmp.wContactCnt;
                    _PlayerDinnerMeeting.wTtlCnt_Meeting = (int)_tmp.wTtlCnt;
                    _PlayerDinnerMeeting.wRatio_Meeting = _tmp.wRatio;
                    _PlayerDinnerMeeting.wSMSTemplateType = SMSTemplateType.SMS_MDMONITORLST_PLAYER_DINNERMEETING;
                    _smsLst.Add(_PlayerDinnerMeeting);

                    SMSInfo _smsInfo = new SMSInfo();

                    string pMsg = "";

                    foreach (var _item in _smsLst) {
                        SetTransferSMSRt pRt = new SetTransferSMSRt();

                        pRt.pSMSType = _item.wSMSTemplateType;
                        pRt.pSMSMDMonitorLstModel = _item;
                        pRt.bMainCompNo = 95;

                        __info.SetTransferSMS(pRt, ref pMsg);
                    }
                }
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw;
            }
        }

        public void ProcessVIPBirthDayRemindSMS(DateTime pBirthday, DateTime pSendDateTime, string pProcsType) {

            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            //pRt.pActionDt = pSendDateTime;
            pRt.pTranType = pProcsType;
            pRt.pSMSType = SMSTemplateType.SMS_VIP_BIRTHDAY;

            var _filterLst = new Dictionary<string, string> {
                    { "pBirthday", pBirthday.ToString("yyyy-MM-dd") }};

            var _pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Select(x => $"{x.Key}=\"{x.Value}\""))}/>";

            var _xmlFilter = XElement.Parse(_pXMLFilter);
            try {
                var _birthday = DateTime.Parse(_xmlFilter.Attribute("pBirthday").Value).Date;

                int _solarYear = 0;
                int _solarMonth = 0;
                int _solarDay = 0;
                int _lunarYear = 0;
                int _lunarMonth = 0;
                int _lunarDay = 0;
                bool _isLeapMonth = false;

                _solarYear = _birthday.Year;
                _solarMonth = _birthday.Month;
                _solarDay = _birthday.Day;
                this.GetLunarDate(_birthday, out _lunarYear, out _lunarMonth, out _lunarDay, out _isLeapMonth);

                _xmlFilter.SetAttributeValue("pSolarYear", _solarYear);
                _xmlFilter.SetAttributeValue("pSolarMonth", _solarMonth);
                _xmlFilter.SetAttributeValue("pSolarDay", _solarDay);
                _xmlFilter.SetAttributeValue("pLunarYear", _lunarYear);
                _xmlFilter.SetAttributeValue("pLunarMonth", _lunarMonth);
                _xmlFilter.SetAttributeValue("pLunarDay", _lunarDay);
                _xmlFilter.SetAttributeValue("pIsLeapMonth", _isLeapMonth ? 'Y' : 'N');

                List<GetSMSVIPBirthDayRemindResult> _rtnList = __info.GetSMSVIPBirthDayRemind(_xmlFilter, "zh-TW");
                if (_rtnList != null && _rtnList.Count() > 0) {
                    foreach (var item in _rtnList) {
                        if (pProcsType == "VIP_BIRTHDAY_CLIENTSMS")
                            __info.SetBirthdaySMSStatus(item.RowID);

                        if (item.wCalendarType == "Lunar") {
                            var _solarDt = Share.CRM.Utils.ChineseCalendar.GetSolarDate(item.wYear, item.wMonth, item.wDay, item.wIsLeapMonth == 'Y');
                            if (_solarDt != null)
                                item.wBirthday = Share.CRM.Utils.ChineseCalendar.GetLunarYearMonthDay(_solarDt.Value);
                            item.wBirthday = item.wBirthday.Substring(item.wBirthday.IndexOf("年") + 1);
                        }
                        pRt.pData = item;
                        pRt.pAgentCodeIn = item.wAgentCodeIn;
                        var _telNumber = item.wTelNumber;
                        var _isTel = item.wTelNumber?.Replace("+", "").Replace("-", "").Replace(",", "");
                        if (!string.IsNullOrWhiteSpace(_isTel) && System.Text.RegularExpressions.Regex.IsMatch(_isTel, @"^[+-]?\d*[.]?\d*$")) {
                            pRt.pExtNo = _telNumber;
                        } else {
                            pRt.pExtNo = string.Empty;
                        }
                        __info.SetTransferSMS(pRt, ref pMsg);

                    }
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }
        private bool GetLunarDate(DateTime datetime, out int year, out int month, out int day, out bool isleap) {
            year = 0;
            month = 0;
            day = 0;
            isleap = false;
            var _chineseCalendar = new ChineseLunisolarCalendar();

            if (datetime >= _chineseCalendar.MinSupportedDateTime && datetime <= _chineseCalendar.MaxSupportedDateTime) {
                year = _chineseCalendar.GetYear(datetime);
                month = _chineseCalendar.GetMonth(datetime);
                day = _chineseCalendar.GetDayOfMonth(datetime);
                int _leapMonth = _chineseCalendar.GetLeapMonth(year);

                if (_leapMonth > 0) {
                    if (_leapMonth == month) {
                        isleap = true;
                        month--;
                    } else if (month > _leapMonth) {
                        month--;
                    }
                }

                return true;
            }

            return false;
        }

        //2018-09-07 OP#21797,營運電投轉枱追蹤訊息
        public void ProcessOpTeleBetMonitoringSMS(string pOpStatus, string pOpRefNo, string pTelbCustomerID, string pTableName, int pSeatID) {
            try {
                __info.SetProcessOpTeleBetMonitoringSMS(pOpStatus, pOpRefNo, pTelbCustomerID, pTableName, pSeatID);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessBirthdayReminderFollowSMS(DateTime pDateTime, int pDaysBeforeBD) {
            try {
                List<GetSMSBirthdayReminderResult> _rtn = new List<GetSMSBirthdayReminderResult>();
                List<SMSBirthdayReminderModel> _toSendLst = new List<SMSBirthdayReminderModel>();

                _rtn = __info.GetSMSBirthdayReminder(pDateTime, pDaysBeforeBD);

                _rtn.ForEach(e => _toSendLst.Add(e.CastWithPropertyNames<SMSBirthdayReminderModel>()));

                SMSInfo _smsInfo = new SMSInfo();

                string pMsg = "";

                foreach (var _item in _toSendLst) {
                    SetTransferSMSRt pRt = new SetTransferSMSRt();

                    pRt.pSMSType = SMSTemplateType.SMS_BIRTHDAY_REMINDER_FOLLOW;
                    pRt.pAgentCodeIn = _item.wAgentCodeIn;
                    pRt.pUpdBy = 1000000000;
                    pRt.pRowID = Convert.ToInt64(_item.wAgentCodeIn);
                    pRt.pSMSBirthdayReminderModel = _item;
                    pRt.bMainCompNo = 95;
                    pRt.pCompNo = 95;

                    __info.SetTransferSMS(pRt, ref pMsg);
                }
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw;
            }
        }
        public void ProcessPurchaseReminderSMSCRM(long pRowID, string pGuid, string pLangCd) {
            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = pRowID;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_PURCHASE_REMINDER;
            pRt.bMainCompNo = 10;
            pRt.pCompNo = 10;
            pRt.pCageCodeIn = "1000000001";
            pRt.pGuid = pGuid;
            string pExtNo = string.Empty;

            try {
                GetSMSPurchase_ReminderResult _smsDataSet = __info.GetSMSPurchase_Reminder(pRowID, pGuid, pLangCd);
                if (_smsDataSet != null) {
                    // Get Lookup
                    GetAgent_ByKeyResult _agent = __info.GetAgent_ByKey(_smsDataSet.wAgentCodeIn);

                    List<GetAgentAuthTelByCodeInResult> _agentTel = __info.GetAgentAuthTelByCodeIn(_smsDataSet.wAgentCodeIn);

                    if (!string.IsNullOrWhiteSpace(_smsDataSet.wTelephone))
                        pExtNo = _smsDataSet.wTelephone;
                    if (_agentTel?.Count > 0) {
                        if (!string.IsNullOrEmpty(pExtNo)) {
                            pExtNo += "," + string.Join(",", _agentTel.Select(s => s.wTel));
                        } else {
                            pExtNo = string.Join(",", _agentTel.Select(s => s.wTel));
                        }
                    }

                    if (!string.IsNullOrEmpty(pExtNo)) {
                        pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                        pRt.bLang = pLangCd;
                        pRt.pData = _smsDataSet;
                        pRt.pExtNo = pExtNo;

                        __info.SetTransferSMS(pRt, ref pMsg);
                    }
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        public void ProcessSCMv3StartTeleBettingSMS(long pCustomerRID, decimal pCapitalAmt, string pGunner) {
            try {
                __info.SetSCMv3StartTeleBettingSMS(pCustomerRID, pCapitalAmt, pGunner);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3TelbNewCustomerSMS(long pCustomerRID) {
            try {
                __info.SetSCMv3TelbNewCustomerSMS(pCustomerRID);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3TelbResendPasswordSMS(long pCustomerRID) {
            try {
                __info.SetSCMv3TelbResendPasswordSMS(pCustomerRID);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3TelbResetPasswordSMS(long pCustomerRID) {
            try {
                __info.SetSCMv3TelbResetPasswordSMS(pCustomerRID);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3TelbAgentWebPasswordSMS(string pAgentCodeIn) {
            try {
                __info.SetSCMv3TelbAgentWebPasswordSMS(pAgentCodeIn);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3TelbAgentResetWebPasswordSMS(string pAgentCodeIn) {
            try {
                __info.SetSCMv3TelbAgentResetWebPasswordSMS(pAgentCodeIn);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3TelbExitSMS(long pAdmissionID) {
            try {
                __info.SetSCMv3TelbExitSMS(pAdmissionID);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3TelebetWalletAgentAssignPointSMS(long pRowID) {
            try {
                __info.SetSCMv3TelebetWalletAgentAssignPointSMS(pRowID);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3TelebetWalletCustFundOutSMS(long pRowID) {
            try {
                __info.SetSCMv3TelebetWalletCustFundOutSMS(pRowID);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3TelebetFundInFromEasyBetSMS(long pRowID) {
            try {
                __info.SetSCMv3TelebetFundInFromEasyBetSMS(pRowID);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3TelbAgentDailySumSMS(string pAgentCodeIn, DateTime pDate) {
            try {
                __info.SetSCMv3TelbAgentDailySumSMS(pAgentCodeIn, pDate);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3EasyBetAgentDailySMS(string pAgentCodeIn, DateTime pDate) {
            try {
                __info.SetSCMv3EasyBetAgentDailySMS(pAgentCodeIn, pDate);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3EasyBetSunPeopleDailySMS(DateTime pDate) {
            try {
                __info.SetSCMv3EasyBetSunPeopleDailySMS(pDate);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3SunPeopleEasyBetAssignPointSMS(long pRowID) {
            try {
                __info.SetSCMv3SunPeopleEasyBetAssignPointSMS(pRowID);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3SunPeopleEasyBetFundOutSMS(long pRowID) {
            try {
                __info.SetSCMv3SunPeopleEasyBetFundOutSMS(pRowID);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3TelebetChangeZoneSMS(long pRowID, string pStatus, string pTableName) {
            try {
                __info.SetSCMv3TelebetChangeZoneSMS(pRowID, pStatus, pTableName);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessProcessPokerShiftCut(DateTime PokerShiftDate, int CompNo, string CageCodeIn, ref int? pErrCode, ref string pMsg) {
            pMsg = String.Empty;
            List<SetProcessPokerShiftResult> wLst = new List<SetProcessPokerShiftResult>();
            try {

                // string pMsg;
                wLst = __info.SetProcessPokerShiftInfo(PokerShiftDate, CompNo, CageCodeIn, ref pErrCode, ref pMsg);
                foreach (SetProcessPokerShiftResult item in wLst) {
                    if (!((item.RowID ?? 0) == 0)) {
                        GetPokerTran_ByRowIDResult result = __info.GetPokerTran_ByRowIDInfo(item.RowID ?? 0);

                    }
                }

                if (pMsg == "")
                    pMsg = "OK";
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                pMsg = (_ex.Message ?? "") + (pMsg ?? "");
                throw new Exception(_ex.Message);
            }
        }


        public void ProcessAgentPreferenceDtl(string AgentCodeIn, string ProcessCode, ref int? pErrCode, ref string pMsg) {
            pMsg = String.Empty;
            List<SetProcessAgentPreferenceDtlResult> wLst = new List<SetProcessAgentPreferenceDtlResult>();
            try {

                // string pMsg;
                wLst = __info.SetProcessAgentPreferenceDtl(AgentCodeIn, ProcessCode, ref pErrCode, ref pMsg);


                if (pMsg == "")
                    pMsg = "OK";
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                pMsg = (_ex.Message ?? "") + (pMsg ?? "");
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMv3MoreThanEightMillionDailySMS(DateTime pDate, string pTranType) {
            try {
                __info.SetSCMv3MoreThanEightMillionDailySMS(pDate, pTranType);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessAgentProfileCreditSetSMS(long pRowID, string pCreditStatus) {
            try {
                __info.SetAgentProfileCreditSetSMS(pRowID, pCreditStatus);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessAgentProfileConditionSetMarkerReturnDaySMS(long pRowID, int pFromMarkerReturnDay, int pToMarkerReturnDay, string pYearMth) {
            try {
                __info.SetAgentProfileConditionSetMarkerReturnDaySMS(pRowID, pFromMarkerReturnDay, pToMarkerReturnDay, pYearMth);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessAgentAccountType_GSMS(long pRowID, string pIsSendVIPFollow) {
            try {
                __info.SetAgentAccountType_GSMS(pRowID, pIsSendVIPFollow);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        public void ProcessSCMV3CustWinLossSMS(long pRowID, string pLocation, string pIsAddCapital, ref string pMsg) {
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pRowID = pRowID;
            pRt.pSMSType = SMSTemplateType.SMS_SCMV3_CUSTWINLOSS_OPEN;
            pRt.pLocation = pLocation;
            pRt.pIsAddCapital = pIsAddCapital == "Y" ? true : false;
            pMsg = String.Empty;

            try {
                SMSInfo _info = new SMSInfo();

                _info.SetTransferSMS(pRt, ref pMsg);
                if (pMsg == "")
                    pMsg = "OK";

            } catch (Exception _ex) {
                pMsg = (_ex.Message ?? "") + (pMsg ?? "");
            }
        }

        //新會籍一次性SMS
        public void ProcessAgentAccountUpdateSMS(string pAgentCodeIn, ref string pMsg) {
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pAgentCodeIn = pAgentCodeIn;
            pRt.pSMSType = SMSTemplateType.SMS_AGENT_TIERS;
            pMsg = String.Empty;

            try {
                SMSInfo _info = new SMSInfo();

                _info.SetTransferSMS(pRt, ref pMsg);
                if (pMsg == "")
                    pMsg = "OK";

            } catch (Exception _ex) {
                pMsg = (_ex.Message ?? "") + (pMsg ?? "");
            }
        }

        //部門酒店訂房 SMS 通知
        public void ProcessDeptrespRoomSMSCRM(long pRowID, DateTime pSendDateTime, string pProcsType) {

            string pMsg = "";
            SetTransferSMSRt pRt = new SetTransferSMSRt();
            pRt.pTranType = pProcsType;
            pRt.pSMSType = SMSTemplateType.SMS_CRM_DEPTRESPROOM;

            try {
                GetSMSDeptRespRoomRemindResult _smsDataSet = __info.GetSMSDeptRespRoomRemind(pRowID, "zh-TW");
                if (_smsDataSet != null) {
                    pRt.pAgentCodeIn = _smsDataSet.wAgentCodeIn;
                    pRt.pData = _smsDataSet;
                    pRt.pExtNo = _smsDataSet.wStaffADAccount;
                    //var _telNumber = _smsDataSet.wStaffTel;
                    //var _isTel = _smsDataSet.wStaffTel?.Replace("+", "").Replace("-", "").Replace(",", "");
                    //if (!string.IsNullOrWhiteSpace(_isTel) && System.Text.RegularExpressions.Regex.IsMatch(_isTel, @"^[+-]?\d*[.]?\d*$")) {
                    //    pRt.pExtNo = _telNumber;
                    //} else {
                    //    pRt.pExtNo = string.Empty;
                    //}
                    __info.SetTransferSMS(pRt, ref pMsg);
                }

            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
            }
        }

        //R#55392, OP#19874  ExchangeData加上Queue處理發SMS
        public void ProcessSendExchangeSMS(string pBatchNo) {
            /*用返回的Guid Call SMS
            實現\RollsMary.TeleBet\ViewModel\SCMv3TelbTranLstViewModel.cs
            Line 597 ---SendExchangeSMS的功能
            */
            string pViewModel = "";
            string _SMSType = "";
            List<long> _TranRowIDLst = new List<long>();
            List<long> _IOURowIDLst = new List<long>();
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
            Share.Models.SMS.SetSMSModel _tmpSMSModel = new Share.Models.SMS.SetSMSModel();
            List<GetTransferAllTranResult> transferAllTranLst = new List<GetTransferAllTranResult>();
            //2019-01-28 2019-01-28下一行未實現（要處理）， 要改爲從__info.GetTransferAllTra取
            // GetByGUIDRt pRt = new GetByGUIDRt() { pGuid = pBatchNo };
            //GetTransferAllTranRp _u = await _repository.GetTransferAllTranAsync(pRt);
            transferAllTranLst = __info.GetTransferAllTran(pBatchNo);
            decimal chipBAmt = decimal.Zero;
            if (transferAllTranLst != null && transferAllTranLst.Count() > 0) {
                // transferAllTranLst = _u.wLst.ToList();
                List<long> _excludeTranIDLst = new List<long>();
                foreach (GetTransferAllTranResult _result in transferAllTranLst) {
                    //var lineGrp = __info.GetLineGrpCompanyName(_result.wCompNo, "").FirstOrDefault();
                    chipBAmt = decimal.Zero;
                    long _RowIDForSetSMS = (long)_result.RowID;
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    if (!_excludeTranIDLst.Contains(_RowIDForSetSMS)) {
                        //IOU
                        if (_result.wTransferType == TransferType.IOU.ToString()) {
                            if (_result.wTranType.EndsWith("R")) {
                                _SMSType = SMSTemplateType.SMS_IOURTN;
                                _IOURowIDLst.Add(_RowIDForSetSMS);
                            } else {
                                _SMSType = SMSTemplateType.SMS_IOU;
                            }
                        }//存卡, 存單
                        else if (_result.wTransferType == TransferType.CHIP.ToString()) {
                            //只是測試一下SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER SettleInstant的情況
                            //pViewModel = "SettleInstant";
                            if (pViewModel == "CashTransferDtlViewModel")
                                _SMSType = SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER;
                            else if (pViewModel == "SettleInstant")
                                _SMSType = SMSTemplateType.SMS_STORE;
                            else
                                _SMSType = SMSTemplateType.SMS_BPLAY_SETTLEPROCESS;
                            if (_result.wIsInternal == "N") {
                                foreach (GetTransferAllTranResult _tmpResult in transferAllTranLst) {
                                    if (_result.wAgentCodeIn == _tmpResult.wAgentCodeIn
                                        //BPlay 結算同agent 存取會以一條訊息出 所以Type B不用同TranType
                                        && ((_result.wTranType == _tmpResult.wTranType && _tmpResult.wType == "I") || _tmpResult.wType == "B")
                                        && _result.wCurrCode == _tmpResult.wCurrCode
                                        && _result.wTransferType == _tmpResult.wTransferType) {
                                        //if (_tmpResult.wIsInternal == "N") {  //ref EXEC [spq].[GetTransferAllTran] '20171108185723780_3400_TBE' < 內部數唔平,引致SMS 出現問題
                                        _TranRowIDLst.Add((long)_tmpResult.RowID);
                                        _excludeTranIDLst.Add((long)_tmpResult.RowID);
                                        //}
                                        if (_tmpResult.wType == "B") {
                                            chipBAmt = chipBAmt + ((_tmpResult.wAmount ?? 0) * ((_tmpResult.wTranType == "CS") ? 1 : -1));
                                        }
                                    }
                                }
                                _smsModel.pRowIDList = _TranRowIDLst;
                                _TranRowIDLst = new List<long>();
                            }
                        } else if (_result.wTransferType == TransferType.CAPITAL.ToString() && _result.wType != "H")
                            _SMSType = SMSTemplateType.SMS_CAPITAL;
                        else if (_result.wTransferType == TransferType.SPIOU.ToString()) {
                            string _IS_ENABLE_SMS_SPECIALIOU = "";
                            // 2019-01-28下一行未實現（要處理）， 要改爲從GetSysTableValue_ByItemCode
                            // _IS_ENABLE_SMS_SPECIALIOU = SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_SMS_SPECIALIOU")
                            _IS_ENABLE_SMS_SPECIALIOU = __info.GetSysTableValue_ByItemCode("IS_ENABLE_SMS_SPECIALIOU");
                            if (_result.wTranType != "TSR" && _result.wTranType != "TSO" && _result.wTranType != "CWR" && _result.wTranType != "CWO" && !_result.wTranType.Contains("O") && _IS_ENABLE_SMS_SPECIALIOU == "Y") {
                                if (_result.wType == "F") {
                                    _SMSType = SMSTemplateType.SMS_IOURTN_FOREIGN;
                                } else {
                                    _SMSType = SMSTemplateType.SMS_IOURTN_OPERATE;
                                }
                                _IOURowIDLst.Add(_RowIDForSetSMS);
                            }
                        } else if (_result.wTransferType == TransferType.CUSTCHIP.ToString()) {
                            string _isEnable_SCMV3 = "";
                            // 2019-01-28下一行未實現（要處理）， 要改爲從GetSysTableValue_ByItemCode
                            // _isEnable_SCMV3 =  SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "")
                            _isEnable_SCMV3 = __info.GetSysTableValue_ByItemCode("IS_ENABLE_SCMV3");
                            if (_isEnable_SCMV3 == "Y") {
                                _SMSType = SMSTemplateType.SMS_SCMV3_CUSTSTORE;
                            } else {
                                _SMSType = SMSTemplateType.SMS_CUSTSTORE;
                            }

                        }

                        _smsModel.RowID = _RowIDForSetSMS;
                        _smsModel.pGuid = pBatchNo;
                        _smsModel.SMSType = _SMSType;
                        // 2019-01-28下一行未實現（要處理） 這行要確認一下
                        _smsModel.MainCompNo = _result.wCompNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.pDate = _result.wCurDateTime.Value;
                        _smsModel.wAgentCodeIn = _result.wAgentCodeIn;
                        _smsModel.wCurrCode = _result.wCurrCode;
                        _smsModel.pCageCodeIn = _result.wCageCodeIn;
                        //_smsModel.pCageCName = lineGrp?.wLineGrpCompCName;
                        //_smsModel.pCageEName = lineGrp?.wLineGrpCompEName;
                        // 2019-01-28下一行未實現（要處理） 
                        //_smsModel.pUpdBy = UpdateUserRid;

                        if (_result.wTransferType == TransferType.IOU.ToString() && _result.wTranType.EndsWith("R")) {
                            _tmpSMSModel = _smsModel;
                        }
                        //else if (_result.wTransferType == TransferType.CHIP.ToString() && _result.wType == "B" && _result.wTranType == "CS") {
                        //    _tmpSMSModel = _smsModel;
                        //} 
                        else {
                            if (_result.wTransferType == TransferType.CHIP.ToString()) {
                                if (_result.wIsInternal == "N" && (_result.wType != "B" || (_result.wType == "B" && chipBAmt != 0)))
                                    smsModelList.Add(_smsModel);
                            } else {
                                if (_result.wType != "H")
                                    smsModelList.Add(_smsModel);
                            }
                        }
                        //    _smsList.AddRange(_sms.wData);
                    }
                }
                if (_IOURowIDLst.Count > 0) {
                    _tmpSMSModel.pRowIDList = _IOURowIDLst;
                    smsModelList.Add(_tmpSMSModel);
                }

                if (!string.IsNullOrEmpty(_SMSType)) {  //2019-01-28 下一行未實現（要處理）
                                                        // BaseSetSMS(smsModelList);
                    foreach (SetSMSModel _smsModel in smsModelList) {
                        string pMsg = "";
                        //SetTransferSMSRt pRt = new SetTransferSMSRt {
                        //    pRowID = _smsModel.RowID,
                        //    pSMSType = _smsModel.SMSType,
                        //   pRowIDList = _smsModel.pRowIDList,
                        //    bMainCompNo = _smsModel.MainCompNo
                        //};
                        SetTransferSMSRt _smsRt = new SetTransferSMSRt();
                        _smsRt = GenSetTransferSMSRt(_smsModel);
                        __info.SetTransferSMS(_smsRt, ref pMsg);
                    }
                }
            }

        }

        private SetTransferSMSRt GenSetTransferSMSRt(Share.Models.SMS.SetSMSModel model) {
            string _SMSType = model.SMSType;
            long _RowIDForSetSMS = (long)model.RowID;
            SetTransferSMSRt _smsRt = new SetTransferSMSRt();
            var lineGrp = __info.GetLineGrpCompanyName(model.MainCompNo, "").FirstOrDefault();

            if (model.pSMSRecoveryModel != null && !string.IsNullOrEmpty(model.pSMSRecoveryModel?.wJsonRequest)) {
                _smsRt = JsonConvert.DeserializeObject<SetTransferSMSRt>(model.pSMSRecoveryModel.wJsonRequest);
                _smsRt.pSMSRecoveryModel = model.pSMSRecoveryModel;
            } else {
                _smsRt.pRowID = _RowIDForSetSMS;
                _smsRt.pSMSType = model.SMSType;
                _smsRt.pSMSDb = model.pSMSDb;
                _smsRt.bMainCompNo = model.MainCompNo;
                _smsRt.bActionType = 'I';
                _smsRt.pAgentCodeIn = model.wAgentCodeIn;
                _smsRt.pDate = model.pDate;
                _smsRt.pTelNo = model.pTelNo;
                _smsRt.pCurrCode = model.wCurrCode;
                _smsRt.pData = model.pData;
                _smsRt.pAgentUpdateModel = model.pAgnetUpdateModel;
                _smsRt.pOperateCustStatusModel = model.pOperateCustStatusModel;
                _smsRt.pCompNo = model.MainCompNo;
                _smsRt.pLocation = "";
                _smsRt.pCageCodeIn = model.pCageCodeIn;
                _smsRt.pCageCName = lineGrp?.wLineGrpCompCName;
                _smsRt.pCageEName = lineGrp?.wLineGrpCompEName;
                _smsRt.pLineGrp = "";
                _smsRt.pUpdBy = model.pUpdBy;
                _smsRt.pSettleTranNo = model.pSettleTranNo;
                _smsRt.pSendUpAgent = model.pSendUpAgent;
                _smsRt.pRollTranID = model.pRollTranID;
                _smsRt.pRefNoBPlay = model.pRefNoBPlay;
                _smsRt.pIOUCompNo = model.MainCompNo;
                _smsRt.pGuid = model.pGuid;
                _smsRt.pRolling = model.pRolling;
                _smsRt.pExtNo = model.pExtNo;
                _smsRt.pPreviewMode = model.pPreviewMode;
                _smsRt.pNotSendMode = model.pNotSendSMS;
                _smsRt.wShift = lineGrp?.wShift?.ToString();
                _smsRt.wIsVoid = model.pIsVoid ?? "N";
                _smsRt.wActionType = model.ActionType;
                //Out store limit
                _smsRt.pToAgentCodeIn = model.pToAgentCodeIn;
                _smsRt.pAuthBy = model.pAuthBy;
                _smsRt.pStoreAmt = model.pStoreAmt;
                _smsRt.pResult = model.pResult;
                _smsRt.pTranType = model.pTranType;
                _smsRt.pRemark = model.pRemark;
                _smsRt.pPrevStatus = model.pPrevStatus;
                _smsRt.pCustWinLossDiffStr = model.pCustWinLossDiffStr;
                _smsRt.pSMSFirstRollFollowModel = model.pSMSFirstRollFollowModel;
                _smsRt.pOrgSMSTel = model.pOrgSMSTel != null ? model.pOrgSMSTel : null;
                _smsRt.pSMSAgentFollowUpdModel = model.pSMSAgentFollowUpdModel;
                _smsRt.pSMSIOURejectModel = model.pSMSIOURejectModel;

                _smsRt.pIsAddCapital = model.pIsAddCapital;
                _smsRt.pIsPreStatusAddCap = model.pIsPreStatusAddCap;

                _smsRt.pSMSSpecialAgentCategoryModel = model.pSMSSpecialAgentCategoryModel;
                _smsRt.pTripTableName = model.pTripTableName;
                _smsRt.pResend = model.pResend;
                _smsRt.pFlowCd = model.pFlowCd;
                _smsRt.pRollingCentreCashAmt = model.pRollingCentreCashAmt;

                if (model.pRowIDList != null)
                    _smsRt.pRowIDList = model.pRowIDList;
            }

            return _smsRt;
        }

        //R#56862,OP#26103,PitShift場面截更要call api:api/v3/common/zoneDayCutOff,通知SCM
        public void ProcessZoneDayCutOff(string pZoneCd, string pSettleMonth, string pSettleDay, DateTime pCageStartTime) {
            try {
                __info.SetProcessZoneDayCutOff(pZoneCd, pSettleMonth, pSettleDay, pCageStartTime);
            } catch (Exception _ex) {
                WriteEventLog(_ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// OP#27076, 營運SMS
        /// </summary>
        private void ProcessOperateRmSMS(int pCompNo, long rowID, string pAgentCodeIn, int pSeqNo, string pIntroducer, int pLastSectionNo, string pStatusOperate, string pSetStatusPlace) {

            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            string _reqSendSMS = "Y";// RollsMary直接用"Y",不用看那一支FLAG 了...可能ROLLEX 還有用...改了有錯 // SysInfo.GetLoginInfoCtrlParam("IS_OPERATESMS_SEND_BY_PLACE", LoginInfo.wLineGrp);//
                                     // Utils.GetLoginInfoCtrlParam("IS_OPERATESMS_SEND_BY_PLACE", LoginInfo.wLineGrp);
                                     // Send SMS for 確認開場, 確認加彩, 確認離場
            string[] _statusOperateSendSMS = { "2", "5", "6", "7" };
            //string _setStatusPlace = pSetStatusPlace;
            if (_reqSendSMS == "Y" && pSetStatusPlace == "2" && _statusOperateSendSMS.Contains(pStatusOperate)) {
                //if (Utils.GetLoginInfoCtrlParam("IS_ENABLE_SMS_MULTLANG") == "Y") {
                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                if (pStatusOperate == "2") {
                    if (pSeqNo == 1) //第一場用SMS_OPERATE_RM_OPEN，因為場內開局是不會在這裡確認的
                        _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_RM_OPEN;
                    else if (pSeqNo > 1) //第二場開始的開場用SMS_OPERATE_RM_OPENCONT，因為場內開局是不會在這裡確認的
                        _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_RM_OPENCONT;
                } else if (pStatusOperate == "5") {
                    _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL;
                } else if (pStatusOperate == "6") {
                    if (pSeqNo == 1) //第一場用SMS_OPERATE_RM_CLOSE，因為場內離場是不會在這裡確認的
                        _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;
                    else if (pSeqNo > 1) //第二場開始的離場用SMS_OPERATE_RM_OPENCONT，因為場內離場是不會在這裡確認的
                        _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_RM_CLOSECONT;
                }
                if (pStatusOperate != "7") {
                    _smsModel.wAgentCodeIn = pAgentCodeIn;
                    _smsModel.RowID = rowID;
                    //wSeqNo還沒設置    pData.wSeqNo
                    _smsModel.MainCompNo = pCompNo;
                    _smsModel.pTelNo = pIntroducer;
                    //_smsModel.pData = pData;
                    _smsModel.ActionType = 'I';
                    _smsModel.pUpdBy = 0;
                    _smsModel.pSectionNo = pLastSectionNo;
                    smsModelList.Add(_smsModel);
                    // BaseSetSMS(smsModelList);
                    //SendSMSOperateDb(smsModelList, false, null, null);
                    SetTransferSMSOperate(smsModelList, null, null);
                } else {
                    ProcessUpdateRatioSMS(pCompNo, rowID, pAgentCodeIn, pLastSectionNo);

                }
            }

        }

        private void ProcessUpdateRatioSMS(int pCompNo, long rowID, string pAgentCodeIn, int pLastSectionNo) {
            GetOperateTranSectionTempResult _tempLst = new GetOperateTranSectionTempResult();
            _tempLst = __info.GetOperateTranSectionTemp(rowID).FirstOrDefault();
            if (_tempLst != null) {
                // 1 設定中, 2 要求開場, 
                // 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場
                // 9 已取消, 10 已離場, 11 己結算
                string _smsType = "";
                List<Share.Models.SMS.SetSMSModel> _smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                ////修改佔成局數會有變化, 所以需要發離場SMS.
                ////注意：從第一場的第二局開始離場SMS的template是SMS_OPERATE_CLOSECONT
                //if (wSeqNo > 1 || (wSeqNo == 1 && wLastSectionNo > 1)) {
                //    _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSECONT;
                //} else {
                //    _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;
                //}

                //如果是修改佔成的l離場，直接用開場的template
                _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;

                if (!string.IsNullOrEmpty(_smsType)) {
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    _smsModel.wAgentCodeIn = pAgentCodeIn;
                    _smsModel.SMSType = _smsType;
                    _smsModel.MainCompNo = pCompNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.RowID = rowID;
                    _smsModel.pUpdBy = 0;
                    _smsModel.pSectionNo = pLastSectionNo;
                    _smsModel.pIsUpdateRatio = true;
                    _smsModelList.Add(_smsModel);
                }

                //加彩SMS
                if (_tempLst.wNextCapitalTemp > 0) {
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL;
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    _smsModel.wAgentCodeIn = pAgentCodeIn;
                    _smsModel.SMSType = _smsType;
                    _smsModel.MainCompNo = pCompNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.RowID = rowID;
                    _smsModel.pUpdBy = 0;
                    _smsModel.pSectionNo = _tempLst.wLastSectionNo;
                    _smsModel.pIsUpdateRatio = true;
                    _smsModelList.Add(_smsModel);
                }

                //如果是修改佔成的開場，直接用開場的template
                _smsType = SMSTemplateType.SMS_OPERATE_RM_OPEN;

                if (!string.IsNullOrEmpty(_smsType)) {
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    _smsModel.wAgentCodeIn = pAgentCodeIn;
                    _smsModel.SMSType = _smsType;
                    _smsModel.MainCompNo = pCompNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.RowID = rowID;
                    _smsModel.pUpdBy = 0;
                    _smsModel.pSectionNo = _tempLst.wLastSectionNo;
                    _smsModel.pIsUpdateRatio = true;
                    _smsModelList.Add(_smsModel);
                }

                if (_smsModelList != null && _smsModelList.Count > 0) {
                    List<string> _compStrLst = System.Text.RegularExpressions.Regex.Split(_tempLst.wOperateTranCompChgLst, ",").ToList();
                    List<long> _compChgLst = _compStrLst.Select(long.Parse).ToList();
                    //SendSMSOperateDb(_smsModelList, false, _compChgLst, null);
                    SetTransferSMSOperate(_smsModelList, _compChgLst, null);
                }
            }
        }

        public List<object> SetTransferSMSOperate(List<Share.Models.SMS.SetSMSModel> setSMSList, List<long> ratioChgCompIDLst = null, List<long> delCompRIDLst = null, bool pIsResend = false, bool pIsSMSPreview = false) {
            List<object> _smsList = new List<object>();
            WS_OP.OP_GetLineGrpCompanyNameResult linegrp = null;
            foreach (Share.Models.SMS.SetSMSModel _result in setSMSList) {
                linegrp = __info.OP_GetLineGrpCompanyName(_result.MainCompNo, "").FirstOrDefault();
                string _SMSType = _result.SMSType;
                long _RowIDForSetSMS = (long)_result.RowID;
                RollsMary.Data.RequestModels.SMSOperateDb.SetTransferSMSRt _smsRt = new RollsMary.Data.RequestModels.SMSOperateDb.SetTransferSMSRt();
                _smsRt.pRowID = _RowIDForSetSMS;
                _smsRt.pSMSType = _result.SMSType;
                _smsRt.pSMSDb = _result.pSMSDb;
                _smsRt.bMainCompNo = _result.MainCompNo;
                _smsRt.bActionType = 'I';
                _smsRt.pAgentCodeIn = _result.wAgentCodeIn;
                _smsRt.pDate = _result.pDate;
                _smsRt.pTelNo = _result.pTelNo;
                _smsRt.pCurrCode = _result.wCurrCode;
                _smsRt.pData = _result.pData;
                _smsRt.pAgentUpdateModel = _result.pAgnetUpdateModel;
                _smsRt.pOperateCustStatusModel = _result.pOperateCustStatusModel;
                _smsRt.pCompNo = _result.MainCompNo;
                _smsRt.pCageCodeIn = linegrp?.wCageCodeIn;
                _smsRt.pCageCName = linegrp?.wLineGrpCompCName;
                _smsRt.pCageEName = linegrp?.wLineGrpCompEName;
                _smsRt.pLineGrp = "";
                _smsRt.pUpdBy = _result.pUpdBy;
                _smsRt.pSettleTranNo = _result.pSettleTranNo;
                _smsRt.pSendUpAgent = _result.pSendUpAgent;
                _smsRt.pRollTranID = _result.pRollTranID;
                _smsRt.pRefNoBPlay = _result.pRefNoBPlay;
                _smsRt.pIOUCompNo = _result.pIOUCompNo;
                _smsRt.pGuid = _result.pGuid;
                _smsRt.pRolling = _result.pRolling;
                _smsRt.pExtNo = _result.pExtNo;
                _smsRt.pPreviewMode = _result.pPreviewMode;
                _smsRt.pNotSendMode = _result.pNotSendSMS;
                _smsRt.wShift = linegrp?.wShift?.ToString();
                _smsRt.wIsVoid = _result.pIsVoid ?? "N";
                _smsRt.pRatioChgCompIDLst = ratioChgCompIDLst == null ? null : ratioChgCompIDLst;
                _smsRt.pDelCompRIDLst = delCompRIDLst == null ? null : delCompRIDLst;
                _smsRt.pSectionNo = _result.pSectionNo;
                _smsRt.pIsUpdateRatio = _result.pIsUpdateRatio;
                if (_result.pRowIDList != null)
                    _smsRt.pRowIDList = _result.pRowIDList;

                string retMsg = "";
                var _sms = __info.SetTransferSMS_Operate(_smsRt, ref retMsg, pIsResend, pIsSMSPreview);
                if (string.IsNullOrEmpty(retMsg) || retMsg == "OK") {
                    _smsList.AddRange(_sms);
                } else {
                    throw new Exception(retMsg);
                }
            }

            return _smsList;
        }
    }
}
