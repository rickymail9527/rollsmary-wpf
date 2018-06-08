using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Others.OthersService {
    public partial class GetIISOfflineBatchLstResult {
        private bool __isShowSub = false;
        public bool IsShowSub {
            get {
                return __isShowSub;
            }
            set {
                __isShowSub = value;
                RaisePropertyChanged("IsShowSub");
            }
        }

        private List<GetIOUTranOALstResult> __IOUTranOALst = null;
        public List<GetIOUTranOALstResult> IOUTranOALst {
            get {
                return __IOUTranOALst;
            }
            set {
                __IOUTranOALst = value;
                RaisePropertyChanged("IOUTranOALst");
                RaisePropertyChanged("IsContainedFailedOA");
            }
        }

        public int OARecordCounter {
            get {
                return __IOUTranOALst?.Count() ?? 0;
            }
            set { }
        }

        public bool IsContainedFailedOA {
            get {
                return IOUTranOALst?.Any(q => q.wOfflineOAStatus == 'P') ?? false;
            }
            set { }
        }
    }
}
