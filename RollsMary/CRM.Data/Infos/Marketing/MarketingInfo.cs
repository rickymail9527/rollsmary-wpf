using AcsFabric.Data.Helper;
using CRM.Data.DataContext.MarketingDataContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.Marketing;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace CRM.Data.Infos.Marketing {
    public class MarketingInfo {
        private string connectionString = CRM.Data.Properties.Settings.Default.CRMConnectionString;
        private string rollsMaryConnectionString = CRM.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string crmdocConnectionString = CRM.Data.Properties.Settings.Default.CRM_DocConnectionString;

        #region ParentChild             

        public List<SetParentChildResult> SetParentChild(SetParentChildRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetParentChildResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetParentChildResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetParentChild(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        #region 場館日誌      
        public List<SetDiaryResult> SetDiary(SetDiaryRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetDiaryResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetDiaryResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetDiary(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        #region 工作場所管理
        public List<SetCounterResult> SetCounter(SetCounterRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetCounterResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    System.Text.StringBuilder sb = new System.Text.StringBuilder();
                    sb.AppendLine("<DataSet>");
                    sb.AppendLine("<Record ");
                    sb.AppendLine(string.Format("RowID=\"{0}\"", pRt.pLst.FirstOrDefault().RowID));
                    sb.AppendLine(string.Format("wCompNo=\"{0}\"", pRt.pLst.FirstOrDefault().wCompNo));
                    sb.AppendLine(string.Format("wCountryCode=\"{0}\"", pRt.pLst.FirstOrDefault().wCountryCode));
                    sb.AppendLine(string.Format("wCurrCode=\"{0}\"", pRt.pLst.FirstOrDefault().wCurrCode));
                    sb.AppendLine(string.Format("wHotelRID=\"{0}\"", pRt.pLst.FirstOrDefault().wHotelRID));
                    sb.AppendLine(string.Format("wLineGrp=\"{0}\"", pRt.pLst.FirstOrDefault().wLineGrp));
                    sb.AppendLine(string.Format("wName=\"{0}\"", pRt.pLst.FirstOrDefault().wName));
                    sb.AppendLine(string.Format("wRemark=\"{0}\"", pRt.pLst.FirstOrDefault().wRemark));
                    sb.AppendLine(string.Format("wRoomID=\"{0}\"", pRt.pLst.FirstOrDefault().wRoomID));
                    sb.AppendLine(string.Format("wSearchKey=\"{0}\"", pRt.pLst.FirstOrDefault().wSearchKey));
                    sb.AppendLine(string.Format("wStatus=\"{0}\"", pRt.pLst.FirstOrDefault().wStatus));
                    sb.AppendLine(string.Format("wUpdBy=\"{0}\"", pRt.pLst.FirstOrDefault().wUpdBy));
                    sb.AppendLine(" />");
                    sb.AppendLine("</DataSet>");
                    string _pXMLStr = sb.ToString();

                    XElement pXML = null;
                    //string _pXMLStr = Transform.ToXML<SetCounterResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCounter(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        public List<SetCounterDtlResult> SetCounterDtl(SetCounterDtlRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetCounterDtlResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    System.Text.StringBuilder sb = new System.Text.StringBuilder();
                    sb.AppendLine("<DataSet>");
                    sb.AppendLine("<Record ");
                    sb.AppendLine(string.Format("RowID=\"{0}\"", pRt.pLst.FirstOrDefault().RowID));
                    sb.AppendLine(string.Format("wCounterRID=\"{0}\"", pRt.pLst.FirstOrDefault().wCounterRID));
                    sb.AppendLine(string.Format("wDepartmentRID=\"{0}\"", pRt.pLst.FirstOrDefault().wDepartmentRID));
                    sb.AppendLine(string.Format("wContactMethod=\"{0}\"", pRt.pLst.FirstOrDefault().wContactMethod));
                    sb.AppendLine(string.Format("wContact=\"{0}\"", pRt.pLst.FirstOrDefault().wContact));
                    sb.AppendLine(string.Format("wSMSType=\"{0}\"", pRt.pLst.FirstOrDefault().wSMSType));
                    sb.AppendLine(string.Format("wCName=\"{0}\"", pRt.pLst.FirstOrDefault().wCName));
                    sb.AppendLine(string.Format("wEName=\"{0}\"", pRt.pLst.FirstOrDefault().wEName));
                    sb.AppendLine(string.Format("wJapanName=\"{0}\"", pRt.pLst.FirstOrDefault().wJapanName));
                    sb.AppendLine(string.Format("wKoreaName=\"{0}\"", pRt.pLst.FirstOrDefault().wKoreaName));
                    sb.AppendLine(string.Format("wThaiName=\"{0}\"", pRt.pLst.FirstOrDefault().wThaiName));
                    sb.AppendLine(string.Format("wStatus=\"{0}\"", pRt.pLst.FirstOrDefault().wStatus));
                    sb.AppendLine(string.Format("wUpdBy=\"{0}\"", pRt.pLst.FirstOrDefault().wUpdBy));
                    sb.AppendLine(" />");
                    sb.AppendLine("</DataSet>");
                    string _pXMLStr = sb.ToString();

                    XElement pXML = XDocument.Parse(_pXMLStr).Root;

                    //XElement pXML = null;
                    //string _pXMLStr = Transform.ToXML<SetCounterDtlResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCounterDtl(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        #region 交更記錄

        public List<SetCounterShiftResult> SetCounterShift(SetCounterShiftRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetCounterShiftResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetCounterShiftResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCounterShift(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        #region 部門更期管理     
        public List<SetDeptShiftResult> SetDeptShift(SetDeptShiftRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetDeptShiftResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetDeptShiftResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetDeptShift(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        #region 股東上/下線 服務管理        
        public List<SetAgentRequestSetResult> SetAgentRequestSet(SetAgentRequestSetRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetAgentRequestSetResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetAgentRequestSetResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAgentRequestSet(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        #region 戶口會藉部相關資料管理

        public List<SetAgentMembershipInfoResult> SetAgentMembershipInfo(SetAgentMembershipInfoRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetAgentMembershipInfoResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetAgentMembershipInfoResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAgentMembershipInfo(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        #region 工作日誌管理      

        public List<SetWorkDiaryResult> SetWorkDiary(SetWorkDiaryRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetWorkDiaryResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetWorkDiaryResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetWorkDiary(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        public List<GetTaskSheetLst_Base_MarketingResult> GetTaskSheetLst_Base(GetTaskSheetLst_BaseRt pRt, ref string pMsg) {
            List<GetTaskSheetLst_Base_MarketingResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetTaskSheetLst_Base_Marketing(pRt.bMainCompNo, pRt.pRelatedType, pRt.pRelatedRid, pRt.pStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTaskSheetLst_Base", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region 客人/授權人喜好表記錄管理             

        public List<SetAuthCustHabitResult> SetAuthCustHabit(SetAuthCustHabitRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetAuthCustHabitResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetAuthCustHabitResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAuthCustHabit(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAuthCustHabit", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region 約會管理
        public List<GetContactTranLstResult> GetContactTranLst(GetContactTranLstRt pRt, ref string pMsg) {
            List<GetContactTranLstResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetContactTranLst(pRt.pDeptCd, pRt.pCategoryCd, pRt.pContactStatus, pRt.pFromDateTime, pRt.pToDateTime, pRt.pUpdBy, pRt.pAgentCodeIn, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetContactTranLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetContactTranResult GetContactTran(GetContactTranRt pRt, ref string pMsg) {
            GetContactTranResult _rtn = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetContactTran(pRt.pRowID).FirstOrDefault();
                }
                _rtn.wFromDt = _rtn.wDateFrom.ToDateTimeString();
                _rtn.wToDt = _rtn.wDateTo.ToDateTimeString();
                _rtn.wAssistantDate = _rtn.wAssistantDt?.ToDateTimeString();
                _rtn.wApproverDate = _rtn.wApproverDt?.ToDateTimeString();

                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetContactTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetContactTranUsrResult GetContactTranUsr(GetContactTranUsrRt pRt, ref string pMsg) {
            GetContactTranUsrResult _rtn = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetContactTranUsr(pRt.pRowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetContactTranUsr", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetContactTranParticipantResult GetContactTranParticipant(GetContactTranParticipantRt pRt, ref string pMsg) {
            GetContactTranParticipantResult _rtn = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetContactTranParticipant(pRt.pRowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetContactTranParticipant", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetContactTranResult> SetContactTran(SetContactTranRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetContactTranResult> _rtn = null;
            try {
                foreach (var item in pRt.wLst) {
                    if (!string.IsNullOrEmpty(item.wFromDt))
                        item.wDateFrom = Convert.ToDateTime(item.wFromDt);
                    if (!string.IsNullOrEmpty(item.wToDt))
                        item.wDateTo = Convert.ToDateTime(item.wToDt);
                    if (!string.IsNullOrEmpty(item.wAssistantDate))
                        item.wAssistantDt = Convert.ToDateTime(item.wAssistantDate);
                    if (!string.IsNullOrEmpty(item.wApproverDate))
                        item.wApproverDt = Convert.ToDateTime(item.wApproverDate);
                }
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetContactTranResult>(pRt.wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetContactTran(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetContactTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetContactTranParticipantLstResult> GetContactTranParticipantLst(GetContactTranParticipantLstRt pRt, ref string pMsg) {
            List<GetContactTranParticipantLstResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetContactTranParticipantLst(pRt.pContactTranRid, pRt.bLangCd, pRt.pStatus, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetContactTranParticipantLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetContactTranUsrLstResult> GetContactTranUsrLst(GetContactTranUsrLstRt pRt, ref string pMsg) {
            List<GetContactTranUsrLstResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetContactTranUsrLst(pRt.pContactTranRid, pRt.bLangCd, pRt.pStatus, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetContactTranUsrLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetContactTranUsrResult> SetContactTranUsr(SetContactTranUsrRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetContactTranUsrResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetContactTranUsrResult>(pRt.wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetContactTranUsr(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        public List<SetContactTranParticipantResult> SetContactTranParticipant(SetContactTranParticipantRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetContactTranParticipantResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetContactTranParticipantResult>(pRt.wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetContactTranParticipant(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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
        public List<GetDocumentByRefTable_MarketingResult> GetDocumentByRefTable(GetDocumentByRefTableRt pRt, ref string pMsg) {
            List<GetDocumentByRefTable_MarketingResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetDocumentByRefTable_Marketing(pRt.pRefRID, pRt.pRefTable, pRt.pType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDocumentByRefTable", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAdviceRefNoLstResult> GetAdviceRefNoLst(ref string pMsg) {
            List<GetAdviceRefNoLstResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetAdviceRefNoLst().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAdviceRefNoLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region 客人/授權人之間的關係記錄       
        public List<SetAuthCustRelationshipResult> SetAuthCustRelationship(SetAuthCustRelationshipRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetAuthCustRelationshipResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetAuthCustRelationshipResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAuthCustRelationship(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        #region 節目管理
        public List<GetCorpEventLstResult> GetCorpEventLst(GetCorpEventLstRt pRt, ref string pMsg) {
            List<GetCorpEventLstResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetCorpEventLst(pRt.pEventName, pRt.pDateFrom, pRt.pDateTo, pRt.pEventType, pRt.pStatus, pRt.pLangCd, pRt.pPageSize, pRt.pPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCorpEventAgentLstResult> GetCorpEventAgentLst(GetCorpEventAgentLstRt pRt, ref string pMsg) {
            List<GetCorpEventAgentLstResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetCorpEventAgentLst(pRt.pCorpEventRid, pRt.pLangCd, pRt.pPageSize, pRt.pPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCorpEventGuestLstResult> GetCorpEventGuestLst(GetCorpEventGuestLstRt pRt, ref string pMsg) {
            List<GetCorpEventGuestLstResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetCorpEventGuestLst(pRt.pCorpEventRid, pRt.pAgentCodeIn, pRt.pLangCd, pRt.pPageSize, pRt.pPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCorpEventResult> GetCorpEvent(GetCorpEventRt pRt, ref string pMsg) {
            List<GetCorpEventResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetCorpEvent(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetCorpEventResult> SetCorpEvent(SetCorpEventRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetCorpEventResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCorpEventResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCorpEvent(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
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
        public List<GetCorpEventAgentResult> GetCorpEventAgent(GetCorpEventAgentRt pRt, ref string pMsg) {
            List<GetCorpEventAgentResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetCorpEventAgent(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCorpEventGuestResult> GetCorpEventGuest(GetCorpEventGuestRt pRt, ref string pMsg) {
            List<GetCorpEventGuestResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetCorpEventGuest(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetCorpEventAgentResult> SetCorpEventAgent(SetCorpEventAgentRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetCorpEventAgentResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCorpEventAgentResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCorpEventAgent(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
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
        public List<SetCorpEventGuestResult> SetCorpEventGuest(SetCorpEventGuestRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetCorpEventGuestResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCorpEventGuestResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCorpEventGuest(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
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

        public List<GetAgentLstByAngentCodeLstResult> GetAgentLstByAngentCodeLst(GetAgentLstByAngentCodeLstRt pRt, ref string pMsg) {
            List<GetAgentLstByAngentCodeLstResult> list = null;

            try {
                using (var sc = new MarketingDataContext(connectionString)) {
                    sc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    list = sc.GetAgentLstByAngentCodeLst(pRt.pAgentCode, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetAgentLstByAngentCodeLst", e);
            }

            return list;
        }
        public List<SetCorpEventImportResult> SetCorpEventImport(SetCorpEventImportRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCorpEventImportResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCorpEventGuestLstResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCorpEventImport(pXML, pRt.pCorpEventRid, pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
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

        #region "送禮/特批"
        public GetGiftResult GetGift(GetGiftRt pRt, ref string pMsg) {
            GetGiftResult _rtnList = null;
            try {

                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetGift(pRt.pRowID, pRt.pLangCd).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetGift", _ex);
                throw new Exception(_ex.Message);
            }


        }
        public List<GetGiftLstResult> GetGiftLst(GetGiftLstRt pRt, ref string pMsg) {
            List<GetGiftLstResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetGiftLst(pRt.pAgentCodeIn, pRt.pDateFrom, pRt.pDateTo, pRt.pReqCounterRid, pRt.pType, pRt.pDeptCd, pRt.pReasonCd, pRt.pIsReceived, pRt.pStatus, pRt.bLangCd, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public byte[] GetRptGift(GetRptGiftRt pRt, out string pMsg) {
            try {
                using (var dc = new MarketingDataContext(connectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var rltLst = dc.GetRptGift(pRt.pAgentCodeIn, pRt.pDateFrom, pRt.pDateTo, pRt.pReqCounterRid, pRt.pType, pRt.pDeptCd, pRt.pReasonCd, pRt.pIsReceived, pRt.pStatus, pRt.bLangCd).ToArray();
                    string msg = null;
                    var buffer = new GiftReport().Export(rltLst, ref msg);
                    pMsg = msg ?? "OK";
                    return buffer;
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetRptGift", e);
                return null;
            }
        }

        public List<SetGiftResult> SetGift(SetGiftRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetGiftResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetGiftResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetGift(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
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

        #region 喜好選項管理
        public List<GetPreferenceOptionsResult> GetPreferenceOptions(GetPreferenceOptionsRt pRt, ref string pMsg) {
            List<GetPreferenceOptionsResult> _rtnLst = null;

            try {
                using (MarketingDataContext _dc = new MarketingDataContext(rollsMaryConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetPreferenceOptions(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPreferenceOptions", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPreferenceOptionsLstResult> GetPreferenceOptionsLst(GetPreferenceOptionsLstRt pRt, ref string pMsg) {
            List<GetPreferenceOptionsLstResult> _rtnLst = null;

            try {
                using (MarketingDataContext _dc = new MarketingDataContext(rollsMaryConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetPreferenceOptionsLst(pRt.pStatus, pRt.pPreferenceCd, pRt.pLangCd, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPreferenceOptionsLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetPreferenceOptionsResult> SetPreferenceOptions(SetPreferenceOptionsRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetPreferenceOptionsResult> _rtnLst = null;

            try {
                using (MarketingDataContext _dc = new MarketingDataContext(rollsMaryConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _xml = null;
                    string _xmlStr = Transform.ToXML<GetPreferenceOptionsResult>(pRt.pLst).InnerXml;
                    _xml = XElement.Parse(_xmlStr);
                    _rtnLst = _dc.SetPreferenceOptions(_xml, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPreferenceOptions", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region 客戶喜好調查表
        public List<GetAgentPreferenceByRefTableResult> GetAgentPreferenceByRefTable(GetAgentPreferenceByRefTableRt pRt, ref string pMsg) {
            List<GetAgentPreferenceByRefTableResult> _rtnLst = null;

            try {
                using (MarketingDataContext _dc = new MarketingDataContext(rollsMaryConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetAgentPreferenceByRefTable(pRt.pRefTable, pRt.pRefRid).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentPreferenceByRefTable", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentPreferenceResult> GetAgentPreference(GetAgentPreferenceRt pRt, ref string pMsg) {
            List<GetAgentPreferenceResult> _rtnLst = null;

            try {
                using (MarketingDataContext _dc = new MarketingDataContext(rollsMaryConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetAgentPreference(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentPreference", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetAgentPreferenceResult> SetAgentPreference(SetAgentPreferenceRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetAgentPreferenceResult> _rtnLst = null;

            try {
                using (MarketingDataContext _dc = new MarketingDataContext(rollsMaryConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentPreferenceByRefTableResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAgentPreference(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentPreference", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentPersonByAgentCodeInResult> GetAgentPersonByAgentCodeIn(GetAgentPersonByAgentCodeInLstRt pRt, ref string pMsg) {
            List<GetAgentPersonByAgentCodeInResult> _rtnLst = null;

            try {
                using (MarketingDataContext _dc = new MarketingDataContext(rollsMaryConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetAgentPersonByAgentCodeIn(pRt.pAgentCodeIn, pRt.pLang).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentPersonByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region 推廣訊息
        public List<GetPromotionSMSAgentLstResult> GetPromotionSMSAgentLst(GetPromotionSMSAgentLstRt pRt, ref string pMsg) {
            List<GetPromotionSMSAgentLstResult> _rtnLst = null;

            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetPromotionSMSAgentLst(
                        pRt.pManaualAgentCodeIn,
                        pRt.pAgentCodeIn,
                        pRt.pAgentType,
                        pRt.pAccountType,
                        pRt.pDateType,
                        pRt.pFmDatePeriod,
                        pRt.pToDatePeriod,
                        pRt.pDateCycle,
                        pRt.pHasRolling,
                        pRt.pRollingType,
                        pRt.pAvgRollingAmt,
                        pRt.pTotalRollingAmt,
                        pRt.pExcludeExtGrp,
                        pRt.pExcludeLineGrp
                        ).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPromotionSMSAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPromotionSMSAgentByAgentCodeLstResult> GetPromotionSMSAgentByAgentCodeLst(GetPromotionSMSAgentByAgentCodeLstRt pRt, ref string pMsg) {
            List<GetPromotionSMSAgentByAgentCodeLstResult> list = null;

            try {
                using (var sc = new MarketingDataContext(connectionString)) {
                    sc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    list = sc.GetPromotionSMSAgentByAgentCodeLst(pRt.pAgentCode, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetPromotionSMSAgentByAgentCodeLst", e);
            }

            return list;
        }
        #endregion

        #region Document
        public List<SetDocumentResult> CRMSetDocument(SetDocumentRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDocumentResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(crmdocConnectionString)) {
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

        public List<GetDocumentByRowID_MarketingResult> GetCRMDocumentByRowID(GetDocumentByRowIDRt pRt, ref string pMsg) {
            List<GetDocumentByRowID_MarketingResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetDocumentByRowID_Marketing(pRt.pAgentCodeIn, pRt.pRowID, pRt.bPageSize, pRt.bPageNum).ToList();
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

        #region User List
        public List<GetUsers_ByDeptResult> GetUsers_ByDept(GetUsers_ByDeptRt pRt, ref string pMsg) {
            List<GetUsers_ByDeptResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUsers_ByDept(pRt.pDept, pRt.pStatus, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsers_ByDept", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        public List<GetRoomBookingDetailsResult> GetRoomBookingDetails(GetRoomBookingDetailsRt pRt, ref string pMsg) {
            List<GetRoomBookingDetailsResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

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

                    _rtnList = _dc.GetRoomBookingDetails(pRt.pOrderNo, pRt.pFromDt, pRt.pToDt, _debitCounterRidXML, pRt.pHotelRid, pRt.pDebitAgentCodeIn, pRt.pReqAgentCodeIn, pRt.pReqDeptCode,
                        pRt.pFollowUpDeptCode, pRt.pAssBookerTel, pRt.pRoomRid, pRt.pRoomNo, pRt.pGetKeyMethod, pRt.pHasClientGetKey, pRt.pGetKeyPasscode, pRt.pCheckOutDt, pRt.pHotelBookingRID, pRt.pRoomBookingRID,
                        pRt.pTravelPkgRid, pRt.pRefNo, pRt.pCounterRid, pRt.pConfirmationNo, pRt.pIsExtension, pRt.pIsConsigned, pRt.pCallCustomer, pRt.pQuickCollectKey, pRt.pIsCleaning, pRt.pNoteRemark,
                        pRt.pWarmReminderSMS, pRt.pIsConnectedRoom, pRt.pRoomSMSSent, pRt.pSameFloor, pRt.pHasStaffGetKey, _bookingStatusXML, pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("Marketing - GetRoomBookingDetails", _ex);
                throw;
            }
        }

        public GetBookingRoomByBookingRidResult GetBookingRoomByBookingRid(GetBookingRoomByBookingRidRt pRt, ref string pMsg) {
            GetBookingRoomByBookingRidResult _rtnList = new GetBookingRoomByBookingRidResult();
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetBookingRoomByBookingRid(pRt.pBookingRid).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingRoomByBookingRid", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #region 活動代碼
        public List<GetEventCodeListResult> GetEventCodeList(GetEventCodeListRt pRt, ref string pMsg) {
            List<GetEventCodeListResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetEventCodeList(pRt.pStatus, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEventCodeList", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion
    }
}
