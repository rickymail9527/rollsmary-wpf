using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentSummary_AllIOUTrace_MDDRp : BaseListRp {
        [DataMember]
        public List<GetAgentSummary_AllIOUTrace_MDDResult> wLst { get; set; }
    }
}