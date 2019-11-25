using CRM.Share.ShareService;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Booking.Helper.OptionLst {
    public static class HotelLst {
        private static GetHotel_ShareResult[] __hotelLst = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Clear() {
            __hotelLst = null;
            Share.Global.OptionLst.HotelLst.Clear();
        }

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> Get(string pRegionCd = null, bool includeAllHotel = true, bool onlyBaseHotel = false) {
            if (__hotelLst?.Any() != true) {
                var _rp = Share.Global.OptionLst.HotelLst.Get(' ');
                __hotelLst = (_rp?.msg == "OK" && _rp.wLst?.Length > 0) ? _rp.wLst : null;
            }

            var _hotelLst = !includeAllHotel ? new ObservableCollection<Option>() : new ObservableCollection<Option> { new Option { Key = "ALL Hotel", KeyID = null, Title = Lang.txtAllHotelRoomTitle, IsEnabled = true } };
            _hotelLst.AddRange(__hotelLst?.Where(item => (string.IsNullOrWhiteSpace(pRegionCd) || item.wRegionCode == pRegionCd) && (onlyBaseHotel == false || item.wIsBase == '1') && item.wStatus == 'A').Select(item => new Option { Key = item.wCode, KeyID = item.RowID, Title = item.wName, IsEnabled = item.wStatus == 'A' })).OrderBy(item => item.Key).ThenBy(item => item.Title);

            return _hotelLst;
        }

        // 酒店默認扣數櫃檯
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static long GetDebitServiceCounter(long pHotelRid) {
            if (__hotelLst?.Any() != true) {
                var _rp = Share.Global.OptionLst.HotelLst.Get(' ');
                __hotelLst = (_rp?.msg == "OK" && _rp.wLst?.Length > 0) ? _rp.wLst : null;
            }

            return __hotelLst?.FirstOrDefault(item => item.RowID == pHotelRid)?.wDebitServiceCounter ?? 0;
        }
    }
}
