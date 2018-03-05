using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentAuthByCodeInRp : BaseListRp {

        [DataMember]
        public List<GetAgentSummary_AgentAuthResult> wLst { get; set; }
    }
}