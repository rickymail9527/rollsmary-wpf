using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {
    public partial class GetAgentListResult {
        private bool _wIsShowTel = false;

        [DataMember]
        public bool wIsShowTel {
            get { return _wIsShowTel; }
            set { _wIsShowTel = value; }
        }

    }
}
