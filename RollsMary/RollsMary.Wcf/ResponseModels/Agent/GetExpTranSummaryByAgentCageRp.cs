using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetExpTranSummaryByAgentCageRp : BaseListRp {

        [DataMember]
        public List<GetExpTranSummaryByAgentCageResult> wLst { get; set; }
    }
}