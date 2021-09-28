namespace RollsMary.Store.StoreService {
    public partial class GetAgentProfileHoldChipTranListResult {
        public bool _IsShowEditBtn = false;

        public bool IsShowEditBtn {
            get {
                _IsShowEditBtn = false;
                if (this.HoldStatus == 'O' && !string.IsNullOrWhiteSpace(this.FreezeUUID) && string.IsNullOrWhiteSpace(this.UnFreezeUUID)) {
                    _IsShowEditBtn = true;
                }

                return _IsShowEditBtn;
            }
            set {
                _IsShowEditBtn = value;
                RaisePropertyChanged("IsShowEditBtn");
            }
        }

    }
}
