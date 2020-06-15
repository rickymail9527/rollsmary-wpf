using CRM.Data.RequestModels.Share;
using CRM.Wcf.Behaviors;
using CRM.Wcf.ResponseModels.Share;
using RollsMary.Share.Global.Constants;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace CRM.Wcf.Interfaces {
    [ServiceContract]
    public interface IShareService {
        #region Route
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRouteLst")]
        GetRouteLstRp GetRouteLst(GetRouteLstRt pRt);
        #endregion

        #region TicketCollectionPoint
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTicketCollectionPoint")]
        GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt pRt);
        #endregion

        #region Voucher
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVoucher")]
        GetVoucherRp GetVoucher(GetVoucherRt pRt);
        #endregion

        #region User
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMUsr_ById")]
        GetMUsr_ByIdRp GetMUsr_ById(GetMUsr_ByIdRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUserByRowId")]
        GetUserByRowIdRp GetUserByRowId(GetUserByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsers_ByDept")]
        GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptFollowUser")]
        GetDeptFollowUserRp GetDeptFollowUser(GetDeptFollowUserRt pRt);
        #endregion

        #region Get Agent/Auth List
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthList_AgentCode")]
        GetAgentAuthList_AgentCodeRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthListDtl_ByAgentCodeIn")]
        GetAgentAuthListDtl_ByAgentCodeInRp GetAgentAuthListDtl_ByAgentCodeIn(GetAgentAuthListDtl_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthList_ByCName")]
        GetAgentAuthList_ByCNameRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCNameRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthList_ByAgentCodeInForPassenger")]
        GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt rt);
        #endregion

        #region Hotel
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelLst")]
        GetHotelLstRp GetHotelLst(GetHotelLstRt pRt);
        #endregion

        #region Task Sheet
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTaskSheet")]
        SetTaskSheetRp SetTaskSheet(SetTaskSheetRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTaskSheet")]
        GetTaskSheetRp GetTaskSheet(GetTaskSheetRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTaskSheetLst_Base")]
        GetTaskSheetLst_BaseRp GetTaskSheetLst_Base(GetTaskSheetLst_BaseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTaskSheetUsr")]
        GetTaskSheetUsrRp SetTaskSheetUsr(SetTaskSheetUsrRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTaskSheetUsrLst")]
        GetTaskSheetUsrLstRp GetTaskSheetUsrLst(GetTaskSheetUsrLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTaskSheetTypeLst")]
        GetTaskSheetTypeLstRp GetTaskSheetTypeLst(GetTaskSheetTypeLstRt pRt);
        #endregion

        #region Travel Package
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelPackageList")]
        GetTravelPackageListRp GetTravelPackageList(GetTravelPackageListRt pRt);
        #endregion

        #region SMS 
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSHistory")]
        GetSMSHistoryRp GetSMSHistory(GetSMSHistoryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSAdditionalExpensesBooking")]
        GetSMSAdditionalExpensesBookingRp GetSMSAdditionalExpensesBooking(GetSMSAdditionalExpensesBookingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSLangByAgentCodeIn")]
        GetSMSLangByAgentCodeInRp GetSMSLangByAgentCodeIn(GetSMSLangByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSTemplateByPrefix")]
        GetSMSTemplateByPrefixRp GetSMSTemplateByPrefix(GetSMSTemplateByPrefixRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentSMSPreference")]
        GetAgentSMSPreferenceRp GetAgentSMSPreference(GetAgentSMSPreferenceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSSendToSunPeople")]
        GetSMSSendToSunPeopleRp GetSMSSendToSunPeople(GetSMSSendToSunPeopleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSSendToSunPeopleForInventory")]
        GetSMSSendToSunPeopleForInventoryRp GetSMSSendToSunPeopleForInventory(GetSMSSendToSunPeopleForInventoryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CRM_GetUsrSMSTel_ForManage")]
        CRM_GetUsrSMSTel_ForManageRp CRM_GetUsrSMSTel_ForManage(CRM_GetUsrSMSTel_ForManageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CRM_GetUsrSMSGroupBySMSType")]
        CRM_GetUsrSMSGroupBySMSTypeRp CRM_GetUsrSMSGroupBySMSType(CRM_GetUsrSMSGroupBySMSTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFollowUsrToSunPeople")]
        string GetFollowUsrToSunPeople(GetFollowUsrToSunPeopleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthTelByCodeIn")]
        GetAgentAuthTelByCodeInRp GetAgentAuthTelByCodeIn(GetAgentAuthTelByCodeInRt pRt);
        #endregion

        #region Event Code
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEventCodeLst")]
        GetEventCodeLstRp GetEventCodeLst(GetEventCodeLstRt pRt);
        #endregion

        #region Document
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDocument")]
        SetDocumentRp SetDocument(SetDocumentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByRefTable")]
        GetDocumentByRefTableRp GetDocumentByRefTable(GetDocumentByRefTableRt pRt);
        #endregion

        #region Unqualified
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUnqualified")]
        SetUnqualifiedRp SetUnqualified(SetUnqualifiedRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUnqualified")]
        GetUnqualifiedRp GetUnqualified(GetUnqualifiedRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUnqualifiedLst")]
        GetUnqualifiedLstRp GetUnqualifiedLst(GetUnqualifiedLstRt pRt);
        #endregion

        #region Custom Query
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomQuery")]
        SetCustomQuery_ShareRp SetCustomQuery(SetCustomQuery_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomQuery")]
        GetCustomQuery_ShareRp GetCustomQuery(GetCustomQuery_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomQueryLst")]
        GetCustomQueryLst_ShareRp GetCustomQueryLst(GetCustomQueryLst_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomQueryColumn")]
        SetCustomQueryColumn_ShareRp SetCustomQueryColumn(SetCustomQueryColumn_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomQueryColumn")]
        GetCustomQueryColumn_ShareRp GetCustomQueryColumn(GetCustomQueryColumn_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomQueryColumnLst")]
        GetCustomQueryColumnLst_ShareRp GetCustomQueryColumnLst(GetCustomQueryColumnLst_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomQueryFilter")]
        SetCustomQueryFilter_ShareRp SetCustomQueryFilter(SetCustomQueryFilter_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomQueryFilter")]
        GetCustomQueryFilter_ShareRp GetCustomQueryFilter(GetCustomQueryFilter_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomQueryFilterLst")]
        GetCustomQueryFilterLst_ShareRp GetCustomQueryFilterLst(GetCustomQueryFilterLst_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomQueryLstByTargetGroup")]
        GetCustomQueryLstByTargetGroup_ShareRp GetCustomQueryLstByTargetGroup(GetCustomQueryLstByTargetGroup_ShareRt pRt);
        #endregion

        #region Booking
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBooking")]
        GetBookingRp GetBooking(GetBookingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomBookingRefNo")]
        GetRoomBookingRefNoRp GetRoomBookingRefNo(GetRoomBookingRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRequestNo")]
        GetHotelRequestNoRp GetHotelRequestNo(GetHotelRequestNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPurchaseLotNo")]
        GetPurchaseLotNoRp GetPurchaseLotNo(GetPurchaseLotNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockSalesRefNo")]
        GetStockSalesRefNoRp GetStockSalesRefNo(GetStockSalesRefNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingRelatedExpTranLst")]
        GetBookingRelatedExpTranLstRp GetBookingRelatedExpTranLst(GetBookingRelatedExpTranLstRt pRt);
        #endregion

        #region Airport
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAirportLst")]
        GetAirportLstRp GetAirportLst(GetAirportLstRt pRt);
        #endregion

        #region TravelAgency
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelAgencyLst")]
        GetTravelAgencyLstRp GetTravelAgencyLst(GetTravelAgencyLstRt pRt);
        #endregion

        #region Complaint
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetComplaint")]
        GetComplaintRp GetComplaint(GetComplaintRt pRt);
        #endregion

        #region ServiceCounter
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounterLst")]
        GetServiceCounterRp GetServiceCounterLst();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounterDeptTel")]
        GetServiceCounterDeptTelRp GetServiceCounterDeptTel(GetServiceCounterDeptTelRt pRt);
        #endregion

        #region 戶口跟進人
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowLst")]
        GetAgentFollowLstRp GetAgentFollowLst(GetAgentFollowLstRt pRt);
        #endregion
    }
}
