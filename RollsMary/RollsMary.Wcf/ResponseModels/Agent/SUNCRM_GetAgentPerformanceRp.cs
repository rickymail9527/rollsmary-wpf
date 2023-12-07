using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class SUNCRM_GetAgentPerformanceRp : BaseListRp {
        [DataMember]
        public List<SUNCRM_GetAgentPerformanceResult> wLst { get; set; }
    }
}