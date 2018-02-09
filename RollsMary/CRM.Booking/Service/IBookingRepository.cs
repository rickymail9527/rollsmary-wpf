using CRM.Booking.BookingService;
using RollsMary.Share.Global.Constants;
using System.Threading.Tasks;

namespace CRM.Booking.Service {

    public interface IBookingRepository {

        #region Shop

        SetShopRp SetShop(SetShopRt pRt, ActionType type);

        Task<GetShopRp> GetShopAsync(GetShopRt GetShopRt);

        #endregion Shop

        #region ShowTicket

        Task<GetShowTicketBookingInfoRp> GetShowTicketBookingAsync(GetShowTicketBookingLstRt GetShopRt);

        GetShowTicketBookingInfoRp GetShowTicketBooking(GetShowTicketBookingLstRt GetShopRt);

        Task<GetShowTicketBookingLstRp> GetShowTicketBookingLstAsync(GetShowTicketBookingLstRt GetShopRt);

        ActionBookingShowTicketRp ActionBookingShowTicket(ActionBookingShowTicketRt pRt, ActionType type);

        Task<GetShowTicketPriceByBookingShowIdRp> GetShowTicketPriceByBookingShowIDAsync(GetShowTicketPriceByBookingShowIdRt pRt);

        GetShowTicketPriceByBookingShowIdRp GetShowTicketPriceByBookingShowID(GetShowTicketPriceByBookingShowIdRt pRt);

        #endregion ShowTicket

        #region Leading Booking

        ActionBookingLeadingRp ActionBookingLeading(ActionBookingLeadingRt pRt, ActionType pType);

        Task<GetBookingLeadingLstRp> GetBookingLeadingLstAsync(GetBookingLeadingLstRt pRt);

        GetBookingLeadingLstRp GetBookingLeadingLst(GetBookingLeadingLstRt pRt);

        Task<GetBookingLeadingRp> GetBookingLeadingAsync(GetBookingLeadingRt pRt);

        GetBookingLeadingRp GetBookingLeading(GetBookingLeadingRt pRt);

        #endregion Leading Booking

        #region 訊息及訂務管理

        SetAgentSMSRp SetAgentSMS(SetAgentSMSRt pRt, ActionType type);

        #endregion 訊息及訂務管理

        #region 消費類型管理 & 消費副類型管理

        SetExpenseRp SetExpense(SetExpenseRt pRt, ActionType pType);

        SetExpenseDtlRp SetExpenseDtl(SetExpenseDtlRt pRt, ActionType pType);

        #endregion 消費類型管理 & 消費副類型管理

        #region 禮物/特批管理

        SetGiftRp SetGift(SetGiftRt pRt, ActionType type);

        SetGiftDtlRp SetGiftDtl(SetGiftDtlRt pRt, ActionType type);

        Task<GetIsExistsByRowIDRp> GetIsExistsByRowIDAsync(GetIsExistsByRowIDRt GetIsExistsByRowIDRt);

        #endregion 禮物/特批管理

        #region 取票地點管理

        SetPickUpPlaceRp SetPickUpPlace(SetPickUpPlaceRt pRt, ActionType type);

        #endregion 取票地點管理

        #region 船票航線地點管理

        SetPierRp SetPier(SetPierRt pRt, ActionType type);

        #endregion 船票航線地點管理

        #region 船票航線管理

        SetTransportRp SetTransport(SetTransportRt pRt, ActionType type);

        #endregion 船票航線管理



        #region 船票紀錄

        SetTicketRp SetTicket(SetTicketRt pRt, ActionType type);

        SetTicket_GenerateRp SetTicket_Generate(SetTicket_GenerateRt pRt, ActionType type);

        #endregion 船票紀錄

        #region 旅行社管理

        SetTravelAgencyRp SetTravelAgency(SetTravelAgencyRt pRt, ActionType type);

        GetTravelAgencyInvoiceRp GetTravelAgencyInvoice(GetTravelAgencyInvoiceRt pRt);

        Task<GetTravelAgencyInvoiceRp> GetTravelAgencyInvoiceAsync(GetTravelAgencyInvoiceRt pRt);

        #endregion 旅行社管理

        #region Activity Log

        Task<GetActivityLogRp> GetActivityLogAsync(GetActivityLogRt GetActivityLogRt);

        GetActivityLogRp GetActivityLog(GetActivityLogRt GetActivityLogRt);

        #endregion Activity Log



        #region Additional Expenses

        Task<GetAdditionalExpensesByRowIdRp> GetAdditionalExpensesByRowIdAsync(GetAdditionalExpensesByRowIdRt getAdditionalExpensesByRowIdRt);

        Task<GetAdditionalExpensesByBookingIdRp> GetAdditionalExpensesByBookingIdAsync(GetAdditionalExpensesByBookingIdRt getAdditionalExpensesByBookingIdRt);

        GetAdditionalExpensesByBookingIdRp GetAdditionalExpensesByBookingId(GetAdditionalExpensesByBookingIdRt getAdditionalExpensesByBookingIdRt);

        GetAdditionalExpenseRp GetAdditionalExpense(GetAdditionalExpenseRt getAdditionalExpensesRt);

        Task<GetAdditionalExpenseRp> GetAdditionalExpenseAsync(GetAdditionalExpenseRt getAdditionalExpensesRt);

