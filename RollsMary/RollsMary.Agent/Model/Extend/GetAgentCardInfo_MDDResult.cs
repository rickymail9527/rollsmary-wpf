namespace RollsMary.Agent.AgentService {
    public partial class GetAgentCardInfo_MDDResult {
        private bool _IsTelNoEnabled;

        public bool IsTelNoEnabled {
            get {

                return _IsTelNoEnabled;
            }
            set {
                _IsTelNoEnabled = value;
                RaisePropertyChanged("IsTelNoEnabled");
            }
        }

        private bool _IsIDNoEnabled;

        public bool IsIDNoEnabled {
            get {
                return _IsIDNoEnabled;
            }
            set {
                _IsIDNoEnabled = value;
                RaisePropertyChanged("IsIDNoEnabled");
            }
        }
    }
}
