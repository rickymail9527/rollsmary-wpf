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

    }
}
