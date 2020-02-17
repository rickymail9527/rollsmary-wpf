using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {
    public partial class GetAgentCardInfoResult {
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

        private string __wShowIDNo = "*";
        [DataMember]
        public string wShowIDNo {
            get { return __wShowIDNo ?? "*"; }
            set { __wShowIDNo = value; }
        }

        private string __wShowTelNo = "*";
        [DataMember]
        public string wShowTelNo {
            get { return __wShowTelNo ?? "*"; }
            set { __wShowTelNo = value; }
        }
    }
}
