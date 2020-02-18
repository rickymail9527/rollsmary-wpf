using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {
    public partial class GetAgentCardInfo_MDDResult {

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
