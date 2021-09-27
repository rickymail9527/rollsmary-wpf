using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.OperateContext;
using RollsMary.Data.RequestModels.Operate;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using SMSEngine;
using SMSEngine.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Operate {
    public class OperateInfo {

        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        public List<GetOperateCompLstResult> GetOperateCompLst(GetOperateCompLstRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateCompLstResult>();
            try {
                using (OperateDataContext _dc = new OperateDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateCompLst(pRt.pRowID, pRt.pCompName, pRt.pStatus, pRt.pIsSys, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateCompDtlResult> GetOperateCompDtl(GetOperateCompDtlRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateCompDtlResult>();
            try {
                using (OperateDataContext _dc = new OperateDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateCompDtl(pRt.pRowID, pRt.pCompRID, pRt.pAgentCodeIn, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateCompDtlResult> GetOperateCompDtlByAgentCodeIn(GetOperateCompDtlRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateCompDtlResult>();
            try {
                pMsg = "OK";
                if (pRt.pCompRID <= 0 || pRt.pRowID <= 0) return _rtnList;
                using (OperateDataContext _dc = new OperateDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateCompDtl(pRt.pRowID, pRt.pCompRID, pRt.pAgentCodeIn, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                return _rtnList;
            }
            catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

       

        public int SetOperateComp(SetOperateCompRt pRt, ref string pMsg) {
            var _rtn = 0;
            try {
                using (OperateDataContext _dc = new OperateDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    int? errCode = 0;
                    string _pXMLStr = Transform.ToXML<GetOperateCompLstResult>(pRt.pCompLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetOperateComp(pXML, pRt.pActionType, pRt.bMainCompNo, string.Empty, ref errCode, ref pMsg);
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtn;
            }
            catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public int SetOperateCompDtl(SetOperateCompDtlRt pRt, ref string pMsg) {
            var _rtn = 0;
            try {
                using (OperateDataContext _dc = new OperateDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    int? errCode = 0;
                    string _pXMLStr = Transform.ToXML<GetOperateCompDtlResult>(pRt.pCompDtl).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetOperateCompDtl(pXML, pRt.pActionType, pRt.bMainCompNo, string.Empty, ref errCode, ref pMsg);
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtn;
            }
            catch (System.Exception _ex) {
                pMsg = _ex.Message;
                _rtn = -1;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int SetOperateCompCredit(SetOperateCompCreditRt pRt,ref int? pErrCode, ref string pMsg) {
            var _rtn = 0;
            try {
                using (OperateDataContext _dc = new OperateDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetOperateCompCreditResult>(pRt.wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SetOperateCompCredit(pXML, pRt.pActionType, pRt.bMainCompNo, string.Empty, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            }
            catch (System.Exception _ex) {
                pMsg = _ex.Message;
                _rtn = -1;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateCompCreditResult> GetOperateCompCredit(GetOperateCompCreditRt pRt, ref string pMsg) {
            var _rtnLst = new List<GetOperateCompCreditResult>();
            try {
                using (OperateDataContext _dc = new OperateDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetOperateCompCredit(pRt.pRowID, pRt.pOperateCompRID, pRt.pCompName, pRt.pNoStatus, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
                return _rtnLst;
            }
            catch (System.Exception _ex) {
                pMsg = _ex.Message;
                _rtnLst = null;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //public List<GetOperateSMSResult> GetOperateSMS(GetOperateSMSRt pRt, ref string pMsg) {
        //    var _rtn = new List<GetOperateSMSResult>();
        //    try {
        //        using (OperateDataContext _dc = new OperateDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            _rtn = _dc.GetOperateSMS(pRt.pAgentCodeIn, pRt.pSMSType, pRt.pDate, pRt.bPageNum, pRt.bPageSize).ToList();
        //        }
        //        if (string.IsNullOrEmpty(pMsg))
        //            pMsg = "OK";
        //    }
        //    catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        _rtn = null;
        //        AcsUtils.WriteEvtLog("GetOperateSMS", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}

        public string SetOperateTranSMS(SetOperateTranSMSRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (OperateDataContext _dc = new OperateDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<GetOperateSMSResult>(pRt.pData).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _dc.SetProcessOperateTranSMS(_pXml, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            }
            catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetOperateTranSMS", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        public string GenOperateDailySMS(GenOperateDailySMSRt pRt, ref string pMsg) {
            try {
                using (OperateDataContext _dc = new OperateDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var list = _dc.GenOperateDailySMS(pRt.pAgentCodeIn, pRt.pSMSType, pRt.pDate, pRt.pGenSMS, pRt.pLocationGrp, pRt.pUpdBy).ToList();
                    List<string> _rtnList = new List<string>();
                    var smsList = new List<GetOperateSMSResult>();
                    int _smsLevel = 1;
                    int? pErrCode = 0;
                    XElement _pXml;
                    using (SMSEngineCore _se = new SMSEngineCore()) {
                        foreach (GenOperateDailySMSResult operateTran in list) {

                            try {
                                string _lang = LanguageUtils.CountryCodeToLangCode("HKG");

                                List<SMSStage1Model> _l1List = _dc.GetSMSLvl1Template(SMSTemplateType.SMS_OPERATE_RM_DAILY.ToString(), (int)RecipientType.AGENT, _lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage1Model>()).ToList();
                                List<SMSStage2Model> _l2List = _dc.GetSMSLvl2Template(SMSTemplateType.SMS_OPERATE_RM_DAILY.ToString(), (int)RecipientType.AGENT, _lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage2Model>()).ToList();
                                List<SMSStage3Model> _l3List = _dc.GetSMSLvl3Template(SMSTemplateType.SMS_OPERATE_RM_DAILY.ToString(), (int)RecipientType.AGENT, _lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage3Model>()).ToList();

                                _se.SetRules(_l1List, _l2List, _l3List);

                                SMSEbola _SMSEbola = new SMSEbola() {
                                    Lang = _lang,//pRt.bLang,
                                    TemplateType = TemplateType.SMS_OPERATE_DAILY,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                    RecipientType = RecipientType.AGENT//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                };

                                _SMSEbola.Data.Add("param", pRt);
                                _SMSEbola.Data.Add("operateTran", operateTran);
                                //wCageName
                                _SMSEbola = _se.SMSEngineProcess(
                                    _SMSEbola
                                    , null);

                                //_rtnList.Add(_SMSEbola.DebugStageList.Last().Content);
                                var obj = _dc.GetOperateSMS(operateTran.wAgentCodeIn, operateTran.wSMSType, pRt.pDate, 1, 20).FirstOrDefault();
                                obj.wMessage = _SMSEbola.DebugStageList.Last().Content;
                                obj.wUpdBy = pRt.pUpdBy ?? 0;
                                obj.wUpdDt = DateTime.UtcNow.AddHours(8);
                                smsList.Add(obj);
                                pMsg = "";
                            }
                            catch (Exception _ex) {
                                AcsUtils.WriteEvtLog("", _ex);
                            }
                            finally {
                                _smsLevel++;
                            }
                        }
                    }

                    string _pXmlStr = Transform.ToXML<GetOperateSMSResult>(smsList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _dc.SetProcessOperateTranSMS(_pXml, 'U', pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }

                if (string.IsNullOrEmpty(pMsg))
                    pMsg = "OK";
            }
            catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GenOperateDailySMS", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

       
          

        //public List<GetOpValue_OperateTranInOrUp_ByKeyListResult> GetOpValue_OperateTranInOrUp_ByKeyList(GetOp_ByTableCodeKeyListRt pRt, ref string pMsg) {
        //    List<GetOpValue_OperateTranInOrUp_ByKeyListResult> _rtnList = null;
        //    try {
        //        using (OperateDataContext _dc = new OperateDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            XElement _pXml;
        //            string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
        //            _pXml = XElement.Parse(_pXmlStr);
        //            _rtnList = _dc.GetOpValue_OperateTranInOrUp_ByKeyList(_pXml).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<GetOpValue_EOperateSettleProcess_ByKeyListResult> GetOpValue_EOperateSettleProcess_ByKeyList(GetOp_ByTableCodeKeyListRt pRt, ref string pMsg) {
        //    List<GetOpValue_EOperateSettleProcess_ByKeyListResult> _rtnList = null;
        //    try {
        //        using (OperateDataContext _dc = new OperateDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            XElement _pXml;
        //            string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
        //            _pXml = XElement.Parse(_pXmlStr);
        //            _rtnList = _dc.GetOpValue_EOperateSettleProcess_ByKeyList(_pXml).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public int SetOpExt_EOperateTranInsertUpdate(SetOpExt_EOperateTranInsertUpdateRt pRt,ref int? pErrCode, ref string pMsg) {
        //    var _rtn = 0;
        //    try {
        //        using (OperateDataContext _dc = new OperateDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            _dc.SetOpExt_EOperateTranInsertUpdate(pRt.pOperateSite, pRt.pUserLineGrp, pRt.pOperateSiteTax, ref pErrCode, ref pMsg);
        //        }
        //        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
        //            pMsg = "OK";
        //        }
        //        return _rtn;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        _rtn = -1;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public int SetOpExt_EOperateSettleProcess(SetOpExt_EOperateSettleProcessRt pRt, ref int? pErrCode, ref string pMsg) {
        //    var _rtn = 0;
        //    try {
        //        using (OperateDataContext _dc = new OperateDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //            _dc.SetOpExt_EOperateSettleProcess(pRt.pCustRealWinLossHKD, pRt.pSettleDate, pRt.pOpearateRefNo, pRt.pCommType, ref pErrCode, ref pMsg);
        //        }
        //        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
        //            pMsg = "OK";
        //        }
        //        return _rtn;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        _rtn = -1;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}
    }
}
