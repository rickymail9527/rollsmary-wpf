using System.Linq;

namespace CRM.Booking.Helper.OptionLst {
    public static class HotelLst {
        // 酒店默認扣數櫃檯
        public static long GetDebitServiceCounter(long pHotelRid) {
            var _rp = Share.Global.OptionLst.HotelLst.Get(true);
            var _lst = (_rp?.msg == "OK" && _rp.wLst?.Length > 0) ? _rp.wLst : null;
            return _lst?.FirstOrDefault(item => item.RowID == pHotelRid)?.wDebitServiceCounter ?? 0;
        }
    }
}