        GetAdditionalExpenseLstRp GetAdditionalExpenseLst(GetAdditionalExpenseRt getAdditionalExpensesRt);

        ActionBookingAdditionalExpensesRp ActionBookingAdditionalExpenses(ActionBookingAdditionalExpensesRt pRt, long bookingId, ActionType pType);

        #endregion Additional Expenses

        #region Room Additional Expenses

        GetRoomExpensesByRoomBookingIdRp GetRoomExpensesByRoomBookingId(GetRoomExpensesByRoomBookingIdRt getRoomExpensesByRoomBookingIdRt);

        #endregion Room Additional Expenses

        GetAirportListForBookingRp GetAirportList(GetAirportListForBookingRt pRt);

        Task<GetAirportListForBookingRp> GetAirportListAsync(GetAirportListForBookingRt pRt);

        GetTravelAgencyListRp GetTravelAgencyList(GetTravelAgencyListRt pRt);

        Task<GetTravelAgencyListRp> GetTravelAgencyListAsync(GetTravelAgencyListRt pRt);

        #region Hotel Dily Check In Rsecord

        GetHotelDailyCheckInRecordRp GetHotelDailyCheckInRecordList(GetHotelDailyCheckInRecordListRt pRt);

        Task<GetHotelDailyCheckInRecordRp> GetHotelDailyCheckInRecordListAsync(GetHotelDailyCheckInRecordListRt pRt);

        SetHotelDailyCheckInRecordRp SetHotelDailyCheckInRecord(SetHotelDailyCheckInRecordRt pRt, ActionType pType);

        #endregion Hotel Dily Check In Rsecord

        #region Hotel Change Check In

        GetHotelChangeByBookingRoomIdRp GetHotelChangeByBookingRoomId(GetHotelChangeByBookingRoomIdRt pRt);

        Task<GetHotelChangeByBookingRoomIdRp> GetHotelChangeByBookingRoomIdAsync(GetHotelChangeByBookingRoomIdRt pRt);

        ActionHotelChangeCheckInRp ActionHotelChangeCheckIn(ActionHotelChangeCheckInRt pRt);

        GetChangeCheckInListByRoomBookingRIdRp GetChangeCheckInListByRoomBookingRId(GetChangeCheckInListByRoomBookingRIdRt pRt);

        GetHotelChangeCheckInListRp GetHotelChangeCheckInList(GetHotelChangeCheckInListRt pRt);

        Task<GetHotelChangeCheckInListRp> GetHotelChangeCheckInListAsync(GetHotelChangeCheckInListRt pRt);

        #endregion Hotel Change Check In

        #region Room Travel Agency

        GetTravelInvoiceByBookingIdRp GetTravelInvoiceByBookingId(GetTravelInvoiceByBookingIdRt pRt);

        SetTravelAgencyInvoiceRp SetTravelAgencyInvoice(SetTravelAgencyInvoiceRt pRt, ActionType pType);

        #endregion Room Travel Agency

        SetPassengerDetailsRp SetPassengerDetails(SetPassengerDetailsRt SetPassengerDetailsRt, ActionType type);

        #region Tour Booking

        ActionBookingTourRp ActionBookingTour(ActionBookingTourRt pRt, ActionType pType);

        Task<GetBookingTourGuideLstRp> GetBookingTourGuideLstAsync(GetBookingTourGuideLstRt pRt);

        GetBookingTourGuideLstRp GetBookingTourGuideLst(GetBookingTourGuideLstRt pRt);

        Task<GetBookingTourGuideRp> GetBookingTourGuideAsync(GetBookingTourGuideRt pRt);

        GetBookingTourGuideRp GetBookingTourGuide(GetBookingTourGuideRt pRt);

        #endregion Tour Booking

        #region PickUp Booking

        ActionBookingPickUpRp ActionBookingPickUp(ActionBookingPickUpRt pRt, ActionType pType);

        Task<GetBookingPickUpRp> GetBookingPickUpAsync(GetBookingPickUpRt pRt);

        GetBookingPickUpRp GetBookingPickUp(GetBookingPickUpRt pRt);

        Task<GetBookingPickUpLstRp> GetBookingPickUpLstAsync(GetBookingPickUpLstRt pRt);

        GetBookingPickUpLstRp GetBookingPickUpLst(GetBookingPickUpLstRt pRt);

        #endregion PickUp Booking

        #region PersonTravelDoc

        GetPersonTravelDocListRp GetPersonTravelDocList(GetPersonTravelDocListRt pRt);

        GetAirTicketRouteLstRp GetAirTicketRouteLst(GetAirTicketRouteLstRt getAirTicketRoutesRt);

        SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType pType);

        GetCasinoByPersonRp GetCasinoByPerson(GetCasinoByPersonRt pRt);

        #endregion PersonTravelDoc

        #region Air Ticket

        GetPassengerDetailsByAirTicketNoRp GetPassengerDetailsByAirTicketNo(GetPassengerDetailsByAirTicketNoRt pRt);

        GetBookingAirTicketRp GetBookingAirTicket(GetBookingAirTicketRt getBookingAirTicketRt);

        Task<GetBookingAirTicketRp> GetBookingAirTicketAsync(GetBookingAirTicketRt getBookingAirTicketRt);

