using CRM.Data.RequestModels.Master;
using CRM.Wcf.Behaviors;
using CRM.Wcf.ResponseModels.Master;
using RollsMary.Share.Global.Constants;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace CRM.Wcf.Interfaces {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "ICRMService" in both code and config file together.
    [ServiceContract]
    public interface IMasterService {


        #region 部門組別管理
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDepartment")]
        GetDepartmentRp GetDepartment();


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamMembers")]
        GetTeamMemberListRp GetTeamMembers(GetTeamMemberListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetNonTeamMembers")]
        GetNonTeamMemberListRp GetNonTeamMembers(GetNonTeamMemberListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTeam")]
        SetTeamRp SetTeam(SetTeamRt pRt, ActionType type);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTeamMember")]
        SetTeamMemberRp SetTeamMember(SetTeamMemberRt pRt, ActionType type);
        #endregion

        #region 證件簽發地管理

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPassportIssuedCountry")]
        SetPassportIssuedCountryRp SetPassportIssuedCountry(SetPassportIssuedCountryRt pRt, ActionType type);
        #endregion

        #region ParentChild

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetParentChild")]
        SetParentChildRp SetParentChild(SetParentChildRt pRt, ActionType type);
        #endregion

        #region HotelRoomPricing
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRoomPricingRecord")]
        GetHotelRoomPricingRp GetHotelRoomPricing(GetHotelRoomPricingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetHotelRoomPricingRecord")]
        SetHotelRoomPricingRp SetHotelRoomPricing(SetHotelRoomPricingRt pRt, ActionType type);
        #endregion              

        #region 服務計數器        
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLookupByLangCd")]
        GetLookupByLangCdRp GetLookupByLangCd(GetCounterRt pRt);
        #endregion

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLookup")]
        GetLookUpRp GetLookUp(GetLookUpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetLookUp")]
        SetLookUpRp SetLookUp(SetLookUpRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLookupType")]
        GetLookupTypeRp GetLookupType();

        #region ExpenseType     
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetExpenseType")]
        SetExpenseTypeRp SetExpenseType(SetExpenseTypeRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpenseType")]
        GetExpenseTypeRp GetExpenseType(GetExpenseTypeRt pRt);

        #endregion

        #region Service Counter
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionServiceCounter")]
        ActionStrCounterRp ActionServiceCounter(ActionStrCounterRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounter")]
        GetServiceCounterRp GetServiceCounter(GetServiceCounterRt pRt, string pwLangCd);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetServiceCounter")]
        SetServiceCounterRp SetServiceCounter(SetServiceCounterRt pRt, ActionType type);
        #endregion

        #region Service Counter Log
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounterLogLst")]
        GetServiceCounterLogLstRp GetServiceCounterLogLst(GetServiceCounterLogLstRt pRt, string pwLangCd);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounterLogDt")]
        GetServiceCounterLogDtRp GetServiceCounterLogDt(GetServiceCounterLogDtRt pRt, string pwLangCd);
        #endregion

        #region ServiceCounterContact

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounterContact")]
        GetServiceCounterContactRp GetServiceCounterContact(GetServiceCounterContactRt pRt, string pwLangCd);



        #endregion

        #region Route

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRoute")]
        SetRouteRp SetRoute(SetRouteRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoute")]
        GetRouteRp GetRoute(GetRouteRt pRt);

        #endregion

        #region Department Team
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDepartmentTeam")]
        GetDepartmentTeamRp GetDepartmentTeam(GetDepartmentTeamRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDepartmentTeam")]
        SetDepartmentTeamRp SetDepartmentTeam(SetDepartmentTeamRt pRt, ActionType type);
        #endregion Department Team

        #region TravelAgency

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelAgency")]
        GetTravelAgencyRp GetTravelAgency(GetTravelAgencyRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTravelAgency")]
        SetTravelAgencyRp SetTravelAgency(SetTravelAgencyRt pRt, ActionType type);

        #endregion

        #region TicketCollectionPoint

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTicketCollectionPoint")]
        SetTicketCollectionPointRp SetTicketCollectionPoint(SetTicketCollectionPointRt pRt, ActionType type);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTicketCollectionPoint")]
        GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt pRt);
        #endregion

        #region Person

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPerson")]
        SetPersonRp SetPerson(SetPersonRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPerson")]
        GetPersonRp GetPerson(GetPersonRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPeronAuth")]
        GetPersonAuthRp GetPeronAuth(GetPersonRt pRt);
        #endregion

        #region PersonTravelDoc     
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPersonTravelDoc")]
        SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType type);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonTravelDoc")]
        GetPersonTravelDocRp GetPersonTravelDoc(GetPersonTravelDocRt pRt);

        #endregion

        #region ExpenseSubtype     

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetExpenseSubtype")]
        SetExpenseSubtypeRp SetExpenseSubtype(SetExpenseSubtypeRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpenseSubtype")]
        GetExpenseSubtypeRp GetExpenseSubtype(GetExpenseSubtypeRt pRt);
        #endregion

        #region RouteTicket

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRouteTicket")]
        GetRouteTicketRp GetRouteTicket(GetRouteTicketRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRouteTicket")]
        SetRouteTicketRp SetRouteTicket(SetRouteTicketRt pRt, ActionType type);
        #endregion

        #region Airport

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAirport")]
        GetAirportRp GetAirport(GetAirportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAirport")]
        SetAirportRp SetAirport(SetAirportRt pRt, ActionType type);

        #endregion            

        #region Hotel      

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetHotelRecord")]
        SetHotelRp SetHotel(SetHotelRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRecord")]
        GetHotelRp GetHotel(GetHotelRt pRt);
        #endregion

        #region HotelRoom    
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetHotelRoomRecord")]
        SetHotelRoomRp SetHotelRoom(SetHotelRoomRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRoomRecord")]
        GetHotelRoomRp GetHotelRoom(GetHotelRoomRt pRt);
        #endregion

        #region RoomAllotment      
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionRoomAllotment")]
        ActionRoomAllotRp ActionRoomAllotment(ActionRoomAllotRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomAllotmentRecord")]
        GetRoomAllotmentRp GetRoomAllotment(GetRoomAllotmentRt pRt);
        #endregion

        #region RoomAllotmentQuantity
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionAllotmentHotel")]
        ActionAllotHotelRp ActionAllotmentHotel(ActionAllotmentHotelRt pRt, ActionType type);
        #endregion

        #region ActionClientSettings
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionClientSettings")]
        ActionClientSettingRp ActionClientSettings(ActionClientSettingRt pRt, ActionType type);
        #endregion

        #region  GetTaskSheetTypeLst
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTaskSheetTypeLst")]
        GetTaskSheetTypeLstRp GetTaskSheetTypeLst(GetTaskSheetTypeLstRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTaskSheetType")]
        GetTaskSheetTypeRp GetTaskSheetType(GetTaskSheetTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTaskSheetType")]
        SetTaskSheetTypeRp SetTaskSheetType(SetTaskSheetTypeRt pRt, ActionType type);
        #endregion

        #region Show Ticket Setting Action
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetShowTicketPrice")]
        SetShowTicketPriceRp SetShowTicketPrice(SetShowTicketPriceRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetShowDetails")]
        SetShowDetailsRp SetShowDetails(SetShowDetailsRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShow")]
        GetShowRp GetShow(GetShowRt pRt);

        #endregion

        #region Spa Settings
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpaDetail")]
        GetSpaDetailRp GetSpaDetail(GetSpaDetailRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSpaDetail")]
        SetSpaDetailRp SetSpaDetail(SetSpaDetailRt pRt, ActionType type);
        #endregion

        #region Shift Details
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetShiftDetails")]
        SetShiftDetailsRp SetShiftDetails(SetShiftDetailsRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftDetails")]
        GetShiftDetailsRp GetShiftDetails(GetShiftDetailsRt pRt);
        #endregion

        #region Shift Handover
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftHandover")]
        GetShiftHandoverRp GetShiftHandover(GetShiftHandoverRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftPeriodByDepartment")]
        GetShiftPeriodByDepartmentRp GetShiftPeriodByDepartment(GetShiftPeriodByDepartmentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSpaDetail")]
        SetShiftHandoverDetailsRp SetShiftHandoverDetails(SetShiftHandoverDetailsRt pRt, ActionType type);
        #endregion

        #region Restaurant Setting

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRestauarntSettingRecord")]
        SetRestaurantSettingRp SetRestaurantSetting(SetRestaurantSettingRt pRt, ActionType type);

        #endregion

        #region Show Ticket Settings


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShowTicketPriceByShowID")]
        GetShowTicketPriceByShowIDRp GetShowTicketPriceByShowID(GetShowTicketPriceByShowIDRt pRt);

        #endregion

        #region RoomAllotmentQuantity
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAllotmentHotel")]
        GetAllotmentHotelRp GetAllotmentHotel(GetAllotmentHotelRt pRt);
        #endregion

        #region RoomAllotmentQuantityDtl
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAllotmentHotelDtl")]
        GetAllotmentHotelDtlRp GetAllotmentHotelDtl(GetAllotmentHotelDtlRt pRt);
        #endregion

        #region PersonMemberCard     
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonMemberCard")]
        GetPersonMemberCardRp GetPersonMemberCard(GetPersonMemberCardRt pRt);
        #endregion

        #region PersonPreference    
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonPreference")]
        GetPersonPreferenceRp GetPersonPreference(GetPersonPreferenceRt pRt);
        #endregion

        #region PersonRelationship   
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonRelationship")]
        GetPersonRelationshipRp GetPersonRelationship(GetPersonRelationshipRt pRt);
        #endregion

        #region GetPreferenceType     
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPreferenceType")]
        GetPreferenceTypeRp GetPreferenceType(GetPreferenceTypeRt pRt);
        #endregion

        #region GetPreferenceSubtype     
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPreferenceSubtype")]
        GetPreferenceSubtypeRp GetPreferenceSubtype(GetPreferenceSubtypeRt pRt);
        #endregion

        #region RoomAllotmentServiceCounter
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomAllotmentServiceCounterRecord")]
        GetRoomAllotmentServiceCounterRp GetRoomAllotmentServiceCounter(GetRoomAllotmentServiceCounterRt pRt);

        #endregion

        #region Event Code
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEventCode")]
        GetEventCodeRp GetEventCode(GetEventCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetEventCode")]
        SetEventCodeRp SetEventCode(SetEventCodeRt pRt, ActionType type);
        #endregion

        #region Work Log
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetWorkLog")]
        GetWorkLogRp GetWorkLog(GetWorkLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRptTaskSheet")]
        GetRptTaskSheetRp GetRptTaskSheet(GetRptTaskSheetRt pRt);
        #endregion

        #region GetPersonAuthByAgentCodeIn
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonAuthByAgentCodeIn")]
        GetPersonAuthByAgentCodeInRp GetPersonAuthByAgentCodeIn(GetPersonAuthByAgentCodeInRt pRt);
        #endregion

        #region Counter Log
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCounterLog")]
        SetCounterLogRp SetCounterLog(SetCounterLogRt pRt, ActionType type);
        #endregion

        #region Agent/Auth
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthList_ByAgentCodeInForPassenger")]
        GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt rt);

        #endregion

        #region Document
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CRMSetDocument")]
        SetDocumentRp CRMSetDocument(SetDocumentRt pRt); //ReverseProxy

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCRMDocumentByRowID")]
        GetDocumentByRowIDRp GetCRMDocumentByRowID(GetDocumentByRowIDRt pRt);
        #endregion

        #region Restaurant Setting

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRestaurantSettingByName")]
        GetRestaurantSettingByNameRp GetRestaurantSettingByName(GetRestaurantSettingByNameRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRestaurantSettings")]
        GetRestaurantSettingsRp GetRestaurantSettings(GetRestaurantSettingsRt pRt);

        #endregion

        #region Voucher
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVoucher")]
        GetVoucherRp GetVoucher(GetVoucherRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetVoucher")]
        SetVoucherRp SetVoucher(SetVoucherRt pRt, ActionType type);
        #endregion

        #region RollyMary Company LineGroup
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCmpyLineGrp")]
        GetCmpLineGrpRp GetCmpyLineGrp();
        #endregion

        #region Booking
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetComplaint")]
        GetComplaintRp GetComplaint(GetComplaintRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBooking")]
        GetBookingRp GetBooking(GetBookingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomBookingRefNoByRid")]
        GetRoomBookingRefNoByRidRp GetRoomBookingRefNoByRid(GetRoomBookingRefNoByRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdditionalExpensesByRowId")]
        GetAdditionalExpensesByRowIdRp GetAdditionalExpensesByRowId(GetAdditionalExpensesByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdditionalExpense")]
        GetAdditionalExpenseRp GetAdditionalExpense(GetAdditionalExpenseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCheckinService")]
        GetCheckInServiceRp GetCheckInService(GetCheckInServiceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingFerry")]
        GetBookingFerryRp GetBookingFerry(GetBookingFerryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingHeli")]
        GetBookingHeliRp GetBookingHeli(GetBookingHeliRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingHotelByBookingRid")]
        GetBookingHotelByBookingRidRp GetBookingHotelByBookingRid(GetBookingHotelByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingLeading")]
        GetBookingLeadingRp GetBookingLeading(GetBookingLeadingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingPickUp")]
        GetBookingPickUpRp GetBookingPickUp(GetBookingPickUpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingPrivatePlane")]
        GetBookingPrivatePlaneRp GetBookingPrivatePlane(GetBookingPrivatePlaneRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingRestaurant")]
        GetBookingRestaurantRp GetBookingRestaurant(GetBookingRestaurantRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingShowTicket")]
        GetBookingShowTicketRp GetBookingShowTicket(GetShowTicketBookingLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingTourGuide")]
        GetBookingTourGuideRp GetBookingTourGuide(GetBookingTourGuideRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingTravelPackage")]
        GetBookingTravelPackageRp GetBookingTravelPackage(GetBookingTravelPackageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingVisa")]
        GetBookingVisaRp GetBookingVisa(GetBookingVisaRt pRt);
        #endregion

        #region edit serverCounter status for ecounterLog
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetServerCounterLog")]
        SetServerCounterLogRp SetServerCounterLog(SetServiceCounterLogRt pRt, ActionType type);
        #endregion

        #region Hotel Booking Request
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelBookingRequest")]
        GetHotelBookingRequestRp GetHotelBookingRequest(GetHotelBookingRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRequestDtlByRid")]
        GetHotelRequestDtlByRidRp GetHotelRequestDtlByRid(GetHotelRequestDtlByRidRt prt);
        #endregion

        #region TravelPackageType
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelPackageType")]
        GetTravelPackageTypeRp GetTravelPackageType(GetTravelPackageTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTravelPackageType")]
        SetTravelPackageTypeRp SetTravelPackageType(SetTravelPackageTypeRt pRt, ActionType type);
        #endregion

        #region Event
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEventLst")]
        GetEventLstRp GetEventLst(GetEventLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEvent")]
        GetEventRp GetEvent(GetEventRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetEvent")]
        SetEventRp SetEvent(SetEventRt pRt, ActionType type);
        #endregion
    }
}
