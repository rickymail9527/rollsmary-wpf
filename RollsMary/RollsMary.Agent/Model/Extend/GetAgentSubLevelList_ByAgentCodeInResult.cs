namespace RollsMary.Agent.AgentService {
    public partial class GetAgentSubLevelList_ByAgentCodeInResult {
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