        ActionBookingAirTicketRp ActionBookingAirTicket(ActionBookingAirTicketRt pRt, ActionType pType);

        GetBookingAirTicketLstRp GetBookingAirTicketLst(GetBookingAirTicketLstRt getBookingAirTicketRt);

        GetAirTicketPassengerLstRp GetAirTicketPassengerLst(GetAirTicketPassengerLstRt pRt);

        Task<GetPassengerTravelDocsRp> GetPassengerTravelDocsAsync(GetPassengerTravelDocRt pGetPassengerTravelDocRt);

        GetPassengerTravelDocsRp GetPassengerTravelDocs(GetPassengerTravelDocRt pGetPassengerTravelDocRt);

        #endregion Air Ticket

        #region Passenger Details

        ActionPassengerDetailsRp ActionPassengerDetails(ActionPassengerDetailsRt pRt, ActionType pType, long pBookingRid);

        GetPassengerDuplicateValuesRp GetPassengerDuplicateValues(GetPassengerDuplicateValuesRt pRt);

        #endregion Passenger Details

        #region "ICheckInServiceRepository"

        #region Check-In Service

        GetCheckInServiceRp GetCheckinServiceAirTicket(GetCheckInServiceRt pRt);

        Task<GetCheckInServiceRp> GetCheckinServiceAirTicketAsync(GetCheckInServiceRt pRt);

        Task<GetCheckInServiceLstRp> GetCheckInServiceLstAsync(GetCheckInServiceRt pRt);

        ActionCheckInServiceRp ActionCheckInService(ActionCheckInServiceRt pRt, ActionType pType);

        GetCheckInPassengerDetailListRp GetCheckInPassengerDetailList(GetCheckInPassengerDetailListRt pRt);

        Task<GetCheckInPassengerDetailListRp> GetCheckInPassengerDetailListAsync(GetCheckInPassengerDetailListRt pRt);

        #endregion Check-In Service

        #endregion "ICheckInServiceRepository"

        #region "IFerryRepository"

        #region AllotmentofFerryRecord

        Task<GetAllotmentsofFerryRecordRp> GetAllotmentsofFerryRecordAsync(GetAllotmentsofFerryRecordRt GetAllotmentsofFerryRecordRt);

        SetAllotmentsofFerryRecordRp SetAllotmentsofFerryRecord(SetAllotmentsofFerryRecordRt SetAllotmentsofFerryRecordRt, ActionType type);

        #endregion AllotmentofFerryRecord

        #region TicketPricing

        GetTicketPricingRp GetTicketPricing(GetTicketPricingRt GetTicketPricingRt);

        Task<GetTicketPricingRp> GetTicketPricingAsync(GetTicketPricingRt GetTicketPricingRt);

        SetTicketPricingRp SetTicketPricing(SetTicketPricingRt SetAllotmentsofFerryRecordRt, ActionType type);

        Task<SetUnitPriceAndCostByRowIdRp> SetUnitPriceAndCostByRowIdAsync(SetUnitPriceAndCostByRowIdRt pRt, ActionType pType);

        SetUnitPriceAndCostByRowIdRp SetUnitPriceAndCostByRowId(SetUnitPriceAndCostByRowIdRt pRt, ActionType pType);

        #endregion TicketPricing

        #region BookingFerry

        Task<GetBookingFerryRp> GetBookingFerryAsync(GetBookingFerryRt pGetBookingFerryRt);

        GetBookingFerryLstRp GetBookingFerryLst(GetBookingFerryRt pGetBookingFerryRt);

        Task<GetBookingFerryLstRp> GetBookingFerryLstAsync(GetBookingFerryRt pGetBookingFerryRt);

        Task<GetBookingFerryTicketsAllotmentLstRp> GetBookingFerryTicketsAllotmentLstAsync(GetBookingFerryTicketsAllotmentLstRt pGetBookingFerryTicketsAllotmentLstRt);

        GetBookingFerryRp GetBookingFerry(GetBookingFerryRt pGetBookingFerryRt);

        ActionBookingFerryRp ActionBookingFerry(ActionBookingFerryRt pGctionBookingRt, ActionType PType);

        long? GetMaxRecieptNoFerry();

        #endregion BookingFerry

        #region GetUpdateFerryHelicopterTicketsCost

        Task<GetUpdateFerryHelicopterTicketsCostRp> GetUpdateFerryHelicopterTicketsCostAsync(GetUpdateFerryHelicopterTicketsCostRt GetUpdateFerryHelicopterTicketsCostRt);

        GetUpdateFerryHelicopterTicketsCostRp GetUpdateFerryHelicopterTicketsCost(GetUpdateFerryHelicopterTicketsCostRt GetUpdateFerryHelicopterTicketsCostRt);

        SetUpdateFerryHelicopterTicketsCostRp SetUpdateFerryHelicopterTicketsCost(SetUpdateFerryHelicopterTicketsCostRt SetUpdateFerryHelicopterTicketsCostRt, ActionType type);

        #endregion GetUpdateFerryHelicopterTicketsCost

        #region eVoucher

        Task<GeteVoucherRp> GeteVoucherAsync(GeteVoucherRt GeteVoucherRt);

        GeteVoucherRp GeteVoucher(GeteVoucherRt GeteVoucherRt);

