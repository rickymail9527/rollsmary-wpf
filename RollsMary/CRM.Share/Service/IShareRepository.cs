using CRM.Share.ShareService;
using RollsMary.Share.Global.Constants;

namespace CRM.Share.Service {
    public interface IShareRepository {
        #region Route
        GetRouteLstRp GetRouteLst(GetRouteLstRt pRt);
        #endregion

        #region TicketCollectionPoint
        GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt pRt);
        #endregion

        #region Voucher
        GetVoucherRp GetVoucher(GetVoucherRt pRt);
        #endregion Voucher

        #region User
        GetMUsr_ByIdRp GetMUsr_ById(GetMUsr_ByIdRt pRt);
        GetUserByRowIdRp GetUserByRowId(GetUserByRowIdRt pRt);
        GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt);
        GetDeptFollowUserRp GetDeptFollowUser(GetDeptFollowUserRt pRt);
        #endregion

        #region Get Agent/Auth List
        GetAgentAuthList_AgentCodeRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCodeRt pRt);
        GetAgentAuthListDtl_ByAgentCodeInRp GetAgentAuthListDtl_ByAgentCodeIn(GetAgentAuthListDtl_ByAgentCodeInRt pRt);
        GetAgentAuthList_ByCNameRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCNameRt pRt);
        GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt);
        #endregion

        #region Hotel
        GetHotelLstRp GetHotelLst(GetHotelLstRt pRt);
        #endregion

        #region Task Sheet
        SetTaskSheetRp SetTaskSheet(SetTaskSheetRt pRt, ActionType pType);
        GetTaskSheetRp GetTaskSheet(GetTaskSheetRt pRt);
        GetTaskSheetLst_BaseRp GetTaskSheetLst_Base(GetTaskSheetLst_BaseRt pRt);
        GetTaskSheetUsrRp SetTaskSheetUsr(SetTaskSheetUsrRt pRt, ActionType pType);
        GetTaskSheetUsrLstRp GetTaskSheetUsrLst(GetTaskSheetUsrLstRt pRt);
        GetTaskSheetTypeLstRp GetTaskSheetTypeLst(GetTaskSheetTypeLstRt pRt);
        #endregion

        #region Travel Package
        GetTravelPackageListRp GetTravelPackageList(GetTravelPackageListRt pRt);
        #endregion

        #region SMS
        GetSMSHistoryRp GetSMSHistory(GetSMSHistoryRt pRt);
        GetSMSAdditionalExpensesBookingRp GetSMSAdditionalExpensesBooking(GetSMSAdditionalExpensesBookingRt pRt);
        GetSMSLangByAgentCodeInRp GetSMSLangByAgentCodeIn(GetSMSLangByAgentCodeInRt pRt);
        GetSMSTemplateByPrefixRp GetSMSTemplateByPrefix(GetSMSTemplateByPrefixRt pRt);
        GetAgentSMSPreferenceRp GetAgentSMSPreference(GetAgentSMSPreferenceRt pRt);
        GetSMSSendToSunPeopleRp GetSMSSendToSunPeople(GetSMSSendToSunPeopleRt pRt);
        GetSMSSendToSunPeopleForInventoryRp GetSMSSendToSunPeopleForInventory(GetSMSSendToSunPeopleForInventoryRt pRt);
        CRM_GetUsrSMSTel_ForManageRp CRM_GetUsrSMSTel_ForManage(CRM_GetUsrSMSTel_ForManageRt pRt);
        CRM_GetUsrSMSGroupBySMSTypeRp CRM_GetUsrSMSGroupBySMSType(CRM_GetUsrSMSGroupBySMSTypeRt pRt);
        string GetFollowUsrToSunPeople(GetFollowUsrToSunPeopleRt pRt);
        GetAgentAuthTelByCodeInRp GetAgentAuthTelByCodeIn(GetAgentAuthTelByCodeInRt pRt);
        #endregion

        #region Event Code
        GetEventCodeLstRp GetEventCodeLst(GetEventCodeLstRt pRt);
        #endregion

        #region Document
        SetDocumentRp SetDocument(SetDocumentRt pRt);
        GetDocumentByRefTableRp GetDocumentByRefTable(GetDocumentByRefTableRt pRt);
        #endregion

        #region 不達標記錄
        SetUnqualifiedRp SetUnqualified(SetUnqualifiedRt pRt);
        GetUnqualifiedRp GetUnqualified(GetUnqualifiedRt pRt);
        GetUnqualifiedLstRp GetUnqualifiedLst(GetUnqualifiedLstRt pRt);
        #endregion

        #region Custom Query
        SetCustomQuery_ShareRp SetCustomQuery(SetCustomQuery_ShareRt pRt);
        GetCustomQuery_ShareRp GetCustomQuery(GetCustomQuery_ShareRt pRt);
        GetCustomQueryLst_ShareRp GetCustomQueryLst(GetCustomQueryLst_ShareRt pRt);
        SetCustomQueryColumn_ShareRp SetCustomQueryColumn(SetCustomQueryColumn_ShareRt pRt);
        GetCustomQueryColumn_ShareRp GetCustomQueryColumn(GetCustomQueryColumn_ShareRt pRt);
        GetCustomQueryColumnLst_ShareRp GetCustomQueryColumnLst(GetCustomQueryColumnLst_ShareRt pRt);
        SetCustomQueryFilter_ShareRp SetCustomQueryFilter(SetCustomQueryFilter_ShareRt pRt);
        GetCustomQueryFilter_ShareRp GetCustomQueryFilter(GetCustomQueryFilter_ShareRt pRt);
        GetCustomQueryFilterLst_ShareRp GetCustomQueryFilterLst(GetCustomQueryFilterLst_ShareRt pRt);
        GetCustomQueryLstByTargetGroup_ShareRp GetCustomQueryLstByTargetGroup(GetCustomQueryLstByTargetGroup_ShareRt pRt);
        #endregion

        #region Booking
        GetBookingRp GetBooking(GetBookingRt pRt);
        GetRoomBookingRefNoRp GetRoomBookingRefNo(GetRoomBookingRefNoRt pRt);
        GetHotelRequestNoRp GetHotelRequestNo(GetHotelRequestNoRt pRt);
        GetPurchaseLotNoRp GetPurchaseLotNo(GetPurchaseLotNoRt pRt);
        GetStockSalesRefNoRp GetStockSalesRefNo(GetStockSalesRefNoRt pRt);
        GetBookingRelatedExpTranLstRp GetBookingRelatedExpTranLst(GetBookingRelatedExpTranLstRt pRt);
        #endregion

        #region Airport
        GetAirportLstRp GetAirportLst(GetAirportLstRt pRt);
        #endregion

        #region TravelAgency
        GetTravelAgencyLstRp GetTravelAgencyLst(GetTravelAgencyLstRt pRt);
        #endregion

        #region Complaint
        GetComplaintRp GetComplaint(GetComplaintRt pRt);
        #endregion

        #region ServiceCounter
        GetServiceCounterRp GetServiceCounterLst();
        GetServiceCounterDeptTelRp GetServiceCounterDeptTel(GetServiceCounterDeptTelRt pRt);
        #endregion

        #region 戶口跟進人
        GetAgentFollowLstRp GetAgentFollowLst(GetAgentFollowLstRt pRt);
        #endregion
    }
}