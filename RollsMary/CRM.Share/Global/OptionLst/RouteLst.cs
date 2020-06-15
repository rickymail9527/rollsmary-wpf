using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global.OptionLst {
    public static class RouteLst {
        private static GetRouteLstRp __rp = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Cleanup() {
            __rp = null;
        }

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetRouteLstRp Get() {
            if (__rp == null) {
                var _rt = new GetRouteLstRt {
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = new ShareRepository().GetRouteLst(_rt);

                __rp = _rp?.msg == "OK" && _rp.wLst?.Length > 0 ? _rp : null;
            }

            return __rp;
        }

        public static ObservableCollection<Option> GetFerryRouteLst(bool includeTerminate) {
            var _rp = Get();

            var _lst = _rp?.msg == "OK" ? _rp.wLst : null;

            _lst = _lst?.Where(item => item.wVehicle?.ToUpper() == "FERRY").Where(item => includeTerminate || item.wStatus == 'A').ToArray();

            var _roueLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _roueLst.AddRange(_lst?.OrderBy(item => item.wRouteFromCode).ThenBy(item => item.wRouteTo)
                    .Select(item => new Option { Title = item.wRouteFromCode + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteToCode + ", " + item.wRouteFrom + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteTo, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _roueLst;
        }

        public static ObservableCollection<Option> GetHeliRouteLst(bool includeTerminate) {
            var _rp = Get();

            var _lst = _rp?.msg == "OK" ? _rp.wLst : null;

            _lst = _lst?.Where(item => item.wVehicle?.ToUpper() == "HELI").Where(item => includeTerminate || item.wStatus == 'A').ToArray();

            var _roueLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _roueLst.AddRange(_lst?.OrderBy(item => item.wRouteFromCode).ThenBy(item => item.wRouteTo)
                        .Select(item => new Option { Title = item.wRouteFromCode + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteToCode + ", " + item.wRouteFrom + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteTo, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _roueLst;
        }
    }
}
