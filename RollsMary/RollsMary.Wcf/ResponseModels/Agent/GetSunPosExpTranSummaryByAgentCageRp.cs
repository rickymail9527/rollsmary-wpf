using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetSunPosExpTranSummaryByAgentCageRp : BaseListRp {
        [DataMember]
        public List<GetSunPosExpTranSummaryByAgentCageResult> wLst { get; set; }
    }
}