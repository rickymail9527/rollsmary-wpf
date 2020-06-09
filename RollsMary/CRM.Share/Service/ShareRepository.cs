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
        public GetRoute_ShareRp GetRoute(GetRoute_ShareRt pRt) {
            return this.Invoke(_client => _client.GetRoute(pRt));
        }
        #endregion

        #region TicketCollectionPoint
        public GetTicketCollectionPoint_ShareRp GetTicketCollectionPoint(GetTicketCollectionPoint_ShareRt pRt) {
            return this.Invoke(_client => _client.GetTicketCollectionPoint(pRt));
        }
        #endregion

        #region Voucher
        public GetVoucher_ShareRp GetVoucher(GetVoucher_ShareRt pRt) {
            return this.Invoke(_client => _client.GetVoucher(pRt));
        }
        #endregion

        #region User
        public GetMUsr_ById_ShareRp GetMUsr_ById(GetMUsr_ById_ShareRt pRt) {
            return this.Invoke(_client => _client.GetMUsr_ById(pRt));
        }

        public GetUserByRowIdRp GetUserByRowId(GetUserByRowIdRt pRt) {
            return this.Invoke(_client => _client.GetUserByRowId(pRt));
        }

        public GetUsers_ByDept_ShareRp GetUsers_ByDept(GetUsers_ByDept_ShareRt pRt) {
            return this.Invoke(_client => _client.GetUsers_ByDept(pRt));
        }

        public GetDeptFollowUser_ShareRp GetDeptFollowUser(GetDeptFollowUser_ShareRt pRt) {
            return this.Invoke(_client => _client.GetDeptFollowUser(pRt));
        }
        #endregion

        #region Get Agent/Auth List
        public GetAgentAuthList_AgentCode_ShareRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCode_ShareRt pRt) {
            return this.Invoke(_client => _client.GetAgentAuthList_AgentCode(pRt));
        }

        public GetAgentAuthListDtl_ByAgentCodeIn_ShareRp GetAgentAuthListDtl_ByAgentCodeIn(GetAgentAuthListDtl_ByAgentCodeIn_ShareRt pRt) {
            return this.Invoke(_client => _client.GetAgentAuthListDtl_ByAgentCodeIn(pRt));
        }

        public GetAgentAuthList_ByCName_ShareRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCName_ShareRt pRt) {
            return this.Invoke(_client => _client.GetAgentAuthList_ByCName(pRt));
        }

        public GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt pRt) {
            return this.Invoke(_client => _client.GetAgentAuthList_ByAgentCodeInForPassenger(pRt));
        }
        #endregion

        #region Hotel
        public GetHotel_ShareRp GetHotel(GetHotel_ShareRt pRt) {
            return this.Invoke(_client => _client.GetHotel(pRt));
        }
        #endregion

        #region Task Sheet
        public SetTaskSheet_ShareRp SetTaskSheet(SetTaskSheet_ShareRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetTaskSheet(pRt, pType));
        }

        public GetTaskSheet_ShareRp GetTaskSheet(GetTaskSheet_ShareRt pRt) {
            return this.Invoke(_client => _client.GetTaskSheet(pRt));
        }

        public GetTaskSheetLst_Base_ShareRp GetTaskSheetLst_Base(GetTaskSheetLst_Base_ShareRt pRt) {
            return this.Invoke(_client => _client.GetTaskSheetLst_Base(pRt));
        }

        public GetTaskSheetUsr_ShareRp SetTaskSheetUsr(SetTaskSheetUsr_ShareRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetTaskSheetUsr(pRt, pType));
        }

        public GetTaskSheetUsrLstRp GetTaskSheetUsrLst(GetTaskSheetUsrLstRt pRt) {
            return this.Invoke(_client => _client.GetTaskSheetUsrLst(pRt));
        }

        public GetTaskSheetTypeLst_ShareRp GetTaskSheetTypeLst(GetTaskSheetTypeLst_ShareRt pRt) {
            return this.Invoke(_client => _client.GetTaskSheetTypeLst(pRt));
        }
        #endregion

        #region Travel Package
        public GetTravelPackageList_ShareRp GetTravelPackageList(GetTravelPackageList_ShareRt pRt) {
            return this.Invoke(_client => _client.GetTravelPackageList(pRt));
        }
        #endregion

        #region SMS History
        public GetSMSHistory_ShareRp GetSMSHistory(GetSMSHistory_ShareRt pRt) {
            return this.Invoke(_client => _client.GetSMSHistory(pRt));
        }

        public GetSMSAdditionalExpensesBookingRp GetSMSAdditionalExpensesBooking(GetSMSAdditionalExpensesBookingRt pRt) {
            return this.Invoke(_client => _client.GetSMSAdditionalExpensesBooking(pRt));
        }

        public GetSMSLangByAgentCodeInRp GetSMSLangByAgentCodeIn(GetSMSLangByAgentCodeInRt pRt) {
            return this.Invoke(_client => _client.GetSMSLangByAgentCodeIn(pRt));
        }

        public GetSMSTemplateByPrefix_ShareRp GetSMSTemplateByPrefix(GetSMSTemplateByPrefix_ShareRt pRt) {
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
        public SetDocument_ShareRp SetDocument(SetDocument_ShareRt pRt) {
            return this.Invoke(_client => _client.SetDocument(pRt));
        }

        public GetDocumentByRefTable_ShareRp GetDocumentByRefTable(GetDocumentByRefTable_ShareRt pRt) {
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
        public GetBooking_ShareRp GetBooking(GetBooking_ShareRt pRt) {
            return this.Invoke(_client => _client.GetBooking(pRt));
        }

        public GetRoomBookingRefNoForShareRp GetRoomBookingRefNoForShare(GetRoomBookingRefNoForShareRt pRt) {
            return this.Invoke(_client => _client.GetRoomBookingRefNoForShare(pRt));
        }

        public GetHotelRequestNoForShareRp GetHotelRequestNoForShare(GetHotelRequestNoForShareRt pRt) {
            return this.Invoke(_client => _client.GetHotelRequestNoForShare(pRt));
        }

        public GetPurchaseLotNoForShareRp GetPurchaseLotNoForShare(GetPurchaseLotNoForShareRt pRt) {
            return this.Invoke(_client => _client.GetPurchaseLotNoForShare(pRt));
        }

        public GetStockSalesRefNoForShareRp GetStockSalesRefNoForShare(GetStockSalesRefNoForShareRt pRt) {
            return this.Invoke(_client => _client.GetStockSalesRefNoForShare(pRt));
        }

        public GetBookingRelatedExpTranLstRp GetBookingRelatedExpTranLst(GetBookingRelatedExpTranLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingRelatedExpTranLst(pRt));
        }
        #endregion

        #region Airport
        public GetAirportLstForShareRp GetAirportLst(GetAirportLstForShareRt pRt) {
            return this.Invoke(_client => _client.GetAirportLst(pRt));
        }
        #endregion

        #region TravelAgency
        public GetTravelAgencyList_ShareRp GetTravelAgencyList(GetTravelAgencyList_ShareRt pRt) {
            return this.Invoke(_client => _client.GetTravelAgencyList(pRt));
        }
        #endregion

        #region Complaint
        public GetComplaintForShareRp GetComplaintForShare(GetComplaintForShareRt pRt) {
            return this.Invoke(_client => _client.GetComplaintForShare(pRt));
        }
        #endregion

        #region ServiceCounter
        public GetServiceCounter_ShareRp GetServiceCounterLst() {
            return this.Invoke(_client => _client.GetServiceCounterLst());
        }

        public GetServiceCounterDeptTel_ShareRp GetServiceCounterDeptTel(GetServiceCounterDeptTel_ShareRt pRt) {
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