        SeteVoucherRp SeteVoucher(SeteVoucherRt SeteVoucherRt, ActionType type);

        #endregion eVoucher

        #region TicketCollection

        Task<GetTicketCollectionRp> GetTicketCollectionAsync(GetTicketCollectionRt GetTicketCollectionRt);

        GetTicketCollectionRp GetTicketCollection(GetTicketCollectionRt GetTicketCollectionRt);

        #endregion TicketCollection

        #region AllotmentTicket

        Task<GetAllotmentTicketRp> GetAllotmentTicketAsync(GetAllotmentTicketRt GetAllotmentTicketRt);

        GetAllotmentTicketRp GetAllotmentTicket(GetAllotmentTicketRt GetAllotmentTicketRt);

        SetAllotmentTicketRp SetAllotmentTicket(SetAllotmentTicketRt SetAllotmentTicketRt, ActionType type);

        #endregion AllotmentTicket

        #region Booking

        Task<GetBookingRp> GetBookingAsync(GetBookingRt GetBookingRt);

        GetBookingRp GetBooking(GetBookingRt GetBookingRt);

        SetBookingRp SetBooking(SetBookingRt SetBookingRt, ActionType type);

        #endregion Booking

        #region RouteWithAvailbleTickets

        Task<GetRouteWithAvailbleTicketsRp> GetRouteWithAvailbleTicketsAsync(GetRouteWithAvailbleTicketsRt GetTicketPricingRt);

        #endregion RouteWithAvailbleTickets

        #region BookingHeli

        Task<GetBookingHeliRp> GetBookingHeliAsync(GetBookingHeliRt GetBookingHeliRt);

        Task<GetBookingHeliLstRp> GetBookingHeliLstAsync(GetBookingHeliRt pGetBookingHeliRt);

        GetBookingHeliRp GetBookingHeli(GetBookingHeliRt GetBookingHeliRt);

        ActionBookingHeliRp ActionBookingHeli(ActionBookingHeliRt pRt, long? pBookingId, ActionType pType);

        Task<GetPriceCostAndHandlingFeeRp> GetPriceCostAndHandlingFee(GetPriceCostAndHandlingFeeRt GetPriceCostAndHandlingFeeRt);

        #endregion BookingHeli

        #endregion "IFerryRepository"

        #region "IHotelRepository"

        #region GetHotelBookingRequestDtl

        Task<GetHotelBookingRequestRp> GetHotelBookingRequestDtlAsync(GetHotelBookingRequestDtlRt getHotelBookingRequestDtlRt);

        GetHotelBookingRequestRp GetHotelBookingRequestDtl(GetHotelBookingRequestDtlRt getHotelBookingRequestDtlRt);

        Task<GetServiceCoutnerListByHotelRp> GetServiceCoutnerListByHotelAsync(GetServiceCoutnerListByHotelRt getServiceCoutnerListByHotelRt);

        GetServiceCoutnerListByHotelRp GetServiceCoutnerListByHotel(GetServiceCoutnerListByHotelRt getServiceCoutnerListByHotelRt);

        #endregion GetHotelBookingRequestDtl

        #region ActionHotelBookingRequest

        ActionHotelBookingRequestRp ActionHotelBookingRequest(ActionHotelBookingRequestRt ActionRoomAllotRt, ActionType type);

        #endregion ActionHotelBookingRequest

        #region ActionRoomBookingDetails

        ActionRoomBookingDetailsRp ActionRoomBookingDetails(ActionRoomBookingDetailsRt pRt, ActionType type);

        Task<ActionRoomBookingDetailsRp> ActionRoomBookingDetailsAsync(ActionRoomBookingDetailsRt pRt, ActionType type);

        #endregion ActionRoomBookingDetails

        #region RoomAllotmentDailyRecord

        Task<GetRoomAllotmentDailyRecordRp> GetRoomAllotmentDailyRecordAsync(GetRoomAllotmentDailyRecordRt getRoomAllotmentDailyRecordRt);

        GetRoomAllotmentDailyRecordRp GetRoomAllotmentDailyRecord(GetRoomAllotmentDailyRecordRt getRoomAllotmentDailyRecordRt);

        SetRoomAllotmentDailyRecordRp SetRoomAllotmentDailyRecord(SetRoomAllotmentDailyRecordRt pRt, ActionType pType);

        Task<GetHotelAllotmentDailyRecordRp> GetHotelAllotmentDailyRecordAsync(GetHotelAllotmentDailyRecordRt getHotelAllotmentDailyRecordRt);

        GetHotelAllotmentDailyRecordRp GetHotelAllotmentDailyRecord(GetHotelAllotmentDailyRecordRt getHotelAllotmentDailyRecordRt);

        Task<GetHotelRequestDtlRp> GetHotelRequestDtlAsync(GetHotelRequestDtlRt getHotelRequestDtlRt);

        GetHotelRequestPriorityHotelsRp GetHotelRequestPriorityHotels(GetHotelRequestPriorityHotelsRt getHotelRequestRt);

        Task<GetHotelRequestPriorityHotelsRp> GetHotelRequestPriorityHotelsAsync(GetHotelRequestPriorityHotelsRt getHotelRequestRt);

