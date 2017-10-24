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
                    _rtnList = _dc.GetHotel_Share(pRt.pStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetHotelRoomResult> GetHotelRoom(GetHotelRoom_ShareRt pRt, ref string pMsg) {
            List<GetHotelRoomResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetHotelRoom(pRt.pStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetHotelRoom", _ex);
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

        #region ExpenseType

        public List<GetExpenseType_ShareResult> GetExpenseType(GetExpenseType_ShareRt pRt, ref string pMsg) {
            List<GetExpenseType_ShareResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetExpenseType_Share(pRt.pwExpenseCategory, pRt.pwCode, pRt.pName, pRt.pStatus, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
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

        #region ExpenseSubtype
        public List<GetExpenseSubtypeResult> GetExpenseSubtype(GetExpenseSubtype_ShareRt pRt, ref string pMsg) {
            List<GetExpenseSubtypeResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetExpenseSubtype(pRt.wExpenseTypeId.ToString(), pRt.pCode, pRt.pName, pRt.pStatus, pRt.pLangcd, pRt.bPageSize, pRt.bPageNum).ToList();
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

        public List<GetPersonResult> GetPerson(GetPerson_ShareRt pRt, ref string pMsg) {
            List<GetPersonResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPerson(pRt.pwAgentCodeIn, pRt.pwCName, pRt.pwRole, pRt.pwStatus, pRt.bPageSize, pRt.bPageNum, pRt.pwLangCd, pRt.pwIsCompanyAgentCode, pRt.pwAgentCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPerson", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPersonAuthResult> GetPersonAuth(GetPerson_ShareRt pRt, out string msg) {
            List<GetPersonAuthResult> resultList = null;
            try {
                using (ShareDataContext dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    resultList = dc.GetPersonAuth(pRt.pwAgentCodeIn, pRt.pwAgentCode, pRt.pwCName, pRt.pwRole, pRt.pwStatus, pRt.pwLangCd, pRt.bPageNum, pRt.bPageSize).ToList();

                    msg = "OK";
                }
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetPersonAuth", e);
                msg = e.Message;
            }

            return resultList;
        }

        public List<GetPersonListResult> GetPersonList(ref string pMsg) {
            List<GetPersonListResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetPersonList().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPersonList", _ex);
                throw new Exception(_ex.Message);
            }
        }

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
        public List<GetTicketCollectionPointResult> GetTicketCollectionPoint(GetTicketCollectionPoint_ShareRt pRt, ref string pMsg) {
            List<GetTicketCollectionPointResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTicketCollectionPoint(pRt.pwCode, pRt.pName, pRt.pStatus, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd, pRt.pBookingType).ToList();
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

        #region SMS History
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
        #endregion

        #region Spa

        public List<GetSpaListResult> GetSpaList(GetSpaList_ShareRt pRt, ref string pMsg) {
            List<GetSpaListResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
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

        #region Travel Agency
        public List<GetTravelAgencyListForShareResult> GetTravelAgencyListForShare(GetTravelAgencyList_ShareRt pRt, ref string pMsg) {
            List<GetTravelAgencyListForShareResult> _rtnList = null;
            try {
                using (ShareDataContext _dc = new ShareDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTravelAgencyListForShare(pRt.pwCode, pRt.pName, pRt.pStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTravelAgency", _ex);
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

        public List<CRM_GetAgentAuthList_ByAgentCode_ShareResult> CRM_GetAgentAuthList_ByAgentCode(CRM_GetAgentAuthList_ByAgentCode_ShareRt pRt, ref string pMsg) {
            List<CRM_GetAgentAuthList_ByAgentCode_ShareResult> list = null;

            try {

                using (var dc = new ShareDataContext(connectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    list = dc.CRM_GetAgentAuthList_ByAgentCode_Share(pRt.pAgentCode, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("CRM_GetAgentAuthList_ByAgentCodeResult_Share", e);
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

        #region Passenger
        public List<GetPassengerDetailsByBookingId_ShareResult> GetPassengerDetailsByBookingId(GetPassengerDetailsByBookingId_ShareRt pRt, ref string pMsg) {
            List<GetPassengerDetailsByBookingId_ShareResult> list = null;

            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetPassengerDetailsByBookingId_Share(pRt.pBookingRid, pRt.pwType, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetPassengerDetailsByBookingId_Share", e);
            }

            return list;
        }

        public List<GetPassengerDetailListByType_ShareResult> GetPassengerDetailListByType(GetPassengerDetailListByType_ShareRt pRt, ref string pMsg) {
            List<GetPassengerDetailListByType_ShareResult> list = null;
            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetPassengerDetailListByType_Share(pRt.pwType, pRt.pwStatus, pRt.pwLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetPassengerDetailListByType_Share", e);
            }

            return list;
        }
        #endregion

        #region Restaurant
        public List<GetRestaurantSettings_ShareResult> GetRestaurantSettings(GetRestaurantSettings_ShareRt pRt, ref string pMsg) {
            List<GetRestaurantSettings_ShareResult> list = null;
            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRestaurantSettings_Share(pRt.pStatus, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetRestaurantSettings_Share", e);
            }

            return list;
        }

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

        public List<GetRoomBookingDetails_ShareResult> GetRoomBookingDetails(GetRoomBookingDetails_ShareRt pRt, ref string pMsg) {
            List<GetRoomBookingDetails_ShareResult> list = null;

            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetRoomBookingDetails_Share(pRt.pOrderNo, pRt.pDate, pRt.pDebitCounterRid, pRt.pHotelRid, pRt.pDebitAgentCodeIn, pRt.pRequestAgentCodeIn, pRt.pRequestDeptCd,
                        pRt.pFollowUpDeptCd, pRt.pBookerTel, pRt.pRoomRid, pRt.pRoomSerialNo, pRt.pReceiptNo, pRt.pConfirmNo, pRt.pRoomNo, pRt.pGetKeyMethod,
                        pRt.pHasClientGetKey, pRt.pGetKeyPasscode, pRt.pCheckInDate, pRt.pNote, pRt.pHotelBookingRID, pRt.pRoomBookingRID, pRt.pTravelPkgRid,
                        pRt.pBookingStatus, pRt.pSort, pRt.bLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ShareInfo.GetRoomBookingDetails", e);
            }

            return list;
        }

        public List<GetHotelRequestByRid_ShareResult> GetHotelRequestByRid(GetHotelRequestByRid_ShareRt pRt, ref string pMsg) {
            List<GetHotelRequestByRid_ShareResult> list = null;
            try {
                using (var dc = new ShareDataContext(crmConnectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    list = dc.GetHotelRequestByRid_Share(pRt.pRowId).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("ShareInfo.GetHotelRequestDtl", e);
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
    }
}
