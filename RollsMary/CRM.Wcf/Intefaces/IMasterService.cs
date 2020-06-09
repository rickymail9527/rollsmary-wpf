using CRM.Data.RequestModels.Master;
using CRM.Wcf.Behaviors;
using CRM.Wcf.ResponseModels.Master;
using RollsMary.Share.Global.Constants;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace CRM.Wcf.Interfaces {
    [ServiceContract]
    public interface IMasterService {
        #region Document
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDocument")]
        SetDocumentRp SetDocument(SetDocumentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByRowID")]
        GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pRt);
        #endregion

        #region mLookUp
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetLookUp")]
        SetLookUpRp SetLookUp(SetLookUpRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLookUp")]
        GetLookUpRp GetLookUp(GetLookUpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLookUpType")]
        GetLookUpTypeRp GetLookUpType();
        #endregion

        #region Hotel、Room、Allotment、Quantity、Price
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetHotel")]
        SetHotelRp SetHotel(SetHotelRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelLst")]
        GetHotelLstRp GetHotelLst(GetHotelLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetHotelRoom")]
        SetHotelRoomRp SetHotelRoom(SetHotelRoomRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRoomLst")]
        GetHotelRoomLstRp GetHotelRoomLst(GetHotelRoomLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetHotelRoomPricing")]
        SetHotelRoomPricingRp SetHotelRoomPricing(SetHotelRoomPricingRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRoomPricingLst")]
        GetHotelRoomPricingLstRp GetHotelRoomPricingLst(GetHotelRoomPricingLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionRoomAllotment")]
        ActionRoomAllotmentRp ActionRoomAllotment(ActionRoomAllotmentRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomAllotmentLst")]
        GetRoomAllotmentLstRp GetRoomAllotmentLst(GetRoomAllotmentLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionAllotmentHotel")]
        ActionAllotmentHotelRp ActionAllotmentHotel(ActionAllotmentHotelRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAllotmentHotelLst")]
        GetAllotmentHotelLstRp GetAllotmentHotelLst(GetAllotmentHotelLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAllotmentHotelDtl")]
        GetAllotmentHotelDtlRp GetAllotmentHotelDtl(GetAllotmentHotelDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomAllotmentServiceCounter")]
        GetRoomAllotmentServiceCounterRp GetRoomAllotmentServiceCounter(GetRoomAllotmentServiceCounterRt pRt);
        #endregion

        #region Service Counter
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetServiceCounter")]
        SetServiceCounterRp SetServiceCounter(SetServiceCounterRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounterLst")]
        GetServiceCounterLstRp GetServiceCounterLst(GetServiceCounterLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetServiceCounterContact")]
        SetServiceCounterContactRp SetServiceCounterContact(SetServiceCounterContactRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounterContact")]
        GetServiceCounterContactRp GetServiceCounterContact(GetServiceCounterContactRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetServiceCounterLog")]
        SetServiceCounterLogRp SetServiceCounterLog(SetServiceCounterLogRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounterLogLst")]
        GetServiceCounterLogLstRp GetServiceCounterLogLst(GetServiceCounterLogLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCounterLogLst")]
        GetCounterLogLstRp GetCounterLogLst(GetCounterLogLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCounterLog")]
        SetCounterLogRp SetCounterLog(SetCounterLogRt pRt, ActionType type);
        #endregion

        #region Route
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRoute")]
        SetRouteRp SetRoute(SetRouteRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRouteLst")]
        GetRouteLstRp GetRouteLst(GetRouteLstRt pRt);
        #endregion

        #region Expense Type
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetExpenseType")]
        SetExpenseTypeRp SetExpenseType(SetExpenseTypeRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpenseTypeLst")]
        GetExpenseTypeLstRp GetExpenseTypeLst(GetExpenseTypeLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetExpenseSubtype")]
        SetExpenseSubtypeRp SetExpenseSubtype(SetExpenseSubtypeRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpenseSubtypeLst")]
        GetExpenseSubtypeLstRp GetExpenseSubtypeLst(GetExpenseSubtypeLstRt pRt);
        #endregion

        #region TravelAgency
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTravelAgency")]
        SetTravelAgencyRp SetTravelAgency(SetTravelAgencyRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelAgencyLst")]
        GetTravelAgencyLstRp GetTravelAgencyLst(GetTravelAgencyLstRt pRt);
        #endregion

        #region TicketCollectionPoint
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTicketCollectionPoint")]
        SetTicketCollectionPointRp SetTicketCollectionPoint(SetTicketCollectionPointRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTicketCollectionPointLst")]
        GetTicketCollectionPointLstRp GetTicketCollectionPointLst(GetTicketCollectionPointLstRt pRt);
        #endregion

        #region Person

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPerson")]
        SetPersonRp SetPerson(SetPersonRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonLst")]
        GetPersonLstRp GetPersonLst(GetPersonLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPerson")]
        GetPersonRp GetPerson(GetPersonRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonByAgentCodeIn")]
        GetPersonByAgentCodeInRp GetPersonByAgentCodeIn(GetPersonByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonRelationship")]
        GetPersonRelationshipRp GetPersonRelationship(GetPersonRelationshipRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonPreference")]
        GetPersonPreferenceRp GetPersonPreference(GetPersonPreferenceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonMemberCard")]
        GetPersonMemberCardRp GetPersonMemberCard(GetPersonMemberCardRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPersonTravelDoc")]
        SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonTravelDocLst")]
        GetPersonTravelDocLstRp GetPersonTravelDocLst(GetPersonTravelDocLstRt pRt);
        #endregion

        #region Airport
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAirport")]
        SetAirportRp SetAirport(SetAirportRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAirportLst")]
        GetAirportLstRp GetAirportLst(GetAirportLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAirport")]
        GetAirportRp GetAirport(GetAirportRt pRt);
        #endregion

        #region Client
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionClientSetting")]
        ActionClientSettingRp ActionClientSetting(ActionClientSettingRt pRt, ActionType type);
        #endregion

        #region Task Sheet  
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTaskSheetType")]
        SetTaskSheetTypeRp SetTaskSheetType(SetTaskSheetTypeRt pRt, ActionType type);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetTaskSheetTypeForOption")]
        GetTaskSheetTypeForOptionRp GetTaskSheetTypeForOption(GetTaskSheetTypeForOptionRt pRt);
        #endregion

        #region Spa
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSpa")]
        SetSpaRp SetSpa(SetSpaRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpaLst")]
        GetSpaLstRp GetSpaLst(GetSpaLstRt pRt);
        #endregion

        #region Shift
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetShift")]
        SetShiftRp SetShift(SetShiftRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftLst")]
        GetShiftLstRp GetShiftLst(GetShiftLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetShiftHandover")]
        SetShiftHandoverRp SetShiftHandover(SetShiftHandoverRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftHandoverLst")]
        GetShiftHandoverLstRp GetShiftHandoverLst(GetShiftHandoverLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShiftByDepartment")]
        GetShiftByDepartmentRp GetShiftByDepartment(GetShiftByDepartmentRt pRt);
        #endregion

        #region Show Ticket
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetShow")]
        SetShowRp SetShow(SetShowRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShowLst")]
        GetShowLstRp GetShowLst(GetShowLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetShowTicketPrice")]
        SetShowTicketPriceRp SetShowTicketPrice(SetShowTicketPriceRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShowTicketPriceByShowID")]
        GetShowTicketPriceByShowIDRp GetShowTicketPriceByShowID(GetShowTicketPriceByShowIDRt pRt);
        #endregion

        #region Restaurant
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRestaurant")]
        SetRestaurantRp SetRestaurant(SetRestaurantRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRestaurantLst")]
        GetRestaurantLstRp GetRestaurantLst(GetRestaurantLstRt pRt);
        #endregion

        #region Event Code
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetEventCode")]
        SetEventCodeRp SetEventCode(SetEventCodeRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEventCodeLst")]
        GetEventCodeLstRp GetEventCodeLst(GetEventCodeLstRt pRt);
        #endregion

        #region Work Log
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetWorkLogLst")]
        GetWorkLogLstRp GetWorkLogLst(GetWorkLogLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRptTaskSheet")]
        GetRptTaskSheetRp GetRptTaskSheet(GetRptTaskSheetRt pRt);
        #endregion

        #region Voucher
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetVoucher")]
        SetVoucherRp SetVoucher(SetVoucherRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVoucherLst")]
        GetVoucherLstRp GetVoucherLst(GetVoucherLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCompanyLineGrpLst")]
        GetCompanyLineGrpLstRp GetCompanyLineGrpLst();
        #endregion

        #region TravelPackageType
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTravelPackageType")]
        SetTravelPackageTypeRp SetTravelPackageType(SetTravelPackageTypeRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelPackageTypeLst")]
        GetTravelPackageTypeLstRp GetTravelPackageTypeLst(GetTravelPackageTypeLstRt pRt);
        #endregion

        #region Event
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetEvent")]
        SetEventRp SetEvent(SetEventRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEventLst")]
        GetEventLstRp GetEventLst(GetEventLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEvent")]
        GetEventRp GetEvent(GetEventRt pRt);
        #endregion
    }
}