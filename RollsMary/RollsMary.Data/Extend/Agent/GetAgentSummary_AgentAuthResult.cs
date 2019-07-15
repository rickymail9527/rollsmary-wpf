using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {
    public partial class GetAgentSummary_AgentAuthResult {
        private bool _wHasAppCheck = false;

        [DataMember]
        public bool wHasAppCheck {
            get { return _wHasAppCheck; }
            set { _wHasAppCheck = value; }
        }

    }
}
