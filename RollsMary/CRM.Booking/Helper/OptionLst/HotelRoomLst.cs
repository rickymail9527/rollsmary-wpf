using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Booking.Helper.OptionLst {
    public static class HotelRoomLst {
        private static GetHotelRoom_BookingResult[] __hoteRoomlLst = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Clear() {
            __hoteRoomlLst = null;
        }

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetHotelRoom_BookingResult[] Get() {
            if (__hoteRoomlLst?.Any() != true) {
                try {
                    var _rt = new GetHotelRoomRt() {
                        pStatus = 'A',
                        bPageNum = 1,
                        bPageSize = int.MaxValue,
                        bLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _repository = new BookingRepository();
                    var _rp = _repository.GetHotelRoom(_rt);
                    if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                        __hoteRoomlLst = _rp.wLst;
                    } else {
                        __hoteRoomlLst = null;
                    }
                } catch { }
            }

            return __hoteRoomlLst;
        }

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> Get(long pHotelRid) {
            var _hotelRoomLst = Get();

            if (_hotelRoomLst?.Length > 0 && pHotelRid > 0)
                return new ObservableCollection<Option>(_hotelRoomLst.Where(item => item.wHotelRid == pHotelRid).Select(item => new Option { Key = item.wCode, KeyID = item.RowID, Title = item.wName }));

            return new ObservableCollection<Option>();
        }
    }
}
