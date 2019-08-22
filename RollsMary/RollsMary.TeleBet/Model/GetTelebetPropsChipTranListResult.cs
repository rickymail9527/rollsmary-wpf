using System;

namespace RollsMary.TeleBet.TelebetService {
    public partial class GetTelebetPropsChipTranListResult {
        private bool _IsShowRetryButton = false;
        public bool IsShowRetryButton {
            get {
                return _IsShowRetryButton;
            }
            set {
                _IsShowRetryButton = value;
                RaisePropertyChanged("IsShowRetryButton");
            }
        }

    }
}