        GetHotelRequestDtlRp GetHotelRequestDtl(GetHotelRequestDtlRt getHotelRequestDtlRt);

        GetHotelRequestDtlLstRp GetHotelRequestDtlLst(GetHotelRequestDtlLstRt pRt);

        Task<GetLockServiceCounterForHotelRequestRp> GetLockServiceCounterForHotelRequestAsync(GetLockServiceCounterForHotelRequestRt GetLockServiceCounterForHotelRequestRt);

        GetLockServiceCounterForHotelRequestRp GetLockServiceCounterForHotelRequest(GetLockServiceCounterForHotelRequestRt getLockServiceCounterForHotelRequestRt);

        SetLockServiceCounterForHotelRequestRp SetLockServiceCounterForHotelRequest(SetLockServiceCounterForHotelRequestRt pRt, ActionType pType);

        SetHotelRequestDtlRp SetHotelRequestDtl(SetHotelRequestDtlRt pRt, ActionType pType);

        #endregion RoomAllotmentDailyRecord

        #region RoomBookingDetails

        Task<GetRoomBookingDetailsRp> GetRoomBookingDetailsAsync(GetRoomBookingDetailsRt GetRoomBookingDetailsRt);

        GetRoomBookingDetailsRp GetRoomBookingDetails(GetRoomBookingDetailsRt GetRoomBookingDetailsRt);

        GetRoomPricingDetailsByRoomIdAllotmentIdRp GetRoomPricingDetailsByRoomIdAllotmentId(GetRoomPricingDetailsByRoomIdAllotmentIdRt prt);

        GetHotelDailyCheckInRecordByRoombookingIdRp GetHotelDailyCheckInRecordByRoombookingId(GetHotelDailyCheckInRecordByRoombookingIdRt prt);

        GetHotelListRp GetHotelList(GetHotelListRt prt);
        Task<GetRoomBookingLstRp> GetRoomBookingLstAsync(GetRoomBookingLstRt GetRoomBookingLstRt);

        GetRoomBookingLstRp GetRoomBookingLst(GetRoomBookingLstRt GetRoomBookingLstRt);

        GetRoomBookingLstByHotelRidRp GetRoomBookingLstByHotelRid(GetRoomBookingLstByHotelRidRt GetRoomBookingLstByHotelRidRt);

        void CheckRoomKeyPasscode(ref string pKeyPasscode);
        #endregion RoomBookingDetails

        #region Hote Booking

        ActionBookingHotelRp ActionBookingHotel(ActionBookingHotelRt pRt, ActionType pType);

        Task<GetBookingHotelRp> GetBookingHotelAsync(GetBookingHotelRt getBookingHotelRt);

        Task<GetBookingHotelLstRp> GetBookingHotelLstAsync(GetBookingHotelLstRt getBookingHotelRt);

        GetBookingHotelRp GetBookingHotel(GetBookingHotelRt getBookingHotel);

        GetAssignedRoomBookingDetailsRp GetAssignedRoomBookingDetails(GetAssignedRoomBookingDetailsRt getAssignedRoomBookingDetails);

        GetAssignedHotelBookingDetailsRp GetAssignedHotelBookingDetails(GetAssignedHotelBookingDetailsRt getAssignedHotelBookingDetails);

        Task<GetAssignedHotelBookingDetailsRp> GetAssignedHotelBookingDetailsAsync(GetAssignedHotelBookingDetailsRt getAssignedHotelBookingDetails);

        SetHotelRequestRp SetHotelRequest(SetHotelRequestRt pRt, ActionType pType);

        GetHotelBookingsByRequestRidRp GetHotelBookingsByRequestRid(GetHotelBookingsByRequestRidRt pGetHotelBookingsByRequestRid);

        Task<GetBookingHotelByBookingRidRp> GetBookingHotelByBookingRidAsync(GetBookingHotelByBookingRidRt pRt);

        #endregion Hote Booking

        #endregion "IHotelRepository"

        #region "IPrivatePlaneRepository"

        #region Private Plane

        Task<GetBookingPrivatePlaneRp> GetBookingPrivatePlaneAsync(GetBookingPrivatePlaneRt GetBookingPrivatePlaneRt);

        GetBookingPrivatePlaneRp GetBookingPrivatePlane(GetBookingPrivatePlaneRt GetBookingPrivatePlaneRt);

        Task<GetBookingPrivatePlaneLstRp> GetBookingPrivatePlaneLstAsync(GetBookingPrivatePlaneRt GetBookingPrivatePlaneRt);

        Task<GetBookingPrivatePlaneByBookingRIdRp> GetBookingPrivatePlaneByBookingRId(GetBookingPrivatePlaneByBookingRIdRt GetBookingPrivatePlaneByBookingRIdRt);

        ActionBookingPrivatePlaneRp ActionBookingPrivatePlane(ActionBookingPrivatePlaneRt ActionBookingPrivatePlaneRt, long pBookingId, ActionType type);

        GetPrivatePlaneRouteDtlLstRp GetPrivatePlaneRouteDtlLst(GetPrivatePlaneRouteDtlLstRt pRt);

        Task<GetPrivatePlaneRouteDtlLstRp> GetPrivatePlaneRouteDtlLstAsync(GetPrivatePlaneRouteDtlLstRt pRt);

        #endregion Private Plane

