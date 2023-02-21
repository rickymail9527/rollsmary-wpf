namespace RollsMary.Agent.AgentService {
    public partial class GetAgentRemarkHisForAgentSummay_MDDResult {
        private string _wTranslateRemark;
        public string wTranslateRemark {
            get {
                return _wTranslateRemark;
            }
            set {
                _wTranslateRemark = value;
                RaisePropertyChanged("wTranslateRemark");
            }
        }

        private bool _wIsShowTranslate;
        public bool wIsShowTranslate {
            get {
                return _wIsShowTranslate;
            }
            set {
                _wIsShowTranslate = value;
                RaisePropertyChanged("wIsShowTranslate");
            }
        }
    }
}
