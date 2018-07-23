namespace RollsMary.Agent.AgentService {
    public partial class GetAgentSummary_AgentAuthResult {
        private string __wExpAuthDataStr;
        public string wExpAuthDataStr {
            get { return __wExpAuthDataStr; }
            set { __wExpAuthDataStr = value; RaisePropertyChanged("wExpAuthDataStr"); }
        }
    }
}
