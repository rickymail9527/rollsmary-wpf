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
        private static GetRoute_ShareRp __routeRp = null;
        private static GetRoute_ShareResult[] __routeLst = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void ClearRouteLst() {
            __routeLst = null;
            __routeRp = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetRoute_ShareRp GetRouteLst() {
            if (__routeRp == null) {
                try {
                    var _rt = new GetRoute_ShareRt {
                        bPageSize = int.MaxValue,
                        pwLangCd = LoginInfo.wUsrSysLang,
                        pwStatus = null,
                        pwVehicle = null,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _shareRepository = new ShareRepository();
                    __routeRp = _shareRepository.GetRoute(_rt);

                } catch { }
            }
            return __routeRp;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetFerryRouteLst(bool isIncludeTerminate = false) {
            if (__routeLst?.Any() != true) {
                var _rp = GetRouteLst();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __routeLst = _rp.wLst;
                } else {
                    __routeLst = null;
                }
            }

            var _roueLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " " } };
            GetRoute_ShareResult[] _lst = null;

            if (__routeLst?.Any() == true) {
                if (isIncludeTerminate) {
                    _lst = __routeLst.Where(item => item.wVehicle == "FERRY")?.ToArray();
                } else {
                    _lst = __routeLst.Where(item => item.wStatus == 'A' && item.wVehicle == "FERRY")?.ToArray();
                }
                _roueLst.AddRange(_lst?.OrderBy(item => item.wRouteFromCode).ThenBy(item => item.wRouteTo)
                        .Select(item => new Option { Title = item.wRouteFromCode + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteToCode + ", " + item.wRouteFrom + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteTo, Key = item.RowID.ToString() }));
            }
            return _roueLst;
        }

        public static Option GetFerryRoute(long pRouteRid) {
            return GetFerryRouteLst(true)?.FirstOrDefault(item => item.Key == pRouteRid.ToString());
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetHeliRouteLst(bool isIncludeTerminate = false) {
            if (__routeLst?.Any() != true) {
                var _rp = GetRouteLst();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __routeLst = _rp.wLst;
                } else {
                    __routeLst = null;
                }
            }

            var _roueLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " " } };
            GetRoute_ShareResult[] _lst = null;

            if (__routeLst?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __routeLst.Where(item => item.wStatus == 'A' && item.wVehicle.ToLower() == "heli")?.ToArray();
                } else {
                    _lst = __routeLst.Where(item => item.wVehicle.ToLower() == "heli")?.ToArray();
                }

                _roueLst.AddRange(_lst?.OrderBy(item => item.wRouteFromCode).ThenBy(item => item.wRouteTo)
                        .Select(item => new Option { Title = item.wRouteFromCode + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteToCode + ", " + item.wRouteFrom + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteTo, Key = item.RowID.ToString() }));
            }
            return _roueLst;
        }

    }
}
