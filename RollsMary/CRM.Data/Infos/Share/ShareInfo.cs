using AcsFabric.Data.Helper;
using CRM.Data.DataContext.ShareContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.Share;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace CRM.Data.Infos.Share {
    public class ShareInfo {
        private string crmConnectionString = CRM.Data.Properties.Settings.Default.CRMConnectionString;
        private string connectionString = CRM.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string crmdocConnectionString = CRM.Data.Properties.Settings.Default.CRM_DocConnectionString;

        #region Uc Task Sheet 工作日誌 
        public List<GetTaskSheetLst_BaseResult> GetTaskSheetLst_Base(GetTaskSheetLst_Base_ShareRt pRt, ref string pMsg) {
            List<GetTaskSheetLst_BaseResult> _rtnLst = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetTaskSheetLst_Base(pRt.bMainCompNo, pRt.pRelatedType, pRt.pRelatedRid, pRt.pStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTaskSheetLst_Base", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public GetTaskSheetResult GetTaskSheet(GetTaskSheet_ShareRt pRt, ref string pMsg) {
            GetTaskSheetResult _rtn = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetTaskSheet(pRt.pRowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTaskSheet", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetTaskSheetTypeLst_ShareResult> GetTaskSheetTypeLst(GetTaskSheetTypeLst_ShareRt pRt, ref string pMsg) {
            List<GetTaskSheetTypeLst_ShareResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTaskSheetTypeLst_Share(pRt.pDepartmentCode, pRt.pParentCode, pRt.pStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTaskSheetTypeLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetTaskSheetResult> SetTaskSheet(SetTaskSheet_ShareRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetTaskSheetResult> _rtn = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTaskSheetResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetTaskSheet(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTaskSheetTypeLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetTaskSheetType_ShareResult> GetTaskSheetType(GetTaskSheetType_ShareRt pRt, ref string pMsg) {
            List<GetTaskSheetType_ShareResult> _rtn = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetTaskSheetType_Share(pRt.pDepartmentCode, pRt.pCode).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTaskSheetType", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetTaskSheetUsrResult> SetTaskSheetUsr(SetTaskSheetUsr_ShareRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetTaskSheetUsrResult> _rtn = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTaskSheetUsrLstResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    var a = _dc.SetTaskSheetUsr(pXML, Utils.ParseActionType(type), pRt.bMainCompNo, ref pErrCode, ref pMsg);
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTaskSheetUsr", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTaskSheetUsrLstResult> GetTaskSheetUsrLst(GetTaskSheetUsrLstRt pRt, ref string pMsg) {
            List<GetTaskSheetUsrLstResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTaskSheetUsrLst(pRt.pTaskSheetRid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTaskSheetUsrLst", _ex);
                throw new Exception(_ex.Message);
            }
        }


        #endregion

        #region Agent Auth
        public List<GetAgentAuthList_ByAgentCodeInResult> GetAgentAuthList_ByAgentCode(GetAgentAuthList_AgentCode_ShareRt pRt, ref string pMsg) {
            List<GetAgentAuthList_ByAgentCodeInResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentAuthList_ByAgentCodeIn(pRt.pAgentCode, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthList_ByAgentCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentAuthListsResult> GetAgentAuthLists(string pwLangCd, ref string pMsg) {
            List<GetAgentAuthListsResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetAgentAuthLists(pwLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthLists", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentAuthList_ByCNameResult> GetAgentAuthList_ByCName(GetAgentAuthList_ByCName_ShareRt pRt, ref string pMsg) {
            List<GetAgentAuthList_ByCNameResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentAuthList_ByCName(pRt.pCName, pRt.pType, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthList_ByCName", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentAuthListDtl_ByAgentCodeInResult> GetAgentAuthListDtl_ByAgentCodeIn(GetAgentAuthListDtl_ByAgentCodeIn_ShareRt pRt, ref string pMsg) {
            List<GetAgentAuthListDtl_ByAgentCodeInResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentAuthListDtl_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthListDtl_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Service Counter mUser
        public List<GetUserByRowIdResult> GetUserByRowId(GetUserByRowIdRt pRt, ref string pMsg) {
            List<GetUserByRowIdResult> _rtnLst = null;
            try {
                using (var _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetUserByRowId(pRt.pUserRid, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ShareInfo.GetUserByRowId", e);
                throw e;
            }
        }

        public List<GetUsers_ByDeptResult> GetUsers_ByDept(GetUsers_ByDept_ShareRt pRt, ref string pMsg) {
            List<GetUsers_ByDeptResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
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

        #region Account Owner/Authorizer

        public List<GetDeptFollowUserResult> GetDeptFollowUser(GetDeptFollowUser_ShareRt pRt, ref string pMsg) {
            List<GetDeptFollowUserResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetDeptFollowUser(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDeptFollowUser", _ex);
                throw;
            }
        }


        #endregion

        #region Hotel

        public List<GetHotel_ShareResult> GetHotel(GetHotel_ShareRt pRt, ref string pMsg) {
            List<GetHotel_ShareResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHotel_Share(pRt.pStatus, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region RoomAllotment
        public List<GetRoomAllotmentResult> GetRoomAllotment(GetRoomAllotment_ShareRt pRt, ref string pMsg) {
            List<GetRoomAllotmentResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoomAllotment(pRt.pStatus, pRt.pwServiceCounterRid, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum, pRt.pwHotelRid).ToList();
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

        #endregion

        #region Route
        public List<GetRoute_ShareResult> GetRoute(GetRoute_ShareRt pRt, ref string pMsg) {
            List<GetRoute_ShareResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoute_Share(pRt.pwRouteFrom, pRt.pwRouteTo, pRt.pwVehicle, pRt.pwStatus, pRt.bPageSize, pRt.bPageNum, pRt.pwLangCd).ToList();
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

        #region Person

        public List<GetPersonTravelDocResult> GetPersonTravelDoc(GetPersonTravelDoc_ShareRt pRt, ref string pMsg) {
            List<GetPersonTravelDocResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPersonTravelDoc(pRt.pCName, pRt.pIDType, pRt.pIDNo, pRt.pStatus, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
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

        #region TicketCollectionPoint
        public List<GetTicketCollectionPoint_ShareResult> GetTicketCollectionPoint(GetTicketCollectionPoint_ShareRt pRt, ref string pMsg) {
            List<GetTicketCollectionPoint_ShareResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTicketCollectionPoint_Share().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTicketCollectionPoint_Share", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region 消費券記錄管理

        public List<GetVoucherResult> GetVoucher(GetVoucher_ShareRt pRt, ref string pMsg) {
            List<GetVoucherResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVoucher(pRt.pCounterRID, pRt.pCorpordateRID, pRt.pVoucherRefNo, pRt.pVoucherType, pRt.pStatus, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd, pRt.pFromVoucherRefNo, pRt.pToVoucherRefNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVoucher", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetVoucherResult> SetVoucher(SetVoucher_ShareRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            List<SetVoucherResult> _rtnLst = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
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

        public List<GetCmpyLineGrpResult> GetCmpyLineGrp(ref string pMsg) {
            List<GetCmpyLineGrpResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetCmpyLineGrp().ToList();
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

        #region Show Ticket Setting
        public List<GetShowResult> GetShow(GetShow_ShareRt pRt, ref string pMsg) {
            List<GetShowResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetShow(pRt.pwName, pRt.pwStatus, pRt.bPageSize, pRt.bPageNum, pRt.pLangcd).ToList();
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

        #region Travel Package

        public List<GetTravelPackageListResult> GetTravelPackageList(GetTravelPackageList_ShareRt pRt, ref string pMsg) {
            List<GetTravelPackageListResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTravelPackageList(pRt.pStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTravelPackageList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion

        #region SMS 
        public List<GetSMSHistoryResult> GetSMSHistory(GetSMSHistory_ShareRt pRt, ref string pMsg) {
            List<GetSMSHistoryResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSHistory(pRt.pReferRowID, pRt.pSMSType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSHistory", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSAdditionalExpensesBookingResult> GetSMSAdditionalExpensesBooking(GetSMSAdditionalExpensesBookingRt pRt, ref string pMsg) {
            List<GetSMSAdditionalExpensesBookingResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSAdditionalExpensesBooking(pRt.pBookingRid, pRt.pGuid, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSAdditionalExpensesBooking", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSLangByAgentCodeInResult> GetSMSLangByAgentCodeIn(GetSMSLangByAgentCodeInRt pRt, ref string pMsg) {
            List<GetSMSLangByAgentCodeInResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSLangByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSLangByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region SMS Template by Prefix
        public List<GetSMSTemplateByPrefixResult> GetSMSTemplateByPrefix(GetSMSTemplateByPrefix_ShareRt pRt, ref string pMsg) {
            List<GetSMSTemplateByPrefixResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSTemplateByPrefix(pRt.pTemplateTypePrefix).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSTemplateByPrefix", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Agent SMS Preference
        public List<GetAgentSMSPreferenceResult> GetAgentSMSPreference(GetAgentSMSPreferenceRt pRt, ref string pMsg) {
            List<GetAgentSMSPreferenceResult> _rtnList = new List<GetAgentSMSPreferenceResult>();
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSMSPreference(pRt.pAgentCodeIn, pRt.pSmsType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentSMSPreference", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSSendToSunPeopleResult> GetSMSSendToSunPeople(GetSMSSendToSunPeopleRt pRt, ref string pMsg) {
            List<GetSMSSendToSunPeopleResult> _rtnList = new List<GetSMSSendToSunPeopleResult>();
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSSendToSunPeople(pRt.pReqAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSSendToSunPeople", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSSendToSunPeopleForInventoryResult> GetSMSSendToSunPeopleForInventory(GetSMSSendToSunPeopleForInventoryRt pRt, ref string pMsg) {
            var _rtnList = new List<GetSMSSendToSunPeopleForInventoryResult>();
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSSendToSunPeopleForInventory(pRt.pReqAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ShareInfo.GetSMSSendToSunPeopleForInventory", e);
                throw new Exception(e.Message);
            }
        }

        public String GetFollowUsrToSunPeople(GetFollowUsrToSunPeopleRt pRt, ref string pMsg) {
            var _pFollowUsr = string.Empty;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.GetFollowUsrToSunPeople(pRt.pAgentCodeIn, ref _pFollowUsr);
                }
                pMsg = "OK";
                return _pFollowUsr;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ShareInfo.GetFollowUsrToSunPeople", e);
                throw new Exception(e.Message);
            }
        }

        public String GetFollowUsrVIPToSunPeople(GetFollowUsrVIPToSunPeopleRt pRt, ref string pMsg) {
            var _pFollowUsr = string.Empty;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.GetFollowUsrVIPToSunPeople(pRt.pAgentCodeIn, ref _pFollowUsr);
                }
                pMsg = "OK";
                return _pFollowUsr;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ShareInfo.GetFollowUsrVIPToSunPeople", e);
                throw new Exception(e.Message);
            }
        }

        public List<GetAgentAuthTelByCodeInResult> GetAgentAuthTelByCodeIn(GetAgentAuthTelByCodeInRt pRt, ref string pMsg) {
            List<GetAgentAuthTelByCodeInResult> list = null;

            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    list = dc.GetAgentAuthTelByCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthTelByCodeIn", e);
            }

            return list;
        }
        #endregion

        #region Event Code      
        public List<GetEventCodeListResult> GetEventCodeList(GetEventCodeList_ShareRt pRt, ref string pMsg) {
            List<GetEventCodeListResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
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

        #region UcDocument
        public List<GetDocumentByRefTable_ShareResult> GetDocumentByRefTable(GetDocumentByRefTable_ShareRt pRt, ref string pMsg) {
            List<GetDocumentByRefTable_ShareResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetDocumentByRefTable_Share(pRt.pRefRID, pRt.pRefTable, pRt.pType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDocumentByRefTable", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Complaint
        public List<GetCompByUserResult> GetCompByUser(GetCompByUser_ShareRt pRt, ref string pMsg) {
            List<GetCompByUserResult> _rtnList = new List<GetCompByUserResult>();
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCompByUser(pRt.pUserId, pRt.pLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCompByUser", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Unqualified
        public List<GetUnqualifiedLstResult> GetUnqualifiedLst(GetUnqualifiedLstRt pRt, ref string pMsg) {
            List<GetUnqualifiedLstResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUnqualifiedLst(pRt.pDeptCd, pRt.pUnqualifiedType, pRt.pReason, pRt.pUnqualifiedStatus, pRt.pFromDate, pRt.pToDate, pRt.bLangCd, pRt.pStatus, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUnqualifiedLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetUnqualifiedResult GetUnqualified(GetUnqualifiedRt pRt, ref string pMsg) {
            GetUnqualifiedResult _rtn = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetUnqualified(pRt.pRowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUnqualified", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetUnqualifiedResult> SetUnqualified(SetUnqualifiedRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetUnqualifiedResult> _rtnLst = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetUnqualifiedResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetUnqualified(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetUnqualified", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Custom Query
        public List<GetCustomQueryResult> GetCustomQuery(GetCustomQuery_ShareRt pRt, ref string pMsg) {
            List<GetCustomQueryResult> _rtnLst = null;

            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCustomQuery(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomQuery", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomQueryLstResult> GetCustomQueryLst(GetCustomQueryLst_ShareRt pRt, ref string pMsg) {
            List<GetCustomQueryLstResult> _rtnLst = null;

            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCustomQueryLst(pRt.pStatus, pRt.pLangCd, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomQueryLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCustomQueryResult> SetCustomQuery(SetCustomQuery_ShareRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCustomQueryResult> _rtnLst = null;

            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _xml = null;
                    string _xmlStr = Transform.ToXML<GetMUsr_ById_ShareResult>(pRt.pLst).InnerXml;
                    _xml = XElement.Parse(_xmlStr);
                    _rtnLst = _dc.SetCustomQuery(_xml, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCustomQuery", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomQueryColumnResult> GetCustomQueryColumn(GetCustomQueryColumn_ShareRt pRt, ref string pMsg) {
            List<GetCustomQueryColumnResult> _rtnLst = null;

            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCustomQueryColumn(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomQueryColumn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomQueryColumnLstResult> GetCustomQueryColumnLst(GetCustomQueryColumnLst_ShareRt pRt, ref string pMsg) {
            List<GetCustomQueryColumnLstResult> _rtnLst = null;

            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCustomQueryColumnLst(pRt.pCustomQueryRid, pRt.pStatus, pRt.pLangCd, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomQueryColumnLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCustomQueryColumnResult> SetCustomQueryColumn(SetCustomQueryColumn_ShareRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCustomQueryColumnResult> _rtnLst = null;

            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _xml = null;
                    string _xmlStr = Transform.ToXML<GetCustomQueryColumnResult>(pRt.pLst).InnerXml;
                    _xml = XElement.Parse(_xmlStr);
                    _rtnLst = _dc.SetCustomQueryColumn(_xml, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCustomQueryColumn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomQueryFilterResult> GetCustomQueryFilter(GetCustomQueryFilter_ShareRt pRt, ref string pMsg) {
            List<GetCustomQueryFilterResult> _rtnLst = null;

            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCustomQueryFilter(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomQueryFilter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomQueryFilterLstResult> GetCustomQueryFilterLst(GetCustomQueryFilterLst_ShareRt pRt, ref string pMsg) {
            List<GetCustomQueryFilterLstResult> _rtnLst = null;

            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCustomQueryFilterLst(pRt.pCustomQueryRid, pRt.pStatus, pRt.pLangCd, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomQueryFilterLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCustomQueryFilterResult> SetCustomQueryFilter(SetCustomQueryFilter_ShareRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCustomQueryFilterResult> _rtnLst = null;

            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _xml = null;
                    string _xmlStr = Transform.ToXML<GetCustomQueryFilterResult>(pRt.pLst).InnerXml;
                    _xml = XElement.Parse(_xmlStr);
                    _rtnLst = _dc.SetCustomQueryFilter(_xml, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetCustomQueryFilter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomQueryLstByTargetGroupResult> GetCustomQueryLstByTargetGroup(GetCustomQueryLstByTargetGroup_ShareRt pRt, ref string pMsg) {
            List<GetCustomQueryLstByTargetGroupResult> _rtnLst = null;

            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetCustomQueryLstByTargetGroup(pRt.pQueryCategory, pRt.pTargetGroupTable, pRt.pTargetGroupTableRid).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomQueryLstByTargetGroup", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Booking Related Expesnes Transaction
        public List<GetBooking_ShareResult> GetBooking(GetBooking_ShareRt pRt, ref string pMsg) {
            List<GetBooking_ShareResult> list = null;

            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetBooking_Share(pRt.pBookingRid).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ShareInfo.GetBooking", e);
            }

            return list;
        }

        public List<GetBookingRelatedExpTranLstResult> GetBookingRelatedExpTranLst(GetBookingRelatedExpTranLstRt pRt, ref string pMsg) {
            List<GetBookingRelatedExpTranLstResult> _rtnLst = null;

            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetBookingRelatedExpTranLst(pRt.pBookingRid, pRt.pBookingRoomRid, pRt.pLangCd, pRt.pStatus).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBookingRelatedExpTranLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        public List<GetMUsr_ById_ShareResult> GetMUsr_ById(GetMUsr_ById_ShareRt pRt, ref string pMsg) {
            List<GetMUsr_ById_ShareResult> list = null;
            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    list = dc.GetMUsr_ById_Share(pRt.pRowId, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetMUsr_ById_Share", e);
            }

            return list;
        }

        #region Agent
        public List<GetAgentAuthList_ByAgentCodeInForPassenger_ShareResult> GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt pRt, ref string pMsg) {
            List<GetAgentAuthList_ByAgentCodeInForPassenger_ShareResult> list = null;

            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    list = dc.GetAgentAuthList_ByAgentCodeInForPassenger_Share(pRt.pAgentCodeIn, pRt.pwType, pRt.pwStatus, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthList_ByAgentCodeInForPassenger_Share", e);
            }

            return list;
        }
        #endregion

        public List<GetShiftDetails_ShareResult> GetShiftDetails(GetShiftDetails_ShareRt pRt, ref string pMsg) {
            List<GetShiftDetails_ShareResult> list = null;

            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetShiftDetails_Share(pRt.pStatus, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetShiftDetails_Share", e);
            }

            return list;
        }

        #region Restaurant

        public List<GetRestaurantSettingByName_ShareResult> GetRestaurantSettingByName(GetRestaurantSettingByName_ShareRt pRt, ref string pMsg) {
            List<GetRestaurantSettingByName_ShareResult> list = null;
            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRestaurantSettingByName_Share(pRt.pRestaurantName, pRt.pRowId, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetRestaurantSettingByName_Share", e);
            }

            return list;
        }
        #endregion

        #region Document
        public List<GetDocumentByRowID_ShareResult> GetDocumentByRowId(GetDocumentByRowId_ShareRt pRt, ref string pMsg) {
            List<GetDocumentByRowID_ShareResult> list = null;

            try {
                using (var dc = new ShareDataContext(crmdocConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetDocumentByRowID_Share(pRt.pAgentCodeIn, pRt.pRowID, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetDocumentByRowId_Share", e);
            }

            return list;
        }

        public List<SetDocumentResult> SetDocument(SetDocument_ShareRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDocumentResult> list = null;

            try {
                using (var dc = new ShareDataContext(crmdocConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement xml = null;
                    string xmlStr = Transform.ToXML(pRt.pDocumentModel).InnerXml;
                    xml = XElement.Parse(xmlStr);
                    list = dc.SetDocument(xml, pRt.bActionType, pRt.bMainCompNo, new System.Data.Linq.Binary(pRt.pByteFile), pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("SetDocument_Share", e);
            }

            return list;
        }
        #endregion

        #region Booking

        public List<GetRoomBookingRefNoForShareResult> GetRoomBookingRefNoForShare(GetRoomBookingRefNoForShareRt pRt, ref string pMsg) {
            List<GetRoomBookingRefNoForShareResult> list = null;

            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRoomBookingRefNoForShare(pRt.pBookingRid, pRt.pBookingRoomRid).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ShareInfo.GetRoomBookingRefNoForShare", e);
            }

            return list;
        }

        public List<GetHotelRequestNoForShareResult> GetHotelRequestNoForShare(GetHotelRequestNoForShareRt pRt, ref string pMsg) {
            List<GetHotelRequestNoForShareResult> list = null;
            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetHotelRequestNoForShare(pRt.pHotelRequestRid, pRt.pHotelRequestDtlRid).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ShareInfo.GetHotelRequestNoForShare", e);
            }

            return list;
        }

        public List<GetPurchaseLotNoForShareResult> GetPurchaseLotNoForShare(GetPurchaseLotNoForShareRt pRt, ref string pMsg) {
            List<GetPurchaseLotNoForShareResult> list = null;
            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetPurchaseLotNoForShare(pRt.pPurchaseRid).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ShareInfo.GetPurchaseLotNoForShare", e);
            }

            return list;
        }

        public List<GetStockSalesRefNoForShareResult> GetStockSalesRefNoForShare(GetStockSalesRefNoForShareRt pRt, ref string pMsg) {
            List<GetStockSalesRefNoForShareResult> list = null;
            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetStockSalesRefNoForShare(pRt.pStockSalesRid).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ShareInfo.GetStockSalesRefNoForShare", e);
            }

            return list;
        }
        #endregion

        #region get static AirportList
        public List<GetAirportListForShareResult> GetAirportListForShare(GetAirportListForShareRt pRt, ref string pMsg) {
            List<GetAirportListForShareResult> _rtnList = null;
            try {
                using (var _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAirportListForShare(pRt.pwName, pRt.pwCode, pRt.pwCity).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAirportListForBooking", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region
        public List<CRM_GetUsrSMSTel_ForManageResult> CRM_GetUsrSMSTel_ForManage(CRM_GetUsrSMSTel_ForManageRt pRt, ref string pMsg) {
            List<CRM_GetUsrSMSTel_ForManageResult> _rtn = null;
            try {
                using (var _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.CRM_GetUsrSMSTel_ForManage(pRt.pUserLineGrp, pRt.pSMSType, pRt.pLvlAgentCodeIn, pRt.pCompNo).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRM_GetUsrSMSTel_ForManage", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<CRM_GetUsrSMSGroupBySMSTypeResult> CRM_GetUsrSMSGroupBySMSType(CRM_GetUsrSMSGroupBySMSTypeRt pRt, ref string pMsg) {
            List<CRM_GetUsrSMSGroupBySMSTypeResult> _rtn = null;
            try {
                using (var _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.CRM_GetUsrSMSGroupBySMSType(pRt.pType, pRt.pCompNo, pRt.pSMSType).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRM_GetUsrSMSGroupBySMSType", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region GetTravelAgencyList
        public List<GetTravelAgencyList_ShareResult> GetTravelAgencyList(GetTravelAgencyList_ShareRt pRt, ref string pMsg) {
            List<GetTravelAgencyList_ShareResult> _rtnList = null;
            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = dc.GetTravelAgencyList_Share().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTravelAgencyList_Share", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region Complaint
        public GetComplaintForShareResult[] GetComplaintForShare(GetComplaintForShareRt pRt, ref string pMsg) {
            GetComplaintForShareResult[] list = null;

            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetComplaintForShare(pRt.pComplaintRid).ToArray();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ShareInfo.GetComplaintForShare", e);
            }

            return list;
        }
        #endregion

        #region GetServiceCounter
        public List<GetServiceCounterResult> GetServiceCounter(ref string pMsg) {
            List<GetServiceCounterResult> list = null;
            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    list = dc.GetServiceCounter("", "", "", null, null, int.MaxValue, 1).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetServiceCounter", e);
            }
            return list;
        }

        public List<GetServiceCounterDeptTelResult> GetServiceCounterDeptTel(GetServiceCounterDeptTel_ShareRt pRt, ref string pMsg) {
            List<GetServiceCounterDeptTelResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetServiceCounterDeptTel(pRt.pRowID, pRt.pDeptCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetServiceCounterDeptTel", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        #region 戶口跟進人
        public GetAgentFollowLstResult[] GetAgentFollowLst(GetAgentFollowLstRt pRt, ref string pMsg) {
            GetAgentFollowLstResult[] list = null;

            try {
                var _str = string.Join("", pRt?.pAgentCodeLst?.Select(item => $"<Record wAgentCodeIn=\"{item}\" />"));
                var _xml = XElement.Parse($"<DataSet>{_str}</DataSet>");

                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetAgentFollowLst(_xml, pRt.pLangCd).ToArray();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ShareInfo.GetAgentFollowLst", e);
            }

            return list;
        }

        public List<CRM_GetSMSAgentFollowTelResult> CRM_GetSMSAgentFollowTel(CRM_GetSMSAgentFollowTelRt pRt, ref string pMsg) {
            List<CRM_GetSMSAgentFollowTelResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.CRM_GetSMSAgentFollowTel(pRt.pSMSType, pRt.pReferRid, pRt.pAgentCodeIn, pRt.pDepartment, pRt.pIsMainInCharge).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ShareInfo.CRM_GetSMSAgentFollowTel", e);
                throw new Exception(e.Message);
            }
        }


        #endregion

        #region Golf Course
        public List<GetGolfCourseListForShareResult> GetGolfCourseListForShare(GetGolfCourseListForShareRt pRt, ref string pMsg) {
            List<GetGolfCourseListForShareResult> _rtnList = null;
            try {
                using (var _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetGolfCourseListForShare(pRt.pwName, pRt.pwCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetGolfCourseListForShare", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion
    }
}
