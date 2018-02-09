using CRM.Master.MasterService;
using RollsMary.Share.Global.Constants;
using System.Threading.Tasks;

namespace CRM.Master.Service {
    public interface IMasterRepository {

        #region 部門組別管理
        GetDepartmentRp GetDepartment();
        Task<GetTeamMemberListRp> GetTeamMemberListAsync(GetTeamMemberListRt GetTeamMemberListRt);
        Task<GetNonTeamMemberListRp> GetNonTeamMemberListAsync(GetNonTeamMemberListRt GetNonTeamMemberListRt);
        SetTeamRp SetTeam(SetTeamRt pRt, ActionType type);
        Task<SetTeamMemberRp> SetTeamMember(SetTeamMemberRt pRt, ActionType type);
        #endregion

        #region 證件簽發地管理       
        SetPassportIssuedCountryRp SetPassportIssuedCountry(SetPassportIssuedCountryRt pRt, ActionType pType);

        #endregion

        #region ParentChild        
        SetParentChildRp SetParentChild(SetParentChildRt pRt, ActionType type);
        #endregion        

        #region      
        GetLookupByLangCdRp GetLookupByLangCd(GetCounterRt GetCounterRt);
        #endregion

        Task<GetLookUpRp> GetLookUpAsync(GetLookUpRt GetLookUpRt);
        SetLookUpRp SetLookUp(SetLookUpRt pRt, ActionType pType);
        GetLookupTypeRp GetLookupType();

        #region Service Counter
        ActionStrCounterRp ActionServiceCounter(ActionStrCounterRt pRt, ActionType pType);
        Task<GetServiceCounterRp> GetServiceCounterAsync(GetServiceCounterRt GetServiceCounterRt);
        GetServiceCounterRp GetServiceCounter(GetServiceCounterRt GetServiceCounterRt);
        SetServiceCounterRp SetServiceCounter(SetServiceCounterRt SetServiceCounterRt, ActionType type);
        #endregion

        #region Service Counter Log
        Task<GetServiceCounterLogLstRp> GetServiceCounterLogLstAsync(GetServiceCounterLogLstRt GetPersonRt, string wUsrSysLang);
        Task<GetServiceCounterLogDtRp> GetServiceCounterLogDtAsync(GetServiceCounterLogDtRt GetPersonRt, string wUsrSysLang);
        #endregion

        #region ServiceCounterContact

        Task<GetServiceCounterContactRp> GetServiceCounterContactAsync(GetServiceCounterContactRt GetServiceCounterContactRt);
        GetServiceCounterContactRp GetServiceCounterContact(GetServiceCounterContactRt GetServiceCounterContactRt);

        #endregion

        #region Route       
        SetRouteRp SetRoute(SetRouteRt SetVoucherRt, ActionType type);
        Task<GetRouteRp> GetRouteAsync(GetRouteRt GetVoucherRt);
        GetRouteRp GetRoute(GetRouteRt GetVoucherRt);
        #endregion

        SetExpenseTypeRp SetExpenseType(SetExpenseTypeRt SetVoucherRt, ActionType type);

        #region Department Team
        Task<GetDepartmentTeamRp> GetDepartmentTeamAsync(GetDepartmentTeamRt GetVoucherRt);
        SetDepartmentTeamRp SetDepartmentTeam(SetDepartmentTeamRt pRt, ActionType pType);
        #endregion Department Team

        #region TravelAgency
        Task<GetTravelAgencyRp> GetTravelAgencyAsync(GetTravelAgencyRt GetVoucherRt);
        SetTravelAgencyRp SetTravelAgency(SetTravelAgencyRt SetVoucherRt, ActionType type);
        #endregion

        #region TicketCollectionPoint        
        SetTicketCollectionPointRp SetTicketCollectionPoint(SetTicketCollectionPointRt SetTicketCollectionPointRt, ActionType type);

        Task<GetTicketCollectionPointRp> GetTicketCollectionPointAsync(GetTicketCollectionPointRt GetTicketCollectionPointRt);
        GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt GetTicketCollectionPointRt);
        #endregion

        #region Person      
        SetPersonRp SetPerson(SetPersonRt SetVoucherRt, ActionType type);

        Task<GetPersonRp> GetPersonAsync(GetPersonRt GetPersonRt);

