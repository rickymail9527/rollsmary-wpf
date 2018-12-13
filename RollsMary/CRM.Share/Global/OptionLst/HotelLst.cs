using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global.OptionLst {
    public static class HotelLst {
        private static GetHotel_ShareResult[] __hotelLst;
        private static GetHotel_ShareRp __hotelRp;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Clear() {
            __hotelLst = null;
            __hotelRp = null;
        }

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetHotelLst(string wRegionCode = "ALL") {
            if (__hotelLst?.Any() != true) {
                var _rp = Get('A');
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __hotelLst = _rp.wLst;
                } else {
                    __hotelLst = null;
                }
            }

            var _hotelList = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            GetHotel_ShareResult[] _lst = null;

            if (__hotelLst?.Any() == true) {
                if (wRegionCode != "ALL") {
                    _lst = __hotelLst.Where(item => item.wRegionCode == wRegionCode)?.ToArray();
                } else {
                    _lst = __hotelLst;
                }
                _hotelList.AddRange(__hotelLst?.Select(result => new Option { Title = result.wCode + "-" + result.wName, Key = result.wCode, wDescr = result.wRegionCode }));
            }
            return _hotelList;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetHotel_ShareRp Get(char pStatus) {
            if (__hotelRp == null) {
                try {
                    var _rt = new GetHotel_ShareRt() {
                        pStatus = pStatus,
                        bPageNum = 1,
                        bPageSize = int.MaxValue,
                        bLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _repository = new ShareRepository();
                    __hotelRp = _repository.GetHotel(_rt);
                } catch { }
            }

            return __hotelRp;
        }
    }
}
