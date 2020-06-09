using CRM.Share.ShareService;
using RollsMary.Share.Global.Constants;

namespace CRM.Share.Service {
    public interface IShareRepository {
        #region Route
        GetRoute_ShareRp GetRoute(GetRoute_ShareRt pRt);
        #endregion

        #region TicketCollectionPoint
        GetTicketCollectionPoint_ShareRp GetTicketCollectionPoint(GetTicketCollectionPoint_ShareRt pRt);
        #endregion

        #region Voucher
        GetVoucher_ShareRp GetVoucher(GetVoucher_ShareRt pRt);
        #endregion Voucher

        #region User
        GetMUsr_ById_ShareRp GetMUsr_ById(GetMUsr_ById_ShareRt pRt);
        GetUserByRowIdRp GetUserByRowId(GetUserByRowIdRt pRt);
        GetUsers_ByDept_ShareRp GetUsers_ByDept(GetUsers_ByDept_ShareRt pRt);
        GetDeptFollowUser_ShareRp GetDeptFollowUser(GetDeptFollowUser_ShareRt pRt);
        #endregion

        #region Get Agent/Auth List
        GetAgentAuthList_AgentCode_ShareRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCode_ShareRt pRt);
        GetAgentAuthListDtl_ByAgentCodeIn_ShareRp GetAgentAuthListDtl_ByAgentCodeIn(GetAgentAuthListDtl_ByAgentCodeIn_ShareRt pRt);
        GetAgentAuthList_ByCName_ShareRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCName_ShareRt pRt);
        GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt pRt);
        #endregion

        #region Hotel
        GetHotel_ShareRp GetHotel(GetHotel_ShareRt pRt);
        #endregion

        #region Task Sheet
        SetTaskSheet_ShareRp SetTaskSheet(SetTaskSheet_ShareRt pRt, ActionType pType);
        GetTaskSheet_ShareRp GetTaskSheet(GetTaskSheet_ShareRt pRt);
        GetTaskSheetLst_Base_ShareRp GetTaskSheetLst_Base(GetTaskSheetLst_Base_ShareRt pRt);
        GetTaskSheetUsr_ShareRp SetTaskSheetUsr(SetTaskSheetUsr_ShareRt pRt, ActionType pType);
        GetTaskSheetUsrLstRp GetTaskSheetUsrLst(GetTaskSheetUsrLstRt pRt);
        GetTaskSheetTypeLst_ShareRp GetTaskSheetTypeLst(GetTaskSheetTypeLst_ShareRt pRt);
        #endregion

        #region Travel Package
        GetTravelPackageList_ShareRp GetTravelPackageList(GetTravelPackageList_ShareRt pRt);
        #endregion

        #region SMS
        GetSMSHistory_ShareRp GetSMSHistory(GetSMSHistory_ShareRt pRt);
        GetSMSAdditionalExpensesBookingRp GetSMSAdditionalExpensesBooking(GetSMSAdditionalExpensesBookingRt pRt);
        GetSMSLangByAgentCodeInRp GetSMSLangByAgentCodeIn(GetSMSLangByAgentCodeInRt pRt);
        GetSMSTemplateByPrefix_ShareRp GetSMSTemplateByPrefix(GetSMSTemplateByPrefix_ShareRt pRt);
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
        SetDocument_ShareRp SetDocument(SetDocument_ShareRt pRt);
        GetDocumentByRefTable_ShareRp GetDocumentByRefTable(GetDocumentByRefTable_ShareRt pRt);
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
        GetBooking_ShareRp GetBooking(GetBooking_ShareRt pRt);
        GetRoomBookingRefNoForShareRp GetRoomBookingRefNoForShare(GetRoomBookingRefNoForShareRt pRt);
        GetHotelRequestNoForShareRp GetHotelRequestNoForShare(GetHotelRequestNoForShareRt pRt);
        GetPurchaseLotNoForShareRp GetPurchaseLotNoForShare(GetPurchaseLotNoForShareRt pRt);
        GetStockSalesRefNoForShareRp GetStockSalesRefNoForShare(GetStockSalesRefNoForShareRt pRt);
        GetBookingRelatedExpTranLstRp GetBookingRelatedExpTranLst(GetBookingRelatedExpTranLstRt pRt);
        #endregion

        #region Airport
        GetAirportLstForShareRp GetAirportLst(GetAirportLstForShareRt pRt);
        #endregion

        #region TravelAgency
        GetTravelAgencyList_ShareRp GetTravelAgencyList(GetTravelAgencyList_ShareRt pRt);
        #endregion

        #region Complaint
        GetComplaintForShareRp GetComplaintForShare(GetComplaintForShareRt pRt);
        #endregion

        #region ServiceCounter
        GetServiceCounter_ShareRp GetServiceCounterLst();
        GetServiceCounterDeptTel_ShareRp GetServiceCounterDeptTel(GetServiceCounterDeptTel_ShareRt pRt);
        #endregion

        #region 戶口跟進人
        GetAgentFollowLstRp GetAgentFollowLst(GetAgentFollowLstRt pRt);
        #endregion
    }
}