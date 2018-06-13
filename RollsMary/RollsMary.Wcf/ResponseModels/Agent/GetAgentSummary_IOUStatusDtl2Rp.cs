using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentSummary_IOUStatusDtl2Rp : BaseListRp {

        [DataMember]
        public List<GetAgentSummary_IOUStatusDtl2Result> wLst { get; set; }
    }
}