using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetAgentSummary_AgentAuth_PitPadRp : BaseListRp {
        [DataMember]
        public List<GetAgentSummary_AgentAuth_PitPadResult> wLst { get; set; }
    }
}