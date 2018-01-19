using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public static class BaseViewModel {

        #region 地区
        private static ObservableCollection<Option> __regionLst = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void ClearRegionLst() {
            __regionLst = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetRegionLst() {
            if (__regionLst?.Any() != true) {
                __regionLst = SysInfo.mCRMDBLookup?.Count > 0 ? new ObservableCollection<Option>(SysInfo.mCRMDBLookup.Where(item => item.wType == "REGION").Select(item => new Option { Title = item.wCode.Trim() + " - " + item.wTitle.Trim(), Key = item.wCode })) : null;
                __regionLst.Insert(0, new Option { Title = string.Empty, Key = string.Empty });
            }

            return __regionLst;
        }

        #endregion

        #region 酒店
        private static GetHotel_BookingResult[] __hotelLst = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void ClearHotelLst() {
            __hotelLst = null;
        }

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetHotelLst(string pRegionCd = null, bool includeAllHotel = true) {
            if (__hotelLst?.Any() != true) {
                try {
                    var _rt = new GetHotelRt() {
                        pStatus = 'A',
                        pwLangCd = LoginInfo.wUsrSysLang,
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageSize = int.MaxValue,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _bookingRepository = new BookingRepository();
                    var _rp = _bookingRepository.GetHotel(_rt);
                    if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                        __hotelLst = _rp.wLst;
                    } else {
                        __hotelLst = null;
                    }
                } catch { }
            }

            var _hotelLst = new ObservableCollection<Option>();
            if (__hotelLst?.Any() == true)
                _hotelLst.AddRange(__hotelLst.Where(item => string.IsNullOrWhiteSpace(pRegionCd) || item.wRegionCode == pRegionCd).Select(item => new Option { Key = item.wCode, KeyID = item.RowID, Title = item.wName }));

            if (includeAllHotel)
                _hotelLst.Insert(0, new Option { Key = string.Empty, KeyID = null, Title = Lang.txtAllHotelRoomTitle });

            return _hotelLst;
        }
        #endregion
    }
}