        #endregion "IPrivatePlaneRepository"

        #region "IRestaurantRepository"

        #region RestaurantBooking

        GetBookingRestaurantRp GetBookingRestaurant(GetBookingRestaurantRt pGetBookingRestaurantRt);

        Task<GetBookingRestaurantRp> GetBookingRestaurantAsync(GetBookingRestaurantRt pGetBookingRestaurantRt);

        ActionBookingRestaurantRp ActionBookingRestaurant(ActionBookingRestaurantRt pRt, ActionType pType);

        ActionBookingRestaurantRp ActionBookingRestaurant(ActionBookingRestaurantRt pRt, long pBookingId, ActionType pType);

        Task<GetBookingRestaurantLstRp> GetBookingRestaurantLstAsync(GetBookingRestaurantRt pGetBookingRestaurantRt);

        #endregion RestaurantBooking

        #endregion "IRestaurantRepository"

        #region "ITravelPackageRepository"

        #region Travel Package

        Task<GetBookingTravelPackageRp> GetBookingTravelPackageAsync(GetBookingTravelPackageRt GetBookingTravelPackageRt);

        Task<GetBookingTravelPackageLstRp> GetBookingTravelPackageLstAsync(GetBookingTravelPackageRt GetBookingTravelPackageRt);
        GetBookingTravelPackageLstRp GetBookingTravelPackageLst(GetBookingTravelPackageRt GetBookingTravelPackageRt);

        GetBookingTravelPackageRp GetBookingTravelPackage(GetBookingTravelPackageRt pRt);

        Task<GetFerryDetailsByPackageIdRp> GetFerryDetailsByPackageIdAsync(GetFerryDetailsByPackageIdRt getFerryDetailsByPackageIdRt);

        GetFerryDetailsByPackageIdRp GetFerryDetailsByPackageId(GetFerryDetailsByPackageIdRt pRt);

        Task<GetHeliDetailsByPackageIdRp> GetHeliDetailsByPackageIdAsync(GetHeliDetailsByPackageIdRt getHeliDetailsByPackageIdRt);

        GetHeliDetailsByPackageIdRp GetHeliDetailsByPackageId(GetHeliDetailsByPackageIdRt pRt);

        Task<GetBookingTourDetailsByPackageIdRp> GetBookingTourDetailsByPackageIdAsync(GetBookingTourDetailsByPackageIdRt getBookingTourDetailsByPackageIdRt);

        GetBookingTourDetailsByPackageIdRp GetBookingTourDetailsByPackageId(GetBookingTourDetailsByPackageIdRt pRt);

        Task<GetAirTicketDetailsByPackageIdRp> GetAirTicketDetailsByPackageIdAsync(GetAirTicketDetailsByPackageIdRt getAirTicketDetailsByPackageIdRt);

        GetAirTicketDetailsByPackageIdRp GetAirTicketDetailsByPackageId(GetAirTicketDetailsByPackageIdRt pRt);

        Task<GetAddExpDetailsByPackageIdRp> GetAddExpDetailsByPackageIdAsync(GetAddExpDetailsByPackageIdRt getAddExpDetailsByPackageIdRt);

        GetAddExpDetailsByPackageIdRp GetAddExpDetailsByPackageId(GetAddExpDetailsByPackageIdRt pRt);

        Task<GetShowTicketBookingDetailsByPkgIdRp> GetShowTicketBookingDetailsByPkgIdAsync(GetShowTicketBookingDetailsByPkgIdRt getShowTicketBookingDetailsByPkgIdRt);

        GetShowTicketBookingDetailsByPkgIdRp GetShowTicketBookingDetailsByPkgId(GetShowTicketBookingDetailsByPkgIdRt pRt);

        Task<GetHotelBookingRequestDetailsByPkgIdRp> GetHotelBookingRequestDetailsByPkgIdAsync(GetHotelBookingRequestDetailsByPkgIdRt getHotelBookingRequestDetailsByPkgIdRt);

        GetHotelBookingRequestDetailsByPkgIdRp GetHotelBookingRequestDetailsByPkgId(GetHotelBookingRequestDetailsByPkgIdRt pRt);

        #endregion Travel Package

        #region Action Travel Package

        ActionBookingTravelPackageRp ActionBookingTravelPackage(ActionBookingTravelPackageRt pRt, ActionType type);

        #endregion Action Travel Package

        #endregion "ITravelPackageRepository"

        #region "IVisaRepository"

        GetBookingVisaRp GetBookingVisaResult(GetBookingVisaRt pGetEBookingVisaRt);

        Task<GetBookingVisaRp> GetBookingVisaResultAsync(GetBookingVisaRt pGetEBookingVisaRt);

        ActionBookingVisaRp ActionBookingVisaListResult(ActionBookingVisaRt pActionBookingVisaRt, long bookingId, ActionType pActionType);

        Task<GetBookingVisaLstRp> GetBookingVisaLstResultAsync(GetBookingVisaRt pRt);
        GetBookingVisaLstRp GetBookingVisaLstResult(GetBookingVisaRt pRt);

        #region VisaCollection

        Task<GetVisaCollectionRp> GetVisaCollectionAsync(GetVisaCollectionRt GetVisaCollectionRt);

        GetVisaCollectionRp GetVisaCollection(GetVisaCollectionRt GetVisaCollectionRt);

