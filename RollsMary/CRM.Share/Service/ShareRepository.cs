using CRM.Share.ShareService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;

namespace CRM.Share.Service {
    public class ShareRepository : IShareRepository {
        #region Service Client
        private ShareServiceClient CreateClient() {
            //WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            //_certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            //_certBaseBinding.Security.Message.EstablishSecurityContext = false;
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            ShareServiceClient _client = new ShareServiceClient(_certBaseBinding, ConnectionSet.CRM_ShareEndpointAddress);
            //Acs.Gz.ServiceModel.Proxy<ShareService.IShareService>.Configure(_client);

            //ShareServiceClient _client = new ShareServiceClient(SysInfo.WCF_BINDING);
            RollsMary.Share.Utils.ConfigureCustomBinding<IShareService>(_client);
            return _client;
        }
        #endregion

        private TResult Invoke<TResult>(Func<ShareServiceClient, TResult> pMethod) {
            try {
                using (var _client = CreateClient()) {
                    return pMethod.Invoke(_client);
                }
            } catch (Exception e) {
                // 把異常拋出到上一層，不能直接吃掉
                throw e;
            }
        }

        #region Route
        public GetRouteLstRp GetRouteLst(GetRouteLstRt pRt) {
            return this.Invoke(_client => _client.GetRouteLst(pRt));
        }
        #endregion

        #region TicketCollectionPoint
        public GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt pRt) {
            return this.Invoke(_client => _client.GetTicketCollectionPoint(pRt));
        }
        #endregion

        #region Voucher
        public GetVoucherRp GetVoucher(GetVoucherRt pRt) {
            return this.Invoke(_client => _client.GetVoucher(pRt));
        }
        #endregion

        #region User
        public GetMUsr_ByIdRp GetMUsr_ById(GetMUsr_ByIdRt pRt) {
            return this.Invoke(_client => _client.GetMUsr_ById(pRt));
        }

        public GetUserByRowIdRp GetUserByRowId(GetUserByRowIdRt pRt) {
            return this.Invoke(_client => _client.GetUserByRowId(pRt));
        }

