namespace RollsMary.Settlement.SettlementService {
    public partial class GetSettleInstantRollingV3_ByTranNoResult {

        private bool _wConfirm = false;
        public bool wConfirm {
            get {
                return _wConfirm;
            }
            set {
                _wConfirm = value;
                RaisePropertyChanged("wConfirm");
            }
        }
    }
}
