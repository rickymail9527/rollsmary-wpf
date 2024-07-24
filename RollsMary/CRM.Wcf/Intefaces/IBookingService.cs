using System.ServiceModel;
using System.ServiceModel.Web;
using CRM.Data.RequestModels.Booking;
using CRM.Wcf.Behaviors;
using CRM.Wcf.ResponseModels.Booking;
using RollsMary.Share.Global.Constants;

namespace CRM.Wcf.Interfaces {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IBookingService" in both code and config file together.
    [ServiceContract]
    public interface IBookingService {
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBooking")]
        GetBookingRp GetBooking(GetBookingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVoucherByBookingRid")]
        GetVoucherByBookingRidRp GetVoucherByBookingRid(GetVoucherByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTicketCollectionByBookingRid")]
        GetTicketCollectionByBookingRidRp GetTicketCollectionByBookingRid(GetTicketCollectionByBookingRidRt pRt);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentAuthList_ByAgentCodeInForPassenger")]
        GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMUsr_ById")]
        GetMUsr_ByIdRp GetMUsr_ById(GetMUsr_ByIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetProgramAgentLst")]
        GetProgramAgentLstRp GetProgramAgentLst(GetProgramAgentLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetProgramLst")]
        GetProgramLstRp GetProgramLst(GetProgramLstRt pRt);

        #region 其他消費
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingAdditionalExpenses")]
        ActionBookingAdditionalExpensesRp ActionBookingAdditionalExpenses(ActionBookingAdditionalExpensesRt pRt, long pBookingRid, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdditionalExpenseByBookingRefRid")]
        GetAdditionalExpenseByBookingRefRidRp GetAdditionalExpenseByBookingRefRid(GetAdditionalExpenseByBookingRefRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdditionalExpenseByBookingRid")]
        GetAdditionalExpenseByBookingRidRp GetAdditionalExpenseByBookingRid(GetAdditionalExpenseByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdditionalExpenseByTravelPkgRid")]
        GetAdditionalExpenseByTravelPkgRidRp GetAdditionalExpenseByTravelPkgRid(GetAdditionalExpenseByTravelPkgRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAdditionalExpenseLst")]
        GetAdditionalExpenseLstRp GetAdditionalExpenseLst(GetAdditionalExpenseLstRt pRt);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetSpaList")]
        GetSpaListRp GetSpaList(GetSpaListRt pRt);

        #endregion

        #region 門票
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingShowTicket")]
        ActionBookingShowTicketRp ActionBookingShowTicket(ActionBookingShowTicketRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingShowByBookingRid")]
        GetBookingShowByBookingRidRp GetBookingShowByBookingRid(GetBookingShowByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingShowByTravelPkgRid")]
        GetBookingShowByTravelPkgRidRp GetBookingShowByTravelPkgRid(GetBookingShowByTravelPkgRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingShowLst")]
        GetBookingShowLstRp GetBookingShowLst(GetBookingShowLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShowTicketPriceByBookingShowId")]
        GetShowTicketPriceByBookingShowIdRp GetShowTicketPriceByBookingShowId(GetShowTicketPriceByBookingShowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetShow")]
        GetShowRp GetShow(GetShowRt pRt);

        #endregion

        #region 警察開路
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingLeading")]
        ActionBookingLeadingRp ActionBookingLeading(ActionBookingLeadingRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingLeadingByBookingRid")]
        GetBookingLeadingByBookingRidRp GetBookingLeadingByBookingRid(GetBookingLeadingByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingLeadingByTravelPkgRid")]
        GetBookingLeadingByTravelPkgRidRp GetBookingLeadingByTravelPkgRid(GetBookingLeadingByTravelPkgRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingLeadingLst")]
        GetBookingLeadingLstRp GetBookingLeadingLst(GetBookingLeadingLstRt pRt);

        #endregion

        #region 導遊
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingTour")]
        ActionBookingTourRp ActionBookingTour(ActionBookingTourRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingTourGuideByBookingRid")]
        GetBookingTourGuideByBookingRidRp GetBookingTourGuideByBookingRid(GetBookingTourGuideByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingTourGuideByTravelPkgRid")]
        GetBookingTourGuideByTravelPkgRidRp GetBookingTourGuideByTravelPkgRid(GetBookingTourGuideByTravelPkgRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingTourGuideLst")]
        GetBookingTourGuideLstRp GetBookingTourGuideLst(GetBookingTourGuideLstRt pRt);

        #endregion

        #region 機票
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingAirTicket")]
        ActionBookingAirTicketRp ActionBookingAirTicket(ActionBookingAirTicketRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingAirTicketByBookingRid")]
        GetBookingAirTicketByBookingRidRp GetBookingAirTicketByBookingRid(GetBookingAirTicketByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingAirTicketByTravelPkgRid")]
        GetBookingAirTicketByTravelPkgRidRp GetBookingAirTicketByTravelPkgRid(GetBookingAirTicketByTravelPkgRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingAirTicketLst")]
        GetBookingAirTicketLstRp GetBookingAirTicketLst(GetBookingAirTicketLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAirTicketPassengerLst")]
        GetAirTicketPassengerLstRp GetAirTicketPassengerLst(GetAirTicketPassengerLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAirTicketRouteLst")]
        GetAirTicketRouteLstRp GetAirTicketRouteLst(GetAirTicketRouteLstRt pRt);

        #endregion

        #region 流動登機
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionCheckInService")]
        ActionCheckInServiceRp ActionCheckInService(ActionCheckInServiceRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingCheckInServiceByBookingRid")]
        GetBookingCheckInServiceByBookingRidRp GetBookingCheckInServiceByBookingRid(GetBookingCheckInServiceByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingCheckInServiceByTravelPkgRid")]
        GetBookingCheckInServiceByTravelPkgRidRp GetBookingCheckInServiceByTravelPkgRid(GetBookingCheckInServiceByTravelPkgRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingCheckInServiceLst")]
        GetBookingCheckInServiceLstRp GetBookingCheckInServiceLst(GetBookingCheckInServiceLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCheckInPassengerLst")]
        GetCheckInPassengerLstRp GetCheckInPassengerLst(GetCheckInPassengerLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAirticketDetailsByOrderNo")]
        GetAirTicketDetailsByOrderNoRp GetAirticketDetailsByOrderNo(GetAirTicketDetailsByOrderNoRt pRt);

        #endregion

        #region 機場服務
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingPickUp")]
        ActionBookingPickUpRp ActionBookingPickUp(ActionBookingPickUpRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingPickUpByBookingRid")]
        GetBookingPickUpByBookingRidRp GetBookingPickUpByBookingRid(GetBookingPickUpByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingPickUpByTravelPkgRid")]
        GetBookingPickUpByTravelPkgRidRp GetBookingPickUpByTravelPkgRid(GetBookingPickUpByTravelPkgRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingPickUpLst")]
        GetBookingPickUpLstRp GetBookingPickUpLst(GetBookingPickUpLstRt pRt);

        #endregion

        #region 直升機
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingHeli")]
        ActionBookingHeliRp ActionBookingHeli(ActionBookingHeliRt pRt, long? pBookingRid, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingHeliByBookingRid")]
        GetBookingHeliByBookingRidRp GetBookingHeliByBookingRid(GetBookingHeliByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingHeliByTravelPkgRid")]
        GetBookingHeliByTravelPkgRidRp GetBookingHeliByTravelPkgRid(GetBookingHeliByTravelPkgRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingHeliLst")]
        GetBookingHeliLstRp GetBookingHeliLst(GetBookingHeliLstRt pRt);

        #endregion

        #region 船票
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingFerry")]
        ActionBookingFerryRp ActionBookingFerry(ActionBookingFerryRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingFerryByBookingRid")]
        GetBookingFerryByBookingRidRp GetBookingFerryByBookingRid(GetBookingFerryByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingFerryByTravelPkgRid")]
        GetBookingFerryByTravelPkgRidRp GetBookingFerryByTravelPkgRid(GetBookingFerryByTravelPkgRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingFerryLst")]
        GetBookingFerryLstRp GetBookingFerryLst(GetBookingFerryLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTicketPricing")]
        GetTicketPricingRp GetTicketPricing(GetTicketPricingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTicketPricing")]
        SetTicketPricingRp SetTicketPricing(SetTicketPricingRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAllotmentsofFerryRecord")]
        GetAllotmentsofFerryRecordRp GetAllotmentsofFerryRecord(GetAllotmentsofFerryRecordRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAllotmentsofFerryRecord")]
        SetAllotmentsofFerryRecordRp SetAllotmentsofFerryRecord(SetAllotmentsofFerryRecordRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUpdateFerryHelicopterTicketsCost")]
        GetUpdateFerryHelicopterTicketsCostRp GetUpdateFerryHelicopterTicketsCost(GetUpdateFerryHelicopterTicketsCostRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUpdateFerryHelicopterTicketsCost")]
        SetUpdateFerryHelicopterTicketsCostRp SetUpdateFerryHelicopterTicketsCost(SetUpdateFerryHelicopterTicketsCostRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAllotmentTicket")]
        GetAllotmentTicketRp GetAllotmentTicket(GetAllotmentTicketRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUnitPriceAndCostByRowId")]
        SetUnitPriceAndCostByRowIdRp SetUnitPriceAndCostByRowId(SetUnitPriceAndCostByRowIdRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingFerryTicketsAllotmentLst")]
        GetBookingFerryTicketsAllotmentLstRp GetBookingFerryTicketsAllotmentLst(GetBookingFerryTicketsAllotmentLstRt pRt);
        #endregion

        #region 私人飛機
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingPrivatePlane")]
        ActionBookingPrivatePlaneRp ActionBookingPrivatePlane(ActionBookingPrivatePlaneRt pRt, long pBookingRid, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingPrivatePlaneByBookingRid")]
        GetBookingPrivatePlaneByBookingRidRp GetBookingPrivatePlaneByBookingRid(GetBookingPrivatePlaneByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingPrivatePlaneByTravelPkgRid")]
        GetBookingPrivatePlaneByTravelPkgRidRp GetBookingPrivatePlaneByTravelPkgRid(GetBookingPrivatePlaneByTravelPkgRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingPrivatePlaneLst")]
        GetBookingPrivatePlaneLstRp GetBookingPrivatePlaneLst(GetBookingPrivatePlaneLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPrivatePlaneRouteDtlLst")]
        GetPrivatePlaneRouteDtlLstRp GetPrivatePlaneRouteDtlLst(GetPrivatePlaneRouteDtlLstRt pRt);
        #endregion

        #region 簽證
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingVisa")]
        ActionBookingVisaRp ActionBookingVisa(ActionBookingVisaRt pRt, long pBookingRid, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingVisaByBookingRid")]
        GetBookingVisaByBookingRidRp GetBookingVisaByBookingRid(GetBookingVisaByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingVisaByTravelPkgRid")]
        GetBookingVisaByTravelPkgRidRp GetBookingVisaByTravelPkgRid(GetBookingVisaByTravelPkgRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingVisaLst")]
        GetBookingVisaLstRp GetBookingVisaLst(GetBookingVisaLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetVisaCollection")]
        GetVisaCollectionRp GetVisaCollection(GetVisaCollectionRt pRt);
        #endregion

        #region 旅遊套票
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingTravelPackage")]
        ActionBookingTravelPkgRp ActionBookingTravelPackage(ActionBookingTravelPkgRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingTravelPackageByBookingRid")]
        GetBookingTravelPackageByBookingRidRp GetBookingTravelPackageByBookingRid(GetBookingTravelPkgByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingTravelPackageLst")]
        GetBookingTravelPackageLstRp GetBookingTravelPackageLst(GetBookingTravelPkgLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelPackageTypeLst")]
        GetTravelPackageTypeLstRp GetTravelPackageTypeLst(GetTravelPackageTypeLstRt pRt);

        #endregion

        #region 餐廳
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingRestaurant")]
        ActionBookingRestaurantRp ActionBookingRestaurant(ActionBookingRestaurantRt pRt, long pBookingRid, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingRestaurantByBookingRid")]
        GetBookingRestaurantByBookingRidRp GetBookingRestaurantByBookingRid(GetBookingRestaurantByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingRestaurantByTravelPkgRid")]
        GetBookingRestaurantByTravelPkgRidRp GetBookingRestaurantByTravelPkgRid(GetBookingRestaurantByTravelPkgRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingRestaurantLst")]
        GetBookingRestaurantLstRp GetBookingRestaurantLst(GetBookingRestaurantLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRestaurantSettings")]
        GetRestaurantSettingsRp GetRestaurantSettings(GetRestaurantSettingsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRestaurantSettingByName")]
        GetRestaurantSettingByNameRp GetRestaurantSettingByName(GetRestaurantSettingByNameRt pRt);

        #endregion

        #region 酒店查詢
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionHotelBookingRequest")]
        ActionHotelBookingRequestRp ActionHotelBookingRequest(ActionHotelBookingRequestRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelBookingRequest")]
        GetHotelBookingRequestRp GetHotelBookingRequest(GetHotelBookingRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAssignedRoomBookingDetails")]
        GetAssignedRoomBookingDetailsRp GetAssignedRoomBookingDetails(GetAssignedRoomBookingDetailsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAssignedHotelBookingDetails")]
        GetAssignedHotelBookingDetailsRp GetAssignedHotelBookingDetails(GetAssignedHotelBookingDetailsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCoutnerListByHotel")]
        GetServiceCoutnerListByHotelRp GetServiceCoutnerListByHotel(GetServiceCoutnerListByHotelRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRequestPriorityHotels")]
        GetHotelRequestPriorityHotelsRp GetHotelRequestPriorityHotels(GetHotelRequestPriorityHotelsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRequestDtl")]
        GetHotelRequestDtlRp GetHotelRequestDtl(GetHotelRequestDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelRequestDtlLst")]
        GetHotelRequestDtlLstRp GetHotelRequestDtlLst(GetHotelRequestDtlLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetHotelRequestDtl")]
        SetHotelRequestDtlRp SetHotelRequestDtl(SetHotelRequestDtlRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetHotelRequest")]
        SetHotelRequestRp SetHotelRequest(SetHotelRequestRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAssignedRoomTaskSheetLst")]
        GetAssignedRoomTaskSheetLstRp GetAssignedRoomTaskSheetLst(GetAssignedRoomTaskSheetLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLockServiceCounterForHotelRequest")]
        GetLockServiceCounterForHotelRequestRp GetLockServiceCounterForHotelRequest(GetLockServiceCounterForHotelRequestRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetLockServiceCounterForHotelRequest")]
        SetLockServiceCounterForHotelRequestRp SetLockServiceCounterForHotelRequest(SetLockServiceCounterForHotelRequestRt pRt, ActionType pType);
        #endregion

        #region 酒店
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingHotel")]
        ActionBookingHotelRp ActionBookingHotel(ActionBookingHotelRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingHotelByBookingRid")]
        GetBookingHotelByBookingRidRp GetBookingHotelByBookingRid(GetBookingHotelByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingRoomByBookingHotelRid")]
        GetBookingRoomByBookingHotelRidRp GetBookingRoomByBookingHotelRid(GetBookingRoomByBookingHotelRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelBookingsByRequestRid")]
        GetHotelBookingsByRequestRidRp GetHotelBookingsByRequestRid(GetHotelBookingsByRequestRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingHotelLst")]
        GetBookingHotelLstRp GetBookingHotelLst(GetBookingHotelLstRt pRt);

        #endregion

        #region 房間
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionRoomBookingDetails")]
        ActionRoomBookingDetailsRp ActionRoomBookingDetails(ActionRoomBookingDetailsRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingRoomByBookingRid")]
        GetBookingRoomByBookingRidRp GetBookingRoomByBookingRid(GetBookingRoomByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingRoomLst")]
        GetBookingRoomLstRp GetBookingRoomLst(GetBookingRoomLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomExpensesByRoomBookingId")]
        GetRoomExpensesByRoomBookingIdRp GetRoomExpensesByRoomBookingId(GetRoomExpensesByRoomBookingIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelChangeCheckInListByRoomBookingRid")]
        GetHotelChangeCheckInListByRoomBookingRidRp GetHotelChangeCheckInListByRoomBookingRid(GetHotelChangeCheckInListByRoomBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelAllotmentDailyLst")]
        GetHotelAllotmentDailyLstRp GetHotelAllotmentDailyLst(GetHotelAllotmentDailyLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRoomAllotmentDailyRecord")]
        SetRoomAllotmentDailyRecordRp SetRoomAllotmentDailyRecord(SetRoomAllotmentDailyRecordRt pRt, ActionType pType);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomAllotmentNoServiceCounter")]
        GetRoomAllotmentNoServiceCounterRp GetRoomAllotmentNoServiceCounter(GetRoomAllotmentNoServiceCounterRt pRt);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetServiceCounter")]
        GetServiceCounterRp GetServiceCounter(GetServiceCounterRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckRoomNo")]
        GetRoomNoRp CheckRoomNo(GetRoomNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoomKeyPasscode")]
        string GetRoomKeyPasscode();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelDailyCheckInLst")]
        GetHotelDailyCheckInRecordRp GetHotelDailyCheckInLst(GetHotelDailyCheckInRecordListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetHotelDailyCheckIn")]
        SetHotelDailyCheckInRecordRp SetHotelDailyCheckIn(SetHotelDailyCheckInRecordRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAllotmentRoomLst")]
        GetAllotmentRoomLstRp GetAllotmentRoomLst(GetAllotmentRoomLstRt pRt);
        #endregion

        #region 更改入住日期
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionHotelChangeCheckIn")]
        ActionHotelChangeCheckInRp ActionHotelChangeCheckIn(ActionHotelChangeCheckInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelChangeByBookingRoomRid")]
        GetHotelChangeByBookingRoomIdRp GetHotelChangeByBookingRoomRid(GetHotelChangeByBookingRoomRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelCheckInLstByHotelChangeRid")]
        GetHotelCheckInLstByHotelChangeRidRp GetHotelCheckInLstByHotelChangeRid(GetHotelCheckInLstByHotelChangeRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelChangeCheckInList")]
        GetHotelChangeCheckInListRp GetHotelChangeCheckInList(GetHotelChangeCheckInListRt pRt);
        #endregion

        #region 乘客
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionPassengerDetails")]
        ActionPassengerDetailsRp ActionPassengerDetails(ActionPassengerDetailsRt pRt, long pBookingRid, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPassengerByBookingRid")]
        GetPassengerByBookingRidRp GetPassengerByBookingRid(GetPassengerByBookingRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPassengerDetailsByAirTicketNo")]
        GetPassengerDetailsByAirTicketNoRp GetPassengerDetailsByAirTicketNo(GetPassengerDetailsByAirTicketNoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPassengerDetailListByType")]
        GetPassengerDetailListByTypeRp GetPassengerDetailListByType(GetPassengerDetailListByTypeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPassengerDetails")]
        SetPassengerDetailsRp SetPassengerDetails(SetPassengerDetailsRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPassengerTravelDocs")]
        GetPassengerTravelDocsRp GetPassengerTravelDocs(GetPassengerTravelDocRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPersonTravelDocList")]
        GetPersonTravelDocListRp GetPersonTravelDocList(GetPersonTravelDocListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetPersonTravelDoc")]
        SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByRowId")]
        GetDocumentByRowIDRp GetDocumentByRowId(GetDocumentByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDocument")]
        SetDocumentRp SetDocument(SetDocumentRt pRt);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetCasinoByPerson")]
        GetCasinoByPersonRp GetCasinoByPerson(GetCasinoByPersonRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPriceCostAndHandlingFee")]
        GetPriceCostAndHandlingFeeRp GetPriceCostAndHandlingFee(GetPriceCostAndHandlingFeeRt pRt);

        #endregion

        #region 部門酒店訂房管理
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptRoomSummary")]
        GetDeptRoomSummaryRp GetDeptRoomSummary(GetDeptRoomSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptRoomRequestHotelLst")]
        GetDeptRoomRequestHotelLstRp GetDeptRoomRequestHotelLst(GetDeptRoomRequestHotelLstRt pRt);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollingWinLossForDeptRoom")]
        GetRollingWinLossForDeptRoomRp GetRollingWinLossForDeptRoom(GetRollingWinLossForDeptRoomRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentIdentity")]
        GetAgentIdentityRp GetAgentIdentity(GetAgentIdentityRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptReqRoomHotelDailyLst")]
        GetDeptReqRoomHotelDailyLstRp GetDeptReqRoomHotelDailyLst(GetDeptReqRoomHotelDailyLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptRequestRoomReport")]
        GetDeptRequestRoomReportRp GetDeptRequestRoomReport(GetDeptRequestRoomReportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDeptReqRoomLog")]
        SetDeptReqRoomLogRp SetDeptReqRoomLog(SetDeptReqRoomLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptReqRoomLogByRowId")]
        GetDeptReqRoomLogByRowIdRp GetDeptReqRoomLogByRowId(GetDeptReqRoomLogByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptReqRoomLogLst")]
        GetDeptReqRoomLogLstRp GetDeptReqRoomLogLst(GetDeptReqRoomLogLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptRequestRoomLstByAgentCode")]
        GetDeptRequestRoomLstByAgentCodeRp GetDeptRequestRoomLstByAgentCode(GetDeptRequestRoomLstByAgentCodeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentPortraitForDeptRoom")]
        GetAgentPortraitForDeptRoomRp GetAgentPortraitForDeptRoom(GetAgentPortraitForDeptRoomRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptRoomActionLogByDeptRespRoomRid")]
        GetDeptRoomActionLogByDeptRespRoomRidRp GetDeptRoomActionLogByDeptRespRoomRid(GetDeptRoomActionLogByDeptRespRoomRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptRoomOptions")]
        GetDeptRoomOptionsRp GetDeptRoomOptions(GetDeptRoomOptionsRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingHotelOfSunTrip")]
        GetBookingHotelOfSunTripRp GetBookingHotelOfSunTrip(GetBookingHotelOfSunTripRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDeptRequsetRoomTestMode")]
        SetDeptRequsetRoomTestModeRp SetDeptRequsetRoomTestMode(SetDeptRequsetRoomTestModeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptReqRoomFollowSummary")]
        GetDeptReqRoomFollowSummaryRp GetDeptReqRoomFollowSummary(GetDeptReqRoomFollowSummaryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDeptRoomFollowQuery")]
        SetDeptRoomFollowQueryRp SetDeptRoomFollowQuery(SetDeptRoomFollowQueryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDeptRoomFollowQuery")]
        GetDeptRoomFollowQueryRp GetDeptRoomFollowQuery(GetDeptRoomFollowQueryRt pRt);
        #endregion

        #region Cash Transfer
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionCashTransfer")]
        ActionCashTransferRp ActionCashTransfer(ActionCashTransferRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCashTransfer")]
        SetCashTransferRp SetCashTransfer(SetCashTransferRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransfer")]
        GetCashTransferRp GetCashTransfer(GetCashTransferRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferDtl")]
        GetCashTransferDtlRp GetCashTransferDtl(GetCashTransferDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferLst")]
        GetCashTransferLstRp GetCashTransferLst(GetCashTransferLstRt pRt);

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
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferCageDtl")]
        GetCashTransferCageDtlRp GetCashTransferCageDtl(GetCashTransferCageDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferInAgentLst")]
        GetCashTransferInAgentLstRp GetCashTransferInAgentLst();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferLst_UserControl")]
        GetCashTransferLst_UserControlRp GetCashTransferLst_UserControl(GetCashTransferLst_UserControlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentChipsByCage_CRM")]
        GetAgentChipsByCage_CRMRp GetAgentChipsByCage_CRM(GetAgentChipsByCage_CRMRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferByBooking")]
        GetCashTransferByBookingRp GetCashTransferByBooking(GetCashTransferByBookingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentHoldAmount_ByCurrCode_CRM")]
        GetAgentHoldAmount_ByCurrCode_CRMRp GetAgentHoldAmount_ByCurrCode_CRM(GetAgentHoldAmount_ByCurrCode_CRMRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferRefNo")]
        string GetCashTransferRefNo();
        #endregion

        #region Cash Transfer Refund


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferRefundLst")]
        GetCashTransferRefundLstRp GetCashTransferRefundLst(GetCashTransferRefundLstRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCashTransferRefund_RefNo")]
        GetCashTransferRefund_RefNoRp GetCashTransferRefund_RefNo(GetCashTransferRefund_RefNoRt pRt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCashTransferRefund")]
        SetCashTransferRefundRp SetCashTransferRefund(SetCashTransferRefundRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetCashTransferRefundExchange")]
        SetCashTransferRefundExchangeRp SetCashTransferRefundExchange(SetCashTransferRefundExchangeRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessCashTransferRefund")]
        SetProcessCashTransferRefundRp SetProcessCashTransferRefund(SetProcessCashTransferRefundRt pRt);
        #endregion

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelAgencyInvoice")]
        GetTravelAgencyInvoiceRp GetTravelAgencyInvoice(GetTravelAgencyInvoiceRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTravelAgencyInvoice")]
        SetTravelAgencyInvoiceRp SetTravelAgencyInvoice(SetTravelAgencyInvoiceRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTravelAgencyList")]
        GetTravelAgencyListRp GetTravelAgencyList(GetTravelAgencyListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAirportListForBooking")]
        GetAirportListForBookingRp GetAirportListForBooking(GetAirportListForBookingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetHotelList")]
        GetHotelListRp GetHotelList(GetHotelListRt pRt);

        #region 高爾夫
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActionBookingGolfCourse")]
        ActionBookingGolfCourseRp ActionBookingGolfCourse(ActionBookingGolfCourseRt pRt, ActionType pType);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingGolfCourseLst")]
        GetBookingGolfCourseLstRp GetBookingGolfCourseLst(GetBookingGolfCourseLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingGolfCourseByRequestRid")]
        GetBookingGolfCourseRp GetBookingGolfCourseByRequestRid(GetBookingGolfCourseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetBookingGolfCourseByBookingRid")]
        GetBookingGolfCourseByBookingRidRp GetBookingGolfCourseByBookingRid(GetBookingGolfCourseByBookingRidRt pRt);

        #endregion
    }
}
