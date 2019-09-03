using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentTypeLabelEliteRp : BaseListRp {

        [DataMember]
        public List<GetAgentTypeLabelEliteResult> wLst { get; set; }
    }
}