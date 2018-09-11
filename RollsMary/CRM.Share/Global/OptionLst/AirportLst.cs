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
        private static GetAirportListForShareRp __airportRp;
        private static GetAirportListForShareResult[] __airportLst = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void ClearAirportLst() {
            __airportRp = null;
            __airportLst = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetAirportListForShareRp GetAirportLst() {
            if (__airportRp == null) {
                var _shareRepository = new ShareRepository();
                __airportRp = _shareRepository.GetAirportList(new GetAirportListForShareRt() { bIp = LoginInfo.wCurrentIp });
            }
            return __airportRp;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetAirportLst(bool isIncludeTerminate = false) {
            if (__airportLst?.Any() != true) {
                var _rp = GetAirportLst();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __airportLst = _rp.wLst;
                } else {
                    __airportLst = null;
                }
            }

            var _airportLst = new ObservableCollection<Option>();
            GetAirportListForShareResult[] _lst = null;

            if (__airportLst?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __airportLst?.Where(item => item.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower() && item.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __airportLst.Where(item => item.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower())?.ToArray();
                }

                _airportLst.AddRange(_lst?.Select(item => new Option { Title = item.wCode.Trim() + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? item.wCName : item.wEName) + ", " + item.wCity.Trim(), Key = item.RowID.ToString() }));
            }

            return _airportLst;
        }
    }
}
