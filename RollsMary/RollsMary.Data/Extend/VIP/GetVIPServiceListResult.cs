using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.VIPContext {
    public partial class GetVIPServiceListResult {
        private bool _IsShowLog = false;
        [DataMember]
        public bool IsShowLog {
            get {

                return _IsShowLog;
            }
            set {
                _IsShowLog = value;
            }
        }

        private List<GetVIPServiceDtlByLstFilterResult> _GetVIPServiceDtlLst = new List<GetVIPServiceDtlByLstFilterResult>();
        [DataMember]
        public List<GetVIPServiceDtlByLstFilterResult> GetVIPServiceDtlLst {
            get {

                return _GetVIPServiceDtlLst;
            }
            set {
                _GetVIPServiceDtlLst = value;
            }
        }

    }
}
