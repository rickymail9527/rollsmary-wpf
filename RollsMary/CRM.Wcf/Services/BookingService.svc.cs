using CRM.Data.Infos.Booking;
using CRM.Data.RequestModels.Booking;
using CRM.Wcf.Interfaces;
using CRM.Wcf.ResponseModels.Booking;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;
using System.ServiceModel;

namespace CRM.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "BookingService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select BookingService.svc or BookingService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class BookingService : IBookingService {

        #region Shop
        public GetShopRp GetShop(GetShopRt pRt) {
            GetShopRp _rp = new GetShopRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetShop(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public SetShopRp SetShop(SetShopRt pRt, ActionType type) {
            SetShopRp _rp = new SetShopRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetShop(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region ShowTicket

        public GetShowTicketBookingInfoRp GetShowTicketBooking(GetShowTicketBookingLstRt pRt) {
            GetShowTicketBookingInfoRp _rp = new GetShowTicketBookingInfoRp();

            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo(); ;
                _rp.wLst = _info.GetBookingShowTicket(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetShowTicketBookingLstRp GetShowTicketBookingLst(GetShowTicketBookingLstRt pRt) {
            GetShowTicketBookingLstRp _rp = new GetShowTicketBookingLstRp();

            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo(); ;
                _rp.wLst = _info.GetBookingShowTicketLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ActionBookingShowTicketRp ActionBookingShowTicket(ActionBookingShowTicketRt pRt, ActionType type) {
            ActionBookingShowTicketRp _rp = new ActionBookingShowTicketRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            long? wBookingShowRid = 0;
            long? wBookingRid = 0;
            try {
                BookingInfo _info = new BookingInfo(); ;
                //_rp.wLst = _info.ActionBookingAirTicket(pRt, type, pRt.pResult.pBookingAirResult.wBookingRid, ref _ErrCode, ref _msg).ToList();
                _rp.wLst = _info.ActionBookingShowTicket(pRt, type, pRt.pResult.pBookingShowTicketResult.wBookingRid, ref _ErrCode, ref _msg, ref wBookingRid, ref wBookingShowRid).ToList();
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.wBookingRid = wBookingRid != null ? Convert.ToInt64(wBookingRid) : 0;
                _rp.wBookingShowRid = wBookingShowRid != null ? Convert.ToInt64(wBookingShowRid) : 0;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetShowTicketPriceByBookingShowIdRp GetShowTicketPriceByBookingShowID(GetShowTicketPriceByBookingShowIdRt pRt) {
            GetShowTicketPriceByBookingShowIdRp _rp = new GetShowTicketPriceByBookingShowIdRp();

            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo(); ;
                _rp.wLst = _info.GetShowTicketPriceByBookingShowId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }




        #endregion

        #region Leading Service

        public ActionBookingLeadingRp ActionBookingLeading(ActionBookingLeadingRt pRt, ActionType type) {
            ActionBookingLeadingRp _rp = new ActionBookingLeadingRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            long? wBookingLeadingRid = 0;
            long? wBookingRid = 0;
            try {
                BookingInfo _info = new BookingInfo();
                wBookingRid = pRt.pBookingResult.RowID;
                wBookingLeadingRid = pRt.pBookingLeadingResult.RowID;
                _rp.wLst = _info.ActionBookingLeading(pRt, type, ref _ErrCode, ref _msg, ref wBookingRid, ref wBookingLeadingRid).ToList();
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.wBookingRid = wBookingRid != null ? Convert.ToInt64(wBookingRid) : 0;
                _rp.wBookingLeadingRid = wBookingLeadingRid != null ? Convert.ToInt64(wBookingLeadingRid) : 0;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetBookingLeadingLstRp GetBookingLeadingLst(GetBookingLeadingLstRt pRt) {
            GetBookingLeadingLstRp _rp = new GetBookingLeadingLstRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingLeadingLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBookingLeadingRp GetBookingLeading(GetBookingLeadingRt pRt) {
            GetBookingLeadingRp _rp = new GetBookingLeadingRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingLeading(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion

        #region Hotel

        #region HotelBookingRequest
        public GetHotelBookingRequestRp GetHotelBookingRequestDtl(GetHotelBookingRequestDtlRt pRt) {
            GetHotelBookingRequestRp _rp = new GetHotelBookingRequestRp();

            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetHotelBookingRequest(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetServiceCoutnerListByHotelRp GetServiceCoutnerListByHotel(GetServiceCoutnerListByHotelRt pRt) {
            GetServiceCoutnerListByHotelRp _rp = new GetServiceCoutnerListByHotelRp();

            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetServiceCoutnerListByHotel(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetHotelRequestDtlRp GetHotelRequestDtl(GetHotelRequestDtlRt pRt) {
            GetHotelRequestDtlRp _rp = new GetHotelRequestDtlRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetHotelRequestDtl(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetHotelRequestDtlLstRp GetHotelRequestDtlLst(GetHotelRequestDtlLstRt pRt) {
            var response = new GetHotelRequestDtlLstRp();
            string msg = string.Empty;
            try {
                var info = new BookingInfo();
                response.wLst = info.GetHotelRequestDtlLst(pRt, ref msg).ToList();
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }
            return response;
        }

        public GetHotelRequestPriorityHotelsRp GetHotelRequestPriorityHotels(GetHotelRequestPriorityHotelsRt pRt) {
            GetHotelRequestPriorityHotelsRp _rp = new GetHotelRequestPriorityHotelsRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetHotelRequestPriorityHotels(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetLockServiceCounterForHotelRequestRp GetLockServiceCounterForHotelRequest(GetLockServiceCounterForHotelRequestRt pRt) {
            GetLockServiceCounterForHotelRequestRp _rp = new GetLockServiceCounterForHotelRequestRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetLockServiceCounterForHotelRequest(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ActionHotelBookingRequestRp ActionHotelBookingRequest(ActionHotelBookingRequestRt pRt, ActionType type) {
            ActionHotelBookingRequestRp _rp = new ActionHotelBookingRequestRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.ActionHotelBookingRequest(pRt, type, ref _ErrCode, ref _msg).ToList();
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetHotelRequestRp SetHotelRequest(SetHotelRequestRt pRt, ActionType type) {
            SetHotelRequestRp _rp = new SetHotelRequestRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetHotelRequest(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetLockServiceCounterForHotelRequestRp SetLockServiceCounterForHotelRequest(SetLockServiceCounterForHotelRequestRt pRt, ActionType type) {
            SetLockServiceCounterForHotelRequestRp _rp = new SetLockServiceCounterForHotelRequestRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetLockServiceCounterForHotelRequest(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetHotelRequestDtlRp SetHotelRequestDtl(SetHotelRequestDtlRt pRt, ActionType type) {
            SetHotelRequestDtlRp _rp = new SetHotelRequestDtlRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetHotelRequestDtl(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region RoomBookingDetails
        public GetRoomBookingDetailsRp GetRoomBookingDetails(GetRoomBookingDetailsRt pRt) {
            GetRoomBookingDetailsRp _rp = new GetRoomBookingDetailsRp();

            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetRoomBookingDetails(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetHotelDailyCheckInRecordByRoombookingIdRp GetHotelDailyCheckInRecordByRoombookingId(GetHotelDailyCheckInRecordByRoombookingIdRt pRt) {
            GetHotelDailyCheckInRecordByRoombookingIdRp _rp = new GetHotelDailyCheckInRecordByRoombookingIdRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetHotelDailyCheckInRecordByRoombookingId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetChangeCheckInListByRoomBookingRIdRp GetChangeCheckInListByRoomBookingRId(GetChangeCheckInListByRoomBookingRIdRt pRt) {
            GetChangeCheckInListByRoomBookingRIdRp _rp = new GetChangeCheckInListByRoomBookingRIdRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetHotelChangeCheckInListByRoomBookingRId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetHotelChangeCheckInListRp GetHotelChangeCheckInList(GetHotelChangeCheckInListRt pRt) {
            GetHotelChangeCheckInListRp _rp = new GetHotelChangeCheckInListRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetHotelChangeCheckInList(pRt, ref _msg).ToList();
                if (_rp.wLst.Count > 0)
                    _rp.wRecordCount = _rp.wLst.FirstOrDefault().wRecordCount.GetValueOrDefault();
                else
                    _rp.wRecordCount = 0;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRoomPricingDetailsByRoomIdAllotmentIdRp GetRoomPricingDetailsByRoomIdAllotmentId(GetRoomPricingDetailsByRoomIdAllotmentIdRt pRt) {
            GetRoomPricingDetailsByRoomIdAllotmentIdRp _rp = new GetRoomPricingDetailsByRoomIdAllotmentIdRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetRoomPricingDetailsByRoomIdAllotmentId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAssignedRoomBookingDetailsRp GetAssignedRoomBookingDetails(GetAssignedRoomBookingDetailsRt pRt) {
            GetAssignedRoomBookingDetailsRp _rp = new GetAssignedRoomBookingDetailsRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAssignedRoomBookingDetails(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ActionRoomBookingDetailsRp ActionRoomBookingDetails(ActionRoomBookingDetailsRt pRt, ActionType type) {
            ActionRoomBookingDetailsRp _rp = new ActionRoomBookingDetailsRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                long? roomBookingRid = 0;
                long? bookingRid = 0;
                int? seqNo = 0;

                _rp.wLst = _info.ActionRoomBookingDetails(pRt, pRt.pSetRoomBookingDetailsResult.RowID, type, ref _ErrCode, ref _msg, ref roomBookingRid, ref bookingRid, ref seqNo).ToList();
                _rp.RoomBookingRid = roomBookingRid;
                _rp.BookingRid = bookingRid;
                _rp.seqNo = seqNo;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        public GetRoomBookingLstRp GetRoomBookingLst(GetRoomBookingLstRt pRt) {
            GetRoomBookingLstRp _rp = new GetRoomBookingLstRp();

            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetRoomBookingLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetRoomBookingLstByHotelRidRp GetRoomBookingLstByHotelRid(GetRoomBookingLstByHotelRidRt pRt) {
            GetRoomBookingLstByHotelRidRp _rp = new GetRoomBookingLstByHotelRidRp();

            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetRoomBookingLstByHotelRid(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public void CheckRoomKeyPasscode(ref string pKeyPasscode) {
            try {
                BookingInfo _info = new BookingInfo();
                _info.CheckRoomKeyPasscode(ref pKeyPasscode);
            } catch (Exception _ex) {
            }
        }
        #endregion

        #region Hotel/Room Allotment Daily Record

        public GetRoomAllotmentDailyRecordRp GetRoomAllotmentDailyRecord(GetRoomAllotmentDailyRecordRt pRt) {
            GetRoomAllotmentDailyRecordRp _rp = new GetRoomAllotmentDailyRecordRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetRoomAllotmentDailyRecord(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetHotelAllotmentDailyRecordRp GetHotelAllotmentDailyRecord(GetHotelAllotmentDailyRecordRt pRt) {
            GetHotelAllotmentDailyRecordRp _rp = new GetHotelAllotmentDailyRecordRp();

            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetHotelAllotmentDailyRecord(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetRoomAllotmentDailyRecordRp SetRoomAllotmentDailyRecord(SetRoomAllotmentDailyRecordRt pRt, ActionType type) {
            SetRoomAllotmentDailyRecordRp _rp = new SetRoomAllotmentDailyRecordRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetRoomAllotmentDailyRecord(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region Hotel Booking

        public GetAssignedHotelBookingDetailsRp GetAssignedHotelBookingDetails(GetAssignedHotelBookingDetailsRt pRt) {
            GetAssignedHotelBookingDetailsRp _rp = new GetAssignedHotelBookingDetailsRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAssignedHotelBookingDetails(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBookingHotelRp GetBookingHotel(GetBookingHotelRt pRt) {
            GetBookingHotelRp _rp = new GetBookingHotelRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingHotel(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBookingHotelLstRp GetBookingHotelLst(GetBookingHotelLstRt pRt) {
            GetBookingHotelLstRp _rp = new GetBookingHotelLstRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingHotelLst(pRt, ref _msg).ToList();
                if (_rp != null && _rp.wLst.Count > 0)
                    _rp.wRecordCount = _rp.wLst.FirstOrDefault().wRecordCount;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ActionBookingHotelRp ActionBookingHotel(ActionBookingHotelRt pRt, ActionType type) {
            ActionBookingHotelRp _rp = new ActionBookingHotelRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            long? bookingId = 0;
            try {
                if (type.Equals(ActionType.UPDATE)) {
                    bookingId = pRt.pBookingHotelResult.RowID;
                }
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.ActionBookingHotel(pRt, type, ref _ErrCode, ref _msg, ref bookingId).ToList();
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.pHotelBookingRId = bookingId;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetHotelBookingsByRequestRidRp GetHotelBookingsByRequestRid(GetHotelBookingsByRequestRidRt pRt) {
            GetHotelBookingsByRequestRidRp _rp = new GetHotelBookingsByRequestRidRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetHotelBookingsByRequestRid(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region HotelDailyCheckInRecords

        public GetHotelDailyCheckInRecordRp GetHotelDailyCheckInRecordList(GetHotelDailyCheckInRecordListRt pRt) {
            GetHotelDailyCheckInRecordRp _rp = new GetHotelDailyCheckInRecordRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetHotelDailyCheckInRecord(pRt, ref _msg).ToList();
                if (_rp != null && _rp.wLst.Count > 0)
                    _rp.wRecordCount = _rp.wLst.FirstOrDefault().wRecordCount.GetValueOrDefault();
                else
                    _rp.wRecordCount = 0;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetHotelDailyCheckInRecordRp SetHotelDailyCheckInRecord(SetHotelDailyCheckInRecordRt pRt, ActionType type) {
            SetHotelDailyCheckInRecordRp _rp = new SetHotelDailyCheckInRecordRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetHotelDailyCheckInRecord(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion

        #region Hotel Change Check In
        public GetHotelChangeRp GetHotelChange(GetHotelChangeRt pRt) {
            GetHotelChangeRp response = new GetHotelChangeRp();
            try {
                string msg = null;
                var info = new BookingInfo();
                response.wLst = info.GetHotelChange(pRt, ref msg);
                response.wRecordCount = response.wLst?.Count;
                response.msg = msg;
            } catch (Exception e) {
                response.msg = e.Message ?? "";
                response.wLst = null;
            }

            return response;
        }

        public GetHotelChangeByBookingRoomIdRp GetHotelChangeByBookingRoomId(GetHotelChangeByBookingRoomIdRt pRt) {
            GetHotelChangeByBookingRoomIdRp _rp = new GetHotelChangeByBookingRoomIdRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetHotelChangeDateCheckInByBookingRoomId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ActionHotelChangeCheckInRp ActionHotelChangeCheckIn(ActionHotelChangeCheckInRt pRt) {
            ActionHotelChangeCheckInRp _rp = new ActionHotelChangeCheckInRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                long? pRoomBookingRid = -1;
                var result = _info.ActionHotelChangeCheckIn(pRt, ref _ErrCode, ref _msg, ref pRoomBookingRid);
                _rp.ActionHotelChangeCheckInResult = result;
                _rp.RoomBookingRid = pRoomBookingRid;
                _rp.HotelChangeRid = result?.RowId;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        #endregion

        public GetHotelListRp GetHotelList(GetHotelListRt pRt) {
            GetHotelListRp _rp = new GetHotelListRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetHotelList(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBookingHotelByBookingRidRp GetBookingHotelByBookingRid(GetBookingHotelByBookingRidRt pRt) {
            var response = new GetBookingHotelByBookingRidRp();
            string _msg = String.Empty;
            try {
                var info = new BookingInfo();
                response.wLst = info.GetBookingHotelByBookingRid(pRt, ref _msg).ToList();
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                response.msg = (_ex.Message ?? "") + (_msg ?? "");
                response.wLst = null;
            }
            return response;
        }

        #endregion

        #region 訊息及訂務管理      
        public SetAgentSMSRp SetAgentSMS(SetAgentSMSRt pRt, ActionType type) {
            SetAgentSMSRp _rp = new SetAgentSMSRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetAgentSMS(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region 消費類型管理 & 消費副類型管理       
        public SetExpenseRp SetExpense(SetExpenseRt pRt, ActionType type) {
            SetExpenseRp _rp = new SetExpenseRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetExpense(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetExpenseDtlRp SetExpenseDtl(SetExpenseDtlRt pRt, ActionType type) {
            SetExpenseDtlRp _rp = new SetExpenseDtlRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetExpenseDtl(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region 送禮/特批類型 & 副類型管理

        public SetGiftRp SetGift(SetGiftRt pRt, ActionType type) {
            SetGiftRp _rp = new SetGiftRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetGift(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetGiftDtlRp SetGiftDtl(SetGiftDtlRt pRt, ActionType type) {
            SetGiftDtlRp _rp = new SetGiftDtlRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetGiftDtl(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIsExistsByRowIDRp GetIsExistsByRowID(GetIsExistsByRowIDRt pRt) {
            GetIsExistsByRowIDRp _rp = new GetIsExistsByRowIDRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetIsExistsByRowID(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region 取票地點管理
        public SetPickUpPlaceRp SetPickUpPlace(SetPickUpPlaceRt pRt, ActionType type) {
            SetPickUpPlaceRp _rp = new SetPickUpPlaceRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetPickUpPlace(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion
        #region 船票航線地點管理
        public SetPierRp SetPier(SetPierRt pRt, ActionType type) {
            SetPierRp _rp = new SetPierRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetPier(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region 船票航線管理

        public SetTransportRp SetTransport(SetTransportRt pRt, ActionType type) {
            SetTransportRp _rp = new SetTransportRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetTransport(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region 船票紀錄

        public SetTicket_GenerateRp SetTicket_Generate(SetTicket_GenerateRt pRt, ActionType type) {
            SetTicket_GenerateRp _rp = new SetTicket_GenerateRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetTicket_Generate(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public SetTicketRp SetTicket(SetTicketRt pRt, ActionType type) {
            SetTicketRp _rp = new SetTicketRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetTicket(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region 旅行社管理
        public SetTravelAgencyRp SetTravelAgency(SetTravelAgencyRt pRt, ActionType type) {
            SetTravelAgencyRp _rp = new SetTravelAgencyRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetTravelAgency(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTravelAgencyInvoiceRp GetTravelAgencyInvoice(GetTravelAgencyInvoiceRt pRt) {
            GetTravelAgencyInvoiceRp _rp = new GetTravelAgencyInvoiceRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetTravelAgencyInvoice(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region AllotmentofFerryRecord
        public GetAllotmentsofFerryRecordRp GetAllotmentsofFerryRecord(GetAllotmentsofFerryRecordRt pRt) {
            GetAllotmentsofFerryRecordRp _rp = new GetAllotmentsofFerryRecordRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAllotmentsofFerryRecord(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetAllotmentsofFerryRecordRp SetAllotmentsofFerryRecord(SetAllotmentsofFerryRecordRt pRt, ActionType type) {
            SetAllotmentsofFerryRecordRp _rp = new SetAllotmentsofFerryRecordRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetAllotmentsofFerryRecord(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region BookingFerry
        public GetBookingFerryRp GetBookingFerry(GetBookingFerryRt pRt) {
            GetBookingFerryRp _rp = new GetBookingFerryRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingFerry(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBookingFerryLstRp GetBookingFerryLst(GetBookingFerryRt pRt) {
            GetBookingFerryLstRp _rp = new GetBookingFerryLstRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingFerryLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetBookingFerryTicketsAllotmentLstRp GetBookingFerryTicketsAllotmentLst(GetBookingFerryTicketsAllotmentLstRt pRt) {
            GetBookingFerryTicketsAllotmentLstRp _rp = new GetBookingFerryTicketsAllotmentLstRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingFerryTicketsAllotmentLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ActionBookingFerryRp ActionBookingFerry(ActionBookingFerryRt pRt, ActionType type) {
            ActionBookingFerryRp _rp = new ActionBookingFerryRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                long? pBookingRid = 0;
                if (pRt != null && pRt.pBookingFerryResult != null) {
                    pBookingRid = pRt.pBookingFerryResult.wBookingRid;
                }
                _rp.wLst = _info.ActionBookingFerry(pRt, type, ref _ErrCode, ref _msg, ref pBookingRid);
                _rp.wBookingId = pBookingRid.HasValue ? pBookingRid.Value : 0;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public long? GetMaxRecieptNoFerry() {

            long? _retCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _retCode = _info.GetMaxRecieptNoFerry();

            } catch (Exception) {
                return -1;
            }
            return _retCode;
        }
        #endregion

        #region AllotmentTicket

        public GetAllotmentTicketRp GetAllotmentTicket(GetAllotmentTicketRt pRt) {
            GetAllotmentTicketRp _rp = new GetAllotmentTicketRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAllotmentTicket(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetAllotmentTicketRp SetAllotmentTicket(SetAllotmentTicketRt pRt, ActionType type) {
            SetAllotmentTicketRp _rp = new SetAllotmentTicketRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetAllotmentTicket(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region Booking

        public GetBookingRp GetBooking(GetBookingRt pRt) {
            GetBookingRp _rp = new GetBookingRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBooking(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetBookingRp SetBooking(SetBookingRt pRt, ActionType type) {
            SetBookingRp _rp = new SetBookingRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetBooking(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region Voucher

        public GeteVoucherRp GeteVoucher(GeteVoucherRt pRt) {
            GeteVoucherRp _rp = new GeteVoucherRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GeteVoucher(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SeteVoucherRp SeteVoucher(SeteVoucherRt pRt, ActionType type) {
            SeteVoucherRp _rp = new SeteVoucherRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SeteVoucher(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region TicketCollection

        public GetTicketCollectionRp GetTicketCollection(GetTicketCollectionRt pRt) {
            GetTicketCollectionRp _rp = new GetTicketCollectionRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetTicketCollection(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        #endregion

        #region TicketPricingRecord
        public GetTicketPricingRp GetTicketPricing(GetTicketPricingRt pRt) {
            GetTicketPricingRp _rp = new GetTicketPricingRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetTicketPricing(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTicketPricingRp SetTicketPricing(SetTicketPricingRt pRt, ActionType type) {
            SetTicketPricingRp _rp = new SetTicketPricingRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                Int64? rowId = 0;
                if (pRt != null && pRt.pLst != null && pRt.pLst[0] != null) {
                    rowId = pRt.pLst[0].RowID;
                }
                _rp.wLst = _info.SetTicketPricing(pRt, type, ref _ErrCode, ref _msg, ref rowId);

                _rp.RowId = rowId;
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetUnitPriceAndCostByRowIdRp SetUnitPriceAndCostByRowId(SetUnitPriceAndCostByRowIdRt pRt, ActionType type) {
            SetUnitPriceAndCostByRowIdRp _rp = new SetUnitPriceAndCostByRowIdRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetUnitPriceAndCostByRowId(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        #endregion

        #region GetUpdateFerryHelicopterTicketsCost
        public GetUpdateFerryHelicopterTicketsCostRp GetUpdateFerryHelicopterTicketsCost(GetUpdateFerryHelicopterTicketsCostRt pRt) {
            GetUpdateFerryHelicopterTicketsCostRp _rp = new GetUpdateFerryHelicopterTicketsCostRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetUpdateFerryHelicopterTicketsCost(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public SetUpdateFerryHelicopterTicketsCostRp SetUpdateFerryHelicopterTicketsCost(SetUpdateFerryHelicopterTicketsCostRt pRt, ActionType type) {
            SetUpdateFerryHelicopterTicketsCostRp _rp = new SetUpdateFerryHelicopterTicketsCostRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetUpdateFerryHelicopterTicketsCost(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region RouteWithAvailbleTickets
        public GetRouteWithAvailbleTicketsRp GetRouteWithAvailbleTickets(GetRouteWithAvailbleTicketsRt pRt) {
            GetRouteWithAvailbleTicketsRp _rp = new GetRouteWithAvailbleTicketsRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetRouteWithAvailbleTickets(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region BookingHeli
        public GetBookingHeliRp GetBookingHeli(GetBookingHeliRt pRt) {
            GetBookingHeliRp _rp = new GetBookingHeliRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingHeli(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        /// <summary>
        /// Get the list Helicopter records
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns>GetBookingHeliLstRp</returns>
        public GetBookingHeliLstRp GetBookingHeliLst(GetBookingHeliRt pRt) {
            GetBookingHeliLstRp _rp = new GetBookingHeliLstRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingHeliLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ActionBookingHeliRp ActionBookingHeli(ActionBookingHeliRt pRt, ref long? pBookingId, ActionType type) {
            ActionBookingHeliRp _rp = new ActionBookingHeliRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.ActionBookingHeli(pRt, type, ref pBookingId, ref _ErrCode, ref _msg);
                if (pBookingId != null) {
                    _rp.wBookingId = (long)pBookingId;
                }
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetPriceCostAndHandlingFeeRp GetPriceCostAndHandlingFee(GetPriceCostAndHandlingFeeRt pRt) {
            GetPriceCostAndHandlingFeeRp _rp = new GetPriceCostAndHandlingFeeRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetPriceCostAndHandlingFee(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region BookingPrivatePlane
        /// <summary>
        /// Get private plane detail.
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetBookingPrivatePlaneRp GetBookingPrivatePlane(GetBookingPrivatePlaneRt pRt) {
            GetBookingPrivatePlaneRp _rp = new GetBookingPrivatePlaneRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingPrivatePlane(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        /// <summary>
        /// Get privalte plane list.
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetBookingPrivatePlaneLstRp GetBookingPrivatePlaneLst(GetBookingPrivatePlaneRt pRt) {
            GetBookingPrivatePlaneLstRp _rp = new GetBookingPrivatePlaneLstRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingPrivatePlaneLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetBookingPrivatePlaneByBookingRIdRp GetBookingPrivatePlaneByBookingRId(GetBookingPrivatePlaneByBookingRIdRt pRt) {
            GetBookingPrivatePlaneByBookingRIdRp _rp = new GetBookingPrivatePlaneByBookingRIdRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingPrivatePlaneByBookingRId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPrivatePlaneRouteDtlLstRp GetPrivatePlaneRouteDtlLst(GetPrivatePlaneRouteDtlLstRt pRt) {
            GetPrivatePlaneRouteDtlLstRp _rp = new GetPrivatePlaneRouteDtlLstRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetPrivatePlaneRouteDtlLst(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBookingPrivatePlaneRp SetBookingPrivatePlane(GetBookingPrivatePlaneRt pRt, ActionType pType) {
            GetBookingPrivatePlaneRp _rp = new GetBookingPrivatePlaneRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetBookingPrivatePlane(pRt, pType, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public ActionBookingPrivatePlaneRp ActionBookingPrivatePlane(ActionBookingPrivatePlaneRt pRt, long pBookingId, ActionType type) {
            ActionBookingPrivatePlaneRp _rp = new ActionBookingPrivatePlaneRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            long? pBookingRid = 0;
            long? pBookingPrivatePlaneRid = 0;
            try {
                BookingInfo _info = new BookingInfo();
                var result = _info.ActionBookingPrivatePlane(pRt, type, pBookingId, ref _ErrCode, ref _msg, ref pBookingRid, ref pBookingPrivatePlaneRid);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.pBookingRid = pBookingRid.HasValue ? Convert.ToInt64(pBookingRid) : 0;
                _rp.pBookingPrivatePlaneRid = pBookingPrivatePlaneRid.HasValue ? Convert.ToInt64(pBookingPrivatePlaneRid) : 0;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        #endregion

        #region Restaurant Booking

        public ActionBookingRestaurantRp ActionBookingRestaurant(ActionBookingRestaurantRt pRt, long pBookingId, ActionType pType) {
            ActionBookingRestaurantRp _rp = new ActionBookingRestaurantRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            long? pBookingRID = 0;
            long? pBookingRestaurantID = 0;
            string pRefNo = string.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.ActionBookingRestaurant(pRt, pType, pBookingId, ref _ErrCode, ref _msg, ref pBookingRID, ref pBookingRestaurantID, ref pRefNo);
                _rp.wBookingRId = pBookingRID.HasValue ? pBookingRID.Value : 0;
                _rp.wBookingRestaurantId = pBookingRestaurantID.HasValue ? pBookingRestaurantID.Value : 0;
                _rp.wRefNo = pRefNo;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetBookingRestaurantRp GetBookingRestaurant(GetBookingRestaurantRt pRt) {
            GetBookingRestaurantRp _rp = new GetBookingRestaurantRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingRestaurant(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBookingRestaurantLstRp GetBookingRestaurantLst(GetBookingRestaurantRt pRt) {
            GetBookingRestaurantLstRp _rp = new GetBookingRestaurantLstRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingRestaurantLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }



        #endregion

        #region Activity Log
        public GetActivityLogRp GetActivityLog(GetActivityLogRt pRt) {
            GetActivityLogRp _rp = new GetActivityLogRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetActivityLog(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region Travel Package

        /// <summary>
        ///Get travel package detail.
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetBookingTravelPackageRp GetBookingTravelPackage(GetBookingTravelPackageRt pRt) {
            GetBookingTravelPackageRp _rp = new GetBookingTravelPackageRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingTravelPackage(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        /// <summary>
        /// Get travel package list.
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetBookingTravelPackageLstRp GetBookingTravelPackageLst(GetBookingTravelPackageRt pRt) {
            GetBookingTravelPackageLstRp _rp = new GetBookingTravelPackageLstRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingTravelPackageLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetFerryDetailsByPackageIdRp GetFerryDetailsByPackageId(GetFerryDetailsByPackageIdRt pRt) {
            GetFerryDetailsByPackageIdRp _rp = new GetFerryDetailsByPackageIdRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetFerryDetailsByPackageId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBookingTourDetailsByPackageIdRp GetBookingTourDetailsByPackageId(GetBookingTourDetailsByPackageIdRt pRt) {
            GetBookingTourDetailsByPackageIdRp _rp = new GetBookingTourDetailsByPackageIdRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingTourDetailsByPackageId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAirTicketDetailsByPackageIdRp GetAirTicketDetailsByPackageId(GetAirTicketDetailsByPackageIdRt pRt) {
            GetAirTicketDetailsByPackageIdRp _rp = new GetAirTicketDetailsByPackageIdRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAirTicketDetailsByPackageId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetHeliDetailsByPackageIdRp GetHeliDetailsByPackageId(GetHeliDetailsByPackageIdRt pRt) {
            GetHeliDetailsByPackageIdRp _rp = new GetHeliDetailsByPackageIdRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetHeliDetailsByPackageId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAddExpDetailsByPackageIdRp GetAddExpDetailsByPackageId(GetAddExpDetailsByPackageIdRt pRt) {
            GetAddExpDetailsByPackageIdRp _rp = new GetAddExpDetailsByPackageIdRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAddExpDetailsByPackageId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetShowTicketBookingDetailsByPkgIdRp GetShowTicketBookingDetailsByPkgId(GetShowTicketBookingDetailsByPkgIdRt pRt) {
            GetShowTicketBookingDetailsByPkgIdRp _rp = new GetShowTicketBookingDetailsByPkgIdRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetShowTicketBookingDetailsByPkgId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetHotelBookingRequestDetailsByPkgIdRp GetHotelBookingRequestDetailsByPkgId(GetHotelBookingRequestDetailsByPkgIdRt pRt) {
            GetHotelBookingRequestDetailsByPkgIdRp _rp = new GetHotelBookingRequestDetailsByPkgIdRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetHotelBookingRequestDetailsByPkgId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region Action Travel Package
        public ActionBookingTravelPackageRp ActionBookingTravelPackage(ActionBookingTravelPackageRt pRt, ActionType type) {
            ActionBookingTravelPackageRp _rp = new ActionBookingTravelPackageRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                long? bookingRid = 0, travelPackageRId = 0;
                bookingRid = pRt.pBookingTravelPackageResult.wBookingRid;
                travelPackageRId = pRt.pBookingTravelPackageResult.RowID;
                _rp.wLst = _info.ActionBookingTravelPackage(pRt, type, ref bookingRid, ref travelPackageRId, ref _ErrCode, ref _msg);
                _rp.wBookingRowID = bookingRid;
                _rp.wBookingRid = bookingRid;
                _rp.wTravelPackageRowID = travelPackageRId;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        #endregion

        #region Additional Expenses
        public GetAdditionalExpensesByRowIdRp GetAdditionalExpensesByRowId(GetAdditionalExpensesByRowIdRt pRt) {
            var response = new GetAdditionalExpensesByRowIdRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                response.wLst = info.GetAdditionalExpensesByRowId(pRt, out msg).ToList();
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = e.Message ?? "";
                response.wLst = null;
            }

            return response;
        }


        public GetAdditionalExpensesByBookingIdRp GetAdditionalExpensesByBookingId(GetAdditionalExpensesByBookingIdRt pRt) {
            GetAdditionalExpensesByBookingIdRp _rp = new GetAdditionalExpensesByBookingIdRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAdditionalExpensesByBookingId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        /// <summary>
        /// Get Addional Expense Detail.
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAdditionalExpenseRp GetAdditionalExpense(GetAdditionalExpenseRt pRt) {
            GetAdditionalExpenseRp _rp = new GetAdditionalExpenseRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAdditionalExpense(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        /// <summary>
        /// Get Addional Expense List.
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAdditionalExpenseLstRp GetAdditionalExpenseLst(GetAdditionalExpenseRt pRt) {
            GetAdditionalExpenseLstRp _rp = new GetAdditionalExpenseLstRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAdditionalExpenseLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public ActionBookingAdditionalExpensesRp ActionBookingAdditionalExpenses(ActionBookingAdditionalExpensesRt pRt, long pBookingId, ActionType type) {
            ActionBookingAdditionalExpensesRp _rp = new ActionBookingAdditionalExpensesRp();
            long? bookingId = pBookingId;
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.ActionBookingAdditionalExpenses(pRt, type, ref bookingId, ref _ErrCode, ref _msg).ToList();
                _rp.wBookingId = bookingId.HasValue ? bookingId.Value : 0;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        #endregion

        #region Room Additional Expenses

        public GetRoomExpensesByRoomBookingIdRp GetRoomExpensesByRoomBookingId(GetRoomExpensesByRoomBookingIdRt pRt) {
            GetRoomExpensesByRoomBookingIdRp _rp = new GetRoomExpensesByRoomBookingIdRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetRoomExpensesByRoomBookingId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region Get Agent/Auth List



        #endregion

        public GetAirportListForBookingRp GetAirportList(GetAirportListForBookingRt pRt) {
            GetAirportListForBookingRp _rp = new GetAirportListForBookingRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAirportListForBooking(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetTravelAgencyListRp GetTravelAgencyList(GetTravelAgencyListRt pRt) {
            GetTravelAgencyListRp _rp = new GetTravelAgencyListRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetTravelAgencyList(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #region Travel Agency Invoice

        public GetTravelInvoiceByBookingIdRp GetTravelInvoiceByBookingId(GetTravelInvoiceByBookingIdRt pRt) {
            GetTravelInvoiceByBookingIdRp _rp = new GetTravelInvoiceByBookingIdRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetTravelInvoiceByBookingId(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetTravelAgencyInvoiceRp SetTravelAgencyInvoice(SetTravelAgencyInvoiceRt pRt, ActionType type) {
            SetTravelAgencyInvoiceRp _rp = new SetTravelAgencyInvoiceRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            long? _TravelAgencyRid = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetTravelAgencyInvoice(pRt, type, ref _TravelAgencyRid, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.wTravelAgencyRid = _TravelAgencyRid.GetValueOrDefault();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion 

        #region Check in serive

        //public SetCheckInServiceRp SetCheckInService(SetCheckInServiceRt pRt, ActionType type) {
        //    SetCheckInServiceRp _rp = new SetCheckInServiceRp();
        //    string _msg = String.Empty;
        //    int? _ErrCode = 0;
        //    long? pCheckinServiceRid = 0;
        //    long pBookingDateRid = 0;
        //    try {
        //        BookingInfo _info = new BookingInfo();
        //        _rp.wLst = _info.SetCheckInService(pRt, type, pBookingDateRid, ref pCheckinServiceRid, ref _ErrCode, ref _msg).ToList();
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }
        //    return _rp;
        //}

        public ActionCheckInServiceRp ActionCheckInService(ActionCheckInServiceRt pRt, ActionType type, long pBookingId) {
            ActionCheckInServiceRp _rp = new ActionCheckInServiceRp();
            string _msg = String.Empty;
            long? pBookingRID = 0;
            long? pTicketCollRId = 0;
            long? pCheckinServiceRid = 0;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.ActionCheckInService(pRt, type, pRt.pGetCheckInServiceResult.wBookingRid, ref _ErrCode, ref _msg, ref pBookingRID, ref pTicketCollRId, ref pCheckinServiceRid);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.pBookingRID = pBookingRID;
                _rp.pTicketCollRId = pTicketCollRId;
                _rp.pCheckinServiceRid = pCheckinServiceRid;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public ActionPassengerDetailsRp ActionPassengerDetails(ActionPassengerDetailsRt pRt, ActionType type, long pBookingId) {
            ActionPassengerDetailsRp _rp = new ActionPassengerDetailsRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.ActionPassengerDetails(pRt, type, pBookingId, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        /// <summary>
        /// Get check in service detail.
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCheckInServiceRp GetCheckInService(GetCheckInServiceRt pRt) {
            GetCheckInServiceRp _rp = new GetCheckInServiceRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetCheckInService(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        /// <summary>
        /// Get check in service list.
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCheckInServiceLstRp GetCheckInServiceLst(GetCheckInServiceRt pRt) {
            GetCheckInServiceLstRp _rp = new GetCheckInServiceLstRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetCheckInServiceLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion

        #region Checkin Service - Private Plane PassengerInfo

        public GetCheckInPassengerDetailListRp GetCheckInPassengerDetailList(GetCheckInPassengerDetailListRt pRt) {
            GetCheckInPassengerDetailListRp _rp = new GetCheckInPassengerDetailListRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetCheckInPassengerDetailList(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion

        #region BookingVisa

        public ActionBookingVisaRp ActionBookingVisa(ActionBookingVisaRt pRt, long pBookingId, ActionType type) {
            ActionBookingVisaRp _rp = new ActionBookingVisaRp();
            string _msg = String.Empty;
            long? pBookingRID = 0;
            long? pVisaInfoRId = 0;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.ActionBookingVisa(pRt, type, pBookingId, ref _ErrCode, ref _msg, ref pBookingRID, ref pVisaInfoRId);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.pBookingRID = pBookingRID;
                _rp.pVisaInfoRId = pVisaInfoRId;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetBookingVisaRp GetBookingVisa(GetBookingVisaRt pRt) {
            GetBookingVisaRp _rp = new GetBookingVisaRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingVisa(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBookingVisaLstRp GetBookingVisaLst(GetBookingVisaLstRt pRt) {
            GetBookingVisaLstRp _rp = new GetBookingVisaLstRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingVisaLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }




        #endregion

        public SetPassengerDetailsRp SetPassengerDetails(SetPassengerDetailsRt pRt, ActionType type) {
            SetPassengerDetailsRp _rp = new SetPassengerDetailsRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.pResult = _info.SetPassengerDetails(pRt, type, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        #region TourBooking
        public ActionBookingTourRp ActionBookingTour(ActionBookingTourRt pRt, ActionType type) {
            ActionBookingTourRp _rp = new ActionBookingTourRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                long? pBookingRid = pRt.pBookingResult.RowID;
                long? pBookingTourRid = pRt.pBookingTourResult.RowID;
                _rp.wLst = _info.ActionBookingTour(pRt, type, ref _ErrCode, ref _msg, ref pBookingRid, ref pBookingTourRid);
                _rp.wBookingRid = pBookingRid.HasValue ? pBookingRid.Value : 0;
                _rp.wBookingTourRid = pBookingTourRid.HasValue ? pBookingTourRid.Value : 0;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetBookingTourGuideLstRp GetBookingTourLst(GetBookingTourGuideLstRt pRt) {
            GetBookingTourGuideLstRp _rp = new GetBookingTourGuideLstRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingTourGuideLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBookingTourGuideRp GetBookingTour(GetBookingTourGuideRt pRt) {
            GetBookingTourGuideRp _rp = new GetBookingTourGuideRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingTour(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region PickUpBooking
        public ActionBookingPickUpRp ActionBookingPickUp(ActionBookingPickUpRt pRt, ActionType type) {
            ActionBookingPickUpRp _rp = new ActionBookingPickUpRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            long? pBookingRid = 0;
            long? pBookingPickUpRid = 0;
            try {
                BookingInfo _info = new BookingInfo();
                pBookingRid = pRt.pBookingResult.RowID;
                pBookingPickUpRid = pRt.pBookingPickUpResult.RowID;
                _rp.wLst = _info.ActionBookingPickUp(pRt, type, ref _ErrCode, ref _msg, ref pBookingRid, ref pBookingPickUpRid);
                _rp.wBookingRid = pBookingRid.HasValue ? pBookingRid.Value : 0;
                _rp.wBookingPickUpRid = pBookingPickUpRid.HasValue ? pBookingPickUpRid.Value : 0;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetBookingPickUpRp GetBookingPickUp(GetBookingPickUpRt pRt) {
            GetBookingPickUpRp _rp = new GetBookingPickUpRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingPickUp(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBookingPickUpLstRp GetBookingPickUpLst(GetBookingPickUpLstRt pRt) {
            GetBookingPickUpLstRp _rp = new GetBookingPickUpLstRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingPickUpLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region TicketCollection

        public GetVisaCollectionRp GetVisaCollection(GetVisaCollectionRt pRt) {
            GetVisaCollectionRp _rp = new GetVisaCollectionRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetVisaCollection(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetVisaCollectionRp SetVisaCollection(SetVisaCollectionRt pRt, ActionType type) {
            SetVisaCollectionRp _rp = new SetVisaCollectionRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetVisaCollection(pRt, type, ref _ErrCode, ref _msg, 0);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        #endregion

        #region PersonTravelDoc
        public GetPersonTravelDocListRp GetPersonTravelDocList(GetPersonTravelDocListRt pRt) {
            GetPersonTravelDocListRp _rp = new GetPersonTravelDocListRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetPersonTravelDocList(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType type) {
            SetPersonTravelDocRp _rp = new SetPersonTravelDocRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetPersonTravelDoc(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCasinoByPersonRp GetCasinoByPerson(GetCasinoByPersonRt rt) {
            GetCasinoByPersonRp _rp = new GetCasinoByPersonRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetCasinoByPerson(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Air Ticket Booking

        public GetAirTicketRouteLstRp GetAirTicketRouteLst(GetAirTicketRouteLstRt pRt) {
            GetAirTicketRouteLstRp _rp = new GetAirTicketRouteLstRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAirTicketRouteLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPassengerTravelDocsRp GetPassengerTravelDocs(GetPassengerTravelDocRt pRt) {
            GetPassengerTravelDocsRp _rp = new GetPassengerTravelDocsRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetPassengerTravelDocs(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPassengerDetailsByAirTicketNoRp GetPassengerDetailsByAirTicketNo(GetPassengerDetailsByAirTicketNoRt pRt) {
            GetPassengerDetailsByAirTicketNoRp _rp = new GetPassengerDetailsByAirTicketNoRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetPassengerDetailsByAirTicketNo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBookingAirTicketRp GetBookingAirTicket(GetBookingAirTicketRt pRt) {
            GetBookingAirTicketRp _rp = new GetBookingAirTicketRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingAirTicket(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBookingAirTicketLstRp GetBookingAirTicketLst(GetBookingAirTicketLstRt pRt) {
            GetBookingAirTicketLstRp _rp = new GetBookingAirTicketLstRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingAirTicketLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPassengerDuplicateValuesRp GetPassengerDuplicateValues(GetPassengerDuplicateValuesRt pRt) {
            GetPassengerDuplicateValuesRp _rp = new GetPassengerDuplicateValuesRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetPassengerDuplicateValues(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetAirTicketPassengerLstRp GetAirTicketPassengerLst(GetAirTicketPassengerLstRt pRt) {
            GetAirTicketPassengerLstRp _rp = new GetAirTicketPassengerLstRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAirTicketPassengerLst(pRt, ref _msg).ToList();
                if (_rp.wLst != null && _rp.wLst.Count > 0)
                    _rp.wRecordCount = _rp.wLst.FirstOrDefault().wRecordCount;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ActionBookingAirTicketRp ActionBookingAirTicket(ActionBookingAirTicketRt pRt, ActionType type) {
            ActionBookingAirTicketRp _rp = new ActionBookingAirTicketRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                long? pBookingRid = pRt.pBookingAirTicketResult.wBookingRid;
                _rp.wLst = _info.ActionBookingAirTicket(pRt, type, ref pBookingRid, ref _ErrCode, ref _msg).ToList();
                _rp.wBookingId = pBookingRid.HasValue ? pBookingRid.Value : 0;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        #endregion

        #region RoomAllotmentQuantityDtl
        public GetAllotmentHotelDtlRp GetAllotmentHotelDtl(GetAllotmentHotelDtlRt pRt) {
            GetAllotmentHotelDtlRp _rp = new GetAllotmentHotelDtlRp();

            string _msg = string.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAllotmentHotelDtl(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region AirTicket Details By OrderNo
        public GetAirTicketDetailsByOrderNoRp GetAirticketDetailsByOrderNo(GetAirTicketDetailsByOrderNoRt pRt) {
            GetAirTicketDetailsByOrderNoRp _rp = new GetAirTicketDetailsByOrderNoRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAirticketDetailsByOrderNo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        public GetPassengerDetailsByBookingIdRp GetPassengerDetailsId(GetPassengerDetailsByBookingIdRt pRt) {
            var reponse = new GetPassengerDetailsByBookingIdRp();
            string msg = String.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetPassengerDetailsByBookingId(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetRestaurantSettingsRp GetRestaurantSetting(GetRestaurantSettingsRt pRt) {
            var reponse = new GetRestaurantSettingsRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetRestaurantSettings(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetRestaurantSettingByNameRp GetRestaurantSettingByName(GetRestaurantSettingByNameRt pRt) {
            var reponse = new GetRestaurantSettingByNameRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetRestaurantSettingByName(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt) {
            var reponse = new GetAgentAuthList_ByAgentCodeInForPassengerRp();
            string msg = String.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetAgentAuthList_ByAgentCodeInForPassenger(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }
        public GetMUsr_ByIdRp GetMUsr_ById(GetMUsr_ByIdRt pRt) {
            var reponse = new GetMUsr_ByIdRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetMUsr_ById(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetPersonRp GetPerson(GetPersonRt pRt) {
            var reponse = new GetPersonRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetPerson(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }
        public GetPersonAuthRp GetPersonAuth(GetPersonAuthRt pRt) {
            var reponse = new GetPersonAuthRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetPersonAuth(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }
        public GetPersonListRp GetPersonList() {
            var reponse = new GetPersonListRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetPersonList(ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetHotelRp GetHotel(GetHotelRt pRt) {
            var reponse = new GetHotelRp();
            string msg = String.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetHotel(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetHotelRoomRp GetHotelRoom(GetHotelRoomRt pRt) {
            var reponse = new GetHotelRoomRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetHotelRoom(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetRoomAllotmentRp GetRoomAllotment(GetRoomAllotmentRt pRt) {
            var reponse = new GetRoomAllotmentRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetRoomAllotment(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }
        public GetRoomAllotmentNoServiceCounterRp GetRoomAllotmentNoServiceCounter(GetRoomAllotmentRt pRt) {
            var reponse = new GetRoomAllotmentNoServiceCounterRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetRoomAllotmentNoServiceCounter(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public CRM_GetAgentAuthList_ByAgentCodeRp CRM_GetAgentAuthList_ByAgentCode(CRM_GetAgentAuthList_ByAgentCodeRt pRt) {
            var reponse = new CRM_GetAgentAuthList_ByAgentCodeRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.CRM_GetAgentAuthList_ByAgentCode(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt pRt) {
            var reponse = new GetTicketCollectionPointRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetTicketCollectionPoint(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }
        public GetRouteRp GetRoute(GetRouteRt pRt) {
            var reponse = new GetRouteRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetRoute(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetExpenseTypeRp GetExpenseType(GetExpenseTypeRt pRt) {
            var reponse = new GetExpenseTypeRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetExpenseType(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetExpenseSubtypeRp GetExpenseSubtype(GetExpenseSubtypeRt pRt) {
            var reponse = new GetExpenseSubtypeRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetExpenseSubtype(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetVoucherRp GetVoucher(GetVoucherRt pRt) {
            var reponse = new GetVoucherRp();
            string msg = String.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetVoucher(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetShowRp GetShow(GetShowRt pRt) {
            var reponse = new GetShowRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetShow(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetPassengerDetailListByTypeRp GetPassengerDetailListByType(GetPassengerDetailListByTypeRt pRt) {
            var reponse = new GetPassengerDetailListByTypeRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetPassengerDetailListByType(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pRt) {
            var reponse = new GetDocumentByRowIDRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetDocumentByRowID(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public SetDocumentRp SetDocument(SetDocumentRt pRt) {
            var reponse = new SetDocumentRp();
            string msg = string.Empty;
            int? errCode = 0;
            try {
                var info = new BookingInfo();
                reponse.wLst = info.SetDocument(pRt, ref errCode, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.ErrCode = errCode;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetServiceCounterRp GetServiceCounter(GetServiceCounterRt pRt, string pwLangCd) {
            GetServiceCounterRp _rp = new GetServiceCounterRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetServiceCounter(pRt, pwLangCd, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAssignedRoomTaskSheetLstRp GetAssignedRoomTaskSheetLst(GetAssignedRoomTaskSheetLstRt pRt) {
            GetAssignedRoomTaskSheetLstRp _rp = new GetAssignedRoomTaskSheetLstRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAssignedRoomTaskSheetLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetHotelCheckInLstByHotelChangeRidRp GetHotelCheckInLstByHotelChangeRid(GetHotelCheckInLstByHotelChangeRidRt pRt) {
            var response = new GetHotelCheckInLstByHotelChangeRidRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                response.wLst = info.GetHotelCheckInLstByHotelChangeRid(pRt, ref msg);
                response.wRecordCount = response.wLst?.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        #region Check  is RoomNumber existing 
        public GetRoomNoRp CheckRoomNo(GetRoomNoRt pRt) {
            var response = new GetRoomNoRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                response.wLst = info.CheckRoomNo(pRt, ref msg);
                response.wRecordCount = response.wLst?.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }
        #endregion

        #region Cash Transfer
        public GetCashTransferRp GetCashTransfer(GetCashTransferRt pRt) {
            GetCashTransferRp _rp = new GetCashTransferRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetCashTransfer(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCashTransferLstRp GetCashTransferLst(GetCashTransferLstRt pRt) {
            GetCashTransferLstRp _rp = new GetCashTransferLstRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetCashTransferLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCashTransferRp SetCashTransfer(SetCashTransferRt pRt) {
            SetCashTransferRp _rp = new SetCashTransferRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetCashTransfer(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.msg = _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCashTransferDtlRp GetCashTransferDtl(GetCashTransferDtlRt pRt) {
            GetCashTransferDtlRp _rp = new GetCashTransferDtlRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetCashTransferDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCashTransferDtlLstRp GetCashTransferDtlLst(GetCashTransferDtlLstRt pRt) {
            GetCashTransferDtlLstRp _rp = new GetCashTransferDtlLstRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetCashTransferDtlLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCashTransferDtlRp SetCashTransferDtl(SetCashTransferDtlRt pRt) {
            SetCashTransferDtlRp _rp = new SetCashTransferDtlRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.SetCashTransferDtl(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.msg = _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBookingByCashTransferRp GetBookingByCashTransfer(GetBookingByCashTransferRt pRt) {
            GetBookingByCashTransferRp _rp = new GetBookingByCashTransferRp();
            string _msg = string.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetBookingByCashTransfer(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ActionCashTransferRp ActionCashTransfer(ActionCashTransferRt pRt) {
            ActionCashTransferRp _rp = new ActionCashTransferRp();
            string _msg = String.Empty;
            int? _errCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                long? pCashTransferRid = 0;
                _rp.wLst = _info.ActionCashTransfer(pRt, ref pCashTransferRid, ref _errCode, ref _msg);
                _rp.wCashTransferRid = pCashTransferRid.HasValue ? pCashTransferRid.Value : 0;
                _rp.ErrCode = _errCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        public GetAgentChipsByCage_CRMRp GetAgentChipsByCage_CRM(GetAgentChipsByCage_CRMRt pRt) {
            GetAgentChipsByCage_CRMRp _rp = new GetAgentChipsByCage_CRMRp();
            string _msg = String.Empty;
            int? _errCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAgentChipsByCage_CRM(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        public GetAgentHoldAmount_ByCurrCode_CRMRp GetAgentHoldAmount_ByCurrCode_CRM(GetAgentHoldAmount_ByCurrCode_CRMRt pRt) {
            GetAgentHoldAmount_ByCurrCode_CRMRp _rp = new GetAgentHoldAmount_ByCurrCode_CRMRp();
            string _msg = String.Empty;
            int? _errCode = 0;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAgentHoldAmount_ByCurrCode_CRM(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetCashTransferLst_UserControlRp GetCashTransferLst_UserControl(GetCashTransferLst_UserControlRt pRt) {
            GetCashTransferLst_UserControlRp _rp = new GetCashTransferLst_UserControlRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetCashTransferLst_UserControl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCashTransferByBookingRp GetCashTransferByBooking(GetCashTransferByBookingRt pRt) {
            GetCashTransferByBookingRp _rp = new GetCashTransferByBookingRp();
            string _msg = string.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetCashTransferByBooking(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCashTransferCageDtlRp GetCashTransferCageDtl(GetCashTransferCageDtlRt pRt) {
            GetCashTransferCageDtlRp _rp = new GetCashTransferCageDtlRp();
            string _msg = string.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetCashTransferCageDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCashTransferInAgentLstRp GetCashTransferInAgentLst() {
            GetCashTransferInAgentLstRp _rp = new GetCashTransferInAgentLstRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetCashTransferInAgentLst(ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion Cash Transfer

        #region TravelPackageTypeLst
        public GetTravelPackageTypeLstRp GetTravelPackageTypeLst(GetTravelPackageTypeLstRt pRt) {
            var reponse = new GetTravelPackageTypeLstRp();
            string msg = string.Empty;

            try {
                var info = new BookingInfo();
                reponse.wLst = info.GetTravelPackageTypeLst(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }
        #endregion

        #region Spa

        public GetSpaListRp GetSpaList(GetSpaListRt pRt) {
            GetSpaListRp _rp = new GetSpaListRp();
            string _msg = String.Empty;
            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetSpaList(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion

        #region 部門酒店訂房管理
        public GetDeptRoomRequestHotelLstRp GetDeptRoomRequestHotelLst(GetDeptRoomRequestHotelLstRt pRt) {
            var _rp = new GetDeptRoomRequestHotelLstRp();
            string _msg = string.Empty;

            try {
                var _info = new BookingInfo();
                _rp.wLst = _info.GetDeptRoomRequestHotelLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = (e.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDeptRoomRequestSummaryLstRp GetDeptRoomRequestSummaryLst(GetDeptRoomRequestSummaryLstRt pRt) {
            GetDeptRoomRequestSummaryLstRp _rp = new GetDeptRoomRequestSummaryLstRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetDeptRoomRequestSummaryLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetDeptRequsetRoomRp SetDeptRequsetRoom(SetDeptRequsetRoomRt pRt) {
            var reponse = new SetDeptRequsetRoomRp();
            string msg = string.Empty;
            int? errCode = 0;
            try {
                var info = new BookingInfo();
                reponse.wLst = info.SetDeptRequsetRoom(pRt, ref errCode, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.ErrCode = errCode;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public SetDeptResponseRoomRp SetDeptResponseRoom(SetDeptResponseRoomRt pRt) {
            var reponse = new SetDeptResponseRoomRp();
            string msg = string.Empty;
            int? errCode = 0;
            try {
                var info = new BookingInfo();
                reponse.wLst = info.SetDeptResponseRoom(pRt, ref errCode, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.ErrCode = errCode;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetDeptRequestRoomLstRp GetDeptRequestRoomLst(GetDeptRequestRoomLstRt pRt) {
            var _rp = new GetDeptRequestRoomLstRp();

            try {
                var _msg = String.Empty;
                var _info = new BookingInfo();
                _rp.wLst = _info.GetDeptRequestRoomLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = e.Message;
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDeptResponseRoomLstRp GetDeptResponseRoomLst(GetDeptResponseRoomLstRt pRt) {
            GetDeptResponseRoomLstRp _rp = new GetDeptResponseRoomLstRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetDeptResponseRoomLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollingAndWinLossForThreeMonthRp GetRollingAndWinLossForThreeMonth(GetRollingAndWinLossForThreeMonthRt pRt) {
            GetRollingAndWinLossForThreeMonthRp _rp = new GetRollingAndWinLossForThreeMonthRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetRollingAndWinLossForThreeMonth(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDeptRoomCalendarSummaryRp GetDeptRoomCalendarSummary(GetDeptRoomCalendarSummaryRt pRt) {
            GetDeptRoomCalendarSummaryRp _rp = new GetDeptRoomCalendarSummaryRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetDeptRoomCalendarSummary(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetEventCalendarSummaryRp GetEventCalendarSummary(GetEventCalendarSummaryRt pRt) {
            GetEventCalendarSummaryRp _rp = new GetEventCalendarSummaryRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetEventCalendarSummary(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentIdentityRp GetAgentIdentity(GetAgentIdentityRt pRt) {
            GetAgentIdentityRp _rp = new GetAgentIdentityRp();
            string _msg = String.Empty;

            try {
                BookingInfo _info = new BookingInfo();
                _rp.wLst = _info.GetAgentIdentity(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDeptRequestRoomByRowIdRp GetDeptRequestRoomByRowId(GetDeptRequestRoomByRowIdRt pRt) {
            var _rp = new GetDeptRequestRoomByRowIdRp();

            try {
                var _msg = String.Empty;
                var _info = new BookingInfo();
                _rp.wLst = _info.GetDeptRequestRoomByRowId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = _ex.Message ?? "";
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion
    }
}