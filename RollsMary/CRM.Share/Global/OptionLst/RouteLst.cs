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
        private static GetRoute_ShareRp __rp = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Cleanup() {
            __rp = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetRoute_ShareRp Get() {
            if (__rp == null) {
                var _rt = new GetRoute_ShareRt {
                    bPageSize = int.MaxValue,
                    pLangCd = LoginInfo.wUsrSysLang,
                    pStatus = null,
                    pVehicle = null,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = new ShareRepository().GetRoute(_rt);

                __rp = _rp?.msg == "OK" && _rp.wLst?.Length > 0 ? _rp : null;
            }

            return __rp;
        }

        public static ObservableCollection<Option> GetFerryRouteLst(bool includeTerminate) {
            var _rp = Get();

            var _lst = _rp?.msg == "OK" ? _rp.wLst : null;

            _lst = _lst.Where(item => string.Compare(item.wVehicle, "FERRY", true) == 0).Where(item => includeTerminate || item.wStatus == 'A').ToArray();

            var _roueLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty } };
            _roueLst.AddRange(_lst?.OrderBy(item => item.wRouteFromCode).ThenBy(item => item.wRouteTo)
                    .Select(item => new Option { Title = item.wRouteFromCode + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteToCode + ", " + item.wRouteFrom + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteTo, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _roueLst;
        }

        public static ObservableCollection<Option> GetHeliRouteLst(bool includeTerminate) {
            var _rp = Get();

            var _lst = _rp?.msg == "OK" ? _rp.wLst : null;

            _lst = _lst.Where(item => string.Compare(item.wVehicle, "HELI", true) == 0).Where(item => includeTerminate || item.wStatus == 'A').ToArray();

            var _roueLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " " } };
            _roueLst.AddRange(_lst?.OrderBy(item => item.wRouteFromCode).ThenBy(item => item.wRouteTo)
                        .Select(item => new Option { Title = item.wRouteFromCode + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteToCode + ", " + item.wRouteFrom + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteTo, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _roueLst;
        }
    }
}
