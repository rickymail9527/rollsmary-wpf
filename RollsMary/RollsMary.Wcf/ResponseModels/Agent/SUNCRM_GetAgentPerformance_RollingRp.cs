using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class SUNCRM_GetAgentPerformance_RollingRp : BaseListRp {
        [DataMember]
        public List<SUNCRM_GetAgentPerformance_RollingResult> wLst { get; set; }
    }
}