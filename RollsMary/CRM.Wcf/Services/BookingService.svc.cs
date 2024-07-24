using CRM.Data.Infos.Booking;
using CRM.Data.Infos.Report;
using CRM.Data.RequestModels.Booking;
using CRM.Wcf.Interfaces;
using CRM.Wcf.ResponseModels.Booking;
using RollsMary.Share.Global.Constants;
using System;
using System.IO;
using System.Linq;
using System.ServiceModel;
using System.Threading.Tasks;
using System.Xml.Serialization;

namespace CRM.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "BookingService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select BookingService.svc or BookingService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class BookingService : IBookingService {
        private TResult Invoke<TResult>(Func<BookingInfo, TResult> pMethod, ref string pMsg) {
            var _result = default(TResult);

            try {
                var _info = new BookingInfo();

                _result = pMethod.Invoke(_info);

                pMsg = string.IsNullOrWhiteSpace(pMsg) ? "OK" : pMsg;
            }
            catch (Exception e) {
                _result = default(TResult);

                pMsg = $"{e.Message}{pMsg}";
            }

            return _result;
        }

        private TResult Report_Invoke<TResult>(Func<ReportInfo, TResult> pMethod, ref string pMsg) {
            var _result = default(TResult);

            try {
                var _info = new ReportInfo();

                _result = pMethod.Invoke(_info);

                pMsg = string.IsNullOrWhiteSpace(pMsg) ? "OK" : pMsg;
            }
            catch (Exception e) {
                _result = default(TResult);

                pMsg = $"{e.Message}{pMsg}";
            }

            return _result;
        }

        public GetBookingRp GetBooking(GetBookingRt pRt) {
            var _rp = new GetBookingRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBooking(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetVoucherByBookingRidRp GetVoucherByBookingRid(GetVoucherByBookingRidRt pRt) {
            var _rp = new GetVoucherByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetVoucherByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetTicketCollectionByBookingRidRp GetTicketCollectionByBookingRid(GetTicketCollectionByBookingRidRt pRt) {
            var _rp = new GetTicketCollectionByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTicketCollectionByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt pRt) {
            var _rp = new GetTicketCollectionPointRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTicketCollectionPoint(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetRouteRp GetRoute(GetRouteRt pRt) {
            var _rp = new GetRouteRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRoute(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt) {
            var _rp = new GetAgentAuthList_ByAgentCodeInForPassengerRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAgentAuthList_ByAgentCodeInForPassenger(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetMUsr_ByIdRp GetMUsr_ById(GetMUsr_ByIdRt pRt) {
            var _rp = new GetMUsr_ByIdRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetMUsr_ById(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetProgramAgentLstRp GetProgramAgentLst(GetProgramAgentLstRt pRt) {
            var _rp = new GetProgramAgentLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetProgramAgentLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetProgramLstRp GetProgramLst(GetProgramLstRt pRt) {
            var _rp = new GetProgramLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetProgramLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        #region 其他消費
        public ActionBookingAdditionalExpensesRp ActionBookingAdditionalExpenses(ActionBookingAdditionalExpensesRt pRt, long pBookingRid, ActionType pType) {
            var _rp = new ActionBookingAdditionalExpensesRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = pBookingRid;

            this.Invoke(_info => _info.ActionBookingAdditionalExpenses(pRt, pType, ref _bookingRid, ref _errCode, ref _msg), ref _msg);
            _rp.wBookingRid = _bookingRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetAdditionalExpenseByBookingRefRidRp GetAdditionalExpenseByBookingRefRid(GetAdditionalExpenseByBookingRefRidRt pRt) {
            var _rp = new GetAdditionalExpenseByBookingRefRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAdditionalExpenseByBookingRefRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAdditionalExpenseByBookingRidRp GetAdditionalExpenseByBookingRid(GetAdditionalExpenseByBookingRidRt pRt) {
            var _rp = new GetAdditionalExpenseByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAdditionalExpenseByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAdditionalExpenseByTravelPkgRidRp GetAdditionalExpenseByTravelPkgRid(GetAdditionalExpenseByTravelPkgRidRt pRt) {
            var _rp = new GetAdditionalExpenseByTravelPkgRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAdditionalExpenseByTravelPkgRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAdditionalExpenseLstRp GetAdditionalExpenseLst(GetAdditionalExpenseLstRt pRt) {
            var _rp = new GetAdditionalExpenseLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAdditionalExpenseLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetExpenseTypeRp GetExpenseType(GetExpenseTypeRt pRt) {
            var _rp = new GetExpenseTypeRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetExpenseType(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetExpenseSubtypeRp GetExpenseSubtype(GetExpenseSubtypeRt pRt) {
            var _rp = new GetExpenseSubtypeRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetExpenseSubtype(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetSpaListRp GetSpaList(GetSpaListRt pRt) {
            var _rp = new GetSpaListRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetSpaList(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 門票
        public ActionBookingShowTicketRp ActionBookingShowTicket(ActionBookingShowTicketRt pRt, ActionType pType) {
            var _rp = new ActionBookingShowTicketRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = 0;
            long? _bookingShowRid = 0;

            this.Invoke(_info => _info.ActionBookingShowTicket(pRt, pType, pRt.pBookingShowResult.wBookingRid, ref _errCode, ref _msg, ref _bookingRid, ref _bookingShowRid), ref _msg);
            _rp.wBookingRid = _bookingRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingShowByBookingRidRp GetBookingShowByBookingRid(GetBookingShowByBookingRidRt pRt) {
            var _rp = new GetBookingShowByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingShowByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingShowByTravelPkgRidRp GetBookingShowByTravelPkgRid(GetBookingShowByTravelPkgRidRt pRt) {
            var _rp = new GetBookingShowByTravelPkgRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingShowByTravelPkgRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingShowLstRp GetBookingShowLst(GetBookingShowLstRt pRt) {
            var _rp = new GetBookingShowLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingShowLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetShowTicketPriceByBookingShowIdRp GetShowTicketPriceByBookingShowId(GetShowTicketPriceByBookingShowIdRt pRt) {
            var _rp = new GetShowTicketPriceByBookingShowIdRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetShowTicketPriceByBookingShowId(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetShowRp GetShow(GetShowRt pRt) {
            var _rp = new GetShowRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetShow(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 警察開路
        public ActionBookingLeadingRp ActionBookingLeading(ActionBookingLeadingRt pRt, ActionType pType) {
            var _rp = new ActionBookingLeadingRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = pRt.pBookingResult.RowID;
            long? _bookingLeadingRid = pRt.pBookingLeadingResult.RowID;

            this.Invoke(_info => _info.ActionBookingLeading(pRt, pType, ref _errCode, ref _msg, ref _bookingRid, ref _bookingLeadingRid), ref _msg);
            _rp.wBookingRid = _bookingRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingLeadingByBookingRidRp GetBookingLeadingByBookingRid(GetBookingLeadingByBookingRidRt pRt) {
            var _rp = new GetBookingLeadingByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingLeadingByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingLeadingByTravelPkgRidRp GetBookingLeadingByTravelPkgRid(GetBookingLeadingByTravelPkgRidRt pRt) {
            var _rp = new GetBookingLeadingByTravelPkgRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingLeadingByTravelPkgRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingLeadingLstRp GetBookingLeadingLst(GetBookingLeadingLstRt pRt) {
            var _rp = new GetBookingLeadingLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingLeadingLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 導遊
        public ActionBookingTourRp ActionBookingTour(ActionBookingTourRt pRt, ActionType pType) {
            var _rp = new ActionBookingTourRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = pRt.pBookingResult.RowID;
            long? _bookingTourRid = pRt.pBookingTourResult.RowID;

            this.Invoke(_info => _info.ActionBookingTour(pRt, pType, ref _errCode, ref _msg, ref _bookingRid, ref _bookingTourRid), ref _msg);
            _rp.wBookingRid = _bookingRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingTourGuideByBookingRidRp GetBookingTourGuideByBookingRid(GetBookingTourGuideByBookingRidRt pRt) {
            var _rp = new GetBookingTourGuideByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingTourGuideByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingTourGuideByTravelPkgRidRp GetBookingTourGuideByTravelPkgRid(GetBookingTourGuideByTravelPkgRidRt pRt) {
            var _rp = new GetBookingTourGuideByTravelPkgRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingTourGuideByTravelPkgRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingTourGuideLstRp GetBookingTourGuideLst(GetBookingTourGuideLstRt pRt) {
            var _rp = new GetBookingTourGuideLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingTourGuideLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 機票
        public ActionBookingAirTicketRp ActionBookingAirTicket(ActionBookingAirTicketRt pRt, ActionType pType) {
            var _rp = new ActionBookingAirTicketRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = pRt.pBookingAirTicketResult.wBookingRid;

            this.Invoke(_info => _info.ActionBookingAirTicket(pRt, pType, ref _bookingRid, ref _errCode, ref _msg), ref _msg);
            _rp.wBookingRid = _bookingRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingAirTicketByBookingRidRp GetBookingAirTicketByBookingRid(GetBookingAirTicketByBookingRidRt pRt) {
            var _rp = new GetBookingAirTicketByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingAirTicketByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingAirTicketByTravelPkgRidRp GetBookingAirTicketByTravelPkgRid(GetBookingAirTicketByTravelPkgRidRt pRt) {
            var _rp = new GetBookingAirTicketByTravelPkgRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingAirTicketByTravelPkgRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingAirTicketLstRp GetBookingAirTicketLst(GetBookingAirTicketLstRt pRt) {
            var _rp = new GetBookingAirTicketLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingAirTicketLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAirTicketPassengerLstRp GetAirTicketPassengerLst(GetAirTicketPassengerLstRt pRt) {
            var _rp = new GetAirTicketPassengerLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAirTicketPassengerLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAirTicketRouteLstRp GetAirTicketRouteLst(GetAirTicketRouteLstRt pRt) {
            var _rp = new GetAirTicketRouteLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAirTicketRouteLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 流動登機
        public ActionCheckInServiceRp ActionCheckInService(ActionCheckInServiceRt pRt, ActionType pType) {
            var _rp = new ActionCheckInServiceRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = 0;
            long? _checkinServiceRid = 0;
            long? _ticketCollRid = 0;

            this.Invoke(_info => _info.ActionCheckInService(pRt, pType, pRt.pBookingCheckInServiceResult.wBookingRid, ref _errCode, ref _msg, ref _bookingRid, ref _ticketCollRid, ref _checkinServiceRid), ref _msg);
            _rp.wBookingRid = _bookingRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingCheckInServiceByBookingRidRp GetBookingCheckInServiceByBookingRid(GetBookingCheckInServiceByBookingRidRt pRt) {
            var _rp = new GetBookingCheckInServiceByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingCheckInServiceByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingCheckInServiceByTravelPkgRidRp GetBookingCheckInServiceByTravelPkgRid(GetBookingCheckInServiceByTravelPkgRidRt pRt) {
            var _rp = new GetBookingCheckInServiceByTravelPkgRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingCheckInServiceByTravelPkgRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingCheckInServiceLstRp GetBookingCheckInServiceLst(GetBookingCheckInServiceLstRt pRt) {
            var _rp = new GetBookingCheckInServiceLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingCheckInServiceLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetCheckInPassengerLstRp GetCheckInPassengerLst(GetCheckInPassengerLstRt pRt) {
            var _rp = new GetCheckInPassengerLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCheckInPassengerLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAirTicketDetailsByOrderNoRp GetAirticketDetailsByOrderNo(GetAirTicketDetailsByOrderNoRt pRt) {
            var _rp = new GetAirTicketDetailsByOrderNoRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAirticketDetailsByOrderNo(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 機場服務
        public ActionBookingPickUpRp ActionBookingPickUp(ActionBookingPickUpRt pRt, ActionType pType) {
            var _rp = new ActionBookingPickUpRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = pRt.pBookingResult.RowID;
            long? _bookingPickUpRid = pRt.pBookingPickUpResult.RowID;

            this.Invoke(_info => _info.ActionBookingPickUp(pRt, pType, ref _errCode, ref _msg, ref _bookingRid, ref _bookingPickUpRid), ref _msg);
            _rp.wBookingRid = _bookingRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingPickUpByBookingRidRp GetBookingPickUpByBookingRid(GetBookingPickUpByBookingRidRt pRt) {
            var _rp = new GetBookingPickUpByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingPickUpByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingPickUpByTravelPkgRidRp GetBookingPickUpByTravelPkgRid(GetBookingPickUpByTravelPkgRidRt pRt) {
            var _rp = new GetBookingPickUpByTravelPkgRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingPickUpByTravelPkgRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingPickUpLstRp GetBookingPickUpLst(GetBookingPickUpLstRt pRt) {
            var _rp = new GetBookingPickUpLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingPickUpLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 直升機
        public ActionBookingHeliRp ActionBookingHeli(ActionBookingHeliRt pRt, long? pBookingRid, ActionType pType) {
            var _rp = new ActionBookingHeliRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            this.Invoke(_info => _info.ActionBookingHeli(pRt, pType, ref pBookingRid, ref _errCode, ref _msg), ref _msg);
            _rp.wBookingRid = pBookingRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingHeliByBookingRidRp GetBookingHeliByBookingRid(GetBookingHeliByBookingRidRt pRt) {
            var _rp = new GetBookingHeliByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingHeliByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingHeliByTravelPkgRidRp GetBookingHeliByTravelPkgRid(GetBookingHeliByTravelPkgRidRt pRt) {
            var _rp = new GetBookingHeliByTravelPkgRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingHeliByTravelPkgRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingHeliLstRp GetBookingHeliLst(GetBookingHeliLstRt pRt) {
            var _rp = new GetBookingHeliLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingHeliLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 船票
        public ActionBookingFerryRp ActionBookingFerry(ActionBookingFerryRt pRt, ActionType pType) {
            var _rp = new ActionBookingFerryRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = pRt.pBookingFerryResult?.wBookingRid;

            this.Invoke(_info => _info.ActionBookingFerry(pRt, pType, ref _bookingRid, ref _errCode, ref _msg), ref _msg);
            _rp.wBookingRid = _bookingRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingFerryByBookingRidRp GetBookingFerryByBookingRid(GetBookingFerryByBookingRidRt pRt) {
            var _rp = new GetBookingFerryByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingFerryByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingFerryByTravelPkgRidRp GetBookingFerryByTravelPkgRid(GetBookingFerryByTravelPkgRidRt pRt) {
            var _rp = new GetBookingFerryByTravelPkgRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingFerryByTravelPkgRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingFerryLstRp GetBookingFerryLst(GetBookingFerryLstRt pRt) {
            var _rp = new GetBookingFerryLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingFerryLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetTicketPricingRp GetTicketPricing(GetTicketPricingRt pRt) {
            var _rp = new GetTicketPricingRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTicketPricing(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetTicketPricingRp SetTicketPricing(SetTicketPricingRt pRt, ActionType pType) {
            var _rp = new SetTicketPricingRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _rowId = pRt?.pLst?.FirstOrDefault()?.RowID ?? 0;

            _rp.wLst = this.Invoke(_info => _info.SetTicketPricing(pRt, pType, ref _errCode, ref _msg, ref _rowId), ref _msg);
            _rp.RowId = _rowId;
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetAllotmentsofFerryRecordRp GetAllotmentsofFerryRecord(GetAllotmentsofFerryRecordRt pRt) {
            var _rp = new GetAllotmentsofFerryRecordRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAllotmentsofFerryRecord(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetAllotmentsofFerryRecordRp SetAllotmentsofFerryRecord(SetAllotmentsofFerryRecordRt pRt, ActionType pType) {
            var _rp = new SetAllotmentsofFerryRecordRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetAllotmentsofFerryRecord(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetUpdateFerryHelicopterTicketsCostRp GetUpdateFerryHelicopterTicketsCost(GetUpdateFerryHelicopterTicketsCostRt pRt) {
            var _rp = new GetUpdateFerryHelicopterTicketsCostRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetUpdateFerryHelicopterTicketsCost(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetUpdateFerryHelicopterTicketsCostRp SetUpdateFerryHelicopterTicketsCost(SetUpdateFerryHelicopterTicketsCostRt pRt, ActionType pType) {
            var _rp = new SetUpdateFerryHelicopterTicketsCostRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetUpdateFerryHelicopterTicketsCost(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.msg = _msg;
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetAllotmentTicketRp GetAllotmentTicket(GetAllotmentTicketRt pRt) {
            var _rp = new GetAllotmentTicketRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAllotmentTicket(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetUnitPriceAndCostByRowIdRp SetUnitPriceAndCostByRowId(SetUnitPriceAndCostByRowIdRt pRt, ActionType pType) {
            var _rp = new SetUnitPriceAndCostByRowIdRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetUnitPriceAndCostByRowId(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingFerryTicketsAllotmentLstRp GetBookingFerryTicketsAllotmentLst(GetBookingFerryTicketsAllotmentLstRt pRt) {
            var _rp = new GetBookingFerryTicketsAllotmentLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingFerryTicketsAllotmentLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 私人飛機
        public ActionBookingPrivatePlaneRp ActionBookingPrivatePlane(ActionBookingPrivatePlaneRt pRt, long pBookingRid, ActionType pType) {
            var _rp = new ActionBookingPrivatePlaneRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = 0;
            long? _bookingPrivatePlaneRid = 0;

            this.Invoke(_info => _info.ActionBookingPrivatePlane(pRt, pType, pBookingRid, ref _errCode, ref _msg, ref _bookingRid, ref _bookingPrivatePlaneRid), ref _msg);
            _rp.pBookingRid = _bookingRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingPrivatePlaneByBookingRidRp GetBookingPrivatePlaneByBookingRid(GetBookingPrivatePlaneByBookingRidRt pRt) {
            var _rp = new GetBookingPrivatePlaneByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingPrivatePlaneByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingPrivatePlaneByTravelPkgRidRp GetBookingPrivatePlaneByTravelPkgRid(GetBookingPrivatePlaneByTravelPkgRidRt pRt) {
            var _rp = new GetBookingPrivatePlaneByTravelPkgRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingPrivatePlaneByTravelPkgRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingPrivatePlaneLstRp GetBookingPrivatePlaneLst(GetBookingPrivatePlaneLstRt pRt) {
            var _rp = new GetBookingPrivatePlaneLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingPrivatePlaneLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPrivatePlaneRouteDtlLstRp GetPrivatePlaneRouteDtlLst(GetPrivatePlaneRouteDtlLstRt pRt) {
            var _rp = new GetPrivatePlaneRouteDtlLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPrivatePlaneRouteDtlLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 簽證
        public ActionBookingVisaRp ActionBookingVisa(ActionBookingVisaRt pRt, long pBookingId, ActionType pType) {
            var _rp = new ActionBookingVisaRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = 0;
            long? _bookingVisaRid = 0;

            this.Invoke(_info => _info.ActionBookingVisa(pRt, pType, pBookingId, ref _errCode, ref _msg, ref _bookingRid, ref _bookingVisaRid), ref _msg);
            _rp.wBookingRid = _bookingRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingVisaByBookingRidRp GetBookingVisaByBookingRid(GetBookingVisaByBookingRidRt pRt) {
            var _rp = new GetBookingVisaByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingVisaByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingVisaByTravelPkgRidRp GetBookingVisaByTravelPkgRid(GetBookingVisaByTravelPkgRidRt pRt) {
            var _rp = new GetBookingVisaByTravelPkgRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingVisaByTravelPkgRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingVisaLstRp GetBookingVisaLst(GetBookingVisaLstRt pRt) {
            var _rp = new GetBookingVisaLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingVisaLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetVisaCollectionRp GetVisaCollection(GetVisaCollectionRt pRt) {
            var _rp = new GetVisaCollectionRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetVisaCollection(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 旅遊套票
        public ActionBookingTravelPkgRp ActionBookingTravelPackage(ActionBookingTravelPkgRt pRt, ActionType pType) {
            var _rp = new ActionBookingTravelPkgRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = pRt.pBookingTravelPkgResult.wBookingRid;
            long? _bookingTravelPkgRid = pRt.pBookingTravelPkgResult.RowID;

            this.Invoke(_info => _info.ActionBookingTravelPackage(pRt, pType, ref _bookingRid, ref _bookingTravelPkgRid, ref _errCode, ref _msg), ref _msg);
            _rp.wBookingRid = _bookingRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingTravelPackageByBookingRidRp GetBookingTravelPackageByBookingRid(GetBookingTravelPkgByBookingRidRt pRt) {
            var _rp = new GetBookingTravelPackageByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingTravelPackageByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingTravelPackageLstRp GetBookingTravelPackageLst(GetBookingTravelPkgLstRt pRt) {
            var _rp = new GetBookingTravelPackageLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingTravelPackageLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetTravelPackageTypeLstRp GetTravelPackageTypeLst(GetTravelPackageTypeLstRt pRt) {
            var _rp = new GetTravelPackageTypeLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTravelPackageTypeLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 餐廳
        public ActionBookingRestaurantRp ActionBookingRestaurant(ActionBookingRestaurantRt pRt, long pBookingRid, ActionType pType) {
            var _rp = new ActionBookingRestaurantRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = 0;
            long? _bookingRestaurantRid = 0;
            var pRefNo = string.Empty;

            this.Invoke(_info => _info.ActionBookingRestaurant(pRt, pType, pBookingRid, ref _errCode, ref _msg, ref _bookingRid, ref _bookingRestaurantRid, ref pRefNo), ref _msg);
            _rp.wBookingRid = _bookingRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingRestaurantByBookingRidRp GetBookingRestaurantByBookingRid(GetBookingRestaurantByBookingRidRt pRt) {
            var _rp = new GetBookingRestaurantByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingRestaurantByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingRestaurantByTravelPkgRidRp GetBookingRestaurantByTravelPkgRid(GetBookingRestaurantByTravelPkgRidRt pRt) {
            var _rp = new GetBookingRestaurantByTravelPkgRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingRestaurantByTravelPkgRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingRestaurantLstRp GetBookingRestaurantLst(GetBookingRestaurantLstRt pRt) {
            var _rp = new GetBookingRestaurantLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingRestaurantLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetRestaurantSettingsRp GetRestaurantSettings(GetRestaurantSettingsRt pRt) {
            var _rp = new GetRestaurantSettingsRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRestaurantSettings(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetRestaurantSettingByNameRp GetRestaurantSettingByName(GetRestaurantSettingByNameRt pRt) {
            var _rp = new GetRestaurantSettingByNameRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRestaurantSettingByName(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 酒店查詢
        public ActionHotelBookingRequestRp ActionHotelBookingRequest(ActionHotelBookingRequestRt pRt, ActionType pType) {
            var _rp = new ActionHotelBookingRequestRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            this.Invoke(_info => _info.ActionHotelBookingRequest(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelBookingRequestRp GetHotelBookingRequest(GetHotelBookingRequestRt pRt) {
            var _rp = new GetHotelBookingRequestRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelBookingRequest(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAssignedRoomBookingDetailsRp GetAssignedRoomBookingDetails(GetAssignedRoomBookingDetailsRt pRt) {
            var _rp = new GetAssignedRoomBookingDetailsRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAssignedRoomBookingDetails(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAssignedHotelBookingDetailsRp GetAssignedHotelBookingDetails(GetAssignedHotelBookingDetailsRt pRt) {
            var _rp = new GetAssignedHotelBookingDetailsRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAssignedHotelBookingDetails(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetServiceCoutnerListByHotelRp GetServiceCoutnerListByHotel(GetServiceCoutnerListByHotelRt pRt) {
            var _rp = new GetServiceCoutnerListByHotelRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetServiceCoutnerListByHotel(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelRequestPriorityHotelsRp GetHotelRequestPriorityHotels(GetHotelRequestPriorityHotelsRt pRt) {
            var _rp = new GetHotelRequestPriorityHotelsRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelRequestPriorityHotels(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelRequestDtlRp GetHotelRequestDtl(GetHotelRequestDtlRt pRt) {
            var _rp = new GetHotelRequestDtlRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelRequestDtl(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelRequestDtlLstRp GetHotelRequestDtlLst(GetHotelRequestDtlLstRt pRt) {
            var _rp = new GetHotelRequestDtlLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelRequestDtlLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetHotelRequestDtlRp SetHotelRequestDtl(SetHotelRequestDtlRt pRt, ActionType pType) {
            var _rp = new SetHotelRequestDtlRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetHotelRequestDtl(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public SetHotelRequestRp SetHotelRequest(SetHotelRequestRt pRt, ActionType pType) {
            var _rp = new SetHotelRequestRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetHotelRequest(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetAssignedRoomTaskSheetLstRp GetAssignedRoomTaskSheetLst(GetAssignedRoomTaskSheetLstRt pRt) {
            var _rp = new GetAssignedRoomTaskSheetLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAssignedRoomTaskSheetLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetLockServiceCounterForHotelRequestRp GetLockServiceCounterForHotelRequest(GetLockServiceCounterForHotelRequestRt pRt) {
            var _rp = new GetLockServiceCounterForHotelRequestRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetLockServiceCounterForHotelRequest(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetLockServiceCounterForHotelRequestRp SetLockServiceCounterForHotelRequest(SetLockServiceCounterForHotelRequestRt pRt, ActionType pType) {
            var _rp = new SetLockServiceCounterForHotelRequestRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetLockServiceCounterForHotelRequest(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 酒店
        public ActionBookingHotelRp ActionBookingHotel(ActionBookingHotelRt pRt, ActionType pType) {
            var _rp = new ActionBookingHotelRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = 0;
            long? _hotelBookingRid = pRt.pBookingHotelResult.RowID;

            this.Invoke(_info => _info.ActionBookingHotel(pRt, pType, ref _errCode, ref _msg, ref _bookingRid, ref _hotelBookingRid), ref _msg);
            _rp.pBookingRid = _bookingRid;
            _rp.pHotelBookingRid = _hotelBookingRid;
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingHotelByBookingRidRp GetBookingHotelByBookingRid(GetBookingHotelByBookingRidRt pRt) {
            var _rp = new GetBookingHotelByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingHotelByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingRoomByBookingHotelRidRp GetBookingRoomByBookingHotelRid(GetBookingRoomByBookingHotelRidRt pRt) {
            var _rp = new GetBookingRoomByBookingHotelRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingRoomByBookingHotelRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelBookingsByRequestRidRp GetHotelBookingsByRequestRid(GetHotelBookingsByRequestRidRt pRt) {
            var _rp = new GetHotelBookingsByRequestRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelBookingsByRequestRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingHotelLstRp GetBookingHotelLst(GetBookingHotelLstRt pRt) {
            var _rp = new GetBookingHotelLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingHotelLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 房間
        public ActionRoomBookingDetailsRp ActionRoomBookingDetails(ActionRoomBookingDetailsRt pRt, ActionType pType) {
            var _rp = new ActionRoomBookingDetailsRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = 0;
            long? _roomBookingRid = 0;
            int? _seqNo = 0;

            this.Invoke(_info => _info.ActionRoomBookingDetails(pRt, pRt.pRoomBookingResult.RowID, pType, ref _errCode, ref _msg, ref _bookingRid, ref _roomBookingRid, ref _seqNo), ref _msg);
            _rp.wBookingRid = _bookingRid.GetValueOrDefault(0);
            _rp.wBookingRoomRid = _roomBookingRid.GetValueOrDefault(0);
            _rp.wSeqNo = _seqNo.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingRoomByBookingRidRp GetBookingRoomByBookingRid(GetBookingRoomByBookingRidRt pRt) {
            var _rp = new GetBookingRoomByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingRoomByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingRoomLstRp GetBookingRoomLst(GetBookingRoomLstRt pRt) {
            var _rp = new GetBookingRoomLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingRoomLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetRoomExpensesByRoomBookingIdRp GetRoomExpensesByRoomBookingId(GetRoomExpensesByRoomBookingIdRt pRt) {
            var _rp = new GetRoomExpensesByRoomBookingIdRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRoomExpensesByRoomBookingId(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelChangeCheckInListByRoomBookingRidRp GetHotelChangeCheckInListByRoomBookingRid(GetHotelChangeCheckInListByRoomBookingRidRt pRt) {
            var _rp = new GetHotelChangeCheckInListByRoomBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelChangeCheckInListByRoomBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelAllotmentDailyLstRp GetHotelAllotmentDailyLst(GetHotelAllotmentDailyLstRt pRt) {
            var _rp = new GetHotelAllotmentDailyLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelAllotmentDailyLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetRoomAllotmentDailyRecordRp SetRoomAllotmentDailyRecord(SetRoomAllotmentDailyRecordRt pRt, ActionType pType) {
            var _rp = new SetRoomAllotmentDailyRecordRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetRoomAllotmentDailyRecord(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetRoomPricingDetailsByRoomIdAllotmentIdRp GetRoomPricingDetailsByRoomIdAllotmentId(GetRoomPricingDetailsByRoomIdAllotmentIdRt pRt) {
            var _rp = new GetRoomPricingDetailsByRoomIdAllotmentIdRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRoomPricingDetailsByRoomIdAllotmentId(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelDailyCheckInRecordByRoombookingIdRp GetHotelDailyCheckInRecordByRoombookingId(GetHotelDailyCheckInRecordByRoombookingIdRt pRt) {
            var _rp = new GetHotelDailyCheckInRecordByRoombookingIdRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelDailyCheckInRecordByRoombookingId(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetRoomAllotmentNoServiceCounterRp GetRoomAllotmentNoServiceCounter(GetRoomAllotmentNoServiceCounterRt pRt) {
            var _rp = new GetRoomAllotmentNoServiceCounterRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRoomAllotmentNoServiceCounter(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelRoomRp GetHotelRoom(GetHotelRoomRt pRt) {
            var _rp = new GetHotelRoomRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelRoom(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetRoomAllotmentRp GetRoomAllotment(GetRoomAllotmentRt pRt) {
            var _rp = new GetRoomAllotmentRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetRoomAllotment(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetServiceCounterRp GetServiceCounter(GetServiceCounterRt pRt) {
            var _rp = new GetServiceCounterRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetServiceCounter(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetRoomNoRp CheckRoomNo(GetRoomNoRt pRt) {
            var _rp = new GetRoomNoRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.CheckRoomNo(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public string GetRoomKeyPasscode() {
            var _msg = string.Empty;

            return this.Invoke(_info => _info.GetRoomKeyPasscode(), ref _msg);
        }

        public GetHotelDailyCheckInRecordRp GetHotelDailyCheckInLst(GetHotelDailyCheckInRecordListRt pRt) {
            var _rp = new GetHotelDailyCheckInRecordRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelDailyCheckInLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetHotelDailyCheckInRecordRp SetHotelDailyCheckIn(SetHotelDailyCheckInRecordRt pRt, ActionType pType) {
            var _rp = new SetHotelDailyCheckInRecordRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetHotelDailyCheckIn(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetAllotmentRoomLstRp GetAllotmentRoomLst(GetAllotmentRoomLstRt pRt) {
            var _rp = new GetAllotmentRoomLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAllotmentRoomLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 更改入住日期
        public ActionHotelChangeCheckInRp ActionHotelChangeCheckIn(ActionHotelChangeCheckInRt pRt) {
            var _rp = new ActionHotelChangeCheckInRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _roomBookingRid = -1;

            var _result = this.Invoke(_info => _info.ActionHotelChangeCheckIn(pRt, ref _errCode, ref _msg, ref _roomBookingRid), ref _msg);
            _rp.wBookingRoomRid = _roomBookingRid ?? 0;
            _rp.wHotelChangeRid = _result?.RowID ?? 0;
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelChangeByBookingRoomIdRp GetHotelChangeByBookingRoomRid(GetHotelChangeByBookingRoomRidRt pRt) {
            var _rp = new GetHotelChangeByBookingRoomIdRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelChangeByBookingRoomRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelCheckInLstByHotelChangeRidRp GetHotelCheckInLstByHotelChangeRid(GetHotelCheckInLstByHotelChangeRidRt pRt) {
            var _rp = new GetHotelCheckInLstByHotelChangeRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelCheckInLstByHotelChangeRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelChangeCheckInListRp GetHotelChangeCheckInList(GetHotelChangeCheckInListRt pRt) {
            var _rp = new GetHotelChangeCheckInListRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelChangeCheckInList(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 乘客
        public ActionPassengerDetailsRp ActionPassengerDetails(ActionPassengerDetailsRt pRt, long pBookingRid, ActionType pType) {
            var _rp = new ActionPassengerDetailsRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            this.Invoke(_info => _info.ActionPassengerDetails(pRt, pType, pBookingRid, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetPassengerByBookingRidRp GetPassengerByBookingRid(GetPassengerByBookingRidRt pRt) {
            var _rp = new GetPassengerByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPassengerByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPassengerDetailsByAirTicketNoRp GetPassengerDetailsByAirTicketNo(GetPassengerDetailsByAirTicketNoRt pRt) {
            var _rp = new GetPassengerDetailsByAirTicketNoRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPassengerDetailsByAirTicketNo(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPassengerDetailListByTypeRp GetPassengerDetailListByType(GetPassengerDetailListByTypeRt pRt) {
            var _rp = new GetPassengerDetailListByTypeRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPassengerDetailListByType(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetPassengerDetailsRp SetPassengerDetails(SetPassengerDetailsRt pRt, ActionType pType) {
            var _rp = new SetPassengerDetailsRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.pResult = this.Invoke(_info => _info.SetPassengerDetails(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetPassengerTravelDocsRp GetPassengerTravelDocs(GetPassengerTravelDocRt pRt) {
            var _rp = new GetPassengerTravelDocsRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPassengerTravelDocs(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPersonTravelDocListRp GetPersonTravelDocList(GetPersonTravelDocListRt pRt) {
            var _rp = new GetPersonTravelDocListRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPersonTravelDocList(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType pType) {
            var _rp = new SetPersonTravelDocRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetPersonTravelDoc(pRt, pType, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetDocumentByRowIDRp GetDocumentByRowId(GetDocumentByRowIdRt pRt) {
            var _rp = new GetDocumentByRowIDRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetDocumentByRowId(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetDocumentRp SetDocument(SetDocumentRt pRt) {
            var _rp = new SetDocumentRp();
            var _msg = string.Empty;
            int? errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetDocument(pRt, ref errCode, ref _msg), ref _msg);
            _rp.ErrCode = errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetPersonRp GetPerson(GetPersonRt pRt) {
            var _rp = new GetPersonRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPerson(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPersonAuthRp GetPersonAuth(GetPersonAuthRt pRt) {
            var _rp = new GetPersonAuthRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPersonAuth(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetCasinoByPersonRp GetCasinoByPerson(GetCasinoByPersonRt rt) {
            var _rp = new GetCasinoByPersonRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCasinoByPerson(rt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetPriceCostAndHandlingFeeRp GetPriceCostAndHandlingFee(GetPriceCostAndHandlingFeeRt pRt) {
            var _rp = new GetPriceCostAndHandlingFeeRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetPriceCostAndHandlingFee(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 部門酒店訂房管理
        public GetDeptRoomSummaryRp GetDeptRoomSummary(GetDeptRoomSummaryRt pRt) {
            var _summary = new Func<GetDeptReqRoomSummaryRt, GetDeptReqRoomSummaryRp>(_rt => {
                var _rp = new GetDeptReqRoomSummaryRp();
                var _msg = string.Empty;

                var _result = this.Invoke(_info => _info.GetDeptReqRoomSummary(_rt, ref _msg), ref _msg)?.FirstOrDefault();

                if (_result != null) {
                    _rp.wUnFollowedQty = _result.wUnFollowedQty;
                    _rp.wUnCompletedQty = _result.wUnCompletedQty;
                    _rp.wPendingQty = _result.wPendingQty;
                    _rp.wTUnFollowedQty = _result.wTUnFollowedQty;
                    _rp.wTUnCompletedQty = _result.wTUnCompletedQty;
                    _rp.wTPendingQty = _result.wTPendingQty;
                    _rp.wPUnFollowedQty = _result.wPUnFollowedQty;
                    _rp.wPUnCompletedQty = _result.wPUnCompletedQty;
                    _rp.wPPendingQty = _result.wPPendingQty;
                }

                _rp.msg = _msg;

                return _rp;
            });

            var _summaryLst = new Func<GetDeptRoomRequestSummaryLstRt, GetDeptRoomRequestSummaryLstRp>(_rt => {
                var _rp = new GetDeptRoomRequestSummaryLstRp();
                var _msg = string.Empty;

                _rp.wLst = this.Invoke(_info => _info.GetDeptRoomRequestSummaryLst(_rt, ref _msg), ref _msg);
                _rp.msg = _msg;

                return _rp;
            });

            var _calendarSummary = new Func<GetDeptRoomCalendarSummaryRt, GetDeptRoomCalendarSummaryRp>(_rt => {
                var _rp = new GetDeptRoomCalendarSummaryRp();
                var _msg = string.Empty;

                _rp.wLst = this.Invoke(_info => _info.GetDeptRoomCalendarSummary(_rt, ref _msg), ref _msg);
                _rp.msg = _msg;

                return _rp;
            });

            var _weekSummary = new Func<GetDeptRoomWeekCalendarSummaryRt, GetDeptRoomWeekCalendarSummaryRp>(_rt => {
                var _rp = new GetDeptRoomWeekCalendarSummaryRp();
                var _msg = string.Empty;

                _rp.wLst = this.Invoke(_info => _info.GetDeptRoomWeekCalendarSummary(_rt, ref _msg), ref _msg);
                _rp.msg = _msg;

                return _rp;
            });

            var _summaryRp = default(GetDeptReqRoomSummaryRp);
            var _summaryLstRp = default(GetDeptRoomRequestSummaryLstRp);
            var _calendarSummaryRp = default(GetDeptRoomCalendarSummaryRp);
            var _weekSummaryRp = default(GetDeptRoomWeekCalendarSummaryRp);

            Parallel.Invoke(
                () => _summaryRp = pRt.pSummaryRt == null ? null : _summary(pRt.pSummaryRt),
                () => _summaryLstRp = pRt.pSummaryLstRt == null ? null : _summaryLst(pRt.pSummaryLstRt),
                () => _calendarSummaryRp = pRt.pCalendarSummaryRt == null ? null : _calendarSummary(pRt.pCalendarSummaryRt),
                () => _weekSummaryRp = pRt.pWeekSummaryRt == null ? null : _weekSummary(pRt.pWeekSummaryRt)
            );

            return new GetDeptRoomSummaryRp {
                SummaryRp = _summaryRp,
                SummaryLstRp = _summaryLstRp,
                CalendarSummaryRp = _calendarSummaryRp,
                WeekSummaryRp = _weekSummaryRp
            };
        }

        public GetDeptRoomRequestHotelLstRp GetDeptRoomRequestHotelLst(GetDeptRoomRequestHotelLstRt pRt) {
            var _rp = new GetDeptRoomRequestHotelLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetDeptRoomRequestHotelLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetDeptRequsetRoomRp SetDeptRequsetRoom(SetDeptRequsetRoomRt pRt) {
            var _rp = new SetDeptRequsetRoomRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetDeptRequsetRoom(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public SetDeptResponseRoomRp SetDeptResponseRoom(SetDeptResponseRoomRt pRt) {
            var _rp = new SetDeptResponseRoomRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetDeptResponseRoom(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetDeptRequestRoomLstRp GetDeptRequestRoomLst(GetDeptRequestRoomLstRt pRt) {
            var _rp = new GetDeptRequestRoomLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetDeptRequestRoomLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetDeptResponseRoomLstRp GetDeptResponseRoomLst(GetDeptResponseRoomLstRt pRt) {
            var _rp = new GetDeptResponseRoomLstRp();
            var _msg = string.Empty;

            var _lst = this.Invoke(_info => _info.GetDeptResponseRoomLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            if (_lst?.FirstOrDefault()?.wValue != null) {
                var _serializer = new XmlSerializer(typeof(GetDeptResponseRoomLstRp));
                var _result = ((GetDeptResponseRoomLstRp)_serializer.Deserialize(new StringReader(string.Format($"<{nameof(GetDeptResponseRoomLstRp)}>{{0}}</{nameof(GetDeptResponseRoomLstRp)}>", _lst[0].wValue.ToString()))));

                _rp.wLst = _result.wLst;
            }

            return _rp;
        }

        public GetRollingWinLossForDeptRoomRp GetRollingWinLossForDeptRoom(GetRollingWinLossForDeptRoomRt pRt) {
            var _rp = new GetRollingWinLossForDeptRoomRp();
            var _msg = string.Empty;

            var _lst = this.Invoke(_info => _info.GetRollingWinLossForDeptRoom(pRt, ref _msg), ref _msg);

            if (_lst?[0].wResult != null) {
                var _resultXML = $"<{nameof(GetRollingWinLossForDeptRoomResult)}>{_lst[0].wResult.ToString()}</{nameof(GetRollingWinLossForDeptRoomResult)}>";

                var _serializer = new XmlSerializer(typeof(GetRollingWinLossForDeptRoomResult));
                var _result = ((GetRollingWinLossForDeptRoomResult)_serializer.Deserialize(new StringReader(_resultXML))).Result?.FirstOrDefault();
                if (_result != null) {
                    _rp.GroupRollingLst = _result.GroupRollingLst;
                    _rp.CompanyRollingLst = _result.CompanyRollingLst;
                }
            }

            if (_lst?[0].wLatestCheckInDT != null) {
                _rp.wLatestCheckInDT = _lst[0].wLatestCheckInDT;
            }

            if (_lst?[0].wLatestCheckinAmtHKD != null) {
                _rp.wLatestCheckInAmt = _lst[0].wLatestCheckinAmtHKD;
            }

            _rp.msg = _msg;

            return _rp;
        }

        public GetAgentIdentityRp GetAgentIdentity(GetAgentIdentityRt pRt) {
            var _rp = new GetAgentIdentityRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAgentIdentity(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetDeptReqRoomHotelDailyLstRp GetDeptReqRoomHotelDailyLst(GetDeptReqRoomHotelDailyLstRt pRt) {
            var _rp = new GetDeptReqRoomHotelDailyLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetDeptReqRoomHotelDailyLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetDeptRequestRoomReportRp GetDeptRequestRoomReport(GetDeptRequestRoomReportRt pRt) {
            var _rp = new GetDeptRequestRoomReportRp();
            var _msg = string.Empty;

            _rp.wData = this.Report_Invoke(_info => _info.GetDeptRequestRoomReport(pRt.pDate, pRt.pRptName, pRt.pCompanyName, pRt.pXMLFilter, pRt.pLangCd, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetDeptReqRoomLogRp SetDeptReqRoomLog(SetDeptReqRoomLogRt pRt) {
            var _rp = new SetDeptReqRoomLogRp();
            int? _errCode = 0;
            var _msg = string.Empty;
            long? _deptReqRoomLogRid = 0;

            this.Invoke(_info => _info.SetDeptReqRoomLog(pRt, ref _deptReqRoomLogRid, ref _errCode, ref _msg), ref _msg);
            _rp.msg = _msg;
            _rp.ErrCode = _errCode;
            _rp.RowID = _deptReqRoomLogRid.GetValueOrDefault(0);

            return _rp;
        }

        public GetDeptReqRoomLogByRowIdRp GetDeptReqRoomLogByRowId(GetDeptReqRoomLogByRowIdRt pRt) {
            var _rp = new GetDeptReqRoomLogByRowIdRp();
            var _msg = string.Empty;

            var _lst = this.Invoke(_info => _info.GetDeptReqRoomLogByRowId(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;
            _rp.wLst = _lst;

            return _rp;
        }

        public GetDeptReqRoomLogLstRp GetDeptReqRoomLogLst(GetDeptReqRoomLogLstRt pRt) {
            var _rp = new GetDeptReqRoomLogLstRp();
            var _msg = string.Empty;

            var _lst = this.Invoke(_info => _info.GetDeptReqRoomLogLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;
            _rp.wLst = _lst;

            return _rp;
        }

        public GetDeptRequestRoomLstByAgentCodeRp GetDeptRequestRoomLstByAgentCode(GetDeptRequestRoomLstByAgentCodeRt pRt) {
            var _rp = new GetDeptRequestRoomLstByAgentCodeRp();
            var _msg = string.Empty;

            var _lst = this.Invoke(_info => _info.GetDeptRequestRoomLstByAgentCode(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;
            _rp.wLst = _lst;

            return _rp;
        }

        public GetAgentPortraitForDeptRoomRp GetAgentPortraitForDeptRoom(GetAgentPortraitForDeptRoomRt pRt) {
            var _rp = new GetAgentPortraitForDeptRoomRp();
            var _msg = string.Empty;

            var _lst = this.Invoke(_info => _info.GetAgentPortraitForDeptRoom(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;
            _rp.wLst = _lst;

            return _rp;
        }

        public GetDeptRoomActionLogByDeptRespRoomRidRp GetDeptRoomActionLogByDeptRespRoomRid(GetDeptRoomActionLogByDeptRespRoomRidRt pRt) {
            var _rp = new GetDeptRoomActionLogByDeptRespRoomRidRp();
            var _msg = string.Empty;

            var _lst = this.Invoke(_info => _info.GetDeptRoomActionLogByDeptRespRoomRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;
            _rp.wLst = _lst;

            return _rp;
        }

        public GetDeptRoomOptionsRp GetDeptRoomOptions(GetDeptRoomOptionsRt pRt) {
            var _rp = new GetDeptRoomOptionsRp();
            var _msg = string.Empty;

            var _result = this.Invoke(_info => _info.GetDeptRoomOptions(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;
            _rp.Options = _result;

            return _rp;
        }

        public GetBookingHotelOfSunTripRp GetBookingHotelOfSunTrip(GetBookingHotelOfSunTripRt pRt) {
            var _rp = new GetBookingHotelOfSunTripRp();
            var _msg = string.Empty;

            var _lst = this.Invoke(_info => _info.GetBookingHotelOfSunTrip(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;
            _rp.wLst = _lst;

            return _rp;
        }

        public SetDeptRequsetRoomTestModeRp SetDeptRequsetRoomTestMode(SetDeptRequsetRoomTestModeRt pRt) {
            var _rp = new SetDeptRequsetRoomTestModeRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetDeptRequsetRoomTestMode(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetDeptReqRoomFollowSummaryRp GetDeptReqRoomFollowSummary(GetDeptReqRoomFollowSummaryRt pRt) {
            var _rp = new GetDeptReqRoomFollowSummaryRp();
            var _msg = string.Empty;

            var _lst = this.Invoke(_info => _info.GetDeptReqRoomFollowSummary(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;
            _rp.wLst = _lst;

            return _rp;
        }

        public SetDeptRoomFollowQueryRp SetDeptRoomFollowQuery(SetDeptRoomFollowQueryRt pRt) {
            var _rp = new SetDeptRoomFollowQueryRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            this.Invoke(_info => _info.SetDeptRoomFollowQuery(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetDeptRoomFollowQueryRp GetDeptRoomFollowQuery(GetDeptRoomFollowQueryRt pRt) {
            var _rp = new GetDeptRoomFollowQueryRp();
            var _msg = string.Empty;

            var _lst = this.Invoke(_info => _info.GetDeptRoomFollowQuery(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;
            _rp.wLst = _lst;

            return _rp;
        }
        #endregion

        #region Cash Transfer
        public ActionCashTransferRp ActionCashTransfer(ActionCashTransferRt pRt) {
            var _rp = new ActionCashTransferRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _cashTransferRid = 0;
            string _transferGUID = string.Empty;

            this.Invoke(_info => _info.ActionCashTransfer(pRt, ref _cashTransferRid, ref _transferGUID, ref _errCode, ref _msg), ref _msg);
            _rp.wCashTransferRid = _cashTransferRid.GetValueOrDefault(0);
            _rp.wTransferGUID = _transferGUID;
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public SetCashTransferRp SetCashTransfer(SetCashTransferRt pRt) {
            var _rp = new SetCashTransferRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetCashTransfer(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetCashTransferRp GetCashTransfer(GetCashTransferRt pRt) {
            var _rp = new GetCashTransferRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCashTransfer(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetCashTransferDtlRp GetCashTransferDtl(GetCashTransferDtlRt pRt) {
            var _rp = new GetCashTransferDtlRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCashTransferDtl(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetCashTransferLstRp GetCashTransferLst(GetCashTransferLstRt pRt) {
            var _rp = new GetCashTransferLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCashTransferLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetCashTransferDtlLstRp GetCashTransferDtlLst(GetCashTransferDtlLstRt pRt) {
            var _rp = new GetCashTransferDtlLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCashTransferDtlLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetCashTransferDtlRp SetCashTransferDtl(SetCashTransferDtlRt pRt) {
            var _rp = new SetCashTransferDtlRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetCashTransferDtl(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingByCashTransferRp GetBookingByCashTransfer(GetBookingByCashTransferRt pRt) {
            var _rp = new GetBookingByCashTransferRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingByCashTransfer(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetCashTransferCageDtlRp GetCashTransferCageDtl(GetCashTransferCageDtlRt pRt) {
            var _rp = new GetCashTransferCageDtlRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCashTransferCageDtl(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetCashTransferInAgentLstRp GetCashTransferInAgentLst() {
            var _rp = new GetCashTransferInAgentLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCashTransferInAgentLst(ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetCashTransferLst_UserControlRp GetCashTransferLst_UserControl(GetCashTransferLst_UserControlRt pRt) {
            var _rp = new GetCashTransferLst_UserControlRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCashTransferLst_UserControl(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }


        public GetAgentChipsByCage_CRMRp GetAgentChipsByCage_CRM(GetAgentChipsByCage_CRMRt pRt) {
            var _rp = new GetAgentChipsByCage_CRMRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.GetAgentChipsByCage_CRM(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetCashTransferByBookingRp GetCashTransferByBooking(GetCashTransferByBookingRt pRt) {
            var _rp = new GetCashTransferByBookingRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCashTransferByBooking(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAgentHoldAmount_ByCurrCode_CRMRp GetAgentHoldAmount_ByCurrCode_CRM(GetAgentHoldAmount_ByCurrCode_CRMRt pRt) {
            var _rp = new GetAgentHoldAmount_ByCurrCode_CRMRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.GetAgentHoldAmount_ByCurrCode_CRM(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public string GetCashTransferRefNo() {
            var _msg = string.Empty;

            return this.Invoke(_info => _info.GetCashTransferRefNo(), ref _msg);
        }
        #endregion

        public GetTravelAgencyInvoiceRp GetTravelAgencyInvoice(GetTravelAgencyInvoiceRt pRt) {
            var _rp = new GetTravelAgencyInvoiceRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTravelAgencyInvoice(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetTravelAgencyInvoiceRp SetTravelAgencyInvoice(SetTravelAgencyInvoiceRt pRt, ActionType pType) {
            var _rp = new SetTravelAgencyInvoiceRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _travelAgencyRid = 0;

            _rp.wLst = this.Invoke(_info => _info.SetTravelAgencyInvoice(pRt, pType, ref _travelAgencyRid, ref _errCode, ref _msg), ref _msg);
            _rp.wTravelAgencyRid = _travelAgencyRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetTravelAgencyListRp GetTravelAgencyList(GetTravelAgencyListRt pRt) {
            var _rp = new GetTravelAgencyListRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetTravelAgencyList(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetAirportListForBookingRp GetAirportListForBooking(GetAirportListForBookingRt pRt) {
            var _rp = new GetAirportListForBookingRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetAirportListForBooking(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetHotelListRp GetHotelList(GetHotelListRt pRt) {
            var _rp = new GetHotelListRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetHotelList(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        #region Cash Transfer Refund


        public GetCashTransferRefundLstRp GetCashTransferRefundLst(GetCashTransferRefundLstRt pRt) {
            var _rp = new GetCashTransferRefundLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCashTransferRefundLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetCashTransferRefund_RefNoRp GetCashTransferRefund_RefNo(GetCashTransferRefund_RefNoRt pRt) {
            var _rp = new GetCashTransferRefund_RefNoRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetCashTransferRefund_RefNo(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public SetCashTransferRefundRp SetCashTransferRefund(SetCashTransferRefundRt pRt) {
            var _rp = new SetCashTransferRefundRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetCashTransferRefund(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public SetCashTransferRefundExchangeRp SetCashTransferRefundExchange(SetCashTransferRefundExchangeRt pRt) {
            var _rp = new SetCashTransferRefundExchangeRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetCashTransferRefundExchange(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public SetProcessCashTransferRefundRp SetProcessCashTransferRefund(SetProcessCashTransferRefundRt pRt) {
            var _rp = new SetProcessCashTransferRefundRp();
            var _msg = string.Empty;
            int? _errCode = 0;

            _rp.wLst = this.Invoke(_info => _info.SetProcessCashTransferRefund(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        #endregion
        #region 高爾夫
        public ActionBookingGolfCourseRp ActionBookingGolfCourse(ActionBookingGolfCourseRt pRt, ActionType pType) {
            var _rp = new ActionBookingGolfCourseRp();
            var _msg = string.Empty;
            int? _errCode = 0;
            long? _bookingRid = pRt.pBookingResult.RowID;
            long? _golfBookingRid = pRt.pBookingGolfCourseResult.RowID;

            this.Invoke(_info => _info.ActionBookingGolfCourse(pRt, pType, ref _errCode, ref _msg, ref _bookingRid, ref _golfBookingRid), ref _msg);
            _rp.wBookingRid = _bookingRid.GetValueOrDefault(0);
            _rp.wGolfBookingRid = _golfBookingRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingGolfCourseLstRp GetBookingGolfCourseLst(GetBookingGolfCourseLstRt pRt) {
            var _rp = new GetBookingGolfCourseLstRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingGolfCourseLst(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }

        public GetBookingGolfCourseRp GetBookingGolfCourseByRequestRid(GetBookingGolfCourseRt pRt) {
            var _rp = new GetBookingGolfCourseRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingGolfCourseByRequestRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        public GetBookingGolfCourseByBookingRidRp GetBookingGolfCourseByBookingRid(GetBookingGolfCourseByBookingRidRt pRt) {
            var _rp = new GetBookingGolfCourseByBookingRidRp();
            var _msg = string.Empty;

            _rp.wLst = this.Invoke(_info => _info.GetBookingGolfCourseByBookingRid(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            return _rp;
        }
        #endregion
    }
}
