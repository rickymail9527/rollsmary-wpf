using RollsMary.WebAPI.SUN.DataContext;
using RollsMary.WebAPI.SUN.Helper;
using RollsMary.WebAPI.SUN.Models.ApiSUNTrip;
using System;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiSUNTripController : ApiController {
        //write db
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? string.Empty : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        //readonly db
        public string __cs_API = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? string.Empty : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        [HttpPost]
        public string GetVersion() {
            return "V1";
        }

        // 1.1 部門酒店訂單
        [HttpPost]
        public JsonResult<SetHotelRequestRp> SetHotelRequest([FromBody]SetHotelRequestRt pRt) {
            var _rp = new SetHotelRequestRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            if (pRt != null) {
                try {
                    var _errMsg = string.Empty;
                    var _errCode = default(int?);
                    SUNTrip_ActionDeptRequestRoomResult[] _lst = null;

                    using (var _dc = new SUNTRIPDataContext(__cs)) {
                        _lst = _dc.SUNTrip_ActionDeptRequestRoom(XElement.Parse(Xml.Serializer(pRt)), 'I', 'Y', 0, ref _errCode, ref _errMsg).ToArray();
                    }

                    _rp.wCode = _errCode.GetValueOrDefault();
                    _rp.wMessage = _errMsg;
                    if (_rp.wCode == 0 && _lst?.Length > 0) {
                        _rp.Result = new SetHotelRequestResult {
                            RowID = _lst[0].RowID,
                            wRequestNo = _lst[0].wRequestNo
                        };
                    }
                } catch (Exception e) {
                    _rp.wCode = 999;
                    _rp.wMessage = e.Message;
                }
            }

            return Json(_rp);
        }

        // 1.2 酒店房間搜索
        [HttpPost]
        public JsonResult<SearchAvailableHotelRoomRp> SearchAvailableHotelRoom([FromBody]SearchAvailableHotelRoomRt pRt) {
            var _rp = new SearchAvailableHotelRoomRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                var _errMsg = string.Empty;
                var _errCode = default(int?);
                SUNTrip_SearchAvailableHotelRoomResult[] _lst = null;

                using (var _dc = new SUNTRIPDataContext(__cs_API)) {
                    _lst = _dc.SUNTrip_SearchAvailableHotelRoom(XElement.Parse(Xml.Serializer(pRt ?? new SearchAvailableHotelRoomRt { })), ref _errCode, ref _errMsg).ToArray();
                }

                _rp.wCode = _errCode.GetValueOrDefault();
                _rp.wMessage = _errMsg;
                if (_lst?.Length > 0 && _lst[0].wValue != null) {
                    var _serializer = new XmlSerializer(typeof(SearchAvailableHotelRoomRp));
                    var _result = ((SearchAvailableHotelRoomRp)_serializer.Deserialize(new StringReader(string.Format("<SearchAvailableHotelRoomRp>{0}</SearchAvailableHotelRoomRp>", _lst[0].wValue.ToString()))));

                    _rp.HotelLst = _result.HotelLst;
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 1.3 酒店、房間、價格
        [HttpPost]
        public JsonResult<GetHotelRoomPriceLstRp> GetHotelRoomPriceLst([FromBody]GetHotelRoomPriceLstRt pRt) {
            var _rp = new GetHotelRoomPriceLstRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                SUNTrip_GetHotelRoomPriceLstResult[] _lst = null;

                using (var _dc = new SUNTRIPDataContext(__cs_API)) {
                    _lst = _dc.SUNTrip_GetHotelRoomPriceLst(XElement.Parse(Xml.Serializer(pRt ?? new GetHotelRoomPriceLstRt { }))).ToArray();
                }

                if (_lst?.Length > 0 && _lst[0].wValue != null) {
                    var _serializer = new XmlSerializer(typeof(GetHotelRoomPriceLstRp));
                    var _result = ((GetHotelRoomPriceLstRp)_serializer.Deserialize(new StringReader(string.Format("<GetHotelRoomPriceLstRp>{0}</GetHotelRoomPriceLstRp>", _lst[0].wValue.ToString()))));

                    _rp.HotelLst = _result.HotelLst;
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 1.4 酒店、房間訂單
        [HttpPost]
        public JsonResult<SetBookingHotelRp> SetBookingHotel([FromBody]SetBookingHotelRt pRt) {
            var _rp = new SetBookingHotelRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                if (pRt != null) {
                    var _errMsg = string.Empty;
                    var _errCode = default(int?);
                    SUNTrip_ActionBookingHotelResult[] _lst = null;

                    using (var _dc = new SUNTRIPDataContext(__cs)) {
                        _lst = _dc.SUNTrip_ActionBookingHotel(XElement.Parse(string.Format("<HotelLst>{0}</HotelLst>", Xml.Serializer(pRt))), 'Y', 0, ref _errCode, ref _errMsg).ToArray();
                    }

                    _rp.wCode = _errCode.GetValueOrDefault();
                    _rp.wMessage = _errMsg;
                    if (_lst?.Length > 0) {
                        _rp.Result = _lst.GroupBy(item => new {
                            item.wHotelBookingRID,
                            item.wHotelRefNo
                        }).Select(group => new SetBookingHotelResult {
                            RowID = group.Key.wHotelBookingRID,
                            wRefNo = group.Key.wHotelRefNo,
                            RoomLst = group.Select(item => new SetBookingHotelResult.RoomModel {
                                RowID = item.wRoomBookingRID,
                                wRefNo = item.wRoomRefNo,
                                wGetKeyPwd = item.wGetKeyPwd
                            }).ToArray()
                        }).First();
                    }
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 1.5 部門酒店訂房remark修改
        [HttpPost]
        public JsonResult<UpdateHotelRequestRp> UpdateHotelRequest([FromBody]UpdateHotelRequestRt pRt) {
            var _rp = new UpdateHotelRequestRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            if (pRt != null) {
                try {
                    var _errMsg = string.Empty;
                    var _errCode = default(int?);
                    SUNTrip_ActionDeptRequestRoomResult[] _lst = null;

                    using (var _dc = new SUNTRIPDataContext(__cs)) {
                        _lst = _dc.SUNTrip_ActionDeptRequestRoom(XElement.Parse(Xml.Serializer(pRt)), 'U', 'Y', 0, ref _errCode, ref _errMsg).ToArray();
                    }

                    _rp.wCode = _errCode.GetValueOrDefault();
                    _rp.wMessage = _errMsg;
                    if (_rp.wCode == 0 && _lst?.Length > 0) {
                        _rp.Result = new UpdateHotelRequestResult {
                            RowID = _lst[0].RowID,
                            wRequestNo = _lst[0].wRequestNo
                        };
                    }
                } catch (Exception e) {
                    _rp.wCode = 999;
                    _rp.wMessage = e.Message;
                }
            }

            return Json(_rp);
        }
    }
}
