using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global.OptionLst {
    public static class AirportLst {
        private static GetAirportLstRp __rp;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Cleanup() {
            __rp = null;
        }

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetAirportLstRp Get() {
            if (__rp == null) {
                var _rt = new GetAirportLstRt {
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = new ShareRepository().GetAirportLst(_rt);

                __rp = _rp?.msg == "OK" && _rp.wLst?.Length > 0 ? _rp : null;
            }

            return __rp;
        }

        public static ObservableCollection<Option> Get(bool includeTerminate) {
            var _rp = Get();

            var _lst = _rp?.msg == "OK" ? _rp.wLst : null;

            _lst = _lst?.Where(item => string.Compare(LoginInfo.wUsrSysLang, item.wLangCd, true) == 0).Where(item => includeTerminate || item.wStatus == 'A')?.ToArray();

            var _airportLst = new ObservableCollection<Option>();
            _airportLst.AddRange(_lst?.Select(item => new Option { Title = item.wCode.Trim() + ", " + (string.Compare(LoginInfo.wUsrSysLang, "zh-TW", true) == 0 ? item.wCName : item.wEName) + ", " + item.wCity.Trim(), Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _airportLst;
        }
    }
}
