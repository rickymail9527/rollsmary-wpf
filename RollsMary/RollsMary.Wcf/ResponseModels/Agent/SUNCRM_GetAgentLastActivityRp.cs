using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    public class SUNCRM_GetAgentLastActivityRp : BaseListRp {
        [DataMember]
        public List<SUNCRM_GetAgentLastActivityResult> wLst { get; set; }
    }
}