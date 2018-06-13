using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.OthersContext;
using RollsMary.Data.RequestModels.Others;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Others {

    public class OthersInfo {
        //private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString = Utils.GetConnectionString(CONNECTION_STRING_TYPE.ROLLSMARYCONNECTIONSTRING);
        //private string __localWritableConnectionString = Properties.Settings.Default.RollsMaryLocalWritableConnectionString;
        private string __localWritableConnectionString = Utils.GetConnectionString(CONNECTION_STRING_TYPE.ROLLSMARYLOCALWRITABLECONNECTIONSTRING);

        public List<GetIOUWarnSMSResult> GetIOUWarnSMS(GetIOUWarnSMSRt pRt, ref string pMsg) {
            List<GetIOUWarnSMSResult> _rtnList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIOUWarnSMS(pRt.pAgentCodeIn, pRt.pShowSubLevel, pRt.pShowOverDue, pRt.pDate, pRt.pShowLineGrp,
                        pRt.pShowShareGrp, pRt.pOverDueDays, pRt.pLineGrp, pRt.pMType, pRt.bPageNum, pRt.bPageSize, ref pMsg).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUWarnSMS", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUWarnListResult> GetIOUWarnList(GetIOUWarnListRt pRt, ref string pMsg) {
            List<GetIOUWarnListResult> _rtnList = null;
            List<GetSpecialIOUWarnListResult> _sList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    if (pRt.pMType == "Y" || pRt.pMType == "F") { //營運, 海外
                        if (pRt.pGenSMS == "Y") {
                            _dc.CommandTimeout = 1200;
                            _sList = _dc.GetSpecialIOUWarnList(pRt.pAgentCodeIn, pRt.pTranType, pRt.pShowSubLevel, pRt.pShowOverDue, pRt.pDate, pRt.pShowLevel, pRt.pShowLineGrp, pRt.pOverDueDays,
                                                                                                  pRt.pLineGrp, pRt.pGenSMS, pRt.pUpdBy, pRt.pMType).ToList();
                        } else {
                            _sList = _dc.GetSpecialIOUWarnList(pRt.pAgentCodeIn, pRt.pTranType, pRt.pShowSubLevel, pRt.pShowOverDue, pRt.pDate, pRt.pShowLevel, pRt.pShowLineGrp, pRt.pOverDueDays,
                                                                                                  pRt.pLineGrp, pRt.pGenSMS, pRt.pUpdBy, pRt.pMType).ToList();
                        }

                        _rtnList = new List<GetIOUWarnListResult>();
                        foreach (var item in _sList) {
                            _rtnList.Add(item.CastWithPropertyNames<GetIOUWarnListResult>());
                        }
                    } else { // 普通IOU
                        if (pRt.pGenSMS == "Y") {
                            _rtnList = _dc.GetIOUWarnList(pRt.pAgentCodeIn, pRt.pTranType, pRt.pShowSubLevel, pRt.pShowOverDue, pRt.pDate, pRt.pShowLevel, pRt.pShowLineGrp, pRt.pOverDueDays,
                                                                                                  pRt.pLineGrp, pRt.pGenSMS, pRt.pUpdBy).ToList();
                        } else {
                            _rtnList = _dc.GetIOUWarnList(pRt.pAgentCodeIn, pRt.pTranType, pRt.pShowSubLevel, pRt.pShowOverDue, pRt.pDate, pRt.pShowLevel, pRt.pShowLineGrp, pRt.pOverDueDays,
                                                                                                  pRt.pLineGrp, pRt.pGenSMS, pRt.pUpdBy).ToList();
                        }
                    }
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUWarnList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUWarnListRollexResult> GetIOUWarnListRollex(GetIOUWarnListRollexRt pRt, ref string pMsg) {
            List<GetIOUWarnListRollexResult> _rtnList = null;
            List<GetSpecialIOUWarnListResult> _sList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    if (pRt.pMType == "Y" || pRt.pMType == "F") { //營運, 海外
                        if (pRt.pGenSMS == "Y") {
                            _dc.CommandTimeout = 1200;
                        }
                        _sList = _dc.GetSpecialIOUWarnList(pRt.pAgentCodeIn, pRt.pTranType, pRt.pShowSubLevel, pRt.pShowOverDue, pRt.pDate, pRt.pShowLevel, pRt.pShowLineGrp, pRt.pOverDueDays,
                                                                                              pRt.pLineGrp, pRt.pGenSMS, pRt.pUpdBy, pRt.pMType).ToList();

                        _rtnList = new List<GetIOUWarnListRollexResult>();
                        foreach (var item in _sList) {
                            _rtnList.Add(item.CastWithPropertyNames<GetIOUWarnListRollexResult>());
                        }
                    } else { // 普通IOU
                             //if (pRt.pGenSMS == "Y") {
                             //    _rtnList = _dc.GetIOUWarnList(pRt.pAgentCodeIn, pRt.pTranType, pRt.pShowSubLevel, pRt.pShowOverDue, pRt.pDate, pRt.pShowLevel, pRt.pShowLineGrp, pRt.pOverDueDays,
                             //                                                                          pRt.pLineGrp, pRt.pGenSMS, pRt.pUpdBy).ToList();
                             //} else {
                        _rtnList = _dc.GetIOUWarnListRollex(pRt.pAgentCodeIn, pRt.pTranType, pRt.pShowSubLevel, pRt.pShowOverDue, pRt.pDate, pRt.pShowLevel, pRt.pShowLineGrp, pRt.pOverDueDays,
                                                                                              pRt.pLineGrp, pRt.pGenSMS, pRt.pUpdBy).ToList();
                        //}
                    }
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUWarnList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetIOUWarn(SetIOUWarnRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetIOUWarnSMSResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetProcessIOUWarn(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetIOUWarn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetSMS(SetSMSRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetSMSResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetSMS(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (pErrCode == 0) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetIOUWarn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrSMSTelResult> GetUsrSMSTel(GetUsrSMSTelRt pRt, ref string pMsg) {
            var _rtn = new List<GetUsrSMSTelResult>();
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtn = _dc.GetUsrSMSTel(pRt.pAgentCodeIn, pRt.pCustomerRid, pRt.pType, "", pRt.pSMSType).ToList();
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetRemittanceTranListResult> GetRemittanceTranList(GetRemittanceTranListRt pRt, ref string pMsg) {
            List<GetRemittanceTranListResult> _rtnList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRemittanceTranList(pRt.pCompNo, pRt.bCageCodeIn, pRt.pAgentCodeIn, pRt.pFromDate, pRt.pToDate, pRt.pTranType, pRt.pRefNo, pRt.pExchangeStatus,
                        pRt.pLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRemittanceTranList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<long> SetRemittanceTran(SetRemittanceTranRt pRt, ref int? pErrCode, ref string pMsg) {
            List<long> _rtnList = new List<long>();
            List<SetRemittanceTranResult> _resultList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetRemittanceTran_ByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _resultList = _dc.SetRemittanceTran(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.pCompNo, pRt.bCageCodeIn, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    if (_resultList != null) {
                        _resultList.ForEach(e => _rtnList.Add(e.RowID ?? 0));
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRemittanceTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetRemittanceExchangeResult> SetRemittanceExchange(SetRemittanceExchangeRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetRemittanceExchangeResult> _resultList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _resultList = _dc.SetRemittanceExchange(pRt.bMainCompNo, pRt.pCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRt.bCageCodeIn, pRt.pRowID, pRt.pUpdBy, pRt.pAuthBy, pRt.pTryRun, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _resultList;

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRemittanceExchange", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetRemittanceTran_ByRowIDResult GetRemittanceTran_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetRemittanceTran_ByRowIDResult _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetRemittanceTran_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRemittanceTran_ByRowId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentLevelByUpLvsResult> GetAgentLevelByUpLvs(GetAgentLevelByUpLvsRt pRt, ref string pMsg) {
            List<GetAgentLevelByUpLvsResult> _rtn = new List<GetAgentLevelByUpLvsResult>();
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _rtn = _dc.GetAgentLevelByUpLvs(pRt.pAgentCodeIns).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentLevelByUpLvs", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetRollingDailyDynamicResult> GetRollingDailyDynamic(GetRollingDailyDynamicRt pRt, ref string pMsg) {
            List<GetRollingDailyDynamicResult> _rtn = new List<GetRollingDailyDynamicResult>();
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _rtn = _dc.GetRollingDailyDynamic(pRt.pDate, pRt.pExcludeAgentUpLv, pRt.pLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetRollingDailyShareResult> GetRollingDailyShare(GetRollingDailyShareRt pRt, ref string pMsg) {
            List<GetRollingDailyShareResult> _rtn = new List<GetRollingDailyShareResult>();
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _rtn = _dc.GetRollingDailyShare(pRt.pDate, pRt.pLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetCurrencyRateResult> GetCurrencyRate(GetCurrencyRateRt pRt, ref string pMsg) {
            List<GetCurrencyRateResult> _rtnList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCurrencyRate(pRt.pCurrCode, pRt.pToCurrCode, pRt.pDate, pRt.pYearMth, pRt.pType, pRt.pIsDefault, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //public List<GetCustomerTelebetLogCheckExitResult> GetCustomerTelebetLogCheckExit(GetCustomerTelebetLogCheckExitRt pRt, ref string pMsg) {
        //    List<GetCustomerTelebetLogCheckExitResult> _rtnList = null;
        //    try {
        //        using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            _rtnList = _dc.GetCustomerTelebetLogCheckExit(pRt.pCompNo, pRt.pCustId).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    }
        //    catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<GetAgentBPlayRollInfoResult> GetAgentBPlayRollInfo(GetAgentBPlayRollInfoRt pRt, ref string pMsg) {
        //    List<GetAgentBPlayRollInfoResult> _rtnList = null;
        //    try {
        //        using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            _rtnList = _dc.GetAgentBPlayRollInfo(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pRollTranNo).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    }
        //    catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<GetTelbCapitalTranResult> GetTelbCapitalTran(GetTelbCapitalTranRt pRt, ref string pMsg) {
        //    List<GetTelbCapitalTranResult> _rtnList = null;
        //    try {
        //        using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            _rtnList = _dc.GetTelbCapitalTran(pRt.pTelbSessionID).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    }
        //    catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<GetTelbIOUTranResult> GetTelbIOUTran(GetTelbIOUTranRt pRt, ref string pMsg) {
        //    List<GetTelbIOUTranResult> _rtnList = null;
        //    try {
        //        using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            _rtnList = _dc.GetTelbIOUTran(pRt.pTelbSessionID).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    }
        //    catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        public List<GetRollingDaily_FilterListResult> GetRollingDaily_FilterList(GetRollingDaily_FilterListRt pRt, ref string pMsg) {
            List<GetRollingDaily_FilterListResult> _rtnList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollingDaily_FilterList(pRt.pLineGrp, pRt.pLocation).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetJunketLstResult> GetJunketLst(GetJunketLstRt pRt, ref string pMsg) {
            List<GetJunketLstResult> _rtnList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetJunketLst(pRt.pJunketCode, pRt.pCName, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetJunket_ByRowIDResult GetJunket_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetJunket_ByRowIDResult _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetJunket_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetJunket(SetJunketRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetJunket_ByRowIDResult>(pRt.pJunketData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetJunket(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return pMsg;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetProcessSMSToQueProcs(SetProcessSMSToQueProcsRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    XElement _XMLSMS = null;
                    XElement _XMLSMSMSg = null;
                    XElement _XMLSMSExtandDtl = null;
                    XElement _XMLIOUWarn = null;
                    GetSMSAgentAssistanceRt _bdRt = new GetSMSAgentAssistanceRt();
                    string[] _smsTypeToBD = { Share.Global.Constants.SMSTemplateType.SMS_CUSTWINLOSS_EXIT.ToString(), Share.Global.Constants.SMSTemplateType.SMS_CUSTWINLOSS_OPEN.ToString() };

                    // Send BD Copy
                    try {
                        foreach (var _item in pRt.pDataSMS) {
                            if (_smsTypeToBD.Contains(_item.wType)) {
                                _bdRt.pSmsType = _item.wType;
                                _bdRt.pReferRid = _item.wReferRid ?? 0;
                                string _bdTel = string.Empty;
                                GetSMSAgentAssistanceResult _bdResult = GetSMSAgentAssistance(_bdRt);

                                if (_bdResult != null) {
                                    _bdTel = _bdResult.wPriResponseTel ?? "";
                                    if (!string.IsNullOrEmpty(_bdResult.wPriResponseTel) && !string.IsNullOrEmpty(_bdResult.wSecResponseTel)) {
                                        _bdTel += ",";
                                    }
                                    _bdTel += _bdResult.wSecResponseTel ?? "";
                                }

                                _item.wCRMTel = _bdTel;
                            }
                        }
                    } catch (Exception _ex) {
                        AcsUtils.WriteEvtLog("CRM", _ex);
                    }

                    string _pXMLSMS = Transform.ToXML<Share.Models.SMS.eSMSExten>(pRt.pDataSMS).InnerXml;
                    string _pXMLSMSMsg = Transform.ToXML<Share.Models.SMS.eSMSMessage>(pRt.pDataSMSMsg).InnerXml;
                    string _pXMLSMSExtandDtl = Transform.ToXML<Share.Models.SMS.eSMSTelDtl>(pRt.pDataSMSTelDtl ?? new List<Share.Models.SMS.eSMSTelDtl>()).InnerXml;
                    string _pXMLIOUWarn = Transform.ToXML<GetIOUWarnSMSResult>(pRt.pDataIOUWarn).InnerXml;
                    _XMLSMS = XElement.Parse(_pXMLSMS);
                    _XMLSMSMSg = XElement.Parse(_pXMLSMSMsg);
                    _XMLSMSExtandDtl = XElement.Parse(_pXMLSMSExtandDtl);
                    _XMLIOUWarn = XElement.Parse(_pXMLIOUWarn);
                    _dc.SetProcessSMSToQueProcs(_XMLSMS, _XMLSMSMSg, _XMLSMSExtandDtl, _XMLIOUWarn, pRt.pActionType, pRt.pMainCompNo, pRt.pNonceToken, ref pErrCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessSMS", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        public string SetProcessSMSToQueProcsV2(SetProcessSMSToQueProcsV2Rt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    XElement _XMLIOUWarn = null;
                    GetSMSAgentAssistanceRt _bdRt = new GetSMSAgentAssistanceRt();
                    string[] _smsTypeToBD = { Share.Global.Constants.SMSTemplateType.SMS_CUSTWINLOSS_EXIT.ToString(), Share.Global.Constants.SMSTemplateType.SMS_CUSTWINLOSS_OPEN.ToString() };

                    // Send BD Copy
                    try {
                        foreach (var _item in pRt.pDataSMS) {
                            if (_smsTypeToBD.Contains(_item.wType)) {
                                _bdRt.pSmsType = _item.wType;
                                _bdRt.pReferRid = _item.wReferRid ?? 0;
                                string _bdTel = string.Empty;
                                GetSMSAgentAssistanceResult _bdResult = GetSMSAgentAssistance(_bdRt);

                                if (_bdResult != null) {
                                    _bdTel = _bdResult.wPriResponseTel ?? "";
                                    if (!string.IsNullOrEmpty(_bdResult.wPriResponseTel) && !string.IsNullOrEmpty(_bdResult.wSecResponseTel)) {
                                        _bdTel += ",";
                                    }
                                    _bdTel += _bdResult.wSecResponseTel ?? "";
                                }

                                _item.wCRMTel = _bdTel;
                            }
                        }
                    } catch (Exception _ex) {
                        AcsUtils.WriteEvtLog("CRM", _ex);
                    }

                    string _pXMLIOUWarn = Transform.ToXML<GetIOUWarnSMSResult>(pRt.pDataIOUWarn).InnerXml;
                    _XMLIOUWarn = XElement.Parse(_pXMLIOUWarn);
                    _dc.SetProcessSMSToQueProcsV2(_XMLIOUWarn, pRt.pDate, pRt.pTel, pRt.pMType, pRt.pActionType, pRt.pMainCompNo, pRt.pNonceToken, ref pErrCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessSMS", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        public List<GetCustExternalRollDtlResult> GetCustExternalRollDtl(GetCustExternalRollDtlRt pRt, ref string pMsg) {
            List<GetCustExternalRollDtlResult> _rtnList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustExternalRollDtl(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pCustomerRid, pRt.pCustExternalRollRid, pRt.pType, pRt.pStatus, pRt.pSysStatus, pRt.pLineGrp).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustExternalRollDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustExternalRollLogResult> GetCustExternalRollLog(GetCustExternalRollLogRt pRt, ref string pMsg) {
            List<GetCustExternalRollLogResult> _rtnList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustExternalRollLog(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pCustomerRid, pRt.pCustExternalRollRid, pRt.pStatus, pRt.pLineGrp).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustExternalRollLog", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void CallBookCoinsFundOut(SetProcessCustExternalRollModel pData, ref int? pRtnCode, ref string pErrMsg) {
            Dictionary<string, string> _tempSignDict = new Dictionary<string, string>();
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _privateKey = string.Empty;
            string _sign = string.Empty;
            int? _sRtnCode = 0;

            using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable_ByItemCode("BookCoins_API_URL").Select(s => s.wValue).FirstOrDefault() ?? "";
                _privateKey = _dc.GetSysTable_ByItemCode("BookCoins_Sign_KEY").Select(s => s.wValue).FirstOrDefault() ?? "";
                _syncURL += "/createOrder/toRefund";

                //Original Data
                _tempSignDict.Add("goUserId", pData.wCustomerID.ToString());
                _tempSignDict.Add("currCode", "CNY");
                _tempSignDict.Add("fundOutAmount", ((int)(pData.wCapitalAmt + pData.wWinLossAmt)).ToString());
                _tempSignDict.Add("remark", "");

                RASCryptography _rsa = new RASCryptography();
                _sign = _rsa.Sign(Utils.CreateFormattedPostRequest(_tempSignDict), _privateKey);

                try {
                    _dict.Add("goUserId", pData.wCustomerID.ToString());
                    _dict.Add("currCode", "CNY");
                    _dict.Add("fundOutAmount", ((int)(pData.wCapitalAmt + pData.wWinLossAmt)).ToString());
                    _dict.Add("remark", "");
                    _dict.Add("outTradeNo", pData.wCustExternalRollDtlRid.ToString());
                    _dict.Add("sign", _sign);

                    _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("CallBookCoinsFundOut", ex);
                }

                if (!_res.StartsWith("[Err]")) {
                    _res = _res.TrimStart('\"');
                    _res = _res.TrimEnd('\"');
                    _res = _res.Replace("\\", "");
                    BookCoinsAPIRpModel _resObj = JsonConvert.DeserializeObject<BookCoinsAPIRpModel>(_res,
                                                    new JsonSerializerSettings {
                                                        NullValueHandling = NullValueHandling.Ignore
                                                    });
                    if (_resObj != null) {
                        pRtnCode = (_resObj.status) ? 0 : 999;
                        pErrMsg = _resObj.message;
                    }
                } else {
                    pRtnCode = 999;
                    pErrMsg = _res;
                }
                _dc.WriteApiLog(99, "CallBookCoinsFundOut_Reject", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pData.wCustExternalRollRid, "C", DateTime.UtcNow.AddHours(8), "", ref _sRtnCode, ref pErrMsg);
                if (_sRtnCode != 0) {
                    //If WriteApiLog has error.
                    pRtnCode = _sRtnCode;
                }
            }
        }

        public List<SetProcessCustExternalRollResult> SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt, ref int? pErrCode, ref string pMsg, ref long? pCustomerRid, ref long? pCustExternalRollRid) {
            List<SetProcessCustExternalRollResult> _rtnList = new List<SetProcessCustExternalRollResult>();
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetProcessCustExternalRollModel>(pRt.wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.SetProcessCustExternalRoll(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref pCustomerRid, ref pCustExternalRollRid).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessCustExternalRoll", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private GetSMSAgentAssistanceResult GetSMSAgentAssistance(GetSMSAgentAssistanceRt pRt) {
            GetSMSAgentAssistanceResult _result = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _result = _dc.GetSMSAgentAssistance(pRt.pSmsType, pRt.pReferRid).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("CheckGetTelFromCRM", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }


        public void SetLIMOBooking(SetLIMOBookingRt pRt, ref int? pErrCode, ref string pMsg) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pMsg = "";

            int? __ApierrorCode = 0;
            string __ApierrMsg = "";


            using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable_ByItemCode("LIMO_API_URL").Select(s => s.wValue).FirstOrDefault();
                _syncURL += "/api/v1/porder/create";

                int _rtn = -1;


                SetLIMOBookingAPIRt _postContent = new SetLIMOBookingAPIRt();

                try {
                    _postContent.requestId = pRt.pRequestId;
                    _postContent.domainCd = pRt.pDomainCd;
                    _postContent.agentId = long.Parse(pRt.pAgentId);
                    _postContent.agentName = pRt.pAgentName;
                    if (!string.IsNullOrEmpty(pRt.pCustId)) {
                        _postContent.custId = long.Parse(pRt.pCustId);
                    }
                    _postContent.custName = pRt.pCustName;
                    _postContent.dist = "+" + pRt.pDist.ToString();
                    _postContent.phone = pRt.pPhone;
                    _postContent.requestStaffName = pRt.pRequestStaffName;
                    _postContent.requestStaffDist = pRt.pRequestStaffDist == null ? "" : "+" + pRt.pRequestStaffDist.ToString();
                    _postContent.requestStaffPhone = pRt.pRequestStaffPhone;
                    _postContent.requestStaffDept = pRt.pRequestStaffDept;
                    _postContent.remarks = pRt.pRemarks;
                    _postContent.serviceDate = pRt.pServiceDate.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ");
                    _postContent.routes = pRt.pRoutes;


                    _res = Utils.PostDataToRESTSimple(_syncURL, JsonConvert.SerializeObject(_postContent), "LIMO");

                    if (!_res.StartsWith("[Err]")) {
                        ApiResponseObj _resObj = JsonConvert.DeserializeObject<ApiResponseObj>(_res);
                        if (_resObj != null) {
                            _rtn = _resObj.errCd;
                        }
                    } else {
                        pErrCode = 999;
                        pMsg = _res;
                    }

                } catch (Exception ex) {
                    AcsUtils.WriteEvtLog("SetLIMOBooking", ex);
                    pErrCode = 999;
                    pMsg = ex.ToString();
                }



                _dc.WriteApiLog(99, "CallLIMO", _syncURL, JsonConvert.SerializeObject(_postContent), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);

            }
        }


        #region Event

        public List<GetEventResult> GetEvent(GetEventRt pRt, ref string pMsg) {
            List<GetEventResult> _rtnList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetEvent(pRt.pName, pRt.pDeptRid, pRt.pEventDate, pRt.pStatus, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetEvent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetEvent_ByRowIDResult GetEvent_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetEvent_ByRowIDResult _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetEvent_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetEvent_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetEventDtl_ByEventRidResult> GetEventDtl_ByEventRid(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetEventDtl_ByEventRidResult> _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetEventDtl_ByEventRid(pRt.RowID).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetEventDtl_ByEventRid", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetEventGift_ByEventRidResult> GetEventGift_ByEventRid(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetEventGift_ByEventRidResult> _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetEventGift_ByEventRid(pRt.RowID).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetEventGift_ByEventRid", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetEventRuleResult> GetEventRule(ref string pMsg) {
            List<GetEventRuleResult> _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.GetEventRule().ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetEventRule", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetGift_ByGiftTypeResult> GetGift_ByGiftType(GetGift_ByGiftTypeRt pRt, ref string pMsg) {
            List<GetGift_ByGiftTypeResult> _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.GetGift_ByGiftType(pRt.pGiftType).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetGift_ByGiftType", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetProcessEventResult> SetProcessEvent(SetProcessEventRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetProcessEventResult> _rtnList = new List<SetProcessEventResult>();
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetEvent_ByRowIDResult>(pRt.pEventData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    XElement pXML_Dtl = null;
                    string _pXMLStr_Dtl = Transform.ToXML<GetEventDtl_ByEventRidResult>(pRt.pEventDtlData).InnerXml;
                    pXML_Dtl = XElement.Parse(_pXMLStr_Dtl);


                    XElement pXML_Gift = null;
                    string _pXMLStr_Gift = Transform.ToXML<GetEventGift_ByEventRidResult>(pRt.pEventGiftData).InnerXml;
                    pXML_Gift = XElement.Parse(_pXMLStr_Gift);

                    _rtnList = _dc.SetProcessEvent(pXML, pXML_Dtl, pXML_Gift, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessEvent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetGiftTranResult> GetGiftTran(GetGiftTranRt pRt, ref string pMsg) {
            List<GetGiftTranResult> _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.GetGiftTran(pRt.pAgentCodeIn, pRt.pStatus, pRt.pGiftType, pRt.pEventRid, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetGiftTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetGiftTran_ByRowIDResult> GetGiftTran_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetGiftTran_ByRowIDResult> _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.GetGiftTran_ByRowID(pRt.RowID).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetGiftTran_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetGiftTran_ByAgentCodeInResult> GetGiftTran_ByAgentCodeIn(GetGiftTran_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetGiftTran_ByAgentCodeInResult> _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.GetGiftTran_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pEventDtlRid).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetGiftTran_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetGiftTranRedemptionResult> GetGiftTranRedemption(GetGiftTranRedemptionRt pRt, ref string pMsg) {
            List<GetGiftTranRedemptionResult> _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.GetGiftTranRedemption(pRt.pAgentCodeIn, pRt.pEventDtlRid, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetGiftTranRedemption", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetGiftTranRedemptionLstResult> GetGiftTranRedemptionLst(GetGiftTranRedemptionLstRt pRt, ref string pMsg) {
            List<GetGiftTranRedemptionLstResult> _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.GetGiftTranRedemptionLst(pRt.pAgentCodeIn, pRt.pEventName, pRt.pFormDate, pRt.pToDate, pRt.pEventStatus, pRt.pLineGrp, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetGiftTranRedemptionLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetEventGift_ByEventDtlRidResult> GetEventGift_ByEventDtlRid(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetEventGift_ByEventDtlRidResult> _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetEventGift_ByEventDtlRid(pRt.RowID).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetEventGift_ByEventDtlRid", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetEvent_ByExpireDtResult> GetEvent_ByExpireDt(GetEvent_ByExpireDtRt pRt, ref string pMsg) {
            List<GetEvent_ByExpireDtResult> _rtnList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetEvent_ByExpireDt(pRt.pName, pRt.pCheckDate, pRt.pStatus, pRt.pShowExpired, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetEvent_ByExpireDt", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetGiftTranRedemptionCentreResult> SetGiftTranRedemptionCentre(SetGiftTranRedemptionCentreRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetGiftTranRedemptionCentreResult> _rtnList = new List<SetGiftTranRedemptionCentreResult>();
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetGiftTranRedemptionResult>(pRt.pGiftTranRedemptionData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetGiftTranRedemptionCentre(pXML, pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetGiftTranRedemptionCentre", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCalGiftTran_AgentResult> SetCalGiftTran_Agent(SetCalGiftTran_AgentRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCalGiftTran_AgentResult> _rtnList = new List<SetCalGiftTran_AgentResult>();
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.SetCalGiftTran_Agent(pRt.pEventDtlRid, pRt.pAgentCodeIn, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCalGiftTran_Agent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrSMSTel_ByAgentCodeInResult> GetUsrSMSTel_ByAgentCodeIn(GetUsrSMSTel_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetUsrSMSTel_ByAgentCodeInResult> _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.GetUsrSMSTel_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetUsrSMSTel_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        public List<GetMDCreditAgentInfoResult> GetMDCreditAgentInfo(GetMDCreditAgentInfoRt pRt, ref string pMsg) {
            List<GetMDCreditAgentInfoResult> _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.GetMDCreditAgentInfo(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.pYearMth, pRt.pDeptRid, pRt.pTeamRid, pRt.pUsrRid, pRt.pIsCurMth, pRt.pLineGrp, pRt.bSort, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetMDCreditAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDCashAgentInfoResult> GetMDCashAgentInfo(GetMDCashAgentInfoRt pRt, ref string pMsg) {
            List<GetMDCashAgentInfoResult> _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.GetMDCashAgentInfo(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.pYearMth, pRt.pDeptRid, pRt.pTeamRid, pRt.pUsrRid, pRt.pIsCurMth, pRt.pLineGrp, pRt.bSort, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetMDCashAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDTeamTargetInfoResult> GetMDTeamTargetInfo(GetMDTeamTargetInfoRt pRt, ref string pMsg) {
            List<GetMDTeamTargetInfoResult> _rtn = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtn = _dc.GetMDTeamTargetInfo(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.pYearMth, pRt.pDeptRid, pRt.pTeamRid, pRt.pIsCurMth, pRt.pLineGrp).ToList();
                }
                pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetMDTeamTargetInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetTargetRollingResult> SetTargetRolling(SetTargetRollingRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                List<SetTargetRollingResult> _rtnLst = new List<SetTargetRollingResult>();
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTargetRollingResult>(pRt.pGetTargetRolling_Lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTargetRolling(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTargetRolling", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetTargetRollingResult> GetTargetRolling(GetTargetRollingRt pRt, ref string pMsg) {
            List<GetTargetRollingResult> _rtnList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTargetRolling(pRt.pYearMth).ToList();
                }
                pMsg = "OK";

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTargetRolling", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetShiftUserLstResult> GetShiftUserLst(GetShiftUserLstRt pRt, ref string pMsg) {
            List<GetShiftUserLstResult> _rtnList = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShiftUserLst(pRt.pCompNo, pRt.pCageCodeIn, pRt.pFmDate, pRt.pToDate, pRt.pLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize, pRt.pDept, pRt.pType, pRt.pOperateLocationGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetShiftUserLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetShiftUserLstResult> SetShiftUserLst(SetShiftUserLstRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                List<SetShiftUserLstResult> _rtnLst = new List<SetShiftUserLstResult>();
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetShiftUserLstResult>(pRt.pShiftUserData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetShiftUserLst(pXML, pRt.pRatio, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetShiftUserLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOfflineOALstResult> GetOfflineOALst(GetOfflineOALstRt pRt, ref string pMsg) {
            List<GetOfflineOALstResult> _rtnLst = null;

            try {
                using (OthersDataContext _dc = new OthersDataContext(__localWritableConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetOfflineOALst(pRt.pRowID, pRt.pStatus, pRt.pOARefNo, pRt.pRefNo, pRt.pUpdDt, pRt.pBatchID, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetOfflineOALst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOfflineOAResult> GetOfflineOA(GetOfflineOARt pRt, ref string pMsg) {
            List<GetOfflineOAResult> _rtnLst = null;

            try {
                using (OthersDataContext _dc = new OthersDataContext(__localWritableConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetOfflineOA(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetOfflineOA", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetOfflineOAResult> SetOfflineOA(SetOfflineOARt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetOfflineOAResult> _rtnLst = null;

            try {
                using (OthersDataContext _dc = new OthersDataContext(__localWritableConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _xml = null;
                    string _xmlStr = Transform.ToXML<GetOfflineOAResult>(pRt.pLst).InnerXml;
                    _xml = XElement.Parse(_xmlStr);
                    _rtnLst = _dc.SetOfflineOA(_xml, pRt.bMainCompNo, 0, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetOfflineOA", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIISOfflineBatchLstResult> GetIISOfflineBatchLst(ref string pMsg) {
            List<GetIISOfflineBatchLstResult> _rtnLst = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetIISOfflineBatchLst().ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIISOfflineBatchLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUTranOALstResult> GetIOUTranOALst(GetIOUTranOALstRt pRt, ref string pMsg) {
            List<GetIOUTranOALstResult> _rtnLst = null;
            try {
                using (OthersDataContext _dc = new OthersDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetIOUTranOALst(pRt.pCompNo, pRt.pLastOfflineDateTime).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIISOfflineBatchLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
    }


}
