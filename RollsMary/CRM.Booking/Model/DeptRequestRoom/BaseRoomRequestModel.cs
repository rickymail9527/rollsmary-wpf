using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Booking.Model {
    public static class BaseRoomRequestModel {
        #region 房間類型
        private static GetHotelRoom_BookingResult[] __hoteRoomlLst = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void ClearHotelRoomLst() {
            __hoteRoomlLst = null;
        }

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetHotelRoomLst(long pHotelRid = 0) {
            if (__hoteRoomlLst?.Any() != true) {
                try {
                    var _rt = new GetHotelRoomRt() {
                        pStatus = 'A',
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = int.MaxValue,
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

            if (__hoteRoomlLst?.Length > 0)
                return new ObservableCollection<Option>(__hoteRoomlLst.Where(item => item.wHotelRid == pHotelRid).Select(item => new Option { Key = item.wCode, KeyID = item.RowID, Title = item.wName }));

            return new ObservableCollection<Option>();
        }
        #endregion
    }
}
