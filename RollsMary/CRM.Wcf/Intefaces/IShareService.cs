using CRM.Data.RequestModels.Share;
using CRM.Wcf.Behaviors;
using CRM.Wcf.ResponseModels.Share;
using RollsMary.Share.Global.Constants;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace CRM.Wcf.Interfaces {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IShareService" in both code and config file together.
    [ServiceContract]
    public interface IShareService {

        #region Route

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoute")]
        GetRoute_ShareRp GetRoute(GetRoute_ShareRt pRt);

        #endregion

        #region PersonTravelDoc
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonTravelDoc")]
        GetPersonTravelDoc_ShareRp GetPersonTravelDoc(GetPersonTravelDoc_ShareRt pRt);

        #endregion

        #region TicketCollectionPoint

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTicketCollectionPoint")]
        GetTicketCollectionPoint_ShareRp GetTicketCollectionPoint(GetTicketCollectionPoint_ShareRt pRt);

        #endregion

        #region Voucher
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVoucher")]
        GetVoucher_ShareRp GetVoucher(GetVoucher_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetVoucher")]
        SetVoucher_ShareRp SetVoucher(SetVoucher_ShareRt pRt, ActionType type);
        #endregion

        #region RollyMary Company LineGroup
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCmpyLineGrp")]
        GetCmpLineGrp_ShareRp GetCmpyLineGrp();
        #endregion

        #region mUSER
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMUsr_ById")]
        GetMUsr_ById_ShareRp GetMUsr_ById(GetMUsr_ById_ShareRt rt);
        #endregion

        #region Agent/Auth
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthList_ByAgentCodeInForPassenger")]
        GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt rt);

        #endregion

        #region Hotel
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRecord")]
        GetHotel_ShareRp GetHotel(GetHotel_ShareRt pRt);
        #endregion

        #region RoomAllotment
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomAllotmentRecord")]
        GetRoomAllotment_ShareRp GetRoomAllotment(GetRoomAllotment_ShareRt pRt);
        #endregion

        #region Agent Auth list
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthList_AgentCode")]
        GetAgentAuthList_AgentCode_ShareRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCode_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthList_AgentCode")]
        GetAgentAuthList_ByCName_ShareRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCName_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthLists")]
        GetAgentAuthLists_ShareRp GetAgentAuthLists(string pwLangCd);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthListDtl_ByAgentCodeIn")]
        GetAgentAuthListDtl_ByAgentCodeIn_ShareRp GetAgentAuthListDtl_ByAgentCodeIn(GetAgentAuthListDtl_ByAgentCodeIn_ShareRt pRt);
        #endregion

        #region Service Counter Dept users
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUserByRowId")]
        GetUserByRowIdRp GetUserByRowId(GetUserByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsers_ByDept")]
        GetUsers_ByDept_ShareRp GetUsers_ByDept(GetUsers_ByDept_ShareRt pRt);
        #endregion

        #region Document
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCRMDocument")]
        SetDocument_ShareRp SetCRMDocument(SetDocument_ShareRt pRt); //ReverseProxy

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCRMDocumentByRowID")]
        GetDocumentByRowId_ShareRp GetCRMDocumentByRowID(GetDocumentByRowId_ShareRt pRt);
        #endregion

        #region Show Ticket Settings

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShow")]
        GetShow_ShareRp GetShow(GetShow_ShareRt pRt);

        #endregion

        #region Shift Details
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftDetails")]
        GetShiftDetails_ShareRp GetShiftDetails(GetShiftDetails_ShareRt pRt);
        #endregion

        #region Uc Task Sheet 工作日誌
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTaskSheetLst_Base")]
        GetTaskSheetLst_Base_ShareRp GetTaskSheetLst_Base(GetTaskSheetLst_Base_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTaskSheet")]
        GetTaskSheet_ShareRp GetTaskSheet(GetTaskSheet_ShareRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTaskSheetTypeLst")]
        CRM.Wcf.ResponseModels.Share.GetTaskSheetTypeLst_ShareRp GetTaskSheetTypeLst(CRM.Data.RequestModels.Share.GetTaskSheetTypeLst_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTaskSheet")]
        SetTaskSheet_ShareRp SetTaskSheet(SetTaskSheet_ShareRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTaskSheetType")]
        ResponseModels.Share.GetTaskSheetType_ShareRp GetTaskSheetType(Data.RequestModels.Share.GetTaskSheetType_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTaskSheetUsr")]
        ResponseModels.Share.GetTaskSheetUsr_ShareRp SetTaskSheetUsr(Data.RequestModels.Share.SetTaskSheetUsr_ShareRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTaskSheetUsrLst")]
        ResponseModels.Share.GetTaskSheetUsrLstRp GetTaskSheetUsrLst(GetTaskSheetUsrLstRt pRt);
        #endregion

        #region Restaurant Setting

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRestaurantSettingByName")]
        GetRestaurantSettingByName_ShareRp GetRestaurantSettingByName(GetRestaurantSettingByName_ShareRt pRt);

        #endregion

        #region Account Owner/Authorizer

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptFollowUsers")]
        GetDeptFollowUser_ShareRp GetDeptFollowUsers(GetDeptFollowUser_ShareRt pRt);

        #endregion

        #region Travel Package
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelPackageList")]
        GetTravelPackageList_ShareRp GetTravelPackageList(GetTravelPackageList_ShareRt pRt);
        #endregion

        #region SMS 
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSHistory")]
        GetSMSHistory_ShareRp GetSMSHistory(GetSMSHistory_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSAdditionalExpensesBooking")]
        GetSMSAdditionalExpensesBookingRp GetSMSAdditionalExpensesBooking(GetSMSAdditionalExpensesBookingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSLangByAgentCodeIn")]
        GetSMSLangByAgentCodeInRp GetSMSLangByAgentCodeIn(GetSMSLangByAgentCodeInRt pRt);
        #endregion

        #region SMS Template By Prefix
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSTemplateByPrefix")]
        GetSMSTemplateByPrefix_ShareRp GetSMSTemplateByPrefix(GetSMSTemplateByPrefix_ShareRt pRt);
        #endregion

        #region Agent SMS Preference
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
        [WebInvoke(Method = "POST", UriTemplate = "/GetFollowUsrToSunPeople")]
        string GetFollowUsrToSunPeople(GetFollowUsrToSunPeopleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFollowUsrVIPToSunPeople")]
        string GetFollowUsrVIPToSunPeople(GetFollowUsrVIPToSunPeopleRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthTelByCodeIn")]
        GetAgentAuthTelByCodeInRp GetAgentAuthTelByCodeIn(GetAgentAuthTelByCodeInRt pRt);
        #endregion

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEventCodeList")]
        GetEventCodeList_ShareRp GetEventCodeList(GetEventCodeList_ShareRt pRt);

        #region UcDocument
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByRefTable")]
        GetDocumentByRefTable_ShareRp GetDocumentByRefTable(GetDocumentByRefTable_ShareRt pRt);
        #endregion

        #region Complaint
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompByUser")]
        GetCompByUser_ShareRp GetCompByUser(GetCompByUser_ShareRt pRt);
        #endregion

        #region Unqualified
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUnqualifiedLst")]
        GetUnqualifiedLstRp GetUnqualifiedLst(GetUnqualifiedLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUnqualified")]
        GetUnqualifiedRp GetUnqualified(GetUnqualifiedRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUnqualified")]
        SetUnqualifiedRp SetUnqualified(SetUnqualifiedRt pRt);
        #endregion

        #region Custom Query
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
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomQuery")]
        SetCustomQuery_ShareRp SetCustomQuery(SetCustomQuery_ShareRt pRt);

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
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomQueryColumn")]
        SetCustomQueryColumn_ShareRp SetCustomQueryColumn(SetCustomQueryColumn_ShareRt pRt);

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
        [WebInvoke(Method = "POST", UriTemplate = "/SetCustomQueryFilter")]
        SetCustomQueryFilter_ShareRp SetCustomQueryFilter(SetCustomQueryFilter_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCustomQueryLstByTargetGroup")]
        GetCustomQueryLstByTargetGroup_ShareRp GetCustomQueryLstByTargetGroup(GetCustomQueryLstByTargetGroup_ShareRt pRt);
        #endregion

        #region Booking Related Expenses Transaction
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingRelatedExpTranLst")]
        GetBookingRelatedExpTranLstRp GetBookingRelatedExpTranLst(GetBookingRelatedExpTranLstRt pRt);
        #endregion

        #region Booking
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBooking")]
        GetBooking_ShareRp GetBooking(GetBooking_ShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomBookingRefNoForShare")]
        GetRoomBookingRefNoForShareRp GetRoomBookingRefNoForShare(GetRoomBookingRefNoForShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRequestNoForShare")]
        GetHotelRequestNoForShareRp GetHotelRequestNoForShare(GetHotelRequestNoForShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPurchaseLotNoForShare")]
        GetPurchaseLotNoForShareRp GetPurchaseLotNoForShare(GetPurchaseLotNoForShareRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetStockSalesRefNoForShare")]
        GetStockSalesRefNoForShareRp GetStockSalesRefNoForShare(GetStockSalesRefNoForShareRt pRt);
        #endregion

        #region get static AirportList
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAirportList")]
        GetAirportListForShareRp GetAirportList(GetAirportListForShareRt pRt);
        #endregion

        #region get mary sms tel for manager
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CRM_GetUsrSMSTel_ForManage")]
        CRM_GetUsrSMSTel_ForManageRp CRM_GetUsrSMSTel_ForManage(CRM_GetUsrSMSTel_ForManageRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CRM_GetUsrSMSGroupBySMSType")]
        CRM_GetUsrSMSGroupBySMSTypeRp CRM_GetUsrSMSGroupBySMSType(CRM_GetUsrSMSGroupBySMSTypeRt pRt);
        #endregion

        #region GetTravelAgencyList
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelAgencyList")]
        GetTravelAgencyList_ShareRp GetTravelAgencyList(GetTravelAgencyList_ShareRt pRt);
        #endregion

        #region Complaint
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetComplaintForShare")]
        GetComplaintForShareRp GetComplaintForShare(GetComplaintForShareRt pRt);
        #endregion

        #region GetServiceCounter
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounterList")]
        GetServiceCounter_ShareRp GetServiceCounterList();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounterDeptTel")]
        GetServiceCounterDeptTel_ShareRp GetServiceCounterDeptTel(GetServiceCounterDeptTel_ShareRt pRt);
        #endregion

        #region 戶口跟進人
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowLst")]
        GetAgentFollowLstRp GetAgentFollowLst(GetAgentFollowLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CRM_GetSMSAgentFollowTel")]
        CRM_GetSMSAgentFollowTelRp CRM_GetSMSAgentFollowTel(CRM_GetSMSAgentFollowTelRt pRt);
        #endregion

        #region Golf Course
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetGolfCourseList")]
        GetGolfCourseListForShareRp GetGolfCourseList(GetGolfCourseListForShareRt pRt);
        #endregion
    }
}