        public GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt) {
            return this.Invoke(_client => _client.GetUsers_ByDept(pRt));
        }

        public GetDeptFollowUserRp GetDeptFollowUser(GetDeptFollowUserRt pRt) {
            return this.Invoke(_client => _client.GetDeptFollowUser(pRt));
        }
        #endregion

        #region Get Agent/Auth List
        public GetAgentAuthList_AgentCodeRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCodeRt pRt) {
            return this.Invoke(_client => _client.GetAgentAuthList_AgentCode(pRt));
        }

        public GetAgentAuthListDtl_ByAgentCodeInRp GetAgentAuthListDtl_ByAgentCodeIn(GetAgentAuthListDtl_ByAgentCodeInRt pRt) {
            return this.Invoke(_client => _client.GetAgentAuthListDtl_ByAgentCodeIn(pRt));
        }

        public GetAgentAuthList_ByCNameRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCNameRt pRt) {
            return this.Invoke(_client => _client.GetAgentAuthList_ByCName(pRt));
        }

        public GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt) {
            return this.Invoke(_client => _client.GetAgentAuthList_ByAgentCodeInForPassenger(pRt));
        }
        #endregion

        #region Hotel
        public GetHotelLstRp GetHotelLst(GetHotelLstRt pRt) {
            return this.Invoke(_client => _client.GetHotelLst(pRt));
        }
        #endregion

        #region Task Sheet
        public SetTaskSheetRp SetTaskSheet(SetTaskSheetRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetTaskSheet(pRt, pType));
        }

        public GetTaskSheetRp GetTaskSheet(GetTaskSheetRt pRt) {
            return this.Invoke(_client => _client.GetTaskSheet(pRt));
        }

        public GetTaskSheetLst_BaseRp GetTaskSheetLst_Base(GetTaskSheetLst_BaseRt pRt) {
            return this.Invoke(_client => _client.GetTaskSheetLst_Base(pRt));
        }

        public GetTaskSheetUsrRp SetTaskSheetUsr(SetTaskSheetUsrRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetTaskSheetUsr(pRt, pType));
        }

        public GetTaskSheetUsrLstRp GetTaskSheetUsrLst(GetTaskSheetUsrLstRt pRt) {
            return this.Invoke(_client => _client.GetTaskSheetUsrLst(pRt));
        }

        public GetTaskSheetTypeLstRp GetTaskSheetTypeLst(GetTaskSheetTypeLstRt pRt) {
            return this.Invoke(_client => _client.GetTaskSheetTypeLst(pRt));
        }
        #endregion

        #region Travel Package
        public GetTravelPackageListRp GetTravelPackageList(GetTravelPackageListRt pRt) {
            return this.Invoke(_client => _client.GetTravelPackageList(pRt));
        }
        #endregion

        #region SMS History
        public GetSMSHistoryRp GetSMSHistory(GetSMSHistoryRt pRt) {
            return this.Invoke(_client => _client.GetSMSHistory(pRt));
        }

        public GetSMSAdditionalExpensesBookingRp GetSMSAdditionalExpensesBooking(GetSMSAdditionalExpensesBookingRt pRt) {
            return this.Invoke(_client => _client.GetSMSAdditionalExpensesBooking(pRt));
        }

        public GetSMSLangByAgentCodeInRp GetSMSLangByAgentCodeIn(GetSMSLangByAgentCodeInRt pRt) {
            return this.Invoke(_client => _client.GetSMSLangByAgentCodeIn(pRt));
        }

        public GetSMSTemplateByPrefixRp GetSMSTemplateByPrefix(GetSMSTemplateByPrefixRt pRt) {
            return this.Invoke(_client => _client.GetSMSTemplateByPrefix(pRt));
        }

        public GetAgentSMSPreferenceRp GetAgentSMSPreference(GetAgentSMSPreferenceRt pRt) {
            return this.Invoke(_client => _client.GetAgentSMSPreference(pRt));
        }

        public GetSMSSendToSunPeopleRp GetSMSSendToSunPeople(GetSMSSendToSunPeopleRt pRt) {
            return this.Invoke(_client => _client.GetSMSSendToSunPeople(pRt));
        }

        public GetSMSSendToSunPeopleForInventoryRp GetSMSSendToSunPeopleForInventory(GetSMSSendToSunPeopleForInventoryRt pRt) {
            return this.Invoke(_client => _client.GetSMSSendToSunPeopleForInventory(pRt));
        }

        public CRM_GetUsrSMSTel_ForManageRp CRM_GetUsrSMSTel_ForManage(CRM_GetUsrSMSTel_ForManageRt pRt) {
            return this.Invoke(_client => _client.CRM_GetUsrSMSTel_ForManage(pRt));
        }

        public CRM_GetUsrSMSGroupBySMSTypeRp CRM_GetUsrSMSGroupBySMSType(CRM_GetUsrSMSGroupBySMSTypeRt pRt) {
            return this.Invoke(_client => _client.CRM_GetUsrSMSGroupBySMSType(pRt));
        }

        public string GetFollowUsrToSunPeople(GetFollowUsrToSunPeopleRt pRt) {
            return this.Invoke(_client => _client.GetFollowUsrToSunPeople(pRt));
        }

        public GetAgentAuthTelByCodeInRp GetAgentAuthTelByCodeIn(GetAgentAuthTelByCodeInRt pRt) {
            return this.Invoke(_client => _client.GetAgentAuthTelByCodeIn(pRt));
        }
        #endregion

        #region Event Code
        public GetEventCodeLstRp GetEventCodeLst(GetEventCodeLstRt pRt) {
            return this.Invoke(_client => _client.GetEventCodeLst(pRt));
        }
        #endregion

        #region Document
        public SetDocumentRp SetDocument(SetDocumentRt pRt) {
            return this.Invoke(_client => _client.SetDocument(pRt));
        }

        public GetDocumentByRefTableRp GetDocumentByRefTable(GetDocumentByRefTableRt pRt) {
            return this.Invoke(_client => _client.GetDocumentByRefTable(pRt));
        }
        #endregion

        #region 不達標記錄
        public SetUnqualifiedRp SetUnqualified(SetUnqualifiedRt pRt) {
            return this.Invoke(_client => _client.SetUnqualified(pRt));
        }

        public GetUnqualifiedRp GetUnqualified(GetUnqualifiedRt pRt) {
            return this.Invoke(_client => _client.GetUnqualified(pRt));
        }

        public GetUnqualifiedLstRp GetUnqualifiedLst(GetUnqualifiedLstRt pRt) {
            return this.Invoke(_client => _client.GetUnqualifiedLst(pRt));
        }
        #endregion

        #region Custom Query
        public SetCustomQuery_ShareRp SetCustomQuery(SetCustomQuery_ShareRt pRt) {
            return this.Invoke(_client => _client.SetCustomQuery(pRt));
        }

        public GetCustomQuery_ShareRp GetCustomQuery(GetCustomQuery_ShareRt pRt) {
            return this.Invoke(_client => _client.GetCustomQuery(pRt));
        }

        public GetCustomQueryLst_ShareRp GetCustomQueryLst(GetCustomQueryLst_ShareRt pRt) {
            return this.Invoke(_client => _client.GetCustomQueryLst(pRt));
        }

        public SetCustomQueryColumn_ShareRp SetCustomQueryColumn(SetCustomQueryColumn_ShareRt pRt) {
            return this.Invoke(_client => _client.SetCustomQueryColumn(pRt));
        }

        public GetCustomQueryColumn_ShareRp GetCustomQueryColumn(GetCustomQueryColumn_ShareRt pRt) {
            return this.Invoke(_client => _client.GetCustomQueryColumn(pRt));
        }

        public GetCustomQueryColumnLst_ShareRp GetCustomQueryColumnLst(GetCustomQueryColumnLst_ShareRt pRt) {
            return this.Invoke(_client => _client.GetCustomQueryColumnLst(pRt));
        }

        public SetCustomQueryFilter_ShareRp SetCustomQueryFilter(SetCustomQueryFilter_ShareRt pRt) {
            return this.Invoke(_client => _client.SetCustomQueryFilter(pRt));
        }

        public GetCustomQueryFilter_ShareRp GetCustomQueryFilter(GetCustomQueryFilter_ShareRt pRt) {
            return this.Invoke(_client => _client.GetCustomQueryFilter(pRt));
        }

        public GetCustomQueryFilterLst_ShareRp GetCustomQueryFilterLst(GetCustomQueryFilterLst_ShareRt pRt) {
            return this.Invoke(_client => _client.GetCustomQueryFilterLst(pRt));
        }

        public GetCustomQueryLstByTargetGroup_ShareRp GetCustomQueryLstByTargetGroup(GetCustomQueryLstByTargetGroup_ShareRt pRt) {
            return this.Invoke(_client => _client.GetCustomQueryLstByTargetGroup(pRt));
        }
        #endregion

        #region Booking
        public GetBookingRp GetBooking(GetBookingRt pRt) {
            return this.Invoke(_client => _client.GetBooking(pRt));
        }

        public GetRoomBookingRefNoRp GetRoomBookingRefNo(GetRoomBookingRefNoRt pRt) {
            return this.Invoke(_client => _client.GetRoomBookingRefNo(pRt));
        }

        public GetHotelRequestNoRp GetHotelRequestNo(GetHotelRequestNoRt pRt) {
            return this.Invoke(_client => _client.GetHotelRequestNo(pRt));
        }

        public GetPurchaseLotNoRp GetPurchaseLotNo(GetPurchaseLotNoRt pRt) {
            return this.Invoke(_client => _client.GetPurchaseLotNo(pRt));
        }

        public GetStockSalesRefNoRp GetStockSalesRefNo(GetStockSalesRefNoRt pRt) {
            return this.Invoke(_client => _client.GetStockSalesRefNo(pRt));
        }

        public GetBookingRelatedExpTranLstRp GetBookingRelatedExpTranLst(GetBookingRelatedExpTranLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingRelatedExpTranLst(pRt));
        }
        #endregion

        #region Airport
        public GetAirportLstRp GetAirportLst(GetAirportLstRt pRt) {
            return this.Invoke(_client => _client.GetAirportLst(pRt));
        }
        #endregion

        #region TravelAgency
        public GetTravelAgencyLstRp GetTravelAgencyLst(GetTravelAgencyLstRt pRt) {
            return this.Invoke(_client => _client.GetTravelAgencyLst(pRt));
        }
        #endregion

        #region Complaint
        public GetComplaintRp GetComplaint(GetComplaintRt pRt) {
            return this.Invoke(_client => _client.GetComplaint(pRt));
        }
        #endregion

        #region ServiceCounter
        public GetServiceCounterRp GetServiceCounterLst() {
            return this.Invoke(_client => _client.GetServiceCounterLst());
        }

        public GetServiceCounterDeptTelRp GetServiceCounterDeptTel(GetServiceCounterDeptTelRt pRt) {
            return this.Invoke(_client => _client.GetServiceCounterDeptTel(pRt));
        }
        #endregion

        #region 戶口跟進人
        public GetAgentFollowLstRp GetAgentFollowLst(GetAgentFollowLstRt pRt) {
            return this.Invoke(_client => _client.GetAgentFollowLst(pRt));
        }
        #endregion
    }
}