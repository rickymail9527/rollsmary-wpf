using RollsMary.Data.DataContext.SUNERP.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentSummaryProfileNotifyByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentSummaryProfileNotifyByAgentCodeInResult> wLst { get; set; }
    }
}