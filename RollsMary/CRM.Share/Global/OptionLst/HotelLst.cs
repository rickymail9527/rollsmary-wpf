using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global.OptionLst {
    public static class HotelLst {
        private static GetHotel_ShareResult[] __hotelList;
        private static GetHotel_ShareRp __hotelRp;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void ClearHotelLst() {
            __hotelList = null;
            __hotelRp = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetHotelLst(string wRegionCode = "ALL") {
            if (__hotelList?.Any() == true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __hotelList = _rp.wLst;
                } else {
                    __hotelList = null;
                }
            }

            var _hotelList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            if (__hotelList?.Any() == true) {
                if (wRegionCode != "ALL") {
                    _hotelList.AddRange(__hotelList.Where(item => item.wRegionCode == wRegionCode).Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.wCode, wDescr = result.wRegionCode }));
                } else {
                    _hotelList.AddRange(__hotelList.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.wCode, wDescr = result.wRegionCode }));
                }
            }
            return _hotelList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetHotel_ShareRp Get() {
            if (__hotelRp == null) {
                var _rt = new GetHotel_ShareRt() {
                    pStatus = 'A',
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                var _repository = new ShareRepository();
                __hotelRp = _repository.GetHotel(_rt);
            }
            return __hotelRp;
        }
    }
}
