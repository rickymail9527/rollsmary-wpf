using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentPreferenceByAgentRp : BaseListRp {
        [DataMember]
        public List<GetAgentPreferenceByAgentResult> wLst { get; set; }
    }
}