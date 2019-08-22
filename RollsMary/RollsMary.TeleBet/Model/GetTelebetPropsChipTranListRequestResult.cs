using System;

namespace RollsMary.TeleBet.TelebetService {
    public partial class GetTelebetPropsChipTranListRequestResult {
        private bool _IsShowRejectButton = false;
        public bool IsShowRejectButton {
            get {
                return _IsShowRejectButton;
            }
            set {
                _IsShowRejectButton = value;
                RaisePropertyChanged("IsShowRejectButton");
            }
        }

    }
}
