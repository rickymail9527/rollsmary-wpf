namespace RollsMary.Operate.OperateDbService {
    public partial class GetCustomerMappingByCustRIDResult {

        private bool _IsShowBtnDelSimilarCust = true;
        public bool IsShowBtnDelSimilarCust {
            get { return _IsShowBtnDelSimilarCust; }
            set {
                _IsShowBtnDelSimilarCust = value;
                if (_IsShowBtnDelSimilarCust) {
                    _IsShowBtnResetSimilarCust = false;
                } else {
                    IsShowBtnResetSimilarCust = true;

                }
                RaisePropertyChanged("IsShowBtnDelSimilarCust");
                RaisePropertyChanged("IsShowBtnResetSimilarCust");

            }
        }
        private bool _IsShowBtnResetSimilarCust = false;
        public bool IsShowBtnResetSimilarCust {
            get { return _IsShowBtnResetSimilarCust; }
            set {
                _IsShowBtnResetSimilarCust = value;
                RaisePropertyChanged("IsShowBtnResetSimilarCust");
            }
        }

    }
}