        GetPersonRp GetPerson(GetPersonRt GetPersonRt);

        Task<GetPersonAuthRp> GetPeronAuthAsync(GetPersonRt getPersonRt);
        GetPersonAuthRp GetPeronAuth(GetPersonRt getPersonRt);

        //Task<GetPersonListRp> GetPersonListAsync();
        #endregion

        #region PersonTravelDoc      
        SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt SetVoucherRt, ActionType type);
        #endregion

        #region RouteTicket
        Task<GetRouteTicketRp> GetRouteTicketAsync(GetRouteTicketRt GetRouteTicketRt);
        GetRouteTicketRp GetRouteTicket(GetRouteTicketRt GetRouteTicketRt);
        SetRouteTicketRp SetRouteTicket(SetRouteTicketRt SetVoucherRt, ActionType type);
        #endregion

        #region ExpenseSubtype       
        SetExpenseSubtypeRp SetExpenseSubtype(SetExpenseSubtypeRt SetExpenseSubtypeRt, ActionType type);
        Task<GetExpenseTypeRp> GetExpenseTypeAsync(GetExpenseTypeRt GetVoucherRt);
        GetExpenseTypeRp GetExpenseType(GetExpenseTypeRt GetExpenseTypeRt);

        Task<GetExpenseSubtypeRp> GetExpenseSubtypeAsync(GetExpenseSubtypeRt GetExpenseSubtypeRt);
        GetExpenseSubtypeRp GetExpenseSubtype(GetExpenseSubtypeRt GetExpenseSubtypeRt);
        #endregion

        #region Airport
        Task<GetAirportRp> GetAirportAsync(GetAirportRt GetAirportRt);
        SetAirportRp SetAirport(SetAirportRt SetAirportRt, ActionType type);
        #endregion    

        #region Hotel        
        SetHotelRp SetHotel(SetHotelRt SetHotelRt, ActionType type);
        #endregion

        #region HotelRoom    
        SetHotelRoomRp SetHotelRoom(SetHotelRoomRt SetHotelRoomRt, ActionType type);

        Task<GetHotelRoomRp> GetHotelRoomAsync(GetHotelRoomRt GetHotelRoomRt);
        GetHotelRoomRp GetHotelRoom(GetHotelRoomRt GetHotelRoomRt);

        Task<GetHotelRp> GetHotelAsync(GetHotelRt GetHotelRt);

        GetHotelRp GetHotel(GetHotelRt GetHotelRt);

        #endregion

        #region RoomAllotment      
        ActionRoomAllotRp ActionRoomAllotment(ActionRoomAllotRt ActionRoomAllotRt, ActionType type);
        Task<GetRoomAllotmentRp> GetRoomAllotmentAsync(GetRoomAllotmentRt GetRoomAllotmentRt);
        GetRoomAllotmentRp GetRoomAllotment(GetRoomAllotmentRt GetRoomAllotmentRt);
        #endregion

        #region RoomAllotmentQuantity       
        ActionAllotHotelRp ActionAllotmentHotel(ActionAllotmentHotelRt ActionAllotmentHotelRt, ActionType type);
        #endregion

        #region HotelRoomPricing
        Task<GetHotelRoomPricingRp> GetHotelRoomPricingAsync(GetHotelRoomPricingRt GetHotelRoomPricingRt);
        GetHotelRoomPricingRp GetHotelRoomPricing(GetHotelRoomPricingRt GetHotelRoomPricingRt);
        SetHotelRoomPricingRp SetHotelRoomPricing(SetHotelRoomPricingRt pRt, ActionType pType);
        #endregion

        #region ActionClientSettings
        ActionClientSettingRp ActionClientSettings(ActionClientSettingRt pRt, ActionType type);
        #endregion

        #region TaskSheetType
        GetTaskSheetTypeLstRp GetTaskSheetTypeLst(GetTaskSheetTypeLstRt pRt);
        Task<GetTaskSheetTypeLstRp> GetTaskSheetTypeLstAsync(GetTaskSheetTypeLstRt pRt);
        GetTaskSheetTypeRp GetTaskSheetType(GetTaskSheetTypeRt pRt);
        Task<GetTaskSheetTypeRp> GetTaskSheetTypeAsync(GetTaskSheetTypeRt pRt);
        SetTaskSheetTypeRp SetTaskSheetType(SetTaskSheetTypeRt pRt, ActionType pType);
        Task<SetTaskSheetTypeRp> SetTaskSheetTypeAsync(SetTaskSheetTypeRt pRt, ActionType pType);
        #endregion


        #region Spa Settings
        Task<GetSpaDetailRp> GetSpaDetailAsync(GetSpaDetailRt GetSpaDetailRt);
        GetSpaDetailRp GetSpaDetail(GetSpaDetailRt GetSpaDetailRt);
        SetSpaDetailRp SetSpaDetail(SetSpaDetailRt pRt, ActionType pType);
        #endregion

        #region Shift Details
        SetShiftDetailsRp SetShiftDetails(SetShiftDetailsRt pRt, ActionType pType);
        Task<GetShiftDetailsRp> GetShiftDetailsAsync(GetShiftDetailsRt GetShiftDetailsRt);
        #endregion

        #region Show Ticket
        SetShowDetailsRp SetShowDetails(SetShowDetailsRt pRt, ActionType pType);
        SetShowTicketPriceRp SetShowTicketPrice(SetShowTicketPriceRt pRt, ActionType pType);

        Task<GetShowTicketPriceByShowIDRp> GetShowTicketPriceByShowIDAsync(GetShowTicketPriceByShowIDRt GetShowTicketPriceByShowIDRt);

        Task<GetShowRp> GetShowAsync(GetShowRt GetTicketRt);
        #endregion

        #region Shift Handover
        Task<GetShiftHandoverRp> GetShiftHandoverAsync(GetShiftHandoverRt GetShiftHandoverRt);
        GetShiftHandoverRp GetShiftHandover(GetShiftHandoverRt GetShiftHandoverRt);
        SetShiftHandoverDetailsRp SetShiftHandoverDetails(SetShiftHandoverDetailsRt pRt, ActionType pType);
        Task<GetShiftPeriodByDepartmentRp> GetShiftPeriodByDepartmentAsync(GetShiftPeriodByDepartmentRt GetShiftPeriodByDepartmentRt);
        GetShiftPeriodByDepartmentRp GetShiftPeriodByDepartment(GetShiftPeriodByDepartmentRt GetShiftPeriodByDepartmentRt);
        #endregion    

        #region Restaurant Settings
        SetRestaurantSettingRp SetRestaurantSetting(SetRestaurantSettingRt pRt, ActionType pType);
        #endregion

        #region PersonRelationship
        Task<GetPersonRelationshipRp> GetPersonRelationshipAsync(GetPersonRelationshipRt GetPersonRelationshipRt);
        GetPersonRelationshipRp GetPersonRelationship(GetPersonRelationshipRt GetPersonRelationshipRt);

        Task<GetPersonAuthByAgentCodeInRp> GetPersonAuthByAgentCodeInAsync(GetPersonAuthByAgentCodeInRt GetPersonAuthByAgentCodeInRt);
        #endregion

        #region PersonPreference
        Task<GetPersonPreferenceRp> GetPersonPreferenceAsync(GetPersonPreferenceRt GetPersonPreferenceRt);
        GetPersonPreferenceRp GetPersonPreference(GetPersonPreferenceRt GetPersonPreferenceRt);
        #endregion

        #region PersonMemberCard
        Task<GetPersonMemberCardRp> GetPersonMemberCardAsync(GetPersonMemberCardRt GetPersonMemberCardRt);
        GetPersonMemberCardRp GetPersonMemberCard(GetPersonMemberCardRt GetPersonMemberCardRt);
        #endregion

        #region PreferenceType
        Task<GetPreferenceTypeRp> GetPreferenceTypeAsync(GetPreferenceTypeRt GetPreferenceTypeRt);
        GetPreferenceTypeRp GetPreferenceType(GetPreferenceTypeRt GetPreferenceTypeRt);
        #endregion

        #region PreferanceSubType
        Task<GetPreferenceSubtypeRp> GetPreferenceSubtypeAsync(GetPreferenceSubtypeRt GetPreferenceSubtypeRt);
        GetPreferenceSubtypeRp GetPreferenceSubtype(GetPreferenceSubtypeRt GetPreferenceSubtypeRt);
        #endregion

        #region RoomAllotmentServiceCounter
        Task<GetRoomAllotmentServiceCounterRp> GetRoomAllotmentServiceCounterAsync(GetRoomAllotmentServiceCounterRt GetRoomAllotmentServiceCounterRt);
        #endregion 

        #region RoomAllotmentQuantity
        Task<GetAllotmentHotelRp> GetAllotmentHotelAsync(GetAllotmentHotelRt GetAllotmentHotelRt);
        GetAllotmentHotelRp GetAllotmentHotel(GetAllotmentHotelRt GetAllotmentHotelRt);
        #endregion

        #region RoomAllotmentQuantityDtl
        Task<GetAllotmentHotelDtlRp> GetAllotmentHotelDtlAsync(GetAllotmentHotelDtlRt GetAllotmentHotelDtlRt);
        GetAllotmentHotelDtlRp GetAllotmentHotelDtl(GetAllotmentHotelDtlRt GetAllotmentHotelDtlRt);
        #endregion

        #region Event Code
        Task<GetEventCodeRp> GetEventCodeAsync(GetEventCodeRt GetSpaDetailRt);
        GetEventCodeRp GetEventCode(GetEventCodeRt GetSpaDetailRt);
        SetEventCodeRp SetEventCode(SetEventCodeRt pRt, ActionType pType);
        #endregion

        #region Work Log
        Task<GetWorkLogRp> GetWorkLogAsync(GetWorkLogRt getWorkLogRt);

        GetRptTaskSheetRp GetRptTaskSheet(GetRptTaskSheetRt pRt);
        #endregion

        #region Counter Log
        SetCounterLogRp SetCounterLog(SetCounterLogRt setCounterLogRt, ActionType actionType);
        Task<SetCounterLogRp> SetCounterLogAsync(SetCounterLogRt setCounterLogRt, ActionType actionType);
        #endregion

        #region Get Agent/Auth List        
        GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt);
        Task<GetAgentAuthList_ByAgentCodeInForPassengerRp> GetAgentAuthList_ByAgentCodeInForPassengerAsync(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt);
        #endregion

        #region PersonTravelDoc
        Task<GetPersonTravelDocRp> GetPersonTravelDocAsync(GetPersonTravelDocRt GetPersonTravelDocRt);
        #endregion

        #region Document
        SetDocumentRp SetDocument(SetDocumentRt pSetDocumentRt);
        Task<SetDocumentRp> SetDocumentAsync(SetDocumentRt pSetDocumentRt);
        GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pGetDocumentByRowIDRt);
        #endregion

        #region Restaurant Setting
        GetRestaurantSettingByNameRp GetRestaurantSettingByName(GetRestaurantSettingByNameRt pGetRestaurantSettingByNameRt);

        GetRestaurantSettingsRp GetRestaurantSetting(GetRestaurantSettingsRt pGetRestaurantSettingsRt);

        Task<GetRestaurantSettingsRp> GetRestaurantSettingAsync(GetRestaurantSettingsRt pGetRestaurantSettingsRt);
        #endregion

        #region Voucher
        Task<GetVoucherRp> GetVoucherAsync(GetVoucherRt GetVoucherRt);
        SetVoucherRp SetVoucher(SetVoucherRt SetVoucherRt, ActionType type);
        #endregion

        #region Company Line Grp
        GetCmpLineGrpRp GetCmpLineGrp();
        #endregion

        #region Booking
        GetComplaintRp GetComplaint(GetComplaintRt pRt);
        Task<GetComplaintRp> GetComplaintAsync(GetComplaintRt pRt);

        GetBookingRp GetBooking(GetBookingRt pRt);
        Task<GetBookingRp> GetBookingAsync(GetBookingRt pRt);

        GetRoomBookingRefNoByRidRp GetRoomBookingRefNoByRid(GetRoomBookingRefNoByRidRt pRt);
        Task<GetRoomBookingRefNoByRidRp> GetRoomBookingRefNoByRidAsync(GetRoomBookingRefNoByRidRt pRt);

        GetAdditionalExpensesByRowIdRp GetAdditionalExpensesByRowId(GetAdditionalExpensesByRowIdRt pRt);
        Task<GetAdditionalExpensesByRowIdRp> GetAdditionalExpensesByRowIdAsync(GetAdditionalExpensesByRowIdRt pRt);

        GetAdditionalExpenseRp GetAdditionalExpense(GetAdditionalExpenseRt pRt);
        Task<GetAdditionalExpenseRp> GetAdditionalExpenseAsync(GetAdditionalExpenseRt pRt);

        GetCheckInServiceRp GetCheckInService(GetCheckInServiceRt pRt);
        Task<GetCheckInServiceRp> GetCheckInServiceAsync(GetCheckInServiceRt pRt);

        GetBookingFerryRp GetBookingFerry(GetBookingFerryRt pRt);
        Task<GetBookingFerryRp> GetBookingFerryAsync(GetBookingFerryRt pRt);

        GetBookingHeliRp GetBookingHeli(GetBookingHeliRt pRt);
        Task<GetBookingHeliRp> GetBookingHeliAsync(GetBookingHeliRt pRt);

        GetBookingHotelByBookingRidRp GetBookingHotelByBookingRid(GetBookingHotelByBookingRidRt pRt);
        Task<GetBookingHotelByBookingRidRp> GetBookingHotelByBookingRidAsync(GetBookingHotelByBookingRidRt pRt);

        GetBookingLeadingRp GetBookingLeading(GetBookingLeadingRt pRt);
        Task<GetBookingLeadingRp> GetBookingLeadingAsync(GetBookingLeadingRt pRt);

        GetBookingPickUpRp GetBookingPickUp(GetBookingPickUpRt pRt);
        Task<GetBookingPickUpRp> GetBookingPickUpAsync(GetBookingPickUpRt pRt);

        GetBookingPrivatePlaneRp GetBookingPrivatePlane(GetBookingPrivatePlaneRt pRt);
        Task<GetBookingPrivatePlaneRp> GetBookingPrivatePlaneAsync(GetBookingPrivatePlaneRt pRt);

        GetBookingRestaurantRp GetBookingRestaurant(GetBookingRestaurantRt pRt);
        Task<GetBookingRestaurantRp> GetBookingRestaurantAsync(GetBookingRestaurantRt pRt);

        GetBookingShowTicketRp GetBookingShowTicket(GetShowTicketBookingLstRt pRt);
        Task<GetBookingShowTicketRp> GetBookingShowTicketAsync(GetShowTicketBookingLstRt pRt);

        GetBookingTourGuideRp GetBookingTourGuide(GetBookingTourGuideRt pRt);
        Task<GetBookingTourGuideRp> GetBookingTourGuideAsync(GetBookingTourGuideRt pRt);

        GetBookingTravelPackageRp GetBookingTravelPackage(GetBookingTravelPackageRt pRt);
        Task<GetBookingTravelPackageRp> GetBookingTravelPackageAsync(GetBookingTravelPackageRt pRt);

        GetBookingVisaRp GetBookingVisa(GetBookingVisaRt pRt);
        Task<GetBookingVisaRp> GetBookingVisaAsync(GetBookingVisaRt pRt);
        #endregion

        #region edit serverCounter status for ecounterLog
        SetServerCounterLogRp SetServerCounterLog(SetServiceCounterLogRt pRt, ActionType type);
        #endregion

        #region Hotel Booking Request
        GetHotelBookingRequestRp GetHotelBookingRequest(GetHotelBookingRequestRt pRt);

        GetHotelRequestDtlByRidRp GetHotelRequestDtlByRid(GetHotelRequestDtlByRidRt pRt);
        #endregion

        #region TravelPackageType
        Task<GetTravelPackageTypeRp> GetTravelPackageTypeAsync(GetTravelPackageTypeRt GetSpaDetailRt);
        GetTravelPackageTypeRp GetTravelPackageType(GetTravelPackageTypeRt GetSpaDetailRt);
        SetTravelPackageTypeRp SetTravelPackageType(SetTravelPackageTypeRt pRt, ActionType pType);
        #endregion
        #region Event
        Task<GetEventLstRp> GetEventLstAsync(GetEventLstRt GetSpaDetailRt);
        GetEventLstRp GetEventLst(GetEventLstRt GetSpaDetailRt);
        Task<GetEventRp> GetEventAsync(GetEventRt GetSpaDetailRt);
        GetEventRp GetEvent(GetEventRt GetSpaDetailRt);
        SetEventRp SetEvent(SetEventRt pRt, ActionType pType);
        #endregion
    }
}