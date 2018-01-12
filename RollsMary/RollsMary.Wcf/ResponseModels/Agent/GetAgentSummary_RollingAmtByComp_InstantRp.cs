using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentSummary_RollingAmtByComp_InstantRp : BaseListRp {

        [DataMember]
        public List<GetAgentSummary_RollingAmtByComp_InstantResult> wLst { get; set; }
    }
}