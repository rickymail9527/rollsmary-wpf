using AcsFabric.Data.Helper;
using CRM.Data.DataContext.OtherDataContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.Other;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Transactions;
using System.Xml.Linq;

namespace CRM.Data.Infos.Other {
    public class OtherInfo {
        private string _RollsmaryconnectionString = CRM.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string _RollsmaryRptConnectionString = CRM.Data.Properties.Settings.Default.RollsMaryRptConnectionString;

        private string _CRMconnectionString = CRM.Data.Properties.Settings.Default.CRMConnectionString;
        private string _CRMRptconnectionString = CRM.Data.Properties.Settings.Default.CRMRptConnectionString;
        private int _TransactionScopeTimeOut = 60;

        #region Casino      

        public List<GetCasinoCardResult> GetCasinoCard(GetCasinoCardRt pRt, ref string pMsg) {
            List<GetCasinoCardResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCasinoCard(pRt.pRowID, pRt.pAgentCodeIn, pRt.pStatus, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCasinoCard", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetCasinoCardResult> SetCasinoCard(SetCasinoCardRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetCasinoCardResult> _rtnLst = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetCasinoCardResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCasinoCard(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        #region 戶口跟進組別管理

        public List<GetAgentFollowUpResult> GetAgentFollowUp(GetAgentFollowUpRt pRt, ref string pMsg) {
            List<GetAgentFollowUpResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentFollowUp(pRt.pRowID, pRt.pAgentCodeIn, pRt.pDeptRID, pRt.pTeamRID, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentFollowUp", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAgentFollowUpDtlResult> GetAgentFollowUpDtl(GetAgentFollowUpDtlRt pRt, ref string pMsg) {
            List<GetAgentFollowUpDtlResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentFollowUpDtl(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentFollowUpDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAgentFollowUpTeamMemberListResult> GetAgentFollowUpTeamMemberList(GetAgentFollowUpTeamMemberListRt pRt, ref string pMsg) {
            List<GetAgentFollowUpTeamMemberListResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentFollowUpTeamMemberList(pRt.pFollowUpRID, pRt.pTeamRID, pRt.pIsInList).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentFollowUpTeamMemberList", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetAgentFollowUpResult> SetAgentFollowUp(SetAgentFollowUpRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetAgentFollowUpResult> _rtnLst = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetAgentFollowUpResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAgentFollowUp(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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
        public List<SetAgentFollowUpDtlResult> SetAgentFollowUpDtl(SetAgentFollowUpDtlRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetAgentFollowUpDtlResult> _rtnLst = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetAgentFollowUpDtlResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAgentFollowUpDtl(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        #region 投訴管理
        public List<GetComplaintLstResult> GetComplaintLst(GetComplaintLstRt pRt, ref string pMsg) {
            List<GetComplaintLstResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetComplaintLst(pRt.pRefNo, pRt.pDateFrom, pRt.pDateTo, pRt.pAgentCodeIn, pRt.pComplainCompNo, pRt.pComplainDeptCd, pRt.pComplaintStatus, pRt.pStatus, pRt.bLangCd, pRt.pPageSize, pRt.pPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetComplaintLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetComplaintResult> GetComplaint(GetComplaintRt pRt, ref string pMsg) {
            List<GetComplaintResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetComplaint(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetComplaint", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetComplaintFollowResult> GetComplaintFollow(GetComplaintFollowRt pRt, ref string pMsg) {
            List<GetComplaintFollowResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetComplaintFollow(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetComplaintFollow", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetComplaintFollowLstResult> GetComplaintFollowLst(GetComplaintFollowLstRt pRt, ref string pMsg) {
            List<GetComplaintFollowLstResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetComplaintFollowLst(pRt.pComplaintRid, pRt.pStatus, pRt.pLangCd, pRt.pPageSize, pRt.pPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetComplaintFollowLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetComplaintUserLstResult> GetComplaintUserLst(GetComplaintUserLstRt pRt, ref string pMsg) {
            List<GetComplaintUserLstResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetComplaintUserLst(pRt.pLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetComplaintUserLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetComplaintResult> SetComplaint(SetComplaintRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetComplaintResult> _rtnLst = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetComplaintResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetComplaint(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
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
        public List<SetComplaintFollowResult> SetComplaintFollow(SetComplaintFollowRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetComplaintFollowResult> _rtnLst = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetComplaintFollowResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetComplaintFollow(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();

                    // Update Header's wUpdDt
                    if (pRt != null && pRt.pLst.Count > 0) {
                        List<GetComplaintResult> _hdrLst = _dc.GetComplaint(pRt.pLst.Select(s => s.wComplaintRid).FirstOrDefault()).ToList();
                        if (_hdrLst != null && _hdrLst.Count() > 0) {
                            GetComplaintResult _hdrRec = _hdrLst.FirstOrDefault();
                            _hdrRec.wUpdDt = DateTime.Now;
                            _hdrRec.wUpdBy = pRt.pLst.Select(s => s.wUpdBy).FirstOrDefault();
                            List<GetComplaintResult> _changeLst = new List<GetComplaintResult>();
                            _changeLst.Add(_hdrRec);
                            _pXMLStr = Transform.ToXML(_changeLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            List<SetComplaintResult> _rtnChangeLst = _dc.SetComplaint(pXML, 'U', pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                        }
                    }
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
        #region 集團意見及需求管理
        public List<GetAdviceLstResult> GetAdviceLst(GetAdviceLstRt pRt, ref string pMsg) {
            List<GetAdviceLstResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAdviceLst(pRt.pAdviceStatus, pRt.pType, pRt.pDeptCd, pRt.pFromDate, pRt.pToDate, pRt.pLangCd, pRt.pStatus, pRt.pPageSize, pRt.pPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAdviceLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAdviceResult> GetAdvice(GetAdviceRt pRt, ref string pMsg) {
            List<GetAdviceResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAdvice(pRt.pRowID, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAdvice", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetAdviceResult> SetAdvice(SetAdviceRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetAdviceResult> _rtnLst = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAdviceResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    //_rtnLst = _dc.SetAdvice(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    _rtnLst = _dc.SetAdvice(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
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

        public byte[] GetRptAdvice(GetRptAdviceRt pRt, out string pMsg) {
            try {
                using (var dc = new OtherDataContext(_CRMconnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var rltLst = dc.GetRptAdvice(pRt.pDeptCd, pRt.pFromDate, pRt.pToDate, pRt.pAdviceStatus, pRt.pLangCd).ToArray();
                    string msg = null;
                    var buffer = new AdviceReport().Export(rltLst, ref msg);
                    pMsg = msg ?? "OK";
                    return buffer;
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetRptAdvice", e);
                return null;
            }
        }
        #endregion

        #region 積分買賣管理
        public List<GetPointsTradingLstResult> GetPointsTradingLst(GetPointsTradingLstRt pRt, ref string pMsg) {
            List<GetPointsTradingLstResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPointsTradingLst(pRt.pAgentCodeIn, pRt.pTradingStatus, pRt.pTradingType, pRt.pFromDateTime, pRt.pToDateTime, pRt.pLangCd, pRt.pStatus, pRt.pPageSize, pRt.pPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPointsTradingLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetPointsTradingResult> GetPointsTrading(GetPointsTradingRt pRt, ref string pMsg) {
            List<GetPointsTradingResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPointsTrading(pRt.pRowID, pRt.pLangCd, pRt.pStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPointsTrading", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetPointsTradingResult> SetPointsTrading(SetPointsTradingRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetPointsTradingResult> _rtnLst = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetPointsTradingResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetPointsTrading(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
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
        public List<GetPointsTradingRemarksResult> GetPointsTradingRemarks(GetPointsTradingRemarksRt pRt, ref string pMsg) {
            List<GetPointsTradingRemarksResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPointsTradingRemarks(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPointsTradingRemarks", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPointsTradingRemarksLstResult> GetPointsTradingRemarksLst(GetPointsTradingRemarksLstRt pRt, ref string pMsg) {
            List<GetPointsTradingRemarksLstResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPointsTradingRemarksLst(pRt.pPointsTradingRid, pRt.pLangCd, pRt.pStatus, pRt.pPageSize, pRt.pPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPointsTradingRemarksLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPointsTradingHistoryResult> GetPointsTradingHistory(GetPointsTradingHistoryRt pRt, ref string pMsg) {
            List<GetPointsTradingHistoryResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPointsTradingHistory(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPointsTradingHistory", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPointsTradingHistoryLstResult> GetPointsTradingHistoryLst(GetPointsTradingHistoryLstRt pRt, ref string pMsg) {
            List<GetPointsTradingHistoryLstResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPointsTradingHistoryLst(pRt.pPointsTradingRid, pRt.pLangCd, pRt.pStatus, pRt.pPageSize, pRt.pPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPointsTradingHistoryLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetPointsTradingRemarksResult> SetPointsTradingRemarks(SetPointsTradingRemarksRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetPointsTradingRemarksResult> _rtnLst = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetPointsTradingRemarksResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetPointsTradingRemarks(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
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

        public List<SetPointsTradingHistoryResult> SetPointsTradingHistory(SetPointsTradingHistoryRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetPointsTradingHistoryResult> _rtnLst = new List<SetPointsTradingHistoryResult>();
            try {
                var option = new TransactionOptions {
                    IsolationLevel = IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
                };
                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtnLst = _dc.SetPointsTradingHistory(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();

                            // do other steps......
                            List<GetPointsTradingHistoryLstResult> _rtnHistLst = new List<GetPointsTradingHistoryLstResult>();
                            decimal _totalAmt = 0;

                            List<GetPointsTradingResult> _PointsTradingLst = new List<GetPointsTradingResult>();


                            _rtnHistLst = _dc.GetPointsTradingHistoryLst(pRt.pLst.FirstOrDefault().wPointsTradingRid, "zh-TW", 'A', int.MaxValue, 1).ToList();
                            if (_rtnHistLst != null && _rtnHistLst.Count > 0) {
                                _totalAmt = _rtnHistLst.Sum(q => q.wPoint);
                            }
                            _PointsTradingLst = _dc.GetPointsTrading(pRt.pLst.FirstOrDefault().wPointsTradingRid, "zh-TW", 'A').ToList();

                            if (_PointsTradingLst != null && _PointsTradingLst.Count() > 0) {
                                GetPointsTradingResult _hdrRec = _PointsTradingLst.FirstOrDefault();
                                _hdrRec.wAmtDone = _totalAmt;
                                _hdrRec.wUpdBy = pRt.pLst.FirstOrDefault().wUpdBy;
                                List<GetPointsTradingResult> _changeLst = new List<GetPointsTradingResult>();
                                _changeLst.Add(_hdrRec);
                                _pXMLStr = Transform.ToXML(_changeLst).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);
                                List<SetPointsTradingResult> _rtnChangeLst = _dc.SetPointsTrading(pXML, 'U', pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                            }
                        }
                        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                            _ts.Complete();
                            pMsg = "OK";
                        }

                    } catch (System.Exception _ex) {
                        pMsg = _ex.Message;
                        AcsUtils.WriteEvtLog("", _ex);
                        throw new Exception(_ex.Message);
                    }
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public byte[] GetRptPointsTrading(GetRptPointsTradingRt pRt, out string pMsg) {
            try {
                using (var dc = new OtherDataContext(_CRMconnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //積分買賣記錄
                    var _rtnLst = dc.GetRptPointsTrading(pRt.pAgentCodeIn, pRt.pTradingStatus, pRt.pTradingType, pRt.pFromDateTime, pRt.pToDateTime, pRt.pLangCd, pRt.pStatus, pRt.pPageSize, pRt.pPageNum).ToList().ToArray();
                    //成交記錄
                    var _rtnItemLst = dc.GetRptPointsTradingHistory(pRt.pAgentCodeIn, pRt.pTradingStatus, pRt.pTradingType, pRt.pFromDateTime, pRt.pToDateTime, pRt.pLangCd, pRt.pStatus, pRt.pPageSize, pRt.pPageNum).ToList().ToArray();
                    string msg = null;
                    var buffer = new ExcelReport.PointsTrandingReport().Export(_rtnLst, _rtnItemLst, ref msg);
                    pMsg = msg ?? "OK";
                    return buffer;
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetRptPointsTrading", e);
                return null;
            }
        }

        #endregion

        #region Process List
        public List<GetProcessLst_OtherResult> GetProcessLst(GetProcessLstRt pRt, ref string pMsg) {
            List<GetProcessLst_OtherResult> _rtnList = new List<GetProcessLst_OtherResult>();
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetProcessLst_Other(pRt.pScopeType, pRt.pProcessType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetProcessLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Complaint
        public List<GetCompByUser_OtherResult> GetCompByUser(GetCompByUserRt pRt, ref string pMsg) {
            List<GetCompByUser_OtherResult> _rtnList = new List<GetCompByUser_OtherResult>();
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompByUser_Other(pRt.pUserId, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCompByUser", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCompByUserRidResult> GetCompByUserRid(GetCompByUserRidRt pRt, ref string pMsg) {
            List<GetCompByUserRidResult> _rtnList = new List<GetCompByUserRidResult>();
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompByUserRid(pRt.pUserRid, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCompByUserRid", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public byte[] GetRptComplaint(GetRptComplaintRt pRt, out string pMsg) {
            try {
                using (var dc = new OtherDataContext(_CRMconnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var rltLst = dc.GetRptComplaint(pRt.pRefNo, pRt.pAgentCodeIn, pRt.pFromDate, pRt.pToDate, pRt.pComplaintStatus, pRt.pStatus, pRt.pLangCd).ToArray();
                    string msg = null;
                    var buffer = new ComplaintReport().Export(rltLst, ref msg);
                    pMsg = msg ?? "OK";
                    return buffer;
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetRptComplaint", e);
                return null;
            }
        }
        #endregion

        #region Agent Auth
        public List<GetAgentAuthList_ByAgentCode_OtherResult> GetAgentAuthList_ByAgentCode(GetAgentAuthList_ByAgentCodeRt pRt, ref string pMsg) {
            List<GetAgentAuthList_ByAgentCode_OtherResult> _rtnList = null;
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentAuthList_ByAgentCode_Other(pRt.pAgentCode, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthList_ByAgentCode", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region RollsMary Master
        public List<GetUsers_ByDeptResult> GetUsers_ByDept(GetUsers_ByDeptRt pRt, ref string pMsg) {
            List<GetUsers_ByDeptResult> _rtnList = new List<GetUsers_ByDeptResult>();
            try {
                using (OtherDataContext _dc = new OtherDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUsers_ByDept(pRt.pDept, pRt.pStatus, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsers_ByDept", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion
    }
}
