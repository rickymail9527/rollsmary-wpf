using CRM.Data.RequestModels.Booking;
using CRM.Wcf.Behaviors;
using CRM.Wcf.ResponseModels.Booking;
using RollsMary.Share.Global.Constants;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace CRM.Wcf.Interfaces {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IBookingService" in both code and config file together.
    [ServiceContract]
    public interface IBookingService {

        #region Shop
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShop")]
        GetShopRp GetShop(GetShopRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetShop")]
        SetShopRp SetShop(SetShopRt pRt, ActionType type);
        #endregion       

        #region ShowTicket

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShowTicketBooking")]
        GetShowTicketBookingInfoRp GetShowTicketBooking(GetShowTicketBookingLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShowTicketBookingLst")]
        GetShowTicketBookingLstRp GetShowTicketBookingLst(GetShowTicketBookingLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingShowTicket")]
        ActionBookingShowTicketRp ActionBookingShowTicket(ActionBookingShowTicketRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShowTicketPriceByShowID")]
        GetShowTicketPriceByBookingShowIdRp GetShowTicketPriceByBookingShowID(GetShowTicketPriceByBookingShowIdRt pRt);

        #endregion

        #region Leading Service

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingLeading")]
        ActionBookingLeadingRp ActionBookingLeading(ActionBookingLeadingRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingLeadingLst")]
        GetBookingLeadingLstRp GetBookingLeadingLst(GetBookingLeadingLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingLeading")]
        GetBookingLeadingRp GetBookingLeading(GetBookingLeadingRt pRt);

        #endregion

        #region Hotel

        #region Hotel Booking Request 

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelBookingRequest")]
        GetHotelBookingRequestRp GetHotelBookingRequestDtl(GetHotelBookingRequestDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCoutnerListByHotel")]
        GetServiceCoutnerListByHotelRp GetServiceCoutnerListByHotel(GetServiceCoutnerListByHotelRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRequestDtl")]
        GetHotelRequestDtlRp GetHotelRequestDtl(GetHotelRequestDtlRt prt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRequestDtlLst")]
        GetHotelRequestDtlLstRp GetHotelRequestDtlLst(GetHotelRequestDtlLstRt prt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRequestPriorityHotels")]
        GetHotelRequestPriorityHotelsRp GetHotelRequestPriorityHotels(GetHotelRequestPriorityHotelsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLockServiceCounterForHotelRequest")]
        GetLockServiceCounterForHotelRequestRp GetLockServiceCounterForHotelRequest(GetLockServiceCounterForHotelRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionHotelBookingRequest")]
        ActionHotelBookingRequestRp ActionHotelBookingRequest(ActionHotelBookingRequestRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetHotelRequest")]
        SetHotelRequestRp SetHotelRequest(SetHotelRequestRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetLockServiceCounterForHotelRequest")]
        SetLockServiceCounterForHotelRequestRp SetLockServiceCounterForHotelRequest(SetLockServiceCounterForHotelRequestRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetHotelRequestDtl")]
        SetHotelRequestDtlRp SetHotelRequestDtl(SetHotelRequestDtlRt pRt, ActionType type);


        #endregion

        #region Hotel/Room Allotment Daily Record
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomAllotmentDailyRecord")]
        GetRoomAllotmentDailyRecordRp GetRoomAllotmentDailyRecord(GetRoomAllotmentDailyRecordRt prt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRoomAllotmentDailyRecord")]
        SetRoomAllotmentDailyRecordRp SetRoomAllotmentDailyRecord(SetRoomAllotmentDailyRecordRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelAllotmentDailyRecord")]
        GetHotelAllotmentDailyRecordRp GetHotelAllotmentDailyRecord(GetHotelAllotmentDailyRecordRt pRt);
        #endregion

        #region HotelBooking

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAssignedHotelBookingDetails")]
        GetAssignedHotelBookingDetailsRp GetAssignedHotelBookingDetails(GetAssignedHotelBookingDetailsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingHotel")]
        GetBookingHotelRp GetBookingHotel(GetBookingHotelRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingHotelLst")]
        GetBookingHotelLstRp GetBookingHotelLst(GetBookingHotelLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingHotel")]
        ActionBookingHotelRp ActionBookingHotel(ActionBookingHotelRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelBookingsByRequestRid")]
        GetHotelBookingsByRequestRidRp GetHotelBookingsByRequestRid(GetHotelBookingsByRequestRidRt pRt);

        #endregion

        #region RoomBookingDetails
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomBookingDetailsRecord")]
        GetRoomBookingDetailsRp GetRoomBookingDetails(GetRoomBookingDetailsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChangeCheckInListByRoomBookingRId")]
        GetChangeCheckInListByRoomBookingRIdRp GetChangeCheckInListByRoomBookingRId(GetChangeCheckInListByRoomBookingRIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomPricingDetailsByRoomIdAllotmentId")]
        GetRoomPricingDetailsByRoomIdAllotmentIdRp GetRoomPricingDetailsByRoomIdAllotmentId(GetRoomPricingDetailsByRoomIdAllotmentIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelDailyCheckInRecordByRoombookingId")]
        GetHotelDailyCheckInRecordByRoombookingIdRp GetHotelDailyCheckInRecordByRoombookingId(GetHotelDailyCheckInRecordByRoombookingIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelChangeCheckInList")]
        GetHotelChangeCheckInListRp GetHotelChangeCheckInList(GetHotelChangeCheckInListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAssignedRoomBookingDetails")]
        GetAssignedRoomBookingDetailsRp GetAssignedRoomBookingDetails(GetAssignedRoomBookingDetailsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionRoomBookingDetails")]
        ActionRoomBookingDetailsRp ActionRoomBookingDetails(ActionRoomBookingDetailsRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomBookingLst")]
        GetRoomBookingLstRp GetRoomBookingLst(GetRoomBookingLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomBookingLstByHotelRid")]
        GetRoomBookingLstByHotelRidRp GetRoomBookingLstByHotelRid(GetRoomBookingLstByHotelRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckRoomKeyPasscode")]
        void CheckRoomKeyPasscode(ref string pKeyPasscode);
        #endregion

        #region HotelDailyCheckInRecord

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelDailyCheckInRecordList")]
        GetHotelDailyCheckInRecordRp GetHotelDailyCheckInRecordList(GetHotelDailyCheckInRecordListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetHotelDailyCheckInRecord")]
        SetHotelDailyCheckInRecordRp SetHotelDailyCheckInRecord(SetHotelDailyCheckInRecordRt pRt, ActionType type);

        #endregion

        #region Hotel Change Check In
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelChange")]
        GetHotelChangeRp GetHotelChange(GetHotelChangeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelChangeByBookingRoomId")]
        GetHotelChangeByBookingRoomIdRp GetHotelChangeByBookingRoomId(GetHotelChangeByBookingRoomIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionHotelChangeCheckIn")]
        ActionHotelChangeCheckInRp ActionHotelChangeCheckIn(ActionHotelChangeCheckInRt pRt);

        #endregion

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelList")]
        GetHotelListRp GetHotelList(GetHotelListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingHotelByBookingRid")]
        GetBookingHotelByBookingRidRp GetBookingHotelByBookingRid(GetBookingHotelByBookingRidRt pRt);

        #endregion

        #region 訊息及訂務管理

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentSMS")]
        SetAgentSMSRp SetAgentSMS(SetAgentSMSRt pRt, ActionType type);
        #endregion

        #region 消費類型管理 & 消費副類到管理        

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetExpense")]
        SetExpenseRp SetExpense(SetExpenseRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetExpenseDtl")]
        SetExpenseDtlRp SetExpenseDtl(SetExpenseDtlRt pRt, ActionType type);
        #endregion

        #region 送禮/特批類型 & 副類型管理

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetGift")]
        SetGiftRp SetGift(SetGiftRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetGiftDtl")]
        SetGiftDtlRp SetGiftDtl(SetGiftDtlRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIsExistsByRowID")]
        GetIsExistsByRowIDRp GetIsExistsByRowID(GetIsExistsByRowIDRt pRt);
        #endregion

        #region 取票地點管理
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPickUpPlace")]
        SetPickUpPlaceRp SetPickUpPlace(SetPickUpPlaceRt pRt, ActionType type);

        #endregion

        #region 船票航線地點管理
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPier")]
        SetPierRp SetPier(SetPierRt pRt, ActionType type);

        #endregion

        #region 船票航線管理

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTransport")]
        SetTransportRp SetTransport(SetTransportRt pRt, ActionType type);

        #endregion

        #region 船票紀錄
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTicket_Generate")]
        SetTicket_GenerateRp SetTicket_Generate(SetTicket_GenerateRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTicket")]
        SetTicketRp SetTicket(SetTicketRt pRt, ActionType type);

        #endregion

        #region 旅行社管理
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTravelAgency")]
        SetTravelAgencyRp SetTravelAgency(SetTravelAgencyRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelAgencyInvoice")]
        GetTravelAgencyInvoiceRp GetTravelAgencyInvoice(GetTravelAgencyInvoiceRt pRt);
        #endregion


        /***************** Reference from IFerryService.cs *************/
        #region IFerryService.cs reference

        #region AllotmentsOfFerryRecord

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAllotmentsofFerryRecord")]
        GetAllotmentsofFerryRecordRp GetAllotmentsofFerryRecord(GetAllotmentsofFerryRecordRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAllotmentsofFerryRecord")]
        SetAllotmentsofFerryRecordRp SetAllotmentsofFerryRecord(SetAllotmentsofFerryRecordRt pRt, ActionType type);

        #endregion

        #region FerryBooking
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingFerryRecord")]
        GetBookingFerryRp GetBookingFerry(GetBookingFerryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingFerryLst")]
        GetBookingFerryLstRp GetBookingFerryLst(GetBookingFerryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingFerryTicketsAllotmentLst")]
        GetBookingFerryTicketsAllotmentLstRp GetBookingFerryTicketsAllotmentLst(GetBookingFerryTicketsAllotmentLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingFerry")]
        ActionBookingFerryRp ActionBookingFerry(ActionBookingFerryRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMaxRecieptNoFerry")]
        long? GetMaxRecieptNoFerry();

        #endregion

        #region HeliBooking

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingHeli")]
        ActionBookingHeliRp ActionBookingHeli(ActionBookingHeliRt pRt, ref long? pBookingId, ActionType type);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPriceCostAndHandlingFee")]
        GetPriceCostAndHandlingFeeRp GetPriceCostAndHandlingFee(GetPriceCostAndHandlingFeeRt pRt);

        #endregion

        #region AllotmentTicket
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAllotmentTicketRecord")]
        GetAllotmentTicketRp GetAllotmentTicket(GetAllotmentTicketRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAllotmentTicketRecord")]
        SetAllotmentTicketRp SetAllotmentTicket(SetAllotmentTicketRt pRt, ActionType type);

        #endregion

        #region Booking
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingRecord")]
        GetBookingRp GetBooking(GetBookingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetBookingRecord")]
        SetBookingRp SetBooking(SetBookingRt pRt, ActionType type);

        #endregion

        #region eVoucher
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GeteVoucherRecord")]
        GeteVoucherRp GeteVoucher(GeteVoucherRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SeteVoucherRecord")]
        SeteVoucherRp SeteVoucher(SeteVoucherRt pRt, ActionType type);

        #endregion

        #region TicketCollection
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTicketCollectionRecord")]
        GetTicketCollectionRp GetTicketCollection(GetTicketCollectionRt pRt);


        #endregion

        #region TicketPricing

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTicketPricing")]
        GetTicketPricingRp GetTicketPricing(GetTicketPricingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTicketPricing")]
        SetTicketPricingRp SetTicketPricing(SetTicketPricingRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUnitPriceAndCostByRowId")]
        SetUnitPriceAndCostByRowIdRp SetUnitPriceAndCostByRowId(SetUnitPriceAndCostByRowIdRt pRt, ActionType type);

        #endregion

        #region GetUpdateFerryHelicopterTicketsCost
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUpdateFerryHelicopterTicketsCost")]
        GetUpdateFerryHelicopterTicketsCostRp GetUpdateFerryHelicopterTicketsCost(GetUpdateFerryHelicopterTicketsCostRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUpdateFerryHelicopterTicketsCost")]
        SetUpdateFerryHelicopterTicketsCostRp SetUpdateFerryHelicopterTicketsCost(SetUpdateFerryHelicopterTicketsCostRt pRt, ActionType type);
        #endregion

        #region RouteWithAvailbleTickets
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRouteWithAvailbleTickets")]
        GetRouteWithAvailbleTicketsRp GetRouteWithAvailbleTickets(GetRouteWithAvailbleTicketsRt pRt);
        #endregion

        #region BookingHeli
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingHeliRecord")]
        GetBookingHeliRp GetBookingHeli(GetBookingHeliRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingHeliLstRecord")]
        GetBookingHeliLstRp GetBookingHeliLst(GetBookingHeliRt pRt);

        #endregion

        #region BookingPrivatePlane

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingPrivatePlaneRecord")]
        GetBookingPrivatePlaneRp GetBookingPrivatePlane(GetBookingPrivatePlaneRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingPrivatePlaneLst")]
        GetBookingPrivatePlaneLstRp GetBookingPrivatePlaneLst(GetBookingPrivatePlaneRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingPrivatePlaneByBookingRIdRecord")]
        GetBookingPrivatePlaneByBookingRIdRp GetBookingPrivatePlaneByBookingRId(GetBookingPrivatePlaneByBookingRIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingPrivatePlaneRt")]
        GetBookingPrivatePlaneRp SetBookingPrivatePlane(GetBookingPrivatePlaneRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingPrivatePlane")]
        ActionBookingPrivatePlaneRp ActionBookingPrivatePlane(ActionBookingPrivatePlaneRt pRt, long pBookingId, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPrivatePlaneRouteDtlLst")]
        GetPrivatePlaneRouteDtlLstRp GetPrivatePlaneRouteDtlLst(GetPrivatePlaneRouteDtlLstRt pRt);
        #endregion

        /*************/
        #region Restaurant Booking

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingRestaurantLstRecord")]
        GetBookingRestaurantLstRp GetBookingRestaurantLst(GetBookingRestaurantRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingRestaurant")]
        ActionBookingRestaurantRp ActionBookingRestaurant(ActionBookingRestaurantRt pRt, long pBookingId, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingRestaurant")]
        GetBookingRestaurantRp GetBookingRestaurant(GetBookingRestaurantRt pRt);

        #endregion

        /*************/

        #endregion

        #region Activity Log
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetActivityLog")]
        GetActivityLogRp GetActivityLog(GetActivityLogRt pRt);

        #endregion

        #region Additional Expenses
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdditionalExpensesByRowId")]
        GetAdditionalExpensesByRowIdRp GetAdditionalExpensesByRowId(GetAdditionalExpensesByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdditionalExpensesByBookingId")]
        GetAdditionalExpensesByBookingIdRp GetAdditionalExpensesByBookingId(GetAdditionalExpensesByBookingIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdditionalExpense")]
        GetAdditionalExpenseRp GetAdditionalExpense(GetAdditionalExpenseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdditionalExpense")]
        GetAdditionalExpenseLstRp GetAdditionalExpenseLst(GetAdditionalExpenseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingAdditionalExpenses")]
        ActionBookingAdditionalExpensesRp ActionBookingAdditionalExpenses(ActionBookingAdditionalExpensesRt pRt, long pBookingId, ActionType type);
        #endregion

        #region Room Additional Expenses
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomExpensesByRoomBookingId")]
        GetRoomExpensesByRoomBookingIdRp GetRoomExpensesByRoomBookingId(GetRoomExpensesByRoomBookingIdRt pRt);
        #endregion

        #region Travel Package
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingTravelPackage")]
        GetBookingTravelPackageRp GetBookingTravelPackage(GetBookingTravelPackageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingTravelPackageLst")]
        GetBookingTravelPackageLstRp GetBookingTravelPackageLst(GetBookingTravelPackageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetFerryDetailsByPackageId")]
        GetFerryDetailsByPackageIdRp GetFerryDetailsByPackageId(GetFerryDetailsByPackageIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingTourDetailsByPackageId")]
        GetBookingTourDetailsByPackageIdRp GetBookingTourDetailsByPackageId(GetBookingTourDetailsByPackageIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHeliDetailsByPackageId")]
        GetHeliDetailsByPackageIdRp GetHeliDetailsByPackageId(GetHeliDetailsByPackageIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAirTicketDetailsByPackageId")]
        GetAirTicketDetailsByPackageIdRp GetAirTicketDetailsByPackageId(GetAirTicketDetailsByPackageIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdditionalExpensesByPackageId")]
        GetAdditionalExpensesByPackageIdRp GetAdditionalExpensesByPackageId(GetAdditionalExpensesByPackageIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShowTicketBookingDetailsByPkgId")]
        GetShowTicketBookingDetailsByPkgIdRp GetShowTicketBookingDetailsByPkgId(GetShowTicketBookingDetailsByPkgIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelBookingRequestDetailsByPkgId")]
        GetHotelBookingRequestDetailsByPkgIdRp GetHotelBookingRequestDetailsByPkgId(GetHotelBookingRequestDetailsByPkgIdRt pRt);
        #endregion

        #region Action Travel Package
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingTravelPackage")]
        ActionBookingTravelPackageRp ActionBookingTravelPackage(ActionBookingTravelPackageRt pRt, ActionType type);
        #endregion

        #region Get Agent/Auth List

        #endregion

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAirportList")]
        GetAirportListForBookingRp GetAirportList(GetAirportListForBookingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelAgencyList")]
        GetTravelAgencyListRp GetTravelAgencyList(GetTravelAgencyListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelInvoiceByBookingId")]
        GetTravelInvoiceByBookingIdRp GetTravelInvoiceByBookingId(GetTravelInvoiceByBookingIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTravelAgencyInvoice")]
        SetTravelAgencyInvoiceRp SetTravelAgencyInvoice(SetTravelAgencyInvoiceRt pRt, ActionType type);

        #region Check in services

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionCheckInService")]
        ActionCheckInServiceRp ActionCheckInService(ActionCheckInServiceRt pRt, ActionType type, long pBookingId);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionPassengerDetails")]
        ActionPassengerDetailsRp ActionPassengerDetails(ActionPassengerDetailsRt pRt, ActionType type, long pBookingId);

        #endregion

        #region Checkin Service - Private Plane PassengerInfo

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCheckInPassengerDetailList")]
        GetCheckInPassengerDetailListRp GetCheckInPassengerDetailList(GetCheckInPassengerDetailListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCheckinService")]
        GetCheckInServiceRp GetCheckInService(GetCheckInServiceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCheckinServiceLst")]
        GetCheckInServiceLstRp GetCheckInServiceLst(GetCheckInServiceRt pRt);

        #endregion

        #region BookingVisa

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingVisa")]
        ActionBookingVisaRp ActionBookingVisa(ActionBookingVisaRt pRt, long pBookingId, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingVisa")]
        GetBookingVisaRp GetBookingVisa(GetBookingVisaRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingVisaLst")]
        GetBookingVisaLstRp GetBookingVisaLst(GetBookingVisaLstRt pRt);

        #endregion

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPassengerDetails")]
        SetPassengerDetailsRp SetPassengerDetails(SetPassengerDetailsRt pRt, ActionType type);

        #region TourBooking
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingTour")]
        ActionBookingTourRp ActionBookingTour(ActionBookingTourRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingTourLst")]
        GetBookingTourGuideLstRp GetBookingTourLst(GetBookingTourGuideLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingTour")]
        GetBookingTourGuideRp GetBookingTour(GetBookingTourGuideRt pRt);
        #endregion

        #region PickUpBooking
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingPickUp")]
        ActionBookingPickUpRp ActionBookingPickUp(ActionBookingPickUpRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingTour")]
        GetBookingPickUpRp GetBookingPickUp(GetBookingPickUpRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingTourLst")]
        GetBookingPickUpLstRp GetBookingPickUpLst(GetBookingPickUpLstRt pRt);
        #endregion

        #region VisaCollection
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVisaCollectionRecord")]
        GetVisaCollectionRp GetVisaCollection(GetVisaCollectionRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetVisaCollectionRecord")]
        SetVisaCollectionRp SetVisaCollection(SetVisaCollectionRt pRt, ActionType type);

        #endregion

        #region PersonTravelDoc

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonTravelDocList")]
        GetPersonTravelDocListRp GetPersonTravelDocList(GetPersonTravelDocListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPersonTravelDoc")]
        SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCasinoByPerson")]
        GetCasinoByPersonRp GetCasinoByPerson(GetCasinoByPersonRt pRt);

        #endregion

        #region Air Ticket

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPassengerDetailsByAirTicketNo")]
        GetPassengerDetailsByAirTicketNoRp GetPassengerDetailsByAirTicketNo(GetPassengerDetailsByAirTicketNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingAirTicketRecord")]
        GetBookingAirTicketRp GetBookingAirTicket(GetBookingAirTicketRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingAirTicketLst")]
        GetBookingAirTicketLstRp GetBookingAirTicketLst(GetBookingAirTicketLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAirTicketRouteLst")]
        GetAirTicketRouteLstRp GetAirTicketRouteLst(GetAirTicketRouteLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPassengerDuplicateValues")]
        GetPassengerDuplicateValuesRp GetPassengerDuplicateValues(GetPassengerDuplicateValuesRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAirTicketPassengerLst")]
        GetAirTicketPassengerLstRp GetAirTicketPassengerLst(GetAirTicketPassengerLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingAirTicket")]
        ActionBookingAirTicketRp ActionBookingAirTicket(ActionBookingAirTicketRt pRt, ActionType type);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPassengerTravelDocs")]
        GetPassengerTravelDocsRp GetPassengerTravelDocs(GetPassengerTravelDocRt pRt);
        #endregion

        #region RoomAllotmentQuantityDtl
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAllotmentHotelDtl")]
        GetAllotmentHotelDtlRp GetAllotmentHotelDtl(GetAllotmentHotelDtlRt pRt);
        #endregion

        #region Airticket Details by order no
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAirticketDetailsByOrderNo")]
        GetAirTicketDetailsByOrderNoRp GetAirticketDetailsByOrderNo(GetAirTicketDetailsByOrderNoRt pRt);
        #endregion

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPassengerDetailsId")]
        GetPassengerDetailsByBookingIdRp GetPassengerDetailsId(GetPassengerDetailsByBookingIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRestaurantSetting")]
        GetRestaurantSettingsRp GetRestaurantSetting(GetRestaurantSettingsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRestaurantSettingByName")]
        GetRestaurantSettingByNameRp GetRestaurantSettingByName(GetRestaurantSettingByNameRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthList_ByAgentCodeInForPassenger")]
        GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMUsr_ById")]
        GetMUsr_ByIdRp GetMUsr_ById(GetMUsr_ByIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPerson")]
        GetPersonRp GetPerson(GetPersonRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonAuth")]
        GetPersonAuthRp GetPersonAuth(GetPersonAuthRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonList")]
        GetPersonListRp GetPersonList();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotel")]
        GetHotelRp GetHotel(GetHotelRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRoom")]
        GetHotelRoomRp GetHotelRoom(GetHotelRoomRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomAllotment")]
        GetRoomAllotmentRp GetRoomAllotment(GetRoomAllotmentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomAllotmentNoServiceCounter")]
        GetRoomAllotmentNoServiceCounterRp GetRoomAllotmentNoServiceCounter(GetRoomAllotmentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CRM_GetAgentAuthList_ByAgentCode")]
        CRM_GetAgentAuthList_ByAgentCodeRp CRM_GetAgentAuthList_ByAgentCode(CRM_GetAgentAuthList_ByAgentCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTicketCollectionPoint")]
        GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoute")]
        GetRouteRp GetRoute(GetRouteRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpenseType")]
        GetExpenseTypeRp GetExpenseType(GetExpenseTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetExpenseSubtype")]
        GetExpenseSubtypeRp GetExpenseSubtype(GetExpenseSubtypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVoucher")]
        GetVoucherRp GetVoucher(GetVoucherRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShow")]
        GetShowRp GetShow(GetShowRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPassengerDetailListByType")]
        GetPassengerDetailListByTypeRp GetPassengerDetailListByType(GetPassengerDetailListByTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByRowID")]
        GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDocument")]
        SetDocumentRp SetDocument(SetDocumentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounter")]
        GetServiceCounterRp GetServiceCounter(GetServiceCounterRt pRt, string pwLangCd);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAssignedRoomTaskSheetLst")]
        GetAssignedRoomTaskSheetLstRp GetAssignedRoomTaskSheetLst(GetAssignedRoomTaskSheetLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelCheckInLstByHotelChangeRid")]
        GetHotelCheckInLstByHotelChangeRidRp GetHotelCheckInLstByHotelChangeRid(GetHotelCheckInLstByHotelChangeRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckRoomNo")]
        GetRoomNoRp CheckRoomNo(GetRoomNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelPackageTypeLst")]
        GetTravelPackageTypeLstRp GetTravelPackageTypeLst(GetTravelPackageTypeLstRt pRt);

        #region Cash Transfer
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransfer")]
        GetCashTransferRp GetCashTransfer(GetCashTransferRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferLst")]
        GetCashTransferLstRp GetCashTransferLst(GetCashTransferLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCashTransfer")]
        SetCashTransferRp SetCashTransfer(SetCashTransferRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferDtl")]
        GetCashTransferDtlRp GetCashTransferDtl(GetCashTransferDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferDtlLst")]
        GetCashTransferDtlLstRp GetCashTransferDtlLst(GetCashTransferDtlLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCashTransferDtl")]
        SetCashTransferDtlRp SetCashTransferDtl(SetCashTransferDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingByCashTransfer")]
        GetBookingByCashTransferRp GetBookingByCashTransfer(GetBookingByCashTransferRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionCashTransfer")]
        ActionCashTransferRp ActionCashTransfer(ActionCashTransferRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentChipsByCage_CRM")]
        GetAgentChipsByCage_CRMRp GetAgentChipsByCage_CRM(GetAgentChipsByCage_CRMRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentHoldAmount_ByCurrCode_CRM")]
        GetAgentHoldAmount_ByCurrCode_CRMRp GetAgentHoldAmount_ByCurrCode_CRM(GetAgentHoldAmount_ByCurrCode_CRMRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferLst_UserControl")]
        GetCashTransferLst_UserControlRp GetCashTransferLst_UserControl(GetCashTransferLst_UserControlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferByBooking")]
        GetCashTransferByBookingRp GetCashTransferByBooking(GetCashTransferByBookingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferCageDtl")]
        GetCashTransferCageDtlRp GetCashTransferCageDtl(GetCashTransferCageDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferInAgentLst")]
        GetCashTransferInAgentLstRp GetCashTransferInAgentLst();
        #endregion Cash Transfer

        #region Spa

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpaList")]
        GetSpaListRp GetSpaList(GetSpaListRt pRt);

        #endregion

        #region 部門酒店訂房管理
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptRoomRequestHotelLst")]
        GetDeptRoomRequestHotelLstRp GetDeptRoomRequestHotelLst(GetDeptRoomRequestHotelLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptRoomRequestSummaryLst")]
        GetDeptRoomRequestSummaryLstRp GetDeptRoomRequestSummaryLst(GetDeptRoomRequestSummaryLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDeptRequsetRoom")]
        SetDeptRequsetRoomRp SetDeptRequsetRoom(SetDeptRequsetRoomRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDeptResponseRoom")]
        SetDeptResponseRoomRp SetDeptResponseRoom(SetDeptResponseRoomRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptRequestRoomLst")]
        GetDeptRequestRoomLstRp GetDeptRequestRoomLst(GetDeptRequestRoomLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptResponseRoomLst")]
        GetDeptResponseRoomLstRp GetDeptResponseRoomLst(GetDeptResponseRoomLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingAndWinLossForThreeMonth")]
        GetRollingAndWinLossForThreeMonthRp GetRollingAndWinLossForThreeMonth(GetRollingAndWinLossForThreeMonthRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptRoomCalendarSummary")]
        GetDeptRoomCalendarSummaryRp GetDeptRoomCalendarSummary(GetDeptRoomCalendarSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEventCalendarSummary")]
        GetEventCalendarSummaryRp GetEventCalendarSummary(GetEventCalendarSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentIdentity")]
        GetAgentIdentityRp GetAgentIdentity(GetAgentIdentityRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptRequestRoomByRowId")]
        GetDeptRequestRoomByRowIdRp GetDeptRequestRoomByRowId(GetDeptRequestRoomByRowIdRt pRt);
        #endregion
    }
}
