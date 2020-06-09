using CRM.Master.MasterService;
using RollsMary.Share.Global.Constants;

namespace CRM.Master.Service {
    public interface IMasterRepository {
        #region Document
        SetDocumentRp SetDocument(SetDocumentRt pRt);
        GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pRt);
        #endregion

        #region mLookUp
        SetLookUpRp SetLookUp(SetLookUpRt pRt, ActionType pType);
        GetLookUpRp GetLookUp(GetLookUpRt pRt);
        GetLookUpTypeRp GetLookUpType();
        #endregion

        #region Hotel、Room、Allotment、Quantity、Price
        SetHotelRp SetHotel(SetHotelRt pRt, ActionType pType);
        GetHotelLstRp GetHotelLst(GetHotelLstRt pRt);
        SetHotelRoomRp SetHotelRoom(SetHotelRoomRt pRt, ActionType pType);
        GetHotelRoomLstRp GetHotelRoomLst(GetHotelRoomLstRt pRt);
        SetHotelRoomPricingRp SetHotelRoomPricing(SetHotelRoomPricingRt pRt, ActionType pType);
        GetHotelRoomPricingLstRp GetHotelRoomPricingLst(GetHotelRoomPricingLstRt pRt);
        ActionRoomAllotmentRp ActionRoomAllotment(ActionRoomAllotmentRt pRt, ActionType pType);
        GetRoomAllotmentLstRp GetRoomAllotmentLst(GetRoomAllotmentLstRt pRt);
        ActionAllotmentHotelRp ActionAllotmentHotel(ActionAllotmentHotelRt pRt, ActionType pType);
        GetAllotmentHotelLstRp GetAllotmentHotelLst(GetAllotmentHotelLstRt pRt);
        GetAllotmentHotelDtlRp GetAllotmentHotelDtl(GetAllotmentHotelDtlRt pRt);
        GetRoomAllotmentServiceCounterRp GetRoomAllotmentServiceCounter(GetRoomAllotmentServiceCounterRt pRt);
        #endregion

        #region Service Counter
        SetServiceCounterRp SetServiceCounter(SetServiceCounterRt pRt, ActionType pType);
        GetServiceCounterLstRp GetServiceCounterLst(GetServiceCounterLstRt pRt);
        SetServiceCounterContactRp SetServiceCounterContact(SetServiceCounterContactRt pRt, ActionType pType);
        GetServiceCounterContactRp GetServiceCounterContact(GetServiceCounterContactRt pRt);
        SetServiceCounterLogRp SetServiceCounterLog(SetServiceCounterLogRt pRt, ActionType pType);
        GetServiceCounterLogLstRp GetServiceCounterLogLst(GetServiceCounterLogLstRt pRt);
        GetCounterLogLstRp GetCounterLogLst(GetCounterLogLstRt pRt);
        SetCounterLogRp SetCounterLog(SetCounterLogRt pRt, ActionType pType);
        #endregion

        #region Route       
        SetRouteRp SetRoute(SetRouteRt pRt, ActionType pType);
        GetRouteLstRp GetRouteLst(GetRouteLstRt pRt);
        #endregion

        #region Expense Type
        SetExpenseTypeRp SetExpenseType(SetExpenseTypeRt pRt, ActionType pType);
        GetExpenseTypeLstRp GetExpenseTypeLst(GetExpenseTypeLstRt pRt);
        SetExpenseSubtypeRp SetExpenseSubtype(SetExpenseSubtypeRt pRt, ActionType pType);
        GetExpenseSubtypeLstRp GetExpenseSubtypeLst(GetExpenseSubtypeLstRt pRt);
        #endregion

        #region TravelAgency
        SetTravelAgencyRp SetTravelAgency(SetTravelAgencyRt pRt, ActionType pType);
        GetTravelAgencyLstRp GetTravelAgencyLst(GetTravelAgencyLstRt pRt);
        #endregion

        #region TicketCollectionPoint        
        SetTicketCollectionPointRp SetTicketCollectionPoint(SetTicketCollectionPointRt pRt, ActionType pType);
        GetTicketCollectionPointLstRp GetTicketCollectionPointLst(GetTicketCollectionPointLstRt pRt);
        #endregion

