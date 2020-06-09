using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Booking.Helper.OptionLst {
    public static class HotelLst {
        // 酒店默認扣數櫃檯
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static long GetDebitServiceCounter(long pHotelRid) {
            var _rp = Share.Global.OptionLst.HotelLst.Get(true);
            var __hotelLst = (_rp?.msg == "OK" && _rp.wLst?.Length > 0) ? _rp.wLst : null;
            return __hotelLst?.FirstOrDefault(item => item.RowID == pHotelRid)?.wDebitServiceCounter ?? 0;
        }
    }
}
