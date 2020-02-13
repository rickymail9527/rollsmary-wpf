using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {
    public partial class GetAgentCardInfo_MDDResult {
        private bool __wIsShowMemberIDNo = false;
        [DataMember]
        public bool wIsShowMemberIDNo {
            get { return __wIsShowMemberIDNo; }
            set { __wIsShowMemberIDNo = value; }
        }

        private bool __wIsShowMemberTelNo = false;
        [DataMember]
        public bool wIsShowMemberTelNo {
            get { return __wIsShowMemberTelNo; }
            set { __wIsShowMemberTelNo = value; }
        }

    }
}
