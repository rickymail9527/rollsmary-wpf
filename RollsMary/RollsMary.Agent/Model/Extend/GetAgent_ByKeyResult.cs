namespace RollsMary.Agent.AgentService {
    public partial class GetAgent_ByKeyResult {

        public bool wIsEnabled {
            get { return wType == "AUTH"; }
        }
    }
}
