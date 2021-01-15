using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentPerferenceRp : BaseListRp {
        [DataMember]
        public List<GetAgentPerferenceResult> wLst { get; set; }
    }
}