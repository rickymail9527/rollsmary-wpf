using CRM.Share.ShareService;
using RollsMary.Share.Global.Constants;
using System.Threading.Tasks;

namespace CRM.Share.Service {

    public interface IShareRepository {

        #region Route

        Task<GetRoute_ShareRp> GetRouteAsync(GetRoute_ShareRt GetVoucherRt);

        GetRoute_ShareRp GetRoute(GetRoute_ShareRt GetVoucherRt);

        #endregion Route

        #region PersonTravelDoc

        Task<GetPersonTravelDoc_ShareRp> GetPersonTravelDocAsync(GetPersonTravelDoc_ShareRt GetPersonTravelDocRt);

        #endregion PersonTravelDoc

        #region TicketCollectionPoint

        Task<GetTicketCollectionPoint_ShareRp> GetTicketCollectionPointAsync(GetTicketCollectionPoint_ShareRt GetTicketCollectionPointRt);

        GetTicketCollectionPoint_ShareRp GetTicketCollectionPoint(GetTicketCollectionPoint_ShareRt GetTicketCollectionPointRt);

        #endregion TicketCollectionPoint

        #region Voucher

        GetVoucher_ShareRp GetVoucher(GetVoucher_ShareRt GetVoucherRt);

        SetVoucher_ShareRp SetVoucher(SetVoucher_ShareRt SetVoucher_ShareRt, ActionType type);

        #endregion Voucher

        #region

        GetCmpLineGrp_ShareRp GetCmpLineGrp();

        #endregion

        #region mUSER

        GetMUsr_ById_ShareRp GetMUsr_ById(GetMUsr_ById_ShareRt pRt);

        #endregion`

        #region Get Agent/Auth List

        GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt pRt);

        Task<GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp> GetAgentAuthList_ByAgentCodeInForPassengerAsync(GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt pRt);

        #endregion

        #region Hotel

        Task<GetHotel_ShareRp> GetHotelAsync(GetHotel_ShareRt GetHotelRt);

        GetHotel_ShareRp GetHotel(GetHotel_ShareRt GetHotelRt);

        #endregion

        #region RoomAllotment

        Task<GetRoomAllotment_ShareRp> GetRoomAllotmentAsync(GetRoomAllotment_ShareRt GetRoomAllotmentRt);

        GetRoomAllotment_ShareRp GetRoomAllotment(GetRoomAllotment_ShareRt GetRoomAllotmentRt);

        #endregion

        #region Agent Auth List

