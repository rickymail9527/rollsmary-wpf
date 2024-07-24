using CRM.Booking.BookingService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;

namespace CRM.Booking.Service {
    internal class BookingRepository : IBookingRepository {
        #region Service Client
        private BookingServiceClient CreateClient() {
            //WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            //_certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            //_certBaseBinding.Security.Message.EstablishSecurityContext = false;
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            BookingServiceClient _client = new BookingServiceClient(_certBaseBinding, ConnectionSet.CRM_BookingEndpointAddress);
            //Acs.Gz.ServiceModel.Proxy<BookingService.IBookingService>.Configure(_client);
            //BookingServiceClient _client = new BookingServiceClient(SysInfo.WCF_BINDING);
            RollsMary.Share.Utils.ConfigureCustomBinding<IBookingService>(_client);
            return _client;
        }
        #endregion

        private TResult Invoke<TResult>(Func<BookingServiceClient, TResult> pMethod) {
            try {
                using (var _client = CreateClient()) {
                    return pMethod.Invoke(_client);
                }
            } catch (Exception e) {
                // 把異常拋出到上一層，不能直接吃掉
                throw e;
            }
        }

        public GetBookingRp GetBooking(GetBookingRt pRt) {
            return this.Invoke(_client => _client.GetBooking(pRt));
        }

        public GetVoucherByBookingRidRp GetVoucherByBookingRid(GetVoucherByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetVoucherByBookingRid(pRt));
        }

