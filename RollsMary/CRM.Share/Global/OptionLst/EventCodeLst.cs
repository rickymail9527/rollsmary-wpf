using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global.OptionLst {
    public static class EventCodeLst {
        private static GetEventCodeLstRp __rp = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Clearup() {
            __rp = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetEventCodeLstRp Get() {
            if (__rp == null) {
                var _rt = new GetEventCodeLstRt() {
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = new ShareRepository().GetEventCodeLst(_rt);

                __rp = _rp?.msg == "OK" && _rp.wLst?.Length > 0 ? _rp : null;
            }

            return __rp;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> Get(bool includeTerminate) {
            var _rp = Get();

            var _lst = _rp?.msg == "OK" ? _rp.wLst : null;

            _lst = _lst?.Where(item => includeTerminate || item.wStatus == 'A').ToArray();

            var _eventCodeLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _eventCodeLst.AddRange(_lst?.Select(item => new Option { Title = item.wEventCode + " - " + item.Name, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _eventCodeLst;
        }

        public static GetEventCodeLstForShareResult[] GetEvenCodeLst(bool includeTerminate) {
            var _rp = Get();

            var _lst = _rp?.msg == "OK" ? _rp.wLst : null;

            return _lst?.Where(item => includeTerminate || item.wStatus == 'A').ToArray();
        }
    }
}
