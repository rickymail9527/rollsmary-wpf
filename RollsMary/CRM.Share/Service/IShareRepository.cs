using CRM.Share.ShareService;
using RollsMary.Share.Global.Constants;
using System.Threading.Tasks;

namespace CRM.Share.Service {

    public interface IShareRepository {
        #region ExpenseType

        Task<GetExpenseType_ShareRp> GetExpenseTypeAsync(GetExpenseType_ShareRt GetVoucherRt);

        GetExpenseType_ShareRp GetExpenseType(GetExpenseType_ShareRt GetExpenseTypeRt);

        #endregion ExpenseType

        #region ExpenseSubType

        Task<GetExpenseSubType_ShareRp> GetExpenseSubtypeAsync(GetExpenseSubtype_ShareRt GetExpenseSubtypeRt);

        GetExpenseSubType_ShareRp GetExpenseSubtype(GetExpenseSubtype_ShareRt GetExpenseSubtypeRt);

        #endregion ExpenseSubType

        #region Route

        Task<GetRoute_ShareRp> GetRouteAsync(GetRoute_ShareRt GetVoucherRt);

        GetRoute_ShareRp GetRoute(GetRoute_ShareRt GetVoucherRt);

        #endregion Route

        #region Person

        Task<GetPerson_ShareRp> GetPersonAsync(GetPerson_ShareRt GetPersonRt);

        GetPerson_ShareRp GetPerson(GetPerson_ShareRt GetPersonRt);

        Task<GetPersonAuth_ShareRp> GetPeronAuthAsync(GetPerson_ShareRt getPersonRt);

        GetPersonAuth_ShareRp GetPeronAuth(GetPerson_ShareRt getPersonRt);

        Task<GetPersonList_ShareRp> GetPersonListAsync();

        GetPersonList_ShareRp GetPersonList();

        #endregion Person

        #region PersonTravelDoc

        Task<GetPersonTravelDoc_ShareRp> GetPersonTravelDocAsync(GetPersonTravelDoc_ShareRt GetPersonTravelDocRt);

        #endregion PersonTravelDoc

        #region TicketCollectionPoint

        Task<GetTicketCollectionPoint_ShareRp> GetTicketCollectionPointAsync(GetTicketCollectionPoint_ShareRt GetTicketCollectionPointRt);

        GetTicketCollectionPoint_ShareRp GetTicketCollectionPoint(GetTicketCollectionPoint_ShareRt GetTicketCollectionPointRt);

        #endregion TicketCollectionPoint

        #region Voucher

        Task<GetVoucher_ShareRp> GetVoucherAsync(GetVoucher_ShareRt GetVoucherRt);

        SetVoucher_ShareRp SetVoucher(SetVoucher_ShareRt SetVoucher_ShareRt, ActionType type);

        #endregion Voucher

        #region

        GetCmpLineGrp_ShareRp GetCmpLineGrp();

        #endregion

        #region mUSER

        GetMUsr_ById_ShareRp GetMUsr_ById(GetMUsr_ById_ShareRt pRt);

        Task<GetMUsr_ById_ShareRp> GetMUsr_ByIdAsync(GetMUsr_ById_ShareRt pRt);

        #endregion`

        #region Get Agent/Auth List

        GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt pRt);

        Task<GetAgentAuthList_ByAgentCodeInForPassenger_ShareRp> GetAgentAuthList_ByAgentCodeInForPassengerAsync(GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt pRt);

        #endregion

        #region Hotel

        Task<GetHotel_ShareRp> GetHotelAsync(GetHotel_ShareRt GetHotelRt);

        GetHotel_ShareRp GetHotel(GetHotel_ShareRt GetHotelRt);

        #endregion

        #region HotelRoom

        Task<GetHotelRoom_ShareRp> GetHotelRoomAsync(GetHotelRoom_ShareRt GetHotelRoomRt);

        GetHotelRoom_ShareRp GetHotelRoom(GetHotelRoom_ShareRt GetHotelRoomRt);

        #endregion

        #region RoomAllotment

        Task<GetRoomAllotment_ShareRp> GetRoomAllotmentAsync(GetRoomAllotment_ShareRt GetRoomAllotmentRt);

        GetRoomAllotment_ShareRp GetRoomAllotment(GetRoomAllotment_ShareRt GetRoomAllotmentRt);

        #endregion

        #region Agent Auth List

