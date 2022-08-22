using System;

namespace RollsMary.TeleBet.TelebetService {
    public partial class GetTelebetWalletTranListResult {
        private bool _IsShowEdit = false;
        public bool IsShowEdit {
            get {
                return _IsShowEdit;
            }
            set {
                _IsShowEdit = value;
                RaisePropertyChanged("IsShowEdit");
            }
        }

        private bool _IsShowDetail = false;
        public bool IsShowDetail {
            get {
                return _IsShowDetail;
            }
            set {
                _IsShowDetail = value;
                RaisePropertyChanged("IsShowDetail");
            }
        }

        private decimal _RatioAmount;
        public decimal RatioAmount {

            get {
                return Math.Round(Amount * (100 - Ratio) / 100, 2);
            }
            set {
                _RatioAmount = value;
                RaisePropertyChanged("RatioAmount");
            }
        }
    }
}