        public GetTicketCollectionByBookingRidRp GetTicketCollectionByBookingRid(GetTicketCollectionByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetTicketCollectionByBookingRid(pRt));
        }

        public GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt pRt) {
            return this.Invoke(_client => _client.GetTicketCollectionPoint(pRt));
        }

        public GetRouteRp GetRoute(GetRouteRt pRt) {
            return this.Invoke(_client => _client.GetRoute(pRt));
        }

        public GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt) {
            return this.Invoke(_client => _client.GetAgentAuthList_ByAgentCodeInForPassenger(pRt));
        }

        public GetMUsr_ByIdRp GetMUsr_ById(GetMUsr_ByIdRt pRt) {
            return this.Invoke(_client => _client.GetMUsr_ById(pRt));
        }

        public GetProgramAgentLstRp GetProgramAgentLst(GetProgramAgentLstRt pRt) {
            return this.Invoke(_client => _client.GetProgramAgentLst(pRt));
        }

        public GetProgramLstRp GetProgramLst(GetProgramLstRt pRt) {
            return this.Invoke(_client => _client.GetProgramLst(pRt));
        }

        #region 其他消費
        public ActionBookingAdditionalExpensesRp ActionBookingAdditionalExpenses(ActionBookingAdditionalExpensesRt pRt, long pBookingRid, ActionType pType) {
            return this.Invoke(_client => _client.ActionBookingAdditionalExpenses(pRt, pBookingRid, pType));
        }

        public GetAdditionalExpenseByBookingRefRidRp GetAdditionalExpenseByBookingRefRid(GetAdditionalExpenseByBookingRefRidRt pRt) {
            return this.Invoke(_client => _client.GetAdditionalExpenseByBookingRefRid(pRt));
        }

        public GetAdditionalExpenseByBookingRidRp GetAdditionalExpenseByBookingRid(GetAdditionalExpenseByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetAdditionalExpenseByBookingRid(pRt));
        }

        public GetAdditionalExpenseByTravelPkgRidRp GetAdditionalExpenseByTravelPkgRid(GetAdditionalExpenseByTravelPkgRidRt pRt) {
            return this.Invoke(_client => _client.GetAdditionalExpenseByTravelPkgRid(pRt));
        }

        public GetAdditionalExpenseLstRp GetAdditionalExpenseLst(GetAdditionalExpenseLstRt pRt) {
            return this.Invoke(_client => _client.GetAdditionalExpenseLst(pRt));
        }

        public GetExpenseTypeRp GetExpenseType(GetExpenseTypeRt pRt) {
            return this.Invoke(_client => _client.GetExpenseType(pRt));
        }

        public GetExpenseSubtypeRp GetExpenseSubtype(GetExpenseSubtypeRt pRt) {
            return this.Invoke(_client => _client.GetExpenseSubtype(pRt));
        }

        public GetSpaListRp GetSpaList(GetSpaListRt pRt) {
            return this.Invoke(_client => _client.GetSpaList(pRt));
        }
        #endregion

        #region 門票
        public ActionBookingShowTicketRp ActionBookingShowTicket(ActionBookingShowTicketRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionBookingShowTicket(pRt, pType));
        }

        public GetBookingShowByBookingRidRp GetBookingShowByBookingRid(GetBookingShowByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingShowByBookingRid(pRt));
        }

        public GetBookingShowByTravelPkgRidRp GetBookingShowByTravelPkgRid(GetBookingShowByTravelPkgRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingShowByTravelPkgRid(pRt));
        }

        public GetBookingShowLstRp GetBookingShowLst(GetBookingShowLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingShowLst(pRt));
        }

        public GetShowTicketPriceByBookingShowIdRp GetShowTicketPriceByBookingShowID(GetShowTicketPriceByBookingShowIdRt pRt) {
            return this.Invoke(_client => _client.GetShowTicketPriceByBookingShowId(pRt));
        }

        public GetShowRp GetShow(GetShowRt pRt) {
            return this.Invoke(_client => _client.GetShow(pRt));
        }
        #endregion

        #region 警察開路
        public ActionBookingLeadingRp ActionBookingLeading(ActionBookingLeadingRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionBookingLeading(pRt, pType));
        }

        public GetBookingLeadingByBookingRidRp GetBookingLeadingByBookingRid(GetBookingLeadingByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingLeadingByBookingRid(pRt));
        }

        public GetBookingLeadingByTravelPkgRidRp GetBookingLeadingByTravelPkgRid(GetBookingLeadingByTravelPkgRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingLeadingByTravelPkgRid(pRt));
        }

        public GetBookingLeadingLstRp GetBookingLeadingLst(GetBookingLeadingLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingLeadingLst(pRt));
        }
        #endregion

        #region 導遊
        public ActionBookingTourRp ActionBookingTour(ActionBookingTourRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionBookingTour(pRt, pType));
        }

        public GetBookingTourGuideByBookingRidRp GetBookingTourGuideByBookingRid(GetBookingTourGuideByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingTourGuideByBookingRid(pRt));
        }

        public GetBookingTourGuideByTravelPkgRidRp GetBookingTourGuideByTravelPkgRid(GetBookingTourGuideByTravelPkgRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingTourGuideByTravelPkgRid(pRt));
        }

        public GetBookingTourGuideLstRp GetBookingTourGuideLst(GetBookingTourGuideLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingTourGuideLst(pRt));
        }
        #endregion

        #region 機票
        public ActionBookingAirTicketRp ActionBookingAirTicket(ActionBookingAirTicketRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionBookingAirTicket(pRt, pType));
        }

        public GetBookingAirTicketByBookingRidRp GetBookingAirTicketByBookingRid(GetBookingAirTicketByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingAirTicketByBookingRid(pRt));
        }

        public GetBookingAirTicketByTravelPkgRidRp GetBookingAirTicketByTravelPkgRid(GetBookingAirTicketByTravelPkgRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingAirTicketByTravelPkgRid(pRt));
        }

        public GetBookingAirTicketLstRp GetBookingAirTicketLst(GetBookingAirTicketLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingAirTicketLst(pRt));
        }

        public GetAirTicketPassengerLstRp GetAirTicketPassengerLst(GetAirTicketPassengerLstRt pRt) {
            return this.Invoke(_client => _client.GetAirTicketPassengerLst(pRt));
        }

        public GetAirTicketRouteLstRp GetAirTicketRouteLst(GetAirTicketRouteLstRt pRt) {
            return this.Invoke(_client => _client.GetAirTicketRouteLst(pRt));
        }
        #endregion

        #region 流動登機
        public ActionCheckInServiceRp ActionCheckInService(ActionCheckInServiceRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionCheckInService(pRt, pType));
        }

        public GetBookingCheckInServiceByBookingRidRp GetBookingCheckInServiceByBookingRid(GetBookingCheckInServiceByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingCheckInServiceByBookingRid(pRt));
        }

        public GetBookingCheckInServiceByTravelPkgRidRp GetBookingCheckInServiceByTravelPkgRid(GetBookingCheckInServiceByTravelPkgRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingCheckInServiceByTravelPkgRid(pRt));
        }

        public GetBookingCheckInServiceLstRp GetBookingCheckInServiceLst(GetBookingCheckInServiceLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingCheckInServiceLst(pRt));
        }

        public GetCheckInPassengerLstRp GetCheckInPassengerLst(GetCheckInPassengerLstRt pRt) {
            return this.Invoke(_client => _client.GetCheckInPassengerLst(pRt));
        }

        public GetAirTicketDetailsByOrderNoRp GetAirticketDetailsByOrderNo(GetAirTicketDetailsByOrderNoRt pRt) {
            return this.Invoke(_client => _client.GetAirticketDetailsByOrderNo(pRt));
        }
        #endregion

        #region 機場服務
        public ActionBookingPickUpRp ActionBookingPickUp(ActionBookingPickUpRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionBookingPickUp(pRt, pType));
        }

        public GetBookingPickUpByBookingRidRp GetBookingPickUpByBookingRid(GetBookingPickUpByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingPickUpByBookingRid(pRt));
        }

        public GetBookingPickUpByTravelPkgRidRp GetBookingPickUpByTravelPkgRid(GetBookingPickUpByTravelPkgRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingPickUpByTravelPkgRid(pRt));
        }

        public GetBookingPickUpLstRp GetBookingPickUpLst(GetBookingPickUpLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingPickUpLst(pRt));
        }
        #endregion

        #region 直升機
        public ActionBookingHeliRp ActionBookingHeli(ActionBookingHeliRt pRt, long? pBookingRid, ActionType pType) {
            return this.Invoke(_client => _client.ActionBookingHeli(pRt, pBookingRid, pType));
        }

        public GetBookingHeliByBookingRidRp GetBookingHeliByBookingRid(GetBookingHeliByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingHeliByBookingRid(pRt));
        }

        public GetBookingHeliByTravelPkgRidRp GetBookingHeliByTravelPkgRid(GetBookingHeliByTravelPkgRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingHeliByTravelPkgRid(pRt));
        }

        public GetBookingHeliLstRp GetBookingHeliLst(GetBookingHeliLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingHeliLst(pRt));
        }
        #endregion

        #region 船票
        public ActionBookingFerryRp ActionBookingFerry(ActionBookingFerryRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionBookingFerry(pRt, pType));
        }

        public GetBookingFerryByBookingRidRp GetBookingFerryByBookingRid(GetBookingFerryByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingFerryByBookingRid(pRt));
        }

        public GetBookingFerryByTravelPkgRidRp GetBookingFerryByTravelPkgRid(GetBookingFerryByTravelPkgRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingFerryByTravelPkgRid(pRt));
        }

        public GetBookingFerryLstRp GetBookingFerryLst(GetBookingFerryLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingFerryLst(pRt));
        }

        public GetTicketPricingRp GetTicketPricing(GetTicketPricingRt pRt) {
            return this.Invoke(_client => _client.GetTicketPricing(pRt));
        }

        public SetTicketPricingRp SetTicketPricing(SetTicketPricingRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetTicketPricing(pRt, pType));
        }

        public GetAllotmentsofFerryRecordRp GetAllotmentsofFerryRecord(GetAllotmentsofFerryRecordRt pRt) {
            return this.Invoke(_client => _client.GetAllotmentsofFerryRecord(pRt));
        }

        public SetAllotmentsofFerryRecordRp SetAllotmentsofFerryRecord(SetAllotmentsofFerryRecordRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetAllotmentsofFerryRecord(pRt, pType));
        }

        public GetUpdateFerryHelicopterTicketsCostRp GetUpdateFerryHelicopterTicketsCost(GetUpdateFerryHelicopterTicketsCostRt pRt) {
            return this.Invoke(_client => _client.GetUpdateFerryHelicopterTicketsCost(pRt));
        }

        public SetUpdateFerryHelicopterTicketsCostRp SetUpdateFerryHelicopterTicketsCost(SetUpdateFerryHelicopterTicketsCostRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetUpdateFerryHelicopterTicketsCost(pRt, pType));
        }

        public GetAllotmentTicketRp GetAllotmentTicket(GetAllotmentTicketRt pRt) {
            return this.Invoke(_client => _client.GetAllotmentTicket(pRt));
        }

        public SetUnitPriceAndCostByRowIdRp SetUnitPriceAndCostByRowId(SetUnitPriceAndCostByRowIdRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetUnitPriceAndCostByRowId(pRt, pType));
        }

        public GetBookingFerryTicketsAllotmentLstRp GetBookingFerryTicketsAllotmentLst(GetBookingFerryTicketsAllotmentLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingFerryTicketsAllotmentLst(pRt));
        }
        #endregion

        #region 私人飛機
        public ActionBookingPrivatePlaneRp ActionBookingPrivatePlane(ActionBookingPrivatePlaneRt pRt, long pBookingRid, ActionType pType) {
            return this.Invoke(_client => _client.ActionBookingPrivatePlane(pRt, pBookingRid, pType));
        }

        public GetBookingPrivatePlaneByBookingRidRp GetBookingPrivatePlaneByBookingRid(GetBookingPrivatePlaneByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingPrivatePlaneByBookingRid(pRt));
        }

        public GetBookingPrivatePlaneByTravelPkgRidRp GetBookingPrivatePlaneByTravelPkgRid(GetBookingPrivatePlaneByTravelPkgRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingPrivatePlaneByTravelPkgRid(pRt));
        }

        public GetBookingPrivatePlaneLstRp GetBookingPrivatePlaneLst(GetBookingPrivatePlaneLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingPrivatePlaneLst(pRt));
        }

        public GetPrivatePlaneRouteDtlLstRp GetPrivatePlaneRouteDtlLst(GetPrivatePlaneRouteDtlLstRt pRt) {
            return this.Invoke(_client => _client.GetPrivatePlaneRouteDtlLst(pRt));
        }
        #endregion

        #region 簽證
        public ActionBookingVisaRp ActionBookingVisa(ActionBookingVisaRt pRt, long pBookingRid, ActionType pType) {
            return this.Invoke(_client => _client.ActionBookingVisa(pRt, pBookingRid, pType));
        }

        public GetBookingVisaByBookingRidRp GetBookingVisaByBookingRid(GetBookingVisaByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingVisaByBookingRid(pRt));
        }

        public GetBookingVisaByTravelPkgRidRp GetBookingVisaByTravelPkgRid(GetBookingVisaByTravelPkgRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingVisaByTravelPkgRid(pRt));
        }

        public GetBookingVisaLstRp GetBookingVisaLst(GetBookingVisaLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingVisaLst(pRt));
        }

        public GetVisaCollectionRp GetVisaCollection(GetVisaCollectionRt pRt) {
            return this.Invoke(_client => _client.GetVisaCollection(pRt));
        }
        #endregion

        #region 旅遊套票
        public ActionBookingTravelPkgRp ActionBookingTravelPackage(ActionBookingTravelPkgRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionBookingTravelPackage(pRt, pType));
        }

        public GetBookingTravelPackageByBookingRidRp GetBookingTravelPackageByBookingRid(GetBookingTravelPkgByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingTravelPackageByBookingRid(pRt));
        }

        public GetBookingTravelPackageLstRp GetBookingTravelPackageLst(GetBookingTravelPkgLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingTravelPackageLst(pRt));
        }

        public GetTravelPackageTypeLstRp GetTravelPackageTypeLst(GetTravelPackageTypeLstRt pRt) {
            return this.Invoke(_client => _client.GetTravelPackageTypeLst(pRt));
        }
        #endregion

        #region 餐廳
        public ActionBookingRestaurantRp ActionBookingRestaurant(ActionBookingRestaurantRt pRt, long pBookingRid, ActionType pType) {
            return this.Invoke(_client => _client.ActionBookingRestaurant(pRt, pBookingRid, pType));
        }

        public GetBookingRestaurantByBookingRidRp GetBookingRestaurantByBookingRid(GetBookingRestaurantByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingRestaurantByBookingRid(pRt));
        }

        public GetBookingRestaurantByTravelPkgRidRp GetBookingRestaurantByTravelPkgRid(GetBookingRestaurantByTravelPkgRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingRestaurantByTravelPkgRid(pRt));
        }

        public GetBookingRestaurantLstRp GetBookingRestaurantLst(GetBookingRestaurantLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingRestaurantLst(pRt));
        }

        public GetRestaurantSettingsRp GetRestaurantSettings(GetRestaurantSettingsRt pRt) {
            return this.Invoke(_client => _client.GetRestaurantSettings(pRt));
        }

        public GetRestaurantSettingByNameRp GetRestaurantSettingByName(GetRestaurantSettingByNameRt pRt) {
            return this.Invoke(_client => _client.GetRestaurantSettingByName(pRt));
        }
        #endregion

        #region 酒店查詢
        public ActionHotelBookingRequestRp ActionHotelBookingRequest(ActionHotelBookingRequestRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionHotelBookingRequest(pRt, pType));
        }

        public GetHotelBookingRequestRp GetHotelBookingRequest(GetHotelBookingRequestRt pRt) {
            return this.Invoke(_client => _client.GetHotelBookingRequest(pRt));
        }

        public GetAssignedRoomBookingDetailsRp GetAssignedRoomBookingDetails(GetAssignedRoomBookingDetailsRt pRt) {
            return this.Invoke(_client => _client.GetAssignedRoomBookingDetails(pRt));
        }

        public GetAssignedHotelBookingDetailsRp GetAssignedHotelBookingDetails(GetAssignedHotelBookingDetailsRt pRt) {
            return this.Invoke(_client => _client.GetAssignedHotelBookingDetails(pRt));
        }

        public GetServiceCoutnerListByHotelRp GetServiceCoutnerListByHotel(GetServiceCoutnerListByHotelRt pRt) {
            return this.Invoke(_client => _client.GetServiceCoutnerListByHotel(pRt));
        }

        public GetHotelRequestPriorityHotelsRp GetHotelRequestPriorityHotels(GetHotelRequestPriorityHotelsRt pRt) {
            return this.Invoke(_client => _client.GetHotelRequestPriorityHotels(pRt));
        }

        public GetHotelRequestDtlRp GetHotelRequestDtl(GetHotelRequestDtlRt pRt) {
            return this.Invoke(_client => _client.GetHotelRequestDtl(pRt));
        }

        public GetHotelRequestDtlLstRp GetHotelRequestDtlLst(GetHotelRequestDtlLstRt pRt) {
            return this.Invoke(_client => _client.GetHotelRequestDtlLst(pRt));
        }

        public SetHotelRequestDtlRp SetHotelRequestDtl(SetHotelRequestDtlRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetHotelRequestDtl(pRt, pType));
        }

        public SetHotelRequestRp SetHotelRequest(SetHotelRequestRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetHotelRequest(pRt, pType));
        }

        public GetAssignedRoomTaskSheetLstRp GetAssignedRoomTaskSheetLst(GetAssignedRoomTaskSheetLstRt pRt) {
            return this.Invoke(_client => _client.GetAssignedRoomTaskSheetLst(pRt));
        }

        public GetLockServiceCounterForHotelRequestRp GetLockServiceCounterForHotelRequest(GetLockServiceCounterForHotelRequestRt pRt) {
            return this.Invoke(_client => _client.GetLockServiceCounterForHotelRequest(pRt));
        }

        public SetLockServiceCounterForHotelRequestRp SetLockServiceCounterForHotelRequest(SetLockServiceCounterForHotelRequestRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetLockServiceCounterForHotelRequest(pRt, pType));
        }
        #endregion

        #region 酒店
        public ActionBookingHotelRp ActionBookingHotel(ActionBookingHotelRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionBookingHotel(pRt, pType));
        }

        public GetBookingHotelByBookingRidRp GetBookingHotelByBookingRid(GetBookingHotelByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingHotelByBookingRid(pRt));
        }

        public GetBookingRoomByBookingHotelRidRp GetBookingRoomByBookingHotelRid(GetBookingRoomByBookingHotelRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingRoomByBookingHotelRid(pRt));
        }

        public GetHotelBookingsByRequestRidRp GetHotelBookingsByRequestRid(GetHotelBookingsByRequestRidRt pRt) {
            return this.Invoke(_client => _client.GetHotelBookingsByRequestRid(pRt));
        }

        public GetBookingHotelLstRp GetBookingHotelLst(GetBookingHotelLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingHotelLst(pRt));
        }
        #endregion

        #region 房間
        public ActionRoomBookingDetailsRp ActionRoomBookingDetails(ActionRoomBookingDetailsRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionRoomBookingDetails(pRt, pType));
        }

        public GetBookingRoomByBookingRidRp GetBookingRoomByBookingRid(GetBookingRoomByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingRoomByBookingRid(pRt));
        }

        public GetBookingRoomLstRp GetBookingRoomLst(GetBookingRoomLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingRoomLst(pRt));
        }

        public GetRoomExpensesByRoomBookingIdRp GetRoomExpensesByRoomBookingId(GetRoomExpensesByRoomBookingIdRt pRt) {
            return this.Invoke(_client => _client.GetRoomExpensesByRoomBookingId(pRt));
        }

        public GetHotelChangeCheckInListByRoomBookingRidRp GetHotelChangeCheckInListByRoomBookingRid(GetHotelChangeCheckInListByRoomBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetHotelChangeCheckInListByRoomBookingRid(pRt));
        }

        public GetHotelAllotmentDailyLstRp GetHotelAllotmentDailyLst(GetHotelAllotmentDailyLstRt pRt) {
            return this.Invoke(_client => _client.GetHotelAllotmentDailyLst(pRt));
        }

        public SetRoomAllotmentDailyRecordRp SetRoomAllotmentDailyRecord(SetRoomAllotmentDailyRecordRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetRoomAllotmentDailyRecord(pRt, pType));
        }

        public GetRoomPricingDetailsByRoomIdAllotmentIdRp GetRoomPricingDetailsByRoomIdAllotmentId(GetRoomPricingDetailsByRoomIdAllotmentIdRt pRt) {
            return this.Invoke(_client => _client.GetRoomPricingDetailsByRoomIdAllotmentId(pRt));
        }

        public GetHotelDailyCheckInRecordByRoombookingIdRp GetHotelDailyCheckInRecordByRoombookingId(GetHotelDailyCheckInRecordByRoombookingIdRt pRt) {
            return this.Invoke(_client => _client.GetHotelDailyCheckInRecordByRoombookingId(pRt));
        }

        public GetRoomAllotmentNoServiceCounterRp GetRoomAllotmentNoServiceCounter(GetRoomAllotmentNoServiceCounterRt pRt) {
            return this.Invoke(_client => _client.GetRoomAllotmentNoServiceCounter(pRt));
        }

        public GetHotelRoomRp GetHotelRoom(GetHotelRoomRt pRt) {
            return this.Invoke(_client => _client.GetHotelRoom(pRt));
        }

        public GetRoomAllotmentRp GetRoomAllotment(GetRoomAllotmentRt pRt) {
            return this.Invoke(_client => _client.GetRoomAllotment(pRt));
        }

        public GetServiceCounterRp GetServiceCounter(GetServiceCounterRt pRt) {
            return this.Invoke(_client => _client.GetServiceCounter(pRt));
        }

        public GetRoomNoRp CheckRoomNo(GetRoomNoRt pRt) {
            return this.Invoke(_client => _client.CheckRoomNo(pRt));
        }

        public string GetRoomKeyPasscode() {
            return this.Invoke(_client => _client.GetRoomKeyPasscode());
        }

        public GetHotelDailyCheckInRecordRp GetHotelDailyCheckInRecordList(GetHotelDailyCheckInRecordListRt pRt) {
            return this.Invoke(_client => _client.GetHotelDailyCheckInLst(pRt));
        }

        public SetHotelDailyCheckInRecordRp SetHotelDailyCheckInRecord(SetHotelDailyCheckInRecordRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetHotelDailyCheckIn(pRt, pType));
        }

        public GetAllotmentRoomLstRp GetAllotmentRoomLst(GetAllotmentRoomLstRt pRt) {
            return this.Invoke(_client => _client.GetAllotmentRoomLst(pRt));
        }
        #endregion

        #region 更改入住日期
        public ActionHotelChangeCheckInRp ActionHotelChangeCheckIn(ActionHotelChangeCheckInRt pRt) {
            return this.Invoke(_client => _client.ActionHotelChangeCheckIn(pRt));
        }

        public GetHotelChangeByBookingRoomIdRp GetHotelChangeByBookingRoomId(GetHotelChangeByBookingRoomRidRt pRt) {
            return this.Invoke(_client => _client.GetHotelChangeByBookingRoomRid(pRt));
        }

        public GetHotelCheckInLstByHotelChangeRidRp GetHotelCheckInLstByHotelChangeRid(GetHotelCheckInLstByHotelChangeRidRt pRt) {
            return this.Invoke(_client => _client.GetHotelCheckInLstByHotelChangeRid(pRt));
        }

        public GetHotelChangeCheckInListRp GetHotelChangeCheckInList(GetHotelChangeCheckInListRt pRt) {
            return this.Invoke(_client => _client.GetHotelChangeCheckInList(pRt));
        }
        #endregion

        #region 乘客
        public ActionPassengerDetailsRp ActionPassengerDetails(ActionPassengerDetailsRt pRt, long pBookingRid, ActionType pType) {
            return this.Invoke(_client => _client.ActionPassengerDetails(pRt, pBookingRid, pType));
        }

        public GetPassengerByBookingRidRp GetPassengerByBookingRid(GetPassengerByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetPassengerByBookingRid(pRt));
        }

        public GetPassengerDetailsByAirTicketNoRp GetPassengerDetailsByAirTicketNo(GetPassengerDetailsByAirTicketNoRt pRt) {
            return this.Invoke(_client => _client.GetPassengerDetailsByAirTicketNo(pRt));
        }

        public GetPassengerDetailListByTypeRp GetPassengerDetailListByType(GetPassengerDetailListByTypeRt pRt) {
            return this.Invoke(_client => _client.GetPassengerDetailListByType(pRt));
        }

        public SetPassengerDetailsRp SetPassengerDetails(SetPassengerDetailsRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetPassengerDetails(pRt, pType));
        }

        public GetPassengerTravelDocsRp GetPassengerTravelDocs(GetPassengerTravelDocRt pRt) {
            return this.Invoke(_client => _client.GetPassengerTravelDocs(pRt));
        }

        public GetPersonTravelDocListRp GetPersonTravelDocList(GetPersonTravelDocListRt pRt) {
            return this.Invoke(_client => _client.GetPersonTravelDocList(pRt));
        }

        public SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetPersonTravelDoc(pRt, pType));
        }

        public GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIdRt pRt) {
            return this.Invoke(_client => _client.GetDocumentByRowId(pRt));
        }

        public SetDocumentRp SetDocument(SetDocumentRt pRt) {
            return this.Invoke(_client => _client.SetDocument(pRt));
        }

        public GetPersonRp GetPerson(GetPersonRt pRt) {
            return this.Invoke(_client => _client.GetPerson(pRt));
        }

        public GetPersonAuthRp GetPersonAuth(GetPersonAuthRt pRt) {
            return this.Invoke(_client => _client.GetPersonAuth(pRt));
        }

        public GetCasinoByPersonRp GetCasinoByPerson(GetCasinoByPersonRt pRt) {
            return this.Invoke(_client => _client.GetCasinoByPerson(pRt));
        }

        public GetPriceCostAndHandlingFeeRp GetPriceCostAndHandlingFee(GetPriceCostAndHandlingFeeRt pRt) {
            return this.Invoke(_client => _client.GetPriceCostAndHandlingFee(pRt));
        }
        #endregion

        #region 部門酒店訂房管理
        public GetDeptRoomSummaryRp GetDeptRoomSummary(GetDeptRoomSummaryRt pRt) {
            return this.Invoke(_client => _client.GetDeptRoomSummary(pRt));
        }

        public GetDeptRoomRequestHotelLstRp GetDeptRoomRequestHotelLst(GetDeptRoomRequestHotelLstRt pRt) {
            return this.Invoke(_client => _client.GetDeptRoomRequestHotelLst(pRt));
        }

        public SetDeptRequsetRoomRp SetDeptRequsetRoom(SetDeptRequsetRoomRt pRt) {
            return this.Invoke(_client => _client.SetDeptRequsetRoom(pRt));
        }

        public SetDeptResponseRoomRp SetDeptResponseRoom(SetDeptResponseRoomRt pRt) {
            return this.Invoke(_client => _client.SetDeptResponseRoom(pRt));
        }

        public GetDeptRequestRoomLstRp GetDeptRequestRoomLst(GetDeptRequestRoomLstRt pRt) {
            return this.Invoke(_client => _client.GetDeptRequestRoomLst(pRt));
        }

        public GetDeptResponseRoomLstRp GetDeptResponseRoomLst(GetDeptResponseRoomLstRt pRt) {
            return this.Invoke(_client => _client.GetDeptResponseRoomLst(pRt));
        }

        public GetRollingWinLossForDeptRoomRp GetRollingWinLossForDeptRoom(GetRollingWinLossForDeptRoomRt pRt) {
            return this.Invoke(_client => _client.GetRollingWinLossForDeptRoom(pRt));
        }

        public GetAgentIdentityRp GetAgentIdentity(GetAgentIdentityRt pRt) {
            return this.Invoke(_client => _client.GetAgentIdentity(pRt));
        }

        public GetDeptReqRoomHotelDailyLstRp GetDeptReqRoomHotelDailyLst(GetDeptReqRoomHotelDailyLstRt pRt) {
            return this.Invoke(_client => _client.GetDeptReqRoomHotelDailyLst(pRt));
        }

        public GetDeptRequestRoomReportRp GetDeptRequestRoomReport(GetDeptRequestRoomReportRt pRt) {
            return this.Invoke(_client => _client.GetDeptRequestRoomReport(pRt));
        }

        public SetDeptReqRoomLogRp SetDeptReqRoomLog(SetDeptReqRoomLogRt pRt) {
            return this.Invoke(_client => _client.SetDeptReqRoomLog(pRt));
        }

        public GetDeptReqRoomLogByRowIdRp GetDeptReqRoomLogByRowId(GetDeptReqRoomLogByRowIdRt pRt) {
            return this.Invoke(_client => _client.GetDeptReqRoomLogByRowId(pRt));
        }

        public GetDeptReqRoomLogLstRp GetDeptReqRoomLogLst(GetDeptReqRoomLogLstRt pRt) {
            return this.Invoke(_client => _client.GetDeptReqRoomLogLst(pRt));
        }

        public GetDeptRequestRoomLstByAgentCodeRp GetDeptRequestRoomLstByAgentCode(GetDeptRequestRoomLstByAgentCodeRt pRt) {
            return this.Invoke(_client => _client.GetDeptRequestRoomLstByAgentCode(pRt));
        }

        public GetAgentPortraitForDeptRoomRp GetAgentPortraitForDeptRoom(GetAgentPortraitForDeptRoomRt pRt) {
            return this.Invoke(_client => _client.GetAgentPortraitForDeptRoom(pRt));
        }

        public GetDeptRoomActionLogByDeptRespRoomRidRp GetDeptRoomActionLogByDeptRespRoomRid(GetDeptRoomActionLogByDeptRespRoomRidRt pRt) {
            return this.Invoke(_client => _client.GetDeptRoomActionLogByDeptRespRoomRid(pRt));
        }

        public GetDeptRoomOptionsRp GetDeptRoomOptions(GetDeptRoomOptionsRt pRt) {
            return this.Invoke(_client => _client.GetDeptRoomOptions(pRt));
        }

        public GetBookingHotelOfSunTripRp GetBookingHotelOfSunTrip(GetBookingHotelOfSunTripRt pRt) {
            return this.Invoke(_client => _client.GetBookingHotelOfSunTrip(pRt));
        }

        public SetDeptRequsetRoomTestModeRp SetDeptRequsetRoomTestMode(SetDeptRequsetRoomTestModeRt pRt) {
            return this.Invoke(_client => _client.SetDeptRequsetRoomTestMode(pRt));
        }

        public GetDeptReqRoomFollowSummaryRp GetDeptReqRoomFollowSummary(GetDeptReqRoomFollowSummaryRt pRt) {
            return this.Invoke(_client => _client.GetDeptReqRoomFollowSummary(pRt));
        }

        public SetDeptRoomFollowQueryRp SetDeptRoomFollowQuery(SetDeptRoomFollowQueryRt pRt) {
            return this.Invoke(_client => _client.SetDeptRoomFollowQuery(pRt));
        }

        public GetDeptRoomFollowQueryRp GetDeptRoomFollowQuery(GetDeptRoomFollowQueryRt pRt) {
            return this.Invoke(_client => _client.GetDeptRoomFollowQuery(pRt));
        }
        #endregion

        #region Cash Transfer
        public ActionCashTransferRp ActionCashTransfer(ActionCashTransferRt pRt) {
            return this.Invoke(_client => _client.ActionCashTransfer(pRt));
        }

        public SetCashTransferRp SetCashTransfer(SetCashTransferRt pRt) {
            return this.Invoke(_client => _client.SetCashTransfer(pRt));
        }

        public GetCashTransferRp GetCashTransfer(GetCashTransferRt pRt) {
            return this.Invoke(_client => _client.GetCashTransfer(pRt));
        }

        public GetCashTransferLstRp GetCashTransferLst(GetCashTransferLstRt pRt) {
            return this.Invoke(_client => _client.GetCashTransferLst(pRt));
        }

        public GetCashTransferDtlLstRp GetCashTransferDtlLst(GetCashTransferDtlLstRt pRt) {
            return this.Invoke(_client => _client.GetCashTransferDtlLst(pRt));
        }

        public SetCashTransferDtlRp SetCashTransferDtl(SetCashTransferDtlRt pRt) {
            return this.Invoke(_client => _client.SetCashTransferDtl(pRt));
        }

        public GetBookingByCashTransferRp GetBookingByCashTransfer(GetBookingByCashTransferRt pRt) {
            return this.Invoke(_client => _client.GetBookingByCashTransfer(pRt));
        }

        public GetCashTransferCageDtlRp GetCashTransferCageDtl(GetCashTransferCageDtlRt pRt) {
            return this.Invoke(_client => _client.GetCashTransferCageDtl(pRt));
        }

        public GetCashTransferInAgentLstRp GetCashTransferInAgentLst() {
            return this.Invoke(_client => _client.GetCashTransferInAgentLst());
        }

        public GetCashTransferLst_UserControlRp GetCashTransferLst_UserControl(GetCashTransferLst_UserControlRt pRt) {
            return this.Invoke(_client => _client.GetCashTransferLst_UserControl(pRt));
        }

        public GetAgentChipsByCage_CRMRp GetAgentChipsByCage_CRM(GetAgentChipsByCage_CRMRt pRt) {
            return this.Invoke(_client => _client.GetAgentChipsByCage_CRM(pRt));
        }

        public GetCashTransferByBookingRp GetCashTransferByBooking(GetCashTransferByBookingRt pRt) {
            return this.Invoke(_client => _client.GetCashTransferByBooking(pRt));
        }

        public GetAgentHoldAmount_ByCurrCode_CRMRp GetAgentHoldAmount_ByCurrCode_CRM(GetAgentHoldAmount_ByCurrCode_CRMRt pRt) {
            return this.Invoke(_client => _client.GetAgentHoldAmount_ByCurrCode_CRM(pRt));
        }

        public string GetCashTransferRefNo() {
            return this.Invoke(_client => _client.GetCashTransferRefNo());
        }
        #endregion Cash Transfer

        #region Cash Transfer Refund

        public GetCashTransferRefundLstRp GetCashTransferRefundLst(GetCashTransferRefundLstRt pRt) {
            return this.Invoke(_client => _client.GetCashTransferRefundLst(pRt));
        }

        public GetCashTransferRefund_RefNoRp GetCashTransferRefund_RefNo(GetCashTransferRefund_RefNoRt pRt) {
            return this.Invoke(_client => _client.GetCashTransferRefund_RefNo(pRt));
        }

        public SetCashTransferRefundRp SetCashTransferRefund(SetCashTransferRefundRt pRt) {
            return this.Invoke(_client => _client.SetCashTransferRefund(pRt));
        }

        public SetCashTransferRefundExchangeRp SetCashTransferRefundExchange(SetCashTransferRefundExchangeRt pRt) {
            return this.Invoke(_client => _client.SetCashTransferRefundExchange(pRt));
        }

        public SetProcessCashTransferRefundRp SetProcessCashTransferRefund(SetProcessCashTransferRefundRt pRt) {
            return this.Invoke(_client => _client.SetProcessCashTransferRefund(pRt));
        }

        #endregion

        public GetTravelAgencyInvoiceRp GetTravelAgencyInvoice(GetTravelAgencyInvoiceRt pRt) {
            return this.Invoke(_client => _client.GetTravelAgencyInvoice(pRt));
        }

        public SetTravelAgencyInvoiceRp SetTravelAgencyInvoice(SetTravelAgencyInvoiceRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.SetTravelAgencyInvoice(pRt, pType));
        }

        public GetTravelAgencyListRp GetTravelAgencyList(GetTravelAgencyListRt pRt) {
            return this.Invoke(_client => _client.GetTravelAgencyList(pRt));
        }

        public GetAirportListForBookingRp GetAirportList(GetAirportListForBookingRt pRt) {
            return this.Invoke(_client => _client.GetAirportListForBooking(pRt));
        }

        public GetHotelListRp GetHotelList(GetHotelListRt pRt) {
            return this.Invoke(_client => _client.GetHotelList(pRt));
        }

        #region 高爾夫
        public ActionBookingGolfCourseRp ActionBookingGolfCourse(ActionBookingGolfCourseRt pRt, ActionType pType) {
            return this.Invoke(_client => _client.ActionBookingGolfCourse(pRt, pType));
        }

        public GetBookingGolfCourseRp GetBookingGolftCourseByRequestRid(GetBookingGolfCourseRt pRt) {
            return this.Invoke(_client => _client.GetBookingGolfCourseByRequestRid(pRt));
        }

        public GetBookingGolfCourseLstRp GetBookingGolfCourseLst(GetBookingGolfCourseLstRt pRt) {
            return this.Invoke(_client => _client.GetBookingGolfCourseLst(pRt));
        }

        public GetBookingGolfCourseByBookingRidRp GetBookingGolfCourseByBookingRid(GetBookingGolfCourseByBookingRidRt pRt) {
            return this.Invoke(_client => _client.GetBookingGolfCourseByBookingRid(pRt));
        }
        #endregion
    }
}
