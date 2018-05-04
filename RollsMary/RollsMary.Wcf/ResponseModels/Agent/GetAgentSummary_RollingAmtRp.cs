using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentSummary_RollingAmtRp : BaseListRp {

        [DataMember]
        public List<GetAgentSummary_RollingAmtResult> wLst { get; set; }
    }
}