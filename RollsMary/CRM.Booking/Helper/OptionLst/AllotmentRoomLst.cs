using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Booking.Helper.OptionLst {
    public static class AllotmentRoomLst {
        private static GetAllotmentRoomLstForBookingResult[] __lst = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Cleanup() {
            __lst = null;
        }

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetAllotmentRoomLstForBookingResult[] Get() {
            if (__lst?.Any() != true) {
                var _rt = new GetAllotmentRoomLstRt {
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = new BookingRepository().GetAllotmentRoomLst(_rt);

                __lst = _rp?.msg == "OK" ? _rp.wLst : null;
            }

            return __lst;
        }

        public static ObservableCollection<Option> Get(long pHotelRid, long pAllotmentGroupRid, long pServiceCounterRid) {
            var _lst = Get();

            if (_lst?.Length > 0 && pHotelRid > 0 && pAllotmentGroupRid > 0 && pServiceCounterRid > 0)
                return new ObservableCollection<Option>(_lst.Where(item => item.wHotelRid == pHotelRid).Select(item => new Option { KeyID = item.wRoomRid, Title = item.wRoomName, IsEnabled = item.wStatus == "A" && item.wAllotmentGroupRid == pAllotmentGroupRid && item.wServiceCounterRid == pServiceCounterRid }));

            return new ObservableCollection<Option>();
        }
    }
}
