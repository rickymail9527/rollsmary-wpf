using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MarketingContext {
    public partial class GetKPICommSetResult {

        private string _RecordState = "N";
        private bool _wEnableEdit = false;

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }

        [DataMember]
        public bool wEnableEdit {
            get { return _wEnableEdit; }
            set { _wEnableEdit = value; }
        }

    }
}
