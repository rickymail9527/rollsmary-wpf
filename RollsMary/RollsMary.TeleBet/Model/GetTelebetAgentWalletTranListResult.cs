namespace RollsMary.TeleBet.TelebetService {
    public partial class GetTelebetAgentWalletTranListResult {

        private bool _wIsShowDetail = false;
        public bool wIsShowDetail {
            get {
                return _wIsShowDetail;
            }
            set {
                _wIsShowDetail = value;
                RaisePropertyChanged("wIsShowDetail");
            }
        }

    }
}
