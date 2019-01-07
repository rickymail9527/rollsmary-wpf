using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentSummary_PermitRp : BaseListRp {

        [DataMember]
        public List<GetAgentSummary_PermitResult> wData { get; set; }
    }
}