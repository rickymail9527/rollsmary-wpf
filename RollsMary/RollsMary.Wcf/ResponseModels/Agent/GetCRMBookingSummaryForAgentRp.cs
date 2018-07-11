using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetCRMBookingSummaryForAgentRp : BaseRp {
        [DataMember]
        public List<GetCRMBookingSummaryForAgentResult> wLst { get; set; }
    }
}