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
        private static GetHotel_BookingResult[] __hotelLst = null;
        private static GetHotelRp __hotelRp = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Clear() {
            __hotelLst = null;
            __hotelRp = null;
        }

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> Get(string pRegionCd = null, bool includeAllHotel = true) {
            if (__hotelLst?.Any() != true) {
                var _rp = Get();
                if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                    __hotelLst = _rp.wLst;
                } else {
                    __hotelLst = null;
                }
            }

            var _hotelLst = new ObservableCollection<Option>();
            if (__hotelLst?.Any() == true)
                _hotelLst.AddRange(__hotelLst.Where(item => string.IsNullOrWhiteSpace(pRegionCd) || item.wRegionCode == pRegionCd).Select(item => new Option { Key = item.wCode, KeyID = item.RowID, Title = item.wName })).OrderBy(item => item.Key).ThenBy(item => item.Title);

            if (includeAllHotel)
                _hotelLst.Insert(0, new Option { Key = "ALL Hotel", KeyID = null, Title = Lang.txtAllHotelRoomTitle });

            return _hotelLst;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetHotelRp Get() {
            if (__hotelRp == null) {
                try {
                    var _rt = new GetHotelRt() {
                        pStatus = 'A',
                        pwLangCd = LoginInfo.wUsrSysLang,
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageSize = int.MaxValue,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _repository = new BookingRepository();
                    __hotelRp = _repository.GetHotel(_rt);
                } catch { }
            }

            return __hotelRp;
        }
    }
}
