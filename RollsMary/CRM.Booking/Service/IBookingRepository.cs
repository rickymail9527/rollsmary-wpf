using CRM.Booking.BookingService;
using RollsMary.Share.Global.Constants;

namespace CRM.Booking.Service {
    public interface IBookingRepository {
        GetBookingRp GetBooking(GetBookingRt pRt);

        GetVoucherByBookingRidRp GetVoucherByBookingRid(GetVoucherByBookingRidRt pRt);

        GetTicketCollectionByBookingRidRp GetTicketCollectionByBookingRid(GetTicketCollectionByBookingRidRt pRt);

        GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt pRt);

        GetRouteRp GetRoute(GetRouteRt pRt);

        GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt);

        GetMUsr_ByIdRp GetMUsr_ById(GetMUsr_ByIdRt pRt);

        GetProgramAgentLstRp GetProgramAgentLst(GetProgramAgentLstRt pRt);

        GetProgramLstRp GetProgramLst(GetProgramLstRt pRt);

        #region 其他消費
        ActionBookingAdditionalExpensesRp ActionBookingAdditionalExpenses(ActionBookingAdditionalExpensesRt pRt, long pBookingRid, ActionType pType);

        GetAdditionalExpenseByBookingRefRidRp GetAdditionalExpenseByBookingRefRid(GetAdditionalExpenseByBookingRefRidRt pRt);

        GetAdditionalExpenseByBookingRidRp GetAdditionalExpenseByBookingRid(GetAdditionalExpenseByBookingRidRt pRt);

        GetAdditionalExpenseByTravelPkgRidRp GetAdditionalExpenseByTravelPkgRid(GetAdditionalExpenseByTravelPkgRidRt pRt);

        GetAdditionalExpenseLstRp GetAdditionalExpenseLst(GetAdditionalExpenseLstRt pRt);

        GetExpenseTypeRp GetExpenseType(GetExpenseTypeRt pRt);

        GetExpenseSubtypeRp GetExpenseSubtype(GetExpenseSubtypeRt pRt);

        GetSpaListRp GetSpaList(GetSpaListRt pRt);
        #endregion

        #region 門票
        ActionBookingShowTicketRp ActionBookingShowTicket(ActionBookingShowTicketRt pRt, ActionType pType);

        GetBookingShowByBookingRidRp GetBookingShowByBookingRid(GetBookingShowByBookingRidRt pRt);

        GetBookingShowByTravelPkgRidRp GetBookingShowByTravelPkgRid(GetBookingShowByTravelPkgRidRt pRt);

        GetBookingShowLstRp GetBookingShowLst(GetBookingShowLstRt pRt);

        GetShowTicketPriceByBookingShowIdRp GetShowTicketPriceByBookingShowID(GetShowTicketPriceByBookingShowIdRt pRt);

        GetShowRp GetShow(GetShowRt pRt);
        #endregion

        #region 警察開路
        ActionBookingLeadingRp ActionBookingLeading(ActionBookingLeadingRt pRt, ActionType pType);

        GetBookingLeadingByBookingRidRp GetBookingLeadingByBookingRid(GetBookingLeadingByBookingRidRt pRt);

        GetBookingLeadingByTravelPkgRidRp GetBookingLeadingByTravelPkgRid(GetBookingLeadingByTravelPkgRidRt pRt);

        GetBookingLeadingLstRp GetBookingLeadingLst(GetBookingLeadingLstRt pRt);
        #endregion

        #region 導遊
        ActionBookingTourRp ActionBookingTour(ActionBookingTourRt pRt, ActionType pType);

        GetBookingTourGuideByBookingRidRp GetBookingTourGuideByBookingRid(GetBookingTourGuideByBookingRidRt pRt);

        GetBookingTourGuideByTravelPkgRidRp GetBookingTourGuideByTravelPkgRid(GetBookingTourGuideByTravelPkgRidRt pRt);

        GetBookingTourGuideLstRp GetBookingTourGuideLst(GetBookingTourGuideLstRt pRt);
        #endregion

        #region 機票
        ActionBookingAirTicketRp ActionBookingAirTicket(ActionBookingAirTicketRt pRt, ActionType pType);

        GetBookingAirTicketByBookingRidRp GetBookingAirTicketByBookingRid(GetBookingAirTicketByBookingRidRt pRt);

        GetBookingAirTicketByTravelPkgRidRp GetBookingAirTicketByTravelPkgRid(GetBookingAirTicketByTravelPkgRidRt pRt);

        GetBookingAirTicketLstRp GetBookingAirTicketLst(GetBookingAirTicketLstRt pRt);

        GetAirTicketPassengerLstRp GetAirTicketPassengerLst(GetAirTicketPassengerLstRt pRt);

        GetAirTicketRouteLstRp GetAirTicketRouteLst(GetAirTicketRouteLstRt pRt);
        #endregion

        #region 流動登機
        ActionCheckInServiceRp ActionCheckInService(ActionCheckInServiceRt pRt, ActionType pType);

        GetBookingCheckInServiceByBookingRidRp GetBookingCheckInServiceByBookingRid(GetBookingCheckInServiceByBookingRidRt pRt);

        GetBookingCheckInServiceByTravelPkgRidRp GetBookingCheckInServiceByTravelPkgRid(GetBookingCheckInServiceByTravelPkgRidRt pRt);

        GetBookingCheckInServiceLstRp GetBookingCheckInServiceLst(GetBookingCheckInServiceLstRt pRt);

        GetCheckInPassengerLstRp GetCheckInPassengerLst(GetCheckInPassengerLstRt pRt);

        GetAirTicketDetailsByOrderNoRp GetAirticketDetailsByOrderNo(GetAirTicketDetailsByOrderNoRt pRt);
        #endregion

        #region 機場服務

        ActionBookingPickUpRp ActionBookingPickUp(ActionBookingPickUpRt pRt, ActionType pType);

        GetBookingPickUpByBookingRidRp GetBookingPickUpByBookingRid(GetBookingPickUpByBookingRidRt pRt);

        GetBookingPickUpByTravelPkgRidRp GetBookingPickUpByTravelPkgRid(GetBookingPickUpByTravelPkgRidRt pRt);

        GetBookingPickUpLstRp GetBookingPickUpLst(GetBookingPickUpLstRt pRt);

        #endregion

        #region 直升機
        ActionBookingHeliRp ActionBookingHeli(ActionBookingHeliRt pRt, long? pBookingRid, ActionType pType);

        GetBookingHeliByBookingRidRp GetBookingHeliByBookingRid(GetBookingHeliByBookingRidRt pRt);

        GetBookingHeliByTravelPkgRidRp GetBookingHeliByTravelPkgRid(GetBookingHeliByTravelPkgRidRt pRt);

        GetBookingHeliLstRp GetBookingHeliLst(GetBookingHeliLstRt pRt);
        #endregion

        #region 船票
        ActionBookingFerryRp ActionBookingFerry(ActionBookingFerryRt pRt, ActionType pType);

        GetBookingFerryByBookingRidRp GetBookingFerryByBookingRid(GetBookingFerryByBookingRidRt pRt);

        GetBookingFerryByTravelPkgRidRp GetBookingFerryByTravelPkgRid(GetBookingFerryByTravelPkgRidRt pRt);

        GetBookingFerryLstRp GetBookingFerryLst(GetBookingFerryLstRt pRt);

        GetTicketPricingRp GetTicketPricing(GetTicketPricingRt pRt);

        SetTicketPricingRp SetTicketPricing(SetTicketPricingRt pRt, ActionType pType);

        GetAllotmentsofFerryRecordRp GetAllotmentsofFerryRecord(GetAllotmentsofFerryRecordRt pRt);

        SetAllotmentsofFerryRecordRp SetAllotmentsofFerryRecord(SetAllotmentsofFerryRecordRt pRt, ActionType pType);

        GetUpdateFerryHelicopterTicketsCostRp GetUpdateFerryHelicopterTicketsCost(GetUpdateFerryHelicopterTicketsCostRt pRt);

        SetUpdateFerryHelicopterTicketsCostRp SetUpdateFerryHelicopterTicketsCost(SetUpdateFerryHelicopterTicketsCostRt pRt, ActionType pType);

        GetAllotmentTicketRp GetAllotmentTicket(GetAllotmentTicketRt pRt);

        SetUnitPriceAndCostByRowIdRp SetUnitPriceAndCostByRowId(SetUnitPriceAndCostByRowIdRt pRt, ActionType pType);

        GetBookingFerryTicketsAllotmentLstRp GetBookingFerryTicketsAllotmentLst(GetBookingFerryTicketsAllotmentLstRt pRt);

        #endregion

        #region 私人飛機
        ActionBookingPrivatePlaneRp ActionBookingPrivatePlane(ActionBookingPrivatePlaneRt pRt, long pBookingRid, ActionType pType);

        GetBookingPrivatePlaneByBookingRidRp GetBookingPrivatePlaneByBookingRid(GetBookingPrivatePlaneByBookingRidRt pRt);

        GetBookingPrivatePlaneByTravelPkgRidRp GetBookingPrivatePlaneByTravelPkgRid(GetBookingPrivatePlaneByTravelPkgRidRt pRt);

        GetBookingPrivatePlaneLstRp GetBookingPrivatePlaneLst(GetBookingPrivatePlaneLstRt pRt);

        GetPrivatePlaneRouteDtlLstRp GetPrivatePlaneRouteDtlLst(GetPrivatePlaneRouteDtlLstRt pRt);

        #endregion

        #region 簽證
        ActionBookingVisaRp ActionBookingVisa(ActionBookingVisaRt pRt, long pBookingRid, ActionType pType);

        GetBookingVisaByBookingRidRp GetBookingVisaByBookingRid(GetBookingVisaByBookingRidRt pRt);

        GetBookingVisaByTravelPkgRidRp GetBookingVisaByTravelPkgRid(GetBookingVisaByTravelPkgRidRt pRt);

        GetBookingVisaLstRp GetBookingVisaLst(GetBookingVisaLstRt pRt);

        GetVisaCollectionRp GetVisaCollection(GetVisaCollectionRt pRt);
        #endregion

        #region 旅遊套票
        ActionBookingTravelPkgRp ActionBookingTravelPackage(ActionBookingTravelPkgRt pRt, ActionType pType);

        GetBookingTravelPackageByBookingRidRp GetBookingTravelPackageByBookingRid(GetBookingTravelPkgByBookingRidRt pRt);

        GetBookingTravelPackageLstRp GetBookingTravelPackageLst(GetBookingTravelPkgLstRt pRt);

        GetTravelPackageTypeLstRp GetTravelPackageTypeLst(GetTravelPackageTypeLstRt pRt);
        #endregion

        #region 餐廳
        ActionBookingRestaurantRp ActionBookingRestaurant(ActionBookingRestaurantRt pRt, long pBookingRid, ActionType pType);

        GetBookingRestaurantByBookingRidRp GetBookingRestaurantByBookingRid(GetBookingRestaurantByBookingRidRt pRt);

        GetBookingRestaurantByTravelPkgRidRp GetBookingRestaurantByTravelPkgRid(GetBookingRestaurantByTravelPkgRidRt pRt);

        GetBookingRestaurantLstRp GetBookingRestaurantLst(GetBookingRestaurantLstRt pRt);

        GetRestaurantSettingsRp GetRestaurantSettings(GetRestaurantSettingsRt pRt);

        GetRestaurantSettingByNameRp GetRestaurantSettingByName(GetRestaurantSettingByNameRt pRt);
        #endregion

        #region 酒店查詢

        ActionHotelBookingRequestRp ActionHotelBookingRequest(ActionHotelBookingRequestRt pRt, ActionType pType);

        GetHotelBookingRequestRp GetHotelBookingRequest(GetHotelBookingRequestRt pRt);

        GetAssignedRoomBookingDetailsRp GetAssignedRoomBookingDetails(GetAssignedRoomBookingDetailsRt pRt);

        GetAssignedHotelBookingDetailsRp GetAssignedHotelBookingDetails(GetAssignedHotelBookingDetailsRt pRt);

        GetServiceCoutnerListByHotelRp GetServiceCoutnerListByHotel(GetServiceCoutnerListByHotelRt pRt);

        GetHotelRequestPriorityHotelsRp GetHotelRequestPriorityHotels(GetHotelRequestPriorityHotelsRt pRt);

        GetHotelRequestDtlRp GetHotelRequestDtl(GetHotelRequestDtlRt pRt);

        GetHotelRequestDtlLstRp GetHotelRequestDtlLst(GetHotelRequestDtlLstRt pRt);

        SetHotelRequestDtlRp SetHotelRequestDtl(SetHotelRequestDtlRt pRt, ActionType pType);

        SetHotelRequestRp SetHotelRequest(SetHotelRequestRt pRt, ActionType pType);

        GetAssignedRoomTaskSheetLstRp GetAssignedRoomTaskSheetLst(GetAssignedRoomTaskSheetLstRt pRt);

        GetLockServiceCounterForHotelRequestRp GetLockServiceCounterForHotelRequest(GetLockServiceCounterForHotelRequestRt pRt);

        SetLockServiceCounterForHotelRequestRp SetLockServiceCounterForHotelRequest(SetLockServiceCounterForHotelRequestRt pRt, ActionType pType);
        #endregion

        #region 酒店
        ActionBookingHotelRp ActionBookingHotel(ActionBookingHotelRt pRt, ActionType pType);

        GetBookingHotelByBookingRidRp GetBookingHotelByBookingRid(GetBookingHotelByBookingRidRt pRt);

        GetBookingRoomByBookingHotelRidRp GetBookingRoomByBookingHotelRid(GetBookingRoomByBookingHotelRidRt pRt);

        GetHotelBookingsByRequestRidRp GetHotelBookingsByRequestRid(GetHotelBookingsByRequestRidRt pRt);

        GetBookingHotelLstRp GetBookingHotelLst(GetBookingHotelLstRt pRt);
        #endregion

        #region 房間
        ActionRoomBookingDetailsRp ActionRoomBookingDetails(ActionRoomBookingDetailsRt pRt, ActionType pType);

        GetBookingRoomByBookingRidRp GetBookingRoomByBookingRid(GetBookingRoomByBookingRidRt pRt);

        GetBookingRoomLstRp GetBookingRoomLst(GetBookingRoomLstRt pRt);

        GetRoomExpensesByRoomBookingIdRp GetRoomExpensesByRoomBookingId(GetRoomExpensesByRoomBookingIdRt pRt);

        GetHotelChangeCheckInListByRoomBookingRidRp GetHotelChangeCheckInListByRoomBookingRid(GetHotelChangeCheckInListByRoomBookingRidRt pRt);

        GetHotelAllotmentDailyLstRp GetHotelAllotmentDailyLst(GetHotelAllotmentDailyLstRt pRt);

        SetRoomAllotmentDailyRecordRp SetRoomAllotmentDailyRecord(SetRoomAllotmentDailyRecordRt pRt, ActionType pType);

        GetRoomPricingDetailsByRoomIdAllotmentIdRp GetRoomPricingDetailsByRoomIdAllotmentId(GetRoomPricingDetailsByRoomIdAllotmentIdRt pRt);

        GetHotelDailyCheckInRecordByRoombookingIdRp GetHotelDailyCheckInRecordByRoombookingId(GetHotelDailyCheckInRecordByRoombookingIdRt pRt);

        GetRoomAllotmentNoServiceCounterRp GetRoomAllotmentNoServiceCounter(GetRoomAllotmentNoServiceCounterRt pRt);

        GetHotelRoomRp GetHotelRoom(GetHotelRoomRt pRt);

        GetRoomAllotmentRp GetRoomAllotment(GetRoomAllotmentRt pRt);

        GetServiceCounterRp GetServiceCounter(GetServiceCounterRt pRt);

        GetRoomNoRp CheckRoomNo(GetRoomNoRt pRt);

        string GetRoomKeyPasscode();

        GetHotelDailyCheckInRecordRp GetHotelDailyCheckInRecordList(GetHotelDailyCheckInRecordListRt pRt);

        SetHotelDailyCheckInRecordRp SetHotelDailyCheckInRecord(SetHotelDailyCheckInRecordRt pRt, ActionType pType);

        GetAllotmentRoomLstRp GetAllotmentRoomLst(GetAllotmentRoomLstRt pRt);
        #endregion

        #region 更改入住日期
        ActionHotelChangeCheckInRp ActionHotelChangeCheckIn(ActionHotelChangeCheckInRt pRt);

        GetHotelChangeByBookingRoomIdRp GetHotelChangeByBookingRoomId(GetHotelChangeByBookingRoomRidRt pRt);

        GetHotelCheckInLstByHotelChangeRidRp GetHotelCheckInLstByHotelChangeRid(GetHotelCheckInLstByHotelChangeRidRt pRt);

        GetHotelChangeCheckInListRp GetHotelChangeCheckInList(GetHotelChangeCheckInListRt pRt);
        #endregion

        #region 乘客
        ActionPassengerDetailsRp ActionPassengerDetails(ActionPassengerDetailsRt pRt, long pBookingRid, ActionType pType);

        GetPassengerByBookingRidRp GetPassengerByBookingRid(GetPassengerByBookingRidRt pRt);

        GetPassengerDetailsByAirTicketNoRp GetPassengerDetailsByAirTicketNo(GetPassengerDetailsByAirTicketNoRt pRt);

        GetPassengerDetailListByTypeRp GetPassengerDetailListByType(GetPassengerDetailListByTypeRt pRt);

        SetPassengerDetailsRp SetPassengerDetails(SetPassengerDetailsRt pRt, ActionType pType);

        GetPassengerTravelDocsRp GetPassengerTravelDocs(GetPassengerTravelDocRt pRt);

        GetPersonTravelDocListRp GetPersonTravelDocList(GetPersonTravelDocListRt pRt);

        SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType pType);

        GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIdRt pRt);

        SetDocumentRp SetDocument(SetDocumentRt pRt);

        GetPersonRp GetPerson(GetPersonRt pRt);

        GetPersonAuthRp GetPersonAuth(GetPersonAuthRt pRt);

        GetCasinoByPersonRp GetCasinoByPerson(GetCasinoByPersonRt pRt);

        GetPriceCostAndHandlingFeeRp GetPriceCostAndHandlingFee(GetPriceCostAndHandlingFeeRt pRt);
        #endregion

        #region 部門酒店訂房管理    
        GetDeptRoomSummaryRp GetDeptRoomSummary(GetDeptRoomSummaryRt pRt);

        GetDeptRoomRequestHotelLstRp GetDeptRoomRequestHotelLst(GetDeptRoomRequestHotelLstRt pRt);

        SetDeptRequsetRoomRp SetDeptRequsetRoom(SetDeptRequsetRoomRt pRt);

        SetDeptResponseRoomRp SetDeptResponseRoom(SetDeptResponseRoomRt pRt);

        GetDeptRequestRoomLstRp GetDeptRequestRoomLst(GetDeptRequestRoomLstRt pRt);

        GetDeptResponseRoomLstRp GetDeptResponseRoomLst(GetDeptResponseRoomLstRt pRt);

        GetRollingWinLossForDeptRoomRp GetRollingWinLossForDeptRoom(GetRollingWinLossForDeptRoomRt pRt);

        GetAgentIdentityRp GetAgentIdentity(GetAgentIdentityRt pRt);

        GetDeptReqRoomHotelDailyLstRp GetDeptReqRoomHotelDailyLst(GetDeptReqRoomHotelDailyLstRt pRt);

        GetDeptRequestRoomReportRp GetDeptRequestRoomReport(GetDeptRequestRoomReportRt pRt);

        SetDeptReqRoomLogRp SetDeptReqRoomLog(SetDeptReqRoomLogRt pRt);

        GetDeptReqRoomLogByRowIdRp GetDeptReqRoomLogByRowId(GetDeptReqRoomLogByRowIdRt pRt);

        GetDeptReqRoomLogLstRp GetDeptReqRoomLogLst(GetDeptReqRoomLogLstRt pRt);

        GetDeptRequestRoomLstByAgentCodeRp GetDeptRequestRoomLstByAgentCode(GetDeptRequestRoomLstByAgentCodeRt pRt);

        GetAgentPortraitForDeptRoomRp GetAgentPortraitForDeptRoom(GetAgentPortraitForDeptRoomRt pRt);

        GetDeptRoomActionLogByDeptRespRoomRidRp GetDeptRoomActionLogByDeptRespRoomRid(GetDeptRoomActionLogByDeptRespRoomRidRt pRt);

        GetDeptRoomOptionsRp GetDeptRoomOptions(GetDeptRoomOptionsRt pRt);

        GetBookingHotelOfSunTripRp GetBookingHotelOfSunTrip(GetBookingHotelOfSunTripRt pRt);

        SetDeptRequsetRoomTestModeRp SetDeptRequsetRoomTestMode(SetDeptRequsetRoomTestModeRt pRt);

        GetDeptReqRoomFollowSummaryRp GetDeptReqRoomFollowSummary(GetDeptReqRoomFollowSummaryRt pRt);

        SetDeptRoomFollowQueryRp SetDeptRoomFollowQuery(SetDeptRoomFollowQueryRt pRt);

        GetDeptRoomFollowQueryRp GetDeptRoomFollowQuery(GetDeptRoomFollowQueryRt pRt);
        #endregion

        #region Cash Transfer
        ActionCashTransferRp ActionCashTransfer(ActionCashTransferRt pRt);

        SetCashTransferRp SetCashTransfer(SetCashTransferRt pRt);

        GetCashTransferRp GetCashTransfer(GetCashTransferRt pRt);

        GetCashTransferLstRp GetCashTransferLst(GetCashTransferLstRt pRt);

        GetCashTransferDtlLstRp GetCashTransferDtlLst(GetCashTransferDtlLstRt pRt);

        SetCashTransferDtlRp SetCashTransferDtl(SetCashTransferDtlRt pRt);

        GetBookingByCashTransferRp GetBookingByCashTransfer(GetBookingByCashTransferRt pRt);

        GetCashTransferCageDtlRp GetCashTransferCageDtl(GetCashTransferCageDtlRt pRt);

        GetCashTransferInAgentLstRp GetCashTransferInAgentLst();

        GetCashTransferLst_UserControlRp GetCashTransferLst_UserControl(GetCashTransferLst_UserControlRt pRt);

        GetAgentChipsByCage_CRMRp GetAgentChipsByCage_CRM(GetAgentChipsByCage_CRMRt pRt);

        GetCashTransferByBookingRp GetCashTransferByBooking(GetCashTransferByBookingRt pRt);

        GetAgentHoldAmount_ByCurrCode_CRMRp GetAgentHoldAmount_ByCurrCode_CRM(GetAgentHoldAmount_ByCurrCode_CRMRt pRt);

        string GetCashTransferRefNo();
        #endregion

        #region Cash Transfer Refund
        GetCashTransferRefundLstRp GetCashTransferRefundLst(GetCashTransferRefundLstRt pRt);

        GetCashTransferRefund_RefNoRp GetCashTransferRefund_RefNo(GetCashTransferRefund_RefNoRt pRt);

        SetCashTransferRefundRp SetCashTransferRefund(SetCashTransferRefundRt pRt);

        SetCashTransferRefundExchangeRp SetCashTransferRefundExchange(SetCashTransferRefundExchangeRt pRt);

        SetProcessCashTransferRefundRp SetProcessCashTransferRefund(SetProcessCashTransferRefundRt pRt);

        #endregion

        GetTravelAgencyInvoiceRp GetTravelAgencyInvoice(GetTravelAgencyInvoiceRt pRt);

        SetTravelAgencyInvoiceRp SetTravelAgencyInvoice(SetTravelAgencyInvoiceRt pRt, ActionType pType);

        GetTravelAgencyListRp GetTravelAgencyList(GetTravelAgencyListRt pRt);

        GetAirportListForBookingRp GetAirportList(GetAirportListForBookingRt pRt);

        GetHotelListRp GetHotelList(GetHotelListRt pRt);

        #region 高爾夫
        ActionBookingGolfCourseRp ActionBookingGolfCourse(ActionBookingGolfCourseRt pRt, ActionType pType);

        GetBookingGolfCourseRp GetBookingGolftCourseByRequestRid(GetBookingGolfCourseRt pRt);

        GetBookingGolfCourseLstRp GetBookingGolfCourseLst(GetBookingGolfCourseLstRt pRt);

        GetBookingGolfCourseByBookingRidRp GetBookingGolfCourseByBookingRid(GetBookingGolfCourseByBookingRidRt pRt);
        #endregion
    }
}
