using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentFollowDtl_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentFollowDtl_ByAgentCodeInResult> wLst { get; set; }
    }
}