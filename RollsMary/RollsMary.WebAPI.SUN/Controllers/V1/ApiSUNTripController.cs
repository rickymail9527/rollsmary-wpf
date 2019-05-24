using RollsMary.WebAPI.SUN.DataContext;
using RollsMary.WebAPI.SUN.Helper;
using RollsMary.WebAPI.SUN.Models.ApiSUNTrip;
using System;
using System.Configuration;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiSUNTRIPController : ApiController {
        public static string __cs_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        [HttpPost]
        public string GetVersion() {
            return "V1";
        }

        [HttpPost]
        public JsonResult<GetHotelListRp> GetHotelList() {
            var _rp = new GetHotelListRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                SUNTrip_GetHotelLstResult[] _lst = null;

                using (var _dc = new SUNTRIPDataContext(__cs_api)) {
                    _lst = _dc.SUNTrip_GetHotelLst('A').ToArray();
                }

                _rp.wHotelLst = _lst?.Select(item => new GetHotelListRp.HotelModel {
                    RowID = item.wHotelRid,
                    wRegion = item.wRegion,
                    wNeedDocumentPhoto = item.wNeedDocumentPhoto,
                    wHotelName = new GetHotelListRp.NameModel {
                        wCode = item.wHotelCode,
                        wCName = item.wHotelCName,
                        wEName = item.wHotelEName
                    },
                    wTakeKeyFrom = new GetHotelListRp.NameModel {
                        wCode = item.wTakeKeyFromCode,
                        wCName = item.wTakeKeyFromCName,
                        wEName = item.wTakeKeyFromEName
                    }
                }).ToArray();
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<GetSearchHotelListRp> GetSearchHotelList([FromBody]GetSearchHotelListRt pRt) {
            var _rp = new GetSearchHotelListRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                var _errMsg = string.Empty;
                var _errCode = default(int?);
                SUNTrip_GetSearchHotelLstResult[] _lst = null;

                using (var _dc = new SUNTRIPDataContext(__cs_api)) {
                    _lst = _dc.SUNTrip_GetSearchHotelLst(
                        pRt?.pRegion,
                        pRt?.pRoomCount,
                        pRt?.pAdultCount,
                        pRt?.pCheckInDate,
                        pRt?.pCheckOutDate,
                        ref _errCode,
                        ref _errMsg
                    ).ToArray();
                }

                _rp.wCode = _errCode.GetValueOrDefault();
                _rp.wMessage = _errMsg;
                _rp.wHotelLst = _lst?.Select(item => new GetSearchHotelListRp.HotelModel { wHotelRid = item.wHotelRid }).ToArray();
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<GetSearchRoomListRp> GetSearchRoomList([FromBody]GetSearchRoomListRt pRt) {
            var _rp = new GetSearchRoomListRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                var _errMsg = string.Empty;
                var _errCode = default(int?);
                SUNTrip_GetSearchRoomLstResult[] _lst = null;

                using (var _dc = new SUNTRIPDataContext(__cs_api)) {
                    _lst = _dc.SUNTrip_GetSearchRoomLst(
                        pRt?.pHotelRid,
                        pRt?.pRoomCount,
                        pRt?.pAdultCount,
                        pRt?.pCheckInDate,
                        pRt?.pCheckOutDate,
                        ref _errCode,
                        ref _errMsg
                    ).ToArray();
                }

                _rp.wCode = _errCode.GetValueOrDefault();
                _rp.wMessage = _errMsg;
                _rp.wHotelRoomLst = _lst?.GroupBy(item => new {
                    item.wHotelRid,
                    item.wHotelRoomRid,
                    item.wAllotmentGroupRid,
                    item.wBedTypeCode,
                    item.wBedTypeCName,
                    item.wBedTypeEName,
                    item.wCIntroduction,
                    item.wEIntroduction,
                    item.wCDescription,
                    item.wEDescription,
                    item.wCCondition,
                    item.wECondition,
                    item.wIsRefundable,
                    item.wCheckInDate,
                    item.wCheckOutDate,
                    item.wCurrCode,
                    item.wCanExtBedType,
                    item.wBreakfastType,
                }).Select(group => new GetSearchRoomListRp.RoomModel {
                    wHotelRid = group.Key.wHotelRid,
                    wHotelRoomRid = group.Key.wHotelRoomRid,
                    wAllotmentGroupRid = group.Key.wAllotmentGroupRid,
                    wBedType = new GetSearchRoomListRp.BedTypeModel {
                        wCode = group.Key.wBedTypeCode,
                        wCName = group.Key.wBedTypeCName,
                        wEName = group.Key.wBedTypeEName
                    },
                    wShortDescription = new GetSearchRoomListRp.NameModel {
                        wCName = group.Key.wCIntroduction,
                        wEName = group.Key.wEIntroduction
                    },
                    wDescription = new GetSearchRoomListRp.NameModel {
                        wCName = group.Key.wCDescription,
                        wEName = group.Key.wEDescription
                    },
                    wUseCondition = new GetSearchRoomListRp.NameModel {
                        wCName = group.Key.wCCondition,
                        wEName = group.Key.wECondition
                    },
                    wIsRefundable = group.Key.wIsRefundable,
                    wCheckInDate = group.Key.wCheckInDate,
                    wCheckOutDate = group.Key.wCheckOutDate,
                    wCurrencyCode = group.Key.wCurrCode,
                    wCanExtBedType = group.Key.wCanExtBedType,
                    BreakfastType = group.Key.wBreakfastType,
                    wRoomLeft = group.Min(item => item.wRoomLeft),
                    wTotalAmt = group.Sum(item => item.wRoomPrice) * (pRt?.pRoomCount ?? 0),
                    wTotalCost = group.Sum(item => item.wRoomCost) * (pRt?.pRoomCount ?? 0),
                    DailyLst = group.Select(item => new GetSearchRoomListRp.DailyModel {
                        wDate = item.wDate,
                        wPrice = item.wRoomPrice,
                        wCost = item.wRoomCost,
                        wBreakfastPrice = item.wBreakfastPrice,
                        wExtraBedPrice = item.wExtraBedPrice
                    }).ToArray()
                }).ToArray();
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<GetAvailableRoomsAndPriceRp> GetAvailableRoomsAndPrice([FromBody]GetAvailableRoomsAndPriceRt pRt) {
            var _rp = new GetAvailableRoomsAndPriceRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                var _errMsg = string.Empty;
                var _errCode = default(int?);
                SUNTrip_GetAvailableRoomsAndPriceResult[] _lst = null;

                using (var _dc = new SUNTRIPDataContext(__cs_api)) {
                    _lst = _dc.SUNTrip_GetAvailableRoomsAndPrice(
                        pRt?.pHotelRid,
                        pRt?.pRoomRid,
                        pRt?.pRoomCount,
                        pRt?.pAdultCount,
                        pRt?.pCheckInDate,
                        pRt?.pCheckOutDate,
                        ref _errCode,
                        ref _errMsg
                    ).ToArray();
                }

                _rp.wCode = _errCode.GetValueOrDefault();
                _rp.wMessage = _errMsg;
                _rp.wHotelRoomLst = _lst?.GroupBy(item => new {
                    item.wHotelRid,
                    item.wHotelRoomRid,
                    item.wAllotmentGroupRid,
                    item.wCheckInDate,
                    item.wCheckOutDate,
                    item.wCurrCode,
                    item.wCanExtBedType,
                    item.wBreakfastType,
                }).Select(group => new GetAvailableRoomsAndPriceRp.RoomModel {
                    wHotelRid = group.Key.wHotelRid,
                    wHotelRoomRid = group.Key.wHotelRoomRid,
                    wAllotmentGroupRid = group.Key.wAllotmentGroupRid,
                    wCheckInDate = group.Key.wCheckInDate,
                    wCheckOutDate = group.Key.wCheckOutDate,
                    wCurrencyCode = group.Key.wCurrCode,
                    wCanExtBedType = group.Key.wCanExtBedType,
                    BreakfastType = group.Key.wBreakfastType,
                    wRoomLeft = group.Min(item => item.wRoomLeft),
                    wTotalAmt = group.Sum(item => item.wRoomPrice) * (pRt?.pRoomCount ?? 0),
                    wTotalCost = group.Sum(item => item.wRoomCost) * (pRt?.pRoomCount ?? 0),
                    DailyLst = group.Select(item => new GetAvailableRoomsAndPriceRp.DailyModel {
                        wDate = item.wDate,
                        wPrice = item.wRoomPrice,
                        wCost = item.wRoomCost,
                        wBreakfastPrice = item.wBreakfastPrice,
                        wExtraBedPrice = item.wExtraBedPrice
                    }).ToArray()
                }).ToArray();
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<SetBookingRoomRp> SetBookingRoom([FromBody]SetBookingRoomRt pRt) {
            var _rp = new SetBookingRoomRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                var _errMsg = string.Empty;
                var _errCode = default(int?);
                var _pBookingHotelRid = default(long?);

                var _xml = Xml.Serializer(pRt);
                using (var _dc = new SUNTRIPDataContext(__cs_api)) {
                    _dc.SUNTrip_SetBookingRoom(
                        XElement.Parse(_xml),
                        ref _pBookingHotelRid,
                        ref _errCode,
                        ref _errMsg
                    );
                }

                _rp.Result = _pBookingHotelRid > 0 ? new SetBookingRoomResult { BookingHotelRid = _pBookingHotelRid.Value } : null;
                _rp.wCode = _errCode.GetValueOrDefault();
                _rp.wMessage = _errMsg;
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<SetRoomBookingRequestChangeStatusRp> SetRoomBookingRequestChangeStatus([FromBody]SetRoomBookingRequestChangeStatusRt pRt) {
            var _rp = new SetRoomBookingRequestChangeStatusRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                var _errMsg = string.Empty;
                var _errCode = default(int?);
                var _hotelChangeRid = default(long?);

                var _xml = Xml.Serializer(pRt);
                using (var _dc = new SUNTRIPDataContext(__cs_api)) {
                    _dc.SUNTrip_SetHotelChange(
                        XElement.Parse(_xml),
                        ref _hotelChangeRid,
                        ref _errCode,
                        ref _errMsg
                    );
                }

                _rp.wCode = _errCode.GetValueOrDefault();
                _rp.wMessage = _errMsg;
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }
    }
}
