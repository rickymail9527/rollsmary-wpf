using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentTypeRatioRp : BaseListRp {
        [DataMember]
        public List<GetAgentTypeRatioResult> wLst { get; set; }
    }
}