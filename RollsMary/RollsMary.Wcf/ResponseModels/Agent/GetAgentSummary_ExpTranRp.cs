using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentSummary_ExpTranRp : BaseListRp {
        [DataMember]
        public List<GetAgentSummary_ExpTranResult> wLst { get; set; }
    }
}