using CRM.Share.Service;
using CRM.Share.ShareService;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global.OptionLst {
    public static class ServiceCounterLst {
        private static GetServiceCounterResult[] _lst;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Cleanup() {
            _lst = null;
        }

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetServiceCounterResult[] GetServiceCounterLst() {
            if (_lst?.Any() != true) {
                var _rp = new ShareRepository().GetServiceCounterLst();

                _lst = _rp?.msg == "OK" ? _rp.wLst : null;
            }

            return _lst;
        }
    }
}
