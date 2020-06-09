using AcsFabric.Data.Helper;
using CRM.Data.DataContext.ShareContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.Share;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Xml.Linq;

namespace CRM.Data.Infos.Share {
    public class ShareInfo {
        private string crmConnectionString = CRM.Data.Properties.Settings.Default.CRMConnectionString;
        private string crmdocConnectionString = CRM.Data.Properties.Settings.Default.CRM_DocConnectionString;

        #region Invoker
        private TResult DB_Invoke<TResult>(string pConnectionString, Func<ShareDataContext, TResult> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            var _result = default(TResult);
            try {
                using (var _dc = new ShareDataContext(pConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _result = pMethod.Invoke(_dc);

                    pMsg = string.IsNullOrWhiteSpace(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception e) {
                pMsg = e.Message;
                _result = default(TResult);
                AcsUtils.WriteEvtLog($"ShareInfo.{pCallerMemberName}", e);
            }

            return _result;
        }

        private List<TResult> CRM_Set<TResult>(Func<ShareDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }

        private List<TResult> CRM_Get<TResult>(Func<ShareDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }

        private int CRM_Get(Func<ShareDataContext, int> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmConnectionString, _dc => pMethod.Invoke(_dc), pRt, ref pMsg, pCallerMemberName);
        }

        private List<TResult> CRMDoc_Set<TResult>(Func<ShareDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmdocConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }

        private List<TResult> CRMDoc_Get<TResult>(Func<ShareDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmdocConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }
        #endregion

        #region Route
        public List<GetRoute_ShareResult> GetRoute(GetRoute_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetRoute_Share(
                pRt.pRouteFrom,
                pRt.pRouteTo,
                pRt.pVehicle,
                pRt.pStatus,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region TicketCollectionPoint
        public List<GetTicketCollectionPoint_ShareResult> GetTicketCollectionPoint(GetTicketCollectionPoint_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTicketCollectionPoint_Share(), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Voucher
        public List<GetVoucherResult> GetVoucher(GetVoucher_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetVoucher(
                pRt.pCounterRID,
                pRt.pCorpordateRID,
                pRt.pVoucherRefNo,
                pRt.pVoucherType,
                pRt.pStatus,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd,
                pRt.pFromVoucherRefNo,
                pRt.pToVoucherRefNo
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region User
        public List<GetMUsr_ById_ShareResult> GetMUsr_ById(GetMUsr_ById_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetMUsr_ById_Share(
                pRt.pRowId,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetUserByRowIdResult> GetUserByRowId(GetUserByRowIdRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetUserByRowId(
                pRt.pUserRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetUsers_ByDeptResult> GetUsers_ByDept(GetUsers_ByDept_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetUsers_ByDept(
                pRt.pDept,
                pRt.pStatus,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetDeptFollowUserResult> GetDeptFollowUser(GetDeptFollowUser_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetDeptFollowUser(pRt.pAgentCodeIn), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Get Agent/Auth List
        public List<GetAgentAuthList_ByAgentCodeInResult> GetAgentAuthList_ByAgentCode(GetAgentAuthList_AgentCode_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAgentAuthList_ByAgentCodeIn(
                pRt.pAgentCode,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAgentAuthListDtl_ByAgentCodeInResult> GetAgentAuthListDtl_ByAgentCodeIn(GetAgentAuthListDtl_ByAgentCodeIn_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAgentAuthListDtl_ByAgentCodeIn(
                pRt.pAgentCodeIn,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAgentAuthList_ByCNameResult> GetAgentAuthList_ByCName(GetAgentAuthList_ByCName_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAgentAuthList_ByCName(
                pRt.pCName,
                pRt.pType,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAgentAuthList_ByAgentCodeInForPassenger_ShareResult> GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAgentAuthList_ByAgentCodeInForPassenger_Share(
                pRt.pAgentCodeIn,
                pRt.pType,
                pRt.pStatus,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Hotel
        public List<GetHotel_ShareResult> GetHotel(GetHotel_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotel_Share(pRt.pStatus, pRt.pLangCd), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Task Sheet
        public List<SetTaskSheetResult> SetTaskSheet(SetTaskSheet_ShareRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            var pXML = XElement.Parse(Transform.ToXML(pRt.pData).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetTaskSheet(
                pXML,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'Y',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public GetTaskSheetResult GetTaskSheet(GetTaskSheet_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTaskSheet(pRt.pRowID), pRt, ref pMsg);

            return _lst?.FirstOrDefault();
        }

        public List<GetTaskSheetLst_BaseResult> GetTaskSheetLst_Base(GetTaskSheetLst_Base_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTaskSheetLst_Base(
                pRt.bMainCompNo,
                pRt.pRelatedType,
                pRt.pRelatedRid,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetTaskSheetUsrResult> SetTaskSheetUsr(SetTaskSheetUsr_ShareRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            var pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetTaskSheetUsr(
                pXML,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetTaskSheetUsrLstResult> GetTaskSheetUsrLst(GetTaskSheetUsrLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTaskSheetUsrLst(pRt.pTaskSheetRid, pRt.pLangCd), pRt, ref pMsg);

            return _lst;
        }

        public List<GetTaskSheetTypeLst_ShareResult> GetTaskSheetTypeLst(GetTaskSheetTypeLst_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTaskSheetTypeLst_Share(
                pRt.pDepartmentCode,
                pRt.pParentCode,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Travel Package
        public List<GetTravelPackageListResult> GetTravelPackageList(GetTravelPackageList_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTravelPackageList(pRt.pStatus), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region SMS 
        public List<GetSMSHistoryResult> GetSMSHistory(GetSMSHistory_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetSMSHistory(pRt.pReferRowID, pRt.pSMSType), pRt, ref pMsg);

            return _lst;
        }

        public List<GetSMSAdditionalExpensesBookingResult> GetSMSAdditionalExpensesBooking(GetSMSAdditionalExpensesBookingRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetSMSAdditionalExpensesBooking(
                pRt.pBookingRid,
                pRt.pGuid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetSMSLangByAgentCodeInResult> GetSMSLangByAgentCodeIn(GetSMSLangByAgentCodeInRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetSMSLangByAgentCodeIn(pRt.pAgentCodeIn), pRt, ref pMsg);

            return _lst;
        }

        public List<GetSMSTemplateByPrefixResult> GetSMSTemplateByPrefix(GetSMSTemplateByPrefix_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetSMSTemplateByPrefix(pRt.pTemplateTypePrefix), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAgentSMSPreferenceResult> GetAgentSMSPreference(GetAgentSMSPreferenceRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAgentSMSPreference(pRt.pAgentCodeIn, pRt.pSmsType), pRt, ref pMsg);

            return _lst;
        }

        public List<GetSMSSendToSunPeopleResult> GetSMSSendToSunPeople(GetSMSSendToSunPeopleRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetSMSSendToSunPeople(pRt.pReqAgentCodeIn), pRt, ref pMsg);

            return _lst;
        }

        public List<GetSMSSendToSunPeopleForInventoryResult> GetSMSSendToSunPeopleForInventory(GetSMSSendToSunPeopleForInventoryRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetSMSSendToSunPeopleForInventory(pRt.pReqAgentCodeIn), pRt, ref pMsg);

            return _lst;
        }

        public List<CRM_GetUsrSMSTel_ForManageResult> CRM_GetUsrSMSTel_ForManage(CRM_GetUsrSMSTel_ForManageRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.CRM_GetUsrSMSTel_ForManage(
                pRt.pUserLineGrp,
                pRt.pSMSType,
                pRt.pLvlAgentCodeIn,
                pRt.pCompNo
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<CRM_GetUsrSMSGroupBySMSTypeResult> CRM_GetUsrSMSGroupBySMSType(CRM_GetUsrSMSGroupBySMSTypeRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.CRM_GetUsrSMSGroupBySMSType(pRt.pType, pRt.pCompNo, pRt.pSMSType), pRt, ref pMsg);

            return _lst;
        }

        public string GetFollowUsrToSunPeople(GetFollowUsrToSunPeopleRt pRt, ref string pMsg) {
            var _pFollowUsr = string.Empty;

            this.CRM_Get(_dc => _dc.GetFollowUsrToSunPeople(pRt.pAgentCodeIn, ref _pFollowUsr), pRt, ref pMsg);

            return _pFollowUsr;
        }

        public List<GetAgentAuthTelByCodeInResult> GetAgentAuthTelByCodeIn(GetAgentAuthTelByCodeInRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAgentAuthTelByCodeIn(pRt.pAgentCodeIn), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Event Code      
        public List<GetEventCodeLstForShareResult> GetEventCodeLst(GetEventCodeLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetEventCodeLstForShare(pRt.pStatus, pRt.pLangCd), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Document
        public List<SetDocumentResult> SetDocument(SetDocument_ShareRt pRt, ref int? pErrCode, ref string pMsg) {
            var pXML = XElement.Parse(Transform.ToXML(pRt.pDocument).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRMDoc_Set(_dc => _dc.SetDocument(
                pXML,
                pRt.bActionType,
                pRt.bMainCompNo,
                new Binary(pRt.pByteFile),
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetDocumentByRefTable_ShareResult> GetDocumentByRefTable(GetDocumentByRefTable_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetDocumentByRefTable_Share(
                pRt.pRefRID,
                pRt.pRefTable,
                pRt.pType,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Unqualified
        public List<SetUnqualifiedResult> SetUnqualified(SetUnqualifiedRt pRt, ref int? pErrCode, ref string pMsg) {
            var pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetUnqualified(
                pXML,
                pRt.bActionType,
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'Y',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public GetUnqualifiedResult GetUnqualified(GetUnqualifiedRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetUnqualified(pRt.pRowID), pRt, ref pMsg);

            return _lst?.FirstOrDefault();
        }

        public List<GetUnqualifiedLstResult> GetUnqualifiedLst(GetUnqualifiedLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetUnqualifiedLst(
                pRt.pDeptCd,
                pRt.pUnqualifiedType,
                pRt.pReason,
                pRt.pUnqualifiedStatus,
                pRt.pFromDate,
                pRt.pToDate,
                pRt.bLangCd,
                pRt.pStatus,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Custom Query
        public List<SetCustomQueryResult> SetCustomQuery(SetCustomQuery_ShareRt pRt, ref int? pErrCode, ref string pMsg) {
            var pXml = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetCustomQuery(
                pXml,
                pRt.bMainCompNo,
                0,
                pRt.bNonceToken,
                'Y',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetCustomQueryResult> GetCustomQuery(GetCustomQuery_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCustomQuery(pRt.pRowID), pRt, ref pMsg);

            return _lst;
        }

        public List<GetCustomQueryLstResult> GetCustomQueryLst(GetCustomQueryLst_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCustomQueryLst(
                pRt.pStatus,
                pRt.pLangCd,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetCustomQueryColumnResult> SetCustomQueryColumn(SetCustomQueryColumn_ShareRt pRt, ref int? pErrCode, ref string pMsg) {
            var pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetCustomQueryColumn(
                pXML,
                pRt.bMainCompNo,
                0,
                pRt.bNonceToken,
                'Y',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetCustomQueryColumnResult> GetCustomQueryColumn(GetCustomQueryColumn_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCustomQueryColumn(pRt.pRowID), pRt, ref pMsg);

            return _lst;
        }

        public List<GetCustomQueryColumnLstResult> GetCustomQueryColumnLst(GetCustomQueryColumnLst_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCustomQueryColumnLst(
                pRt.pCustomQueryRid,
                pRt.pStatus,
                pRt.pLangCd,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetCustomQueryFilterResult> SetCustomQueryFilter(SetCustomQueryFilter_ShareRt pRt, ref int? pErrCode, ref string pMsg) {
            var pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetCustomQueryFilter(
                pXML,
                pRt.bMainCompNo,
                0,
                pRt.bNonceToken,
                'Y',
                ref _errCode,
                ref _msg
            ), pRt, ref pMsg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetCustomQueryFilterResult> GetCustomQueryFilter(GetCustomQueryFilter_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCustomQueryFilter(pRt.pRowID), pRt, ref pMsg);

            return _lst;
        }

        public List<GetCustomQueryFilterLstResult> GetCustomQueryFilterLst(GetCustomQueryFilterLst_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCustomQueryFilterLst(
                pRt.pCustomQueryRid,
                pRt.pStatus,
                pRt.pLangCd,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetCustomQueryLstByTargetGroupResult> GetCustomQueryLstByTargetGroup(GetCustomQueryLstByTargetGroup_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCustomQueryLstByTargetGroup(
                pRt.pQueryCategory,
                pRt.pTargetGroupTable,
                pRt.pTargetGroupTableRid
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Booking
        public List<GetBooking_ShareResult> GetBooking(GetBooking_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBooking_Share(pRt.pBookingRid), pRt, ref pMsg);

            return _lst;
        }

        public List<GetRoomBookingRefNoForShareResult> GetRoomBookingRefNoForShare(GetRoomBookingRefNoForShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetRoomBookingRefNoForShare(pRt.pBookingRid, pRt.pBookingRoomRid), pRt, ref pMsg);

            return _lst;
        }

        public List<GetHotelRequestNoForShareResult> GetHotelRequestNoForShare(GetHotelRequestNoForShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelRequestNoForShare(pRt.pHotelRequestRid, pRt.pHotelRequestDtlRid), pRt, ref pMsg);

            return _lst;
        }

        public List<GetPurchaseLotNoForShareResult> GetPurchaseLotNoForShare(GetPurchaseLotNoForShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPurchaseLotNoForShare(pRt.pPurchaseRid), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockSalesRefNoForShareResult> GetStockSalesRefNoForShare(GetStockSalesRefNoForShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockSalesRefNoForShare(pRt.pStockSalesRid), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingRelatedExpTranLstResult> GetBookingRelatedExpTranLst(GetBookingRelatedExpTranLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingRelatedExpTranLst(pRt.pBookingRid, pRt.pBookingRoomRid, pRt.pLangCd, pRt.pStatus), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Airport
        public List<GetAirportLstForShareResult> GetAirportLstForShare(GetAirportLstForShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAirportLstForShare(), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region GetTravelAgencyList
        public List<GetTravelAgencyList_ShareResult> GetTravelAgencyList(GetTravelAgencyList_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTravelAgencyList_Share(), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Complaint
        public List<GetComplaintForShareResult> GetComplaintForShare(GetComplaintForShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetComplaintForShare(pRt.pComplaintRid), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region ServiceCounter
        public List<GetServiceCounterResult> GetServiceCounter(ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetServiceCounter("", "", "", null, null, int.MaxValue, 1), null, ref pMsg);

            return _lst;
        }

        public List<GetServiceCounterDeptTelResult> GetServiceCounterDeptTel(GetServiceCounterDeptTel_ShareRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetServiceCounterDeptTel(pRt.pRowID, pRt.pDeptCd), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 戶口跟進人
        public List<GetAgentFollowLstResult> GetAgentFollowLst(GetAgentFollowLstRt pRt, ref string pMsg) {
            var _str = string.Join("", pRt?.pAgentCodeLst?.Select(item => $"<Record wAgentCodeIn=\"{item}\" />"));
            var _xml = XElement.Parse($"<DataSet>{_str}</DataSet>");

            var _lst = this.CRM_Get(_dc => _dc.GetAgentFollowLst(_xml, pRt.pLangCd), pRt, ref pMsg);

            return _lst;
        }
        #endregion
    }
}
