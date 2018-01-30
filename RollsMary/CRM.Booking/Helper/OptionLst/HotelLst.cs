using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Booking.Helper.OptionLst {
    public static class HotelLst {
        private static GetDeptRoomRequestHotelLstResult[] __hotelLst = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Clear() {
            __hotelLst = null;
        }

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> Get(string pRegionCd = null, string pHotelType = null, bool includeAllHotel = true) {
            if (__hotelLst?.Any() != true) {
                try {
                    var _rt = new GetDeptRoomRequestHotelLstRt() {
                        pStatus = 'A',
                        pLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _repository = new BookingRepository();
                    var _rp = _repository.GetDeptRoomRequestHotelLst(_rt);
                    if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                        __hotelLst = _rp.wLst;
                    } else {
                        __hotelLst = null;
                    }
                } catch { }
            }

            var _hotelLst = new ObservableCollection<Option>();
            if (__hotelLst?.Any() == true)
                _hotelLst.AddRange(
                    __hotelLst.Where(item => (string.IsNullOrWhiteSpace(pRegionCd) || item.wRegionCd == pRegionCd))
                              .Where(item => (string.IsNullOrWhiteSpace(pHotelType)
                                            || (pHotelType == "HA" && item.wIsAgentHotel == 1)
                                            || (pHotelType == "NA" && item.wIsAgentHotel == 0)
                                            || (pHotelType == "LH" && item.wIsBase == '1')
                                            || (pHotelType == "EH" && item.wIsBase == '0')))
                              .Select(item => new Option { Key = item.wCode, KeyID = item.RowID, Title = item.wName })
                              .OrderBy(item => item.Key).ThenBy(item => item.Title)
                );

            if (includeAllHotel) {
                _hotelLst.Insert(0, new Option { Key = "ALL Hotel", KeyID = null, Title = Lang.txtAllHotelRoomTitle });
            }

            return _hotelLst;
        }
    }
}