        #region Person      
        SetPersonRp SetPerson(SetPersonRt pRt, ActionType pType);
        GetPersonLstRp GetPersonLst(GetPersonLstRt pRt);
        GetPersonRp GetPerson(GetPersonRt pRt);
        GetPersonByAgentCodeInRp GetPersonByAgentCodeIn(GetPersonByAgentCodeInRt pRt);
        GetPersonRelationshipRp GetPersonRelationship(GetPersonRelationshipRt pRt);
        GetPersonPreferenceRp GetPersonPreference(GetPersonPreferenceRt pRt);
        GetPersonMemberCardRp GetPersonMemberCard(GetPersonMemberCardRt pRt);
        SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType pType);
        GetPersonTravelDocLstRp GetPersonTravelDocLst(GetPersonTravelDocLstRt pRt);
        #endregion

        #region Airport
        SetAirportRp SetAirport(SetAirportRt pRt, ActionType pType);
        GetAirportLstRp GetAirportLst(GetAirportLstRt pRt);
        GetAirportRp GetAirport(GetAirportRt pRt);
        #endregion

        #region Client
        ActionClientSettingRp ActionClientSetting(ActionClientSettingRt pRt, ActionType pType);
        #endregion

        #region TaskSheetType
        SetTaskSheetTypeRp SetTaskSheetType(SetTaskSheetTypeRt pRt, ActionType pType);
        GetTaskSheetTypeLstRp GetTaskSheetTypeLst(GetTaskSheetTypeLstRt pRt);
        GetTaskSheetTypeRp GetTaskSheetType(GetTaskSheetTypeRt pRt);
        GetTaskSheetTypeForOptionRp GetTaskSheetTypeForOption(GetTaskSheetTypeForOptionRt pRt);
        #endregion

        #region Spa
        SetSpaRp SetSpa(SetSpaRt pRt, ActionType pType);
        GetSpaLstRp GetSpaLst(GetSpaLstRt pRt);
        #endregion

        #region Shift
        SetShiftRp SetShift(SetShiftRt pRt, ActionType pType);
        GetShiftLstRp GetShiftLst(GetShiftLstRt pRt);
        GetShiftByDepartmentRp GetShiftByDepartment(GetShiftByDepartmentRt pRt);
        SetShiftHandoverRp SetShiftHandover(SetShiftHandoverRt pRt, ActionType pType);
        GetShiftHandoverLstRp GetShiftHandoverLst(GetShiftHandoverLstRt pRt);
        #endregion

        #region Show Ticket
        SetShowRp SetShow(SetShowRt pRt, ActionType pType);
        GetShowLstRp GetShowLst(GetShowLstRt pRt);
        SetShowTicketPriceRp SetShowTicketPrice(SetShowTicketPriceRt pRt, ActionType pType);
        GetShowTicketPriceByShowIDRp GetShowTicketPriceByShowID(GetShowTicketPriceByShowIDRt pRt);
        #endregion  

        #region Restaurant
        SetRestaurantRp SetRestaurant(SetRestaurantRt pRt, ActionType pType);
        GetRestaurantLstRp GetRestaurantLst(GetRestaurantLstRt pRt);
        #endregion

        #region Event Code
        SetEventCodeRp SetEventCode(SetEventCodeRt pRt, ActionType pType);
        GetEventCodeLstRp GetEventCodeLst(GetEventCodeLstRt pRt);
        #endregion

        #region Work Log
        GetWorkLogLstRp GetWorkLogLst(GetWorkLogLstRt pRt);
        GetRptTaskSheetRp GetRptTaskSheet(GetRptTaskSheetRt pRt);
        #endregion

        #region Voucher
        SetVoucherRp SetVoucher(SetVoucherRt pRt, ActionType pType);
        GetVoucherLstRp GetVoucherLst(GetVoucherLstRt pRt);
        GetCompanyLineGrpLstRp GetCompanyLineGrpLst();
        #endregion

        #region TravelPackageType
        SetTravelPackageTypeRp SetTravelPackageType(SetTravelPackageTypeRt pRt, ActionType pType);
        GetTravelPackageTypeLstRp GetTravelPackageTypeLst(GetTravelPackageTypeLstRt pRt);
        #endregion

        #region Event
        SetEventRp SetEvent(SetEventRt pRt, ActionType pType);
        GetEventLstRp GetEventLst(GetEventLstRt pRt);
        GetEventRp GetEvent(GetEventRt pRt);
        #endregion
    }
}