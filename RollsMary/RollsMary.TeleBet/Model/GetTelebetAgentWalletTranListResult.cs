using System;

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

        private decimal _wRatioAmount;
        public decimal wRatioAmount {
            get {
                return Math.Round(wAmount * (100 - wRatio) / 100, 2);
            }
            set {
                _wRatioAmount = value;
                RaisePropertyChanged("wRatioAmount");
            }
        }

    }
}
