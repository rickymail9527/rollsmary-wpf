using System;
using System.Collections.Generic;
using System.Linq;
using RollsMary.Data.DataContext.EnquiryContext;
using RollsMary.Data.RequestModels.Enquiry;

namespace RollsMary.Data.Infos.Enquiry {
    public class EnquiryInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string SUNERPConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;


        public List<GetEnquiryTranLogResult> GetEnquiryTranLog(GetEnquiryTranLogRt pRt, ref string pMsg) {
            List<GetEnquiryTranLogResult> _rtnList = new List<GetEnquiryTranLogResult>();

            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _rtnList = _dc.GetEnquiryTranLog(pRt.pCompNo, pRt.pCageCodeIn, pRt.pLineGrp, pRt.pDataCode, pRt.pOperation,
                            pRt.pLogDesc, pRt.pAgentCodeIn, pRt.pUpdBy, pRt.pFromDate, pRt.pToDate, pRt.pIsForeignGrp, pRt.bSort,
                            pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEnquiryTranLog", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSResult> GetSMS(GetSMSRt pRt, ref string pMsg) {
            List<GetSMSResult> _rtnList = new List<GetSMSResult>();

            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    long? _sRowID = -1; ;
                    string _seqNo = "";
                    string _isSpecial = "";
                    if (!string.IsNullOrEmpty(pRt.pTel) || pRt.pSeqNo != 0) {
                        _seqNo = (string.IsNullOrEmpty(pRt.pRoomId) ? "" : pRt.pRoomId + "-") + pRt.pYear.ToString() + "-" + pRt.pMonth.ToString("00") + "-" + pRt.pSeqNo.ToString();
                    }
                    if (pRt.pSMSType == "operate") {
                        pRt.pSMSType = "SMS_OPERATE_%";
                        _isSpecial = "Y";
                    } else if (pRt.pSMSType == "foreign") {
                        pRt.pSMSType = "SMS_FOREIGN_%";
                        _isSpecial = "Y";
                    } else if (pRt.pSMSType == "bplay") {
                        pRt.pSMSType = "SMS_BPLAY_%";
                        _isSpecial = "Y";
                    } else if (pRt.pSMSType == "telb") {
                        pRt.pSMSType = "%SMS_TELB_%";
                        _isSpecial = "Y";
                    } else if (pRt.pSMSType == "crm") {
                        pRt.pSMSType = "%CRM%";
                        _isSpecial = "Y";
                    } else if (pRt.pSMSType == "scmv3") {
                        pRt.pSMSType = "%SMS_SCMV3_%";
                        _isSpecial = "Y";
                    } else if (pRt.pSMSType == "mtb") {
                        pRt.pSMSType = "%MTB_%";
                        _isSpecial = "Y";
                    } else {
                        pRt.pSMSType = "";
                        _isSpecial = "N";
                    }
                    _rtnList = _dc.GetSMS(_sRowID, _seqNo, pRt.pCompNo, pRt.bCageCodeIn, pRt.pAgentCodeIn, pRt.pType, pRt.pTel,
                                        pRt.pLineGrp, "", "", pRt.pFromDate, pRt.pToDate, _isSpecial, pRt.pSMSType, pRt.pMessage, pRt.pStatus, pRt.bPageNum, pRt.bPageSize, pRt.pSource).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMS", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSDtlResult> GetSMSDtl(GetSMSDtlRt pRt, ref string pMsg) {
            List<GetSMSDtlResult> _rtnList = new List<GetSMSDtlResult>();

            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSDtl(pRt.pRefRowID, pRt.pSource).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSMessageLangResult> GetSMSMessageLang(GetSMSMessageLangRt pRt, ref string pMsg) {
            List<GetSMSMessageLangResult> _rtnList = new List<GetSMSMessageLangResult>();

            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSMessageLang(pRt.pRefRowID, pRt.pSource).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSMessageLang", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRollEnqResult> GetRollEnq(GetRollEnqRt pRt, ref string pMsg) {
            List<GetRollEnqResult> _rtnList = new List<GetRollEnqResult>();

            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    if (pRt.pFromDate != null || pRt.pToDate != null) {
                        pRt.pYearMth = String.Empty;
                    }
                    _dc.CommandTimeout = 180;
                    _rtnList = _dc.GetRollEnq(pRt.pAgentCodeIn, pRt.pCompNoLst, pRt.pCageLst, pRt.pFromDate, pRt.pToDate, pRt.pYearMth,
                        pRt.pRollingAmt, pRt.pLineGrp, pRt.pRtnCur, pRt.pLocationGrp, pRt.pChipCode, pRt.pCurrCode,
                        pRt.pPlayType, pRt.pCustType, pRt.pChipType, pRt.pIncludeRollingInstant, pRt.pIncludeLineGrpType, pRt.pSettleCurrCode,
                        pRt.pExcludePropsChipAcct, pRt.pIncludeDownAgent, pRt.pIncludeProgramRolling, pRt.pIncludeIsCheckOutSettle,
                        pRt.pWithHiddenPlay, pRt.pIsNormalEnq).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollEnq", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollEnq_GrpResult> GetRollEnq_Grp(GetRollEnqRt pRt, ref string pMsg) {
            List<GetRollEnq_GrpResult> _rtnList = new List<GetRollEnq_GrpResult>();
            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {

                    _dc.CommandTimeout = 180;
                    _rtnList = _dc.GetRollEnq_Grp(pRt.pAgentCodeIn, pRt.pCompNoLst, pRt.pCageLst, pRt.pFromDate, pRt.pToDate, pRt.pYearMth,
                        pRt.pRollingAmt, pRt.pShowLevel, pRt.pLineGrp, pRt.pRtnCur, pRt.pLocationGrp, pRt.pChipCode, pRt.pCurrCode,
                        pRt.pPlayType, pRt.pCustType, pRt.pChipType, pRt.pAgentCodeIn_CompRelate, pRt.pIncludeRollingInstant, pRt.pIncludeLineGrpType, pRt.pSettleCurrCode,
                        pRt.pExcludePropsChipAcct, pRt.pIncludeDownAgent, pRt.pIncludeProgramRolling, pRt.pIncludeIsCheckOutSettle, pRt.pIsNormalEnq, pRt.pWithHiddenPlay).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollEnq_Grp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPotentialAgentResult> GetPotentialAgent(GetPotentialAgentRt pRt, ref string pMsg) {
            List<GetPotentialAgentResult> _rtnList = new List<GetPotentialAgentResult>();
            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPotentialAgent(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.pFmDate, pRt.pToDate,
                                pRt.pLineGrp, pRt.pAccountType, pRt.pType, pRt.pShowwDrink).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollEnq_Grp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<RollsMary.Data.DataContext.EnquiryContext.GetSMSDtlByIdResult> SetSMSDtl(SetSMSDtlRt pRt, ref string pMsg, ref int? pErrCode) {
            long? _pRowId = 0;
            List<RollsMary.Data.DataContext.EnquiryContext.GetSMSDtlByIdResult> _rtnList = new List<RollsMary.Data.DataContext.EnquiryContext.GetSMSDtlByIdResult>();
            GetSMSDtlResult _rt = pRt.pData;
            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _pRowId = _dc.SetSMSDtl(_rt.wRefRowID, _rt.wAgentCodeIn, _rt.wTel, _rt.wSendDateTime, _rt.wStatus.ToString(), _rt.wTranID, _rt.wReportDateTime,
                             _rt.wDoneDateTime, _rt.wLang, _rt.wSeqNo, _rt.wAppsID, _rt.wAppsStatus, _rt.wAppReadStatus, _rt.wSendSMS, "",
                             _rt.wSMSProvider, pRt.bMainCompNo, pRt.pResend, ref pErrCode, ref pMsg).ToList().FirstOrDefault().RowId;
                    _rtnList = _dc.GetSMSDtlById(_pRowId).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSMSDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.EnquiryContext.GetSMSDtlByIdResult> SUNERP_SetSMSDtl(SetSMSDtlRt pRt, ref string pMsg, ref int? pErrCode) {
            long? _pRowId = 0;
            List<DataContext.SUNERP.EnquiryContext.GetSMSDtlByIdResult> _rtnList = new List<DataContext.SUNERP.EnquiryContext.GetSMSDtlByIdResult>();
            GetSMSDtlResult _rt = pRt.pData;
            try {
                using (DataContext.SUNERP.EnquiryContext.EnquiryDataContext _dc = new DataContext.SUNERP.EnquiryContext.EnquiryDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _pRowId = _dc.SetSMSDtl(_rt.wRefRowID, _rt.wAgentCodeIn, _rt.wTel, _rt.wSendDateTime, _rt.wStatus.ToString(), _rt.wTranID, _rt.wReportDateTime,
                             _rt.wDoneDateTime, _rt.wLang, _rt.wSeqNo, _rt.wAppsID, _rt.wAppsStatus, _rt.wAppReadStatus, _rt.wSendSMS, "",
                             _rt.wSMSProvider, _rt.wSender, 'N', "", pRt.bMainCompNo, pRt.pResend, ref pErrCode, ref pMsg).ToList().FirstOrDefault().RowId;
                    _rtnList = _dc.GetSMSDtlById(_pRowId).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSMSDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOEnquiryResult> GetIOEnquiry(GetIOEnquiryRt pRt, ref string pMsg) {
            List<GetIOEnquiryResult> _rtnList = new List<GetIOEnquiryResult>();
            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOEnquiry(pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn, pRt.pTranType, pRt.pAgentCodeIn,
                                pRt.pFDate, pRt.pTDate, pRt.pLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOEnquiry", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOEnquiryDtlResult> GetIOEnquiryDtl(GetIOEnquiryDtlRt pRt, ref string pMsg) {
            List<GetIOEnquiryDtlResult> _rtnList = new List<GetIOEnquiryDtlResult>();
            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOEnquiryDtl(pRt.pCompNo, pRt.pCageCodeIn, pRt.pTranType, pRt.pAgentCodeIn, pRt.pFDate,
                                pRt.pTDate, pRt.pType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOEnquiryDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetSettleItemSetSummary_ByAgentCodeInResult> GetSettleItemSetSummary_ByAgentCodeIn(GetSettleItemSetSummary_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetSettleItemSetSummary_ByAgentCodeInResult> _rtnList = new List<GetSettleItemSetSummary_ByAgentCodeInResult>();
            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSettleItemSetSummary_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pCompNo, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleItemSetSummary_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCiscoActionHistory_EnquiryResult> GetCiscoActionHistory_Enquiry(GetCiscoActionHistory_EnquiryRt pRt, ref string pMsg) {
            List<GetCiscoActionHistory_EnquiryResult> _rtnList = new List<GetCiscoActionHistory_EnquiryResult>();
            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCiscoActionHistory_Enquiry(pRt.pAgentCodeIn, pRt.pTelExt_In, pRt.pIsSuccess, pRt.pDateFrom, pRt.pDateTo, pRt.pTelNo, pRt.pType, pRt.pGuid, pRt.pLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCiscoActionHistory_Enquiry", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCiscoActionHistoryDtl_EnquiryResult> GetCiscoActionHistoryDtl_Enquiry(GetCiscoActionHistoryDtl_EnquiryRt pRt, ref string pMsg) {
            List<GetCiscoActionHistoryDtl_EnquiryResult> _rtnList = new List<GetCiscoActionHistoryDtl_EnquiryResult>();
            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCiscoActionHistoryDtl_Enquiry(pRt.pGuid, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCiscoActionHistory_Enquiry", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetApiAuthTranResult> GetApiAuthTran(GetApiAuthTranRt pRt, ref string pMsg) {
            List<GetApiAuthTranResult> _rtnList = new List<GetApiAuthTranResult>();
            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetApiAuthTran(pRt.pAgentCodeIn, pRt.pFromDate, pRt.pToDate).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetApiAuthTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetApiAuthTranDtlResult> GetApiAuthTranDtl(GetApiAuthTranRt pRt, ref string pMsg) {
            List<GetApiAuthTranDtlResult> _rtnList = new List<GetApiAuthTranDtlResult>();
            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetApiAuthTranDtl(pRt.pAgentCodeIn, pRt.pFromDate, pRt.pToDate).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetApiAuthTranDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIVRActionVerifyRequestDtl_EnquiryResult> GetIVRActionVerifyRequestDtl_Enquiry(GetIVRActionVerifyRequestDtl_EnquiryRt pRt, ref string pMsg) {
            List<GetIVRActionVerifyRequestDtl_EnquiryResult> _rtnList = new List<GetIVRActionVerifyRequestDtl_EnquiryResult>();
            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIVRActionVerifyRequestDtl_Enquiry(pRt.pGuid, pRt.pRowID).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIVRActionVerifyRequestDtl_Enquiry", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTranLogDetailResult> GetTranLogDetail(GetTranLogDetailRt pRt, ref string pMsg) {
            List<GetTranLogDetailResult> _rtnList = new List<GetTranLogDetailResult>();
            try {
                using (EnquiryDataContext _dc = new EnquiryDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTranLogDetail(pRt.pTranLogRowID).ToList();

                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTranLogDetail", _ex);
                throw new Exception(_ex.Message);
            }
        }

    }
}
