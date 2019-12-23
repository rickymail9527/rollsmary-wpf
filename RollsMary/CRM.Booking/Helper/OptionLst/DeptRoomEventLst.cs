using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using System.Runtime.CompilerServices;

namespace CRM.Booking.Helper.OptionLst {
    public static class DeptRoomEventLst {
        private static GetDeptRoomEventLstRp __eventRp = null;

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetDeptRoomEventLstRp Get(bool pReset) {
            if (__eventRp == null || pReset) {
                try {
                    var _rt = new GetDeptRoomEventLstRt {
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _repository = new BookingRepository();
                    var _rp = _repository.GetDeptRoomEventLst(_rt);
                    if (_rp?.msg == "OK")
                        __eventRp = _rp;
                } catch { }
            }

            return __eventRp;
        }
    }
}
