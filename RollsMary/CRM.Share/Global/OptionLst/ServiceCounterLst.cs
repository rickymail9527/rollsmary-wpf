using CRM.Share.Service;
using CRM.Share.ShareService;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global.OptionLst {
    public static class ServiceCounterLst {
        private static GetServiceCounterResult[] __serviceCounterLst;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void ClearServiceCounterLst() {
            __serviceCounterLst = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetServiceCounterResult[] GetServiceCounterLst() {
            if (__serviceCounterLst?.Any() != true) {
                var _repository = new ShareRepository();
                var _rp = _repository.GetServiceCounterAllList();
                __serviceCounterLst = _rp?.wLst;
            }
            return __serviceCounterLst;
        }
    }
}
