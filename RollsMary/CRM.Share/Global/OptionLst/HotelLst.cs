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
        private static GetHotelLstRp __rp;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Cleanup() {
            __rp = null;
        }

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetHotelLstRp Get(bool includeTerminate) {
            if (__rp == null) {
                var _rt = new GetHotelLstRt() {
                    pStatus = ' ',
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = new ShareRepository().GetHotelLst(_rt);

                __rp = _rp?.msg == "OK" && _rp.wLst?.Length > 0 ? _rp : null;
            }

            return new GetHotelLstRp { msg = __rp?.msg, wLst = __rp?.wLst?.Where(item => includeTerminate || item.wStatus == 'A').ToArray() };
        }

        public static ObservableCollection<Option> GetHotelLst(bool includeTerminate, string regionCd) {
            var _rp = Get(true);

            var _lst = _rp?.msg == "OK" ? _rp.wLst : null;

            _lst = _lst?.Where(item => includeTerminate || item.wStatus == 'A').Where(item => regionCd == "ALL" || item.wRegion == regionCd).ToArray();

            var _hotelLst = new ObservableCollection<Option> { };
            _hotelLst.AddRange(_lst?.Select(item => new Option { Title = item.wCode + "-" + item.wName, Key = item.wCode, wDescr = item.wRegion, IsEnabled = item.wStatus == 'A' }));

            return _hotelLst;
        }
    }
}