        SetVisaCollectionRp SetVisaCollection(SetVisaCollectionRt SetVisaCollectionRt, ActionType type);

        #endregion VisaCollection

        #endregion "IVisaRepository"

        #region AirtTicket Details By Order No

        GetAirTicketDetailsByOrderNoRp GetAirticketDetailsByOrderNo(GetAirTicketDetailsByOrderNoRt GetAirTicketDetailsByOrderNoRt);

        #endregion AirtTicket Details By Order No

        #region Check is RoomNumber existing 
        GetRoomNoRp CheckRoomNo(GetRoomNoRt pRt);
        #endregion

        GetPassengerDetailsByBookingIdRp GetPassengerDetailsId(GetPassengerDetailsByBookingIdRt pRt);

        Task<GetPassengerDetailsByBookingIdRp> GetPassengerDetailsIdAsync(GetPassengerDetailsByBookingIdRt pRt);

        GetRestaurantSettingsRp GetRestaurantSetting(GetRestaurantSettingsRt pRt);

        Task<GetRestaurantSettingsRp> GetRestaurantSettingAsync(GetRestaurantSettingsRt pRt);

        GetRestaurantSettingByNameRp GetRestaurantSettingByName(GetRestaurantSettingByNameRt pRt);

        Task<GetRestaurantSettingByNameRp> GetRestaurantSettingByNameAsync(GetRestaurantSettingByNameRt pRt);

        GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt);

        Task<GetAgentAuthList_ByAgentCodeInForPassengerRp> GetAgentAuthList_ByAgentCodeInForPassengerAsync(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt);

        GetMUsr_ByIdRp GetMUsr_ById(GetMUsr_ByIdRt pRt);

        Task<GetMUsr_ByIdRp> GetMUsr_ByIdAsync(GetMUsr_ByIdRt pRt);

        GetPersonRp GetPerson(GetPersonRt pRt);

        Task<GetPersonRp> GetPersonAsync(GetPersonRt pRt);

        GetPersonAuthRp GetPersonAuth(GetPersonRt pRt);

        Task<GetPersonAuthRp> GetPersonAuthAsync(GetPersonRt pRt);

        GetPersonListRp GetPersonList();

        Task<GetPersonListRp> GetPersonListAsync();

        GetHotelRp GetHotel(GetHotelRt pRt);

        Task<GetHotelRp> GetHotelAsync(GetHotelRt pRt);

        GetHotelRoomRp GetHotelRoom(GetHotelRoomRt pRt);

        Task<GetHotelRoomRp> GetHotelRoomAsync(GetHotelRoomRt pRt);

        GetRoomAllotmentRp GetRoomAllotment(GetRoomAllotmentRt pRt);

        Task<GetRoomAllotmentRp> GetRoomAllotmentAsync(GetRoomAllotmentRt pRt);
        GetRoomAllotmentNoServiceCounterRp GetRoomAllotmentNoServiceCounter(GetRoomAllotmentRt pRt);

        CRM_GetAgentAuthList_ByAgentCodeRp CRM_GetAgentAuthList_ByAgentCode(CRM_GetAgentAuthList_ByAgentCodeRt pRt);

        Task<CRM_GetAgentAuthList_ByAgentCodeRp> CRM_GetAgentAuthList_ByAgentCodeAsync(CRM_GetAgentAuthList_ByAgentCodeRt pRt);

        GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt pRt);

        Task<GetTicketCollectionPointRp> GetTicketCollectionPointAsync(GetTicketCollectionPointRt pRt);

        GetRouteRp GetRoute(GetRouteRt pRt);

        Task<GetRouteRp> GetRouteAsync(GetRouteRt pRt);

        GetExpenseTypeRp GetExpenseType(GetExpenseTypeRt pRt);

        Task<GetExpenseTypeRp> GetExpenseTypeAsync(GetExpenseTypeRt pRt);

        GetExpenseSubtypeRp GetExpenseSubtype(GetExpenseSubtypeRt pRt);

        Task<GetExpenseSubtypeRp> GetExpenseSubtypeAsync(GetExpenseSubtypeRt pRt);

        GetVoucherRp GetVoucher(GetVoucherRt pRt);

        Task<GetVoucherRp> GetVoucherAsync(GetVoucherRt pRt);

        GetShowRp GetShow(GetShowRt pRt);

        Task<GetShowRp> GetShowAsync(GetShowRt pRt);

        GetPassengerDetailListByTypeRp GetPassengerDetailListByType(GetPassengerDetailListByTypeRt pRt);

        Task<GetPassengerDetailListByTypeRp> GetPassengerDetailListByTypeAsync(GetPassengerDetailListByTypeRt pRt);

        GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pRt);

        Task<GetDocumentByRowIDRp> GetDocumentByRowIDAsync(GetDocumentByRowIDRt pRt);

        SetDocumentRp SetDocument(SetDocumentRt pRt);

        Task<SetDocumentRp> SetDocumentAsync(SetDocumentRt pRt);

        Task<GetServiceCounterRp> GetServiceCounterAsync(GetServiceCounterRt GetServiceCounterRt);
        GetServiceCounterRp GetServiceCounter(GetServiceCounterRt GetServiceCounterRt);
        GetAssignedRoomTaskSheetLstRp GetAssignedRoomTaskSheetLst(GetAssignedRoomTaskSheetLstRt pRt);

        GetHotelCheckInLstByHotelChangeRidRp GetHotelCheckInLstByHotelChangeRid(GetHotelCheckInLstByHotelChangeRidRt pRt);

        #region Cash Transfer
        GetCashTransferRp GetCashTransfer(GetCashTransferRt pRt);

        GetCashTransferLstRp GetCashTransferLst(GetCashTransferLstRt pRt);

        SetCashTransferRp SetCashTransfer(SetCashTransferRt pRt);

        GetCashTransferDtlRp GetCashTransferDtl(GetCashTransferDtlRt pRt);

        GetCashTransferDtlLstRp GetCashTransferDtlLst(GetCashTransferDtlLstRt pRt);

        SetCashTransferDtlRp SetCashTransferDtl(SetCashTransferDtlRt pRt);

        GetBookingByCashTransferRp GetBookingByCashTransfer(GetBookingByCashTransferRt pRt);

        GetCashTransferLst_UserControlRp GetCashTransferLst_UserControl(GetCashTransferLst_UserControlRt pRt);

        GetCashTransferByBookingRp GetCashTransferByBooking(GetCashTransferByBookingRt pRt);

        ActionCashTransferRp ActionCashTransfer(ActionCashTransferRt pRt);

        GetAgentChipsByCage_CRMRp GetAgentChipsByCage_CRM(GetAgentChipsByCage_CRMRt pRt);

        GetAgentHoldAmount_ByCurrCode_CRMRp GetAgentHoldAmount_ByCurrCode_CRM(GetAgentHoldAmount_ByCurrCode_CRMRt pRt);
        Task<GetCashTransferRp> GetCashTransferAsync(GetCashTransferRt pRt);

        Task<GetCashTransferLstRp> GetCashTransferLstAsync(GetCashTransferLstRt pRt);

        Task<SetCashTransferRp> SetCashTransferAsync(SetCashTransferRt pRt);

        Task<GetCashTransferDtlRp> GetCashTransferDtlAsync(GetCashTransferDtlRt pRt);

        Task<GetCashTransferDtlLstRp> GetCashTransferDtlLstAsync(GetCashTransferDtlLstRt pRt);

        Task<SetCashTransferDtlRp> SetCashTransferDtlAsync(SetCashTransferDtlRt pRt);

        Task<GetBookingByCashTransferRp> GetBookingByCashTransferAsync(GetBookingByCashTransferRt pRt);

        Task<ActionCashTransferRp> ActionCashTransferAsync(ActionCashTransferRt pRt);

        Task<GetCashTransferLst_UserControlRp> GetCashTransferLst_UserControlAsync(GetCashTransferLst_UserControlRt pRt);

        Task<GetCashTransferByBookingRp> GetCashTransferByBookingAsync(GetCashTransferByBookingRt pRt);
        GetCashTransferCageDtlRp GetCashTransferCageDtl(GetCashTransferCageDtlRt pRt);
        Task<GetCashTransferCageDtlRp> GetCashTransferCageDtlAsync(GetCashTransferCageDtlRt pRt);
        GetCashTransferInAgentLstRp GetCashTransferInAgentLst();
        #endregion Cash Transfer

        #region TravelPackageTypeLst

        Task<GetTravelPackageTypeLstRp> GetTravelPackageTypeLstAsync(GetTravelPackageTypeLstRt GetTravelPackageTypeRt);

        GetTravelPackageTypeLstRp GetTravelPackageTypeLst(GetTravelPackageTypeLstRt GetTravelPackageTypeRt);

        #endregion 

        #region Spa

        GetSpaListRp GetSpaList(GetSpaListRt pGetSpaListRt);

        #endregion

        #region 部門酒店訂房管理    
        GetDeptRoomRequestHotelLstRp GetDeptRoomRequestHotelLst(GetDeptRoomRequestHotelLstRt pRt);
        GetDeptRoomRequestSummaryLstRp GetDeptRoomRequestSummaryLst(GetDeptRoomRequestSummaryLstRt pRt);

        SetDeptRequsetRoomRp SetDeptRequsetRoom(SetDeptRequsetRoomRt pRt);

        SetDeptResponseRoomRp SetDeptResponseRoom(SetDeptResponseRoomRt pRt);

        GetDeptRequestRoomLstRp GetDeptRequestRoomLst(GetDeptRequestRoomLstRt pRt);

        GetDeptResponseRoomLstRp GetDeptResponseRoomLst(GetDeptResponseRoomLstRt pRt);

        GetDeptRoomCalendarSummaryRp GetDeptRoomCalendarSummary(GetDeptRoomCalendarSummaryRt pRt);

        GetEventCalendarSummaryRp GetEventCalendarSummary(GetEventCalendarSummaryRt pRt);

        GetRollingAndWinLossForThreeMonthRp GetRollingAndWinLossForThreeMonth(GetRollingAndWinLossForThreeMonthRt pRt);

        GetAgentIdentityRp GetAgentIdentity(GetAgentIdentityRt pRt);

        GetDeptRequestRoomByRowIdRp GetDeptRequestRoomByRowId(GetDeptRequestRoomByRowIdRt pRt);
        #endregion
    }
}