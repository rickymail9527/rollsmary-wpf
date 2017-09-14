using System.Runtime.Serialization;

namespace RollsMary.Settlement.SettlementService {
    public partial class GetIOUPenaltySetListResult {

        [OnDeserialized()]
        public void Init(StreamingContext context) {
            wCanSelect = true;
        }

        public bool wIsSelected { get; set; }

        private bool _wCanSelect;
        public bool wCanSelect {
            get {
                return _wCanSelect;
            }
            set {
                _wCanSelect = value;
                RaisePropertyChanged("wCanSelect");
            }
        }
    }
}
