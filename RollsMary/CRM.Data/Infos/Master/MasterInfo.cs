using AcsFabric.Data.Helper;
using CRM.Data.DataContext.MasterDataContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.Master;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml;
using System.Xml.Linq;

namespace CRM.Data.Infos.Master {
    public class MasterInfo {
        private string connectionString = CRM.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string crmConnectionString = CRM.Data.Properties.Settings.Default.CRMConnectionString;
        private string crmdocConnectionString = CRM.Data.Properties.Settings.Default.CRM_DocConnectionString;

        #region 部門組別管理       

        public List<GetDepartmentResult> GetDepartment(ref string pMsg) {
            List<GetDepartmentResult> _rtnList = null;
            try {

                using (MasterDataContext _dc = new MasterDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetDepartment().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDepartment", _ex);
                throw new Exception(_ex.Message);
            }


        }


        public List<GetNonTeamMemberListResult> GetNonTeamMemberList(GetNonTeamMemberListRt pRt, ref string pMsg) {
            List<GetNonTeamMemberListResult> _rtnList = null;
            try {

                using (MasterDataContext _dc = new MasterDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetNonTeamMemberList(pRt.pTeamID, pRt.pDeptRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetNonTeamMemberList", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetTeamMemberListResult> GetTeamMemberList(GetTeamMemberListRt pRt, ref string pMsg) {
            List<GetTeamMemberListResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTeamMemberList(pRt.pTeamRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeamMemberList", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<SetTeamResult> SetTeam(SetTeamRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetTeamResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetTeamResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTeam(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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
        public List<SetTeamMemberResult> SetTeamMember(SetTeamMemberRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetTeamMemberResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetTeamMemberResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTeamMember(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        #region 證件簽發地管理


        public List<SetPassportIssuedCountryResult> SetPassportIssuedCountry(SetPassportIssuedCountryRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetPassportIssuedCountryResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetPassportIssuedCountryResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetPassportIssuedCountry(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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

        #region ParentChild               

        public List<SetParentChildResult> SetParentChild(SetParentChildRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetParentChildResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(connectionString)) {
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

        #region 服務計數器     
        public List<GetLookupByLangCdResult> GetLookupByLangCd(GetCounterRt pRt, ref string pMsg) {
            List<GetLookupByLangCdResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetLookupByLangCd("en-GB").ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetLookupByLangCd", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region LookUp
        public List<GetLookUpResult> GetLookUp(GetLookUpRt pRt, ref string pMsg) {
            List<GetLookUpResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetLookUp(pRt.pwType, pRt.pwCode, pRt.pwTitle, pRt.pStatus, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetLookUp", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetLookUpResult> SetLookUp(SetLookUpRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetLookUpResult> _rtnLst = null;
            try {


                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetLookUpResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetLookUp(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetLookUp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetLookupTypeResult> GetLookupType(ref string pMsg) {
            List<GetLookupTypeResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetLookupType().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetLookupTypeResult", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region ExpenseType

        public List<SetExpenseTypeResult> SetExpenseType(SetExpenseTypeRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetExpenseTypeResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetExpenseTypeResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetExpenseType(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetExpenseType", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetExpenseType_MasterResult> GetExpenseType(GetExpenseTypeRt pRt, ref string pMsg) {
            List<GetExpenseType_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetExpenseType_Master(pRt.pwExpenseCategory, pRt.pwCode, pRt.pwName, pRt.pwStatus, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetExpenseType", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region

        public List<GetServiceCounterResult> GetServiceCounter(GetServiceCounterRt pRt, string pwLangCd, ref string pMsg) {
            List<GetServiceCounterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetServiceCounter(pRt.pDefaultHotelCode, pRt.pRegion, pRt.pName, pRt.pStatus, pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetServiceCounter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetServiceCounterResult> SetServiceCounter(SetServiceCounterRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetServiceCounterResult> _rtnLst = null;
            try {
                Int64? id = 0;
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetServiceCounterResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetServiceCounter(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref id, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetServiceCounter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region ServiceCounterContact

        public List<GetServiceCounterContactResult> GetServiceCounterContact(GetServiceCounterContactRt pRt, string pwLangCd, ref string pMsg) {
            List<GetServiceCounterContactResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetServiceCounterContact(pRt.wSeriverCounterRid, pwLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetServiceCounterContact", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<ActionServiceCounterResult> ActionServiceCounter(ActionStrCounterRt pRt, ActionType type, ref long? wServiceCounterRid, ref int? pErrCode, ref string pMsg) {
            List<ActionServiceCounterResult> result = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = ToXMLForStrCounter(pRt.pResult).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    result = _dc.ActionServiceCounter(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref wServiceCounterRid, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionServiceCounter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public static XmlDocument ToXMLForStrCounter(ActionStrCounterSubRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionStrCounterSubRt>(pTransferModel, "ActionStrCounterResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        #endregion

        #region Route
        public List<SetRouteResult> SetRoute(SetRouteRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetRouteResult> _rtnLst = null;
            try {


                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetRouteResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetRoute(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRoute", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoute_MasterResult> GetRoute(GetRouteRt pRt, ref string pMsg) {
            List<GetRoute_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoute_Master(pRt.pwRouteFrom, pRt.pwRouteTo, pRt.pwVehicle, pRt.pwStatus, pRt.pSort, pRt.bPageSize, pRt.bPageNum, pRt.pwLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRoute", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Department Team
        public List<GetDepartmentTeamResult> GetDepartmentTeam(GetDepartmentTeamRt pRt, ref string pMsg) {
            List<GetDepartmentTeamResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetDepartmentTeam(pRt.wCode, pRt.wName, pRt.wDepartment, pRt.wRegion, pRt.wStatus, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDepartmentTeam", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetDepartmentTeamResult> SetDepartmentTeam(SetDepartmentTeamRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetDepartmentTeamResult> _rtnLst = null;
            try {


                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetDepartmentTeamResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetDepartmentTeam(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetDepartmentTeamResult", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion Department Team

        #region TravelAgency
        public List<GetTravelAgencyResult> GetTravelAgency(GetTravelAgencyRt pRt, ref string pMsg) {
            List<GetTravelAgencyResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTravelAgency(pRt.pwCode, pRt.pName, pRt.pStatus, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTravelAgency", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetTravelAgencyResult> SetTravelAgency(SetTravelAgencyRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetTravelAgencyResult> _rtnLst = null;
            try {


                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetTravelAgencyResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTravelAgency(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTravelAgency", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region TicketCollectionPoint

        public List<SetTicketCollectionPointResult> SetTicketCollectionPoint(SetTicketCollectionPointRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetTicketCollectionPointResult> _rtnLst = null;
            try {


                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetTicketCollectionPointResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTicketCollectionPoint(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTicketCollectionPoint", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTicketCollectionPoint_MasterResult> GetTicketCollectionPoint(GetTicketCollectionPointRt pRt, ref string pMsg) {
            List<GetTicketCollectionPoint_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTicketCollectionPoint_Master(pRt.pwCode, pRt.pName, pRt.pStatus, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd, pRt.pBookingType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTicketCollectionPoint", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Person

        public List<SetPersonResult> SetPerson(SetPersonRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetPersonResult> _rtnLst = null;
            try {


                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetPersonResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetPerson(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPerson", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPerson_MasterResult> GetPerson(GetPersonRt pRt, ref string pMsg) {
            List<GetPerson_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPerson_Master(pRt.pAgentCodeIn, pRt.pCName, pRt.pRole, pRt.pStatus, pRt.bPageSize, pRt.bPageNum, pRt.pLangCd, pRt.pwIsCompanyAgentCode, pRt.pwAgentCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPerson", _ex);
                throw new Exception(_ex.Message);
            }
        }


        #endregion

        #region PersonTravelDoc

        public List<SetPersonTravelDocResult> SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetPersonTravelDocResult> _rtnLst = null;
            try {


                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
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

        #region ExpenseSubtype

        public List<SetExpenseSubtypeResult> SetExpenseSubtype(SetExpenseSubtypeRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetExpenseSubtypeResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetExpenseSubtypeResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetExpenseSubtype(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetExpenseSubtype", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetExpenseSubtype_MasterResult> GetExpenseSubtype(GetExpenseSubtypeRt pRt, ref string pMsg) {
            List<GetExpenseSubtype_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetExpenseSubtype_Master(pRt.pwExpenseTypeId, pRt.pwCode, pRt.pwName, pRt.pwStatus, pRt.pSort, pRt.pLangcd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetExpenseSubtype", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region RouteTicket
        public List<GetRouteTicketResult> GetRouteTicket(GetRouteTicketRt pRt, ref string pMsg) {
            List<GetRouteTicketResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRouteTicket(pRt.pwRouteId.ToString(), pRt.pwTicketType, pRt.pwStatus, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRouteTicket", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetRouteTicketResult> SetRouteTicket(SetRouteTicketRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetRouteTicketResult> _rtnLst = null;
            try {


                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetRouteTicketResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetRouteTicket(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRouteTicket", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Airport
        public List<GetAirportResult> GetAirport(GetAirportRt pRt, ref string pMsg) {
            List<GetAirportResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAirport(pRt.pCode, pRt.pCName, pRt.pEName, pRt.pCity, pRt.pStatus, pRt.pLangcd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAirport", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetAirportResult> SetAirport(SetAirportRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetAirportResult> _rtnLst = null;
            try {


                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetAirportResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAirport(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAirport", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        private static void Set_SubAttribute<T>(List<T> pList, string pElementName, XmlDocument _xdoc, XmlNode _rootNode) where T : class {
            T _t = (T)Activator.CreateInstance(typeof(T));
            var _tp = from ps in _t.GetType().GetProperties()
                      where ps.CanWrite
                      select ps;

            foreach (var _rec in pList) {
                XmlNode _recNode = _xdoc.CreateElement(pElementName);
                foreach (var _fld in _tp) {
                    if (_fld.GetValue(_rec, null) != null) {

                        if (_fld.GetValue(_rec, null) is SetServiceCounterContactResult) {
                            Set_SubAttribute((SetServiceCounterContactResult)_fld.GetValue(_rec, null), "pServiceCounterContactResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetAllotmentHotelDtlResult) {
                            Set_SubAttribute((SetAllotmentHotelDtlResult)_fld.GetValue(_rec, null), "SetAllotmentHotelDtlResult", _xdoc, _rootNode);
                        } else {
                            _recNode.Attributes.Append(Get_Attribute(_xdoc, _rec, _fld));
                        }
                    }
                }
                _rootNode.AppendChild(_recNode);
            }
        }

        private static void Set_SubAttribute<T>(T _rec, string pElementName, XmlDocument _xdoc, XmlNode _rootNode) where T : class {
            T _t = (T)Activator.CreateInstance(typeof(T));
            var _tp = from ps in _t.GetType().GetProperties()
                      where ps.CanWrite
                      select ps;

            XmlNode _recNode = _xdoc.CreateElement(pElementName);

            foreach (var _fld in _tp) {
                if (_fld.GetValue(_rec, null) != null) {

                    // Model in TransferModel
                    if (_fld.GetValue(_rec, null) is SetServiceCounterResult) {
                        Set_SubAttribute((SetServiceCounterResult)_fld.GetValue(_rec, null), "SetServiceCounterResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetServiceCounterContactResult>) {
                        Set_SubAttribute((List<SetServiceCounterContactResult>)_fld.GetValue(_rec, null), "SetServiceCounterContactResult", _xdoc, _rootNode);
                    }
                    if (_fld.GetValue(_rec, null) is SetClientInfoResult) {
                        Set_SubAttribute((SetClientInfoResult)_fld.GetValue(_rec, null), "SetClientInfoResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetClientTravelDocInfoResult>) {
                        Set_SubAttribute((List<SetClientTravelDocInfoResult>)_fld.GetValue(_rec, null), "SetClientTravelDocInfoResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetPersonMemberCardResult>) {
                        Set_SubAttribute((List<SetPersonMemberCardResult>)_fld.GetValue(_rec, null), "SetPersonMemberCardResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetPersonPreferenceResult>) {
                        Set_SubAttribute((List<SetPersonPreferenceResult>)_fld.GetValue(_rec, null), "SetPersonPreferenceResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetPersonRelationshipResult>) {
                        Set_SubAttribute((List<SetPersonRelationshipResult>)_fld.GetValue(_rec, null), "SetPersonRelationshipResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetRoomAllotmentResult) {
                        Set_SubAttribute((SetRoomAllotmentResult)_fld.GetValue(_rec, null), "SetRoomAllotmentResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetServiceCounterAllotmentResult>) {
                        Set_SubAttribute((List<SetServiceCounterAllotmentResult>)_fld.GetValue(_rec, null), "SetServiceCounterAllotmentResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetAllotmentHotelResult) {
                        Set_SubAttribute((SetAllotmentHotelResult)_fld.GetValue(_rec, null), "SetAllotmentHotelResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetAllotmentHotelDtlResult>) {
                        Set_SubAttribute((List<SetAllotmentHotelDtlResult>)_fld.GetValue(_rec, null), "SetAllotmentHotelDtlResult", _xdoc, _rootNode);
                    } else
                        _recNode.Attributes.Append(Get_Attribute(_xdoc, _rec, _fld));

                }
            }
            _rootNode.AppendChild(_recNode);

        }

        private static XmlAttribute Get_Attribute(XmlDocument _xdoc, object _rec, System.Reflection.PropertyInfo _fld) {
            XmlAttribute _attribute = _xdoc.CreateAttribute(_fld.Name);

            if (_fld.GetValue(_rec, null) is DateTime)
                _attribute.Value = ((DateTime)_fld.GetValue(_rec, null)).ToString(ConstantString.STR_DATETIME_LONG);
            else if (_fld.GetValue(_rec, null) is Byte[])
                _attribute.Value = (_fld.GetValue(_rec, null) as Byte[] == null) ? null : Convert.ToBase64String(_fld.GetValue(_rec, null) as Byte[]);
            else
                _attribute.Value = _fld.GetValue(_rec, null).ToString();

            return _attribute;
        }

        #region ActionClientSettings
        public List<ActionClientSettingsResult> ActionClientSettings(ActionClientSettingRt pRt, ActionType type, long? pPersonRid, ref long? personRowID, ref int? pErrCode, ref string pMsg) {
            List<ActionClientSettingsResult> result = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = ToXMLForClientSettings(pRt.pResult).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    result = _dc.ActionClientSettings(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, pPersonRid, ref personRowID, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionClientSettings", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public static XmlDocument ToXMLForClientSettings(ActionClientSettingSubRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionClientSettingSubRt>(pTransferModel, "ActionClientSettingResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }
        #endregion

        #region Show Ticket Setting


        public List<SetShowDetailsResult> SetShowDetails(SetShowDetailsRt pRt, ActionType type, ref int? pErrCode, ref string pMsg, ref long? showId) {
            List<SetShowDetailsResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetShowDetailsResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetShowDetails(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref showId, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetShowDetails", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetShowTicketPriceResult> SetShowTicketPrice(SetShowTicketPriceRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetShowTicketPriceResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetShowTicketPriceResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetShowTicketPrice(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";

                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetShowTicketPrice", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetShow_MasterResult> GetShow(GetShowRt pRt, ref string pMsg) {
            List<GetShow_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShow_Master(pRt.pName, pRt.pVenue, pRt.pStartDate, pRt.pEndDate, pRt.pIsFullDay, pRt.pContent, pRt.pStatus, pRt.pSort, pRt.bPageSize, pRt.bPageNum, pRt.pLangcd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetShow", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Spa Settings

        public List<GetSpaDetailResult> GetSpaDetail(GetSpaDetailRt pRt, ref string pMsg) {
            List<GetSpaDetailResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    XElement _hotelRidXML = null;
                    if (pRt.pHotelRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pHotelRidXML).InnerXml;
                        _hotelRidXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetSpaDetail(pRt.pName, _hotelRidXML, pRt.pwStatus, pRt.pwLangcd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpaDetail", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetSpaDetailResult> SetSpaDetail(SetSpaDetailRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetSpaDetailResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetSpaDetailResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetSpaDetail(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSpaDetail", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region Shift Details
        public List<GetShiftDetails_MasterResult> GetShiftDetails(GetShiftDetailsRt pRt, ref string pMsg) {
            List<GetShiftDetails_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShiftDetails_Master(pRt.pStatus, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetShiftDetails_Master", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetShiftDetailsResult> SetShiftDetails(SetShiftDetailsRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetShiftDetailsResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetShiftDetailsResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetShiftDetails(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetShiftDetails", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region TaskSheetType
        public List<GetTaskSheetTypeLstResult> GetTaskSheetTypeLst(GetTaskSheetTypeLstRt pRt, ref string pMsg) {
            List<GetTaskSheetTypeLstResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTaskSheetTypeLst(pRt.pDepartmentCode, pRt.pParentCode, pRt.pStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTaskSheetTypeLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetTaskSheetTypeResult> GetTaskSheetType(GetTaskSheetTypeRt pRt, ref string pMsg) {
            List<GetTaskSheetTypeResult> _rtn = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetTaskSheetType(pRt.pDepartmentCode, pRt.pCode).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTaskSheetType", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetTaskSheetTypeResult> SetTaskSheetType(SetTaskSheetTypeRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetTaskSheetTypeResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetTaskSheetTypeResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTaskSheetType(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTaskSheetType", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Shift Handover
        public List<GetShiftHandoverResult> GetShiftHandover(GetShiftHandoverRt pRt, ref string pMsg) {
            List<GetShiftHandoverResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    XElement _counterRidXML = null;
                    if (pRt.pCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pCounterRidXML).InnerXml;
                        _counterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _statusXML = null;
                    if (pRt.pStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pStatusXML).InnerXml;
                        _statusXML = XElement.Parse(_pXMLStr);
                    }


                    _rtnList = _dc.GetShiftHandover(pRt.pFromShiftDt, pRt.pToShiftDt, pRt.pDepartment, pRt.pShiftRid, _counterRidXML, _statusXML, pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetShiftHandover", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetShiftPeriodByDepartmentResult> GetShiftPeriodByDepartment(GetShiftPeriodByDepartmentRt pRt, ref string pMsg) {
            List<GetShiftPeriodByDepartmentResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShiftPeriodByDepartment(pRt.pwDepartment).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetShiftPeriodByDepartment", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetShiftHandoverDetailsResult> SetShiftHandoverDetails(SetShiftHandoverDetailsRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetShiftHandoverDetailsResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetShiftHandoverDetailsResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetShiftHandoverDetails(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetShiftHandoverDetails", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Restaurant

        public List<SetRestaurantSettingResult> SetRestaurantSetting(SetRestaurantSettingRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg) {
            List<SetRestaurantSettingResult> _result = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetRestaurantSettingResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _result = _dc.SetRestaurantSetting(pXML, Utils.ParseActionType(pType), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRestaurantSetting", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region Hotel

        public List<ActionAllotmentHotelResult> ActionAllotmentHotel(ActionAllotmentHotelRt pRt, ActionType type, ref int? pErrCode, ref string pMsg, ref long? pAllotmentHotelRid) {
            List<ActionAllotmentHotelResult> result = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = ToXMLForAllotmentHotel(pRt.pResult).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    result = _dc.ActionAllotmentHotel(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pAllotmentHotelRid, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionAllotmentHotel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetHotelResult> SetHotel(SetHotelRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetHotelResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetHotelResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetHotel(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetHotel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetHotelRoomResult> SetHotelRoom(SetHotelRoomRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetHotelRoomResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetHotelRoomResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetHotelRoom(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetHotelRoom", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetHotelRoomPricingResult> SetHotelRoomPricing(SetHotelRoomPricingRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetHotelRoomPricingResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetHotelRoomPricingResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetHotelRoomPricing(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetHotelRoomPricing", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetHotelRoomPricingResult> GetHotelRoomPricing(GetHotelRoomPricingRt pRt, ref string pMsg) {
            List<GetHotelRoomPricingResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHotelRoomPricing(pRt.pHotelRid, pRt.pHotelRoomRid, pRt.pIsSpecialDate, pRt.pCurrCode, pRt.pStartDate, pRt.pEndDate, pRt.pwStatus, pRt.pCrtDt, pRt.pSort, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelRoomPricing", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetHotelRoom_MasterResult> GetHotelRoom(GetHotelRoomRt pRt, ref string pMsg) {
            List<GetHotelRoom_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHotelRoom_Master(pRt.pHotelName, pRt.pHotelEName, pRt.pCode, pRt.pName, pRt.pStatus, pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelRoom", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetHotel_MasterResult> GetHotel(GetHotelRt pRt, ref string pMsg) {
            List<GetHotel_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHotel_Master(pRt.pName, pRt.pEName, pRt.pRegion, pRt.pDistrictCd, pRt.pIsBase, pRt.pCode, pRt.pCurrCode, pRt.pStatus,
                                                   pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion
        #region ActionRoomAllotment

        public List<ActionRoomAllotmentResult> ActionRoomAllotment(ActionRoomAllotRt pRt, ActionType type, ref long? pRoomAllotmentNameRid, ref int? pErrCode, ref string pMsg) {
            List<ActionRoomAllotmentResult> result = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = null;
                    string _pXMLStr = ToXML(pRt.pResult).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    result = _dc.ActionRoomAllotment(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, ref pRoomAllotmentNameRid, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return result;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("ActionRoomAllotment", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public static XmlDocument ToXML(ActionRoomAllotSubRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionRoomAllotSubRt>(pTransferModel, "ActionRoomAllotResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        public List<GetRoomAllotment_MasterResult> GetRoomAllotment(GetRoomAllotmentRt pRt, ref string pMsg) {
            List<GetRoomAllotment_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoomAllotment_Master(pRt.pName, pRt.pCode, pRt.pStatus, pRt.pwServiceCounterRid, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum, pRt.pwHotelRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRoomAllotment", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        public List<GetAllotmentHotelDtlResult> GetAllotmentHotelDtl(GetAllotmentHotelDtlRt pRt, ref string pMsg) {
            List<GetAllotmentHotelDtlResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAllotmentHotelDtl(pRt.pwAllotmentHotelRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAllotmentHotelDtlResult", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region RoomAllotmentQuantity
        public List<GetAllotmentHotelResult> GetAllotmentHotel(GetAllotmentHotelRt pRt, ref string pMsg) {
            List<GetAllotmentHotelResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    XElement _counterRidXML = null;
                    if (pRt.pCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pCounterRidXML).InnerXml;
                        _counterRidXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetAllotmentHotel(pRt.pHotelRid, pRt.pRoomRid, pRt.pAllotmentGroupRid, _counterRidXML, pRt.pIsSpecialDate, pRt.pStartDate, pRt.pStatus, pRt.pSort, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAllotmentHotelResult", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        public static XmlDocument ToXMLForAllotmentHotel(ActionAllotmentHotelSubRt pTransferModel) {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement("DataSet");
            _xdoc.AppendChild(_rootNode);
            try {
                Set_SubAttribute<ActionAllotmentHotelSubRt>(pTransferModel, "ActionAllotmentHotelResult", _xdoc, _rootNode);
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }


        #region Show Ticket Setting

        public List<GetShowTicketPriceByShowIDResult> GetShowTicketPriceByShowID(GetShowTicketPriceByShowIDRt pRt, ref string pMsg) {
            List<GetShowTicketPriceByShowIDResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShowTicketPriceByShowID(pRt.pWShowID, pRt.pwLangcd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetShowTicketPriceByShowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region PersonMemberCard      

        public List<GetPersonMemberCardResult> GetPersonMemberCard(GetPersonMemberCardRt pRt, ref string pMsg) {
            List<GetPersonMemberCardResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPersonMemberCard(pRt.pwStatus, pRt.pwPersonId, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPersonRelationship", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region PersonPreference      
        public List<GetPersonPreferenceResult> GetPersonPreference(GetPersonPreferenceRt pRt, ref string pMsg) {
            List<GetPersonPreferenceResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPersonPreference(pRt.pwPerferenceSubType, pRt.pwPerferenceType, pRt.pwPersonId, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPersonRelationship", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region PersonRelationship      

        public List<GetPersonRelationshipResult> GetPersonRelationship(GetPersonRelationshipRt pRt, ref string pMsg) {
            List<GetPersonRelationshipResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPersonRelationship(pRt.pwRelationType, pRt.pwPersonId, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPersonRelationship", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region Preference

        #region PreferanceType        
        public List<GetPreferenceTypeResult> GetPreferenceType(GetPreferenceTypeRt pRt, ref string pMsg) {
            List<GetPreferenceTypeResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPreferenceType(pRt.pwStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPreferenceType", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region PreferanceSubType        
        public List<GetPreferenceSubtypeResult> GetPreferenceSubtype(GetPreferenceSubtypeRt pRt, ref string pMsg) {
            List<GetPreferenceSubtypeResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPreferenceSubtype(pRt.pwStatus, pRt.bLangCd, pRt.pwPreferenceTypeId, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPreferenceSubtype", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #endregion

        #region RoomAllotmentServiceCounter

        public List<GetRoomAllotmentServiceCounterResult> GetRoomAllotmentServiceCounter(GetRoomAllotmentServiceCounterRt pRt, ref string pMsg) {
            List<GetRoomAllotmentServiceCounterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoomAllotmentServiceCounter(pRt.pRoomAllotmentNameRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRoomAllotmentServiceCounter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region Event Code
        public List<GetEventCodeResult> GetEventCode(GetEventCodeRt pRt, ref string pMsg) {
            List<GetEventCodeResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetEventCode(pRt.pEventCode, pRt.pCName, pRt.pRegion, pRt.pStartDt, pRt.pStatus, pRt.pwLangcd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEventCode", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetEventCodeResult> SetEventCode(SetEventCodeRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetEventCodeResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetEventCodeResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetEventCode(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetEventCode", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Work Log
        public List<GetTaskSheetLstResult> GetTaskSheetLst(GetWorkLogRt pRt, out string msg) {
            List<GetTaskSheetLstResult> resultList = null;
            try {
                using (MasterDataContext dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    XElement _counterRidXML = null;
                    if (pRt.pCounterRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pCounterRidXML).InnerXml;
                        _counterRidXML = XElement.Parse(_pXMLStr);
                    }

                    XElement _taskSheetStatusXML = null;
                    if (pRt.pTaskSheetStatusXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pTaskSheetStatusXML).InnerXml;
                        _taskSheetStatusXML = XElement.Parse(_pXMLStr);
                    }

                    resultList = dc.GetTaskSheetLst(pRt.pDeptCd, _counterRidXML, pRt.pRelatedAgentCodeIn, pRt.pFromDate, pRt.pToDate, _taskSheetStatusXML,
                                                    pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                    msg = "OK";
                }
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetTaskSheetLst", e);
                msg = e.Message;
            }

            return resultList;
        }

        public byte[] GetRptTaskSheet(GetRptTaskSheetRt pRt, out string pMsg) {
            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var rltLst = dc.GetRptTaskSheet(pRt.pAgentCodeIn, pRt.pDeptCd, pRt.pCounterRid, pRt.pFromDate, pRt.pToDate, pRt.pTaskSheetStatus, pRt.pLangCd).ToArray();
                    string msg = null;
                    var buffer = new TaskSheetReport().Export(rltLst, ref msg);
                    pMsg = msg ?? "OK";
                    return buffer;
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetRptTaskSheet", e);
                return null;
            }
        }
        #endregion

        #region GetPersonAuthByAgentCodeIn
        public List<GetPersonAuthByAgentCodeInResult> GetPersonAuthByAgentCodeIn(GetPersonAuthByAgentCodeInRt pRt, ref string pMsg) {
            List<GetPersonAuthByAgentCodeInResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPersonAuthByAgentCodeIn(pRt.pAgentCodeIn, pRt.pCName, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPersonAuthByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPersonAuth_MasterResult> GetPersonAuth(GetPersonRt pRt, out string msg) {
            List<GetPersonAuth_MasterResult> resultList = null;
            try {
                using (MasterDataContext dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    resultList = dc.GetPersonAuth_Master(pRt.pAgentCodeIn, pRt.pCName, pRt.pEName, pRt.pEnglishPinyin, pRt.pIDNo, pRt.pRole, pRt.pStatus, pRt.pSort, pRt.pLangCd, pRt.bPageNum, pRt.bPageSize).ToList();

                    msg = "OK";
                }
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetPersonAuth", e);
                msg = e.Message;
            }

            return resultList;
        }

        #endregion

        #region CounterLog
        public List<GetCounterLogSheetResult> GetCounterLogSheet(GetServiceCounterLogLstRt pRt, string pwLangCd, ref string pMsg) {
            List<GetCounterLogSheetResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCounterLogSheet(pRt.pCounterName, pRt.pDate, pwLangCd, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCounterLogSheet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCounterLogLstResult> GetCounterLogLst(GetServiceCounterLogDtRt pRt, string pwLangCd, ref string pMsg) {
            List<GetCounterLogLstResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCounterLogLst(pRt.wCounterRid, pRt.pDate, pwLangCd, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetServiceCounterLogDt", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCounterLogResult> SetCounterLog(SetCounterLogRt pRt, ActionType type, ref int? errorCode, ref string msg) {
            List<SetCounterLogResult> list = null;

            try {
                using (MasterDataContext dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string xmlStr = Transform.ToXML(pRt.pLst).InnerXml;
                    XElement xml = XElement.Parse(xmlStr, LoadOptions.PreserveWhitespace);
                    list = dc.SetCounterLog(xml, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref errorCode, ref msg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(msg, errorCode)) {
                    msg = "OK";
                }
                return list;
            } catch (Exception _ex) {
                msg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCounterLog", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Get Agent/Auth List

        //public List<DataContext.OtherDataContext.CRM_GetAgentAuthList_ByAgentCodeResult> CRM_GetAgentAuthList_ByAgentCode(CRM_GetAgentAuthList_ByAgentCodeRt pRt, ref string pMsg) {
        //    List<DataContext.OtherDataContext.CRM_GetAgentAuthList_ByAgentCodeResult> _rtnList = null;
        //    try {

        //        using (DataContext.OtherDataContext.OtherDataContext _dc = new DataContext.OtherDataContext.OtherDataContext(connectionString)) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
        //            _rtnList = _dc.CRM_GetAgentAuthList_ByAgentCode(pRt.pAgentCode, pRt.bLangCd).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    } catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("CRM_GetAgentAuthList_ByAgentCodeResult", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        public List<GetAgentAuthList_ByAgentCodeInForPassenger_MasterResult> GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt, ref string pMsg) {
            List<GetAgentAuthList_ByAgentCodeInForPassenger_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetAgentAuthList_ByAgentCodeInForPassenger_Master(pRt.pAgentCodeIn, pRt.pwType, pRt.pwStatus, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthList_ByAgentCodeInForPassenger", _ex);
                throw new Exception(_ex.Message);
            }
        }


        #endregion
        #region GetPersonTravelDoc
        public List<GetPersonTravelDoc_MasterResult> GetPersonTravelDoc(GetPersonTravelDocRt pRt, ref string pMsg) {
            List<GetPersonTravelDoc_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPersonTravelDoc_Master(pRt.pCName, pRt.pIDType, pRt.pIDNo, pRt.pStatus, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPersonTravelDoc", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Document
        public List<SetDocumentResult> CRMSetDocument(SetDocumentRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDocumentResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmdocConnectionString)) {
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

        public List<GetDocumentByRowID_MasterResult> GetCRMDocumentByRowID(GetDocumentByRowIDRt pRt, ref string pMsg) {
            List<GetDocumentByRowID_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmdocConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetDocumentByRowID_Master(pRt.pAgentCodeIn, pRt.pRowID, pRt.bPageSize, pRt.bPageNum).ToList();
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

        #region RestaurantInfosetting

        public List<GetRestaurantSettings_MasterResult> GetRestaurantSettings(GetRestaurantSettingsRt pRt, ref string pMsg) {
            List<GetRestaurantSettings_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    XElement _hotelRidXML = null;
                    if (pRt.pHotelRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pHotelRidXML).InnerXml;
                        _hotelRidXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetRestaurantSettings_Master(pRt.pRegion, pRt.pName, _hotelRidXML, pRt.pStatus, pRt.pLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRestaurantSettings", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRestaurantSettingByName_MasterResult> GetRestaurantSettingByName(GetRestaurantSettingByNameRt pRt, ref string pMsg) {
            List<GetRestaurantSettingByName_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRestaurantSettingByName_Master(pRt.pRestaurantName, pRt.pRowId, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRestaurantSettingByName", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region 消費券記錄管理

        public List<GetVoucher_MasterResult> GetVoucher(GetVoucherRt pRt, ref string pMsg) {
            List<GetVoucher_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVoucher_Master(pRt.pCounterRID, pRt.pCorpordateRID, pRt.pVoucherRefNo, pRt.pVoucherType, pRt.pStatus, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd, pRt.pFromVoucherRefNo, pRt.pToVoucherRefNo, pRt.pSort).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVoucher", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetVoucherResult> SetVoucher(SetVoucherRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetVoucherResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetVoucherResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetVoucher(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetVoucher", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region RollsMary Company Line Group

        public List<GetCompanyLineGrp_MasterResult> GetCmpyLineGrp(ref string pMsg) {
            List<GetCompanyLineGrp_MasterResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetCompanyLineGrp_Master().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCmpyLineGrp", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Booking
        public List<GetComplaint_MasterResult> GetComplaint(GetComplaintRt pRt, ref string pMsg) {
            List<GetComplaint_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetComplaint_Master(pRt.pRowID).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetComplaint", e);
            }

            return list;
        }

        public List<GetRoomBookingRefNoByRidResult> GetRoomBookingRefNoByRid(GetRoomBookingRefNoByRidRt pRt, ref string pMsg) {
            List<GetRoomBookingRefNoByRidResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRoomBookingRefNoByRid(pRt.pBookingRid, pRt.pBookingRoomRid).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetRoomBookingRefNoByRid", e);
            }

            return list;
        }

        public List<GetBookingVisa_MasterResult> GetBookingVisa(GetBookingVisaRt pRt, ref string pMsg) {
            List<GetBookingVisa_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetBookingVisa_Master(pRt.pBookingStatus, pRt.pwLangCd, pRt.pBookingRid, pRt.pwTravelPackageRid, pRt.pwTravelPackageStatus).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GeteBookingVisa", e);
            }

            return list;
        }

        public List<GetBookingTravelPackage_MasterResult> GetBookingTravelPackage(GetBookingTravelPackageRt pRt, ref string pMsg) {
            List<GetBookingTravelPackage_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetBookingTravelPackage_Master(pRt.pwBookingId, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetBookingTravelPackage", e);
            }

            return list;
        }

        public List<GetBookingTourGuide_MasterResult> GetBookingTourGuide(GetBookingTourGuideRt pRt, ref string pMsg) {
            List<GetBookingTourGuide_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetBookingTourGuide_Master(pRt.pBookingRid, pRt.pTravelPackageRid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetBookingTour", e);
            }


            return list;
        }

        public List<GetBookingShowTicket_MasterResult> GetBookingShowTicket(GetShowTicketBookingLstRt pRt, ref string pMsg) {
            List<GetBookingShowTicket_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetBookingShowTicket_Master(pRt.bLangCd, pRt.pBookingRefRid, pRt.pTravelPkgRid).ToList();
                }
                pMsg = "OK";

            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetBookingShowTicket", e);
            }

            return list;
        }

        public List<GetBookingRestaurant_MasterResult> GetBookingRestaurant(GetBookingRestaurantRt pRt, ref string pMsg) {
            List<GetBookingRestaurant_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetBookingRestaurant_Master(pRt.pBookingStatus, pRt.bLangCd, pRt.pTravelPackageRid, pRt.pTravelPackageStatus, pRt.pBookingRid).ToList();
                }
                pMsg = "OK";

            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GeBookingtRestaurant", e);
            }

            return list;
        }

        public List<GetBookingPrivatePlane_MasterResult> GetBookingPrivatePlane(GetBookingPrivatePlaneRt pRt, ref string pMsg) {
            List<GetBookingPrivatePlane_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetBookingPrivatePlane_Master(pRt.pLangCd, pRt.pBookingRid, pRt.pTravelPackageRid, pRt.pBookingPrivatePlaneRid).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetBookingPrivatePlane", e);
            }

            return list;
        }

        public List<GetBookingPickUp_MasterResult> GetBookingPickUp(GetBookingPickUpRt pRt, ref string pMsg) {
            List<GetBookingPickUp_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetBookingPickUp_Master(pRt.pBookingRid, pRt.pTravelPackageRid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetBookingPickUp", e);
            }

            return list;
        }

        public List<GetBookingLeading_MasterResult> GetBookingLeading(GetBookingLeadingRt pRt, ref string pMsg) {
            List<GetBookingLeading_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetBookingLeading_Master(pRt.pBookingRid, pRt.pTravelPackageRid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetBookingLeadings", e);
            }

            return list;
        }

        public List<GetBookingHotelByBookingRid_MasterResult> GetBookingHotelByBookingRid(GetBookingHotelByBookingRidRt pRt, ref string pMsg) {
            List<GetBookingHotelByBookingRid_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetBookingHotelByBookingRid_Master(pRt.pBookingRid, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetBookingHotelByBookingRid", e);
            }

            return list;
        }

        public List<GetBookingHeli_MasterResult> GetBookingHeli(GetBookingHeliRt pRt, ref string pMsg) {
            List<GetBookingHeli_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetBookingHeli_Master(pRt.pBookingRefRid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetBookingHeli", e);
            }

            return list;
        }

        public List<GetBookingFerry_MasterResult> GetBookingFerry(GetBookingFerryRt pRt, ref string pMsg) {
            List<GetBookingFerry_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetBookingFerry_Master(pRt.pBookingRefRid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetBookingFerry", e);
            }

            return list;
        }

        public List<GetCheckInService_MasterResult> GetCheckInService(GetCheckInServiceRt pRt, ref string pMsg) {
            List<GetCheckInService_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetCheckInService_Master(pRt.pBookingRid, pRt.bLangCd, pRt.pPackageId).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetCheckInService", e);
            }

            return list;
        }

        public List<GetAdditionalExpense_MasterResult> GetAdditionalExpense(GetAdditionalExpenseRt pRt, ref string pMsg) {
            List<GetAdditionalExpense_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetAdditionalExpense_Master(pRt.pwBookingId, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetAdditionalExpensesResult", e);
            }

            return list;
        }

        public List<GetAdditionalExpensesByRowId_MasterResult> GetAdditionalExpensesByRowId(GetAdditionalExpensesByRowIdRt pRt, ref string pMsg) {
            List<GetAdditionalExpensesByRowId_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetAdditionalExpensesByRowId_Master(pRt.pRowId, pRt.pLangcd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetAdditionalExpensesByRowId", e);
            }

            return list;
        }

        public List<GetBooking_MasterResult> GetBooking(GetBookingRt pRt, ref string pMsg) {
            List<GetBooking_MasterResult> list = null;

            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetBooking_Master(pRt.pBookingId).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetBooking", e);
            }

            return list;
        }
        #endregion

        #region edit serverCounter status for ecounterLog
        public List<SetServiceCounterLogResult> SetServerCounterLog(SetServiceCounterLogRt pRt, ActionType type, ref int? errorCode, ref string msg) {
            List<SetServiceCounterLogResult> list = new List<SetServiceCounterLogResult>();

            try {
                using (MasterDataContext dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string xmlStr = Transform.ToXML<SetServiceCounterLogResult>(pRt.pLst).InnerXml;
                    XElement xml = XElement.Parse(xmlStr, LoadOptions.PreserveWhitespace);
                    dc.SetServiceCounterLog(xml, pRt.bMainCompNo, Utils.ParseActionType(type), string.Empty, 'Y', ref errorCode, ref msg);
                }
                if (AcsUtils.IsOutputMessageOK(msg, errorCode)) {
                    msg = "OK";
                }
                return list;
            } catch (Exception _ex) {
                msg = _ex.Message;
                AcsUtils.WriteEvtLog("SetServerCounterLog", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Hotel Booking Request
        public List<GetHotelBookingRequest_MasterResult> GetHotelBookingRequest(GetHotelBookingRequestRt pRt, ref string pMsg) {
            List<GetHotelBookingRequest_MasterResult> _rtnList = null;
            try {
                using (var _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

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

                    _rtnList = _dc.GetHotelBookingRequest_Master(pRt.pCrtDt, _reqCounterRidXML, pRt.pReqAgentCodeIn, pRt.pRegion, pRt.pIsRejected, pRt.pHotelRequest, pRt.pHotelRequestRid, pRt.pNumberOfRoom, pRt.pStartDate,
                                                          pRt.pCounterRid, pRt.pIsAgentHotel, _statusXML, pRt.pSort, pRt.bPageSize, pRt.pTaskType, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelBookingRequest", _ex);
                throw;
            }
        }

        public List<GetHotelRequestDtlByRidResult> GetHotelRequestDtlByRid(GetHotelRequestDtlByRidRt pRt, ref string pMsg) {
            List<GetHotelRequestDtlByRidResult> list = null;
            try {
                using (var dc = new MasterDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetHotelRequestDtlByRid(pRt.pRowId).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("MasterInfo.GetHotelRequestDtl", e);
            }

            return list;
        }
        #endregion
        #region TravelPackageType
        public List<GetTravelPackageTypeResult> GetTravelPackageType(GetTravelPackageTypeRt pRt, ref string pMsg) {
            List<GetTravelPackageTypeResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTravelPackageType(pRt.pCode, pRt.pName, pRt.pStatus, pRt.pLangcd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTravelPackage", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetTravelPackageTypeResult> SetTravelPackageType(SetTravelPackageTypeRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetTravelPackageTypeResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetTravelPackageTypeResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetTravelPackageType(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTravelPackageType", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion
        #region Event
        public List<GetEventLstResult> GetEventLst(GetEventLstRt pRt, ref string pMsg) {
            List<GetEventLstResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetEventLst(pRt.pName, pRt.pCode, pRt.pStartDate, pRt.pEndDate, pRt.pStatus, pRt.bLangCd, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEventLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetEventResult> GetEvent(GetEventRt pRt, ref string pMsg) {
            List<GetEventResult> _rtnList = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetEvent(pRt.pRowID, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEvent", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetEventResult> SetEvent(SetEventRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetEventResult> _rtnLst = null;
            try {
                using (MasterDataContext _dc = new MasterDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetEventResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetEvent(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, 'N', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetEvent", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion
    }
}
