namespace RollsMary.Agent.AgentService {
    public partial class GetRoveListResult {

        private bool __IsMaster = false;
        public bool IsMaster {
            get { return __IsMaster; }
            set { __IsMaster = value; RaisePropertyChanged("IsMaster"); }
        }

        private bool _wIsSelected;
        public bool wIsSelected {
            get { return _wIsSelected; }
            set {
                _wIsSelected = value;
                RaisePropertyChanged("wIsSelected");
            }
        }

    }
}