        GetAgentAuthList_AgentCode_ShareRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCode_ShareRt pRt);

        GetAgentAuthList_ByCName_ShareRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCName_ShareRt pRt);

        GetAgentAuthListDtl_ByAgentCodeIn_ShareRp GetAgentAuthListDtl_ByAgentCodeIn(GetAgentAuthListDtl_ByAgentCodeIn_ShareRt pRt);

        CRM_GetAgentAuthList_ByAgentCode_ShareRp CRM_GetAgentAuthList_ByAgentCode(CRM_GetAgentAuthList_ByAgentCode_ShareRt pRt);

        #endregion

        #region Service Counter Dept users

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

        #region Passenger Details Common

        Task<GetPassengerDetailsByBookingId_ShareRp> GetPassengerDetailsIdAsync(GetPassengerDetailsByBookingId_ShareRt GetPassengerDetailsByBookingIdRt);

        GetPassengerDetailsByBookingId_ShareRp GetPassengerDetailsId(GetPassengerDetailsByBookingId_ShareRt GetPassengerDetailsByBookingIdRt);

        GetPassengerDetailListByType_ShareRp GetPassengerDetailListByType(GetPassengerDetailListByType_ShareRt GetPassengerDetailListByTypeRt);

        Task<GetPassengerDetailListByType_ShareRp> GetPassengerDetailListByTypeAsync(GetPassengerDetailListByType_ShareRt GetPassengerDetailListByTypeRt);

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

        #endregion

        #region Task Sheet Type

        GetTaskSheetTypeLst_ShareRp GetTaskSheetTypeLst(GetTaskSheetTypeLst_ShareRt GetTaskSheetTypeLstRt);

        Task<GetTaskSheetTypeLst_ShareRp> GetTaskSheetTypeLstAsync(GetTaskSheetTypeLst_ShareRt GetTaskSheetTypeLstRt);

        #endregion

        #region Restaurant Setting

        GetRestaurantSettingByName_ShareRp GetRestaurantSettingByName(GetRestaurantSettingByName_ShareRt pGetRestaurantSettingByNameRt);

        GetRestaurantSettings_ShareRp GetRestaurantSetting(GetRestaurantSettings_ShareRt pGetRestaurantSettingsRt);

        Task<GetRestaurantSettings_ShareRp> GetRestaurantSettingAsync(GetRestaurantSettings_ShareRt pGetRestaurantSettingsRt);

        #endregion

        #region Account Owner/Authorizer

        GetDeptFollowUser_ShareRp GetDeptFollowUsers(GetDeptFollowUser_ShareRt pRt);

        #endregion

        #region Travel Package

        GetTravelPackageList_ShareRp GetTravelPackageList(GetTravelPackageList_ShareRt pRt);

        #endregion

        #region SMS History

        GetSMSHistory_ShareRp GetSMSHistory(GetSMSHistory_ShareRt pRt);

        #endregion

        #region SMS Template By Prefix

        GetSMSTemplateByPrefix_ShareRp GetSMSTemplateByPrefix(GetSMSTemplateByPrefix_ShareRt pRt);

        #endregion

        #region Agent SMS Preference 
        GetAgentSMSPreferenceRp GetAgentSMSPreference(GetAgentSMSPreferenceRt pRt);
        #endregion

        #region Spa

        GetSpaList_ShareRp GetSpaList(GetSpaList_ShareRt pGetSpaListRt);

        #endregion

        #region Event Code

        Task<GetEventCodeList_ShareRp> GetEventCodeListAsync(GetEventCodeList_ShareRt pRt);

        GetEventCodeList_ShareRp GetEventCodeList(GetEventCodeList_ShareRt pRt);

        #endregion

        #region UcDocument

        GetDocumentByRefTable_ShareRp GetDocumentByRefTable(GetDocumentByRefTable_ShareRt pRt);

        Task<GetDocumentByRefTable_ShareRp> GetDocumentByRefTableAsync(GetDocumentByRefTable_ShareRt pRt);

        #endregion

        #region Travel Agency

        Task<GetTravelAgencyListForShare_ShareRp> GetTravelAgencyListForShareAsync(GetTravelAgencyList_ShareRt pRt);

        GetTravelAgencyListForShare_ShareRp GetTravelAgencyListForShare(GetTravelAgencyList_ShareRt pRt);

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

        //GetBookingRelatedExpTranLst_ShareRp GetBookingRelatedExpTranLst(GetBookingRelatedExpTranLst_ShareRt pRt);
        Task<GetBookingRelatedExpTranLstRp> GetBookingRelatedExpTranLstAsync(GetBookingRelatedExpTranLstRt pRt);

        #endregion

        #region Booking
        GetBooking_ShareRp GetBooking(GetBooking_ShareRt pRt);

        GetRoomBookingDetails_ShareRp GetRoomBookingDetails(GetRoomBookingDetails_ShareRt pRt);

        GetHotelRequestByRid_ShareRp GetHotelRequestByRid(GetHotelRequestByRid_ShareRt pRt);
        #endregion

        #region get static AirportList
        GetAirportListForShareRp GetAirportList(GetAirportListForShareRt pRt);
        #endregion
    }
}