        GetAgentAuthList_AgentCode_ShareRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCode_ShareRt pRt);

        GetAgentAuthList_ByCName_ShareRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCName_ShareRt pRt);

        GetAgentAuthListDtl_ByAgentCodeIn_ShareRp GetAgentAuthListDtl_ByAgentCodeIn(GetAgentAuthListDtl_ByAgentCodeIn_ShareRt pRt);

        #endregion

        #region Service Counter Dept users
        GetUserByRowIdRp GetUserByRowId(GetUserByRowIdRt pRt);

        GetUsers_ByDept_ShareRp GetUsers_ByDept(GetUsers_ByDept_ShareRt pRt);

        #endregion

        #region Document

        SetDocument_ShareRp SetDocument(SetDocument_ShareRt pSetDocumentRt);

        Task<SetDocument_ShareRp> SetDocumentAsync(SetDocument_ShareRt pSetDocumentRt);

        GetDocumentByRowId_ShareRp GetDocumentByRowID(GetDocumentByRowId_ShareRt pGetDocumentByRowIDRt);

        #endregion

        #region Show Ticket Setting

        Task<GetShow_ShareRp> GetShowAsync(GetShow_ShareRt GetTicketRt);

        GetShow_ShareRp GetShow(GetShow_ShareRt GetTicketRt);

        #endregion

        #region Shift Details

        Task<GetShiftDetails_ShareRp> GetShiftDetailsAsync(GetShiftDetails_ShareRt GetShiftDetailsRt);

        #endregion

        #region Uc Task Sheet 工作日誌

        GetTaskSheetLst_Base_ShareRp GetTaskSheetLst_Base(GetTaskSheetLst_Base_ShareRt GetTaskSheetLst_BaseRt);

        Task<GetTaskSheetLst_Base_ShareRp> GetTaskSheetLst_BaseAsync(GetTaskSheetLst_Base_ShareRt GetTaskSheetLst_BaseRt);

        SetTaskSheet_ShareRp SetTaskSheet(SetTaskSheet_ShareRt SetTaskSheet_ShareRt, ActionType pType);

        Task<SetTaskSheet_ShareRp> SetTaskSheetAsync(SetTaskSheet_ShareRt SetTaskSheet_ShareRt, ActionType pType);

        GetTaskSheet_ShareRp GetTaskSheet(GetTaskSheet_ShareRt GetTaskSheetRt);

        Task<GetTaskSheet_ShareRp> GetTaskSheetAsync(GetTaskSheet_ShareRt GetTaskSheetRt);

        GetTaskSheetType_ShareRp GetTaskSheetType(GetTaskSheetType_ShareRt pRt);

        Task<GetTaskSheetType_ShareRp> GetTaskSheetTypeAsync(GetTaskSheetType_ShareRt pRt);

        GetTaskSheetUsr_ShareRp SetTaskSheetUsr(SetTaskSheetUsr_ShareRt SetTaskSheet_ShareRt, ActionType pType);

        GetTaskSheetUsrLstRp GetTaskSheetUsrLst(GetTaskSheetUsrLstRt GetTaskSheetUsrRt);
        #endregion

        #region Task Sheet Type

        GetTaskSheetTypeLst_ShareRp GetTaskSheetTypeLst(GetTaskSheetTypeLst_ShareRt GetTaskSheetTypeLstRt);

        Task<GetTaskSheetTypeLst_ShareRp> GetTaskSheetTypeLstAsync(GetTaskSheetTypeLst_ShareRt GetTaskSheetTypeLstRt);

        #endregion

        #region Restaurant Setting

        GetRestaurantSettingByName_ShareRp GetRestaurantSettingByName(GetRestaurantSettingByName_ShareRt pGetRestaurantSettingByNameRt);

        #endregion

        #region Account Owner/Authorizer

        GetDeptFollowUser_ShareRp GetDeptFollowUsers(GetDeptFollowUser_ShareRt pRt);

        #endregion

        #region Travel Package

        GetTravelPackageList_ShareRp GetTravelPackageList(GetTravelPackageList_ShareRt pRt);

        #endregion

        #region SMS History

        GetSMSHistory_ShareRp GetSMSHistory(GetSMSHistory_ShareRt pRt);

        GetSMSAdditionalExpensesBookingRp GetSMSAdditionalExpensesBooking(GetSMSAdditionalExpensesBookingRt pRt);

        GetSMSLangByAgentCodeInRp GetSMSLangByAgentCodeIn(GetSMSLangByAgentCodeInRt pRt);

        #endregion

        #region SMS Template By Prefix

        GetSMSTemplateByPrefix_ShareRp GetSMSTemplateByPrefix(GetSMSTemplateByPrefix_ShareRt pRt);

        #endregion

        #region Agent SMS Preference 
        GetAgentSMSPreferenceRp GetAgentSMSPreference(GetAgentSMSPreferenceRt pRt);

        GetSMSSendToSunPeopleRp GetSMSSendToSunPeople(GetSMSSendToSunPeopleRt pRt);

        GetSMSSendToSunPeopleForInventoryRp GetSMSSendToSunPeopleForInventory(GetSMSSendToSunPeopleForInventoryRt pRt);

        string GetFollowUsrToSunPeople(GetFollowUsrToSunPeopleRt pRt);

        string GetFollowUsrVIPToSunPeople(GetFollowUsrVIPToSunPeopleRt pRt);

        GetAgentAuthTelByCodeInRp GetAgentAuthTelByCodeIn(GetAgentAuthTelByCodeInRt pRt);
        #endregion

        #region Event Code

        Task<GetEventCodeList_ShareRp> GetEventCodeListAsync(GetEventCodeList_ShareRt pRt);

        GetEventCodeList_ShareRp GetEventCodeList(GetEventCodeList_ShareRt pRt);

        #endregion

        #region UcDocument

        GetDocumentByRefTable_ShareRp GetDocumentByRefTable(GetDocumentByRefTable_ShareRt pRt);

        Task<GetDocumentByRefTable_ShareRp> GetDocumentByRefTableAsync(GetDocumentByRefTable_ShareRt pRt);

        #endregion

        #region Complaint

        GetCompByUser_ShareRp GetCompByUser(GetCompByUser_ShareRt pRt);

        #endregion

        #region 不達標記錄

        GetUnqualifiedLstRp GetUnqualifiedLst(GetUnqualifiedLstRt pRt);

        Task<GetUnqualifiedLstRp> GetUnqualifiedLstAsync(GetUnqualifiedLstRt pRt);

        GetUnqualifiedRp GetUnqualified(GetUnqualifiedRt pRt);

        Task<GetUnqualifiedRp> GetUnqualifiedAsync(GetUnqualifiedRt pRt);

        SetUnqualifiedRp SetUnqualified(SetUnqualifiedRt pRt);

        Task<SetUnqualifiedRp> SetUnqualifiedAsync(SetUnqualifiedRt pRt);

        #endregion

        #region Custom Query

        GetCustomQuery_ShareRp GetCustomQuery(GetCustomQuery_ShareRt pRt);

        GetCustomQueryLst_ShareRp GetCustomQueryLst(GetCustomQueryLst_ShareRt pRt);

        SetCustomQuery_ShareRp SetCustomQuery(SetCustomQuery_ShareRt pRt);

        GetCustomQueryColumn_ShareRp GetCustomQueryColumn(GetCustomQueryColumn_ShareRt pRt);

        GetCustomQueryColumnLst_ShareRp GetCustomQueryColumnLst(GetCustomQueryColumnLst_ShareRt pRt);

        SetCustomQueryColumn_ShareRp SetCustomQueryColumn(SetCustomQueryColumn_ShareRt pRt);

        GetCustomQueryFilter_ShareRp GetCustomQueryFilter(GetCustomQueryFilter_ShareRt pRt);

        GetCustomQueryFilterLst_ShareRp GetCustomQueryFilterLst(GetCustomQueryFilterLst_ShareRt pRt);

        SetCustomQueryFilter_ShareRp SetCustomQueryFilter(SetCustomQueryFilter_ShareRt pRt);

        GetCustomQueryLstByTargetGroup_ShareRp GetCustomQueryLstByTargetGroup(GetCustomQueryLstByTargetGroup_ShareRt pRt);

        #endregion

        #region Booking Related Expenses Transaction
        GetBookingRelatedExpTranLstRp GetBookingRelatedExpTranLst(GetBookingRelatedExpTranLstRt pRt);
        #endregion

        #region Booking
        GetBooking_ShareRp GetBooking(GetBooking_ShareRt pRt);

        GetRoomBookingRefNoForShareRp GetRoomBookingRefNoForShare(GetRoomBookingRefNoForShareRt pRt);

        GetHotelRequestNoForShareRp GetHotelRequestNoForShare(GetHotelRequestNoForShareRt pRt);

        GetPurchaseLotNoForShareRp GetPurchaseLotNoForShare(GetPurchaseLotNoForShareRt pRt);

        GetStockSalesRefNoForShareRp GetStockSalesRefNoForShare(GetStockSalesRefNoForShareRt pRt);
        #endregion

        #region get static AirportList
        GetAirportListForShareRp GetAirportList(GetAirportListForShareRt pRt);
        #endregion

        #region 
        CRM_GetUsrSMSTel_ForManageRp CRM_GetUsrSMSTel_ForManage(CRM_GetUsrSMSTel_ForManageRt pRt);
        CRM_GetUsrSMSGroupBySMSTypeRp CRM_GetUsrSMSGroupBySMSType(CRM_GetUsrSMSGroupBySMSTypeRt pRt);
        #endregion

        #region GetTravelAgencyList
        GetTravelAgencyList_ShareRp GetTravelAgencyList(GetTravelAgencyList_ShareRt pRt);
        #endregion

        #region Complaint
        GetComplaintForShareRp GetComplaintForShare(GetComplaintForShareRt pRt);
        #endregion

        #region GetServiceCounterAllList
        GetServiceCounter_ShareRp GetServiceCounterAllList();

        GetServiceCounterDeptTel_ShareRp GetServiceCounterDeptTel(GetServiceCounterDeptTel_ShareRt pRt);
        #endregion

        #region 戶口跟進人
        GetAgentFollowLstRp GetAgentFollowLst(GetAgentFollowLstRt pRt);

        CRM_GetSMSAgentFollowTelRp CRM_GetSMSAgentFollowTel(CRM_GetSMSAgentFollowTelRt pRt);
        #endregion

        #region Golf Course
        GetGolfCourseListForShareRp GetGolfCourseList(GetGolfCourseListForShareRt pRt);
        #endregion
    }
}
