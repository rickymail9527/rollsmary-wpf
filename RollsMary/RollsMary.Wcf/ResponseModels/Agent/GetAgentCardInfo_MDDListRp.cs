using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentCardInfo_MDDListRp : BaseListRp {
        [DataMember]
        public List<GetAgentCardInfo_MDDResult> wLst { get; set; }
    }
}